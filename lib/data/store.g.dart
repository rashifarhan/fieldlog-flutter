// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store.dart';

// ignore_for_file: type=lint
class $RecordsTable extends Records with TableInfo<$RecordsTable, Record> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shopMeta = const VerificationMeta('shop');
  @override
  late final GeneratedColumn<String> shop = GeneratedColumn<String>(
    'shop',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoMeta = const VerificationMeta('photo');
  @override
  late final GeneratedColumn<Uint8List> photo = GeneratedColumn<Uint8List>(
    'photo',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdMeta = const VerificationMeta(
    'created',
  );
  @override
  late final GeneratedColumn<int> created = GeneratedColumn<int>(
    'created',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<int> dueAt = GeneratedColumn<int>(
    'due_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _problemMeta = const VerificationMeta(
    'problem',
  );
  @override
  late final GeneratedColumn<String> problem = GeneratedColumn<String>(
    'problem',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _receiptMeta = const VerificationMeta(
    'receipt',
  );
  @override
  late final GeneratedColumn<String> receipt = GeneratedColumn<String>(
    'receipt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _acknowledgedMeta = const VerificationMeta(
    'acknowledged',
  );
  @override
  late final GeneratedColumn<int> acknowledged = GeneratedColumn<int>(
    'acknowledged',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    shop,
    note,
    outcome,
    photo,
    created,
    dueAt,
    attempts,
    problem,
    receipt,
    acknowledged,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'records';
  @override
  VerificationContext validateIntegrity(
    Insertable<Record> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shop')) {
      context.handle(
        _shopMeta,
        shop.isAcceptableOrUnknown(data['shop']!, _shopMeta),
      );
    } else if (isInserting) {
      context.missing(_shopMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    } else if (isInserting) {
      context.missing(_outcomeMeta);
    }
    if (data.containsKey('photo')) {
      context.handle(
        _photoMeta,
        photo.isAcceptableOrUnknown(data['photo']!, _photoMeta),
      );
    }
    if (data.containsKey('created')) {
      context.handle(
        _createdMeta,
        created.isAcceptableOrUnknown(data['created']!, _createdMeta),
      );
    } else if (isInserting) {
      context.missing(_createdMeta);
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('problem')) {
      context.handle(
        _problemMeta,
        problem.isAcceptableOrUnknown(data['problem']!, _problemMeta),
      );
    }
    if (data.containsKey('receipt')) {
      context.handle(
        _receiptMeta,
        receipt.isAcceptableOrUnknown(data['receipt']!, _receiptMeta),
      );
    }
    if (data.containsKey('acknowledged')) {
      context.handle(
        _acknowledgedMeta,
        acknowledged.isAcceptableOrUnknown(
          data['acknowledged']!,
          _acknowledgedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Record map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Record(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      shop: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      )!,
      photo: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}photo'],
      ),
      created: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created'],
      )!,
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_at'],
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      problem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}problem'],
      )!,
      receipt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt'],
      ),
      acknowledged: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}acknowledged'],
      ),
    );
  }

  @override
  $RecordsTable createAlias(String alias) {
    return $RecordsTable(attachedDatabase, alias);
  }
}

