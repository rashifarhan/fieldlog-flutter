import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fieldlog/data/store.dart';
import 'package:fieldlog/presentation/form_cubit.dart';
import 'package:fieldlog/domain/visit.dart';

void main() {
  test('photo selection completes only after a durable draft, with lightweight list rows', () async {
    final db = Store(NativeDatabase.memory());
    final form = FormCubit(db);
    await form.stream.firstWhere((s) => s.entry != null);
    form.edit(
      form.state.entry!.edit(shop: 'Shop', outcome: 'No order', note: 'Call'),
    );
    bool durable = false;
    await form.photo(
      (_) async => Uint8List.fromList([7, 8, 9]),
      onStored: () async {
        durable = (await db.draft())!.photo!.length == 3;
      },
    );
    expect(durable, isTrue);
    await form.submit();
    final summary = (await db.today(DateTime.now()).first).single;
    expect(summary.hasPhoto, isTrue);
    expect(summary.entry.photo, isNull);
    expect((await db.find(summary.id))!.entry.photo, [7, 8, 9]);
    await form.close();
    await db.close();
  });

  test(
    'photo failure and cancellation preserve fields and original attachment',
    () async {
      final db = Store(NativeDatabase.memory());
      await db.saveDraft(
        Entry('test', shop: 'Shop', photo: Uint8List.fromList([1, 2])),
      );
      final c = FormCubit(db);
      await c.stream.firstWhere((s) => s.entry != null);
      await c.photo((_) async => throw const FormatException('Too large'));
      expect(c.state.photoError, 'Too large');
      expect(c.state.entry!.shop, 'Shop');
      await c.photo((_) async => null);
      expect(c.state.photoError, isNull);
      expect(c.state.entry!.photo, [1, 2]);
      final first = c.submit();
      expect(await c.submit(), false);
      expect(await first, true);
      await db.saveDraft(c.state.entry!);
      expect(await db.draft(), isNull);
      expect((await db.find('test'))!.entry.photo, [1, 2]);
      await c.close();
      await db.close();
    },
  );
}
