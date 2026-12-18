import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../application/sync.dart';
import '../domain/visit.dart';

typedef ListState = ({
  List<Visit>? visits,
  List<Visit>? pending,
  DateTime date,
  bool refresh,
  bool readError,
  bool summaryError,
  bool retrying,
  Progress progress,
});

class VisitsCubit extends Cubit<ListState> {
  VisitsCubit(this.db, this.sync, {DateTime Function()? clock})
    : now = clock ?? DateTime.now,
      super((
        visits: null,
        pending: null,
        date: (clock ?? DateTime.now)(),
        refresh: false,
        readError: false,
        summaryError: false,
        retrying: false,
        progress: sync.progress,
      )) {
    _events = sync.events.listen((_) => _publish());
    refreshDay();
    readSummary();
  }
  final VisitRepository db;
  final SyncService sync;
  final DateTime Function() now;
  List<Visit>? _visits, _pending;
  late DateTime _day;
  bool _refresh = false,
      _readError = false,
      _summaryError = false,
      _retrying = false;
  Timer? _midnight;
  StreamSubscription<List<Visit>>? _rows, _summary;
  late final StreamSubscription<Progress> _events;
  void _publish() {
    if (!isClosed) {
      emit((
        visits: _visits,
        pending: _pending,
        date: _day,
        refresh: _refresh,
        readError: _readError,
        summaryError: _summaryError,
        retrying: _retrying,
        progress: sync.progress,
      ));
    }
  }

  void refreshDay() {
    final current = now().toLocal();
    final day = DateTime(current.year, current.month, current.day);
    if (_rows == null || _day != day) {
      _day = day;
      _visits = null;
      _readError = false;
      readList();
    }
    _midnight?.cancel();
    _midnight = Timer(
      DateTime(day.year, day.month, day.day + 1).difference(current),
      refreshDay,
    );
  }

  void readList() {
    _rows?.cancel();
    _refresh = true;
    _publish();
    final day = _day;
    _rows = db
        .today(day)
        .listen(
          (rows) {
            if (day != _day) return;
            _visits = rows;
            _refresh = false;
            _readError = false;
            _publish();
          },
          onError: (Object _) {
            _refresh = false;
            _readError = true;
            _publish();
          },
        );
  }

  void readSummary() {
    _summary?.cancel();
    _summary = db.outstanding().listen(
      (rows) {
        _pending = rows;
        _summaryError = false;
        _publish();
      },
      onError: (Object _) {
        _summaryError = true;
        _publish();
      },
    );
  }

  Future<String> retry() async {
    if (_retrying) return 'Retry in progress';
    final queue = _pending?.where((v) => !v.blocked).toList();
    if (queue != null &&
        queue.isNotEmpty &&
        queue.every(
          (v) => v.problem == 'throttled' && v.retryAt!.isAfter(now()),
        )) {
      return 'The service asked us to wait. We’ll retry automatically.';
    }
    final cooldown = sync.manualWait;
    if (cooldown > 0) return 'Retry available in $cooldown seconds.';
    _retrying = true;
    _publish();
    final count = await sync.request(manual: true);
    _retrying = false;
    _publish();
    if (sync.progress.error != null) {
      return 'Sync is paused. See the message above.';
    }
    if (count == 0) {
      return 'No new confirmations. Your saved visits are still on this phone.';
    }
    return count == 1 ? '1 visit synced.' : '$count visits synced.';
  }

  @override
  Future<void> close() async {
    _midnight?.cancel();
    await _rows?.cancel();
    await _summary?.cancel();
    await _events.cancel();
    return super.close();
  }
}