class Record extends DataClass implements Insertable<Record> {
  final String id;
  final String shop;
  final String note;
  final String outcome;
  final Uint8List? photo;
  final int created;
  final int? dueAt;
  final int attempts;
  final String problem;
  final String? receipt;
  final int? acknowledged;
  const Record({
    required this.id,
    required this.shop,
    required this.note,
    required this.outcome,
    this.photo,
    required this.created,
    this.dueAt,
    required this.attempts,
    required this.problem,
    this.receipt,
    this.acknowledged,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shop'] = Variable<String>(shop);
    map['note'] = Variable<String>(note);
    map['outcome'] = Variable<String>(outcome);
    if (!nullToAbsent || photo != null) {
      map['photo'] = Variable<Uint8List>(photo);
    }
    map['created'] = Variable<int>(created);
    if (!nullToAbsent || dueAt != null) {
      map['due_at'] = Variable<int>(dueAt);
    }
    map['attempts'] = Variable<int>(attempts);
    map['problem'] = Variable<String>(problem);
    if (!nullToAbsent || receipt != null) {
      map['receipt'] = Variable<String>(receipt);
    }
    if (!nullToAbsent || acknowledged != null) {
      map['acknowledged'] = Variable<int>(acknowledged);
    }
    return map;
  }

  RecordsCompanion toCompanion(bool nullToAbsent) {
    return RecordsCompanion(
      id: Value(id),
      shop: Value(shop),
      note: Value(note),
      outcome: Value(outcome),
      photo: photo == null && nullToAbsent
          ? const Value.absent()
          : Value(photo),
      created: Value(created),
      dueAt: dueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dueAt),
      attempts: Value(attempts),
      problem: Value(problem),
      receipt: receipt == null && nullToAbsent
          ? const Value.absent()
          : Value(receipt),
      acknowledged: acknowledged == null && nullToAbsent
          ? const Value.absent()
          : Value(acknowledged),
    );
  }

