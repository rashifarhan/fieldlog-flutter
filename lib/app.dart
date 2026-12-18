import 'dart:async';

import 'data/photos.dart';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'domain/visit.dart';
import 'data/fake_api.dart';
import 'application/sync.dart';
import 'presentation/theme.dart';
import 'presentation/visits_cubit.dart';
import 'presentation/today.dart';
import 'presentation/form.dart';

class FieldLog extends StatefulWidget {
  const FieldLog({
    super.key,
    required this.db,
    required this.api,
    this.observeNetwork = true,
    this.recovered,
    this.photos,
    this.clock,
  });
  final VisitRepository db;
  final FakeApi api;
  final bool observeNetwork;
  final String? recovered;
  final Photos? photos;
  final DateTime Function()? clock;
  @override
  State<FieldLog> createState() => _FieldLogState();
}

class _FieldLogState extends State<FieldLog> {
  late final sync = SyncService(widget.db, widget.api, clock: widget.clock);
  late final visits = VisitsCubit(widget.db, sync);
  StreamSubscription<List<ConnectivityResult>>? network;
  late final AppLifecycleListener lifecycle;
  late final router = GoRouter(
    initialLocation: '/visits',
    routes: [
      GoRoute(
        path: '/visits',
        builder: (_, s) => Today(api: widget.api, recovered: widget.recovered),
        routes: [
          GoRoute(
            path: 'new',
            builder: (_, s) =>
                LogForm(db: widget.db, photos: widget.photos ?? Photos()),
          ),
        ],
      ),
    ],
  );
  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onResume: () {
        visits.refreshDay();
        sync.foreground(true);
      },
      onPause: () => sync.foreground(false),
    );
    if (widget.observeNetwork) {
      network = Connectivity().onConnectivityChanged.listen(
        (values) {
          if (values.any((e) => e != ConnectivityResult.none)) sync.request();
        },
        onError: (Object _) {
          /* Scheduled retries remain active. */
        },
      );
    }
    sync.request();
  }

  @override
  void dispose() {
    network?.cancel();
    lifecycle.dispose();
    visits.close();
    sync.dispose();
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => BlocProvider.value(
    value: visits,
    child: MaterialApp.router(
      title: 'FieldLog',
      debugShowCheckedModeBanner: false,
      theme: theme,
      routerConfig: router,
    ),
  );
}
