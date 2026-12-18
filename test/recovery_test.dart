import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fieldlog/application/sync.dart';
import 'package:fieldlog/data/fake_api.dart';
import 'package:fieldlog/data/store.dart';
import 'package:fieldlog/domain/visit.dart';
import 'package:fieldlog/presentation/visits_cubit.dart';
import 'package:fieldlog/presentation/form_cubit.dart';

class UnreliableStore extends Store {
  UnreliableStore() : super(NativeDatabase.memory());
  bool fail = true;
  @override
  Future<void> acknowledge(String id, Receipt receipt, DateTime now) async {
    if (fail) throw StateError('disk');
    await super.acknowledge(id, receipt, now);
  }

  @override
  Future<void> discard(String id) async {
    if (fail) throw StateError('disk');
    await super.discard(id);
  }
}

class LateApi implements VisitApi {
  final answer = Completer<Receipt>();
  @override
  Future<Receipt> upload(Visit v) => answer.future;
}

void main() {
  test('failed promotion retains the edit made just before save', () async {
    final db = UnreliableStore();
    await db.saveDraft(const Entry('d', shop: 'old'));
    final form = FormCubit(db);
    await form.stream.firstWhere((s) => s.entry != null);
    form.edit(form.state.entry!.edit(shop: 'new'));
    expect(await form.submit(), isFalse);
    expect((await db.draft())!.shop, 'new');
    expect(await db.find('d'), isNull);
    await form.close();
    await db.close();
  });
  final time = DateTime(2026, 12, 18, 23, 59);
  const entry = Entry(
    'a',
    shop: 'Bakery',
    note: 'Follow up',
    outcome: 'No order',
  );
  test(
    'failed discard keeps the latest draft and a distinct discard action',
    () async {
      final db = UnreliableStore();
      await db.saveDraft(entry);
      final form = FormCubit(db);
      await form.stream.firstWhere((s) => s.entry != null);
      expect(await form.submit(discard: true), isFalse);
      expect(form.state.discarding, isTrue);
      expect((await db.draft())!.shop, entry.shop);
      db.fail = false;
      expect(await form.submit(discard: true), isTrue);
      expect(await db.find(entry.id), isNull);
      await form.close();
      await db.close();
    },
  );
  test(
    'failed local receipt write replays the same server visit on resume',
    () async {
      final db = UnreliableStore()..fail = false;
      final remote = Store(NativeDatabase.memory());
      final sync = SyncService(db, FakeApi(remote, delay: Duration.zero));
      await db.save(entry, time);
      db.fail = true;
      await sync.request();
      expect(sync.progress.error, 'storage');
      expect((await db.find(entry.id))!.synced, isFalse);
      db.fail = false;
      sync.foreground(false);
      await sync.request();
      expect((await db.find(entry.id))!.synced, isFalse);
      sync.foreground(true);
      await sync.request();
      expect((await db.find(entry.id))!.synced, isTrue);
      expect(await remote.today(time).first, hasLength(1));
      sync.dispose();
      await db.close();
      await remote.close();
    },
  );
  test('timeout leaves the visit pending even after a late response', () async {
    final db = Store(NativeDatabase.memory());
    final api = LateApi();
    final sync = SyncService(
      db,
      api,
      deadline: const Duration(milliseconds: 5),
    );
    await db.save(entry, time);
    await sync.request();
    final v = (await db.find(entry.id))!;
    expect(v.problem, 'unconfirmed');
    api.answer.complete((id: v.id, digest: v.digest, token: 'late'));
    expect((await db.find(entry.id))!.synced, isFalse);
    sync.dispose();
    await db.close();
  });
  test('device with no connection queues even in normal simulation', () async {
    final db = Store(NativeDatabase.memory()),
        remote = Store(NativeDatabase.memory());
    bool online = false;
    final api = FakeApi(
      remote,
      delay: Duration.zero,
      connected: () async => online,
    );
    final sync = SyncService(db, api);
    await db.save(entry, time);
    await sync.request();
    expect((await db.find('a'))!.problem, 'offline');
    expect(await remote.find('a'), isNull);
    online = true;
    await sync.request(manual: true);
    expect((await db.find('a'))!.synced, isTrue);
    sync.dispose();
    await db.close();
    await remote.close();
  });
  test('midnight clears today but preserves the earlier backlog', () async {
    final db = Store(NativeDatabase.memory());
    await db.save(entry, time);
    final sync = SyncService(db, LateApi());
    var now = time;
    final c = VisitsCubit(db, sync, clock: () => now);
    await c.stream.firstWhere((s) => s.visits != null && s.pending != null);
    expect(c.state.visits, hasLength(1));
    now = now.add(const Duration(minutes: 2));
    c.refreshDay();
    await c.stream.firstWhere((s) => s.visits != null);
    expect(c.state.visits, isEmpty);
    expect(c.state.pending, hasLength(1));
    await c.close();
    sync.dispose();
    await db.close();
  });
  test(
    'file-backed draft and its photo survive reopening and promotion',
    () async {
      final tmp = Directory.systemTemp.createTempSync();
      final f = File('${tmp.path}/visits');
      var db = Store.open(f);
      await db.saveDraft(entry.edit(photo: Uint8List.fromList([1, 2, 3])));
      await db.close();
      db = Store.open(f);
      final restored = (await db.draft())!;
      await db.save(restored, time);
      await db.close();
      db = Store.open(f);
      expect(await db.draft(), isNull);
      expect((await db.find(entry.id))!.entry.photo, [1, 2, 3]);
      await db.close();
      tmp.deleteSync(recursive: true);
    },
  );
}
