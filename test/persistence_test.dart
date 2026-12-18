import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fieldlog/data/store.dart';
import 'package:fieldlog/domain/visit.dart';

void main() {
  test('a completed visit survives restart and repeated submission', () async {
    final dir = Directory.systemTemp.createTempSync();
    final file = File('${dir.path}/db');
    var db = Store.open(file);
    final draft = Entry(
      'a',
      shop: 'ചായ',
      outcome: 'No order',
      note: 'Back Friday',
    );
    await db.saveDraft(draft);
    await db.save(draft, DateTime(2026, 12, 18));
    await db.close();
    db = Store.open(file);
    expect(await db.draft(), isNull);
    await db.save(draft, DateTime(2026, 12, 18));
    final list = [
      (await db.find((await db.dueIds(DateTime(2026, 12, 19))).single))!,
    ];
    expect(list.single.entry.shop, 'ചായ');
    expect(list.single.entry.note, 'Back Friday');
    expect(await db.today(DateTime(2026, 12, 19)).first, isEmpty);
    expect((await db.today(DateTime(2026, 12, 18)).first).single.id, 'a');
    await db.close();
    dir.deleteSync(recursive: true);
  });
}
