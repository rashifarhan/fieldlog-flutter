import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../domain/visit.dart';
part 'store.g.dart';

class Records extends Table {
  TextColumn get id => text()();
  TextColumn get shop => text()();
  TextColumn get note => text()();
  TextColumn get outcome => text()();
  BlobColumn get photo => blob().nullable()();
  IntColumn get created => integer()();
  IntColumn get dueAt => integer().nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get problem => text().withDefault(const Constant(''))();
  TextColumn get receipt => text().nullable()();
  IntColumn get acknowledged => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

class Drafts extends Table {
  IntColumn get slot => integer().withDefault(const Constant(1))();
  TextColumn get id => text()();
  TextColumn get shop => text()();
  TextColumn get note => text()();
  TextColumn get outcome => text()();
  BlobColumn get photo => blob().nullable()();
  @override
  Set<Column> get primaryKey => {slot};
}

@DriftDatabase(tables: [Records, Drafts])
class Store extends _$Store implements VisitRepository {
  Store(super.e) {
    // The receipt simulator and client deliberately use independent files.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  }
  Store.open(File file) : this(NativeDatabase(file));
  @override
  int get schemaVersion => 1;
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement('CREATE INDEX visit_day ON records(created)');
      await customStatement('CREATE INDEX retry_time ON records(due_at)');
    },
  );
  Future<void> ready() async {
    await customSelect('SELECT id FROM records LIMIT 1').get();
  }

  @override
  Future<Entry?> draft() async {
    final d = await select(drafts).getSingleOrNull();
    return d == null
        ? null
        : Entry(
            d.id,
            shop: d.shop,
            note: d.note,
            outcome: d.outcome,
            photo: d.photo,
          );
  }

  @override
  Future<void> saveDraft(Entry entry) => transaction(() async {
    if (await find(entry.id) != null) return;
    await into(drafts).insertOnConflictUpdate(
      DraftsCompanion.insert(
        // An omitted INTEGER PRIMARY KEY allocates a new row in SQLite.
        slot: const Value(1),
        id: entry.id,
        shop: entry.shop,
        note: entry.note,
        outcome: entry.outcome,
        photo: Value(entry.photo),
      ),
    );
  });
  @override
  Future<void> discard(String id) async {
    await (delete(drafts)..where((d) => d.id.equals(id))).go();
  }

  @override
  Future<void> save(Entry entry, DateTime now) => transaction(() async {
    final existing = await find(entry.id);
    if (existing == null) {
      await into(records).insert(
        RecordsCompanion.insert(
          id: entry.id,
          shop: entry.shop.trim(),
          note: entry.note.trim(),
          outcome: entry.outcome,
          photo: Value(entry.photo),
          created: now.millisecondsSinceEpoch,
          dueAt: const Value(0),
        ),
      );
    } else if (existing.digest !=
        Visit(
          entry.edit(shop: entry.shop.trim(), note: entry.note.trim()),
          existing.when,
        ).digest) {
      throw StateError('Conflicting submission');
    }
    await discard(entry.id);
  });
  Visit _map(Record r) => Visit(
    Entry(r.id, shop: r.shop, note: r.note, outcome: r.outcome, photo: r.photo),
    DateTime.fromMillisecondsSinceEpoch(r.created),
    problem: r.problem,
    attempts: r.attempts,
    retryAt: r.dueAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(r.dueAt!),
    receipt: r.receipt,
    hasPhoto: r.photo != null,
  );
  @override
  Future<Visit?> find(String id) => (select(
    records,
  )..where((r) => r.id.equals(id))).map(_map).getSingleOrNull();
  @override
  Stream<List<Visit>> today(DateTime date) {
    final d = date.toLocal();
    final start = DateTime(d.year, d.month, d.day);
    final end = DateTime(d.year, d.month, d.day + 1);
    return _summary('created >= ? AND created < ?', [
      Variable.withInt(start.millisecondsSinceEpoch),
      Variable.withInt(end.millisecondsSinceEpoch),
    ]);
  }

  @override
  Stream<List<Visit>> outstanding() => _summary('receipt IS NULL', []);

  // Project lightweight rows. Only visible thumbnails and the worker read bytes.
  Stream<List<Visit>> _summary(String predicate, List<Variable> params) =>
      customSelect(
        'SELECT id, shop, note, outcome, created, attempts, due_at, problem, receipt, '
        'photo IS NOT NULL AS has_photo FROM records WHERE $predicate ORDER BY created DESC, id DESC',
        variables: params,
        readsFrom: {records},
      ).map((row) {
        final ms = row.readNullable<int>('due_at');
        return Visit(
          Entry(
            row.read<String>('id'),
            shop: row.read<String>('shop'),
            note: row.read<String>('note'),
            outcome: row.read<String>('outcome'),
          ),
          DateTime.fromMillisecondsSinceEpoch(row.read<int>('created')),
          hasPhoto: row.read<bool>('has_photo'),
          receipt: row.readNullable<String>('receipt'),
          attempts: row.read<int>('attempts'),
          problem: row.read<String>('problem'),
          retryAt: ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms),
        );
      }).watch();

  @override
  Future<List<String>> dueIds(DateTime now, {bool manual = false}) {
    final ms = now.millisecondsSinceEpoch;
    // Non-throttled retries never exceed 72 s. A larger gap means clock rollback.
    return customSelect(
      "SELECT id FROM records WHERE receipt IS NULL AND due_at IS NOT NULL "
      "AND (due_at <= ? OR (problem != 'throttled' AND (? OR due_at > ?))) "
      "ORDER BY due_at, created, id",
      variables: [
        Variable.withInt(ms),
        Variable.withBool(manual),
        Variable.withInt(ms + 72000),
      ],
    ).map((row) => row.read<String>('id')).get();
  }

  @override
  Future<DateTime?> next() async {
    final row = await customSelect(
      'SELECT min(due_at) AS wake FROM records WHERE receipt IS NULL',
    ).getSingle();
    final ms = row.readNullable<int>('wake');
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  @override
  Future<void> acknowledge(String id, Receipt receipt, DateTime now) async {
    await (update(records)..where((r) => r.id.equals(id))).write(
      RecordsCompanion(
        receipt: Value(receipt.token),
        acknowledged: Value(now.millisecondsSinceEpoch),
        dueAt: const Value(null),
        problem: const Value(''),
      ),
    );
  }

  @override
  Future<void> defer(Visit visit, String reason, DateTime? until) async {
    await (update(
      records,
    )..where((r) => r.id.equals(visit.id) & r.receipt.isNull())).write(
      RecordsCompanion(
        problem: Value(reason),
        attempts: Value(visit.problem == reason ? visit.attempts + 1 : 1),
        dueAt: Value(until?.millisecondsSinceEpoch),
      ),
    );
  }
}
