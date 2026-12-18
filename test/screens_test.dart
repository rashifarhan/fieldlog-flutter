import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fieldlog/app.dart';
import 'package:fieldlog/data/store.dart';
import 'package:fieldlog/data/fake_api.dart';
import 'package:fieldlog/domain/visit.dart';

class FaultStore extends Store {
  FaultStore() : super(NativeDatabase.memory());
  bool failSave = false, failDraft = false, failRead = false;
  final updates = StreamController<List<Visit>>.broadcast();
  @override
  Future<void> save(Entry entry, DateTime now) async {
    if (failSave) throw StateError('io');
    await super.save(entry, now);
  }

  @override
  Future<Entry?> draft() async {
    if (failDraft) throw StateError('draft');
    return super.draft();
  }

  @override
  Stream<List<Visit>> today(DateTime d) =>
      failRead ? updates.stream : super.today(d);
}

Future<void> launch(WidgetTester t, FaultStore db) async {
  final server = Store(NativeDatabase.memory());
  await t.pumpWidget(
    FieldLog(
      db: db,
      api: FakeApi(server)..mode = Scenario.offline,
      observeNetwork: false,
    ),
  );
  await t.pumpAndSettle();
  addTearDown(server.close);
}

Future<void> press(WidgetTester t, String text) async {
  final f = find.text(text).first;
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('compact screen with large text keeps the form reachable', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      t.platformDispatcher.clearTextScaleFactorTestValue();
    });
    final db = FaultStore();
    await launch(t, db);
    final sync = find.byTooltip('Simulated sync');
    expect(sync, findsOneWidget);
    expect(t.getRect(sync).right, lessThanOrEqualTo(320));
    await press(t, 'Log visit');
    await press(t, 'Save visit');
    expect(find.text('Enter the shop name'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 1));
    await db.close();
  });
  testWidgets(
    'local save failure keeps values, retry confirms once and sync stays scoped',
    (t) async {
      final db = FaultStore()..failSave = true;
      await launch(t, db);
      expect(find.text('No visits logged today'), findsOneWidget);
      await press(t, 'Log visit');
      await press(t, 'Save visit');
      expect(find.text('Enter the shop name'), findsOneWidget);
      await t.enterText(find.byType(TextFormField).first, 'City Foods');
      await press(t, 'No order');
      await t.enterText(find.byType(TextFormField).last, 'Come back Friday');
      await press(t, 'Save visit');
      expect(find.text('City Foods'), findsOneWidget);
      expect(find.textContaining("Couldn't save this visit"), findsOneWidget);
      db.failSave = false;
      await press(t, 'Try again');
      expect(find.text('Visit saved on this phone.'), findsOneWidget);
      await t.pump(const Duration(seconds: 1));
      await t.pumpAndSettle();
      expect(find.text('City Foods'), findsOneWidget);
      expect(find.textContaining('Will retry'), findsWidgets);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(seconds: 1));
      await db.close();
    },
  );
  testWidgets('a read error keeps last good visits and can recover', (t) async {
    final db = FaultStore()..failRead = true;
    await t.pumpWidget(
      FieldLog(db: db, api: FakeApi(db), observeNetwork: false),
    );
    await t.pump(const Duration(milliseconds: 100));
    db.updates.add([
      Visit(
        const Entry('a', shop: 'Flower House', outcome: 'No order'),
        DateTime.now(),
      ),
    ]);
    await t.pumpAndSettle();
    db.updates.addError(StateError('read'));
    await t.pumpAndSettle();
    expect(find.text('Flower House'), findsOneWidget);
    expect(find.textContaining('refresh your visits'), findsOneWidget);
    await t.tap(find.text('Try again'));
    await t.pump();
    expect(find.text('Flower House'), findsOneWidget);
    db.updates.add([]);
    await t.pumpAndSettle();
    expect(find.text('No visits logged today'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 1));
    await db.close();
  });
  testWidgets('unread draft is never silently overwritten', (t) async {
    final db = FaultStore()..failDraft = true;
    await launch(t, db);
    await press(t, 'Log visit');
    expect(find.textContaining("Couldn't load your draft"), findsOneWidget);
    db.failDraft = false;
    await press(t, 'Try again');
    expect(find.byType(TextFormField), findsNWidgets(2));
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 1));
    await db.close();
  });
}
