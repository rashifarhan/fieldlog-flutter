import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fieldlog/app.dart';
import 'package:fieldlog/data/fake_api.dart';
import 'package:fieldlog/data/photos.dart';
import 'package:fieldlog/data/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:integration_test/integration_test.dart';

// Use a known PNG so this test never needs the user's camera or library.
class SamplePicker extends Photos {
  @override
  Future<Uint8List?> pick(String id, ImageSource source) async => base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('offline photo visit reopens and syncs once', (t) async {
    final dir = Directory.systemTemp.createTempSync();
    final file = File('${dir.path}/client');
    var db = Store.open(file);
    final server = Store.open(File('${dir.path}/remote'));
    final api = FakeApi(server, delay: const Duration(milliseconds: 150))
      ..mode = Scenario.offline;
    Future<void> start() async {
      await t.pumpWidget(
        FieldLog(
          db: db,
          api: api,
          photos: SamplePicker(),
          observeNetwork: false,
        ),
      );
      await t.pumpAndSettle();
    }

    Future<void> press(String label) async {
      final target = find.text(label).first;
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
    }

    Future<void> stop() async {
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(milliseconds: 200));
      await db.close();
    }

    await start();
    await press('Log visit');
    await t.enterText(find.byType(TextFormField).first, 'Maple Bakery');
    await press('Order placed');
    await t.enterText(find.byType(TextFormField).last, 'Deliver on Friday');
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pumpAndSettle();
    await press('Gallery');
    await press('Save visit');
    await t.pump(const Duration(milliseconds: 500));
    await t.pumpAndSettle();
    expect(find.textContaining('Will retry'), findsOneWidget);
    final v = (await db.find(
      (await db.dueIds(DateTime.now(), manual: true)).single,
    ))!;
    await stop();
    db = Store.open(file);
    await start();
    expect(find.text('Maple Bakery'), findsOneWidget);
    expect((await db.find(v.id))!.entry.photo, isNotEmpty);
    await press('Simulated sync');
    await press('Normal');
    await t.pump(const Duration(milliseconds: 500));
    await t.pumpAndSettle();
    expect(find.text('Synced'), findsOneWidget);
    expect(
      (await server.find((await server.dueIds(DateTime.now())).single))!
          .entry
          .photo,
      (await db.find(v.id))!.entry.photo,
    );
    await stop();
    await server.close();
    dir.deleteSync(recursive: true);
  });
}
