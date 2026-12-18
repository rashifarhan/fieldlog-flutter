import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../domain/visit.dart';
import '../data/photos.dart';
import 'form_cubit.dart';
import 'theme.dart';

class LogForm extends StatefulWidget {
  const LogForm({super.key, required this.db, required this.photos});
  final VisitRepository db;
  final Photos photos;
  @override
  State<LogForm> createState() => _LogFormState();
}

class _LogFormState extends State<LogForm> {
  late final cubit = FormCubit(widget.db);
  final form = GlobalKey<FormState>();
  final shop = FocusNode(), note = FocusNode(), outcome = FocusNode();
  bool attempted = false, leaving = false;
  late final AppLifecycleListener lifecycle;
  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onPause: () {
        if (cubit.state.draftStatus == 'Saving draft…') cubit.flush();
      },
    );
  }

  @override
  void dispose() {
    lifecycle.dispose();
    shop.dispose();
    note.dispose();
    outcome.dispose();
    cubit.close();
    super.dispose();
  }

  void finish([String? message]) {
    if (!mounted) return;
    setState(() => leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop(message);
    });
  }

  Future<void> back() async {
    if (leaving) return;
    final s = cubit.state;
    if (s.saving || s.preparing) {
      tell(context, 'Please wait for saving to finish.');
      return;
    }
    if (s.entry == null || s.entry!.empty && s.draftStatus.isEmpty) {
      finish();
      return;
    }
    final answer = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Keep this draft?'),
        content: Text(
          s.draftStatus.startsWith("Couldn't")
              ? 'Your latest changes haven’t been saved. Choose Keep draft to try again.'
              : 'You can finish it the next time you log a visit.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, 'discard'),
            child: const Text('Discard'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, 'keep'),
            child: const Text('Keep draft'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (answer == 'keep' && await cubit.flush()) finish('Draft saved.');
    if (answer == 'discard' && await cubit.submit(discard: true)) {
      finish('Draft discarded.');
    }
  }

  Future<void> save() async {
    setState(() => attempted = true);
    final e = cubit.state.entry!;
    final valid = form.currentState!.validate();
    if (!valid || e.outcome.isEmpty) {
      final target = e.shop.trim().isEmpty
          ? shop
          : e.outcome.isEmpty
          ? outcome
          : note;
      target.requestFocus();
      if (target.context != null) {
        Scrollable.ensureVisible(target.context!, alignment: 0.25);
      }
      return;
    }
    FocusScope.of(context).unfocus();
    if (await cubit.submit()) finish('Visit saved on this phone.');
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: leaving,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) back();
    },
    child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: back,
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
        ),
        title: const Text(
          'Log visit',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: WidthLimit(
          BlocBuilder<FormCubit, FormStateData>(
            bloc: cubit,
            builder: (c, s) {
              final e = s.entry;
              if (s.unreadable) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Notice(
                    "Couldn't load your draft.",
                    retry: cubit.restore,
                  ),
                );
              }
              if (e == null) {
                return const Center(child: Text('Loading your draft…'));
              }
              final draftError = s.draftStatus.startsWith("Couldn't");
              return Form(
                key: form,
                autovalidateMode: attempted
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Visits save on this phone, even when offline.',
                        style: small,
                      ),
                      const SizedBox(height: 18),
                      const Text('Shop name', style: label),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: e.shop,
                        focusNode: shop,
                        enabled: !s.saving,
                        maxLength: 120,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          hintText: 'Shop or business name',
                          counterText: '',
                        ),
                        onChanged: (v) =>
                            cubit.edit(cubit.state.entry!.edit(shop: v)),
                        validator: (v) =>
                            v!.trim().isEmpty ? 'Enter the shop name' : null,
                      ),
                      const SizedBox(height: 22),
                      const Text('Outcome', style: label),
                      const SizedBox(height: 6),
                      Focus(
                        focusNode: outcome,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 2,
                          children: [
                            for (final option in outcomes)
                              ChoiceChip(
                                label: Text(option),
                                selected: e.outcome == option,
                                selectedColor: mint,
                                onSelected: s.saving
                                    ? null
                                    : (_) => cubit.edit(
                                        cubit.state.entry!.edit(
                                          outcome: option,
                                        ),
                                      ),
                              ),
                          ],
                        ),
                      ),
                      if (attempted && e.outcome.isEmpty)
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            'Choose an outcome',
                            style: TextStyle(color: red),
                          ),
                        ),
                      const SizedBox(height: 18),
                      const Text('Note', style: label),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: e.note,
                        focusNode: note,
                        enabled: !s.saving,
                        minLines: 3,
                        maxLines: 6,
                        maxLength: 2000,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'What happened during the visit?',
                          counterText: '',
                        ),
                        onChanged: (v) =>
                            cubit.edit(cubit.state.entry!.edit(note: v)),
                        validator: (v) =>
                            v!.trim().isEmpty ? 'Add a note' : null,
                      ),
                      const SizedBox(height: 20),
                      const Text('Shop photo (optional)', style: label),
                      const SizedBox(height: 8),
                      if (e.photo != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.memory(
                            e.photo!,
                            height: 152,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Text(
                              'Photo unavailable. Choose another photo.',
                            ),
                          ),
                        ),
                      if (s.preparing)
                        const Text('Preparing photo…', style: small)
                      else
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final src in ImageSource.values)
                              OutlinedButton.icon(
                                onPressed: s.saving
                                    ? null
                                    : () => cubit.photo(
                                        (id) => widget.photos.pick(id, src),
                                        onStored: widget.photos.finish,
                                      ),
                                icon: Icon(
                                  src == ImageSource.camera
                                      ? Icons.photo_camera_outlined
                                      : Icons.photo_library_outlined,
                                  size: 18,
                                ),
                                label: Text(
                                  src == ImageSource.camera
                                      ? 'Camera'
                                      : 'Gallery',
                                ),
                              ),
                            if (e.photo != null)
                              TextButton(
                                onPressed: s.saving ? null : cubit.remove,
                                child: const Text('Remove'),
                              ),
                          ],
                        ),
                      if (s.photoError != null) Notice(s.photoError!),
                      const SizedBox(height: 8),
                      if (draftError)
                        Notice(s.draftStatus, retry: cubit.flush)
                      else if (!s.saving)
                        Text(s.draftStatus, style: small),
                      const SizedBox(height: 14),
                      if (s.slow)
                        const Notice(
                          'Saving is taking longer than usual. Please keep this screen open.',
                        ),
                      if (s.error != null)
                        Notice(
                          s.error!,
                          retry: s.discarding ? back : null,
                          action: 'Discard',
                        ),
                      FilledButton(
                        onPressed: s.saving || s.preparing ? null : save,
                        child: Text(
                          s.saving
                              ? (s.discarding ? 'Discarding…' : 'Saving visit…')
                              : s.error == null || s.discarding
                              ? 'Save visit'
                              : 'Try again',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}
