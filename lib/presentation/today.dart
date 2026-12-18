import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../domain/visit.dart';
import '../data/fake_api.dart';
import 'theme.dart';
import 'visits_cubit.dart';

class Today extends StatefulWidget {
  const Today({super.key, required this.api, this.recovered});
  final FakeApi api;
  final String? recovered;
  @override
  State<Today> createState() => _TodayState();
}

class _TodayState extends State<Today> {
  final scroll = ScrollController();
  @override
  void initState() {
    super.initState();
    if (widget.recovered != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) tell(context, widget.recovered!);
      });
    }
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  Future<void> log() async {
    final result = await context.push<String>('/visits/new');
    if (!mounted || result == null) return;
    tell(context, result);
    if (result.startsWith('Visit saved')) {
      if (scroll.hasClients) scroll.jumpTo(0);
      final c = context.read<VisitsCubit>();
      c.refreshDay();
      c.sync.request();
    }
  }

  Future<void> retry() async {
    final message = await context.read<VisitsCubit>().retry();
    if (mounted) tell(context, message);
  }

  Future<void> controls() async {
    final mode = await showModalBottomSheet<Scenario>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Simulated sync', style: label),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Uploads stay on this phone. Pick a scenario to test how visits recover.',
                  style: small,
                ),
              ),
              for (final mode in Scenario.values)
                ListTile(
                  title: Text(mode.label),
                  trailing: widget.api.mode == mode
                      ? const Icon(Icons.check_circle, color: green)
                      : null,
                  onTap: () => Navigator.pop(c, mode),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || mode == null) return;
    await widget.api.select(mode);
    if (!mounted) return;
    setState(() {});
    tell(context, 'Simulated sync · ${mode.label}');
    if (mode == Scenario.normal) {
      context.read<VisitsCubit>().sync.request(manual: true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: WidthLimit(
        BlocBuilder<VisitsCubit, ListState>(
          builder: (c, s) {
            final cubit = c.read<VisitsCubit>();
            final rows = s.visits;
            final pending = s.pending;
            final problems = pending?.where((v) => v.blocked).toList() ?? [];
            final queued = (pending?.length ?? 0) - problems.length;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 10, 6),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.storefront_rounded,
                        color: green,
                        size: 26,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'FieldLog',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -.6,
                            color: pine,
                          ),
                        ),
                      ),
                      if (MediaQuery.textScalerOf(c).scale(14) > 18)
                        IconButton(
                          onPressed: controls,
                          tooltip: 'Simulated sync',
                          icon: const Icon(Icons.tune_rounded, color: green),
                        )
                      else
                        TextButton.icon(
                          onPressed: controls,
                          icon: const Icon(Icons.tune_rounded, size: 18),
                          label: const Text('Simulated sync'),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      cubit.readList();
                      cubit.readSummary();
                    },
                    child: ListView(
                      controller: scroll,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      children: [
                        Container(
                          padding: const EdgeInsets.fromLTRB(19, 18, 19, 12),
                          decoration: BoxDecoration(
                            color: pine,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateFormat('EEEE, d MMMM').format(s.date),
                                style: const TextStyle(
                                  color: Color(0xffbce1ce),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                "Today’s visits",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 29,
                                  letterSpacing: -1,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 14),
                              const Divider(
                                height: 1,
                                color: Color(0xff396057),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 18,
                                runSpacing: 8,
                                children: [
                                  Text(
                                    rows == null
                                        ? (s.readError
                                              ? 'Count unavailable'
                                              : 'Loading…')
                                        : '${rows.length} logged today',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (pending != null && !s.summaryError)
                                    Text(
                                      '${pending.length} unsynced · all days',
                                      style: const TextStyle(
                                        color: Color(0xffc7edb7),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (widget.api.mode != Scenario.normal)
                          Notice(
                            'Simulation · ${widget.api.mode.label}',
                            retry: controls,
                            action: 'Change',
                            warning: false,
                          ),
                        if (s.readError)
                          Notice(
                            rows == null ? "Couldn't load saved visits." : "Couldn't refresh your visits. Showing the last loaded list.",
                            retry: s.refresh ? null : cubit.readList,
                          ),
                        if (s.refresh)
                          const LinearProgressIndicator(
                            semanticsLabel: 'Loading saved visits',
                          ),
                        if (s.summaryError)
                          Notice(
                            'Sync summary unavailable.',
                            retry: cubit.readSummary,
                          ),
                        if (s.progress.error != null)
                          Notice(
                            s.progress.error == 'auth'
                                ? 'Sync paused. Access was denied.'
                                : 'Sync paused. Couldn’t update local storage.',
                            retry: retry,
                          ),
                        if (widget.api.mode != Scenario.offline &&
                            pending != null &&
                            pending.any((v) => v.problem == 'offline'))
                          const Notice(
                            'Offline. Visits are saved on this phone and will retry automatically.',
                          ),
                        if (problems.isNotEmpty && !s.summaryError)
                          Notice(
                            '${problems.length} need attention across all days.',
                            retry: () => showModalBottomSheet<void>(
                              context: c,
                              showDragHandle: true,
                              builder: (_) => ListView(
                                padding: const EdgeInsets.all(18),
                                children: [
                                  for (final v in problems)
                                    ListTile(
                                      title: Text(v.entry.shop),
                                      subtitle: Text(
                                        '${DateFormat.yMMMd().format(v.when)} · ${reason(v)}',
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            action: 'Details',
                          ),
                        if (queued > 0 && !s.summaryError)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: s.retrying ? null : retry,
                              icon: const Icon(Icons.sync, size: 19),
                              label: Text(
                                s.retrying
                                    ? 'Retrying pending visits…'
                                    : 'Retry pending',
                              ),
                            ),
                          ),
                        if (rows == null && !s.readError)
                          const Padding(
                            padding: EdgeInsets.all(28),
                            child: Text('Loading saved visits…'),
                          ),
                        if (rows != null && rows.isEmpty && !s.readError)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 58),
                            child: Column(
                              children: [
                                CircleAvatar(
                                  backgroundColor: mint,
                                  radius: 34,
                                  child: Icon(
                                    Icons.assignment_outlined,
                                    size: 34,
                                    color: green,
                                  ),
                                ),
                                SizedBox(height: 18),
                                Text(
                                  'No visits logged today',
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Log your first visit, even when offline.',
                                  style: small,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        for (final v in rows ?? <Visit>[])
                          VisitCard(
                            key: ValueKey(v.id),
                            visit: v,
                            active: v.id == s.progress.active,
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: log,
                      icon: const Icon(Icons.add),
                      label: const Text('Log visit'),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

String reason(Visit v) => switch (v.problem) {
  'rejected' =>
    'This visit was rejected. The saved details are still on your phone.',
  'invalid' => 'We couldn’t verify the reply. The visit is still saved here.',
  'security' =>
    'The connection could not be verified. Sync stopped for this visit.',
  'conflict' =>
    'A different visit already uses this ID. The local copy was kept.',
  'throttled' =>
    'The service asked us to wait. Retry after ${DateFormat.jms().format(v.retryAt!)}.',
  'unconfirmed' => 'We couldn’t confirm sync. We’ll try again.',
  _ => 'Couldn’t sync this visit. The saved details are still here.',
};

class VisitCard extends StatelessWidget {
  const VisitCard({super.key, required this.visit, required this.active});
  final Visit visit;
  final bool active;
  @override
  Widget build(BuildContext c) {
    final v = visit, e = v.entry;
    final (icon, status, color, bg) = v.synced
        ? (Icons.cloud_done_outlined, 'Synced', green, mint)
        : active
        ? (Icons.sync, 'Syncing…', pine, mint)
        : v.blocked
        ? (Icons.error_outline, 'Needs attention', red, rose)
        : v.attempts == 0
        ? (Icons.phone_android, 'Saved on phone', muted, paper)
        : (Icons.schedule, 'Saved on phone · Will retry', amber, sand);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (v.hasPhoto) _ShopPhoto(id: v.id),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.shop,
                      style: const TextStyle(
                        fontSize: 18,
                        letterSpacing: -.4,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      e.outcome,
                      style: label.copyWith(color: green, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(DateFormat.jm().format(v.when), style: small),
            ],
          ),
          const SizedBox(height: 10),
          Text(e.note, style: small),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 17, color: color),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 13,
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (!v.synced &&
              !active &&
              (v.blocked || ['throttled', 'unconfirmed'].contains(v.problem)))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(reason(v), style: small),
            ),
        ],
      ),
    );
  }
}

class _ShopPhoto extends StatefulWidget {
  const _ShopPhoto({required this.id});
  final String id;
  @override
  State<_ShopPhoto> createState() => _ShopPhotoState();
}

class _ShopPhotoState extends State<_ShopPhoto> {
  late final load = context.read<VisitsCubit>().db.find(widget.id);
  @override
  Widget build(BuildContext c) => FutureBuilder<Visit?>(
    future: load,
    builder: (c, snapshot) {
      final bytes = snapshot.data?.entry.photo;
      if (bytes == null) {
        return SizedBox(
          width: 70,
          height: 58,
          child: snapshot.connectionState == ConnectionState.done
              ? const Icon(
                  Icons.broken_image_outlined,
                  semanticLabel: 'Photo unavailable',
                )
              : null,
        );
      }
      return Padding(
        padding: const EdgeInsets.only(right: 12),
        child: InkWell(
          onTap: () => showDialog<void>(
            context: c,
            builder: (c) => Dialog(
              child: InteractiveViewer(
                child: Image.memory(
                  bytes,
                  errorBuilder: (_, _, _) => const Text('Photo unavailable'),
                ),
              ),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.memory(
              bytes,
              width: 58,
              height: 58,
              cacheWidth: 180,
              fit: BoxFit.cover,
              semanticLabel: 'View shop photo',
              errorBuilder: (_, _, _) => const Icon(
                Icons.broken_image_outlined,
                semanticLabel: 'Photo unavailable',
              ),
            ),
          ),
        ),
      );
    },
  );
}
