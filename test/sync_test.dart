import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fieldlog/data/store.dart';
import 'package:fieldlog/domain/visit.dart';
import 'package:fieldlog/data/fake_api.dart';
import 'package:fieldlog/application/sync.dart';

void main() {
  late Store db, remote;
  late FakeApi api;
  late SyncService sync;
  var now = DateTime.utc(2026, 12, 18);
  const first = Entry('1', shop: 'A', note: 'Hello', outcome: 'No order');
  setUp(() async {
    db = Store(NativeDatabase.memory());
    remote = Store(NativeDatabase.memory());
    api = FakeApi(remote, delay: Duration.zero);
    sync = SyncService(db, api, clock: () => now, jitter: () => 0);
    await db.save(first, now.subtract(const Duration(days: 1)));
  });
  tearDown(() async {
    sync.dispose();
    await db.close();
    await remote.close();
  });
  test('offline attempts do not count as malformed receipts', () async {
    api.mode = Scenario.offline;
    for (var i = 0; i < 2; i++) {
      await sync.request();
      now = now.add(const Duration(minutes: 1));
    }
    api.mode = Scenario.malformed;
    await sync.request();
    api.mode = Scenario.normal;
    await sync.request(manual: true);
    expect((await db.find('1'))!.synced, isTrue);
  });
  test(
    'manual retry covers all deferred visits across a large batch',
    () async {
      for (var i = 2; i <= 8; i++) {
        await db.save(Entry('$i', shop: 'Store $i'), now);
      }
      api.mode = Scenario.offline;
      await sync.request();
      api.mode = Scenario.normal;
      expect(await sync.request(manual: true), 8);
      expect(await db.outstanding().first, isEmpty);
    },
  );
  test(
    'lost acknowledgement survives server restart and reuses receipt',
    () async {
      final path = Directory.systemTemp.createTempSync();
      final file = File('${path.path}/server');
      var server = Store.open(file);
      final v = (await db.find((await db.dueIds(now)).single))!;
      await expectLater(
        (FakeApi(server, delay: Duration.zero)..mode = Scenario.lost).upload(v),
        throwsA(isA<UploadFailure>()),
      );
      await server.close();
      server = Store.open(file);
      final stub = FakeApi(server, delay: Duration.zero);
      expect(await stub.upload(v), await stub.upload(v));
      expect((await server.today(v.when).first).length, 1);
      await expectLater(
        stub.upload(Visit(first.edit(shop: 'B'), v.when)),
        throwsA(isA<UploadFailure>()),
      );
      await server.close();
      path.deleteSync(recursive: true);
    },
  );
  test(
    'offline retries respect time and continue after a long outage',
    () async {
      api.mode = Scenario.offline;
      for (int i = 0; i < 8; i++) {
        await sync.request();
        final pending = (await db.outstanding().first).single;
        expect(pending.attempts, i + 1);
        expect(await db.dueIds(now), isEmpty);
        now = pending.retryAt!;
      }
      api.mode = Scenario.normal;
      await sync.request();
      expect(await db.outstanding().first, isEmpty);
    },
  );
  test('a blocked visit does not stall a second visit', () async {
    api.mode = Scenario.rejected;
    await sync.request();
    await db.save(const Entry('2', shop: 'B'), now);
    api.mode = Scenario.normal;
    await sync.request();
    expect((await db.find('1'))!.blocked, isTrue);
    expect((await db.find('2'))!.synced, isTrue);
  });
  test('manual retry honours rate limit', () async {
    api.mode = Scenario.limited;
    await sync.request();
    api.mode = Scenario.normal;
    await sync.request(manual: true);
    expect((await db.find('1'))!.synced, isFalse);
    now = now.add(const Duration(minutes: 2));
    await sync.request();
    expect((await db.find('1'))!.synced, isTrue);
  });
  test('three invalid receipts need attention', () async {
    api.mode = Scenario.malformed;
    for (var i = 0; i < 3; i++) {
      await sync.request();
      now = now.add(const Duration(minutes: 2));
    }
    expect((await db.find('1'))!.blocked, isTrue);
  });
  test(
    'concurrent requests coalesce and process a save during drain',
    () async {
      final slow = BlockingApi(api);
      final worker = SyncService(db, slow, clock: () => now);
      final start = worker.request();
      await slow.started.future;
      await db.save(const Entry('3', shop: 'C'), now);
      final other = worker.request();
      slow.release.complete();
      await Future.wait([start, other]);
      expect(slow.calls, 2);
      expect(slow.peak, 1);
      expect(await db.outstanding().first, isEmpty);
      worker.dispose();
    },
  );
}

class BlockingApi implements VisitApi {
  BlockingApi(this.api);
  final VisitApi api;
  final started = Completer<void>(), release = Completer<void>();
  int calls = 0, peak = 0, active = 0;
  @override
  Future<Receipt> upload(Visit v) async {
    calls++;
    active++;
    if (active > peak) peak = active;
    if (!started.isCompleted) started.complete();
    await release.future;
    try {
      return await api.upload(v);
    } finally {
      active--;
    }
  }
}