  factory Record.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Record(
      id: serializer.fromJson<String>(json['id']),
      shop: serializer.fromJson<String>(json['shop']),
      note: serializer.fromJson<String>(json['note']),
      outcome: serializer.fromJson<String>(json['outcome']),
      photo: serializer.fromJson<Uint8List?>(json['photo']),
      created: serializer.fromJson<int>(json['created']),
      dueAt: serializer.fromJson<int?>(json['dueAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
      problem: serializer.fromJson<String>(json['problem']),
      receipt: serializer.fromJson<String?>(json['receipt']),
      acknowledged: serializer.fromJson<int?>(json['acknowledged']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shop': serializer.toJson<String>(shop),
      'note': serializer.toJson<String>(note),
      'outcome': serializer.toJson<String>(outcome),
      'photo': serializer.toJson<Uint8List?>(photo),
      'created': serializer.toJson<int>(created),
      'dueAt': serializer.toJson<int?>(dueAt),
      'attempts': serializer.toJson<int>(attempts),
      'problem': serializer.toJson<String>(problem),
      'receipt': serializer.toJson<String?>(receipt),
      'acknowledged': serializer.toJson<int?>(acknowledged),
    };
  }

  Record copyWith({
    String? id,
    String? shop,
    String? note,
    String? outcome,
    Value<Uint8List?> photo = const Value.absent(),
    int? created,
    Value<int?> dueAt = const Value.absent(),
    int? attempts,
    String? problem,
    Value<String?> receipt = const Value.absent(),
    Value<int?> acknowledged = const Value.absent(),
  }) => Record(
    id: id ?? this.id,
    shop: shop ?? this.shop,
    note: note ?? this.note,
    outcome: outcome ?? this.outcome,
    photo: photo.present ? photo.value : this.photo,
    created: created ?? this.created,
    dueAt: dueAt.present ? dueAt.value : this.dueAt,
    attempts: attempts ?? this.attempts,
    problem: problem ?? this.problem,
    receipt: receipt.present ? receipt.value : this.receipt,
    acknowledged: acknowledged.present ? acknowledged.value : this.acknowledged,
  );
  Record copyWithCompanion(RecordsCompanion data) {
    return Record(
      id: data.id.present ? data.id.value : this.id,
      shop: data.shop.present ? data.shop.value : this.shop,
      note: data.note.present ? data.note.value : this.note,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      photo: data.photo.present ? data.photo.value : this.photo,
      created: data.created.present ? data.created.value : this.created,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      problem: data.problem.present ? data.problem.value : this.problem,
      receipt: data.receipt.present ? data.receipt.value : this.receipt,
      acknowledged: data.acknowledged.present
          ? data.acknowledged.value
          : this.acknowledged,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Record(')
          ..write('id: $id, ')
          ..write('shop: $shop, ')
          ..write('note: $note, ')
          ..write('outcome: $outcome, ')
          ..write('photo: $photo, ')
          ..write('created: $created, ')
          ..write('dueAt: $dueAt, ')
          ..write('attempts: $attempts, ')
          ..write('problem: $problem, ')
          ..write('receipt: $receipt, ')
          ..write('acknowledged: $acknowledged')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    shop,
    note,
    outcome,
    $driftBlobEquality.hash(photo),
    created,
    dueAt,
    attempts,
    problem,
    receipt,
    acknowledged,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Record &&
          other.id == this.id &&
          other.shop == this.shop &&
          other.note == this.note &&
          other.outcome == this.outcome &&
          $driftBlobEquality.equals(other.photo, this.photo) &&
          other.created == this.created &&
          other.dueAt == this.dueAt &&
          other.attempts == this.attempts &&
          other.problem == this.problem &&
          other.receipt == this.receipt &&
          other.acknowledged == this.acknowledged);
}

class RecordsCompanion extends UpdateCompanion<Record> {
  final Value<String> id;
  final Value<String> shop;
  final Value<String> note;
  final Value<String> outcome;
  final Value<Uint8List?> photo;
  final Value<int> created;
  final Value<int?> dueAt;
  final Value<int> attempts;
  final Value<String> problem;
  final Value<String?> receipt;
  final Value<int?> acknowledged;
  final Value<int> rowid;
  const RecordsCompanion({
    this.id = const Value.absent(),
    this.shop = const Value.absent(),
    this.note = const Value.absent(),
    this.outcome = const Value.absent(),
    this.photo = const Value.absent(),
    this.created = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.problem = const Value.absent(),
    this.receipt = const Value.absent(),
    this.acknowledged = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecordsCompanion.insert({
    required String id,
    required String shop,
    required String note,
    required String outcome,
    this.photo = const Value.absent(),
    required int created,
    this.dueAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.problem = const Value.absent(),
    this.receipt = const Value.absent(),
    this.acknowledged = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       shop = Value(shop),
       note = Value(note),
       outcome = Value(outcome),
       created = Value(created);
  static Insertable<Record> custom({
    Expression<String>? id,
    Expression<String>? shop,
    Expression<String>? note,
    Expression<String>? outcome,
    Expression<Uint8List>? photo,
    Expression<int>? created,
    Expression<int>? dueAt,
    Expression<int>? attempts,
    Expression<String>? problem,
    Expression<String>? receipt,
    Expression<int>? acknowledged,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shop != null) 'shop': shop,
      if (note != null) 'note': note,
      if (outcome != null) 'outcome': outcome,
      if (photo != null) 'photo': photo,
      if (created != null) 'created': created,
      if (dueAt != null) 'due_at': dueAt,
      if (attempts != null) 'attempts': attempts,
      if (problem != null) 'problem': problem,
      if (receipt != null) 'receipt': receipt,
      if (acknowledged != null) 'acknowledged': acknowledged,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? shop,
    Value<String>? note,
    Value<String>? outcome,
    Value<Uint8List?>? photo,
    Value<int>? created,
    Value<int?>? dueAt,
    Value<int>? attempts,
    Value<String>? problem,
    Value<String?>? receipt,
    Value<int?>? acknowledged,
    Value<int>? rowid,
  }) {
    return RecordsCompanion(
      id: id ?? this.id,
      shop: shop ?? this.shop,
      note: note ?? this.note,
      outcome: outcome ?? this.outcome,
      photo: photo ?? this.photo,
      created: created ?? this.created,
      dueAt: dueAt ?? this.dueAt,
      attempts: attempts ?? this.attempts,
      problem: problem ?? this.problem,
      receipt: receipt ?? this.receipt,
      acknowledged: acknowledged ?? this.acknowledged,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shop.present) {
      map['shop'] = Variable<String>(shop.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (photo.present) {
      map['photo'] = Variable<Uint8List>(photo.value);
    }
    if (created.present) {
      map['created'] = Variable<int>(created.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<int>(dueAt.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (problem.present) {
      map['problem'] = Variable<String>(problem.value);
    }
    if (receipt.present) {
      map['receipt'] = Variable<String>(receipt.value);
    }
    if (acknowledged.present) {
      map['acknowledged'] = Variable<int>(acknowledged.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordsCompanion(')
          ..write('id: $id, ')
          ..write('shop: $shop, ')
          ..write('note: $note, ')
          ..write('outcome: $outcome, ')
          ..write('photo: $photo, ')
          ..write('created: $created, ')
          ..write('dueAt: $dueAt, ')
          ..write('attempts: $attempts, ')
          ..write('problem: $problem, ')
          ..write('receipt: $receipt, ')
          ..write('acknowledged: $acknowledged, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DraftsTable extends Drafts with TableInfo<$DraftsTable, Draft> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shopMeta = const VerificationMeta('shop');
  @override
  late final GeneratedColumn<String> shop = GeneratedColumn<String>(
    'shop',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoMeta = const VerificationMeta('photo');
  @override
  late final GeneratedColumn<Uint8List> photo = GeneratedColumn<Uint8List>(
    'photo',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [slot, id, shop, note, outcome, photo];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Draft> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shop')) {
      context.handle(
        _shopMeta,
        shop.isAcceptableOrUnknown(data['shop']!, _shopMeta),
      );
    } else if (isInserting) {
      context.missing(_shopMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    } else if (isInserting) {
      context.missing(_outcomeMeta);
    }
    if (data.containsKey('photo')) {
      context.handle(
        _photoMeta,
        photo.isAcceptableOrUnknown(data['photo']!, _photoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {slot};
  @override
  Draft map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Draft(
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      shop: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      )!,
      photo: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}photo'],
      ),
    );
  }

  @override
  $DraftsTable createAlias(String alias) {
    return $DraftsTable(attachedDatabase, alias);
  }
}

class Draft extends DataClass implements Insertable<Draft> {
  final int slot;
  final String id;
  final String shop;
  final String note;
  final String outcome;
  final Uint8List? photo;
  const Draft({
    required this.slot,
    required this.id,
    required this.shop,
    required this.note,
    required this.outcome,
    this.photo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['slot'] = Variable<int>(slot);
    map['id'] = Variable<String>(id);
    map['shop'] = Variable<String>(shop);
    map['note'] = Variable<String>(note);
    map['outcome'] = Variable<String>(outcome);
    if (!nullToAbsent || photo != null) {
      map['photo'] = Variable<Uint8List>(photo);
    }
    return map;
  }

  DraftsCompanion toCompanion(bool nullToAbsent) {
    return DraftsCompanion(
      slot: Value(slot),
      id: Value(id),
      shop: Value(shop),
      note: Value(note),
      outcome: Value(outcome),
      photo: photo == null && nullToAbsent
          ? const Value.absent()
          : Value(photo),
    );
  }

  factory Draft.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Draft(
      slot: serializer.fromJson<int>(json['slot']),
      id: serializer.fromJson<String>(json['id']),
      shop: serializer.fromJson<String>(json['shop']),
      note: serializer.fromJson<String>(json['note']),
      outcome: serializer.fromJson<String>(json['outcome']),
      photo: serializer.fromJson<Uint8List?>(json['photo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'slot': serializer.toJson<int>(slot),
      'id': serializer.toJson<String>(id),
      'shop': serializer.toJson<String>(shop),
      'note': serializer.toJson<String>(note),
      'outcome': serializer.toJson<String>(outcome),
      'photo': serializer.toJson<Uint8List?>(photo),
    };
  }

  Draft copyWith({
    int? slot,
    String? id,
    String? shop,
    String? note,
    String? outcome,
    Value<Uint8List?> photo = const Value.absent(),
  }) => Draft(
    slot: slot ?? this.slot,
    id: id ?? this.id,
    shop: shop ?? this.shop,
    note: note ?? this.note,
    outcome: outcome ?? this.outcome,
    photo: photo.present ? photo.value : this.photo,
  );
  Draft copyWithCompanion(DraftsCompanion data) {
    return Draft(
      slot: data.slot.present ? data.slot.value : this.slot,
      id: data.id.present ? data.id.value : this.id,
      shop: data.shop.present ? data.shop.value : this.shop,
      note: data.note.present ? data.note.value : this.note,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      photo: data.photo.present ? data.photo.value : this.photo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Draft(')
          ..write('slot: $slot, ')
          ..write('id: $id, ')
          ..write('shop: $shop, ')
          ..write('note: $note, ')
          ..write('outcome: $outcome, ')
          ..write('photo: $photo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    slot,
    id,
    shop,
    note,
    outcome,
    $driftBlobEquality.hash(photo),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Draft &&
          other.slot == this.slot &&
          other.id == this.id &&
          other.shop == this.shop &&
          other.note == this.note &&
          other.outcome == this.outcome &&
          $driftBlobEquality.equals(other.photo, this.photo));
}

class DraftsCompanion extends UpdateCompanion<Draft> {
  final Value<int> slot;
  final Value<String> id;
  final Value<String> shop;
  final Value<String> note;
  final Value<String> outcome;
  final Value<Uint8List?> photo;
  const DraftsCompanion({
    this.slot = const Value.absent(),
    this.id = const Value.absent(),
    this.shop = const Value.absent(),
    this.note = const Value.absent(),
    this.outcome = const Value.absent(),
    this.photo = const Value.absent(),
  });
  DraftsCompanion.insert({
    this.slot = const Value.absent(),
    required String id,
    required String shop,
    required String note,
    required String outcome,
    this.photo = const Value.absent(),
  }) : id = Value(id),
       shop = Value(shop),
       note = Value(note),
       outcome = Value(outcome);
  static Insertable<Draft> custom({
    Expression<int>? slot,
    Expression<String>? id,
    Expression<String>? shop,
    Expression<String>? note,
    Expression<String>? outcome,
    Expression<Uint8List>? photo,
  }) {
    return RawValuesInsertable({
      if (slot != null) 'slot': slot,
      if (id != null) 'id': id,
      if (shop != null) 'shop': shop,
      if (note != null) 'note': note,
      if (outcome != null) 'outcome': outcome,
      if (photo != null) 'photo': photo,
    });
  }

  DraftsCompanion copyWith({
    Value<int>? slot,
    Value<String>? id,
    Value<String>? shop,
    Value<String>? note,
    Value<String>? outcome,
    Value<Uint8List?>? photo,
  }) {
    return DraftsCompanion(
      slot: slot ?? this.slot,
      id: id ?? this.id,
      shop: shop ?? this.shop,
      note: note ?? this.note,
      outcome: outcome ?? this.outcome,
      photo: photo ?? this.photo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shop.present) {
      map['shop'] = Variable<String>(shop.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (photo.present) {
      map['photo'] = Variable<Uint8List>(photo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftsCompanion(')
          ..write('slot: $slot, ')
          ..write('id: $id, ')
          ..write('shop: $shop, ')
          ..write('note: $note, ')
          ..write('outcome: $outcome, ')
          ..write('photo: $photo')
          ..write(')'))
        .toString();
  }
}

abstract class _$Store extends GeneratedDatabase {
  _$Store(QueryExecutor e) : super(e);
  $StoreManager get managers => $StoreManager(this);
  late final $RecordsTable records = $RecordsTable(this);
  late final $DraftsTable drafts = $DraftsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [records, drafts];
}

typedef $$RecordsTableCreateCompanionBuilder = RecordsCompanion Function({
  required String id,
  required String shop,
  required String note,
  required String outcome,
  Value<Uint8List?> photo,
  required int created,
  Value<int?> dueAt,
  Value<int> attempts,
  Value<String> problem,
  Value<String?> receipt,
  Value<int?> acknowledged,
  Value<int> rowid,
});
typedef $$RecordsTableUpdateCompanionBuilder = RecordsCompanion Function({
  Value<String> id,
  Value<String> shop,
  Value<String> note,
  Value<String> outcome,
  Value<Uint8List?> photo,
  Value<int> created,
  Value<int?> dueAt,
  Value<int> attempts,
  Value<String> problem,
  Value<String?> receipt,
  Value<int?> acknowledged,
  Value<int> rowid,
});

class $$RecordsTableFilterComposer extends Composer<_$Store, $RecordsTable> {
  $$RecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shop => $composableBuilder(
    column: $table.shop,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get photo => $composableBuilder(
    column: $table.photo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get problem => $composableBuilder(
    column: $table.problem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receipt => $composableBuilder(
    column: $table.receipt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get acknowledged => $composableBuilder(
    column: $table.acknowledged,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecordsTableOrderingComposer extends Composer<_$Store, $RecordsTable> {
  $$RecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shop => $composableBuilder(
    column: $table.shop,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get photo => $composableBuilder(
    column: $table.photo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get problem => $composableBuilder(
    column: $table.problem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receipt => $composableBuilder(
    column: $table.receipt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get acknowledged => $composableBuilder(
    column: $table.acknowledged,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecordsTableAnnotationComposer
    extends Composer<_$Store, $RecordsTable> {
  $$RecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get shop =>
      $composableBuilder(column: $table.shop, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<Uint8List> get photo =>
      $composableBuilder(column: $table.photo, builder: (column) => column);

  GeneratedColumn<int> get created =>
      $composableBuilder(column: $table.created, builder: (column) => column);

  GeneratedColumn<int> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get problem =>
      $composableBuilder(column: $table.problem, builder: (column) => column);

  GeneratedColumn<String> get receipt =>
      $composableBuilder(column: $table.receipt, builder: (column) => column);

  GeneratedColumn<int> get acknowledged => $composableBuilder(
    column: $table.acknowledged,
    builder: (column) => column,
  );
}

class $$RecordsTableTableManager
    extends
        RootTableManager<
          _$Store,
          $RecordsTable,
          Record,
          $$RecordsTableFilterComposer,
          $$RecordsTableOrderingComposer,
          $$RecordsTableAnnotationComposer,
          $$RecordsTableCreateCompanionBuilder,
          $$RecordsTableUpdateCompanionBuilder,
          (Record, BaseReferences<_$Store, $RecordsTable, Record>),
          Record,
          PrefetchHooks Function()
        > {
  $$RecordsTableTableManager(_$Store db, $RecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> shop = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> outcome = const Value.absent(),
                Value<Uint8List?> photo = const Value.absent(),
                Value<int> created = const Value.absent(),
                Value<int?> dueAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String> problem = const Value.absent(),
                Value<String?> receipt = const Value.absent(),
                Value<int?> acknowledged = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordsCompanion(
                id: id,
                shop: shop,
                note: note,
                outcome: outcome,
                photo: photo,
                created: created,
                dueAt: dueAt,
                attempts: attempts,
                problem: problem,
                receipt: receipt,
                acknowledged: acknowledged,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String shop,
                required String note,
                required String outcome,
                Value<Uint8List?> photo = const Value.absent(),
                required int created,
                Value<int?> dueAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String> problem = const Value.absent(),
                Value<String?> receipt = const Value.absent(),
                Value<int?> acknowledged = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordsCompanion.insert(
                id: id,
                shop: shop,
                note: note,
                outcome: outcome,
                photo: photo,
                created: created,
                dueAt: dueAt,
                attempts: attempts,
                problem: problem,
                receipt: receipt,
                acknowledged: acknowledged,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecordsTable, Record>(table),
                  BaseReferences<_$Store, $RecordsTable, Record>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$Store,
      $RecordsTable,
      Record,
      $$RecordsTableFilterComposer,
      $$RecordsTableOrderingComposer,
      $$RecordsTableAnnotationComposer,
      $$RecordsTableCreateCompanionBuilder,
      $$RecordsTableUpdateCompanionBuilder,
      (Record, BaseReferences<_$Store, $RecordsTable, Record>),
      Record,
      PrefetchHooks Function()
    >;
typedef $$DraftsTableCreateCompanionBuilder = DraftsCompanion Function({
  Value<int> slot,
  required String id,
  required String shop,
  required String note,
  required String outcome,
  Value<Uint8List?> photo,
});
typedef $$DraftsTableUpdateCompanionBuilder = DraftsCompanion Function({
  Value<int> slot,
  Value<String> id,
  Value<String> shop,
  Value<String> note,
  Value<String> outcome,
  Value<Uint8List?> photo,
});

class $$DraftsTableFilterComposer extends Composer<_$Store, $DraftsTable> {
  $$DraftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shop => $composableBuilder(
    column: $table.shop,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get photo => $composableBuilder(
    column: $table.photo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DraftsTableOrderingComposer extends Composer<_$Store, $DraftsTable> {
  $$DraftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shop => $composableBuilder(
    column: $table.shop,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get photo => $composableBuilder(
    column: $table.photo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DraftsTableAnnotationComposer extends Composer<_$Store, $DraftsTable> {
  $$DraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get shop =>
      $composableBuilder(column: $table.shop, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<Uint8List> get photo =>
      $composableBuilder(column: $table.photo, builder: (column) => column);
}

class $$DraftsTableTableManager
    extends
        RootTableManager<
          _$Store,
          $DraftsTable,
          Draft,
          $$DraftsTableFilterComposer,
          $$DraftsTableOrderingComposer,
          $$DraftsTableAnnotationComposer,
          $$DraftsTableCreateCompanionBuilder,
          $$DraftsTableUpdateCompanionBuilder,
          (Draft, BaseReferences<_$Store, $DraftsTable, Draft>),
          Draft,
          PrefetchHooks Function()
        > {
  $$DraftsTableTableManager(_$Store db, $DraftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> slot = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> shop = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> outcome = const Value.absent(),
                Value<Uint8List?> photo = const Value.absent(),
              }) => DraftsCompanion(
                slot: slot,
                id: id,
                shop: shop,
                note: note,
                outcome: outcome,
                photo: photo,
              ),
          createCompanionCallback:
              ({
                Value<int> slot = const Value.absent(),
                required String id,
                required String shop,
                required String note,
                required String outcome,
                Value<Uint8List?> photo = const Value.absent(),
              }) => DraftsCompanion.insert(
                slot: slot,
                id: id,
                shop: shop,
                note: note,
                outcome: outcome,
                photo: photo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DraftsTable, Draft>(table),
                  BaseReferences<_$Store, $DraftsTable, Draft>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$Store,
      $DraftsTable,
      Draft,
      $$DraftsTableFilterComposer,
      $$DraftsTableOrderingComposer,
      $$DraftsTableAnnotationComposer,
      $$DraftsTableCreateCompanionBuilder,
      $$DraftsTableUpdateCompanionBuilder,
      (Draft, BaseReferences<_$Store, $DraftsTable, Draft>),
      Draft,
      PrefetchHooks Function()
    >;

class $StoreManager {
  final _$Store _db;
  $StoreManager(this._db);
  $$RecordsTableTableManager get records =>
      $$RecordsTableTableManager(_db, _db.records);
  $$DraftsTableTableManager get drafts =>
      $$DraftsTableTableManager(_db, _db.drafts);
}
