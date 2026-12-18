import 'dart:async';
import 'dart:math';

import '../domain/visit.dart';
import '../domain/api.dart';

typedef Progress = ({String? active, String? error});

class SyncService {
  SyncService(
    this.db,
    this.api, {
    DateTime Function()? clock,
    double Function()? jitter,
    this.deadline = const Duration(seconds: 15),
  }) : clock = clock ?? DateTime.now,
       jitter = jitter ?? Random().nextDouble;
  final VisitRepository db;
  final VisitApi api;
  final DateTime Function() clock;
  final double Function() jitter;
  final Duration deadline;
  final _events = StreamController<Progress>.broadcast();
  Stream<Progress> get events => _events.stream;
  Progress progress = (active: null, error: null);
  bool _foreground = true, _closed = false, _again = false, _manual = false;
  Future<int>? _running;
  Timer? _wake;
  DateTime? _lastManual;
  void _emit({String? active, String? error}) {
    if (_closed) return;
    progress = (active: active, error: error);
    _events.add(progress);
  }

  void foreground(bool value) {
    _foreground = value;
    _wake?.cancel();
    if (value) unawaited(request());
  }

  int get manualWait {
    final last = _lastManual;
    if (last == null) return 0;
    final elapsed = clock().difference(last);
    return elapsed.isNegative ? 0 : max(0, 5 - elapsed.inSeconds);
  }

  Future<int> request({bool manual = false}) {
    if (_closed || !_foreground) return Future.value(0);
    if (manual && manualWait == 0) {
      _lastManual = clock();
      _manual = true;
    }
    _again = true;
    _wake?.cancel();
    return _running ??= _drain();
  }

  Future<int> _drain() async {
    var accepted = 0;
    try {
      while (!_closed && _foreground && _again) {
        _again = false;
        final force = _manual;
        _manual = false;
        // Snapshot IDs only. Load one photo at a time, even after a long outage.
        final batch = await db.dueIds(clock(), manual: force);
        for (final id in batch) {
          if (_closed || !_foreground) break;
          final v = await db.find(id);
          if (v == null || v.synced || v.blocked) continue;
          if (_closed || !_foreground) break;
          _emit(active: v.id);
          if (await _send(v)) accepted++;
        }
        if (_closed || !_foreground) break;
        final next = await db.next();
        // Lifecycle changes can arrive while the queue query is in flight.
        if (next != null && !_closed && _foreground && !_again) {
          _wake = Timer(next.difference(clock()), () => request());
        }
      }
      _emit();
    } on _Paused catch (e) {
      _emit(error: e.reason);
    } catch (_) {
      _emit(error: 'storage');
    } finally {
      _running = null;
    }
    return accepted;
  }

  Future<bool> _send(Visit visit) async {
    late Receipt reply;
    UploadFailure? error;
    try {
      reply = await api.upload(visit).timeout(deadline);
      if (reply.id != visit.id ||
          reply.digest != visit.digest ||
          reply.token.isEmpty) {
        error = const UploadFailure('invalid');
      }
    } on TimeoutException {
      error = const UploadFailure('unconfirmed');
    } on UploadFailure catch (e) {
      error = e;
    } catch (_) {
      error = const UploadFailure('unknown');
    }
    if (_closed) return false;
    if (error == null) {
      await db.acknowledge(visit.id, reply, clock());
      return true;
    }
    if (error.code == 'auth') throw const _Paused('auth');
    final stop =
        error.permanent ||
        error.code == 'security' ||
        (error.code == 'invalid' &&
            visit.problem == 'invalid' &&
            visit.attempts >= 2);
    final seconds = min(60, 2 << min(visit.attempts, 5));
    final wait =
        error.wait ??
        Duration(milliseconds: (seconds * 1000 * (1 + 0.2 * jitter())).round());
    await db.defer(visit, error.code, stop ? null : clock().add(wait));
    return false;
  }

  void dispose() {
    _closed = true;
    _wake?.cancel();
    _events.close();
  }
}

class _Paused {
  const _Paused(this.reason);
  final String reason;
}
