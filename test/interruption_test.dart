import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:fieldlog/application/sync.dart';
import 'package:fieldlog/data/fake_api.dart';
import 'package:fieldlog/domain/visit.dart';
import 'package:fieldlog/presentation/form_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class _DelayedStore implements VisitRepository {
  final wake = Completer<DateTime?>();
  final written = Completer<void>();
  Entry? saved;

  @override
  Future<Entry?> draft() async => null;

  @override
  Future<void> saveDraft(Entry entry) async {
    await written.future;
    saved = entry;
  }

  @override
  Future<List<String>> dueIds(DateTime now, {bool manual = false}) async => [];

  @override
  Future<DateTime?> next() => wake.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('Keep draft cannot acknowledge a superseded edit', () async {
    final db = _DelayedStore();
    final form = FormCubit(db);
    await form.stream.firstWhere((s) => s.entry != null);
    form.edit(form.state.entry!.edit(shop: 'First'));
    final keep = form.flush();
    form.edit(form.state.entry!.edit(shop: 'Latest'));
    db.written.complete();
    final canLeave = await keep;
    final status = form.state.draftStatus;
    expect(await form.flush(), isTrue);
    await form.close();
    expect(db.saved!.shop, 'Latest');
    expect(status, 'Saving draft…');
    expect(canLeave, isFalse);
  });

  for (final close in [false, true]) {
    test(
      'late queue read cannot arm a timer after ${close ? "dispose" : "pause"}',
      () {
        fakeAsync((time) {
          final db = _DelayedStore();
          final now = DateTime.utc(2026);
          final sync = SyncService(db, FakeApi(db), clock: () => now);
          unawaited(sync.request());
          time.flushMicrotasks();
          if (close) {
            sync.dispose();
          } else {
            sync.foreground(false);
          }
          db.wake.complete(now.add(const Duration(seconds: 10)));
          time.flushMicrotasks();
          expect(time.nonPeriodicTimerCount, 0);
          if (!close) sync.dispose();
        });
      },
    );
  }
}
