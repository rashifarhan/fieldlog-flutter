import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

const outcomes = [
  'Order placed',
  'Follow-up needed',
  'No order',
  'Shop closed',
];

class Entry {
  const Entry(
    this.id, {
    this.shop = '',
    this.note = '',
    this.outcome = '',
    this.photo,
  });
  final String id, shop, note, outcome;
  final Uint8List? photo;
  Entry edit({
    String? shop,
    String? note,
    String? outcome,
    Uint8List? photo,
    bool remove = false,
  }) => Entry(
    id,
    shop: shop ?? this.shop,
    note: note ?? this.note,
    outcome: outcome ?? this.outcome,
    photo: remove ? null : photo ?? this.photo,
  );
  bool get empty =>
      shop.isEmpty && note.isEmpty && outcome.isEmpty && photo == null;
}

class Visit {
  const Visit(
    this.entry,
    this.when, {
    this.problem = '',
    this.attempts = 0,
    this.retryAt,
    this.receipt,
    this.hasPhoto = false,
  });
  final Entry entry;
  final DateTime when;
  final String problem;
  final int attempts;
  final DateTime? retryAt;
  final String? receipt;
  final bool hasPhoto;
  String get id => entry.id;
  bool get synced => receipt != null;
  bool get blocked => !synced && retryAt == null;
  String get digest => sha256
      .convert(
        utf8.encode(
          jsonEncode([
            id,
            when.millisecondsSinceEpoch,
            entry.shop,
            entry.outcome,
            entry.note,
            if (entry.photo != null) sha256.convert(entry.photo!).toString(),
          ]),
        ),
      )
      .toString();
}

typedef Receipt = ({String id, String digest, String token});

abstract interface class VisitRepository {
  Stream<List<Visit>> today(DateTime date);
  Stream<List<Visit>> outstanding();
  Future<Entry?> draft();
  Future<void> saveDraft(Entry entry);
  Future<void> discard(String id);
  Future<void> save(Entry entry, DateTime now);
  Future<Visit?> find(String id);
  Future<List<String>> dueIds(DateTime now, {bool manual = false});
  Future<DateTime?> next();
  Future<void> acknowledge(String id, Receipt receipt, DateTime now);
  Future<void> defer(Visit visit, String reason, DateTime? until);
}
