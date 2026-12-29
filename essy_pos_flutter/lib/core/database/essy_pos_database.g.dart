// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'essy_pos_database.dart';

// ignore_for_file: type=lint
class $ShopsTable extends Shops with TableInfo<$ShopsTable, ShopRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShopsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _addressMeta =
      const VerificationMeta('address');
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
      'address', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _currencyCodeMeta =
      const VerificationMeta('currencyCode');
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
      'currency_code', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('LKR'));
  static const VerificationMeta _timezoneIdMeta =
      const VerificationMeta('timezoneId');
  @override
  late final GeneratedColumn<String> timezoneId = GeneratedColumn<String>(
      'timezone_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Asia/Colombo'));
  static const VerificationMeta _nextSaleSequenceMeta =
      const VerificationMeta('nextSaleSequence');
  @override
  late final GeneratedColumn<int> nextSaleSequence = GeneratedColumn<int>(
      'next_sale_sequence', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _inactivityLockSecondsMeta =
      const VerificationMeta('inactivityLockSeconds');
  @override
  late final GeneratedColumn<int> inactivityLockSeconds = GeneratedColumn<int>(
      'inactivity_lock_seconds', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(300));
  static const VerificationMeta _setupCompletedMeta =
      const VerificationMeta('setupCompleted');
  @override
  late final GeneratedColumn<bool> setupCompleted = GeneratedColumn<bool>(
      'setup_completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("setup_completed" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtEpochMsMeta =
      const VerificationMeta('createdAtEpochMs');
  @override
  late final GeneratedColumn<int> createdAtEpochMs = GeneratedColumn<int>(
      'created_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtEpochMsMeta =
      const VerificationMeta('updatedAtEpochMs');
  @override
  late final GeneratedColumn<int> updatedAtEpochMs = GeneratedColumn<int>(
      'updated_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        address,
        phone,
        currencyCode,
        timezoneId,
        nextSaleSequence,
        inactivityLockSeconds,
        setupCompleted,
        createdAtEpochMs,
        updatedAtEpochMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shops';
  @override
  VerificationContext validateIntegrity(Insertable<ShopRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('address')) {
      context.handle(_addressMeta,
          address.isAcceptableOrUnknown(data['address']!, _addressMeta));
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('currency_code')) {
      context.handle(
          _currencyCodeMeta,
          currencyCode.isAcceptableOrUnknown(
              data['currency_code']!, _currencyCodeMeta));
    }
    if (data.containsKey('timezone_id')) {
      context.handle(
          _timezoneIdMeta,
          timezoneId.isAcceptableOrUnknown(
              data['timezone_id']!, _timezoneIdMeta));
    }
    if (data.containsKey('next_sale_sequence')) {
      context.handle(
          _nextSaleSequenceMeta,
          nextSaleSequence.isAcceptableOrUnknown(
              data['next_sale_sequence']!, _nextSaleSequenceMeta));
    }
    if (data.containsKey('inactivity_lock_seconds')) {
      context.handle(
          _inactivityLockSecondsMeta,
          inactivityLockSeconds.isAcceptableOrUnknown(
              data['inactivity_lock_seconds']!, _inactivityLockSecondsMeta));
    }
    if (data.containsKey('setup_completed')) {
      context.handle(
          _setupCompletedMeta,
          setupCompleted.isAcceptableOrUnknown(
              data['setup_completed']!, _setupCompletedMeta));
    }
    if (data.containsKey('created_at_epoch_ms')) {
      context.handle(
          _createdAtEpochMsMeta,
          createdAtEpochMs.isAcceptableOrUnknown(
              data['created_at_epoch_ms']!, _createdAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtEpochMsMeta);
    }
    if (data.containsKey('updated_at_epoch_ms')) {
      context.handle(
          _updatedAtEpochMsMeta,
          updatedAtEpochMs.isAcceptableOrUnknown(
              data['updated_at_epoch_ms']!, _updatedAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_updatedAtEpochMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShopRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShopRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      address: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address']),
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      currencyCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency_code'])!,
      timezoneId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}timezone_id'])!,
      nextSaleSequence: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}next_sale_sequence'])!,
      inactivityLockSeconds: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}inactivity_lock_seconds'])!,
      setupCompleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}setup_completed'])!,
      createdAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}created_at_epoch_ms'])!,
      updatedAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}updated_at_epoch_ms'])!,
    );
  }

  @override
  $ShopsTable createAlias(String alias) {
    return $ShopsTable(attachedDatabase, alias);
  }
}

class ShopRow extends DataClass implements Insertable<ShopRow> {
  final String id;
  final String name;
  final String? address;
  final String? phone;
  final String currencyCode;
  final String timezoneId;
  final int nextSaleSequence;
  final int inactivityLockSeconds;
  final bool setupCompleted;
  final int createdAtEpochMs;
  final int updatedAtEpochMs;
  const ShopRow(
      {required this.id,
      required this.name,
      this.address,
      this.phone,
      required this.currencyCode,
      required this.timezoneId,
      required this.nextSaleSequence,
      required this.inactivityLockSeconds,
      required this.setupCompleted,
      required this.createdAtEpochMs,
      required this.updatedAtEpochMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['currency_code'] = Variable<String>(currencyCode);
    map['timezone_id'] = Variable<String>(timezoneId);
    map['next_sale_sequence'] = Variable<int>(nextSaleSequence);
    map['inactivity_lock_seconds'] = Variable<int>(inactivityLockSeconds);
    map['setup_completed'] = Variable<bool>(setupCompleted);
    map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs);
    map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs);
    return map;
  }

  ShopsCompanion toCompanion(bool nullToAbsent) {
    return ShopsCompanion(
      id: Value(id),
      name: Value(name),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      currencyCode: Value(currencyCode),
      timezoneId: Value(timezoneId),
      nextSaleSequence: Value(nextSaleSequence),
      inactivityLockSeconds: Value(inactivityLockSeconds),
      setupCompleted: Value(setupCompleted),
      createdAtEpochMs: Value(createdAtEpochMs),
      updatedAtEpochMs: Value(updatedAtEpochMs),
    );
  }

  factory ShopRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShopRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      address: serializer.fromJson<String?>(json['address']),
      phone: serializer.fromJson<String?>(json['phone']),
      currencyCode: serializer.fromJson<String>(json['currencyCode']),
      timezoneId: serializer.fromJson<String>(json['timezoneId']),
      nextSaleSequence: serializer.fromJson<int>(json['nextSaleSequence']),
      inactivityLockSeconds:
          serializer.fromJson<int>(json['inactivityLockSeconds']),
      setupCompleted: serializer.fromJson<bool>(json['setupCompleted']),
      createdAtEpochMs: serializer.fromJson<int>(json['createdAtEpochMs']),
      updatedAtEpochMs: serializer.fromJson<int>(json['updatedAtEpochMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'address': serializer.toJson<String?>(address),
      'phone': serializer.toJson<String?>(phone),
      'currencyCode': serializer.toJson<String>(currencyCode),
      'timezoneId': serializer.toJson<String>(timezoneId),
      'nextSaleSequence': serializer.toJson<int>(nextSaleSequence),
      'inactivityLockSeconds': serializer.toJson<int>(inactivityLockSeconds),
      'setupCompleted': serializer.toJson<bool>(setupCompleted),
      'createdAtEpochMs': serializer.toJson<int>(createdAtEpochMs),
      'updatedAtEpochMs': serializer.toJson<int>(updatedAtEpochMs),
    };
  }

  ShopRow copyWith(
          {String? id,
          String? name,
          Value<String?> address = const Value.absent(),
          Value<String?> phone = const Value.absent(),
          String? currencyCode,
          String? timezoneId,
          int? nextSaleSequence,
          int? inactivityLockSeconds,
          bool? setupCompleted,
          int? createdAtEpochMs,
          int? updatedAtEpochMs}) =>
      ShopRow(
        id: id ?? this.id,
        name: name ?? this.name,
        address: address.present ? address.value : this.address,
        phone: phone.present ? phone.value : this.phone,
        currencyCode: currencyCode ?? this.currencyCode,
        timezoneId: timezoneId ?? this.timezoneId,
        nextSaleSequence: nextSaleSequence ?? this.nextSaleSequence,
        inactivityLockSeconds:
            inactivityLockSeconds ?? this.inactivityLockSeconds,
        setupCompleted: setupCompleted ?? this.setupCompleted,
        createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
        updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      );
  ShopRow copyWithCompanion(ShopsCompanion data) {
    return ShopRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      address: data.address.present ? data.address.value : this.address,
      phone: data.phone.present ? data.phone.value : this.phone,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      timezoneId:
          data.timezoneId.present ? data.timezoneId.value : this.timezoneId,
      nextSaleSequence: data.nextSaleSequence.present
          ? data.nextSaleSequence.value
          : this.nextSaleSequence,
      inactivityLockSeconds: data.inactivityLockSeconds.present
          ? data.inactivityLockSeconds.value
          : this.inactivityLockSeconds,
      setupCompleted: data.setupCompleted.present
          ? data.setupCompleted.value
          : this.setupCompleted,
      createdAtEpochMs: data.createdAtEpochMs.present
          ? data.createdAtEpochMs.value
          : this.createdAtEpochMs,
      updatedAtEpochMs: data.updatedAtEpochMs.present
          ? data.updatedAtEpochMs.value
          : this.updatedAtEpochMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShopRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('phone: $phone, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('nextSaleSequence: $nextSaleSequence, ')
          ..write('inactivityLockSeconds: $inactivityLockSeconds, ')
          ..write('setupCompleted: $setupCompleted, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      address,
      phone,
      currencyCode,
      timezoneId,
      nextSaleSequence,
      inactivityLockSeconds,
      setupCompleted,
      createdAtEpochMs,
      updatedAtEpochMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShopRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.address == this.address &&
          other.phone == this.phone &&
          other.currencyCode == this.currencyCode &&
          other.timezoneId == this.timezoneId &&
          other.nextSaleSequence == this.nextSaleSequence &&
          other.inactivityLockSeconds == this.inactivityLockSeconds &&
          other.setupCompleted == this.setupCompleted &&
          other.createdAtEpochMs == this.createdAtEpochMs &&
          other.updatedAtEpochMs == this.updatedAtEpochMs);
}

class ShopsCompanion extends UpdateCompanion<ShopRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> address;
  final Value<String?> phone;
  final Value<String> currencyCode;
  final Value<String> timezoneId;
  final Value<int> nextSaleSequence;
  final Value<int> inactivityLockSeconds;
  final Value<bool> setupCompleted;
  final Value<int> createdAtEpochMs;
  final Value<int> updatedAtEpochMs;
  final Value<int> rowid;
  const ShopsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.address = const Value.absent(),
    this.phone = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.timezoneId = const Value.absent(),
    this.nextSaleSequence = const Value.absent(),
    this.inactivityLockSeconds = const Value.absent(),
    this.setupCompleted = const Value.absent(),
    this.createdAtEpochMs = const Value.absent(),
    this.updatedAtEpochMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShopsCompanion.insert({
    required String id,
    required String name,
    this.address = const Value.absent(),
    this.phone = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.timezoneId = const Value.absent(),
    this.nextSaleSequence = const Value.absent(),
    this.inactivityLockSeconds = const Value.absent(),
    this.setupCompleted = const Value.absent(),
    required int createdAtEpochMs,
    required int updatedAtEpochMs,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        createdAtEpochMs = Value(createdAtEpochMs),
        updatedAtEpochMs = Value(updatedAtEpochMs);
  static Insertable<ShopRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? address,
    Expression<String>? phone,
    Expression<String>? currencyCode,
    Expression<String>? timezoneId,
    Expression<int>? nextSaleSequence,
    Expression<int>? inactivityLockSeconds,
    Expression<bool>? setupCompleted,
    Expression<int>? createdAtEpochMs,
    Expression<int>? updatedAtEpochMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (address != null) 'address': address,
      if (phone != null) 'phone': phone,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (timezoneId != null) 'timezone_id': timezoneId,
      if (nextSaleSequence != null) 'next_sale_sequence': nextSaleSequence,
      if (inactivityLockSeconds != null)
        'inactivity_lock_seconds': inactivityLockSeconds,
      if (setupCompleted != null) 'setup_completed': setupCompleted,
      if (createdAtEpochMs != null) 'created_at_epoch_ms': createdAtEpochMs,
      if (updatedAtEpochMs != null) 'updated_at_epoch_ms': updatedAtEpochMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShopsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String?>? address,
      Value<String?>? phone,
      Value<String>? currencyCode,
      Value<String>? timezoneId,
      Value<int>? nextSaleSequence,
      Value<int>? inactivityLockSeconds,
      Value<bool>? setupCompleted,
      Value<int>? createdAtEpochMs,
      Value<int>? updatedAtEpochMs,
      Value<int>? rowid}) {
    return ShopsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      currencyCode: currencyCode ?? this.currencyCode,
      timezoneId: timezoneId ?? this.timezoneId,
      nextSaleSequence: nextSaleSequence ?? this.nextSaleSequence,
      inactivityLockSeconds:
          inactivityLockSeconds ?? this.inactivityLockSeconds,
      setupCompleted: setupCompleted ?? this.setupCompleted,
      createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (timezoneId.present) {
      map['timezone_id'] = Variable<String>(timezoneId.value);
    }
    if (nextSaleSequence.present) {
      map['next_sale_sequence'] = Variable<int>(nextSaleSequence.value);
    }
    if (inactivityLockSeconds.present) {
      map['inactivity_lock_seconds'] =
          Variable<int>(inactivityLockSeconds.value);
    }
    if (setupCompleted.present) {
      map['setup_completed'] = Variable<bool>(setupCompleted.value);
    }
    if (createdAtEpochMs.present) {
      map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs.value);
    }
    if (updatedAtEpochMs.present) {
      map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShopsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('phone: $phone, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('nextSaleSequence: $nextSaleSequence, ')
          ..write('inactivityLockSeconds: $inactivityLockSeconds, ')
          ..write('setupCompleted: $setupCompleted, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UsersTable extends Users with TableInfo<$UsersTable, UserRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fullNameMeta =
      const VerificationMeta('fullName');
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
      'full_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _phoneOrUsernameMeta =
      const VerificationMeta('phoneOrUsername');
  @override
  late final GeneratedColumn<String> phoneOrUsername = GeneratedColumn<String>(
      'phone_or_username', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pinHashMeta =
      const VerificationMeta('pinHash');
  @override
  late final GeneratedColumn<String> pinHash = GeneratedColumn<String>(
      'pin_hash', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _passwordHashMeta =
      const VerificationMeta('passwordHash');
  @override
  late final GeneratedColumn<String> passwordHash = GeneratedColumn<String>(
      'password_hash', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _failedPinAttemptsMeta =
      const VerificationMeta('failedPinAttempts');
  @override
  late final GeneratedColumn<int> failedPinAttempts = GeneratedColumn<int>(
      'failed_pin_attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _pinLockedUntilEpochMsMeta =
      const VerificationMeta('pinLockedUntilEpochMs');
  @override
  late final GeneratedColumn<int> pinLockedUntilEpochMs = GeneratedColumn<int>(
      'pin_locked_until_epoch_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _pinUpdatedAtEpochMsMeta =
      const VerificationMeta('pinUpdatedAtEpochMs');
  @override
  late final GeneratedColumn<int> pinUpdatedAtEpochMs = GeneratedColumn<int>(
      'pin_updated_at_epoch_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtEpochMsMeta =
      const VerificationMeta('createdAtEpochMs');
  @override
  late final GeneratedColumn<int> createdAtEpochMs = GeneratedColumn<int>(
      'created_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        fullName,
        phoneOrUsername,
        pinHash,
        passwordHash,
        isActive,
        failedPinAttempts,
        pinLockedUntilEpochMs,
        pinUpdatedAtEpochMs,
        createdAtEpochMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(Insertable<UserRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('full_name')) {
      context.handle(_fullNameMeta,
          fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta));
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('phone_or_username')) {
      context.handle(
          _phoneOrUsernameMeta,
          phoneOrUsername.isAcceptableOrUnknown(
              data['phone_or_username']!, _phoneOrUsernameMeta));
    } else if (isInserting) {
      context.missing(_phoneOrUsernameMeta);
    }
    if (data.containsKey('pin_hash')) {
      context.handle(_pinHashMeta,
          pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta));
    } else if (isInserting) {
      context.missing(_pinHashMeta);
    }
    if (data.containsKey('password_hash')) {
      context.handle(
          _passwordHashMeta,
          passwordHash.isAcceptableOrUnknown(
              data['password_hash']!, _passwordHashMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('failed_pin_attempts')) {
      context.handle(
          _failedPinAttemptsMeta,
          failedPinAttempts.isAcceptableOrUnknown(
              data['failed_pin_attempts']!, _failedPinAttemptsMeta));
    }
    if (data.containsKey('pin_locked_until_epoch_ms')) {
      context.handle(
          _pinLockedUntilEpochMsMeta,
          pinLockedUntilEpochMs.isAcceptableOrUnknown(
              data['pin_locked_until_epoch_ms']!, _pinLockedUntilEpochMsMeta));
    }
    if (data.containsKey('pin_updated_at_epoch_ms')) {
      context.handle(
          _pinUpdatedAtEpochMsMeta,
          pinUpdatedAtEpochMs.isAcceptableOrUnknown(
              data['pin_updated_at_epoch_ms']!, _pinUpdatedAtEpochMsMeta));
    }
    if (data.containsKey('created_at_epoch_ms')) {
      context.handle(
          _createdAtEpochMsMeta,
          createdAtEpochMs.isAcceptableOrUnknown(
              data['created_at_epoch_ms']!, _createdAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtEpochMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      fullName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}full_name'])!,
      phoneOrUsername: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}phone_or_username'])!,
      pinHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}pin_hash'])!,
      passwordHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}password_hash']),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      failedPinAttempts: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}failed_pin_attempts'])!,
      pinLockedUntilEpochMs: attachedDatabase.typeMapping.read(DriftSqlType.int,
          data['${effectivePrefix}pin_locked_until_epoch_ms']),
      pinUpdatedAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}pin_updated_at_epoch_ms']),
      createdAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}created_at_epoch_ms'])!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class UserRow extends DataClass implements Insertable<UserRow> {
  final String id;
  final String fullName;
  final String phoneOrUsername;
  final String pinHash;
  final String? passwordHash;
  final bool isActive;
  final int failedPinAttempts;
  final int? pinLockedUntilEpochMs;
  final int? pinUpdatedAtEpochMs;
  final int createdAtEpochMs;
  const UserRow(
      {required this.id,
      required this.fullName,
      required this.phoneOrUsername,
      required this.pinHash,
      this.passwordHash,
      required this.isActive,
      required this.failedPinAttempts,
      this.pinLockedUntilEpochMs,
      this.pinUpdatedAtEpochMs,
      required this.createdAtEpochMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['full_name'] = Variable<String>(fullName);
    map['phone_or_username'] = Variable<String>(phoneOrUsername);
    map['pin_hash'] = Variable<String>(pinHash);
    if (!nullToAbsent || passwordHash != null) {
      map['password_hash'] = Variable<String>(passwordHash);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['failed_pin_attempts'] = Variable<int>(failedPinAttempts);
    if (!nullToAbsent || pinLockedUntilEpochMs != null) {
      map['pin_locked_until_epoch_ms'] = Variable<int>(pinLockedUntilEpochMs);
    }
    if (!nullToAbsent || pinUpdatedAtEpochMs != null) {
      map['pin_updated_at_epoch_ms'] = Variable<int>(pinUpdatedAtEpochMs);
    }
    map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      fullName: Value(fullName),
      phoneOrUsername: Value(phoneOrUsername),
      pinHash: Value(pinHash),
      passwordHash: passwordHash == null && nullToAbsent
          ? const Value.absent()
          : Value(passwordHash),
      isActive: Value(isActive),
      failedPinAttempts: Value(failedPinAttempts),
      pinLockedUntilEpochMs: pinLockedUntilEpochMs == null && nullToAbsent
          ? const Value.absent()
          : Value(pinLockedUntilEpochMs),
      pinUpdatedAtEpochMs: pinUpdatedAtEpochMs == null && nullToAbsent
          ? const Value.absent()
          : Value(pinUpdatedAtEpochMs),
      createdAtEpochMs: Value(createdAtEpochMs),
    );
  }

  factory UserRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserRow(
      id: serializer.fromJson<String>(json['id']),
      fullName: serializer.fromJson<String>(json['fullName']),
      phoneOrUsername: serializer.fromJson<String>(json['phoneOrUsername']),
      pinHash: serializer.fromJson<String>(json['pinHash']),
      passwordHash: serializer.fromJson<String?>(json['passwordHash']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      failedPinAttempts: serializer.fromJson<int>(json['failedPinAttempts']),
      pinLockedUntilEpochMs:
          serializer.fromJson<int?>(json['pinLockedUntilEpochMs']),
      pinUpdatedAtEpochMs:
          serializer.fromJson<int?>(json['pinUpdatedAtEpochMs']),
      createdAtEpochMs: serializer.fromJson<int>(json['createdAtEpochMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fullName': serializer.toJson<String>(fullName),
      'phoneOrUsername': serializer.toJson<String>(phoneOrUsername),
      'pinHash': serializer.toJson<String>(pinHash),
      'passwordHash': serializer.toJson<String?>(passwordHash),
      'isActive': serializer.toJson<bool>(isActive),
      'failedPinAttempts': serializer.toJson<int>(failedPinAttempts),
      'pinLockedUntilEpochMs': serializer.toJson<int?>(pinLockedUntilEpochMs),
      'pinUpdatedAtEpochMs': serializer.toJson<int?>(pinUpdatedAtEpochMs),
      'createdAtEpochMs': serializer.toJson<int>(createdAtEpochMs),
    };
  }

  UserRow copyWith(
          {String? id,
          String? fullName,
          String? phoneOrUsername,
          String? pinHash,
          Value<String?> passwordHash = const Value.absent(),
          bool? isActive,
          int? failedPinAttempts,
          Value<int?> pinLockedUntilEpochMs = const Value.absent(),
          Value<int?> pinUpdatedAtEpochMs = const Value.absent(),
          int? createdAtEpochMs}) =>
      UserRow(
        id: id ?? this.id,
        fullName: fullName ?? this.fullName,
        phoneOrUsername: phoneOrUsername ?? this.phoneOrUsername,
        pinHash: pinHash ?? this.pinHash,
        passwordHash:
            passwordHash.present ? passwordHash.value : this.passwordHash,
        isActive: isActive ?? this.isActive,
        failedPinAttempts: failedPinAttempts ?? this.failedPinAttempts,
        pinLockedUntilEpochMs: pinLockedUntilEpochMs.present
            ? pinLockedUntilEpochMs.value
            : this.pinLockedUntilEpochMs,
        pinUpdatedAtEpochMs: pinUpdatedAtEpochMs.present
            ? pinUpdatedAtEpochMs.value
            : this.pinUpdatedAtEpochMs,
        createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      );
  UserRow copyWithCompanion(UsersCompanion data) {
    return UserRow(
      id: data.id.present ? data.id.value : this.id,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      phoneOrUsername: data.phoneOrUsername.present
          ? data.phoneOrUsername.value
          : this.phoneOrUsername,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      passwordHash: data.passwordHash.present
          ? data.passwordHash.value
          : this.passwordHash,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      failedPinAttempts: data.failedPinAttempts.present
          ? data.failedPinAttempts.value
          : this.failedPinAttempts,
      pinLockedUntilEpochMs: data.pinLockedUntilEpochMs.present
          ? data.pinLockedUntilEpochMs.value
          : this.pinLockedUntilEpochMs,
      pinUpdatedAtEpochMs: data.pinUpdatedAtEpochMs.present
          ? data.pinUpdatedAtEpochMs.value
          : this.pinUpdatedAtEpochMs,
      createdAtEpochMs: data.createdAtEpochMs.present
          ? data.createdAtEpochMs.value
          : this.createdAtEpochMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserRow(')
          ..write('id: $id, ')
          ..write('fullName: $fullName, ')
          ..write('phoneOrUsername: $phoneOrUsername, ')
          ..write('pinHash: $pinHash, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('isActive: $isActive, ')
          ..write('failedPinAttempts: $failedPinAttempts, ')
          ..write('pinLockedUntilEpochMs: $pinLockedUntilEpochMs, ')
          ..write('pinUpdatedAtEpochMs: $pinUpdatedAtEpochMs, ')
          ..write('createdAtEpochMs: $createdAtEpochMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      fullName,
      phoneOrUsername,
      pinHash,
      passwordHash,
      isActive,
      failedPinAttempts,
      pinLockedUntilEpochMs,
      pinUpdatedAtEpochMs,
      createdAtEpochMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserRow &&
          other.id == this.id &&
          other.fullName == this.fullName &&
          other.phoneOrUsername == this.phoneOrUsername &&
          other.pinHash == this.pinHash &&
          other.passwordHash == this.passwordHash &&
          other.isActive == this.isActive &&
          other.failedPinAttempts == this.failedPinAttempts &&
          other.pinLockedUntilEpochMs == this.pinLockedUntilEpochMs &&
          other.pinUpdatedAtEpochMs == this.pinUpdatedAtEpochMs &&
          other.createdAtEpochMs == this.createdAtEpochMs);
}

class UsersCompanion extends UpdateCompanion<UserRow> {
  final Value<String> id;
  final Value<String> fullName;
  final Value<String> phoneOrUsername;
  final Value<String> pinHash;
  final Value<String?> passwordHash;
  final Value<bool> isActive;
  final Value<int> failedPinAttempts;
  final Value<int?> pinLockedUntilEpochMs;
  final Value<int?> pinUpdatedAtEpochMs;
  final Value<int> createdAtEpochMs;
  final Value<int> rowid;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.fullName = const Value.absent(),
    this.phoneOrUsername = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.isActive = const Value.absent(),
    this.failedPinAttempts = const Value.absent(),
    this.pinLockedUntilEpochMs = const Value.absent(),
    this.pinUpdatedAtEpochMs = const Value.absent(),
    this.createdAtEpochMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String id,
    required String fullName,
    required String phoneOrUsername,
    required String pinHash,
    this.passwordHash = const Value.absent(),
    this.isActive = const Value.absent(),
    this.failedPinAttempts = const Value.absent(),
    this.pinLockedUntilEpochMs = const Value.absent(),
    this.pinUpdatedAtEpochMs = const Value.absent(),
    required int createdAtEpochMs,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        fullName = Value(fullName),
        phoneOrUsername = Value(phoneOrUsername),
        pinHash = Value(pinHash),
        createdAtEpochMs = Value(createdAtEpochMs);
  static Insertable<UserRow> custom({
    Expression<String>? id,
    Expression<String>? fullName,
    Expression<String>? phoneOrUsername,
    Expression<String>? pinHash,
    Expression<String>? passwordHash,
    Expression<bool>? isActive,
    Expression<int>? failedPinAttempts,
    Expression<int>? pinLockedUntilEpochMs,
    Expression<int>? pinUpdatedAtEpochMs,
    Expression<int>? createdAtEpochMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fullName != null) 'full_name': fullName,
      if (phoneOrUsername != null) 'phone_or_username': phoneOrUsername,
      if (pinHash != null) 'pin_hash': pinHash,
      if (passwordHash != null) 'password_hash': passwordHash,
      if (isActive != null) 'is_active': isActive,
      if (failedPinAttempts != null) 'failed_pin_attempts': failedPinAttempts,
      if (pinLockedUntilEpochMs != null)
        'pin_locked_until_epoch_ms': pinLockedUntilEpochMs,
      if (pinUpdatedAtEpochMs != null)
        'pin_updated_at_epoch_ms': pinUpdatedAtEpochMs,
      if (createdAtEpochMs != null) 'created_at_epoch_ms': createdAtEpochMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith(
      {Value<String>? id,
      Value<String>? fullName,
      Value<String>? phoneOrUsername,
      Value<String>? pinHash,
      Value<String?>? passwordHash,
      Value<bool>? isActive,
      Value<int>? failedPinAttempts,
      Value<int?>? pinLockedUntilEpochMs,
      Value<int?>? pinUpdatedAtEpochMs,
      Value<int>? createdAtEpochMs,
      Value<int>? rowid}) {
    return UsersCompanion(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phoneOrUsername: phoneOrUsername ?? this.phoneOrUsername,
      pinHash: pinHash ?? this.pinHash,
      passwordHash: passwordHash ?? this.passwordHash,
      isActive: isActive ?? this.isActive,
      failedPinAttempts: failedPinAttempts ?? this.failedPinAttempts,
      pinLockedUntilEpochMs:
          pinLockedUntilEpochMs ?? this.pinLockedUntilEpochMs,
      pinUpdatedAtEpochMs: pinUpdatedAtEpochMs ?? this.pinUpdatedAtEpochMs,
      createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (phoneOrUsername.present) {
      map['phone_or_username'] = Variable<String>(phoneOrUsername.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (passwordHash.present) {
      map['password_hash'] = Variable<String>(passwordHash.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (failedPinAttempts.present) {
      map['failed_pin_attempts'] = Variable<int>(failedPinAttempts.value);
    }
    if (pinLockedUntilEpochMs.present) {
      map['pin_locked_until_epoch_ms'] =
          Variable<int>(pinLockedUntilEpochMs.value);
    }
    if (pinUpdatedAtEpochMs.present) {
      map['pin_updated_at_epoch_ms'] = Variable<int>(pinUpdatedAtEpochMs.value);
    }
    if (createdAtEpochMs.present) {
      map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('fullName: $fullName, ')
          ..write('phoneOrUsername: $phoneOrUsername, ')
          ..write('pinHash: $pinHash, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('isActive: $isActive, ')
          ..write('failedPinAttempts: $failedPinAttempts, ')
          ..write('pinLockedUntilEpochMs: $pinLockedUntilEpochMs, ')
          ..write('pinUpdatedAtEpochMs: $pinUpdatedAtEpochMs, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShopMembersTable extends ShopMembers
    with TableInfo<$ShopMembersTable, ShopMemberRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShopMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
      'shop_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES shops (id) ON DELETE CASCADE'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES users (id) ON DELETE RESTRICT'));
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumnWithTypeConverter<UserRole, String> role =
      GeneratedColumn<String>('role', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<UserRole>($ShopMembersTable.$converterrole);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _failedPinAttemptsMeta =
      const VerificationMeta('failedPinAttempts');
  @override
  late final GeneratedColumn<int> failedPinAttempts = GeneratedColumn<int>(
      'failed_pin_attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _pinLockedUntilEpochMsMeta =
      const VerificationMeta('pinLockedUntilEpochMs');
  @override
  late final GeneratedColumn<int> pinLockedUntilEpochMs = GeneratedColumn<int>(
      'pin_locked_until_epoch_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _pinUpdatedAtEpochMsMeta =
      const VerificationMeta('pinUpdatedAtEpochMs');
  @override
  late final GeneratedColumn<int> pinUpdatedAtEpochMs = GeneratedColumn<int>(
      'pin_updated_at_epoch_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtEpochMsMeta =
      const VerificationMeta('createdAtEpochMs');
  @override
  late final GeneratedColumn<int> createdAtEpochMs = GeneratedColumn<int>(
      'created_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        shopId,
        userId,
        role,
        isActive,
        failedPinAttempts,
        pinLockedUntilEpochMs,
        pinUpdatedAtEpochMs,
        createdAtEpochMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shop_members';
  @override
  VerificationContext validateIntegrity(Insertable<ShopMemberRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shop_id')) {
      context.handle(_shopIdMeta,
          shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta));
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    context.handle(_roleMeta, const VerificationResult.success());
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('failed_pin_attempts')) {
      context.handle(
          _failedPinAttemptsMeta,
          failedPinAttempts.isAcceptableOrUnknown(
              data['failed_pin_attempts']!, _failedPinAttemptsMeta));
    }
    if (data.containsKey('pin_locked_until_epoch_ms')) {
      context.handle(
          _pinLockedUntilEpochMsMeta,
          pinLockedUntilEpochMs.isAcceptableOrUnknown(
              data['pin_locked_until_epoch_ms']!, _pinLockedUntilEpochMsMeta));
    }
    if (data.containsKey('pin_updated_at_epoch_ms')) {
      context.handle(
          _pinUpdatedAtEpochMsMeta,
          pinUpdatedAtEpochMs.isAcceptableOrUnknown(
              data['pin_updated_at_epoch_ms']!, _pinUpdatedAtEpochMsMeta));
    }
    if (data.containsKey('created_at_epoch_ms')) {
      context.handle(
          _createdAtEpochMsMeta,
          createdAtEpochMs.isAcceptableOrUnknown(
              data['created_at_epoch_ms']!, _createdAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtEpochMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShopMemberRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShopMemberRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      shopId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shop_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      role: $ShopMembersTable.$converterrole.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      failedPinAttempts: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}failed_pin_attempts'])!,
      pinLockedUntilEpochMs: attachedDatabase.typeMapping.read(DriftSqlType.int,
          data['${effectivePrefix}pin_locked_until_epoch_ms']),
      pinUpdatedAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}pin_updated_at_epoch_ms']),
      createdAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}created_at_epoch_ms'])!,
    );
  }

  @override
  $ShopMembersTable createAlias(String alias) {
    return $ShopMembersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<UserRole, String, String> $converterrole =
      const EnumNameConverter<UserRole>(UserRole.values);
}

class ShopMemberRow extends DataClass implements Insertable<ShopMemberRow> {
  final String id;
  final String shopId;
  final String userId;
  final UserRole role;
  final bool isActive;
  final int failedPinAttempts;
  final int? pinLockedUntilEpochMs;
  final int? pinUpdatedAtEpochMs;
  final int createdAtEpochMs;
  const ShopMemberRow(
      {required this.id,
      required this.shopId,
      required this.userId,
      required this.role,
      required this.isActive,
      required this.failedPinAttempts,
      this.pinLockedUntilEpochMs,
      this.pinUpdatedAtEpochMs,
      required this.createdAtEpochMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shop_id'] = Variable<String>(shopId);
    map['user_id'] = Variable<String>(userId);
    {
      map['role'] =
          Variable<String>($ShopMembersTable.$converterrole.toSql(role));
    }
    map['is_active'] = Variable<bool>(isActive);
    map['failed_pin_attempts'] = Variable<int>(failedPinAttempts);
    if (!nullToAbsent || pinLockedUntilEpochMs != null) {
      map['pin_locked_until_epoch_ms'] = Variable<int>(pinLockedUntilEpochMs);
    }
    if (!nullToAbsent || pinUpdatedAtEpochMs != null) {
      map['pin_updated_at_epoch_ms'] = Variable<int>(pinUpdatedAtEpochMs);
    }
    map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs);
    return map;
  }

  ShopMembersCompanion toCompanion(bool nullToAbsent) {
    return ShopMembersCompanion(
      id: Value(id),
      shopId: Value(shopId),
      userId: Value(userId),
      role: Value(role),
      isActive: Value(isActive),
      failedPinAttempts: Value(failedPinAttempts),
      pinLockedUntilEpochMs: pinLockedUntilEpochMs == null && nullToAbsent
          ? const Value.absent()
          : Value(pinLockedUntilEpochMs),
      pinUpdatedAtEpochMs: pinUpdatedAtEpochMs == null && nullToAbsent
          ? const Value.absent()
          : Value(pinUpdatedAtEpochMs),
      createdAtEpochMs: Value(createdAtEpochMs),
    );
  }

  factory ShopMemberRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShopMemberRow(
      id: serializer.fromJson<String>(json['id']),
      shopId: serializer.fromJson<String>(json['shopId']),
      userId: serializer.fromJson<String>(json['userId']),
      role: $ShopMembersTable.$converterrole
          .fromJson(serializer.fromJson<String>(json['role'])),
      isActive: serializer.fromJson<bool>(json['isActive']),
      failedPinAttempts: serializer.fromJson<int>(json['failedPinAttempts']),
      pinLockedUntilEpochMs:
          serializer.fromJson<int?>(json['pinLockedUntilEpochMs']),
      pinUpdatedAtEpochMs:
          serializer.fromJson<int?>(json['pinUpdatedAtEpochMs']),
      createdAtEpochMs: serializer.fromJson<int>(json['createdAtEpochMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shopId': serializer.toJson<String>(shopId),
      'userId': serializer.toJson<String>(userId),
      'role': serializer
          .toJson<String>($ShopMembersTable.$converterrole.toJson(role)),
      'isActive': serializer.toJson<bool>(isActive),
      'failedPinAttempts': serializer.toJson<int>(failedPinAttempts),
      'pinLockedUntilEpochMs': serializer.toJson<int?>(pinLockedUntilEpochMs),
      'pinUpdatedAtEpochMs': serializer.toJson<int?>(pinUpdatedAtEpochMs),
      'createdAtEpochMs': serializer.toJson<int>(createdAtEpochMs),
    };
  }

  ShopMemberRow copyWith(
          {String? id,
          String? shopId,
          String? userId,
          UserRole? role,
          bool? isActive,
          int? failedPinAttempts,
          Value<int?> pinLockedUntilEpochMs = const Value.absent(),
          Value<int?> pinUpdatedAtEpochMs = const Value.absent(),
          int? createdAtEpochMs}) =>
      ShopMemberRow(
        id: id ?? this.id,
        shopId: shopId ?? this.shopId,
        userId: userId ?? this.userId,
        role: role ?? this.role,
        isActive: isActive ?? this.isActive,
        failedPinAttempts: failedPinAttempts ?? this.failedPinAttempts,
        pinLockedUntilEpochMs: pinLockedUntilEpochMs.present
            ? pinLockedUntilEpochMs.value
            : this.pinLockedUntilEpochMs,
        pinUpdatedAtEpochMs: pinUpdatedAtEpochMs.present
            ? pinUpdatedAtEpochMs.value
            : this.pinUpdatedAtEpochMs,
        createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      );
  ShopMemberRow copyWithCompanion(ShopMembersCompanion data) {
    return ShopMemberRow(
      id: data.id.present ? data.id.value : this.id,
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      userId: data.userId.present ? data.userId.value : this.userId,
      role: data.role.present ? data.role.value : this.role,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      failedPinAttempts: data.failedPinAttempts.present
          ? data.failedPinAttempts.value
          : this.failedPinAttempts,
      pinLockedUntilEpochMs: data.pinLockedUntilEpochMs.present
          ? data.pinLockedUntilEpochMs.value
          : this.pinLockedUntilEpochMs,
      pinUpdatedAtEpochMs: data.pinUpdatedAtEpochMs.present
          ? data.pinUpdatedAtEpochMs.value
          : this.pinUpdatedAtEpochMs,
      createdAtEpochMs: data.createdAtEpochMs.present
          ? data.createdAtEpochMs.value
          : this.createdAtEpochMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShopMemberRow(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('isActive: $isActive, ')
          ..write('failedPinAttempts: $failedPinAttempts, ')
          ..write('pinLockedUntilEpochMs: $pinLockedUntilEpochMs, ')
          ..write('pinUpdatedAtEpochMs: $pinUpdatedAtEpochMs, ')
          ..write('createdAtEpochMs: $createdAtEpochMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      shopId,
      userId,
      role,
      isActive,
      failedPinAttempts,
      pinLockedUntilEpochMs,
      pinUpdatedAtEpochMs,
      createdAtEpochMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShopMemberRow &&
          other.id == this.id &&
          other.shopId == this.shopId &&
          other.userId == this.userId &&
          other.role == this.role &&
          other.isActive == this.isActive &&
          other.failedPinAttempts == this.failedPinAttempts &&
          other.pinLockedUntilEpochMs == this.pinLockedUntilEpochMs &&
          other.pinUpdatedAtEpochMs == this.pinUpdatedAtEpochMs &&
          other.createdAtEpochMs == this.createdAtEpochMs);
}

class ShopMembersCompanion extends UpdateCompanion<ShopMemberRow> {
  final Value<String> id;
  final Value<String> shopId;
  final Value<String> userId;
  final Value<UserRole> role;
  final Value<bool> isActive;
  final Value<int> failedPinAttempts;
  final Value<int?> pinLockedUntilEpochMs;
  final Value<int?> pinUpdatedAtEpochMs;
  final Value<int> createdAtEpochMs;
  final Value<int> rowid;
  const ShopMembersCompanion({
    this.id = const Value.absent(),
    this.shopId = const Value.absent(),
    this.userId = const Value.absent(),
    this.role = const Value.absent(),
    this.isActive = const Value.absent(),
    this.failedPinAttempts = const Value.absent(),
    this.pinLockedUntilEpochMs = const Value.absent(),
    this.pinUpdatedAtEpochMs = const Value.absent(),
    this.createdAtEpochMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShopMembersCompanion.insert({
    required String id,
    required String shopId,
    required String userId,
    required UserRole role,
    this.isActive = const Value.absent(),
    this.failedPinAttempts = const Value.absent(),
    this.pinLockedUntilEpochMs = const Value.absent(),
    this.pinUpdatedAtEpochMs = const Value.absent(),
    required int createdAtEpochMs,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        shopId = Value(shopId),
        userId = Value(userId),
        role = Value(role),
        createdAtEpochMs = Value(createdAtEpochMs);
  static Insertable<ShopMemberRow> custom({
    Expression<String>? id,
    Expression<String>? shopId,
    Expression<String>? userId,
    Expression<String>? role,
    Expression<bool>? isActive,
    Expression<int>? failedPinAttempts,
    Expression<int>? pinLockedUntilEpochMs,
    Expression<int>? pinUpdatedAtEpochMs,
    Expression<int>? createdAtEpochMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shopId != null) 'shop_id': shopId,
      if (userId != null) 'user_id': userId,
      if (role != null) 'role': role,
      if (isActive != null) 'is_active': isActive,
      if (failedPinAttempts != null) 'failed_pin_attempts': failedPinAttempts,
      if (pinLockedUntilEpochMs != null)
        'pin_locked_until_epoch_ms': pinLockedUntilEpochMs,
      if (pinUpdatedAtEpochMs != null)
        'pin_updated_at_epoch_ms': pinUpdatedAtEpochMs,
      if (createdAtEpochMs != null) 'created_at_epoch_ms': createdAtEpochMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShopMembersCompanion copyWith(
      {Value<String>? id,
      Value<String>? shopId,
      Value<String>? userId,
      Value<UserRole>? role,
      Value<bool>? isActive,
      Value<int>? failedPinAttempts,
      Value<int?>? pinLockedUntilEpochMs,
      Value<int?>? pinUpdatedAtEpochMs,
      Value<int>? createdAtEpochMs,
      Value<int>? rowid}) {
    return ShopMembersCompanion(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      failedPinAttempts: failedPinAttempts ?? this.failedPinAttempts,
      pinLockedUntilEpochMs:
          pinLockedUntilEpochMs ?? this.pinLockedUntilEpochMs,
      pinUpdatedAtEpochMs: pinUpdatedAtEpochMs ?? this.pinUpdatedAtEpochMs,
      createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (role.present) {
      map['role'] =
          Variable<String>($ShopMembersTable.$converterrole.toSql(role.value));
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (failedPinAttempts.present) {
      map['failed_pin_attempts'] = Variable<int>(failedPinAttempts.value);
    }
    if (pinLockedUntilEpochMs.present) {
      map['pin_locked_until_epoch_ms'] =
          Variable<int>(pinLockedUntilEpochMs.value);
    }
    if (pinUpdatedAtEpochMs.present) {
      map['pin_updated_at_epoch_ms'] = Variable<int>(pinUpdatedAtEpochMs.value);
    }
    if (createdAtEpochMs.present) {
      map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShopMembersCompanion(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('isActive: $isActive, ')
          ..write('failedPinAttempts: $failedPinAttempts, ')
          ..write('pinLockedUntilEpochMs: $pinLockedUntilEpochMs, ')
          ..write('pinUpdatedAtEpochMs: $pinUpdatedAtEpochMs, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DevicesTable extends Devices with TableInfo<$DevicesTable, DeviceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DevicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
      'shop_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES shops (id) ON DELETE CASCADE'));
  static const VerificationMeta _deviceNameMeta =
      const VerificationMeta('deviceName');
  @override
  late final GeneratedColumn<String> deviceName = GeneratedColumn<String>(
      'device_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _deviceCodeMeta =
      const VerificationMeta('deviceCode');
  @override
  late final GeneratedColumn<String> deviceCode = GeneratedColumn<String>(
      'device_code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lastSyncedAtEpochMsMeta =
      const VerificationMeta('lastSyncedAtEpochMs');
  @override
  late final GeneratedColumn<int> lastSyncedAtEpochMs = GeneratedColumn<int>(
      'last_synced_at_epoch_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _registeredAtEpochMsMeta =
      const VerificationMeta('registeredAtEpochMs');
  @override
  late final GeneratedColumn<int> registeredAtEpochMs = GeneratedColumn<int>(
      'registered_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        shopId,
        deviceName,
        deviceCode,
        lastSyncedAtEpochMs,
        registeredAtEpochMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'devices';
  @override
  VerificationContext validateIntegrity(Insertable<DeviceRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shop_id')) {
      context.handle(_shopIdMeta,
          shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta));
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('device_name')) {
      context.handle(
          _deviceNameMeta,
          deviceName.isAcceptableOrUnknown(
              data['device_name']!, _deviceNameMeta));
    } else if (isInserting) {
      context.missing(_deviceNameMeta);
    }
    if (data.containsKey('device_code')) {
      context.handle(
          _deviceCodeMeta,
          deviceCode.isAcceptableOrUnknown(
              data['device_code']!, _deviceCodeMeta));
    } else if (isInserting) {
      context.missing(_deviceCodeMeta);
    }
    if (data.containsKey('last_synced_at_epoch_ms')) {
      context.handle(
          _lastSyncedAtEpochMsMeta,
          lastSyncedAtEpochMs.isAcceptableOrUnknown(
              data['last_synced_at_epoch_ms']!, _lastSyncedAtEpochMsMeta));
    }
    if (data.containsKey('registered_at_epoch_ms')) {
      context.handle(
          _registeredAtEpochMsMeta,
          registeredAtEpochMs.isAcceptableOrUnknown(
              data['registered_at_epoch_ms']!, _registeredAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_registeredAtEpochMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeviceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      shopId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shop_id'])!,
      deviceName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_name'])!,
      deviceCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_code'])!,
      lastSyncedAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}last_synced_at_epoch_ms']),
      registeredAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}registered_at_epoch_ms'])!,
    );
  }

  @override
  $DevicesTable createAlias(String alias) {
    return $DevicesTable(attachedDatabase, alias);
  }
}

class DeviceRow extends DataClass implements Insertable<DeviceRow> {
  final String id;
  final String shopId;
  final String deviceName;
  final String deviceCode;
  final int? lastSyncedAtEpochMs;
  final int registeredAtEpochMs;
  const DeviceRow(
      {required this.id,
      required this.shopId,
      required this.deviceName,
      required this.deviceCode,
      this.lastSyncedAtEpochMs,
      required this.registeredAtEpochMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shop_id'] = Variable<String>(shopId);
    map['device_name'] = Variable<String>(deviceName);
    map['device_code'] = Variable<String>(deviceCode);
    if (!nullToAbsent || lastSyncedAtEpochMs != null) {
      map['last_synced_at_epoch_ms'] = Variable<int>(lastSyncedAtEpochMs);
    }
    map['registered_at_epoch_ms'] = Variable<int>(registeredAtEpochMs);
    return map;
  }

  DevicesCompanion toCompanion(bool nullToAbsent) {
    return DevicesCompanion(
      id: Value(id),
      shopId: Value(shopId),
      deviceName: Value(deviceName),
      deviceCode: Value(deviceCode),
      lastSyncedAtEpochMs: lastSyncedAtEpochMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAtEpochMs),
      registeredAtEpochMs: Value(registeredAtEpochMs),
    );
  }

  factory DeviceRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceRow(
      id: serializer.fromJson<String>(json['id']),
      shopId: serializer.fromJson<String>(json['shopId']),
      deviceName: serializer.fromJson<String>(json['deviceName']),
      deviceCode: serializer.fromJson<String>(json['deviceCode']),
      lastSyncedAtEpochMs:
          serializer.fromJson<int?>(json['lastSyncedAtEpochMs']),
      registeredAtEpochMs:
          serializer.fromJson<int>(json['registeredAtEpochMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shopId': serializer.toJson<String>(shopId),
      'deviceName': serializer.toJson<String>(deviceName),
      'deviceCode': serializer.toJson<String>(deviceCode),
      'lastSyncedAtEpochMs': serializer.toJson<int?>(lastSyncedAtEpochMs),
      'registeredAtEpochMs': serializer.toJson<int>(registeredAtEpochMs),
    };
  }

  DeviceRow copyWith(
          {String? id,
          String? shopId,
          String? deviceName,
          String? deviceCode,
          Value<int?> lastSyncedAtEpochMs = const Value.absent(),
          int? registeredAtEpochMs}) =>
      DeviceRow(
        id: id ?? this.id,
        shopId: shopId ?? this.shopId,
        deviceName: deviceName ?? this.deviceName,
        deviceCode: deviceCode ?? this.deviceCode,
        lastSyncedAtEpochMs: lastSyncedAtEpochMs.present
            ? lastSyncedAtEpochMs.value
            : this.lastSyncedAtEpochMs,
        registeredAtEpochMs: registeredAtEpochMs ?? this.registeredAtEpochMs,
      );
  DeviceRow copyWithCompanion(DevicesCompanion data) {
    return DeviceRow(
      id: data.id.present ? data.id.value : this.id,
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      deviceName:
          data.deviceName.present ? data.deviceName.value : this.deviceName,
      deviceCode:
          data.deviceCode.present ? data.deviceCode.value : this.deviceCode,
      lastSyncedAtEpochMs: data.lastSyncedAtEpochMs.present
          ? data.lastSyncedAtEpochMs.value
          : this.lastSyncedAtEpochMs,
      registeredAtEpochMs: data.registeredAtEpochMs.present
          ? data.registeredAtEpochMs.value
          : this.registeredAtEpochMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeviceRow(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('deviceName: $deviceName, ')
          ..write('deviceCode: $deviceCode, ')
          ..write('lastSyncedAtEpochMs: $lastSyncedAtEpochMs, ')
          ..write('registeredAtEpochMs: $registeredAtEpochMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, shopId, deviceName, deviceCode,
      lastSyncedAtEpochMs, registeredAtEpochMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeviceRow &&
          other.id == this.id &&
          other.shopId == this.shopId &&
          other.deviceName == this.deviceName &&
          other.deviceCode == this.deviceCode &&
          other.lastSyncedAtEpochMs == this.lastSyncedAtEpochMs &&
          other.registeredAtEpochMs == this.registeredAtEpochMs);
}

class DevicesCompanion extends UpdateCompanion<DeviceRow> {
  final Value<String> id;
  final Value<String> shopId;
  final Value<String> deviceName;
  final Value<String> deviceCode;
  final Value<int?> lastSyncedAtEpochMs;
  final Value<int> registeredAtEpochMs;
  final Value<int> rowid;
  const DevicesCompanion({
    this.id = const Value.absent(),
    this.shopId = const Value.absent(),
    this.deviceName = const Value.absent(),
    this.deviceCode = const Value.absent(),
    this.lastSyncedAtEpochMs = const Value.absent(),
    this.registeredAtEpochMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DevicesCompanion.insert({
    required String id,
    required String shopId,
    required String deviceName,
    required String deviceCode,
    this.lastSyncedAtEpochMs = const Value.absent(),
    required int registeredAtEpochMs,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        shopId = Value(shopId),
        deviceName = Value(deviceName),
        deviceCode = Value(deviceCode),
        registeredAtEpochMs = Value(registeredAtEpochMs);
  static Insertable<DeviceRow> custom({
    Expression<String>? id,
    Expression<String>? shopId,
    Expression<String>? deviceName,
    Expression<String>? deviceCode,
    Expression<int>? lastSyncedAtEpochMs,
    Expression<int>? registeredAtEpochMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shopId != null) 'shop_id': shopId,
      if (deviceName != null) 'device_name': deviceName,
      if (deviceCode != null) 'device_code': deviceCode,
      if (lastSyncedAtEpochMs != null)
        'last_synced_at_epoch_ms': lastSyncedAtEpochMs,
      if (registeredAtEpochMs != null)
        'registered_at_epoch_ms': registeredAtEpochMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DevicesCompanion copyWith(
      {Value<String>? id,
      Value<String>? shopId,
      Value<String>? deviceName,
      Value<String>? deviceCode,
      Value<int?>? lastSyncedAtEpochMs,
      Value<int>? registeredAtEpochMs,
      Value<int>? rowid}) {
    return DevicesCompanion(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      deviceName: deviceName ?? this.deviceName,
      deviceCode: deviceCode ?? this.deviceCode,
      lastSyncedAtEpochMs: lastSyncedAtEpochMs ?? this.lastSyncedAtEpochMs,
      registeredAtEpochMs: registeredAtEpochMs ?? this.registeredAtEpochMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (deviceName.present) {
      map['device_name'] = Variable<String>(deviceName.value);
    }
    if (deviceCode.present) {
      map['device_code'] = Variable<String>(deviceCode.value);
    }
    if (lastSyncedAtEpochMs.present) {
      map['last_synced_at_epoch_ms'] = Variable<int>(lastSyncedAtEpochMs.value);
    }
    if (registeredAtEpochMs.present) {
      map['registered_at_epoch_ms'] = Variable<int>(registeredAtEpochMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DevicesCompanion(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('deviceName: $deviceName, ')
          ..write('deviceCode: $deviceCode, ')
          ..write('lastSyncedAtEpochMs: $lastSyncedAtEpochMs, ')
          ..write('registeredAtEpochMs: $registeredAtEpochMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, CategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
      'shop_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES shops (id) ON DELETE CASCADE'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _failedPinAttemptsMeta =
      const VerificationMeta('failedPinAttempts');
  @override
  late final GeneratedColumn<int> failedPinAttempts = GeneratedColumn<int>(
      'failed_pin_attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _pinLockedUntilEpochMsMeta =
      const VerificationMeta('pinLockedUntilEpochMs');
  @override
  late final GeneratedColumn<int> pinLockedUntilEpochMs = GeneratedColumn<int>(
      'pin_locked_until_epoch_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _pinUpdatedAtEpochMsMeta =
      const VerificationMeta('pinUpdatedAtEpochMs');
  @override
  late final GeneratedColumn<int> pinUpdatedAtEpochMs = GeneratedColumn<int>(
      'pin_updated_at_epoch_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtEpochMsMeta =
      const VerificationMeta('createdAtEpochMs');
  @override
  late final GeneratedColumn<int> createdAtEpochMs = GeneratedColumn<int>(
      'created_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtEpochMsMeta =
      const VerificationMeta('updatedAtEpochMs');
  @override
  late final GeneratedColumn<int> updatedAtEpochMs = GeneratedColumn<int>(
      'updated_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        shopId,
        name,
        sortOrder,
        isActive,
        failedPinAttempts,
        pinLockedUntilEpochMs,
        pinUpdatedAtEpochMs,
        createdAtEpochMs,
        updatedAtEpochMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(Insertable<CategoryRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shop_id')) {
      context.handle(_shopIdMeta,
          shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta));
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('failed_pin_attempts')) {
      context.handle(
          _failedPinAttemptsMeta,
          failedPinAttempts.isAcceptableOrUnknown(
              data['failed_pin_attempts']!, _failedPinAttemptsMeta));
    }
    if (data.containsKey('pin_locked_until_epoch_ms')) {
      context.handle(
          _pinLockedUntilEpochMsMeta,
          pinLockedUntilEpochMs.isAcceptableOrUnknown(
              data['pin_locked_until_epoch_ms']!, _pinLockedUntilEpochMsMeta));
    }
    if (data.containsKey('pin_updated_at_epoch_ms')) {
      context.handle(
          _pinUpdatedAtEpochMsMeta,
          pinUpdatedAtEpochMs.isAcceptableOrUnknown(
              data['pin_updated_at_epoch_ms']!, _pinUpdatedAtEpochMsMeta));
    }
    if (data.containsKey('created_at_epoch_ms')) {
      context.handle(
          _createdAtEpochMsMeta,
          createdAtEpochMs.isAcceptableOrUnknown(
              data['created_at_epoch_ms']!, _createdAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtEpochMsMeta);
    }
    if (data.containsKey('updated_at_epoch_ms')) {
      context.handle(
          _updatedAtEpochMsMeta,
          updatedAtEpochMs.isAcceptableOrUnknown(
              data['updated_at_epoch_ms']!, _updatedAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_updatedAtEpochMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      shopId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shop_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      failedPinAttempts: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}failed_pin_attempts'])!,
      pinLockedUntilEpochMs: attachedDatabase.typeMapping.read(DriftSqlType.int,
          data['${effectivePrefix}pin_locked_until_epoch_ms']),
      pinUpdatedAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}pin_updated_at_epoch_ms']),
      createdAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}created_at_epoch_ms'])!,
      updatedAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}updated_at_epoch_ms'])!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class CategoryRow extends DataClass implements Insertable<CategoryRow> {
  final String id;
  final String shopId;
  final String name;
  final int sortOrder;
  final bool isActive;
  final int failedPinAttempts;
  final int? pinLockedUntilEpochMs;
  final int? pinUpdatedAtEpochMs;
  final int createdAtEpochMs;
  final int updatedAtEpochMs;
  const CategoryRow(
      {required this.id,
      required this.shopId,
      required this.name,
      required this.sortOrder,
      required this.isActive,
      required this.failedPinAttempts,
      this.pinLockedUntilEpochMs,
      this.pinUpdatedAtEpochMs,
      required this.createdAtEpochMs,
      required this.updatedAtEpochMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shop_id'] = Variable<String>(shopId);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_active'] = Variable<bool>(isActive);
    map['failed_pin_attempts'] = Variable<int>(failedPinAttempts);
    if (!nullToAbsent || pinLockedUntilEpochMs != null) {
      map['pin_locked_until_epoch_ms'] = Variable<int>(pinLockedUntilEpochMs);
    }
    if (!nullToAbsent || pinUpdatedAtEpochMs != null) {
      map['pin_updated_at_epoch_ms'] = Variable<int>(pinUpdatedAtEpochMs);
    }
    map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs);
    map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      shopId: Value(shopId),
      name: Value(name),
      sortOrder: Value(sortOrder),
      isActive: Value(isActive),
      failedPinAttempts: Value(failedPinAttempts),
      pinLockedUntilEpochMs: pinLockedUntilEpochMs == null && nullToAbsent
          ? const Value.absent()
          : Value(pinLockedUntilEpochMs),
      pinUpdatedAtEpochMs: pinUpdatedAtEpochMs == null && nullToAbsent
          ? const Value.absent()
          : Value(pinUpdatedAtEpochMs),
      createdAtEpochMs: Value(createdAtEpochMs),
      updatedAtEpochMs: Value(updatedAtEpochMs),
    );
  }

  factory CategoryRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRow(
      id: serializer.fromJson<String>(json['id']),
      shopId: serializer.fromJson<String>(json['shopId']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      failedPinAttempts: serializer.fromJson<int>(json['failedPinAttempts']),
      pinLockedUntilEpochMs:
          serializer.fromJson<int?>(json['pinLockedUntilEpochMs']),
      pinUpdatedAtEpochMs:
          serializer.fromJson<int?>(json['pinUpdatedAtEpochMs']),
      createdAtEpochMs: serializer.fromJson<int>(json['createdAtEpochMs']),
      updatedAtEpochMs: serializer.fromJson<int>(json['updatedAtEpochMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shopId': serializer.toJson<String>(shopId),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isActive': serializer.toJson<bool>(isActive),
      'failedPinAttempts': serializer.toJson<int>(failedPinAttempts),
      'pinLockedUntilEpochMs': serializer.toJson<int?>(pinLockedUntilEpochMs),
      'pinUpdatedAtEpochMs': serializer.toJson<int?>(pinUpdatedAtEpochMs),
      'createdAtEpochMs': serializer.toJson<int>(createdAtEpochMs),
      'updatedAtEpochMs': serializer.toJson<int>(updatedAtEpochMs),
    };
  }

  CategoryRow copyWith(
          {String? id,
          String? shopId,
          String? name,
          int? sortOrder,
          bool? isActive,
          int? failedPinAttempts,
          Value<int?> pinLockedUntilEpochMs = const Value.absent(),
          Value<int?> pinUpdatedAtEpochMs = const Value.absent(),
          int? createdAtEpochMs,
          int? updatedAtEpochMs}) =>
      CategoryRow(
        id: id ?? this.id,
        shopId: shopId ?? this.shopId,
        name: name ?? this.name,
        sortOrder: sortOrder ?? this.sortOrder,
        isActive: isActive ?? this.isActive,
        failedPinAttempts: failedPinAttempts ?? this.failedPinAttempts,
        pinLockedUntilEpochMs: pinLockedUntilEpochMs.present
            ? pinLockedUntilEpochMs.value
            : this.pinLockedUntilEpochMs,
        pinUpdatedAtEpochMs: pinUpdatedAtEpochMs.present
            ? pinUpdatedAtEpochMs.value
            : this.pinUpdatedAtEpochMs,
        createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
        updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      );
  CategoryRow copyWithCompanion(CategoriesCompanion data) {
    return CategoryRow(
      id: data.id.present ? data.id.value : this.id,
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      failedPinAttempts: data.failedPinAttempts.present
          ? data.failedPinAttempts.value
          : this.failedPinAttempts,
      pinLockedUntilEpochMs: data.pinLockedUntilEpochMs.present
          ? data.pinLockedUntilEpochMs.value
          : this.pinLockedUntilEpochMs,
      pinUpdatedAtEpochMs: data.pinUpdatedAtEpochMs.present
          ? data.pinUpdatedAtEpochMs.value
          : this.pinUpdatedAtEpochMs,
      createdAtEpochMs: data.createdAtEpochMs.present
          ? data.createdAtEpochMs.value
          : this.createdAtEpochMs,
      updatedAtEpochMs: data.updatedAtEpochMs.present
          ? data.updatedAtEpochMs.value
          : this.updatedAtEpochMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRow(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isActive: $isActive, ')
          ..write('failedPinAttempts: $failedPinAttempts, ')
          ..write('pinLockedUntilEpochMs: $pinLockedUntilEpochMs, ')
          ..write('pinUpdatedAtEpochMs: $pinUpdatedAtEpochMs, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      shopId,
      name,
      sortOrder,
      isActive,
      failedPinAttempts,
      pinLockedUntilEpochMs,
      pinUpdatedAtEpochMs,
      createdAtEpochMs,
      updatedAtEpochMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRow &&
          other.id == this.id &&
          other.shopId == this.shopId &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.isActive == this.isActive &&
          other.failedPinAttempts == this.failedPinAttempts &&
          other.pinLockedUntilEpochMs == this.pinLockedUntilEpochMs &&
          other.pinUpdatedAtEpochMs == this.pinUpdatedAtEpochMs &&
          other.createdAtEpochMs == this.createdAtEpochMs &&
          other.updatedAtEpochMs == this.updatedAtEpochMs);
}

class CategoriesCompanion extends UpdateCompanion<CategoryRow> {
  final Value<String> id;
  final Value<String> shopId;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<bool> isActive;
  final Value<int> failedPinAttempts;
  final Value<int?> pinLockedUntilEpochMs;
  final Value<int?> pinUpdatedAtEpochMs;
  final Value<int> createdAtEpochMs;
  final Value<int> updatedAtEpochMs;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.shopId = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isActive = const Value.absent(),
    this.failedPinAttempts = const Value.absent(),
    this.pinLockedUntilEpochMs = const Value.absent(),
    this.pinUpdatedAtEpochMs = const Value.absent(),
    this.createdAtEpochMs = const Value.absent(),
    this.updatedAtEpochMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String shopId,
    required String name,
    this.sortOrder = const Value.absent(),
    this.isActive = const Value.absent(),
    this.failedPinAttempts = const Value.absent(),
    this.pinLockedUntilEpochMs = const Value.absent(),
    this.pinUpdatedAtEpochMs = const Value.absent(),
    required int createdAtEpochMs,
    required int updatedAtEpochMs,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        shopId = Value(shopId),
        name = Value(name),
        createdAtEpochMs = Value(createdAtEpochMs),
        updatedAtEpochMs = Value(updatedAtEpochMs);
  static Insertable<CategoryRow> custom({
    Expression<String>? id,
    Expression<String>? shopId,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<bool>? isActive,
    Expression<int>? failedPinAttempts,
    Expression<int>? pinLockedUntilEpochMs,
    Expression<int>? pinUpdatedAtEpochMs,
    Expression<int>? createdAtEpochMs,
    Expression<int>? updatedAtEpochMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shopId != null) 'shop_id': shopId,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isActive != null) 'is_active': isActive,
      if (failedPinAttempts != null) 'failed_pin_attempts': failedPinAttempts,
      if (pinLockedUntilEpochMs != null)
        'pin_locked_until_epoch_ms': pinLockedUntilEpochMs,
      if (pinUpdatedAtEpochMs != null)
        'pin_updated_at_epoch_ms': pinUpdatedAtEpochMs,
      if (createdAtEpochMs != null) 'created_at_epoch_ms': createdAtEpochMs,
      if (updatedAtEpochMs != null) 'updated_at_epoch_ms': updatedAtEpochMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith(
      {Value<String>? id,
      Value<String>? shopId,
      Value<String>? name,
      Value<int>? sortOrder,
      Value<bool>? isActive,
      Value<int>? failedPinAttempts,
      Value<int?>? pinLockedUntilEpochMs,
      Value<int?>? pinUpdatedAtEpochMs,
      Value<int>? createdAtEpochMs,
      Value<int>? updatedAtEpochMs,
      Value<int>? rowid}) {
    return CategoriesCompanion(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
      failedPinAttempts: failedPinAttempts ?? this.failedPinAttempts,
      pinLockedUntilEpochMs:
          pinLockedUntilEpochMs ?? this.pinLockedUntilEpochMs,
      pinUpdatedAtEpochMs: pinUpdatedAtEpochMs ?? this.pinUpdatedAtEpochMs,
      createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (failedPinAttempts.present) {
      map['failed_pin_attempts'] = Variable<int>(failedPinAttempts.value);
    }
    if (pinLockedUntilEpochMs.present) {
      map['pin_locked_until_epoch_ms'] =
          Variable<int>(pinLockedUntilEpochMs.value);
    }
    if (pinUpdatedAtEpochMs.present) {
      map['pin_updated_at_epoch_ms'] = Variable<int>(pinUpdatedAtEpochMs.value);
    }
    if (createdAtEpochMs.present) {
      map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs.value);
    }
    if (updatedAtEpochMs.present) {
      map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isActive: $isActive, ')
          ..write('failedPinAttempts: $failedPinAttempts, ')
          ..write('pinLockedUntilEpochMs: $pinLockedUntilEpochMs, ')
          ..write('pinUpdatedAtEpochMs: $pinUpdatedAtEpochMs, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductsTable extends Products
    with TableInfo<$ProductsTable, ProductRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
      'shop_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES shops (id) ON DELETE CASCADE'));
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES categories (id) ON DELETE SET NULL'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameSearchKeyMeta =
      const VerificationMeta('nameSearchKey');
  @override
  late final GeneratedColumn<String> nameSearchKey = GeneratedColumn<String>(
      'name_search_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _skuMeta = const VerificationMeta('sku');
  @override
  late final GeneratedColumn<String> sku = GeneratedColumn<String>(
      'sku', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _barcodeMeta =
      const VerificationMeta('barcode');
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
      'barcode', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _imageUrlMeta =
      const VerificationMeta('imageUrl');
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
      'image_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sellingPriceCentsMeta =
      const VerificationMeta('sellingPriceCents');
  @override
  late final GeneratedColumn<int> sellingPriceCents = GeneratedColumn<int>(
      'selling_price_cents', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _costPriceCentsMeta =
      const VerificationMeta('costPriceCents');
  @override
  late final GeneratedColumn<int> costPriceCents = GeneratedColumn<int>(
      'cost_price_cents', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _currentStockMilliMeta =
      const VerificationMeta('currentStockMilli');
  @override
  late final GeneratedColumn<int> currentStockMilli = GeneratedColumn<int>(
      'current_stock_milli', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _minStockMilliMeta =
      const VerificationMeta('minStockMilli');
  @override
  late final GeneratedColumn<int> minStockMilli = GeneratedColumn<int>(
      'min_stock_milli', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _unitTypeMeta =
      const VerificationMeta('unitType');
  @override
  late final GeneratedColumnWithTypeConverter<UnitType, String> unitType =
      GeneratedColumn<String>('unit_type', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('PCS'))
          .withConverter<UnitType>($ProductsTable.$converterunitType);
  static const VerificationMeta _salesCountMeta =
      const VerificationMeta('salesCount');
  @override
  late final GeneratedColumn<int> salesCount = GeneratedColumn<int>(
      'sales_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastSoldAtEpochMsMeta =
      const VerificationMeta('lastSoldAtEpochMs');
  @override
  late final GeneratedColumn<int> lastSoldAtEpochMs = GeneratedColumn<int>(
      'last_sold_at_epoch_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _failedPinAttemptsMeta =
      const VerificationMeta('failedPinAttempts');
  @override
  late final GeneratedColumn<int> failedPinAttempts = GeneratedColumn<int>(
      'failed_pin_attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _pinLockedUntilEpochMsMeta =
      const VerificationMeta('pinLockedUntilEpochMs');
  @override
  late final GeneratedColumn<int> pinLockedUntilEpochMs = GeneratedColumn<int>(
      'pin_locked_until_epoch_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _pinUpdatedAtEpochMsMeta =
      const VerificationMeta('pinUpdatedAtEpochMs');
  @override
  late final GeneratedColumn<int> pinUpdatedAtEpochMs = GeneratedColumn<int>(
      'pin_updated_at_epoch_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtEpochMsMeta =
      const VerificationMeta('createdAtEpochMs');
  @override
  late final GeneratedColumn<int> createdAtEpochMs = GeneratedColumn<int>(
      'created_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtEpochMsMeta =
      const VerificationMeta('updatedAtEpochMs');
  @override
  late final GeneratedColumn<int> updatedAtEpochMs = GeneratedColumn<int>(
      'updated_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        shopId,
        categoryId,
        name,
        nameSearchKey,
        sku,
        barcode,
        imageUrl,
        sellingPriceCents,
        costPriceCents,
        currentStockMilli,
        minStockMilli,
        unitType,
        salesCount,
        lastSoldAtEpochMs,
        isActive,
        failedPinAttempts,
        pinLockedUntilEpochMs,
        pinUpdatedAtEpochMs,
        createdAtEpochMs,
        updatedAtEpochMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(Insertable<ProductRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shop_id')) {
      context.handle(_shopIdMeta,
          shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta));
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('name_search_key')) {
      context.handle(
          _nameSearchKeyMeta,
          nameSearchKey.isAcceptableOrUnknown(
              data['name_search_key']!, _nameSearchKeyMeta));
    } else if (isInserting) {
      context.missing(_nameSearchKeyMeta);
    }
    if (data.containsKey('sku')) {
      context.handle(
          _skuMeta, sku.isAcceptableOrUnknown(data['sku']!, _skuMeta));
    }
    if (data.containsKey('barcode')) {
      context.handle(_barcodeMeta,
          barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta));
    }
    if (data.containsKey('image_url')) {
      context.handle(_imageUrlMeta,
          imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta));
    }
    if (data.containsKey('selling_price_cents')) {
      context.handle(
          _sellingPriceCentsMeta,
          sellingPriceCents.isAcceptableOrUnknown(
              data['selling_price_cents']!, _sellingPriceCentsMeta));
    } else if (isInserting) {
      context.missing(_sellingPriceCentsMeta);
    }
    if (data.containsKey('cost_price_cents')) {
      context.handle(
          _costPriceCentsMeta,
          costPriceCents.isAcceptableOrUnknown(
              data['cost_price_cents']!, _costPriceCentsMeta));
    }
    if (data.containsKey('current_stock_milli')) {
      context.handle(
          _currentStockMilliMeta,
          currentStockMilli.isAcceptableOrUnknown(
              data['current_stock_milli']!, _currentStockMilliMeta));
    } else if (isInserting) {
      context.missing(_currentStockMilliMeta);
    }
    if (data.containsKey('min_stock_milli')) {
      context.handle(
          _minStockMilliMeta,
          minStockMilli.isAcceptableOrUnknown(
              data['min_stock_milli']!, _minStockMilliMeta));
    } else if (isInserting) {
      context.missing(_minStockMilliMeta);
    }
    context.handle(_unitTypeMeta, const VerificationResult.success());
    if (data.containsKey('sales_count')) {
      context.handle(
          _salesCountMeta,
          salesCount.isAcceptableOrUnknown(
              data['sales_count']!, _salesCountMeta));
    }
    if (data.containsKey('last_sold_at_epoch_ms')) {
      context.handle(
          _lastSoldAtEpochMsMeta,
          lastSoldAtEpochMs.isAcceptableOrUnknown(
              data['last_sold_at_epoch_ms']!, _lastSoldAtEpochMsMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('failed_pin_attempts')) {
      context.handle(
          _failedPinAttemptsMeta,
          failedPinAttempts.isAcceptableOrUnknown(
              data['failed_pin_attempts']!, _failedPinAttemptsMeta));
    }
    if (data.containsKey('pin_locked_until_epoch_ms')) {
      context.handle(
          _pinLockedUntilEpochMsMeta,
          pinLockedUntilEpochMs.isAcceptableOrUnknown(
              data['pin_locked_until_epoch_ms']!, _pinLockedUntilEpochMsMeta));
    }
    if (data.containsKey('pin_updated_at_epoch_ms')) {
      context.handle(
          _pinUpdatedAtEpochMsMeta,
          pinUpdatedAtEpochMs.isAcceptableOrUnknown(
              data['pin_updated_at_epoch_ms']!, _pinUpdatedAtEpochMsMeta));
    }
    if (data.containsKey('created_at_epoch_ms')) {
      context.handle(
          _createdAtEpochMsMeta,
          createdAtEpochMs.isAcceptableOrUnknown(
              data['created_at_epoch_ms']!, _createdAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtEpochMsMeta);
    }
    if (data.containsKey('updated_at_epoch_ms')) {
      context.handle(
          _updatedAtEpochMsMeta,
          updatedAtEpochMs.isAcceptableOrUnknown(
              data['updated_at_epoch_ms']!, _updatedAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_updatedAtEpochMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      shopId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shop_id'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id']),
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      nameSearchKey: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}name_search_key'])!,
      sku: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sku']),
      barcode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}barcode']),
      imageUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}image_url']),
      sellingPriceCents: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}selling_price_cents'])!,
      costPriceCents: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cost_price_cents']),
      currentStockMilli: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}current_stock_milli'])!,
      minStockMilli: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}min_stock_milli'])!,
      unitType: $ProductsTable.$converterunitType.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unit_type'])!),
      salesCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sales_count'])!,
      lastSoldAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}last_sold_at_epoch_ms']),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      failedPinAttempts: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}failed_pin_attempts'])!,
      pinLockedUntilEpochMs: attachedDatabase.typeMapping.read(DriftSqlType.int,
          data['${effectivePrefix}pin_locked_until_epoch_ms']),
      pinUpdatedAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}pin_updated_at_epoch_ms']),
      createdAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}created_at_epoch_ms'])!,
      updatedAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}updated_at_epoch_ms'])!,
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<UnitType, String, String> $converterunitType =
      const EnumNameConverter<UnitType>(UnitType.values);
}

class ProductRow extends DataClass implements Insertable<ProductRow> {
  final String id;
  final String shopId;
  final String? categoryId;
  final String name;
  final String nameSearchKey;
  final String? sku;
  final String? barcode;
  final String? imageUrl;
  final int sellingPriceCents;
  final int? costPriceCents;
  final int currentStockMilli;
  final int minStockMilli;
  final UnitType unitType;
  final int salesCount;
  final int? lastSoldAtEpochMs;
  final bool isActive;
  final int failedPinAttempts;
  final int? pinLockedUntilEpochMs;
  final int? pinUpdatedAtEpochMs;
  final int createdAtEpochMs;
  final int updatedAtEpochMs;
  const ProductRow(
      {required this.id,
      required this.shopId,
      this.categoryId,
      required this.name,
      required this.nameSearchKey,
      this.sku,
      this.barcode,
      this.imageUrl,
      required this.sellingPriceCents,
      this.costPriceCents,
      required this.currentStockMilli,
      required this.minStockMilli,
      required this.unitType,
      required this.salesCount,
      this.lastSoldAtEpochMs,
      required this.isActive,
      required this.failedPinAttempts,
      this.pinLockedUntilEpochMs,
      this.pinUpdatedAtEpochMs,
      required this.createdAtEpochMs,
      required this.updatedAtEpochMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shop_id'] = Variable<String>(shopId);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['name'] = Variable<String>(name);
    map['name_search_key'] = Variable<String>(nameSearchKey);
    if (!nullToAbsent || sku != null) {
      map['sku'] = Variable<String>(sku);
    }
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['selling_price_cents'] = Variable<int>(sellingPriceCents);
    if (!nullToAbsent || costPriceCents != null) {
      map['cost_price_cents'] = Variable<int>(costPriceCents);
    }
    map['current_stock_milli'] = Variable<int>(currentStockMilli);
    map['min_stock_milli'] = Variable<int>(minStockMilli);
    {
      map['unit_type'] =
          Variable<String>($ProductsTable.$converterunitType.toSql(unitType));
    }
    map['sales_count'] = Variable<int>(salesCount);
    if (!nullToAbsent || lastSoldAtEpochMs != null) {
      map['last_sold_at_epoch_ms'] = Variable<int>(lastSoldAtEpochMs);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['failed_pin_attempts'] = Variable<int>(failedPinAttempts);
    if (!nullToAbsent || pinLockedUntilEpochMs != null) {
      map['pin_locked_until_epoch_ms'] = Variable<int>(pinLockedUntilEpochMs);
    }
    if (!nullToAbsent || pinUpdatedAtEpochMs != null) {
      map['pin_updated_at_epoch_ms'] = Variable<int>(pinUpdatedAtEpochMs);
    }
    map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs);
    map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs);
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      shopId: Value(shopId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      name: Value(name),
      nameSearchKey: Value(nameSearchKey),
      sku: sku == null && nullToAbsent ? const Value.absent() : Value(sku),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      sellingPriceCents: Value(sellingPriceCents),
      costPriceCents: costPriceCents == null && nullToAbsent
          ? const Value.absent()
          : Value(costPriceCents),
      currentStockMilli: Value(currentStockMilli),
      minStockMilli: Value(minStockMilli),
      unitType: Value(unitType),
      salesCount: Value(salesCount),
      lastSoldAtEpochMs: lastSoldAtEpochMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSoldAtEpochMs),
      isActive: Value(isActive),
      failedPinAttempts: Value(failedPinAttempts),
      pinLockedUntilEpochMs: pinLockedUntilEpochMs == null && nullToAbsent
          ? const Value.absent()
          : Value(pinLockedUntilEpochMs),
      pinUpdatedAtEpochMs: pinUpdatedAtEpochMs == null && nullToAbsent
          ? const Value.absent()
          : Value(pinUpdatedAtEpochMs),
      createdAtEpochMs: Value(createdAtEpochMs),
      updatedAtEpochMs: Value(updatedAtEpochMs),
    );
  }

  factory ProductRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductRow(
      id: serializer.fromJson<String>(json['id']),
      shopId: serializer.fromJson<String>(json['shopId']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      name: serializer.fromJson<String>(json['name']),
      nameSearchKey: serializer.fromJson<String>(json['nameSearchKey']),
      sku: serializer.fromJson<String?>(json['sku']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      sellingPriceCents: serializer.fromJson<int>(json['sellingPriceCents']),
      costPriceCents: serializer.fromJson<int?>(json['costPriceCents']),
      currentStockMilli: serializer.fromJson<int>(json['currentStockMilli']),
      minStockMilli: serializer.fromJson<int>(json['minStockMilli']),
      unitType: $ProductsTable.$converterunitType
          .fromJson(serializer.fromJson<String>(json['unitType'])),
      salesCount: serializer.fromJson<int>(json['salesCount']),
      lastSoldAtEpochMs: serializer.fromJson<int?>(json['lastSoldAtEpochMs']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      failedPinAttempts: serializer.fromJson<int>(json['failedPinAttempts']),
      pinLockedUntilEpochMs:
          serializer.fromJson<int?>(json['pinLockedUntilEpochMs']),
      pinUpdatedAtEpochMs:
          serializer.fromJson<int?>(json['pinUpdatedAtEpochMs']),
      createdAtEpochMs: serializer.fromJson<int>(json['createdAtEpochMs']),
      updatedAtEpochMs: serializer.fromJson<int>(json['updatedAtEpochMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shopId': serializer.toJson<String>(shopId),
      'categoryId': serializer.toJson<String?>(categoryId),
      'name': serializer.toJson<String>(name),
      'nameSearchKey': serializer.toJson<String>(nameSearchKey),
      'sku': serializer.toJson<String?>(sku),
      'barcode': serializer.toJson<String?>(barcode),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'sellingPriceCents': serializer.toJson<int>(sellingPriceCents),
      'costPriceCents': serializer.toJson<int?>(costPriceCents),
      'currentStockMilli': serializer.toJson<int>(currentStockMilli),
      'minStockMilli': serializer.toJson<int>(minStockMilli),
      'unitType': serializer
          .toJson<String>($ProductsTable.$converterunitType.toJson(unitType)),
      'salesCount': serializer.toJson<int>(salesCount),
      'lastSoldAtEpochMs': serializer.toJson<int?>(lastSoldAtEpochMs),
      'isActive': serializer.toJson<bool>(isActive),
      'failedPinAttempts': serializer.toJson<int>(failedPinAttempts),
      'pinLockedUntilEpochMs': serializer.toJson<int?>(pinLockedUntilEpochMs),
      'pinUpdatedAtEpochMs': serializer.toJson<int?>(pinUpdatedAtEpochMs),
      'createdAtEpochMs': serializer.toJson<int>(createdAtEpochMs),
      'updatedAtEpochMs': serializer.toJson<int>(updatedAtEpochMs),
    };
  }

  ProductRow copyWith(
          {String? id,
          String? shopId,
          Value<String?> categoryId = const Value.absent(),
          String? name,
          String? nameSearchKey,
          Value<String?> sku = const Value.absent(),
          Value<String?> barcode = const Value.absent(),
          Value<String?> imageUrl = const Value.absent(),
          int? sellingPriceCents,
          Value<int?> costPriceCents = const Value.absent(),
          int? currentStockMilli,
          int? minStockMilli,
          UnitType? unitType,
          int? salesCount,
          Value<int?> lastSoldAtEpochMs = const Value.absent(),
          bool? isActive,
          int? failedPinAttempts,
          Value<int?> pinLockedUntilEpochMs = const Value.absent(),
          Value<int?> pinUpdatedAtEpochMs = const Value.absent(),
          int? createdAtEpochMs,
          int? updatedAtEpochMs}) =>
      ProductRow(
        id: id ?? this.id,
        shopId: shopId ?? this.shopId,
        categoryId: categoryId.present ? categoryId.value : this.categoryId,
        name: name ?? this.name,
        nameSearchKey: nameSearchKey ?? this.nameSearchKey,
        sku: sku.present ? sku.value : this.sku,
        barcode: barcode.present ? barcode.value : this.barcode,
        imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
        sellingPriceCents: sellingPriceCents ?? this.sellingPriceCents,
        costPriceCents:
            costPriceCents.present ? costPriceCents.value : this.costPriceCents,
        currentStockMilli: currentStockMilli ?? this.currentStockMilli,
        minStockMilli: minStockMilli ?? this.minStockMilli,
        unitType: unitType ?? this.unitType,
        salesCount: salesCount ?? this.salesCount,
        lastSoldAtEpochMs: lastSoldAtEpochMs.present
            ? lastSoldAtEpochMs.value
            : this.lastSoldAtEpochMs,
        isActive: isActive ?? this.isActive,
        failedPinAttempts: failedPinAttempts ?? this.failedPinAttempts,
        pinLockedUntilEpochMs: pinLockedUntilEpochMs.present
            ? pinLockedUntilEpochMs.value
            : this.pinLockedUntilEpochMs,
        pinUpdatedAtEpochMs: pinUpdatedAtEpochMs.present
            ? pinUpdatedAtEpochMs.value
            : this.pinUpdatedAtEpochMs,
        createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
        updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      );
  ProductRow copyWithCompanion(ProductsCompanion data) {
    return ProductRow(
      id: data.id.present ? data.id.value : this.id,
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      name: data.name.present ? data.name.value : this.name,
      nameSearchKey: data.nameSearchKey.present
          ? data.nameSearchKey.value
          : this.nameSearchKey,
      sku: data.sku.present ? data.sku.value : this.sku,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      sellingPriceCents: data.sellingPriceCents.present
          ? data.sellingPriceCents.value
          : this.sellingPriceCents,
      costPriceCents: data.costPriceCents.present
          ? data.costPriceCents.value
          : this.costPriceCents,
      currentStockMilli: data.currentStockMilli.present
          ? data.currentStockMilli.value
          : this.currentStockMilli,
      minStockMilli: data.minStockMilli.present
          ? data.minStockMilli.value
          : this.minStockMilli,
      unitType: data.unitType.present ? data.unitType.value : this.unitType,
      salesCount:
          data.salesCount.present ? data.salesCount.value : this.salesCount,
      lastSoldAtEpochMs: data.lastSoldAtEpochMs.present
          ? data.lastSoldAtEpochMs.value
          : this.lastSoldAtEpochMs,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      failedPinAttempts: data.failedPinAttempts.present
          ? data.failedPinAttempts.value
          : this.failedPinAttempts,
      pinLockedUntilEpochMs: data.pinLockedUntilEpochMs.present
          ? data.pinLockedUntilEpochMs.value
          : this.pinLockedUntilEpochMs,
      pinUpdatedAtEpochMs: data.pinUpdatedAtEpochMs.present
          ? data.pinUpdatedAtEpochMs.value
          : this.pinUpdatedAtEpochMs,
      createdAtEpochMs: data.createdAtEpochMs.present
          ? data.createdAtEpochMs.value
          : this.createdAtEpochMs,
      updatedAtEpochMs: data.updatedAtEpochMs.present
          ? data.updatedAtEpochMs.value
          : this.updatedAtEpochMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductRow(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('categoryId: $categoryId, ')
          ..write('name: $name, ')
          ..write('nameSearchKey: $nameSearchKey, ')
          ..write('sku: $sku, ')
          ..write('barcode: $barcode, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('sellingPriceCents: $sellingPriceCents, ')
          ..write('costPriceCents: $costPriceCents, ')
          ..write('currentStockMilli: $currentStockMilli, ')
          ..write('minStockMilli: $minStockMilli, ')
          ..write('unitType: $unitType, ')
          ..write('salesCount: $salesCount, ')
          ..write('lastSoldAtEpochMs: $lastSoldAtEpochMs, ')
          ..write('isActive: $isActive, ')
          ..write('failedPinAttempts: $failedPinAttempts, ')
          ..write('pinLockedUntilEpochMs: $pinLockedUntilEpochMs, ')
          ..write('pinUpdatedAtEpochMs: $pinUpdatedAtEpochMs, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        shopId,
        categoryId,
        name,
        nameSearchKey,
        sku,
        barcode,
        imageUrl,
        sellingPriceCents,
        costPriceCents,
        currentStockMilli,
        minStockMilli,
        unitType,
        salesCount,
        lastSoldAtEpochMs,
        isActive,
        failedPinAttempts,
        pinLockedUntilEpochMs,
        pinUpdatedAtEpochMs,
        createdAtEpochMs,
        updatedAtEpochMs
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductRow &&
          other.id == this.id &&
          other.shopId == this.shopId &&
          other.categoryId == this.categoryId &&
          other.name == this.name &&
          other.nameSearchKey == this.nameSearchKey &&
          other.sku == this.sku &&
          other.barcode == this.barcode &&
          other.imageUrl == this.imageUrl &&
          other.sellingPriceCents == this.sellingPriceCents &&
          other.costPriceCents == this.costPriceCents &&
          other.currentStockMilli == this.currentStockMilli &&
          other.minStockMilli == this.minStockMilli &&
          other.unitType == this.unitType &&
          other.salesCount == this.salesCount &&
          other.lastSoldAtEpochMs == this.lastSoldAtEpochMs &&
          other.isActive == this.isActive &&
          other.failedPinAttempts == this.failedPinAttempts &&
          other.pinLockedUntilEpochMs == this.pinLockedUntilEpochMs &&
          other.pinUpdatedAtEpochMs == this.pinUpdatedAtEpochMs &&
          other.createdAtEpochMs == this.createdAtEpochMs &&
          other.updatedAtEpochMs == this.updatedAtEpochMs);
}

class ProductsCompanion extends UpdateCompanion<ProductRow> {
  final Value<String> id;
  final Value<String> shopId;
  final Value<String?> categoryId;
  final Value<String> name;
  final Value<String> nameSearchKey;
  final Value<String?> sku;
  final Value<String?> barcode;
  final Value<String?> imageUrl;
  final Value<int> sellingPriceCents;
  final Value<int?> costPriceCents;
  final Value<int> currentStockMilli;
  final Value<int> minStockMilli;
  final Value<UnitType> unitType;
  final Value<int> salesCount;
  final Value<int?> lastSoldAtEpochMs;
  final Value<bool> isActive;
  final Value<int> failedPinAttempts;
  final Value<int?> pinLockedUntilEpochMs;
  final Value<int?> pinUpdatedAtEpochMs;
  final Value<int> createdAtEpochMs;
  final Value<int> updatedAtEpochMs;
  final Value<int> rowid;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.shopId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.name = const Value.absent(),
    this.nameSearchKey = const Value.absent(),
    this.sku = const Value.absent(),
    this.barcode = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.sellingPriceCents = const Value.absent(),
    this.costPriceCents = const Value.absent(),
    this.currentStockMilli = const Value.absent(),
    this.minStockMilli = const Value.absent(),
    this.unitType = const Value.absent(),
    this.salesCount = const Value.absent(),
    this.lastSoldAtEpochMs = const Value.absent(),
    this.isActive = const Value.absent(),
    this.failedPinAttempts = const Value.absent(),
    this.pinLockedUntilEpochMs = const Value.absent(),
    this.pinUpdatedAtEpochMs = const Value.absent(),
    this.createdAtEpochMs = const Value.absent(),
    this.updatedAtEpochMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductsCompanion.insert({
    required String id,
    required String shopId,
    this.categoryId = const Value.absent(),
    required String name,
    required String nameSearchKey,
    this.sku = const Value.absent(),
    this.barcode = const Value.absent(),
    this.imageUrl = const Value.absent(),
    required int sellingPriceCents,
    this.costPriceCents = const Value.absent(),
    required int currentStockMilli,
    required int minStockMilli,
    this.unitType = const Value.absent(),
    this.salesCount = const Value.absent(),
    this.lastSoldAtEpochMs = const Value.absent(),
    this.isActive = const Value.absent(),
    this.failedPinAttempts = const Value.absent(),
    this.pinLockedUntilEpochMs = const Value.absent(),
    this.pinUpdatedAtEpochMs = const Value.absent(),
    required int createdAtEpochMs,
    required int updatedAtEpochMs,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        shopId = Value(shopId),
        name = Value(name),
        nameSearchKey = Value(nameSearchKey),
        sellingPriceCents = Value(sellingPriceCents),
        currentStockMilli = Value(currentStockMilli),
        minStockMilli = Value(minStockMilli),
        createdAtEpochMs = Value(createdAtEpochMs),
        updatedAtEpochMs = Value(updatedAtEpochMs);
  static Insertable<ProductRow> custom({
    Expression<String>? id,
    Expression<String>? shopId,
    Expression<String>? categoryId,
    Expression<String>? name,
    Expression<String>? nameSearchKey,
    Expression<String>? sku,
    Expression<String>? barcode,
    Expression<String>? imageUrl,
    Expression<int>? sellingPriceCents,
    Expression<int>? costPriceCents,
    Expression<int>? currentStockMilli,
    Expression<int>? minStockMilli,
    Expression<String>? unitType,
    Expression<int>? salesCount,
    Expression<int>? lastSoldAtEpochMs,
    Expression<bool>? isActive,
    Expression<int>? failedPinAttempts,
    Expression<int>? pinLockedUntilEpochMs,
    Expression<int>? pinUpdatedAtEpochMs,
    Expression<int>? createdAtEpochMs,
    Expression<int>? updatedAtEpochMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shopId != null) 'shop_id': shopId,
      if (categoryId != null) 'category_id': categoryId,
      if (name != null) 'name': name,
      if (nameSearchKey != null) 'name_search_key': nameSearchKey,
      if (sku != null) 'sku': sku,
      if (barcode != null) 'barcode': barcode,
      if (imageUrl != null) 'image_url': imageUrl,
      if (sellingPriceCents != null) 'selling_price_cents': sellingPriceCents,
      if (costPriceCents != null) 'cost_price_cents': costPriceCents,
      if (currentStockMilli != null) 'current_stock_milli': currentStockMilli,
      if (minStockMilli != null) 'min_stock_milli': minStockMilli,
      if (unitType != null) 'unit_type': unitType,
      if (salesCount != null) 'sales_count': salesCount,
      if (lastSoldAtEpochMs != null) 'last_sold_at_epoch_ms': lastSoldAtEpochMs,
      if (isActive != null) 'is_active': isActive,
      if (failedPinAttempts != null) 'failed_pin_attempts': failedPinAttempts,
      if (pinLockedUntilEpochMs != null)
        'pin_locked_until_epoch_ms': pinLockedUntilEpochMs,
      if (pinUpdatedAtEpochMs != null)
        'pin_updated_at_epoch_ms': pinUpdatedAtEpochMs,
      if (createdAtEpochMs != null) 'created_at_epoch_ms': createdAtEpochMs,
      if (updatedAtEpochMs != null) 'updated_at_epoch_ms': updatedAtEpochMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductsCompanion copyWith(
      {Value<String>? id,
      Value<String>? shopId,
      Value<String?>? categoryId,
      Value<String>? name,
      Value<String>? nameSearchKey,
      Value<String?>? sku,
      Value<String?>? barcode,
      Value<String?>? imageUrl,
      Value<int>? sellingPriceCents,
      Value<int?>? costPriceCents,
      Value<int>? currentStockMilli,
      Value<int>? minStockMilli,
      Value<UnitType>? unitType,
      Value<int>? salesCount,
      Value<int?>? lastSoldAtEpochMs,
      Value<bool>? isActive,
      Value<int>? failedPinAttempts,
      Value<int?>? pinLockedUntilEpochMs,
      Value<int?>? pinUpdatedAtEpochMs,
      Value<int>? createdAtEpochMs,
      Value<int>? updatedAtEpochMs,
      Value<int>? rowid}) {
    return ProductsCompanion(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      nameSearchKey: nameSearchKey ?? this.nameSearchKey,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
      imageUrl: imageUrl ?? this.imageUrl,
      sellingPriceCents: sellingPriceCents ?? this.sellingPriceCents,
      costPriceCents: costPriceCents ?? this.costPriceCents,
      currentStockMilli: currentStockMilli ?? this.currentStockMilli,
      minStockMilli: minStockMilli ?? this.minStockMilli,
      unitType: unitType ?? this.unitType,
      salesCount: salesCount ?? this.salesCount,
      lastSoldAtEpochMs: lastSoldAtEpochMs ?? this.lastSoldAtEpochMs,
      isActive: isActive ?? this.isActive,
      failedPinAttempts: failedPinAttempts ?? this.failedPinAttempts,
      pinLockedUntilEpochMs:
          pinLockedUntilEpochMs ?? this.pinLockedUntilEpochMs,
      pinUpdatedAtEpochMs: pinUpdatedAtEpochMs ?? this.pinUpdatedAtEpochMs,
      createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nameSearchKey.present) {
      map['name_search_key'] = Variable<String>(nameSearchKey.value);
    }
    if (sku.present) {
      map['sku'] = Variable<String>(sku.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (sellingPriceCents.present) {
      map['selling_price_cents'] = Variable<int>(sellingPriceCents.value);
    }
    if (costPriceCents.present) {
      map['cost_price_cents'] = Variable<int>(costPriceCents.value);
    }
    if (currentStockMilli.present) {
      map['current_stock_milli'] = Variable<int>(currentStockMilli.value);
    }
    if (minStockMilli.present) {
      map['min_stock_milli'] = Variable<int>(minStockMilli.value);
    }
    if (unitType.present) {
      map['unit_type'] = Variable<String>(
          $ProductsTable.$converterunitType.toSql(unitType.value));
    }
    if (salesCount.present) {
      map['sales_count'] = Variable<int>(salesCount.value);
    }
    if (lastSoldAtEpochMs.present) {
      map['last_sold_at_epoch_ms'] = Variable<int>(lastSoldAtEpochMs.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (failedPinAttempts.present) {
      map['failed_pin_attempts'] = Variable<int>(failedPinAttempts.value);
    }
    if (pinLockedUntilEpochMs.present) {
      map['pin_locked_until_epoch_ms'] =
          Variable<int>(pinLockedUntilEpochMs.value);
    }
    if (pinUpdatedAtEpochMs.present) {
      map['pin_updated_at_epoch_ms'] = Variable<int>(pinUpdatedAtEpochMs.value);
    }
    if (createdAtEpochMs.present) {
      map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs.value);
    }
    if (updatedAtEpochMs.present) {
      map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('categoryId: $categoryId, ')
          ..write('name: $name, ')
          ..write('nameSearchKey: $nameSearchKey, ')
          ..write('sku: $sku, ')
          ..write('barcode: $barcode, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('sellingPriceCents: $sellingPriceCents, ')
          ..write('costPriceCents: $costPriceCents, ')
          ..write('currentStockMilli: $currentStockMilli, ')
          ..write('minStockMilli: $minStockMilli, ')
          ..write('unitType: $unitType, ')
          ..write('salesCount: $salesCount, ')
          ..write('lastSoldAtEpochMs: $lastSoldAtEpochMs, ')
          ..write('isActive: $isActive, ')
          ..write('failedPinAttempts: $failedPinAttempts, ')
          ..write('pinLockedUntilEpochMs: $pinLockedUntilEpochMs, ')
          ..write('pinUpdatedAtEpochMs: $pinUpdatedAtEpochMs, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomersTable extends Customers
    with TableInfo<$CustomersTable, CustomerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
      'shop_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES shops (id) ON DELETE CASCADE'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _failedPinAttemptsMeta =
      const VerificationMeta('failedPinAttempts');
  @override
  late final GeneratedColumn<int> failedPinAttempts = GeneratedColumn<int>(
      'failed_pin_attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _pinLockedUntilEpochMsMeta =
      const VerificationMeta('pinLockedUntilEpochMs');
  @override
  late final GeneratedColumn<int> pinLockedUntilEpochMs = GeneratedColumn<int>(
      'pin_locked_until_epoch_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _pinUpdatedAtEpochMsMeta =
      const VerificationMeta('pinUpdatedAtEpochMs');
  @override
  late final GeneratedColumn<int> pinUpdatedAtEpochMs = GeneratedColumn<int>(
      'pin_updated_at_epoch_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtEpochMsMeta =
      const VerificationMeta('createdAtEpochMs');
  @override
  late final GeneratedColumn<int> createdAtEpochMs = GeneratedColumn<int>(
      'created_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtEpochMsMeta =
      const VerificationMeta('updatedAtEpochMs');
  @override
  late final GeneratedColumn<int> updatedAtEpochMs = GeneratedColumn<int>(
      'updated_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        shopId,
        name,
        phone,
        notes,
        isActive,
        failedPinAttempts,
        pinLockedUntilEpochMs,
        pinUpdatedAtEpochMs,
        createdAtEpochMs,
        updatedAtEpochMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(Insertable<CustomerRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shop_id')) {
      context.handle(_shopIdMeta,
          shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta));
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('failed_pin_attempts')) {
      context.handle(
          _failedPinAttemptsMeta,
          failedPinAttempts.isAcceptableOrUnknown(
              data['failed_pin_attempts']!, _failedPinAttemptsMeta));
    }
    if (data.containsKey('pin_locked_until_epoch_ms')) {
      context.handle(
          _pinLockedUntilEpochMsMeta,
          pinLockedUntilEpochMs.isAcceptableOrUnknown(
              data['pin_locked_until_epoch_ms']!, _pinLockedUntilEpochMsMeta));
    }
    if (data.containsKey('pin_updated_at_epoch_ms')) {
      context.handle(
          _pinUpdatedAtEpochMsMeta,
          pinUpdatedAtEpochMs.isAcceptableOrUnknown(
              data['pin_updated_at_epoch_ms']!, _pinUpdatedAtEpochMsMeta));
    }
    if (data.containsKey('created_at_epoch_ms')) {
      context.handle(
          _createdAtEpochMsMeta,
          createdAtEpochMs.isAcceptableOrUnknown(
              data['created_at_epoch_ms']!, _createdAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtEpochMsMeta);
    }
    if (data.containsKey('updated_at_epoch_ms')) {
      context.handle(
          _updatedAtEpochMsMeta,
          updatedAtEpochMs.isAcceptableOrUnknown(
              data['updated_at_epoch_ms']!, _updatedAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_updatedAtEpochMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      shopId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shop_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      failedPinAttempts: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}failed_pin_attempts'])!,
      pinLockedUntilEpochMs: attachedDatabase.typeMapping.read(DriftSqlType.int,
          data['${effectivePrefix}pin_locked_until_epoch_ms']),
      pinUpdatedAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}pin_updated_at_epoch_ms']),
      createdAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}created_at_epoch_ms'])!,
      updatedAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}updated_at_epoch_ms'])!,
    );
  }

  @override
  $CustomersTable createAlias(String alias) {
    return $CustomersTable(attachedDatabase, alias);
  }
}

class CustomerRow extends DataClass implements Insertable<CustomerRow> {
  final String id;
  final String shopId;
  final String name;
  final String? phone;
  final String? notes;
  final bool isActive;
  final int failedPinAttempts;
  final int? pinLockedUntilEpochMs;
  final int? pinUpdatedAtEpochMs;
  final int createdAtEpochMs;
  final int updatedAtEpochMs;
  const CustomerRow(
      {required this.id,
      required this.shopId,
      required this.name,
      this.phone,
      this.notes,
      required this.isActive,
      required this.failedPinAttempts,
      this.pinLockedUntilEpochMs,
      this.pinUpdatedAtEpochMs,
      required this.createdAtEpochMs,
      required this.updatedAtEpochMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shop_id'] = Variable<String>(shopId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['failed_pin_attempts'] = Variable<int>(failedPinAttempts);
    if (!nullToAbsent || pinLockedUntilEpochMs != null) {
      map['pin_locked_until_epoch_ms'] = Variable<int>(pinLockedUntilEpochMs);
    }
    if (!nullToAbsent || pinUpdatedAtEpochMs != null) {
      map['pin_updated_at_epoch_ms'] = Variable<int>(pinUpdatedAtEpochMs);
    }
    map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs);
    map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs);
    return map;
  }

  CustomersCompanion toCompanion(bool nullToAbsent) {
    return CustomersCompanion(
      id: Value(id),
      shopId: Value(shopId),
      name: Value(name),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      isActive: Value(isActive),
      failedPinAttempts: Value(failedPinAttempts),
      pinLockedUntilEpochMs: pinLockedUntilEpochMs == null && nullToAbsent
          ? const Value.absent()
          : Value(pinLockedUntilEpochMs),
      pinUpdatedAtEpochMs: pinUpdatedAtEpochMs == null && nullToAbsent
          ? const Value.absent()
          : Value(pinUpdatedAtEpochMs),
      createdAtEpochMs: Value(createdAtEpochMs),
      updatedAtEpochMs: Value(updatedAtEpochMs),
    );
  }

  factory CustomerRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerRow(
      id: serializer.fromJson<String>(json['id']),
      shopId: serializer.fromJson<String>(json['shopId']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String?>(json['phone']),
      notes: serializer.fromJson<String?>(json['notes']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      failedPinAttempts: serializer.fromJson<int>(json['failedPinAttempts']),
      pinLockedUntilEpochMs:
          serializer.fromJson<int?>(json['pinLockedUntilEpochMs']),
      pinUpdatedAtEpochMs:
          serializer.fromJson<int?>(json['pinUpdatedAtEpochMs']),
      createdAtEpochMs: serializer.fromJson<int>(json['createdAtEpochMs']),
      updatedAtEpochMs: serializer.fromJson<int>(json['updatedAtEpochMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shopId': serializer.toJson<String>(shopId),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String?>(phone),
      'notes': serializer.toJson<String?>(notes),
      'isActive': serializer.toJson<bool>(isActive),
      'failedPinAttempts': serializer.toJson<int>(failedPinAttempts),
      'pinLockedUntilEpochMs': serializer.toJson<int?>(pinLockedUntilEpochMs),
      'pinUpdatedAtEpochMs': serializer.toJson<int?>(pinUpdatedAtEpochMs),
      'createdAtEpochMs': serializer.toJson<int>(createdAtEpochMs),
      'updatedAtEpochMs': serializer.toJson<int>(updatedAtEpochMs),
    };
  }

  CustomerRow copyWith(
          {String? id,
          String? shopId,
          String? name,
          Value<String?> phone = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          bool? isActive,
          int? failedPinAttempts,
          Value<int?> pinLockedUntilEpochMs = const Value.absent(),
          Value<int?> pinUpdatedAtEpochMs = const Value.absent(),
          int? createdAtEpochMs,
          int? updatedAtEpochMs}) =>
      CustomerRow(
        id: id ?? this.id,
        shopId: shopId ?? this.shopId,
        name: name ?? this.name,
        phone: phone.present ? phone.value : this.phone,
        notes: notes.present ? notes.value : this.notes,
        isActive: isActive ?? this.isActive,
        failedPinAttempts: failedPinAttempts ?? this.failedPinAttempts,
        pinLockedUntilEpochMs: pinLockedUntilEpochMs.present
            ? pinLockedUntilEpochMs.value
            : this.pinLockedUntilEpochMs,
        pinUpdatedAtEpochMs: pinUpdatedAtEpochMs.present
            ? pinUpdatedAtEpochMs.value
            : this.pinUpdatedAtEpochMs,
        createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
        updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      );
  CustomerRow copyWithCompanion(CustomersCompanion data) {
    return CustomerRow(
      id: data.id.present ? data.id.value : this.id,
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      notes: data.notes.present ? data.notes.value : this.notes,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      failedPinAttempts: data.failedPinAttempts.present
          ? data.failedPinAttempts.value
          : this.failedPinAttempts,
      pinLockedUntilEpochMs: data.pinLockedUntilEpochMs.present
          ? data.pinLockedUntilEpochMs.value
          : this.pinLockedUntilEpochMs,
      pinUpdatedAtEpochMs: data.pinUpdatedAtEpochMs.present
          ? data.pinUpdatedAtEpochMs.value
          : this.pinUpdatedAtEpochMs,
      createdAtEpochMs: data.createdAtEpochMs.present
          ? data.createdAtEpochMs.value
          : this.createdAtEpochMs,
      updatedAtEpochMs: data.updatedAtEpochMs.present
          ? data.updatedAtEpochMs.value
          : this.updatedAtEpochMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerRow(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('notes: $notes, ')
          ..write('isActive: $isActive, ')
          ..write('failedPinAttempts: $failedPinAttempts, ')
          ..write('pinLockedUntilEpochMs: $pinLockedUntilEpochMs, ')
          ..write('pinUpdatedAtEpochMs: $pinUpdatedAtEpochMs, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      shopId,
      name,
      phone,
      notes,
      isActive,
      failedPinAttempts,
      pinLockedUntilEpochMs,
      pinUpdatedAtEpochMs,
      createdAtEpochMs,
      updatedAtEpochMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerRow &&
          other.id == this.id &&
          other.shopId == this.shopId &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.notes == this.notes &&
          other.isActive == this.isActive &&
          other.failedPinAttempts == this.failedPinAttempts &&
          other.pinLockedUntilEpochMs == this.pinLockedUntilEpochMs &&
          other.pinUpdatedAtEpochMs == this.pinUpdatedAtEpochMs &&
          other.createdAtEpochMs == this.createdAtEpochMs &&
          other.updatedAtEpochMs == this.updatedAtEpochMs);
}

class CustomersCompanion extends UpdateCompanion<CustomerRow> {
  final Value<String> id;
  final Value<String> shopId;
  final Value<String> name;
  final Value<String?> phone;
  final Value<String?> notes;
  final Value<bool> isActive;
  final Value<int> failedPinAttempts;
  final Value<int?> pinLockedUntilEpochMs;
  final Value<int?> pinUpdatedAtEpochMs;
  final Value<int> createdAtEpochMs;
  final Value<int> updatedAtEpochMs;
  final Value<int> rowid;
  const CustomersCompanion({
    this.id = const Value.absent(),
    this.shopId = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.notes = const Value.absent(),
    this.isActive = const Value.absent(),
    this.failedPinAttempts = const Value.absent(),
    this.pinLockedUntilEpochMs = const Value.absent(),
    this.pinUpdatedAtEpochMs = const Value.absent(),
    this.createdAtEpochMs = const Value.absent(),
    this.updatedAtEpochMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomersCompanion.insert({
    required String id,
    required String shopId,
    required String name,
    this.phone = const Value.absent(),
    this.notes = const Value.absent(),
    this.isActive = const Value.absent(),
    this.failedPinAttempts = const Value.absent(),
    this.pinLockedUntilEpochMs = const Value.absent(),
    this.pinUpdatedAtEpochMs = const Value.absent(),
    required int createdAtEpochMs,
    required int updatedAtEpochMs,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        shopId = Value(shopId),
        name = Value(name),
        createdAtEpochMs = Value(createdAtEpochMs),
        updatedAtEpochMs = Value(updatedAtEpochMs);
  static Insertable<CustomerRow> custom({
    Expression<String>? id,
    Expression<String>? shopId,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? notes,
    Expression<bool>? isActive,
    Expression<int>? failedPinAttempts,
    Expression<int>? pinLockedUntilEpochMs,
    Expression<int>? pinUpdatedAtEpochMs,
    Expression<int>? createdAtEpochMs,
    Expression<int>? updatedAtEpochMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shopId != null) 'shop_id': shopId,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (notes != null) 'notes': notes,
      if (isActive != null) 'is_active': isActive,
      if (failedPinAttempts != null) 'failed_pin_attempts': failedPinAttempts,
      if (pinLockedUntilEpochMs != null)
        'pin_locked_until_epoch_ms': pinLockedUntilEpochMs,
      if (pinUpdatedAtEpochMs != null)
        'pin_updated_at_epoch_ms': pinUpdatedAtEpochMs,
      if (createdAtEpochMs != null) 'created_at_epoch_ms': createdAtEpochMs,
      if (updatedAtEpochMs != null) 'updated_at_epoch_ms': updatedAtEpochMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomersCompanion copyWith(
      {Value<String>? id,
      Value<String>? shopId,
      Value<String>? name,
      Value<String?>? phone,
      Value<String?>? notes,
      Value<bool>? isActive,
      Value<int>? failedPinAttempts,
      Value<int?>? pinLockedUntilEpochMs,
      Value<int?>? pinUpdatedAtEpochMs,
      Value<int>? createdAtEpochMs,
      Value<int>? updatedAtEpochMs,
      Value<int>? rowid}) {
    return CustomersCompanion(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      failedPinAttempts: failedPinAttempts ?? this.failedPinAttempts,
      pinLockedUntilEpochMs:
          pinLockedUntilEpochMs ?? this.pinLockedUntilEpochMs,
      pinUpdatedAtEpochMs: pinUpdatedAtEpochMs ?? this.pinUpdatedAtEpochMs,
      createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (failedPinAttempts.present) {
      map['failed_pin_attempts'] = Variable<int>(failedPinAttempts.value);
    }
    if (pinLockedUntilEpochMs.present) {
      map['pin_locked_until_epoch_ms'] =
          Variable<int>(pinLockedUntilEpochMs.value);
    }
    if (pinUpdatedAtEpochMs.present) {
      map['pin_updated_at_epoch_ms'] = Variable<int>(pinUpdatedAtEpochMs.value);
    }
    if (createdAtEpochMs.present) {
      map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs.value);
    }
    if (updatedAtEpochMs.present) {
      map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersCompanion(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('notes: $notes, ')
          ..write('isActive: $isActive, ')
          ..write('failedPinAttempts: $failedPinAttempts, ')
          ..write('pinLockedUntilEpochMs: $pinLockedUntilEpochMs, ')
          ..write('pinUpdatedAtEpochMs: $pinUpdatedAtEpochMs, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SalesTable extends Sales with TableInfo<$SalesTable, SaleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SalesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
      'shop_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES shops (id) ON DELETE RESTRICT'));
  static const VerificationMeta _deviceIdMeta =
      const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
      'device_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES devices (id) ON DELETE RESTRICT'));
  static const VerificationMeta _cashierIdMeta =
      const VerificationMeta('cashierId');
  @override
  late final GeneratedColumn<String> cashierId = GeneratedColumn<String>(
      'cashier_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES users (id) ON DELETE RESTRICT'));
  static const VerificationMeta _customerIdMeta =
      const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
      'customer_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES customers (id) ON DELETE SET NULL'));
  static const VerificationMeta _saleNumberMeta =
      const VerificationMeta('saleNumber');
  @override
  late final GeneratedColumn<String> saleNumber = GeneratedColumn<String>(
      'sale_number', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _clientTransactionIdMeta =
      const VerificationMeta('clientTransactionId');
  @override
  late final GeneratedColumn<String> clientTransactionId =
      GeneratedColumn<String>('client_transaction_id', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumnWithTypeConverter<SaleStatus, String> status =
      GeneratedColumn<String>('status', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('COMPLETED'))
          .withConverter<SaleStatus>($SalesTable.$converterstatus);
  static const VerificationMeta _subtotalCentsMeta =
      const VerificationMeta('subtotalCents');
  @override
  late final GeneratedColumn<int> subtotalCents = GeneratedColumn<int>(
      'subtotal_cents', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _discountCentsMeta =
      const VerificationMeta('discountCents');
  @override
  late final GeneratedColumn<int> discountCents = GeneratedColumn<int>(
      'discount_cents', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _totalCentsMeta =
      const VerificationMeta('totalCents');
  @override
  late final GeneratedColumn<int> totalCents = GeneratedColumn<int>(
      'total_cents', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _amountPaidCentsMeta =
      const VerificationMeta('amountPaidCents');
  @override
  late final GeneratedColumn<int> amountPaidCents = GeneratedColumn<int>(
      'amount_paid_cents', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _changeGivenCentsMeta =
      const VerificationMeta('changeGivenCents');
  @override
  late final GeneratedColumn<int> changeGivenCents = GeneratedColumn<int>(
      'change_given_cents', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _paymentMethodMeta =
      const VerificationMeta('paymentMethod');
  @override
  late final GeneratedColumnWithTypeConverter<PaymentMethod, String>
      paymentMethod = GeneratedColumn<String>(
              'payment_method', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('CASH'))
          .withConverter<PaymentMethod>($SalesTable.$converterpaymentMethod);
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumnWithTypeConverter<SyncStatus, String> syncStatus =
      GeneratedColumn<String>('sync_status', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('PENDING'))
          .withConverter<SyncStatus>($SalesTable.$convertersyncStatus);
  static const VerificationMeta _reversalOfSaleIdMeta =
      const VerificationMeta('reversalOfSaleId');
  @override
  late final GeneratedColumn<String> reversalOfSaleId = GeneratedColumn<String>(
      'reversal_of_sale_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtEpochMsMeta =
      const VerificationMeta('createdAtEpochMs');
  @override
  late final GeneratedColumn<int> createdAtEpochMs = GeneratedColumn<int>(
      'created_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        shopId,
        deviceId,
        cashierId,
        customerId,
        saleNumber,
        clientTransactionId,
        status,
        subtotalCents,
        discountCents,
        totalCents,
        amountPaidCents,
        changeGivenCents,
        paymentMethod,
        syncStatus,
        reversalOfSaleId,
        createdAtEpochMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sales';
  @override
  VerificationContext validateIntegrity(Insertable<SaleRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shop_id')) {
      context.handle(_shopIdMeta,
          shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta));
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta,
          deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('cashier_id')) {
      context.handle(_cashierIdMeta,
          cashierId.isAcceptableOrUnknown(data['cashier_id']!, _cashierIdMeta));
    } else if (isInserting) {
      context.missing(_cashierIdMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
          _customerIdMeta,
          customerId.isAcceptableOrUnknown(
              data['customer_id']!, _customerIdMeta));
    }
    if (data.containsKey('sale_number')) {
      context.handle(
          _saleNumberMeta,
          saleNumber.isAcceptableOrUnknown(
              data['sale_number']!, _saleNumberMeta));
    } else if (isInserting) {
      context.missing(_saleNumberMeta);
    }
    if (data.containsKey('client_transaction_id')) {
      context.handle(
          _clientTransactionIdMeta,
          clientTransactionId.isAcceptableOrUnknown(
              data['client_transaction_id']!, _clientTransactionIdMeta));
    } else if (isInserting) {
      context.missing(_clientTransactionIdMeta);
    }
    context.handle(_statusMeta, const VerificationResult.success());
    if (data.containsKey('subtotal_cents')) {
      context.handle(
          _subtotalCentsMeta,
          subtotalCents.isAcceptableOrUnknown(
              data['subtotal_cents']!, _subtotalCentsMeta));
    } else if (isInserting) {
      context.missing(_subtotalCentsMeta);
    }
    if (data.containsKey('discount_cents')) {
      context.handle(
          _discountCentsMeta,
          discountCents.isAcceptableOrUnknown(
              data['discount_cents']!, _discountCentsMeta));
    } else if (isInserting) {
      context.missing(_discountCentsMeta);
    }
    if (data.containsKey('total_cents')) {
      context.handle(
          _totalCentsMeta,
          totalCents.isAcceptableOrUnknown(
              data['total_cents']!, _totalCentsMeta));
    } else if (isInserting) {
      context.missing(_totalCentsMeta);
    }
    if (data.containsKey('amount_paid_cents')) {
      context.handle(
          _amountPaidCentsMeta,
          amountPaidCents.isAcceptableOrUnknown(
              data['amount_paid_cents']!, _amountPaidCentsMeta));
    } else if (isInserting) {
      context.missing(_amountPaidCentsMeta);
    }
    if (data.containsKey('change_given_cents')) {
      context.handle(
          _changeGivenCentsMeta,
          changeGivenCents.isAcceptableOrUnknown(
              data['change_given_cents']!, _changeGivenCentsMeta));
    } else if (isInserting) {
      context.missing(_changeGivenCentsMeta);
    }
    context.handle(_paymentMethodMeta, const VerificationResult.success());
    context.handle(_syncStatusMeta, const VerificationResult.success());
    if (data.containsKey('reversal_of_sale_id')) {
      context.handle(
          _reversalOfSaleIdMeta,
          reversalOfSaleId.isAcceptableOrUnknown(
              data['reversal_of_sale_id']!, _reversalOfSaleIdMeta));
    }
    if (data.containsKey('created_at_epoch_ms')) {
      context.handle(
          _createdAtEpochMsMeta,
          createdAtEpochMs.isAcceptableOrUnknown(
              data['created_at_epoch_ms']!, _createdAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtEpochMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SaleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      shopId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shop_id'])!,
      deviceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id'])!,
      cashierId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cashier_id'])!,
      customerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}customer_id']),
      saleNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sale_number'])!,
      clientTransactionId: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}client_transaction_id'])!,
      status: $SalesTable.$converterstatus.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!),
      subtotalCents: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}subtotal_cents'])!,
      discountCents: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}discount_cents'])!,
      totalCents: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_cents'])!,
      amountPaidCents: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_paid_cents'])!,
      changeGivenCents: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}change_given_cents'])!,
      paymentMethod: $SalesTable.$converterpaymentMethod.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}payment_method'])!),
      syncStatus: $SalesTable.$convertersyncStatus.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!),
      reversalOfSaleId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}reversal_of_sale_id']),
      createdAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}created_at_epoch_ms'])!,
    );
  }

  @override
  $SalesTable createAlias(String alias) {
    return $SalesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SaleStatus, String, String> $converterstatus =
      const EnumNameConverter<SaleStatus>(SaleStatus.values);
  static JsonTypeConverter2<PaymentMethod, String, String>
      $converterpaymentMethod =
      const EnumNameConverter<PaymentMethod>(PaymentMethod.values);
  static JsonTypeConverter2<SyncStatus, String, String> $convertersyncStatus =
      const EnumNameConverter<SyncStatus>(SyncStatus.values);
}

class SaleRow extends DataClass implements Insertable<SaleRow> {
  final String id;
  final String shopId;
  final String deviceId;
  final String cashierId;
  final String? customerId;
  final String saleNumber;
  final String clientTransactionId;
  final SaleStatus status;
  final int subtotalCents;
  final int discountCents;
  final int totalCents;
  final int amountPaidCents;
  final int changeGivenCents;
  final PaymentMethod paymentMethod;
  final SyncStatus syncStatus;
  final String? reversalOfSaleId;
  final int createdAtEpochMs;
  const SaleRow(
      {required this.id,
      required this.shopId,
      required this.deviceId,
      required this.cashierId,
      this.customerId,
      required this.saleNumber,
      required this.clientTransactionId,
      required this.status,
      required this.subtotalCents,
      required this.discountCents,
      required this.totalCents,
      required this.amountPaidCents,
      required this.changeGivenCents,
      required this.paymentMethod,
      required this.syncStatus,
      this.reversalOfSaleId,
      required this.createdAtEpochMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shop_id'] = Variable<String>(shopId);
    map['device_id'] = Variable<String>(deviceId);
    map['cashier_id'] = Variable<String>(cashierId);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    map['sale_number'] = Variable<String>(saleNumber);
    map['client_transaction_id'] = Variable<String>(clientTransactionId);
    {
      map['status'] =
          Variable<String>($SalesTable.$converterstatus.toSql(status));
    }
    map['subtotal_cents'] = Variable<int>(subtotalCents);
    map['discount_cents'] = Variable<int>(discountCents);
    map['total_cents'] = Variable<int>(totalCents);
    map['amount_paid_cents'] = Variable<int>(amountPaidCents);
    map['change_given_cents'] = Variable<int>(changeGivenCents);
    {
      map['payment_method'] = Variable<String>(
          $SalesTable.$converterpaymentMethod.toSql(paymentMethod));
    }
    {
      map['sync_status'] =
          Variable<String>($SalesTable.$convertersyncStatus.toSql(syncStatus));
    }
    if (!nullToAbsent || reversalOfSaleId != null) {
      map['reversal_of_sale_id'] = Variable<String>(reversalOfSaleId);
    }
    map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs);
    return map;
  }

  SalesCompanion toCompanion(bool nullToAbsent) {
    return SalesCompanion(
      id: Value(id),
      shopId: Value(shopId),
      deviceId: Value(deviceId),
      cashierId: Value(cashierId),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      saleNumber: Value(saleNumber),
      clientTransactionId: Value(clientTransactionId),
      status: Value(status),
      subtotalCents: Value(subtotalCents),
      discountCents: Value(discountCents),
      totalCents: Value(totalCents),
      amountPaidCents: Value(amountPaidCents),
      changeGivenCents: Value(changeGivenCents),
      paymentMethod: Value(paymentMethod),
      syncStatus: Value(syncStatus),
      reversalOfSaleId: reversalOfSaleId == null && nullToAbsent
          ? const Value.absent()
          : Value(reversalOfSaleId),
      createdAtEpochMs: Value(createdAtEpochMs),
    );
  }

  factory SaleRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleRow(
      id: serializer.fromJson<String>(json['id']),
      shopId: serializer.fromJson<String>(json['shopId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      cashierId: serializer.fromJson<String>(json['cashierId']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      saleNumber: serializer.fromJson<String>(json['saleNumber']),
      clientTransactionId:
          serializer.fromJson<String>(json['clientTransactionId']),
      status: $SalesTable.$converterstatus
          .fromJson(serializer.fromJson<String>(json['status'])),
      subtotalCents: serializer.fromJson<int>(json['subtotalCents']),
      discountCents: serializer.fromJson<int>(json['discountCents']),
      totalCents: serializer.fromJson<int>(json['totalCents']),
      amountPaidCents: serializer.fromJson<int>(json['amountPaidCents']),
      changeGivenCents: serializer.fromJson<int>(json['changeGivenCents']),
      paymentMethod: $SalesTable.$converterpaymentMethod
          .fromJson(serializer.fromJson<String>(json['paymentMethod'])),
      syncStatus: $SalesTable.$convertersyncStatus
          .fromJson(serializer.fromJson<String>(json['syncStatus'])),
      reversalOfSaleId: serializer.fromJson<String?>(json['reversalOfSaleId']),
      createdAtEpochMs: serializer.fromJson<int>(json['createdAtEpochMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shopId': serializer.toJson<String>(shopId),
      'deviceId': serializer.toJson<String>(deviceId),
      'cashierId': serializer.toJson<String>(cashierId),
      'customerId': serializer.toJson<String?>(customerId),
      'saleNumber': serializer.toJson<String>(saleNumber),
      'clientTransactionId': serializer.toJson<String>(clientTransactionId),
      'status': serializer
          .toJson<String>($SalesTable.$converterstatus.toJson(status)),
      'subtotalCents': serializer.toJson<int>(subtotalCents),
      'discountCents': serializer.toJson<int>(discountCents),
      'totalCents': serializer.toJson<int>(totalCents),
      'amountPaidCents': serializer.toJson<int>(amountPaidCents),
      'changeGivenCents': serializer.toJson<int>(changeGivenCents),
      'paymentMethod': serializer.toJson<String>(
          $SalesTable.$converterpaymentMethod.toJson(paymentMethod)),
      'syncStatus': serializer
          .toJson<String>($SalesTable.$convertersyncStatus.toJson(syncStatus)),
      'reversalOfSaleId': serializer.toJson<String?>(reversalOfSaleId),
      'createdAtEpochMs': serializer.toJson<int>(createdAtEpochMs),
    };
  }

  SaleRow copyWith(
          {String? id,
          String? shopId,
          String? deviceId,
          String? cashierId,
          Value<String?> customerId = const Value.absent(),
          String? saleNumber,
          String? clientTransactionId,
          SaleStatus? status,
          int? subtotalCents,
          int? discountCents,
          int? totalCents,
          int? amountPaidCents,
          int? changeGivenCents,
          PaymentMethod? paymentMethod,
          SyncStatus? syncStatus,
          Value<String?> reversalOfSaleId = const Value.absent(),
          int? createdAtEpochMs}) =>
      SaleRow(
        id: id ?? this.id,
        shopId: shopId ?? this.shopId,
        deviceId: deviceId ?? this.deviceId,
        cashierId: cashierId ?? this.cashierId,
        customerId: customerId.present ? customerId.value : this.customerId,
        saleNumber: saleNumber ?? this.saleNumber,
        clientTransactionId: clientTransactionId ?? this.clientTransactionId,
        status: status ?? this.status,
        subtotalCents: subtotalCents ?? this.subtotalCents,
        discountCents: discountCents ?? this.discountCents,
        totalCents: totalCents ?? this.totalCents,
        amountPaidCents: amountPaidCents ?? this.amountPaidCents,
        changeGivenCents: changeGivenCents ?? this.changeGivenCents,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        syncStatus: syncStatus ?? this.syncStatus,
        reversalOfSaleId: reversalOfSaleId.present
            ? reversalOfSaleId.value
            : this.reversalOfSaleId,
        createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      );
  SaleRow copyWithCompanion(SalesCompanion data) {
    return SaleRow(
      id: data.id.present ? data.id.value : this.id,
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      cashierId: data.cashierId.present ? data.cashierId.value : this.cashierId,
      customerId:
          data.customerId.present ? data.customerId.value : this.customerId,
      saleNumber:
          data.saleNumber.present ? data.saleNumber.value : this.saleNumber,
      clientTransactionId: data.clientTransactionId.present
          ? data.clientTransactionId.value
          : this.clientTransactionId,
      status: data.status.present ? data.status.value : this.status,
      subtotalCents: data.subtotalCents.present
          ? data.subtotalCents.value
          : this.subtotalCents,
      discountCents: data.discountCents.present
          ? data.discountCents.value
          : this.discountCents,
      totalCents:
          data.totalCents.present ? data.totalCents.value : this.totalCents,
      amountPaidCents: data.amountPaidCents.present
          ? data.amountPaidCents.value
          : this.amountPaidCents,
      changeGivenCents: data.changeGivenCents.present
          ? data.changeGivenCents.value
          : this.changeGivenCents,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      reversalOfSaleId: data.reversalOfSaleId.present
          ? data.reversalOfSaleId.value
          : this.reversalOfSaleId,
      createdAtEpochMs: data.createdAtEpochMs.present
          ? data.createdAtEpochMs.value
          : this.createdAtEpochMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleRow(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('deviceId: $deviceId, ')
          ..write('cashierId: $cashierId, ')
          ..write('customerId: $customerId, ')
          ..write('saleNumber: $saleNumber, ')
          ..write('clientTransactionId: $clientTransactionId, ')
          ..write('status: $status, ')
          ..write('subtotalCents: $subtotalCents, ')
          ..write('discountCents: $discountCents, ')
          ..write('totalCents: $totalCents, ')
          ..write('amountPaidCents: $amountPaidCents, ')
          ..write('changeGivenCents: $changeGivenCents, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('reversalOfSaleId: $reversalOfSaleId, ')
          ..write('createdAtEpochMs: $createdAtEpochMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      shopId,
      deviceId,
      cashierId,
      customerId,
      saleNumber,
      clientTransactionId,
      status,
      subtotalCents,
      discountCents,
      totalCents,
      amountPaidCents,
      changeGivenCents,
      paymentMethod,
      syncStatus,
      reversalOfSaleId,
      createdAtEpochMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleRow &&
          other.id == this.id &&
          other.shopId == this.shopId &&
          other.deviceId == this.deviceId &&
          other.cashierId == this.cashierId &&
          other.customerId == this.customerId &&
          other.saleNumber == this.saleNumber &&
          other.clientTransactionId == this.clientTransactionId &&
          other.status == this.status &&
          other.subtotalCents == this.subtotalCents &&
          other.discountCents == this.discountCents &&
          other.totalCents == this.totalCents &&
          other.amountPaidCents == this.amountPaidCents &&
          other.changeGivenCents == this.changeGivenCents &&
          other.paymentMethod == this.paymentMethod &&
          other.syncStatus == this.syncStatus &&
          other.reversalOfSaleId == this.reversalOfSaleId &&
          other.createdAtEpochMs == this.createdAtEpochMs);
}

class SalesCompanion extends UpdateCompanion<SaleRow> {
  final Value<String> id;
  final Value<String> shopId;
  final Value<String> deviceId;
  final Value<String> cashierId;
  final Value<String?> customerId;
  final Value<String> saleNumber;
  final Value<String> clientTransactionId;
  final Value<SaleStatus> status;
  final Value<int> subtotalCents;
  final Value<int> discountCents;
  final Value<int> totalCents;
  final Value<int> amountPaidCents;
  final Value<int> changeGivenCents;
  final Value<PaymentMethod> paymentMethod;
  final Value<SyncStatus> syncStatus;
  final Value<String?> reversalOfSaleId;
  final Value<int> createdAtEpochMs;
  final Value<int> rowid;
  const SalesCompanion({
    this.id = const Value.absent(),
    this.shopId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.cashierId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.saleNumber = const Value.absent(),
    this.clientTransactionId = const Value.absent(),
    this.status = const Value.absent(),
    this.subtotalCents = const Value.absent(),
    this.discountCents = const Value.absent(),
    this.totalCents = const Value.absent(),
    this.amountPaidCents = const Value.absent(),
    this.changeGivenCents = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.reversalOfSaleId = const Value.absent(),
    this.createdAtEpochMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SalesCompanion.insert({
    required String id,
    required String shopId,
    required String deviceId,
    required String cashierId,
    this.customerId = const Value.absent(),
    required String saleNumber,
    required String clientTransactionId,
    this.status = const Value.absent(),
    required int subtotalCents,
    required int discountCents,
    required int totalCents,
    required int amountPaidCents,
    required int changeGivenCents,
    this.paymentMethod = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.reversalOfSaleId = const Value.absent(),
    required int createdAtEpochMs,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        shopId = Value(shopId),
        deviceId = Value(deviceId),
        cashierId = Value(cashierId),
        saleNumber = Value(saleNumber),
        clientTransactionId = Value(clientTransactionId),
        subtotalCents = Value(subtotalCents),
        discountCents = Value(discountCents),
        totalCents = Value(totalCents),
        amountPaidCents = Value(amountPaidCents),
        changeGivenCents = Value(changeGivenCents),
        createdAtEpochMs = Value(createdAtEpochMs);
  static Insertable<SaleRow> custom({
    Expression<String>? id,
    Expression<String>? shopId,
    Expression<String>? deviceId,
    Expression<String>? cashierId,
    Expression<String>? customerId,
    Expression<String>? saleNumber,
    Expression<String>? clientTransactionId,
    Expression<String>? status,
    Expression<int>? subtotalCents,
    Expression<int>? discountCents,
    Expression<int>? totalCents,
    Expression<int>? amountPaidCents,
    Expression<int>? changeGivenCents,
    Expression<String>? paymentMethod,
    Expression<String>? syncStatus,
    Expression<String>? reversalOfSaleId,
    Expression<int>? createdAtEpochMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shopId != null) 'shop_id': shopId,
      if (deviceId != null) 'device_id': deviceId,
      if (cashierId != null) 'cashier_id': cashierId,
      if (customerId != null) 'customer_id': customerId,
      if (saleNumber != null) 'sale_number': saleNumber,
      if (clientTransactionId != null)
        'client_transaction_id': clientTransactionId,
      if (status != null) 'status': status,
      if (subtotalCents != null) 'subtotal_cents': subtotalCents,
      if (discountCents != null) 'discount_cents': discountCents,
      if (totalCents != null) 'total_cents': totalCents,
      if (amountPaidCents != null) 'amount_paid_cents': amountPaidCents,
      if (changeGivenCents != null) 'change_given_cents': changeGivenCents,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (reversalOfSaleId != null) 'reversal_of_sale_id': reversalOfSaleId,
      if (createdAtEpochMs != null) 'created_at_epoch_ms': createdAtEpochMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SalesCompanion copyWith(
      {Value<String>? id,
      Value<String>? shopId,
      Value<String>? deviceId,
      Value<String>? cashierId,
      Value<String?>? customerId,
      Value<String>? saleNumber,
      Value<String>? clientTransactionId,
      Value<SaleStatus>? status,
      Value<int>? subtotalCents,
      Value<int>? discountCents,
      Value<int>? totalCents,
      Value<int>? amountPaidCents,
      Value<int>? changeGivenCents,
      Value<PaymentMethod>? paymentMethod,
      Value<SyncStatus>? syncStatus,
      Value<String?>? reversalOfSaleId,
      Value<int>? createdAtEpochMs,
      Value<int>? rowid}) {
    return SalesCompanion(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      deviceId: deviceId ?? this.deviceId,
      cashierId: cashierId ?? this.cashierId,
      customerId: customerId ?? this.customerId,
      saleNumber: saleNumber ?? this.saleNumber,
      clientTransactionId: clientTransactionId ?? this.clientTransactionId,
      status: status ?? this.status,
      subtotalCents: subtotalCents ?? this.subtotalCents,
      discountCents: discountCents ?? this.discountCents,
      totalCents: totalCents ?? this.totalCents,
      amountPaidCents: amountPaidCents ?? this.amountPaidCents,
      changeGivenCents: changeGivenCents ?? this.changeGivenCents,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      syncStatus: syncStatus ?? this.syncStatus,
      reversalOfSaleId: reversalOfSaleId ?? this.reversalOfSaleId,
      createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (cashierId.present) {
      map['cashier_id'] = Variable<String>(cashierId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (saleNumber.present) {
      map['sale_number'] = Variable<String>(saleNumber.value);
    }
    if (clientTransactionId.present) {
      map['client_transaction_id'] =
          Variable<String>(clientTransactionId.value);
    }
    if (status.present) {
      map['status'] =
          Variable<String>($SalesTable.$converterstatus.toSql(status.value));
    }
    if (subtotalCents.present) {
      map['subtotal_cents'] = Variable<int>(subtotalCents.value);
    }
    if (discountCents.present) {
      map['discount_cents'] = Variable<int>(discountCents.value);
    }
    if (totalCents.present) {
      map['total_cents'] = Variable<int>(totalCents.value);
    }
    if (amountPaidCents.present) {
      map['amount_paid_cents'] = Variable<int>(amountPaidCents.value);
    }
    if (changeGivenCents.present) {
      map['change_given_cents'] = Variable<int>(changeGivenCents.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(
          $SalesTable.$converterpaymentMethod.toSql(paymentMethod.value));
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(
          $SalesTable.$convertersyncStatus.toSql(syncStatus.value));
    }
    if (reversalOfSaleId.present) {
      map['reversal_of_sale_id'] = Variable<String>(reversalOfSaleId.value);
    }
    if (createdAtEpochMs.present) {
      map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SalesCompanion(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('deviceId: $deviceId, ')
          ..write('cashierId: $cashierId, ')
          ..write('customerId: $customerId, ')
          ..write('saleNumber: $saleNumber, ')
          ..write('clientTransactionId: $clientTransactionId, ')
          ..write('status: $status, ')
          ..write('subtotalCents: $subtotalCents, ')
          ..write('discountCents: $discountCents, ')
          ..write('totalCents: $totalCents, ')
          ..write('amountPaidCents: $amountPaidCents, ')
          ..write('changeGivenCents: $changeGivenCents, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('reversalOfSaleId: $reversalOfSaleId, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SaleItemsTable extends SaleItems
    with TableInfo<$SaleItemsTable, SaleItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SaleItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<String> saleId = GeneratedColumn<String>(
      'sale_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES sales (id) ON DELETE CASCADE'));
  static const VerificationMeta _productIdMeta =
      const VerificationMeta('productId');
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
      'product_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES products (id) ON DELETE RESTRICT'));
  static const VerificationMeta _productNameSnapshotMeta =
      const VerificationMeta('productNameSnapshot');
  @override
  late final GeneratedColumn<String> productNameSnapshot =
      GeneratedColumn<String>('product_name_snapshot', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _unitTypeSnapshotMeta =
      const VerificationMeta('unitTypeSnapshot');
  @override
  late final GeneratedColumnWithTypeConverter<UnitType, String>
      unitTypeSnapshot = GeneratedColumn<String>(
              'unit_type_snapshot', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<UnitType>($SaleItemsTable.$converterunitTypeSnapshot);
  static const VerificationMeta _unitPriceCentsSnapshotMeta =
      const VerificationMeta('unitPriceCentsSnapshot');
  @override
  late final GeneratedColumn<int> unitPriceCentsSnapshot = GeneratedColumn<int>(
      'unit_price_cents_snapshot', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _unitCostCentsSnapshotMeta =
      const VerificationMeta('unitCostCentsSnapshot');
  @override
  late final GeneratedColumn<int> unitCostCentsSnapshot = GeneratedColumn<int>(
      'unit_cost_cents_snapshot', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _quantityMilliMeta =
      const VerificationMeta('quantityMilli');
  @override
  late final GeneratedColumn<int> quantityMilli = GeneratedColumn<int>(
      'quantity_milli', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _lineDiscountCentsMeta =
      const VerificationMeta('lineDiscountCents');
  @override
  late final GeneratedColumn<int> lineDiscountCents = GeneratedColumn<int>(
      'line_discount_cents', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lineTotalCentsMeta =
      const VerificationMeta('lineTotalCents');
  @override
  late final GeneratedColumn<int> lineTotalCents = GeneratedColumn<int>(
      'line_total_cents', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        saleId,
        productId,
        productNameSnapshot,
        unitTypeSnapshot,
        unitPriceCentsSnapshot,
        unitCostCentsSnapshot,
        quantityMilli,
        lineDiscountCents,
        lineTotalCents
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sale_items';
  @override
  VerificationContext validateIntegrity(Insertable<SaleItemRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sale_id')) {
      context.handle(_saleIdMeta,
          saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta));
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(_productIdMeta,
          productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta));
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('product_name_snapshot')) {
      context.handle(
          _productNameSnapshotMeta,
          productNameSnapshot.isAcceptableOrUnknown(
              data['product_name_snapshot']!, _productNameSnapshotMeta));
    } else if (isInserting) {
      context.missing(_productNameSnapshotMeta);
    }
    context.handle(_unitTypeSnapshotMeta, const VerificationResult.success());
    if (data.containsKey('unit_price_cents_snapshot')) {
      context.handle(
          _unitPriceCentsSnapshotMeta,
          unitPriceCentsSnapshot.isAcceptableOrUnknown(
              data['unit_price_cents_snapshot']!, _unitPriceCentsSnapshotMeta));
    } else if (isInserting) {
      context.missing(_unitPriceCentsSnapshotMeta);
    }
    if (data.containsKey('unit_cost_cents_snapshot')) {
      context.handle(
          _unitCostCentsSnapshotMeta,
          unitCostCentsSnapshot.isAcceptableOrUnknown(
              data['unit_cost_cents_snapshot']!, _unitCostCentsSnapshotMeta));
    }
    if (data.containsKey('quantity_milli')) {
      context.handle(
          _quantityMilliMeta,
          quantityMilli.isAcceptableOrUnknown(
              data['quantity_milli']!, _quantityMilliMeta));
    } else if (isInserting) {
      context.missing(_quantityMilliMeta);
    }
    if (data.containsKey('line_discount_cents')) {
      context.handle(
          _lineDiscountCentsMeta,
          lineDiscountCents.isAcceptableOrUnknown(
              data['line_discount_cents']!, _lineDiscountCentsMeta));
    }
    if (data.containsKey('line_total_cents')) {
      context.handle(
          _lineTotalCentsMeta,
          lineTotalCents.isAcceptableOrUnknown(
              data['line_total_cents']!, _lineTotalCentsMeta));
    } else if (isInserting) {
      context.missing(_lineTotalCentsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SaleItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleItemRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      saleId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sale_id'])!,
      productId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}product_id'])!,
      productNameSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}product_name_snapshot'])!,
      unitTypeSnapshot: $SaleItemsTable.$converterunitTypeSnapshot.fromSql(
          attachedDatabase.typeMapping.read(DriftSqlType.string,
              data['${effectivePrefix}unit_type_snapshot'])!),
      unitPriceCentsSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}unit_price_cents_snapshot'])!,
      unitCostCentsSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}unit_cost_cents_snapshot']),
      quantityMilli: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quantity_milli'])!,
      lineDiscountCents: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}line_discount_cents'])!,
      lineTotalCents: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}line_total_cents'])!,
    );
  }

  @override
  $SaleItemsTable createAlias(String alias) {
    return $SaleItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<UnitType, String, String>
      $converterunitTypeSnapshot =
      const EnumNameConverter<UnitType>(UnitType.values);
}

class SaleItemRow extends DataClass implements Insertable<SaleItemRow> {
  final String id;
  final String saleId;
  final String productId;
  final String productNameSnapshot;
  final UnitType unitTypeSnapshot;
  final int unitPriceCentsSnapshot;
  final int? unitCostCentsSnapshot;
  final int quantityMilli;
  final int lineDiscountCents;
  final int lineTotalCents;
  const SaleItemRow(
      {required this.id,
      required this.saleId,
      required this.productId,
      required this.productNameSnapshot,
      required this.unitTypeSnapshot,
      required this.unitPriceCentsSnapshot,
      this.unitCostCentsSnapshot,
      required this.quantityMilli,
      required this.lineDiscountCents,
      required this.lineTotalCents});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sale_id'] = Variable<String>(saleId);
    map['product_id'] = Variable<String>(productId);
    map['product_name_snapshot'] = Variable<String>(productNameSnapshot);
    {
      map['unit_type_snapshot'] = Variable<String>(
          $SaleItemsTable.$converterunitTypeSnapshot.toSql(unitTypeSnapshot));
    }
    map['unit_price_cents_snapshot'] = Variable<int>(unitPriceCentsSnapshot);
    if (!nullToAbsent || unitCostCentsSnapshot != null) {
      map['unit_cost_cents_snapshot'] = Variable<int>(unitCostCentsSnapshot);
    }
    map['quantity_milli'] = Variable<int>(quantityMilli);
    map['line_discount_cents'] = Variable<int>(lineDiscountCents);
    map['line_total_cents'] = Variable<int>(lineTotalCents);
    return map;
  }

  SaleItemsCompanion toCompanion(bool nullToAbsent) {
    return SaleItemsCompanion(
      id: Value(id),
      saleId: Value(saleId),
      productId: Value(productId),
      productNameSnapshot: Value(productNameSnapshot),
      unitTypeSnapshot: Value(unitTypeSnapshot),
      unitPriceCentsSnapshot: Value(unitPriceCentsSnapshot),
      unitCostCentsSnapshot: unitCostCentsSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(unitCostCentsSnapshot),
      quantityMilli: Value(quantityMilli),
      lineDiscountCents: Value(lineDiscountCents),
      lineTotalCents: Value(lineTotalCents),
    );
  }

  factory SaleItemRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleItemRow(
      id: serializer.fromJson<String>(json['id']),
      saleId: serializer.fromJson<String>(json['saleId']),
      productId: serializer.fromJson<String>(json['productId']),
      productNameSnapshot:
          serializer.fromJson<String>(json['productNameSnapshot']),
      unitTypeSnapshot: $SaleItemsTable.$converterunitTypeSnapshot
          .fromJson(serializer.fromJson<String>(json['unitTypeSnapshot'])),
      unitPriceCentsSnapshot:
          serializer.fromJson<int>(json['unitPriceCentsSnapshot']),
      unitCostCentsSnapshot:
          serializer.fromJson<int?>(json['unitCostCentsSnapshot']),
      quantityMilli: serializer.fromJson<int>(json['quantityMilli']),
      lineDiscountCents: serializer.fromJson<int>(json['lineDiscountCents']),
      lineTotalCents: serializer.fromJson<int>(json['lineTotalCents']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'saleId': serializer.toJson<String>(saleId),
      'productId': serializer.toJson<String>(productId),
      'productNameSnapshot': serializer.toJson<String>(productNameSnapshot),
      'unitTypeSnapshot': serializer.toJson<String>(
          $SaleItemsTable.$converterunitTypeSnapshot.toJson(unitTypeSnapshot)),
      'unitPriceCentsSnapshot': serializer.toJson<int>(unitPriceCentsSnapshot),
      'unitCostCentsSnapshot': serializer.toJson<int?>(unitCostCentsSnapshot),
      'quantityMilli': serializer.toJson<int>(quantityMilli),
      'lineDiscountCents': serializer.toJson<int>(lineDiscountCents),
      'lineTotalCents': serializer.toJson<int>(lineTotalCents),
    };
  }

  SaleItemRow copyWith(
          {String? id,
          String? saleId,
          String? productId,
          String? productNameSnapshot,
          UnitType? unitTypeSnapshot,
          int? unitPriceCentsSnapshot,
          Value<int?> unitCostCentsSnapshot = const Value.absent(),
          int? quantityMilli,
          int? lineDiscountCents,
          int? lineTotalCents}) =>
      SaleItemRow(
        id: id ?? this.id,
        saleId: saleId ?? this.saleId,
        productId: productId ?? this.productId,
        productNameSnapshot: productNameSnapshot ?? this.productNameSnapshot,
        unitTypeSnapshot: unitTypeSnapshot ?? this.unitTypeSnapshot,
        unitPriceCentsSnapshot:
            unitPriceCentsSnapshot ?? this.unitPriceCentsSnapshot,
        unitCostCentsSnapshot: unitCostCentsSnapshot.present
            ? unitCostCentsSnapshot.value
            : this.unitCostCentsSnapshot,
        quantityMilli: quantityMilli ?? this.quantityMilli,
        lineDiscountCents: lineDiscountCents ?? this.lineDiscountCents,
        lineTotalCents: lineTotalCents ?? this.lineTotalCents,
      );
  SaleItemRow copyWithCompanion(SaleItemsCompanion data) {
    return SaleItemRow(
      id: data.id.present ? data.id.value : this.id,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      productId: data.productId.present ? data.productId.value : this.productId,
      productNameSnapshot: data.productNameSnapshot.present
          ? data.productNameSnapshot.value
          : this.productNameSnapshot,
      unitTypeSnapshot: data.unitTypeSnapshot.present
          ? data.unitTypeSnapshot.value
          : this.unitTypeSnapshot,
      unitPriceCentsSnapshot: data.unitPriceCentsSnapshot.present
          ? data.unitPriceCentsSnapshot.value
          : this.unitPriceCentsSnapshot,
      unitCostCentsSnapshot: data.unitCostCentsSnapshot.present
          ? data.unitCostCentsSnapshot.value
          : this.unitCostCentsSnapshot,
      quantityMilli: data.quantityMilli.present
          ? data.quantityMilli.value
          : this.quantityMilli,
      lineDiscountCents: data.lineDiscountCents.present
          ? data.lineDiscountCents.value
          : this.lineDiscountCents,
      lineTotalCents: data.lineTotalCents.present
          ? data.lineTotalCents.value
          : this.lineTotalCents,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleItemRow(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('productId: $productId, ')
          ..write('productNameSnapshot: $productNameSnapshot, ')
          ..write('unitTypeSnapshot: $unitTypeSnapshot, ')
          ..write('unitPriceCentsSnapshot: $unitPriceCentsSnapshot, ')
          ..write('unitCostCentsSnapshot: $unitCostCentsSnapshot, ')
          ..write('quantityMilli: $quantityMilli, ')
          ..write('lineDiscountCents: $lineDiscountCents, ')
          ..write('lineTotalCents: $lineTotalCents')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      saleId,
      productId,
      productNameSnapshot,
      unitTypeSnapshot,
      unitPriceCentsSnapshot,
      unitCostCentsSnapshot,
      quantityMilli,
      lineDiscountCents,
      lineTotalCents);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleItemRow &&
          other.id == this.id &&
          other.saleId == this.saleId &&
          other.productId == this.productId &&
          other.productNameSnapshot == this.productNameSnapshot &&
          other.unitTypeSnapshot == this.unitTypeSnapshot &&
          other.unitPriceCentsSnapshot == this.unitPriceCentsSnapshot &&
          other.unitCostCentsSnapshot == this.unitCostCentsSnapshot &&
          other.quantityMilli == this.quantityMilli &&
          other.lineDiscountCents == this.lineDiscountCents &&
          other.lineTotalCents == this.lineTotalCents);
}

class SaleItemsCompanion extends UpdateCompanion<SaleItemRow> {
  final Value<String> id;
  final Value<String> saleId;
  final Value<String> productId;
  final Value<String> productNameSnapshot;
  final Value<UnitType> unitTypeSnapshot;
  final Value<int> unitPriceCentsSnapshot;
  final Value<int?> unitCostCentsSnapshot;
  final Value<int> quantityMilli;
  final Value<int> lineDiscountCents;
  final Value<int> lineTotalCents;
  final Value<int> rowid;
  const SaleItemsCompanion({
    this.id = const Value.absent(),
    this.saleId = const Value.absent(),
    this.productId = const Value.absent(),
    this.productNameSnapshot = const Value.absent(),
    this.unitTypeSnapshot = const Value.absent(),
    this.unitPriceCentsSnapshot = const Value.absent(),
    this.unitCostCentsSnapshot = const Value.absent(),
    this.quantityMilli = const Value.absent(),
    this.lineDiscountCents = const Value.absent(),
    this.lineTotalCents = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SaleItemsCompanion.insert({
    required String id,
    required String saleId,
    required String productId,
    required String productNameSnapshot,
    required UnitType unitTypeSnapshot,
    required int unitPriceCentsSnapshot,
    this.unitCostCentsSnapshot = const Value.absent(),
    required int quantityMilli,
    this.lineDiscountCents = const Value.absent(),
    required int lineTotalCents,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        saleId = Value(saleId),
        productId = Value(productId),
        productNameSnapshot = Value(productNameSnapshot),
        unitTypeSnapshot = Value(unitTypeSnapshot),
        unitPriceCentsSnapshot = Value(unitPriceCentsSnapshot),
        quantityMilli = Value(quantityMilli),
        lineTotalCents = Value(lineTotalCents);
  static Insertable<SaleItemRow> custom({
    Expression<String>? id,
    Expression<String>? saleId,
    Expression<String>? productId,
    Expression<String>? productNameSnapshot,
    Expression<String>? unitTypeSnapshot,
    Expression<int>? unitPriceCentsSnapshot,
    Expression<int>? unitCostCentsSnapshot,
    Expression<int>? quantityMilli,
    Expression<int>? lineDiscountCents,
    Expression<int>? lineTotalCents,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (saleId != null) 'sale_id': saleId,
      if (productId != null) 'product_id': productId,
      if (productNameSnapshot != null)
        'product_name_snapshot': productNameSnapshot,
      if (unitTypeSnapshot != null) 'unit_type_snapshot': unitTypeSnapshot,
      if (unitPriceCentsSnapshot != null)
        'unit_price_cents_snapshot': unitPriceCentsSnapshot,
      if (unitCostCentsSnapshot != null)
        'unit_cost_cents_snapshot': unitCostCentsSnapshot,
      if (quantityMilli != null) 'quantity_milli': quantityMilli,
      if (lineDiscountCents != null) 'line_discount_cents': lineDiscountCents,
      if (lineTotalCents != null) 'line_total_cents': lineTotalCents,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SaleItemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? saleId,
      Value<String>? productId,
      Value<String>? productNameSnapshot,
      Value<UnitType>? unitTypeSnapshot,
      Value<int>? unitPriceCentsSnapshot,
      Value<int?>? unitCostCentsSnapshot,
      Value<int>? quantityMilli,
      Value<int>? lineDiscountCents,
      Value<int>? lineTotalCents,
      Value<int>? rowid}) {
    return SaleItemsCompanion(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      productId: productId ?? this.productId,
      productNameSnapshot: productNameSnapshot ?? this.productNameSnapshot,
      unitTypeSnapshot: unitTypeSnapshot ?? this.unitTypeSnapshot,
      unitPriceCentsSnapshot:
          unitPriceCentsSnapshot ?? this.unitPriceCentsSnapshot,
      unitCostCentsSnapshot:
          unitCostCentsSnapshot ?? this.unitCostCentsSnapshot,
      quantityMilli: quantityMilli ?? this.quantityMilli,
      lineDiscountCents: lineDiscountCents ?? this.lineDiscountCents,
      lineTotalCents: lineTotalCents ?? this.lineTotalCents,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<String>(saleId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (productNameSnapshot.present) {
      map['product_name_snapshot'] =
          Variable<String>(productNameSnapshot.value);
    }
    if (unitTypeSnapshot.present) {
      map['unit_type_snapshot'] = Variable<String>($SaleItemsTable
          .$converterunitTypeSnapshot
          .toSql(unitTypeSnapshot.value));
    }
    if (unitPriceCentsSnapshot.present) {
      map['unit_price_cents_snapshot'] =
          Variable<int>(unitPriceCentsSnapshot.value);
    }
    if (unitCostCentsSnapshot.present) {
      map['unit_cost_cents_snapshot'] =
          Variable<int>(unitCostCentsSnapshot.value);
    }
    if (quantityMilli.present) {
      map['quantity_milli'] = Variable<int>(quantityMilli.value);
    }
    if (lineDiscountCents.present) {
      map['line_discount_cents'] = Variable<int>(lineDiscountCents.value);
    }
    if (lineTotalCents.present) {
      map['line_total_cents'] = Variable<int>(lineTotalCents.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaleItemsCompanion(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('productId: $productId, ')
          ..write('productNameSnapshot: $productNameSnapshot, ')
          ..write('unitTypeSnapshot: $unitTypeSnapshot, ')
          ..write('unitPriceCentsSnapshot: $unitPriceCentsSnapshot, ')
          ..write('unitCostCentsSnapshot: $unitCostCentsSnapshot, ')
          ..write('quantityMilli: $quantityMilli, ')
          ..write('lineDiscountCents: $lineDiscountCents, ')
          ..write('lineTotalCents: $lineTotalCents, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SaleRefundsTable extends SaleRefunds
    with TableInfo<$SaleRefundsTable, SaleRefundRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SaleRefundsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
      'shop_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES shops (id) ON DELETE RESTRICT'));
  static const VerificationMeta _originalSaleIdMeta =
      const VerificationMeta('originalSaleId');
  @override
  late final GeneratedColumn<String> originalSaleId = GeneratedColumn<String>(
      'original_sale_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES sales (id) ON DELETE RESTRICT'));
  static const VerificationMeta _deviceIdMeta =
      const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
      'device_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES devices (id) ON DELETE RESTRICT'));
  static const VerificationMeta _cashierIdMeta =
      const VerificationMeta('cashierId');
  @override
  late final GeneratedColumn<String> cashierId = GeneratedColumn<String>(
      'cashier_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES users (id) ON DELETE RESTRICT'));
  static const VerificationMeta _refundNumberMeta =
      const VerificationMeta('refundNumber');
  @override
  late final GeneratedColumn<String> refundNumber = GeneratedColumn<String>(
      'refund_number', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
      'reason', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _totalRefundCentsMeta =
      const VerificationMeta('totalRefundCents');
  @override
  late final GeneratedColumn<int> totalRefundCents = GeneratedColumn<int>(
      'total_refund_cents', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _returnToStockMeta =
      const VerificationMeta('returnToStock');
  @override
  late final GeneratedColumn<bool> returnToStock = GeneratedColumn<bool>(
      'return_to_stock', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("return_to_stock" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumnWithTypeConverter<SyncStatus, String> syncStatus =
      GeneratedColumn<String>('sync_status', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('PENDING'))
          .withConverter<SyncStatus>($SaleRefundsTable.$convertersyncStatus);
  static const VerificationMeta _createdAtEpochMsMeta =
      const VerificationMeta('createdAtEpochMs');
  @override
  late final GeneratedColumn<int> createdAtEpochMs = GeneratedColumn<int>(
      'created_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        shopId,
        originalSaleId,
        deviceId,
        cashierId,
        refundNumber,
        reason,
        totalRefundCents,
        returnToStock,
        syncStatus,
        createdAtEpochMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sale_refunds';
  @override
  VerificationContext validateIntegrity(Insertable<SaleRefundRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shop_id')) {
      context.handle(_shopIdMeta,
          shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta));
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('original_sale_id')) {
      context.handle(
          _originalSaleIdMeta,
          originalSaleId.isAcceptableOrUnknown(
              data['original_sale_id']!, _originalSaleIdMeta));
    } else if (isInserting) {
      context.missing(_originalSaleIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta,
          deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('cashier_id')) {
      context.handle(_cashierIdMeta,
          cashierId.isAcceptableOrUnknown(data['cashier_id']!, _cashierIdMeta));
    } else if (isInserting) {
      context.missing(_cashierIdMeta);
    }
    if (data.containsKey('refund_number')) {
      context.handle(
          _refundNumberMeta,
          refundNumber.isAcceptableOrUnknown(
              data['refund_number']!, _refundNumberMeta));
    } else if (isInserting) {
      context.missing(_refundNumberMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(_reasonMeta,
          reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta));
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('total_refund_cents')) {
      context.handle(
          _totalRefundCentsMeta,
          totalRefundCents.isAcceptableOrUnknown(
              data['total_refund_cents']!, _totalRefundCentsMeta));
    } else if (isInserting) {
      context.missing(_totalRefundCentsMeta);
    }
    if (data.containsKey('return_to_stock')) {
      context.handle(
          _returnToStockMeta,
          returnToStock.isAcceptableOrUnknown(
              data['return_to_stock']!, _returnToStockMeta));
    }
    context.handle(_syncStatusMeta, const VerificationResult.success());
    if (data.containsKey('created_at_epoch_ms')) {
      context.handle(
          _createdAtEpochMsMeta,
          createdAtEpochMs.isAcceptableOrUnknown(
              data['created_at_epoch_ms']!, _createdAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtEpochMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SaleRefundRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleRefundRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      shopId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shop_id'])!,
      originalSaleId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}original_sale_id'])!,
      deviceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id'])!,
      cashierId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cashier_id'])!,
      refundNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}refund_number'])!,
      reason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reason'])!,
      totalRefundCents: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}total_refund_cents'])!,
      returnToStock: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}return_to_stock'])!,
      syncStatus: $SaleRefundsTable.$convertersyncStatus.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}sync_status'])!),
      createdAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}created_at_epoch_ms'])!,
    );
  }

  @override
  $SaleRefundsTable createAlias(String alias) {
    return $SaleRefundsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncStatus, String, String> $convertersyncStatus =
      const EnumNameConverter<SyncStatus>(SyncStatus.values);
}

class SaleRefundRow extends DataClass implements Insertable<SaleRefundRow> {
  final String id;
  final String shopId;
  final String originalSaleId;
  final String deviceId;
  final String cashierId;
  final String refundNumber;
  final String reason;
  final int totalRefundCents;
  final bool returnToStock;
  final SyncStatus syncStatus;
  final int createdAtEpochMs;
  const SaleRefundRow(
      {required this.id,
      required this.shopId,
      required this.originalSaleId,
      required this.deviceId,
      required this.cashierId,
      required this.refundNumber,
      required this.reason,
      required this.totalRefundCents,
      required this.returnToStock,
      required this.syncStatus,
      required this.createdAtEpochMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shop_id'] = Variable<String>(shopId);
    map['original_sale_id'] = Variable<String>(originalSaleId);
    map['device_id'] = Variable<String>(deviceId);
    map['cashier_id'] = Variable<String>(cashierId);
    map['refund_number'] = Variable<String>(refundNumber);
    map['reason'] = Variable<String>(reason);
    map['total_refund_cents'] = Variable<int>(totalRefundCents);
    map['return_to_stock'] = Variable<bool>(returnToStock);
    {
      map['sync_status'] = Variable<String>(
          $SaleRefundsTable.$convertersyncStatus.toSql(syncStatus));
    }
    map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs);
    return map;
  }

  SaleRefundsCompanion toCompanion(bool nullToAbsent) {
    return SaleRefundsCompanion(
      id: Value(id),
      shopId: Value(shopId),
      originalSaleId: Value(originalSaleId),
      deviceId: Value(deviceId),
      cashierId: Value(cashierId),
      refundNumber: Value(refundNumber),
      reason: Value(reason),
      totalRefundCents: Value(totalRefundCents),
      returnToStock: Value(returnToStock),
      syncStatus: Value(syncStatus),
      createdAtEpochMs: Value(createdAtEpochMs),
    );
  }

  factory SaleRefundRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleRefundRow(
      id: serializer.fromJson<String>(json['id']),
      shopId: serializer.fromJson<String>(json['shopId']),
      originalSaleId: serializer.fromJson<String>(json['originalSaleId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      cashierId: serializer.fromJson<String>(json['cashierId']),
      refundNumber: serializer.fromJson<String>(json['refundNumber']),
      reason: serializer.fromJson<String>(json['reason']),
      totalRefundCents: serializer.fromJson<int>(json['totalRefundCents']),
      returnToStock: serializer.fromJson<bool>(json['returnToStock']),
      syncStatus: $SaleRefundsTable.$convertersyncStatus
          .fromJson(serializer.fromJson<String>(json['syncStatus'])),
      createdAtEpochMs: serializer.fromJson<int>(json['createdAtEpochMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shopId': serializer.toJson<String>(shopId),
      'originalSaleId': serializer.toJson<String>(originalSaleId),
      'deviceId': serializer.toJson<String>(deviceId),
      'cashierId': serializer.toJson<String>(cashierId),
      'refundNumber': serializer.toJson<String>(refundNumber),
      'reason': serializer.toJson<String>(reason),
      'totalRefundCents': serializer.toJson<int>(totalRefundCents),
      'returnToStock': serializer.toJson<bool>(returnToStock),
      'syncStatus': serializer.toJson<String>(
          $SaleRefundsTable.$convertersyncStatus.toJson(syncStatus)),
      'createdAtEpochMs': serializer.toJson<int>(createdAtEpochMs),
    };
  }

  SaleRefundRow copyWith(
          {String? id,
          String? shopId,
          String? originalSaleId,
          String? deviceId,
          String? cashierId,
          String? refundNumber,
          String? reason,
          int? totalRefundCents,
          bool? returnToStock,
          SyncStatus? syncStatus,
          int? createdAtEpochMs}) =>
      SaleRefundRow(
        id: id ?? this.id,
        shopId: shopId ?? this.shopId,
        originalSaleId: originalSaleId ?? this.originalSaleId,
        deviceId: deviceId ?? this.deviceId,
        cashierId: cashierId ?? this.cashierId,
        refundNumber: refundNumber ?? this.refundNumber,
        reason: reason ?? this.reason,
        totalRefundCents: totalRefundCents ?? this.totalRefundCents,
        returnToStock: returnToStock ?? this.returnToStock,
        syncStatus: syncStatus ?? this.syncStatus,
        createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      );
  SaleRefundRow copyWithCompanion(SaleRefundsCompanion data) {
    return SaleRefundRow(
      id: data.id.present ? data.id.value : this.id,
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      originalSaleId: data.originalSaleId.present
          ? data.originalSaleId.value
          : this.originalSaleId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      cashierId: data.cashierId.present ? data.cashierId.value : this.cashierId,
      refundNumber: data.refundNumber.present
          ? data.refundNumber.value
          : this.refundNumber,
      reason: data.reason.present ? data.reason.value : this.reason,
      totalRefundCents: data.totalRefundCents.present
          ? data.totalRefundCents.value
          : this.totalRefundCents,
      returnToStock: data.returnToStock.present
          ? data.returnToStock.value
          : this.returnToStock,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      createdAtEpochMs: data.createdAtEpochMs.present
          ? data.createdAtEpochMs.value
          : this.createdAtEpochMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleRefundRow(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('originalSaleId: $originalSaleId, ')
          ..write('deviceId: $deviceId, ')
          ..write('cashierId: $cashierId, ')
          ..write('refundNumber: $refundNumber, ')
          ..write('reason: $reason, ')
          ..write('totalRefundCents: $totalRefundCents, ')
          ..write('returnToStock: $returnToStock, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAtEpochMs: $createdAtEpochMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      shopId,
      originalSaleId,
      deviceId,
      cashierId,
      refundNumber,
      reason,
      totalRefundCents,
      returnToStock,
      syncStatus,
      createdAtEpochMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleRefundRow &&
          other.id == this.id &&
          other.shopId == this.shopId &&
          other.originalSaleId == this.originalSaleId &&
          other.deviceId == this.deviceId &&
          other.cashierId == this.cashierId &&
          other.refundNumber == this.refundNumber &&
          other.reason == this.reason &&
          other.totalRefundCents == this.totalRefundCents &&
          other.returnToStock == this.returnToStock &&
          other.syncStatus == this.syncStatus &&
          other.createdAtEpochMs == this.createdAtEpochMs);
}

class SaleRefundsCompanion extends UpdateCompanion<SaleRefundRow> {
  final Value<String> id;
  final Value<String> shopId;
  final Value<String> originalSaleId;
  final Value<String> deviceId;
  final Value<String> cashierId;
  final Value<String> refundNumber;
  final Value<String> reason;
  final Value<int> totalRefundCents;
  final Value<bool> returnToStock;
  final Value<SyncStatus> syncStatus;
  final Value<int> createdAtEpochMs;
  final Value<int> rowid;
  const SaleRefundsCompanion({
    this.id = const Value.absent(),
    this.shopId = const Value.absent(),
    this.originalSaleId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.cashierId = const Value.absent(),
    this.refundNumber = const Value.absent(),
    this.reason = const Value.absent(),
    this.totalRefundCents = const Value.absent(),
    this.returnToStock = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAtEpochMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SaleRefundsCompanion.insert({
    required String id,
    required String shopId,
    required String originalSaleId,
    required String deviceId,
    required String cashierId,
    required String refundNumber,
    required String reason,
    required int totalRefundCents,
    this.returnToStock = const Value.absent(),
    this.syncStatus = const Value.absent(),
    required int createdAtEpochMs,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        shopId = Value(shopId),
        originalSaleId = Value(originalSaleId),
        deviceId = Value(deviceId),
        cashierId = Value(cashierId),
        refundNumber = Value(refundNumber),
        reason = Value(reason),
        totalRefundCents = Value(totalRefundCents),
        createdAtEpochMs = Value(createdAtEpochMs);
  static Insertable<SaleRefundRow> custom({
    Expression<String>? id,
    Expression<String>? shopId,
    Expression<String>? originalSaleId,
    Expression<String>? deviceId,
    Expression<String>? cashierId,
    Expression<String>? refundNumber,
    Expression<String>? reason,
    Expression<int>? totalRefundCents,
    Expression<bool>? returnToStock,
    Expression<String>? syncStatus,
    Expression<int>? createdAtEpochMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shopId != null) 'shop_id': shopId,
      if (originalSaleId != null) 'original_sale_id': originalSaleId,
      if (deviceId != null) 'device_id': deviceId,
      if (cashierId != null) 'cashier_id': cashierId,
      if (refundNumber != null) 'refund_number': refundNumber,
      if (reason != null) 'reason': reason,
      if (totalRefundCents != null) 'total_refund_cents': totalRefundCents,
      if (returnToStock != null) 'return_to_stock': returnToStock,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAtEpochMs != null) 'created_at_epoch_ms': createdAtEpochMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SaleRefundsCompanion copyWith(
      {Value<String>? id,
      Value<String>? shopId,
      Value<String>? originalSaleId,
      Value<String>? deviceId,
      Value<String>? cashierId,
      Value<String>? refundNumber,
      Value<String>? reason,
      Value<int>? totalRefundCents,
      Value<bool>? returnToStock,
      Value<SyncStatus>? syncStatus,
      Value<int>? createdAtEpochMs,
      Value<int>? rowid}) {
    return SaleRefundsCompanion(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      originalSaleId: originalSaleId ?? this.originalSaleId,
      deviceId: deviceId ?? this.deviceId,
      cashierId: cashierId ?? this.cashierId,
      refundNumber: refundNumber ?? this.refundNumber,
      reason: reason ?? this.reason,
      totalRefundCents: totalRefundCents ?? this.totalRefundCents,
      returnToStock: returnToStock ?? this.returnToStock,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (originalSaleId.present) {
      map['original_sale_id'] = Variable<String>(originalSaleId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (cashierId.present) {
      map['cashier_id'] = Variable<String>(cashierId.value);
    }
    if (refundNumber.present) {
      map['refund_number'] = Variable<String>(refundNumber.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (totalRefundCents.present) {
      map['total_refund_cents'] = Variable<int>(totalRefundCents.value);
    }
    if (returnToStock.present) {
      map['return_to_stock'] = Variable<bool>(returnToStock.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(
          $SaleRefundsTable.$convertersyncStatus.toSql(syncStatus.value));
    }
    if (createdAtEpochMs.present) {
      map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaleRefundsCompanion(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('originalSaleId: $originalSaleId, ')
          ..write('deviceId: $deviceId, ')
          ..write('cashierId: $cashierId, ')
          ..write('refundNumber: $refundNumber, ')
          ..write('reason: $reason, ')
          ..write('totalRefundCents: $totalRefundCents, ')
          ..write('returnToStock: $returnToStock, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SaleRefundItemsTable extends SaleRefundItems
    with TableInfo<$SaleRefundItemsTable, SaleRefundItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SaleRefundItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _refundIdMeta =
      const VerificationMeta('refundId');
  @override
  late final GeneratedColumn<String> refundId = GeneratedColumn<String>(
      'refund_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES sale_refunds (id) ON DELETE CASCADE'));
  static const VerificationMeta _originalSaleItemIdMeta =
      const VerificationMeta('originalSaleItemId');
  @override
  late final GeneratedColumn<String> originalSaleItemId =
      GeneratedColumn<String>('original_sale_item_id', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: true,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'REFERENCES sale_items (id) ON DELETE RESTRICT'));
  static const VerificationMeta _productIdMeta =
      const VerificationMeta('productId');
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
      'product_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES products (id) ON DELETE RESTRICT'));
  static const VerificationMeta _quantityRefundedMilliMeta =
      const VerificationMeta('quantityRefundedMilli');
  @override
  late final GeneratedColumn<int> quantityRefundedMilli = GeneratedColumn<int>(
      'quantity_refunded_milli', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _refundAmountCentsMeta =
      const VerificationMeta('refundAmountCents');
  @override
  late final GeneratedColumn<int> refundAmountCents = GeneratedColumn<int>(
      'refund_amount_cents', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        refundId,
        originalSaleItemId,
        productId,
        quantityRefundedMilli,
        refundAmountCents
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sale_refund_items';
  @override
  VerificationContext validateIntegrity(Insertable<SaleRefundItemRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('refund_id')) {
      context.handle(_refundIdMeta,
          refundId.isAcceptableOrUnknown(data['refund_id']!, _refundIdMeta));
    } else if (isInserting) {
      context.missing(_refundIdMeta);
    }
    if (data.containsKey('original_sale_item_id')) {
      context.handle(
          _originalSaleItemIdMeta,
          originalSaleItemId.isAcceptableOrUnknown(
              data['original_sale_item_id']!, _originalSaleItemIdMeta));
    } else if (isInserting) {
      context.missing(_originalSaleItemIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(_productIdMeta,
          productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta));
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('quantity_refunded_milli')) {
      context.handle(
          _quantityRefundedMilliMeta,
          quantityRefundedMilli.isAcceptableOrUnknown(
              data['quantity_refunded_milli']!, _quantityRefundedMilliMeta));
    } else if (isInserting) {
      context.missing(_quantityRefundedMilliMeta);
    }
    if (data.containsKey('refund_amount_cents')) {
      context.handle(
          _refundAmountCentsMeta,
          refundAmountCents.isAcceptableOrUnknown(
              data['refund_amount_cents']!, _refundAmountCentsMeta));
    } else if (isInserting) {
      context.missing(_refundAmountCentsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SaleRefundItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleRefundItemRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      refundId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}refund_id'])!,
      originalSaleItemId: attachedDatabase.typeMapping.read(DriftSqlType.string,
          data['${effectivePrefix}original_sale_item_id'])!,
      productId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}product_id'])!,
      quantityRefundedMilli: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}quantity_refunded_milli'])!,
      refundAmountCents: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}refund_amount_cents'])!,
    );
  }

  @override
  $SaleRefundItemsTable createAlias(String alias) {
    return $SaleRefundItemsTable(attachedDatabase, alias);
  }
}

class SaleRefundItemRow extends DataClass
    implements Insertable<SaleRefundItemRow> {
  final String id;
  final String refundId;
  final String originalSaleItemId;
  final String productId;
  final int quantityRefundedMilli;
  final int refundAmountCents;
  const SaleRefundItemRow(
      {required this.id,
      required this.refundId,
      required this.originalSaleItemId,
      required this.productId,
      required this.quantityRefundedMilli,
      required this.refundAmountCents});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['refund_id'] = Variable<String>(refundId);
    map['original_sale_item_id'] = Variable<String>(originalSaleItemId);
    map['product_id'] = Variable<String>(productId);
    map['quantity_refunded_milli'] = Variable<int>(quantityRefundedMilli);
    map['refund_amount_cents'] = Variable<int>(refundAmountCents);
    return map;
  }

  SaleRefundItemsCompanion toCompanion(bool nullToAbsent) {
    return SaleRefundItemsCompanion(
      id: Value(id),
      refundId: Value(refundId),
      originalSaleItemId: Value(originalSaleItemId),
      productId: Value(productId),
      quantityRefundedMilli: Value(quantityRefundedMilli),
      refundAmountCents: Value(refundAmountCents),
    );
  }

  factory SaleRefundItemRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleRefundItemRow(
      id: serializer.fromJson<String>(json['id']),
      refundId: serializer.fromJson<String>(json['refundId']),
      originalSaleItemId:
          serializer.fromJson<String>(json['originalSaleItemId']),
      productId: serializer.fromJson<String>(json['productId']),
      quantityRefundedMilli:
          serializer.fromJson<int>(json['quantityRefundedMilli']),
      refundAmountCents: serializer.fromJson<int>(json['refundAmountCents']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'refundId': serializer.toJson<String>(refundId),
      'originalSaleItemId': serializer.toJson<String>(originalSaleItemId),
      'productId': serializer.toJson<String>(productId),
      'quantityRefundedMilli': serializer.toJson<int>(quantityRefundedMilli),
      'refundAmountCents': serializer.toJson<int>(refundAmountCents),
    };
  }

  SaleRefundItemRow copyWith(
          {String? id,
          String? refundId,
          String? originalSaleItemId,
          String? productId,
          int? quantityRefundedMilli,
          int? refundAmountCents}) =>
      SaleRefundItemRow(
        id: id ?? this.id,
        refundId: refundId ?? this.refundId,
        originalSaleItemId: originalSaleItemId ?? this.originalSaleItemId,
        productId: productId ?? this.productId,
        quantityRefundedMilli:
            quantityRefundedMilli ?? this.quantityRefundedMilli,
        refundAmountCents: refundAmountCents ?? this.refundAmountCents,
      );
  SaleRefundItemRow copyWithCompanion(SaleRefundItemsCompanion data) {
    return SaleRefundItemRow(
      id: data.id.present ? data.id.value : this.id,
      refundId: data.refundId.present ? data.refundId.value : this.refundId,
      originalSaleItemId: data.originalSaleItemId.present
          ? data.originalSaleItemId.value
          : this.originalSaleItemId,
      productId: data.productId.present ? data.productId.value : this.productId,
      quantityRefundedMilli: data.quantityRefundedMilli.present
          ? data.quantityRefundedMilli.value
          : this.quantityRefundedMilli,
      refundAmountCents: data.refundAmountCents.present
          ? data.refundAmountCents.value
          : this.refundAmountCents,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleRefundItemRow(')
          ..write('id: $id, ')
          ..write('refundId: $refundId, ')
          ..write('originalSaleItemId: $originalSaleItemId, ')
          ..write('productId: $productId, ')
          ..write('quantityRefundedMilli: $quantityRefundedMilli, ')
          ..write('refundAmountCents: $refundAmountCents')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, refundId, originalSaleItemId, productId,
      quantityRefundedMilli, refundAmountCents);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleRefundItemRow &&
          other.id == this.id &&
          other.refundId == this.refundId &&
          other.originalSaleItemId == this.originalSaleItemId &&
          other.productId == this.productId &&
          other.quantityRefundedMilli == this.quantityRefundedMilli &&
          other.refundAmountCents == this.refundAmountCents);
}

class SaleRefundItemsCompanion extends UpdateCompanion<SaleRefundItemRow> {
  final Value<String> id;
  final Value<String> refundId;
  final Value<String> originalSaleItemId;
  final Value<String> productId;
  final Value<int> quantityRefundedMilli;
  final Value<int> refundAmountCents;
  final Value<int> rowid;
  const SaleRefundItemsCompanion({
    this.id = const Value.absent(),
    this.refundId = const Value.absent(),
    this.originalSaleItemId = const Value.absent(),
    this.productId = const Value.absent(),
    this.quantityRefundedMilli = const Value.absent(),
    this.refundAmountCents = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SaleRefundItemsCompanion.insert({
    required String id,
    required String refundId,
    required String originalSaleItemId,
    required String productId,
    required int quantityRefundedMilli,
    required int refundAmountCents,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        refundId = Value(refundId),
        originalSaleItemId = Value(originalSaleItemId),
        productId = Value(productId),
        quantityRefundedMilli = Value(quantityRefundedMilli),
        refundAmountCents = Value(refundAmountCents);
  static Insertable<SaleRefundItemRow> custom({
    Expression<String>? id,
    Expression<String>? refundId,
    Expression<String>? originalSaleItemId,
    Expression<String>? productId,
    Expression<int>? quantityRefundedMilli,
    Expression<int>? refundAmountCents,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (refundId != null) 'refund_id': refundId,
      if (originalSaleItemId != null)
        'original_sale_item_id': originalSaleItemId,
      if (productId != null) 'product_id': productId,
      if (quantityRefundedMilli != null)
        'quantity_refunded_milli': quantityRefundedMilli,
      if (refundAmountCents != null) 'refund_amount_cents': refundAmountCents,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SaleRefundItemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? refundId,
      Value<String>? originalSaleItemId,
      Value<String>? productId,
      Value<int>? quantityRefundedMilli,
      Value<int>? refundAmountCents,
      Value<int>? rowid}) {
    return SaleRefundItemsCompanion(
      id: id ?? this.id,
      refundId: refundId ?? this.refundId,
      originalSaleItemId: originalSaleItemId ?? this.originalSaleItemId,
      productId: productId ?? this.productId,
      quantityRefundedMilli:
          quantityRefundedMilli ?? this.quantityRefundedMilli,
      refundAmountCents: refundAmountCents ?? this.refundAmountCents,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (refundId.present) {
      map['refund_id'] = Variable<String>(refundId.value);
    }
    if (originalSaleItemId.present) {
      map['original_sale_item_id'] = Variable<String>(originalSaleItemId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (quantityRefundedMilli.present) {
      map['quantity_refunded_milli'] =
          Variable<int>(quantityRefundedMilli.value);
    }
    if (refundAmountCents.present) {
      map['refund_amount_cents'] = Variable<int>(refundAmountCents.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaleRefundItemsCompanion(')
          ..write('id: $id, ')
          ..write('refundId: $refundId, ')
          ..write('originalSaleItemId: $originalSaleItemId, ')
          ..write('productId: $productId, ')
          ..write('quantityRefundedMilli: $quantityRefundedMilli, ')
          ..write('refundAmountCents: $refundAmountCents, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PaymentsTable extends Payments
    with TableInfo<$PaymentsTable, PaymentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<String> saleId = GeneratedColumn<String>(
      'sale_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES sales (id) ON DELETE CASCADE'));
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
      'shop_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES shops (id) ON DELETE RESTRICT'));
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumnWithTypeConverter<PaymentMethod, String> method =
      GeneratedColumn<String>('method', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('CASH'))
          .withConverter<PaymentMethod>($PaymentsTable.$convertermethod);
  static const VerificationMeta _amountTenderedCentsMeta =
      const VerificationMeta('amountTenderedCents');
  @override
  late final GeneratedColumn<int> amountTenderedCents = GeneratedColumn<int>(
      'amount_tendered_cents', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _changeGivenCentsMeta =
      const VerificationMeta('changeGivenCents');
  @override
  late final GeneratedColumn<int> changeGivenCents = GeneratedColumn<int>(
      'change_given_cents', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _netAmountCentsMeta =
      const VerificationMeta('netAmountCents');
  @override
  late final GeneratedColumn<int> netAmountCents = GeneratedColumn<int>(
      'net_amount_cents', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtEpochMsMeta =
      const VerificationMeta('createdAtEpochMs');
  @override
  late final GeneratedColumn<int> createdAtEpochMs = GeneratedColumn<int>(
      'created_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        saleId,
        shopId,
        method,
        amountTenderedCents,
        changeGivenCents,
        netAmountCents,
        createdAtEpochMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payments';
  @override
  VerificationContext validateIntegrity(Insertable<PaymentRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sale_id')) {
      context.handle(_saleIdMeta,
          saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta));
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('shop_id')) {
      context.handle(_shopIdMeta,
          shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta));
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    context.handle(_methodMeta, const VerificationResult.success());
    if (data.containsKey('amount_tendered_cents')) {
      context.handle(
          _amountTenderedCentsMeta,
          amountTenderedCents.isAcceptableOrUnknown(
              data['amount_tendered_cents']!, _amountTenderedCentsMeta));
    } else if (isInserting) {
      context.missing(_amountTenderedCentsMeta);
    }
    if (data.containsKey('change_given_cents')) {
      context.handle(
          _changeGivenCentsMeta,
          changeGivenCents.isAcceptableOrUnknown(
              data['change_given_cents']!, _changeGivenCentsMeta));
    } else if (isInserting) {
      context.missing(_changeGivenCentsMeta);
    }
    if (data.containsKey('net_amount_cents')) {
      context.handle(
          _netAmountCentsMeta,
          netAmountCents.isAcceptableOrUnknown(
              data['net_amount_cents']!, _netAmountCentsMeta));
    } else if (isInserting) {
      context.missing(_netAmountCentsMeta);
    }
    if (data.containsKey('created_at_epoch_ms')) {
      context.handle(
          _createdAtEpochMsMeta,
          createdAtEpochMs.isAcceptableOrUnknown(
              data['created_at_epoch_ms']!, _createdAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtEpochMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      saleId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sale_id'])!,
      shopId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shop_id'])!,
      method: $PaymentsTable.$convertermethod.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}method'])!),
      amountTenderedCents: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}amount_tendered_cents'])!,
      changeGivenCents: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}change_given_cents'])!,
      netAmountCents: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}net_amount_cents'])!,
      createdAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}created_at_epoch_ms'])!,
    );
  }

  @override
  $PaymentsTable createAlias(String alias) {
    return $PaymentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PaymentMethod, String, String> $convertermethod =
      const EnumNameConverter<PaymentMethod>(PaymentMethod.values);
}

class PaymentRow extends DataClass implements Insertable<PaymentRow> {
  final String id;
  final String saleId;
  final String shopId;
  final PaymentMethod method;
  final int amountTenderedCents;
  final int changeGivenCents;
  final int netAmountCents;
  final int createdAtEpochMs;
  const PaymentRow(
      {required this.id,
      required this.saleId,
      required this.shopId,
      required this.method,
      required this.amountTenderedCents,
      required this.changeGivenCents,
      required this.netAmountCents,
      required this.createdAtEpochMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sale_id'] = Variable<String>(saleId);
    map['shop_id'] = Variable<String>(shopId);
    {
      map['method'] =
          Variable<String>($PaymentsTable.$convertermethod.toSql(method));
    }
    map['amount_tendered_cents'] = Variable<int>(amountTenderedCents);
    map['change_given_cents'] = Variable<int>(changeGivenCents);
    map['net_amount_cents'] = Variable<int>(netAmountCents);
    map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs);
    return map;
  }

  PaymentsCompanion toCompanion(bool nullToAbsent) {
    return PaymentsCompanion(
      id: Value(id),
      saleId: Value(saleId),
      shopId: Value(shopId),
      method: Value(method),
      amountTenderedCents: Value(amountTenderedCents),
      changeGivenCents: Value(changeGivenCents),
      netAmountCents: Value(netAmountCents),
      createdAtEpochMs: Value(createdAtEpochMs),
    );
  }

  factory PaymentRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentRow(
      id: serializer.fromJson<String>(json['id']),
      saleId: serializer.fromJson<String>(json['saleId']),
      shopId: serializer.fromJson<String>(json['shopId']),
      method: $PaymentsTable.$convertermethod
          .fromJson(serializer.fromJson<String>(json['method'])),
      amountTenderedCents:
          serializer.fromJson<int>(json['amountTenderedCents']),
      changeGivenCents: serializer.fromJson<int>(json['changeGivenCents']),
      netAmountCents: serializer.fromJson<int>(json['netAmountCents']),
      createdAtEpochMs: serializer.fromJson<int>(json['createdAtEpochMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'saleId': serializer.toJson<String>(saleId),
      'shopId': serializer.toJson<String>(shopId),
      'method': serializer
          .toJson<String>($PaymentsTable.$convertermethod.toJson(method)),
      'amountTenderedCents': serializer.toJson<int>(amountTenderedCents),
      'changeGivenCents': serializer.toJson<int>(changeGivenCents),
      'netAmountCents': serializer.toJson<int>(netAmountCents),
      'createdAtEpochMs': serializer.toJson<int>(createdAtEpochMs),
    };
  }

  PaymentRow copyWith(
          {String? id,
          String? saleId,
          String? shopId,
          PaymentMethod? method,
          int? amountTenderedCents,
          int? changeGivenCents,
          int? netAmountCents,
          int? createdAtEpochMs}) =>
      PaymentRow(
        id: id ?? this.id,
        saleId: saleId ?? this.saleId,
        shopId: shopId ?? this.shopId,
        method: method ?? this.method,
        amountTenderedCents: amountTenderedCents ?? this.amountTenderedCents,
        changeGivenCents: changeGivenCents ?? this.changeGivenCents,
        netAmountCents: netAmountCents ?? this.netAmountCents,
        createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      );
  PaymentRow copyWithCompanion(PaymentsCompanion data) {
    return PaymentRow(
      id: data.id.present ? data.id.value : this.id,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      method: data.method.present ? data.method.value : this.method,
      amountTenderedCents: data.amountTenderedCents.present
          ? data.amountTenderedCents.value
          : this.amountTenderedCents,
      changeGivenCents: data.changeGivenCents.present
          ? data.changeGivenCents.value
          : this.changeGivenCents,
      netAmountCents: data.netAmountCents.present
          ? data.netAmountCents.value
          : this.netAmountCents,
      createdAtEpochMs: data.createdAtEpochMs.present
          ? data.createdAtEpochMs.value
          : this.createdAtEpochMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentRow(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('shopId: $shopId, ')
          ..write('method: $method, ')
          ..write('amountTenderedCents: $amountTenderedCents, ')
          ..write('changeGivenCents: $changeGivenCents, ')
          ..write('netAmountCents: $netAmountCents, ')
          ..write('createdAtEpochMs: $createdAtEpochMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, saleId, shopId, method,
      amountTenderedCents, changeGivenCents, netAmountCents, createdAtEpochMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentRow &&
          other.id == this.id &&
          other.saleId == this.saleId &&
          other.shopId == this.shopId &&
          other.method == this.method &&
          other.amountTenderedCents == this.amountTenderedCents &&
          other.changeGivenCents == this.changeGivenCents &&
          other.netAmountCents == this.netAmountCents &&
          other.createdAtEpochMs == this.createdAtEpochMs);
}

class PaymentsCompanion extends UpdateCompanion<PaymentRow> {
  final Value<String> id;
  final Value<String> saleId;
  final Value<String> shopId;
  final Value<PaymentMethod> method;
  final Value<int> amountTenderedCents;
  final Value<int> changeGivenCents;
  final Value<int> netAmountCents;
  final Value<int> createdAtEpochMs;
  final Value<int> rowid;
  const PaymentsCompanion({
    this.id = const Value.absent(),
    this.saleId = const Value.absent(),
    this.shopId = const Value.absent(),
    this.method = const Value.absent(),
    this.amountTenderedCents = const Value.absent(),
    this.changeGivenCents = const Value.absent(),
    this.netAmountCents = const Value.absent(),
    this.createdAtEpochMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaymentsCompanion.insert({
    required String id,
    required String saleId,
    required String shopId,
    this.method = const Value.absent(),
    required int amountTenderedCents,
    required int changeGivenCents,
    required int netAmountCents,
    required int createdAtEpochMs,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        saleId = Value(saleId),
        shopId = Value(shopId),
        amountTenderedCents = Value(amountTenderedCents),
        changeGivenCents = Value(changeGivenCents),
        netAmountCents = Value(netAmountCents),
        createdAtEpochMs = Value(createdAtEpochMs);
  static Insertable<PaymentRow> custom({
    Expression<String>? id,
    Expression<String>? saleId,
    Expression<String>? shopId,
    Expression<String>? method,
    Expression<int>? amountTenderedCents,
    Expression<int>? changeGivenCents,
    Expression<int>? netAmountCents,
    Expression<int>? createdAtEpochMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (saleId != null) 'sale_id': saleId,
      if (shopId != null) 'shop_id': shopId,
      if (method != null) 'method': method,
      if (amountTenderedCents != null)
        'amount_tendered_cents': amountTenderedCents,
      if (changeGivenCents != null) 'change_given_cents': changeGivenCents,
      if (netAmountCents != null) 'net_amount_cents': netAmountCents,
      if (createdAtEpochMs != null) 'created_at_epoch_ms': createdAtEpochMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaymentsCompanion copyWith(
      {Value<String>? id,
      Value<String>? saleId,
      Value<String>? shopId,
      Value<PaymentMethod>? method,
      Value<int>? amountTenderedCents,
      Value<int>? changeGivenCents,
      Value<int>? netAmountCents,
      Value<int>? createdAtEpochMs,
      Value<int>? rowid}) {
    return PaymentsCompanion(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      shopId: shopId ?? this.shopId,
      method: method ?? this.method,
      amountTenderedCents: amountTenderedCents ?? this.amountTenderedCents,
      changeGivenCents: changeGivenCents ?? this.changeGivenCents,
      netAmountCents: netAmountCents ?? this.netAmountCents,
      createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<String>(saleId.value);
    }
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (method.present) {
      map['method'] =
          Variable<String>($PaymentsTable.$convertermethod.toSql(method.value));
    }
    if (amountTenderedCents.present) {
      map['amount_tendered_cents'] = Variable<int>(amountTenderedCents.value);
    }
    if (changeGivenCents.present) {
      map['change_given_cents'] = Variable<int>(changeGivenCents.value);
    }
    if (netAmountCents.present) {
      map['net_amount_cents'] = Variable<int>(netAmountCents.value);
    }
    if (createdAtEpochMs.present) {
      map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentsCompanion(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('shopId: $shopId, ')
          ..write('method: $method, ')
          ..write('amountTenderedCents: $amountTenderedCents, ')
          ..write('changeGivenCents: $changeGivenCents, ')
          ..write('netAmountCents: $netAmountCents, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockMovementsTable extends StockMovements
    with TableInfo<$StockMovementsTable, StockMovementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
      'shop_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES shops (id) ON DELETE RESTRICT'));
  static const VerificationMeta _productIdMeta =
      const VerificationMeta('productId');
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
      'product_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES products (id) ON DELETE RESTRICT'));
  static const VerificationMeta _deviceIdMeta =
      const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
      'device_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES devices (id) ON DELETE RESTRICT'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES users (id) ON DELETE RESTRICT'));
  static const VerificationMeta _movementTypeMeta =
      const VerificationMeta('movementType');
  @override
  late final GeneratedColumnWithTypeConverter<StockMovementType, String>
      movementType = GeneratedColumn<String>(
              'movement_type', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<StockMovementType>(
              $StockMovementsTable.$convertermovementType);
  static const VerificationMeta _quantityDeltaMilliMeta =
      const VerificationMeta('quantityDeltaMilli');
  @override
  late final GeneratedColumn<int> quantityDeltaMilli = GeneratedColumn<int>(
      'quantity_delta_milli', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _balanceAfterMilliMeta =
      const VerificationMeta('balanceAfterMilli');
  @override
  late final GeneratedColumn<int> balanceAfterMilli = GeneratedColumn<int>(
      'balance_after_milli', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _referenceIdMeta =
      const VerificationMeta('referenceId');
  @override
  late final GeneratedColumn<String> referenceId = GeneratedColumn<String>(
      'reference_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _clientOperationIdMeta =
      const VerificationMeta('clientOperationId');
  @override
  late final GeneratedColumn<String> clientOperationId =
      GeneratedColumn<String>('client_operation_id', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _businessTimestampEpochMsMeta =
      const VerificationMeta('businessTimestampEpochMs');
  @override
  late final GeneratedColumn<int> businessTimestampEpochMs =
      GeneratedColumn<int>('business_timestamp_epoch_ms', aliasedName, false,
          type: DriftSqlType.int,
          requiredDuringInsert: false,
          defaultValue: const Constant(0));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumnWithTypeConverter<SyncStatus, String> syncStatus =
      GeneratedColumn<String>('sync_status', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('PENDING'))
          .withConverter<SyncStatus>($StockMovementsTable.$convertersyncStatus);
  static const VerificationMeta _createdAtEpochMsMeta =
      const VerificationMeta('createdAtEpochMs');
  @override
  late final GeneratedColumn<int> createdAtEpochMs = GeneratedColumn<int>(
      'created_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        shopId,
        productId,
        deviceId,
        userId,
        movementType,
        quantityDeltaMilli,
        balanceAfterMilli,
        referenceId,
        note,
        clientOperationId,
        businessTimestampEpochMs,
        syncStatus,
        createdAtEpochMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_movements';
  @override
  VerificationContext validateIntegrity(Insertable<StockMovementRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shop_id')) {
      context.handle(_shopIdMeta,
          shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta));
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(_productIdMeta,
          productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta));
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta,
          deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    context.handle(_movementTypeMeta, const VerificationResult.success());
    if (data.containsKey('quantity_delta_milli')) {
      context.handle(
          _quantityDeltaMilliMeta,
          quantityDeltaMilli.isAcceptableOrUnknown(
              data['quantity_delta_milli']!, _quantityDeltaMilliMeta));
    } else if (isInserting) {
      context.missing(_quantityDeltaMilliMeta);
    }
    if (data.containsKey('balance_after_milli')) {
      context.handle(
          _balanceAfterMilliMeta,
          balanceAfterMilli.isAcceptableOrUnknown(
              data['balance_after_milli']!, _balanceAfterMilliMeta));
    } else if (isInserting) {
      context.missing(_balanceAfterMilliMeta);
    }
    if (data.containsKey('reference_id')) {
      context.handle(
          _referenceIdMeta,
          referenceId.isAcceptableOrUnknown(
              data['reference_id']!, _referenceIdMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('client_operation_id')) {
      context.handle(
          _clientOperationIdMeta,
          clientOperationId.isAcceptableOrUnknown(
              data['client_operation_id']!, _clientOperationIdMeta));
    }
    if (data.containsKey('business_timestamp_epoch_ms')) {
      context.handle(
          _businessTimestampEpochMsMeta,
          businessTimestampEpochMs.isAcceptableOrUnknown(
              data['business_timestamp_epoch_ms']!,
              _businessTimestampEpochMsMeta));
    }
    context.handle(_syncStatusMeta, const VerificationResult.success());
    if (data.containsKey('created_at_epoch_ms')) {
      context.handle(
          _createdAtEpochMsMeta,
          createdAtEpochMs.isAcceptableOrUnknown(
              data['created_at_epoch_ms']!, _createdAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtEpochMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StockMovementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockMovementRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      shopId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shop_id'])!,
      productId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}product_id'])!,
      deviceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      movementType: $StockMovementsTable.$convertermovementType.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}movement_type'])!),
      quantityDeltaMilli: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}quantity_delta_milli'])!,
      balanceAfterMilli: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}balance_after_milli'])!,
      referenceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reference_id']),
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      clientOperationId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}client_operation_id']),
      businessTimestampEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}business_timestamp_epoch_ms'])!,
      syncStatus: $StockMovementsTable.$convertersyncStatus.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}sync_status'])!),
      createdAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}created_at_epoch_ms'])!,
    );
  }

  @override
  $StockMovementsTable createAlias(String alias) {
    return $StockMovementsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<StockMovementType, String, String>
      $convertermovementType =
      const EnumNameConverter<StockMovementType>(StockMovementType.values);
  static JsonTypeConverter2<SyncStatus, String, String> $convertersyncStatus =
      const EnumNameConverter<SyncStatus>(SyncStatus.values);
}

class StockMovementRow extends DataClass
    implements Insertable<StockMovementRow> {
  final String id;
  final String shopId;
  final String productId;
  final String deviceId;
  final String userId;
  final StockMovementType movementType;
  final int quantityDeltaMilli;
  final int balanceAfterMilli;
  final String? referenceId;
  final String? note;
  final String? clientOperationId;
  final int businessTimestampEpochMs;
  final SyncStatus syncStatus;
  final int createdAtEpochMs;
  const StockMovementRow(
      {required this.id,
      required this.shopId,
      required this.productId,
      required this.deviceId,
      required this.userId,
      required this.movementType,
      required this.quantityDeltaMilli,
      required this.balanceAfterMilli,
      this.referenceId,
      this.note,
      this.clientOperationId,
      required this.businessTimestampEpochMs,
      required this.syncStatus,
      required this.createdAtEpochMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shop_id'] = Variable<String>(shopId);
    map['product_id'] = Variable<String>(productId);
    map['device_id'] = Variable<String>(deviceId);
    map['user_id'] = Variable<String>(userId);
    {
      map['movement_type'] = Variable<String>(
          $StockMovementsTable.$convertermovementType.toSql(movementType));
    }
    map['quantity_delta_milli'] = Variable<int>(quantityDeltaMilli);
    map['balance_after_milli'] = Variable<int>(balanceAfterMilli);
    if (!nullToAbsent || referenceId != null) {
      map['reference_id'] = Variable<String>(referenceId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || clientOperationId != null) {
      map['client_operation_id'] = Variable<String>(clientOperationId);
    }
    map['business_timestamp_epoch_ms'] =
        Variable<int>(businessTimestampEpochMs);
    {
      map['sync_status'] = Variable<String>(
          $StockMovementsTable.$convertersyncStatus.toSql(syncStatus));
    }
    map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs);
    return map;
  }

  StockMovementsCompanion toCompanion(bool nullToAbsent) {
    return StockMovementsCompanion(
      id: Value(id),
      shopId: Value(shopId),
      productId: Value(productId),
      deviceId: Value(deviceId),
      userId: Value(userId),
      movementType: Value(movementType),
      quantityDeltaMilli: Value(quantityDeltaMilli),
      balanceAfterMilli: Value(balanceAfterMilli),
      referenceId: referenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      clientOperationId: clientOperationId == null && nullToAbsent
          ? const Value.absent()
          : Value(clientOperationId),
      businessTimestampEpochMs: Value(businessTimestampEpochMs),
      syncStatus: Value(syncStatus),
      createdAtEpochMs: Value(createdAtEpochMs),
    );
  }

  factory StockMovementRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockMovementRow(
      id: serializer.fromJson<String>(json['id']),
      shopId: serializer.fromJson<String>(json['shopId']),
      productId: serializer.fromJson<String>(json['productId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      userId: serializer.fromJson<String>(json['userId']),
      movementType: $StockMovementsTable.$convertermovementType
          .fromJson(serializer.fromJson<String>(json['movementType'])),
      quantityDeltaMilli: serializer.fromJson<int>(json['quantityDeltaMilli']),
      balanceAfterMilli: serializer.fromJson<int>(json['balanceAfterMilli']),
      referenceId: serializer.fromJson<String?>(json['referenceId']),
      note: serializer.fromJson<String?>(json['note']),
      clientOperationId:
          serializer.fromJson<String?>(json['clientOperationId']),
      businessTimestampEpochMs:
          serializer.fromJson<int>(json['businessTimestampEpochMs']),
      syncStatus: $StockMovementsTable.$convertersyncStatus
          .fromJson(serializer.fromJson<String>(json['syncStatus'])),
      createdAtEpochMs: serializer.fromJson<int>(json['createdAtEpochMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shopId': serializer.toJson<String>(shopId),
      'productId': serializer.toJson<String>(productId),
      'deviceId': serializer.toJson<String>(deviceId),
      'userId': serializer.toJson<String>(userId),
      'movementType': serializer.toJson<String>(
          $StockMovementsTable.$convertermovementType.toJson(movementType)),
      'quantityDeltaMilli': serializer.toJson<int>(quantityDeltaMilli),
      'balanceAfterMilli': serializer.toJson<int>(balanceAfterMilli),
      'referenceId': serializer.toJson<String?>(referenceId),
      'note': serializer.toJson<String?>(note),
      'clientOperationId': serializer.toJson<String?>(clientOperationId),
      'businessTimestampEpochMs':
          serializer.toJson<int>(businessTimestampEpochMs),
      'syncStatus': serializer.toJson<String>(
          $StockMovementsTable.$convertersyncStatus.toJson(syncStatus)),
      'createdAtEpochMs': serializer.toJson<int>(createdAtEpochMs),
    };
  }

  StockMovementRow copyWith(
          {String? id,
          String? shopId,
          String? productId,
          String? deviceId,
          String? userId,
          StockMovementType? movementType,
          int? quantityDeltaMilli,
          int? balanceAfterMilli,
          Value<String?> referenceId = const Value.absent(),
          Value<String?> note = const Value.absent(),
          Value<String?> clientOperationId = const Value.absent(),
          int? businessTimestampEpochMs,
          SyncStatus? syncStatus,
          int? createdAtEpochMs}) =>
      StockMovementRow(
        id: id ?? this.id,
        shopId: shopId ?? this.shopId,
        productId: productId ?? this.productId,
        deviceId: deviceId ?? this.deviceId,
        userId: userId ?? this.userId,
        movementType: movementType ?? this.movementType,
        quantityDeltaMilli: quantityDeltaMilli ?? this.quantityDeltaMilli,
        balanceAfterMilli: balanceAfterMilli ?? this.balanceAfterMilli,
        referenceId: referenceId.present ? referenceId.value : this.referenceId,
        note: note.present ? note.value : this.note,
        clientOperationId: clientOperationId.present
            ? clientOperationId.value
            : this.clientOperationId,
        businessTimestampEpochMs:
            businessTimestampEpochMs ?? this.businessTimestampEpochMs,
        syncStatus: syncStatus ?? this.syncStatus,
        createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      );
  StockMovementRow copyWithCompanion(StockMovementsCompanion data) {
    return StockMovementRow(
      id: data.id.present ? data.id.value : this.id,
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      productId: data.productId.present ? data.productId.value : this.productId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      userId: data.userId.present ? data.userId.value : this.userId,
      movementType: data.movementType.present
          ? data.movementType.value
          : this.movementType,
      quantityDeltaMilli: data.quantityDeltaMilli.present
          ? data.quantityDeltaMilli.value
          : this.quantityDeltaMilli,
      balanceAfterMilli: data.balanceAfterMilli.present
          ? data.balanceAfterMilli.value
          : this.balanceAfterMilli,
      referenceId:
          data.referenceId.present ? data.referenceId.value : this.referenceId,
      note: data.note.present ? data.note.value : this.note,
      clientOperationId: data.clientOperationId.present
          ? data.clientOperationId.value
          : this.clientOperationId,
      businessTimestampEpochMs: data.businessTimestampEpochMs.present
          ? data.businessTimestampEpochMs.value
          : this.businessTimestampEpochMs,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      createdAtEpochMs: data.createdAtEpochMs.present
          ? data.createdAtEpochMs.value
          : this.createdAtEpochMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockMovementRow(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('productId: $productId, ')
          ..write('deviceId: $deviceId, ')
          ..write('userId: $userId, ')
          ..write('movementType: $movementType, ')
          ..write('quantityDeltaMilli: $quantityDeltaMilli, ')
          ..write('balanceAfterMilli: $balanceAfterMilli, ')
          ..write('referenceId: $referenceId, ')
          ..write('note: $note, ')
          ..write('clientOperationId: $clientOperationId, ')
          ..write('businessTimestampEpochMs: $businessTimestampEpochMs, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAtEpochMs: $createdAtEpochMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      shopId,
      productId,
      deviceId,
      userId,
      movementType,
      quantityDeltaMilli,
      balanceAfterMilli,
      referenceId,
      note,
      clientOperationId,
      businessTimestampEpochMs,
      syncStatus,
      createdAtEpochMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockMovementRow &&
          other.id == this.id &&
          other.shopId == this.shopId &&
          other.productId == this.productId &&
          other.deviceId == this.deviceId &&
          other.userId == this.userId &&
          other.movementType == this.movementType &&
          other.quantityDeltaMilli == this.quantityDeltaMilli &&
          other.balanceAfterMilli == this.balanceAfterMilli &&
          other.referenceId == this.referenceId &&
          other.note == this.note &&
          other.clientOperationId == this.clientOperationId &&
          other.businessTimestampEpochMs == this.businessTimestampEpochMs &&
          other.syncStatus == this.syncStatus &&
          other.createdAtEpochMs == this.createdAtEpochMs);
}

class StockMovementsCompanion extends UpdateCompanion<StockMovementRow> {
  final Value<String> id;
  final Value<String> shopId;
  final Value<String> productId;
  final Value<String> deviceId;
  final Value<String> userId;
  final Value<StockMovementType> movementType;
  final Value<int> quantityDeltaMilli;
  final Value<int> balanceAfterMilli;
  final Value<String?> referenceId;
  final Value<String?> note;
  final Value<String?> clientOperationId;
  final Value<int> businessTimestampEpochMs;
  final Value<SyncStatus> syncStatus;
  final Value<int> createdAtEpochMs;
  final Value<int> rowid;
  const StockMovementsCompanion({
    this.id = const Value.absent(),
    this.shopId = const Value.absent(),
    this.productId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.userId = const Value.absent(),
    this.movementType = const Value.absent(),
    this.quantityDeltaMilli = const Value.absent(),
    this.balanceAfterMilli = const Value.absent(),
    this.referenceId = const Value.absent(),
    this.note = const Value.absent(),
    this.clientOperationId = const Value.absent(),
    this.businessTimestampEpochMs = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAtEpochMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockMovementsCompanion.insert({
    required String id,
    required String shopId,
    required String productId,
    required String deviceId,
    required String userId,
    required StockMovementType movementType,
    required int quantityDeltaMilli,
    required int balanceAfterMilli,
    this.referenceId = const Value.absent(),
    this.note = const Value.absent(),
    this.clientOperationId = const Value.absent(),
    this.businessTimestampEpochMs = const Value.absent(),
    this.syncStatus = const Value.absent(),
    required int createdAtEpochMs,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        shopId = Value(shopId),
        productId = Value(productId),
        deviceId = Value(deviceId),
        userId = Value(userId),
        movementType = Value(movementType),
        quantityDeltaMilli = Value(quantityDeltaMilli),
        balanceAfterMilli = Value(balanceAfterMilli),
        createdAtEpochMs = Value(createdAtEpochMs);
  static Insertable<StockMovementRow> custom({
    Expression<String>? id,
    Expression<String>? shopId,
    Expression<String>? productId,
    Expression<String>? deviceId,
    Expression<String>? userId,
    Expression<String>? movementType,
    Expression<int>? quantityDeltaMilli,
    Expression<int>? balanceAfterMilli,
    Expression<String>? referenceId,
    Expression<String>? note,
    Expression<String>? clientOperationId,
    Expression<int>? businessTimestampEpochMs,
    Expression<String>? syncStatus,
    Expression<int>? createdAtEpochMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shopId != null) 'shop_id': shopId,
      if (productId != null) 'product_id': productId,
      if (deviceId != null) 'device_id': deviceId,
      if (userId != null) 'user_id': userId,
      if (movementType != null) 'movement_type': movementType,
      if (quantityDeltaMilli != null)
        'quantity_delta_milli': quantityDeltaMilli,
      if (balanceAfterMilli != null) 'balance_after_milli': balanceAfterMilli,
      if (referenceId != null) 'reference_id': referenceId,
      if (note != null) 'note': note,
      if (clientOperationId != null) 'client_operation_id': clientOperationId,
      if (businessTimestampEpochMs != null)
        'business_timestamp_epoch_ms': businessTimestampEpochMs,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAtEpochMs != null) 'created_at_epoch_ms': createdAtEpochMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockMovementsCompanion copyWith(
      {Value<String>? id,
      Value<String>? shopId,
      Value<String>? productId,
      Value<String>? deviceId,
      Value<String>? userId,
      Value<StockMovementType>? movementType,
      Value<int>? quantityDeltaMilli,
      Value<int>? balanceAfterMilli,
      Value<String?>? referenceId,
      Value<String?>? note,
      Value<String?>? clientOperationId,
      Value<int>? businessTimestampEpochMs,
      Value<SyncStatus>? syncStatus,
      Value<int>? createdAtEpochMs,
      Value<int>? rowid}) {
    return StockMovementsCompanion(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      productId: productId ?? this.productId,
      deviceId: deviceId ?? this.deviceId,
      userId: userId ?? this.userId,
      movementType: movementType ?? this.movementType,
      quantityDeltaMilli: quantityDeltaMilli ?? this.quantityDeltaMilli,
      balanceAfterMilli: balanceAfterMilli ?? this.balanceAfterMilli,
      referenceId: referenceId ?? this.referenceId,
      note: note ?? this.note,
      clientOperationId: clientOperationId ?? this.clientOperationId,
      businessTimestampEpochMs:
          businessTimestampEpochMs ?? this.businessTimestampEpochMs,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (movementType.present) {
      map['movement_type'] = Variable<String>($StockMovementsTable
          .$convertermovementType
          .toSql(movementType.value));
    }
    if (quantityDeltaMilli.present) {
      map['quantity_delta_milli'] = Variable<int>(quantityDeltaMilli.value);
    }
    if (balanceAfterMilli.present) {
      map['balance_after_milli'] = Variable<int>(balanceAfterMilli.value);
    }
    if (referenceId.present) {
      map['reference_id'] = Variable<String>(referenceId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (clientOperationId.present) {
      map['client_operation_id'] = Variable<String>(clientOperationId.value);
    }
    if (businessTimestampEpochMs.present) {
      map['business_timestamp_epoch_ms'] =
          Variable<int>(businessTimestampEpochMs.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(
          $StockMovementsTable.$convertersyncStatus.toSql(syncStatus.value));
    }
    if (createdAtEpochMs.present) {
      map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockMovementsCompanion(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('productId: $productId, ')
          ..write('deviceId: $deviceId, ')
          ..write('userId: $userId, ')
          ..write('movementType: $movementType, ')
          ..write('quantityDeltaMilli: $quantityDeltaMilli, ')
          ..write('balanceAfterMilli: $balanceAfterMilli, ')
          ..write('referenceId: $referenceId, ')
          ..write('note: $note, ')
          ..write('clientOperationId: $clientOperationId, ')
          ..write('businessTimestampEpochMs: $businessTimestampEpochMs, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncEventsTable extends SyncEvents
    with TableInfo<$SyncEventsTable, SyncEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta =
      const VerificationMeta('eventId');
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
      'event_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
      'shop_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _deviceIdMeta =
      const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
      'device_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumnWithTypeConverter<SyncEntityType, String>
      entityType = GeneratedColumn<String>('entity_type', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<SyncEntityType>($SyncEventsTable.$converterentityType);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _operationMeta =
      const VerificationMeta('operation');
  @override
  late final GeneratedColumnWithTypeConverter<SyncOperation, String> operation =
      GeneratedColumn<String>('operation', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<SyncOperation>($SyncEventsTable.$converteroperation);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumnWithTypeConverter<SyncStatus, String> syncStatus =
      GeneratedColumn<String>('sync_status', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('PENDING'))
          .withConverter<SyncStatus>($SyncEventsTable.$convertersyncStatus);
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtEpochMsMeta =
      const VerificationMeta('createdAtEpochMs');
  @override
  late final GeneratedColumn<int> createdAtEpochMs = GeneratedColumn<int>(
      'created_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtEpochMsMeta =
      const VerificationMeta('updatedAtEpochMs');
  @override
  late final GeneratedColumn<int> updatedAtEpochMs = GeneratedColumn<int>(
      'updated_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        eventId,
        shopId,
        deviceId,
        entityType,
        entityId,
        operation,
        payloadJson,
        syncStatus,
        retryCount,
        lastError,
        createdAtEpochMs,
        updatedAtEpochMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_events';
  @override
  VerificationContext validateIntegrity(Insertable<SyncEventRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(_eventIdMeta,
          eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta));
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('shop_id')) {
      context.handle(_shopIdMeta,
          shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta));
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta,
          deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    context.handle(_entityTypeMeta, const VerificationResult.success());
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    context.handle(_operationMeta, const VerificationResult.success());
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    context.handle(_syncStatusMeta, const VerificationResult.success());
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('created_at_epoch_ms')) {
      context.handle(
          _createdAtEpochMsMeta,
          createdAtEpochMs.isAcceptableOrUnknown(
              data['created_at_epoch_ms']!, _createdAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtEpochMsMeta);
    }
    if (data.containsKey('updated_at_epoch_ms')) {
      context.handle(
          _updatedAtEpochMsMeta,
          updatedAtEpochMs.isAcceptableOrUnknown(
              data['updated_at_epoch_ms']!, _updatedAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_updatedAtEpochMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId};
  @override
  SyncEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncEventRow(
      eventId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}event_id'])!,
      shopId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shop_id'])!,
      deviceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id'])!,
      entityType: $SyncEventsTable.$converterentityType.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!),
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      operation: $SyncEventsTable.$converteroperation.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation'])!),
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      syncStatus: $SyncEventsTable.$convertersyncStatus.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!),
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      createdAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}created_at_epoch_ms'])!,
      updatedAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}updated_at_epoch_ms'])!,
    );
  }

  @override
  $SyncEventsTable createAlias(String alias) {
    return $SyncEventsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncEntityType, String, String>
      $converterentityType =
      const EnumNameConverter<SyncEntityType>(SyncEntityType.values);
  static JsonTypeConverter2<SyncOperation, String, String> $converteroperation =
      const EnumNameConverter<SyncOperation>(SyncOperation.values);
  static JsonTypeConverter2<SyncStatus, String, String> $convertersyncStatus =
      const EnumNameConverter<SyncStatus>(SyncStatus.values);
}

class SyncEventRow extends DataClass implements Insertable<SyncEventRow> {
  final String eventId;
  final String shopId;
  final String deviceId;
  final SyncEntityType entityType;
  final String entityId;
  final SyncOperation operation;
  final String payloadJson;
  final SyncStatus syncStatus;
  final int retryCount;
  final String? lastError;
  final int createdAtEpochMs;
  final int updatedAtEpochMs;
  const SyncEventRow(
      {required this.eventId,
      required this.shopId,
      required this.deviceId,
      required this.entityType,
      required this.entityId,
      required this.operation,
      required this.payloadJson,
      required this.syncStatus,
      required this.retryCount,
      this.lastError,
      required this.createdAtEpochMs,
      required this.updatedAtEpochMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['shop_id'] = Variable<String>(shopId);
    map['device_id'] = Variable<String>(deviceId);
    {
      map['entity_type'] = Variable<String>(
          $SyncEventsTable.$converterentityType.toSql(entityType));
    }
    map['entity_id'] = Variable<String>(entityId);
    {
      map['operation'] = Variable<String>(
          $SyncEventsTable.$converteroperation.toSql(operation));
    }
    map['payload_json'] = Variable<String>(payloadJson);
    {
      map['sync_status'] = Variable<String>(
          $SyncEventsTable.$convertersyncStatus.toSql(syncStatus));
    }
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs);
    map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs);
    return map;
  }

  SyncEventsCompanion toCompanion(bool nullToAbsent) {
    return SyncEventsCompanion(
      eventId: Value(eventId),
      shopId: Value(shopId),
      deviceId: Value(deviceId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      operation: Value(operation),
      payloadJson: Value(payloadJson),
      syncStatus: Value(syncStatus),
      retryCount: Value(retryCount),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAtEpochMs: Value(createdAtEpochMs),
      updatedAtEpochMs: Value(updatedAtEpochMs),
    );
  }

  factory SyncEventRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncEventRow(
      eventId: serializer.fromJson<String>(json['eventId']),
      shopId: serializer.fromJson<String>(json['shopId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      entityType: $SyncEventsTable.$converterentityType
          .fromJson(serializer.fromJson<String>(json['entityType'])),
      entityId: serializer.fromJson<String>(json['entityId']),
      operation: $SyncEventsTable.$converteroperation
          .fromJson(serializer.fromJson<String>(json['operation'])),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      syncStatus: $SyncEventsTable.$convertersyncStatus
          .fromJson(serializer.fromJson<String>(json['syncStatus'])),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAtEpochMs: serializer.fromJson<int>(json['createdAtEpochMs']),
      updatedAtEpochMs: serializer.fromJson<int>(json['updatedAtEpochMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<String>(eventId),
      'shopId': serializer.toJson<String>(shopId),
      'deviceId': serializer.toJson<String>(deviceId),
      'entityType': serializer.toJson<String>(
          $SyncEventsTable.$converterentityType.toJson(entityType)),
      'entityId': serializer.toJson<String>(entityId),
      'operation': serializer.toJson<String>(
          $SyncEventsTable.$converteroperation.toJson(operation)),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'syncStatus': serializer.toJson<String>(
          $SyncEventsTable.$convertersyncStatus.toJson(syncStatus)),
      'retryCount': serializer.toJson<int>(retryCount),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAtEpochMs': serializer.toJson<int>(createdAtEpochMs),
      'updatedAtEpochMs': serializer.toJson<int>(updatedAtEpochMs),
    };
  }

  SyncEventRow copyWith(
          {String? eventId,
          String? shopId,
          String? deviceId,
          SyncEntityType? entityType,
          String? entityId,
          SyncOperation? operation,
          String? payloadJson,
          SyncStatus? syncStatus,
          int? retryCount,
          Value<String?> lastError = const Value.absent(),
          int? createdAtEpochMs,
          int? updatedAtEpochMs}) =>
      SyncEventRow(
        eventId: eventId ?? this.eventId,
        shopId: shopId ?? this.shopId,
        deviceId: deviceId ?? this.deviceId,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        operation: operation ?? this.operation,
        payloadJson: payloadJson ?? this.payloadJson,
        syncStatus: syncStatus ?? this.syncStatus,
        retryCount: retryCount ?? this.retryCount,
        lastError: lastError.present ? lastError.value : this.lastError,
        createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
        updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      );
  SyncEventRow copyWithCompanion(SyncEventsCompanion data) {
    return SyncEventRow(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      operation: data.operation.present ? data.operation.value : this.operation,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAtEpochMs: data.createdAtEpochMs.present
          ? data.createdAtEpochMs.value
          : this.createdAtEpochMs,
      updatedAtEpochMs: data.updatedAtEpochMs.present
          ? data.updatedAtEpochMs.value
          : this.updatedAtEpochMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncEventRow(')
          ..write('eventId: $eventId, ')
          ..write('shopId: $shopId, ')
          ..write('deviceId: $deviceId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      eventId,
      shopId,
      deviceId,
      entityType,
      entityId,
      operation,
      payloadJson,
      syncStatus,
      retryCount,
      lastError,
      createdAtEpochMs,
      updatedAtEpochMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncEventRow &&
          other.eventId == this.eventId &&
          other.shopId == this.shopId &&
          other.deviceId == this.deviceId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.operation == this.operation &&
          other.payloadJson == this.payloadJson &&
          other.syncStatus == this.syncStatus &&
          other.retryCount == this.retryCount &&
          other.lastError == this.lastError &&
          other.createdAtEpochMs == this.createdAtEpochMs &&
          other.updatedAtEpochMs == this.updatedAtEpochMs);
}

class SyncEventsCompanion extends UpdateCompanion<SyncEventRow> {
  final Value<String> eventId;
  final Value<String> shopId;
  final Value<String> deviceId;
  final Value<SyncEntityType> entityType;
  final Value<String> entityId;
  final Value<SyncOperation> operation;
  final Value<String> payloadJson;
  final Value<SyncStatus> syncStatus;
  final Value<int> retryCount;
  final Value<String?> lastError;
  final Value<int> createdAtEpochMs;
  final Value<int> updatedAtEpochMs;
  final Value<int> rowid;
  const SyncEventsCompanion({
    this.eventId = const Value.absent(),
    this.shopId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.operation = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAtEpochMs = const Value.absent(),
    this.updatedAtEpochMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncEventsCompanion.insert({
    required String eventId,
    required String shopId,
    required String deviceId,
    required SyncEntityType entityType,
    required String entityId,
    required SyncOperation operation,
    required String payloadJson,
    this.syncStatus = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    required int createdAtEpochMs,
    required int updatedAtEpochMs,
    this.rowid = const Value.absent(),
  })  : eventId = Value(eventId),
        shopId = Value(shopId),
        deviceId = Value(deviceId),
        entityType = Value(entityType),
        entityId = Value(entityId),
        operation = Value(operation),
        payloadJson = Value(payloadJson),
        createdAtEpochMs = Value(createdAtEpochMs),
        updatedAtEpochMs = Value(updatedAtEpochMs);
  static Insertable<SyncEventRow> custom({
    Expression<String>? eventId,
    Expression<String>? shopId,
    Expression<String>? deviceId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? operation,
    Expression<String>? payloadJson,
    Expression<String>? syncStatus,
    Expression<int>? retryCount,
    Expression<String>? lastError,
    Expression<int>? createdAtEpochMs,
    Expression<int>? updatedAtEpochMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (shopId != null) 'shop_id': shopId,
      if (deviceId != null) 'device_id': deviceId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (operation != null) 'operation': operation,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (retryCount != null) 'retry_count': retryCount,
      if (lastError != null) 'last_error': lastError,
      if (createdAtEpochMs != null) 'created_at_epoch_ms': createdAtEpochMs,
      if (updatedAtEpochMs != null) 'updated_at_epoch_ms': updatedAtEpochMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncEventsCompanion copyWith(
      {Value<String>? eventId,
      Value<String>? shopId,
      Value<String>? deviceId,
      Value<SyncEntityType>? entityType,
      Value<String>? entityId,
      Value<SyncOperation>? operation,
      Value<String>? payloadJson,
      Value<SyncStatus>? syncStatus,
      Value<int>? retryCount,
      Value<String?>? lastError,
      Value<int>? createdAtEpochMs,
      Value<int>? updatedAtEpochMs,
      Value<int>? rowid}) {
    return SyncEventsCompanion(
      eventId: eventId ?? this.eventId,
      shopId: shopId ?? this.shopId,
      deviceId: deviceId ?? this.deviceId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operation: operation ?? this.operation,
      payloadJson: payloadJson ?? this.payloadJson,
      syncStatus: syncStatus ?? this.syncStatus,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
      createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(
          $SyncEventsTable.$converterentityType.toSql(entityType.value));
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(
          $SyncEventsTable.$converteroperation.toSql(operation.value));
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(
          $SyncEventsTable.$convertersyncStatus.toSql(syncStatus.value));
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAtEpochMs.present) {
      map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs.value);
    }
    if (updatedAtEpochMs.present) {
      map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncEventsCompanion(')
          ..write('eventId: $eventId, ')
          ..write('shopId: $shopId, ')
          ..write('deviceId: $deviceId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeviceSyncCursorsTable extends DeviceSyncCursors
    with TableInfo<$DeviceSyncCursorsTable, DeviceSyncCursorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeviceSyncCursorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
      'shop_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _streamNameMeta =
      const VerificationMeta('streamName');
  @override
  late final GeneratedColumn<String> streamName = GeneratedColumn<String>(
      'stream_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _serverCursorMeta =
      const VerificationMeta('serverCursor');
  @override
  late final GeneratedColumn<String> serverCursor = GeneratedColumn<String>(
      'server_cursor', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtEpochMsMeta =
      const VerificationMeta('updatedAtEpochMs');
  @override
  late final GeneratedColumn<int> updatedAtEpochMs = GeneratedColumn<int>(
      'updated_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [shopId, streamName, serverCursor, updatedAtEpochMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'device_sync_cursors';
  @override
  VerificationContext validateIntegrity(
      Insertable<DeviceSyncCursorRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(_shopIdMeta,
          shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta));
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('stream_name')) {
      context.handle(
          _streamNameMeta,
          streamName.isAcceptableOrUnknown(
              data['stream_name']!, _streamNameMeta));
    } else if (isInserting) {
      context.missing(_streamNameMeta);
    }
    if (data.containsKey('server_cursor')) {
      context.handle(
          _serverCursorMeta,
          serverCursor.isAcceptableOrUnknown(
              data['server_cursor']!, _serverCursorMeta));
    } else if (isInserting) {
      context.missing(_serverCursorMeta);
    }
    if (data.containsKey('updated_at_epoch_ms')) {
      context.handle(
          _updatedAtEpochMsMeta,
          updatedAtEpochMs.isAcceptableOrUnknown(
              data['updated_at_epoch_ms']!, _updatedAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_updatedAtEpochMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId, streamName};
  @override
  DeviceSyncCursorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceSyncCursorRow(
      shopId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shop_id'])!,
      streamName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}stream_name'])!,
      serverCursor: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}server_cursor'])!,
      updatedAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}updated_at_epoch_ms'])!,
    );
  }

  @override
  $DeviceSyncCursorsTable createAlias(String alias) {
    return $DeviceSyncCursorsTable(attachedDatabase, alias);
  }
}

class DeviceSyncCursorRow extends DataClass
    implements Insertable<DeviceSyncCursorRow> {
  final String shopId;
  final String streamName;
  final String serverCursor;
  final int updatedAtEpochMs;
  const DeviceSyncCursorRow(
      {required this.shopId,
      required this.streamName,
      required this.serverCursor,
      required this.updatedAtEpochMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['stream_name'] = Variable<String>(streamName);
    map['server_cursor'] = Variable<String>(serverCursor);
    map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs);
    return map;
  }

  DeviceSyncCursorsCompanion toCompanion(bool nullToAbsent) {
    return DeviceSyncCursorsCompanion(
      shopId: Value(shopId),
      streamName: Value(streamName),
      serverCursor: Value(serverCursor),
      updatedAtEpochMs: Value(updatedAtEpochMs),
    );
  }

  factory DeviceSyncCursorRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceSyncCursorRow(
      shopId: serializer.fromJson<String>(json['shopId']),
      streamName: serializer.fromJson<String>(json['streamName']),
      serverCursor: serializer.fromJson<String>(json['serverCursor']),
      updatedAtEpochMs: serializer.fromJson<int>(json['updatedAtEpochMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'streamName': serializer.toJson<String>(streamName),
      'serverCursor': serializer.toJson<String>(serverCursor),
      'updatedAtEpochMs': serializer.toJson<int>(updatedAtEpochMs),
    };
  }

  DeviceSyncCursorRow copyWith(
          {String? shopId,
          String? streamName,
          String? serverCursor,
          int? updatedAtEpochMs}) =>
      DeviceSyncCursorRow(
        shopId: shopId ?? this.shopId,
        streamName: streamName ?? this.streamName,
        serverCursor: serverCursor ?? this.serverCursor,
        updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      );
  DeviceSyncCursorRow copyWithCompanion(DeviceSyncCursorsCompanion data) {
    return DeviceSyncCursorRow(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      streamName:
          data.streamName.present ? data.streamName.value : this.streamName,
      serverCursor: data.serverCursor.present
          ? data.serverCursor.value
          : this.serverCursor,
      updatedAtEpochMs: data.updatedAtEpochMs.present
          ? data.updatedAtEpochMs.value
          : this.updatedAtEpochMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeviceSyncCursorRow(')
          ..write('shopId: $shopId, ')
          ..write('streamName: $streamName, ')
          ..write('serverCursor: $serverCursor, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(shopId, streamName, serverCursor, updatedAtEpochMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeviceSyncCursorRow &&
          other.shopId == this.shopId &&
          other.streamName == this.streamName &&
          other.serverCursor == this.serverCursor &&
          other.updatedAtEpochMs == this.updatedAtEpochMs);
}

class DeviceSyncCursorsCompanion extends UpdateCompanion<DeviceSyncCursorRow> {
  final Value<String> shopId;
  final Value<String> streamName;
  final Value<String> serverCursor;
  final Value<int> updatedAtEpochMs;
  final Value<int> rowid;
  const DeviceSyncCursorsCompanion({
    this.shopId = const Value.absent(),
    this.streamName = const Value.absent(),
    this.serverCursor = const Value.absent(),
    this.updatedAtEpochMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeviceSyncCursorsCompanion.insert({
    required String shopId,
    required String streamName,
    required String serverCursor,
    required int updatedAtEpochMs,
    this.rowid = const Value.absent(),
  })  : shopId = Value(shopId),
        streamName = Value(streamName),
        serverCursor = Value(serverCursor),
        updatedAtEpochMs = Value(updatedAtEpochMs);
  static Insertable<DeviceSyncCursorRow> custom({
    Expression<String>? shopId,
    Expression<String>? streamName,
    Expression<String>? serverCursor,
    Expression<int>? updatedAtEpochMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (streamName != null) 'stream_name': streamName,
      if (serverCursor != null) 'server_cursor': serverCursor,
      if (updatedAtEpochMs != null) 'updated_at_epoch_ms': updatedAtEpochMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeviceSyncCursorsCompanion copyWith(
      {Value<String>? shopId,
      Value<String>? streamName,
      Value<String>? serverCursor,
      Value<int>? updatedAtEpochMs,
      Value<int>? rowid}) {
    return DeviceSyncCursorsCompanion(
      shopId: shopId ?? this.shopId,
      streamName: streamName ?? this.streamName,
      serverCursor: serverCursor ?? this.serverCursor,
      updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (streamName.present) {
      map['stream_name'] = Variable<String>(streamName.value);
    }
    if (serverCursor.present) {
      map['server_cursor'] = Variable<String>(serverCursor.value);
    }
    if (updatedAtEpochMs.present) {
      map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeviceSyncCursorsCompanion(')
          ..write('shopId: $shopId, ')
          ..write('streamName: $streamName, ')
          ..write('serverCursor: $serverCursor, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CartDraftItemsTable extends CartDraftItems
    with TableInfo<$CartDraftItemsTable, CartDraftItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CartDraftItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
      'shop_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cashierIdMeta =
      const VerificationMeta('cashierId');
  @override
  late final GeneratedColumn<String> cashierId = GeneratedColumn<String>(
      'cashier_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _deviceIdMeta =
      const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
      'device_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _productIdMeta =
      const VerificationMeta('productId');
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
      'product_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES products (id) ON DELETE CASCADE'));
  static const VerificationMeta _quantityMilliMeta =
      const VerificationMeta('quantityMilli');
  @override
  late final GeneratedColumn<int> quantityMilli = GeneratedColumn<int>(
      'quantity_milli', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _unitPriceCentsSnapshotMeta =
      const VerificationMeta('unitPriceCentsSnapshot');
  @override
  late final GeneratedColumn<int> unitPriceCentsSnapshot = GeneratedColumn<int>(
      'unit_price_cents_snapshot', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _addedOrderMeta =
      const VerificationMeta('addedOrder');
  @override
  late final GeneratedColumn<int> addedOrder = GeneratedColumn<int>(
      'added_order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtEpochMsMeta =
      const VerificationMeta('updatedAtEpochMs');
  @override
  late final GeneratedColumn<int> updatedAtEpochMs = GeneratedColumn<int>(
      'updated_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        shopId,
        cashierId,
        deviceId,
        productId,
        quantityMilli,
        unitPriceCentsSnapshot,
        addedOrder,
        updatedAtEpochMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cart_draft_items';
  @override
  VerificationContext validateIntegrity(Insertable<CartDraftItemRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(_shopIdMeta,
          shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta));
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('cashier_id')) {
      context.handle(_cashierIdMeta,
          cashierId.isAcceptableOrUnknown(data['cashier_id']!, _cashierIdMeta));
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta,
          deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    }
    if (data.containsKey('product_id')) {
      context.handle(_productIdMeta,
          productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta));
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('quantity_milli')) {
      context.handle(
          _quantityMilliMeta,
          quantityMilli.isAcceptableOrUnknown(
              data['quantity_milli']!, _quantityMilliMeta));
    } else if (isInserting) {
      context.missing(_quantityMilliMeta);
    }
    if (data.containsKey('unit_price_cents_snapshot')) {
      context.handle(
          _unitPriceCentsSnapshotMeta,
          unitPriceCentsSnapshot.isAcceptableOrUnknown(
              data['unit_price_cents_snapshot']!, _unitPriceCentsSnapshotMeta));
    }
    if (data.containsKey('added_order')) {
      context.handle(
          _addedOrderMeta,
          addedOrder.isAcceptableOrUnknown(
              data['added_order']!, _addedOrderMeta));
    } else if (isInserting) {
      context.missing(_addedOrderMeta);
    }
    if (data.containsKey('updated_at_epoch_ms')) {
      context.handle(
          _updatedAtEpochMsMeta,
          updatedAtEpochMs.isAcceptableOrUnknown(
              data['updated_at_epoch_ms']!, _updatedAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_updatedAtEpochMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey =>
      {shopId, cashierId, deviceId, productId};
  @override
  CartDraftItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CartDraftItemRow(
      shopId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shop_id'])!,
      cashierId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cashier_id'])!,
      deviceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id'])!,
      productId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}product_id'])!,
      quantityMilli: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quantity_milli'])!,
      unitPriceCentsSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}unit_price_cents_snapshot'])!,
      addedOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}added_order'])!,
      updatedAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}updated_at_epoch_ms'])!,
    );
  }

  @override
  $CartDraftItemsTable createAlias(String alias) {
    return $CartDraftItemsTable(attachedDatabase, alias);
  }
}

class CartDraftItemRow extends DataClass
    implements Insertable<CartDraftItemRow> {
  final String shopId;
  final String cashierId;
  final String deviceId;
  final String productId;
  final int quantityMilli;
  final int unitPriceCentsSnapshot;
  final int addedOrder;
  final int updatedAtEpochMs;
  const CartDraftItemRow(
      {required this.shopId,
      required this.cashierId,
      required this.deviceId,
      required this.productId,
      required this.quantityMilli,
      required this.unitPriceCentsSnapshot,
      required this.addedOrder,
      required this.updatedAtEpochMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['cashier_id'] = Variable<String>(cashierId);
    map['device_id'] = Variable<String>(deviceId);
    map['product_id'] = Variable<String>(productId);
    map['quantity_milli'] = Variable<int>(quantityMilli);
    map['unit_price_cents_snapshot'] = Variable<int>(unitPriceCentsSnapshot);
    map['added_order'] = Variable<int>(addedOrder);
    map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs);
    return map;
  }

  CartDraftItemsCompanion toCompanion(bool nullToAbsent) {
    return CartDraftItemsCompanion(
      shopId: Value(shopId),
      cashierId: Value(cashierId),
      deviceId: Value(deviceId),
      productId: Value(productId),
      quantityMilli: Value(quantityMilli),
      unitPriceCentsSnapshot: Value(unitPriceCentsSnapshot),
      addedOrder: Value(addedOrder),
      updatedAtEpochMs: Value(updatedAtEpochMs),
    );
  }

  factory CartDraftItemRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CartDraftItemRow(
      shopId: serializer.fromJson<String>(json['shopId']),
      cashierId: serializer.fromJson<String>(json['cashierId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      productId: serializer.fromJson<String>(json['productId']),
      quantityMilli: serializer.fromJson<int>(json['quantityMilli']),
      unitPriceCentsSnapshot:
          serializer.fromJson<int>(json['unitPriceCentsSnapshot']),
      addedOrder: serializer.fromJson<int>(json['addedOrder']),
      updatedAtEpochMs: serializer.fromJson<int>(json['updatedAtEpochMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'cashierId': serializer.toJson<String>(cashierId),
      'deviceId': serializer.toJson<String>(deviceId),
      'productId': serializer.toJson<String>(productId),
      'quantityMilli': serializer.toJson<int>(quantityMilli),
      'unitPriceCentsSnapshot': serializer.toJson<int>(unitPriceCentsSnapshot),
      'addedOrder': serializer.toJson<int>(addedOrder),
      'updatedAtEpochMs': serializer.toJson<int>(updatedAtEpochMs),
    };
  }

  CartDraftItemRow copyWith(
          {String? shopId,
          String? cashierId,
          String? deviceId,
          String? productId,
          int? quantityMilli,
          int? unitPriceCentsSnapshot,
          int? addedOrder,
          int? updatedAtEpochMs}) =>
      CartDraftItemRow(
        shopId: shopId ?? this.shopId,
        cashierId: cashierId ?? this.cashierId,
        deviceId: deviceId ?? this.deviceId,
        productId: productId ?? this.productId,
        quantityMilli: quantityMilli ?? this.quantityMilli,
        unitPriceCentsSnapshot:
            unitPriceCentsSnapshot ?? this.unitPriceCentsSnapshot,
        addedOrder: addedOrder ?? this.addedOrder,
        updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      );
  CartDraftItemRow copyWithCompanion(CartDraftItemsCompanion data) {
    return CartDraftItemRow(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      cashierId: data.cashierId.present ? data.cashierId.value : this.cashierId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      productId: data.productId.present ? data.productId.value : this.productId,
      quantityMilli: data.quantityMilli.present
          ? data.quantityMilli.value
          : this.quantityMilli,
      unitPriceCentsSnapshot: data.unitPriceCentsSnapshot.present
          ? data.unitPriceCentsSnapshot.value
          : this.unitPriceCentsSnapshot,
      addedOrder:
          data.addedOrder.present ? data.addedOrder.value : this.addedOrder,
      updatedAtEpochMs: data.updatedAtEpochMs.present
          ? data.updatedAtEpochMs.value
          : this.updatedAtEpochMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CartDraftItemRow(')
          ..write('shopId: $shopId, ')
          ..write('cashierId: $cashierId, ')
          ..write('deviceId: $deviceId, ')
          ..write('productId: $productId, ')
          ..write('quantityMilli: $quantityMilli, ')
          ..write('unitPriceCentsSnapshot: $unitPriceCentsSnapshot, ')
          ..write('addedOrder: $addedOrder, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(shopId, cashierId, deviceId, productId,
      quantityMilli, unitPriceCentsSnapshot, addedOrder, updatedAtEpochMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CartDraftItemRow &&
          other.shopId == this.shopId &&
          other.cashierId == this.cashierId &&
          other.deviceId == this.deviceId &&
          other.productId == this.productId &&
          other.quantityMilli == this.quantityMilli &&
          other.unitPriceCentsSnapshot == this.unitPriceCentsSnapshot &&
          other.addedOrder == this.addedOrder &&
          other.updatedAtEpochMs == this.updatedAtEpochMs);
}

class CartDraftItemsCompanion extends UpdateCompanion<CartDraftItemRow> {
  final Value<String> shopId;
  final Value<String> cashierId;
  final Value<String> deviceId;
  final Value<String> productId;
  final Value<int> quantityMilli;
  final Value<int> unitPriceCentsSnapshot;
  final Value<int> addedOrder;
  final Value<int> updatedAtEpochMs;
  final Value<int> rowid;
  const CartDraftItemsCompanion({
    this.shopId = const Value.absent(),
    this.cashierId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.productId = const Value.absent(),
    this.quantityMilli = const Value.absent(),
    this.unitPriceCentsSnapshot = const Value.absent(),
    this.addedOrder = const Value.absent(),
    this.updatedAtEpochMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CartDraftItemsCompanion.insert({
    required String shopId,
    this.cashierId = const Value.absent(),
    this.deviceId = const Value.absent(),
    required String productId,
    required int quantityMilli,
    this.unitPriceCentsSnapshot = const Value.absent(),
    required int addedOrder,
    required int updatedAtEpochMs,
    this.rowid = const Value.absent(),
  })  : shopId = Value(shopId),
        productId = Value(productId),
        quantityMilli = Value(quantityMilli),
        addedOrder = Value(addedOrder),
        updatedAtEpochMs = Value(updatedAtEpochMs);
  static Insertable<CartDraftItemRow> custom({
    Expression<String>? shopId,
    Expression<String>? cashierId,
    Expression<String>? deviceId,
    Expression<String>? productId,
    Expression<int>? quantityMilli,
    Expression<int>? unitPriceCentsSnapshot,
    Expression<int>? addedOrder,
    Expression<int>? updatedAtEpochMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (cashierId != null) 'cashier_id': cashierId,
      if (deviceId != null) 'device_id': deviceId,
      if (productId != null) 'product_id': productId,
      if (quantityMilli != null) 'quantity_milli': quantityMilli,
      if (unitPriceCentsSnapshot != null)
        'unit_price_cents_snapshot': unitPriceCentsSnapshot,
      if (addedOrder != null) 'added_order': addedOrder,
      if (updatedAtEpochMs != null) 'updated_at_epoch_ms': updatedAtEpochMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CartDraftItemsCompanion copyWith(
      {Value<String>? shopId,
      Value<String>? cashierId,
      Value<String>? deviceId,
      Value<String>? productId,
      Value<int>? quantityMilli,
      Value<int>? unitPriceCentsSnapshot,
      Value<int>? addedOrder,
      Value<int>? updatedAtEpochMs,
      Value<int>? rowid}) {
    return CartDraftItemsCompanion(
      shopId: shopId ?? this.shopId,
      cashierId: cashierId ?? this.cashierId,
      deviceId: deviceId ?? this.deviceId,
      productId: productId ?? this.productId,
      quantityMilli: quantityMilli ?? this.quantityMilli,
      unitPriceCentsSnapshot:
          unitPriceCentsSnapshot ?? this.unitPriceCentsSnapshot,
      addedOrder: addedOrder ?? this.addedOrder,
      updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (cashierId.present) {
      map['cashier_id'] = Variable<String>(cashierId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (quantityMilli.present) {
      map['quantity_milli'] = Variable<int>(quantityMilli.value);
    }
    if (unitPriceCentsSnapshot.present) {
      map['unit_price_cents_snapshot'] =
          Variable<int>(unitPriceCentsSnapshot.value);
    }
    if (addedOrder.present) {
      map['added_order'] = Variable<int>(addedOrder.value);
    }
    if (updatedAtEpochMs.present) {
      map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CartDraftItemsCompanion(')
          ..write('shopId: $shopId, ')
          ..write('cashierId: $cashierId, ')
          ..write('deviceId: $deviceId, ')
          ..write('productId: $productId, ')
          ..write('quantityMilli: $quantityMilli, ')
          ..write('unitPriceCentsSnapshot: $unitPriceCentsSnapshot, ')
          ..write('addedOrder: $addedOrder, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CheckoutSessionsTable extends CheckoutSessions
    with TableInfo<$CheckoutSessionsTable, CheckoutSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CheckoutSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
      'shop_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES shops (id) ON DELETE CASCADE'));
  static const VerificationMeta _cashierIdMeta =
      const VerificationMeta('cashierId');
  @override
  late final GeneratedColumn<String> cashierId = GeneratedColumn<String>(
      'cashier_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES users (id) ON DELETE CASCADE'));
  static const VerificationMeta _deviceIdMeta =
      const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
      'device_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES devices (id) ON DELETE CASCADE'));
  static const VerificationMeta _clientTransactionIdMeta =
      const VerificationMeta('clientTransactionId');
  @override
  late final GeneratedColumn<String> clientTransactionId =
      GeneratedColumn<String>('client_transaction_id', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtEpochMsMeta =
      const VerificationMeta('createdAtEpochMs');
  @override
  late final GeneratedColumn<int> createdAtEpochMs = GeneratedColumn<int>(
      'created_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtEpochMsMeta =
      const VerificationMeta('updatedAtEpochMs');
  @override
  late final GeneratedColumn<int> updatedAtEpochMs = GeneratedColumn<int>(
      'updated_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        shopId,
        cashierId,
        deviceId,
        clientTransactionId,
        createdAtEpochMs,
        updatedAtEpochMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'checkout_sessions';
  @override
  VerificationContext validateIntegrity(Insertable<CheckoutSessionRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(_shopIdMeta,
          shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta));
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('cashier_id')) {
      context.handle(_cashierIdMeta,
          cashierId.isAcceptableOrUnknown(data['cashier_id']!, _cashierIdMeta));
    } else if (isInserting) {
      context.missing(_cashierIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta,
          deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('client_transaction_id')) {
      context.handle(
          _clientTransactionIdMeta,
          clientTransactionId.isAcceptableOrUnknown(
              data['client_transaction_id']!, _clientTransactionIdMeta));
    } else if (isInserting) {
      context.missing(_clientTransactionIdMeta);
    }
    if (data.containsKey('created_at_epoch_ms')) {
      context.handle(
          _createdAtEpochMsMeta,
          createdAtEpochMs.isAcceptableOrUnknown(
              data['created_at_epoch_ms']!, _createdAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtEpochMsMeta);
    }
    if (data.containsKey('updated_at_epoch_ms')) {
      context.handle(
          _updatedAtEpochMsMeta,
          updatedAtEpochMs.isAcceptableOrUnknown(
              data['updated_at_epoch_ms']!, _updatedAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_updatedAtEpochMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId, cashierId, deviceId};
  @override
  CheckoutSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CheckoutSessionRow(
      shopId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shop_id'])!,
      cashierId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cashier_id'])!,
      deviceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id'])!,
      clientTransactionId: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}client_transaction_id'])!,
      createdAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}created_at_epoch_ms'])!,
      updatedAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}updated_at_epoch_ms'])!,
    );
  }

  @override
  $CheckoutSessionsTable createAlias(String alias) {
    return $CheckoutSessionsTable(attachedDatabase, alias);
  }
}

class CheckoutSessionRow extends DataClass
    implements Insertable<CheckoutSessionRow> {
  final String shopId;
  final String cashierId;
  final String deviceId;
  final String clientTransactionId;
  final int createdAtEpochMs;
  final int updatedAtEpochMs;
  const CheckoutSessionRow(
      {required this.shopId,
      required this.cashierId,
      required this.deviceId,
      required this.clientTransactionId,
      required this.createdAtEpochMs,
      required this.updatedAtEpochMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['cashier_id'] = Variable<String>(cashierId);
    map['device_id'] = Variable<String>(deviceId);
    map['client_transaction_id'] = Variable<String>(clientTransactionId);
    map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs);
    map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs);
    return map;
  }

  CheckoutSessionsCompanion toCompanion(bool nullToAbsent) {
    return CheckoutSessionsCompanion(
      shopId: Value(shopId),
      cashierId: Value(cashierId),
      deviceId: Value(deviceId),
      clientTransactionId: Value(clientTransactionId),
      createdAtEpochMs: Value(createdAtEpochMs),
      updatedAtEpochMs: Value(updatedAtEpochMs),
    );
  }

  factory CheckoutSessionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CheckoutSessionRow(
      shopId: serializer.fromJson<String>(json['shopId']),
      cashierId: serializer.fromJson<String>(json['cashierId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      clientTransactionId:
          serializer.fromJson<String>(json['clientTransactionId']),
      createdAtEpochMs: serializer.fromJson<int>(json['createdAtEpochMs']),
      updatedAtEpochMs: serializer.fromJson<int>(json['updatedAtEpochMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'cashierId': serializer.toJson<String>(cashierId),
      'deviceId': serializer.toJson<String>(deviceId),
      'clientTransactionId': serializer.toJson<String>(clientTransactionId),
      'createdAtEpochMs': serializer.toJson<int>(createdAtEpochMs),
      'updatedAtEpochMs': serializer.toJson<int>(updatedAtEpochMs),
    };
  }

  CheckoutSessionRow copyWith(
          {String? shopId,
          String? cashierId,
          String? deviceId,
          String? clientTransactionId,
          int? createdAtEpochMs,
          int? updatedAtEpochMs}) =>
      CheckoutSessionRow(
        shopId: shopId ?? this.shopId,
        cashierId: cashierId ?? this.cashierId,
        deviceId: deviceId ?? this.deviceId,
        clientTransactionId: clientTransactionId ?? this.clientTransactionId,
        createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
        updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      );
  CheckoutSessionRow copyWithCompanion(CheckoutSessionsCompanion data) {
    return CheckoutSessionRow(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      cashierId: data.cashierId.present ? data.cashierId.value : this.cashierId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      clientTransactionId: data.clientTransactionId.present
          ? data.clientTransactionId.value
          : this.clientTransactionId,
      createdAtEpochMs: data.createdAtEpochMs.present
          ? data.createdAtEpochMs.value
          : this.createdAtEpochMs,
      updatedAtEpochMs: data.updatedAtEpochMs.present
          ? data.updatedAtEpochMs.value
          : this.updatedAtEpochMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CheckoutSessionRow(')
          ..write('shopId: $shopId, ')
          ..write('cashierId: $cashierId, ')
          ..write('deviceId: $deviceId, ')
          ..write('clientTransactionId: $clientTransactionId, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(shopId, cashierId, deviceId,
      clientTransactionId, createdAtEpochMs, updatedAtEpochMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CheckoutSessionRow &&
          other.shopId == this.shopId &&
          other.cashierId == this.cashierId &&
          other.deviceId == this.deviceId &&
          other.clientTransactionId == this.clientTransactionId &&
          other.createdAtEpochMs == this.createdAtEpochMs &&
          other.updatedAtEpochMs == this.updatedAtEpochMs);
}

class CheckoutSessionsCompanion extends UpdateCompanion<CheckoutSessionRow> {
  final Value<String> shopId;
  final Value<String> cashierId;
  final Value<String> deviceId;
  final Value<String> clientTransactionId;
  final Value<int> createdAtEpochMs;
  final Value<int> updatedAtEpochMs;
  final Value<int> rowid;
  const CheckoutSessionsCompanion({
    this.shopId = const Value.absent(),
    this.cashierId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.clientTransactionId = const Value.absent(),
    this.createdAtEpochMs = const Value.absent(),
    this.updatedAtEpochMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CheckoutSessionsCompanion.insert({
    required String shopId,
    required String cashierId,
    required String deviceId,
    required String clientTransactionId,
    required int createdAtEpochMs,
    required int updatedAtEpochMs,
    this.rowid = const Value.absent(),
  })  : shopId = Value(shopId),
        cashierId = Value(cashierId),
        deviceId = Value(deviceId),
        clientTransactionId = Value(clientTransactionId),
        createdAtEpochMs = Value(createdAtEpochMs),
        updatedAtEpochMs = Value(updatedAtEpochMs);
  static Insertable<CheckoutSessionRow> custom({
    Expression<String>? shopId,
    Expression<String>? cashierId,
    Expression<String>? deviceId,
    Expression<String>? clientTransactionId,
    Expression<int>? createdAtEpochMs,
    Expression<int>? updatedAtEpochMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (cashierId != null) 'cashier_id': cashierId,
      if (deviceId != null) 'device_id': deviceId,
      if (clientTransactionId != null)
        'client_transaction_id': clientTransactionId,
      if (createdAtEpochMs != null) 'created_at_epoch_ms': createdAtEpochMs,
      if (updatedAtEpochMs != null) 'updated_at_epoch_ms': updatedAtEpochMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CheckoutSessionsCompanion copyWith(
      {Value<String>? shopId,
      Value<String>? cashierId,
      Value<String>? deviceId,
      Value<String>? clientTransactionId,
      Value<int>? createdAtEpochMs,
      Value<int>? updatedAtEpochMs,
      Value<int>? rowid}) {
    return CheckoutSessionsCompanion(
      shopId: shopId ?? this.shopId,
      cashierId: cashierId ?? this.cashierId,
      deviceId: deviceId ?? this.deviceId,
      clientTransactionId: clientTransactionId ?? this.clientTransactionId,
      createdAtEpochMs: createdAtEpochMs ?? this.createdAtEpochMs,
      updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (cashierId.present) {
      map['cashier_id'] = Variable<String>(cashierId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (clientTransactionId.present) {
      map['client_transaction_id'] =
          Variable<String>(clientTransactionId.value);
    }
    if (createdAtEpochMs.present) {
      map['created_at_epoch_ms'] = Variable<int>(createdAtEpochMs.value);
    }
    if (updatedAtEpochMs.present) {
      map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CheckoutSessionsCompanion(')
          ..write('shopId: $shopId, ')
          ..write('cashierId: $cashierId, ')
          ..write('deviceId: $deviceId, ')
          ..write('clientTransactionId: $clientTransactionId, ')
          ..write('createdAtEpochMs: $createdAtEpochMs, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AuthSessionsTable extends AuthSessions
    with TableInfo<$AuthSessionsTable, AuthSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuthSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deviceIdMeta =
      const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
      'device_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES devices (id) ON DELETE CASCADE'));
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
      'shop_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES shops (id) ON DELETE CASCADE'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES users (id) ON DELETE CASCADE'));
  static const VerificationMeta _sessionStateMeta =
      const VerificationMeta('sessionState');
  @override
  late final GeneratedColumnWithTypeConverter<AuthSessionState, String>
      sessionState = GeneratedColumn<String>(
              'session_state', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<AuthSessionState>(
              $AuthSessionsTable.$convertersessionState);
  static const VerificationMeta _lastActivityEpochMsMeta =
      const VerificationMeta('lastActivityEpochMs');
  @override
  late final GeneratedColumn<int> lastActivityEpochMs = GeneratedColumn<int>(
      'last_activity_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _authenticatedAtEpochMsMeta =
      const VerificationMeta('authenticatedAtEpochMs');
  @override
  late final GeneratedColumn<int> authenticatedAtEpochMs = GeneratedColumn<int>(
      'authenticated_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtEpochMsMeta =
      const VerificationMeta('updatedAtEpochMs');
  @override
  late final GeneratedColumn<int> updatedAtEpochMs = GeneratedColumn<int>(
      'updated_at_epoch_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        deviceId,
        shopId,
        userId,
        sessionState,
        lastActivityEpochMs,
        authenticatedAtEpochMs,
        updatedAtEpochMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'auth_sessions';
  @override
  VerificationContext validateIntegrity(Insertable<AuthSessionRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta,
          deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('shop_id')) {
      context.handle(_shopIdMeta,
          shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta));
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    context.handle(_sessionStateMeta, const VerificationResult.success());
    if (data.containsKey('last_activity_epoch_ms')) {
      context.handle(
          _lastActivityEpochMsMeta,
          lastActivityEpochMs.isAcceptableOrUnknown(
              data['last_activity_epoch_ms']!, _lastActivityEpochMsMeta));
    } else if (isInserting) {
      context.missing(_lastActivityEpochMsMeta);
    }
    if (data.containsKey('authenticated_at_epoch_ms')) {
      context.handle(
          _authenticatedAtEpochMsMeta,
          authenticatedAtEpochMs.isAcceptableOrUnknown(
              data['authenticated_at_epoch_ms']!, _authenticatedAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_authenticatedAtEpochMsMeta);
    }
    if (data.containsKey('updated_at_epoch_ms')) {
      context.handle(
          _updatedAtEpochMsMeta,
          updatedAtEpochMs.isAcceptableOrUnknown(
              data['updated_at_epoch_ms']!, _updatedAtEpochMsMeta));
    } else if (isInserting) {
      context.missing(_updatedAtEpochMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deviceId};
  @override
  AuthSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuthSessionRow(
      deviceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id'])!,
      shopId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shop_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      sessionState: $AuthSessionsTable.$convertersessionState.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}session_state'])!),
      lastActivityEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}last_activity_epoch_ms'])!,
      authenticatedAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}authenticated_at_epoch_ms'])!,
      updatedAtEpochMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}updated_at_epoch_ms'])!,
    );
  }

  @override
  $AuthSessionsTable createAlias(String alias) {
    return $AuthSessionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AuthSessionState, String, String>
      $convertersessionState =
      const EnumNameConverter<AuthSessionState>(AuthSessionState.values);
}

class AuthSessionRow extends DataClass implements Insertable<AuthSessionRow> {
  final String deviceId;
  final String shopId;
  final String userId;
  final AuthSessionState sessionState;
  final int lastActivityEpochMs;
  final int authenticatedAtEpochMs;
  final int updatedAtEpochMs;
  const AuthSessionRow(
      {required this.deviceId,
      required this.shopId,
      required this.userId,
      required this.sessionState,
      required this.lastActivityEpochMs,
      required this.authenticatedAtEpochMs,
      required this.updatedAtEpochMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['device_id'] = Variable<String>(deviceId);
    map['shop_id'] = Variable<String>(shopId);
    map['user_id'] = Variable<String>(userId);
    {
      map['session_state'] = Variable<String>(
          $AuthSessionsTable.$convertersessionState.toSql(sessionState));
    }
    map['last_activity_epoch_ms'] = Variable<int>(lastActivityEpochMs);
    map['authenticated_at_epoch_ms'] = Variable<int>(authenticatedAtEpochMs);
    map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs);
    return map;
  }

  AuthSessionsCompanion toCompanion(bool nullToAbsent) {
    return AuthSessionsCompanion(
      deviceId: Value(deviceId),
      shopId: Value(shopId),
      userId: Value(userId),
      sessionState: Value(sessionState),
      lastActivityEpochMs: Value(lastActivityEpochMs),
      authenticatedAtEpochMs: Value(authenticatedAtEpochMs),
      updatedAtEpochMs: Value(updatedAtEpochMs),
    );
  }

  factory AuthSessionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuthSessionRow(
      deviceId: serializer.fromJson<String>(json['deviceId']),
      shopId: serializer.fromJson<String>(json['shopId']),
      userId: serializer.fromJson<String>(json['userId']),
      sessionState: $AuthSessionsTable.$convertersessionState
          .fromJson(serializer.fromJson<String>(json['sessionState'])),
      lastActivityEpochMs:
          serializer.fromJson<int>(json['lastActivityEpochMs']),
      authenticatedAtEpochMs:
          serializer.fromJson<int>(json['authenticatedAtEpochMs']),
      updatedAtEpochMs: serializer.fromJson<int>(json['updatedAtEpochMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deviceId': serializer.toJson<String>(deviceId),
      'shopId': serializer.toJson<String>(shopId),
      'userId': serializer.toJson<String>(userId),
      'sessionState': serializer.toJson<String>(
          $AuthSessionsTable.$convertersessionState.toJson(sessionState)),
      'lastActivityEpochMs': serializer.toJson<int>(lastActivityEpochMs),
      'authenticatedAtEpochMs': serializer.toJson<int>(authenticatedAtEpochMs),
      'updatedAtEpochMs': serializer.toJson<int>(updatedAtEpochMs),
    };
  }

  AuthSessionRow copyWith(
          {String? deviceId,
          String? shopId,
          String? userId,
          AuthSessionState? sessionState,
          int? lastActivityEpochMs,
          int? authenticatedAtEpochMs,
          int? updatedAtEpochMs}) =>
      AuthSessionRow(
        deviceId: deviceId ?? this.deviceId,
        shopId: shopId ?? this.shopId,
        userId: userId ?? this.userId,
        sessionState: sessionState ?? this.sessionState,
        lastActivityEpochMs: lastActivityEpochMs ?? this.lastActivityEpochMs,
        authenticatedAtEpochMs:
            authenticatedAtEpochMs ?? this.authenticatedAtEpochMs,
        updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      );
  AuthSessionRow copyWithCompanion(AuthSessionsCompanion data) {
    return AuthSessionRow(
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      userId: data.userId.present ? data.userId.value : this.userId,
      sessionState: data.sessionState.present
          ? data.sessionState.value
          : this.sessionState,
      lastActivityEpochMs: data.lastActivityEpochMs.present
          ? data.lastActivityEpochMs.value
          : this.lastActivityEpochMs,
      authenticatedAtEpochMs: data.authenticatedAtEpochMs.present
          ? data.authenticatedAtEpochMs.value
          : this.authenticatedAtEpochMs,
      updatedAtEpochMs: data.updatedAtEpochMs.present
          ? data.updatedAtEpochMs.value
          : this.updatedAtEpochMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuthSessionRow(')
          ..write('deviceId: $deviceId, ')
          ..write('shopId: $shopId, ')
          ..write('userId: $userId, ')
          ..write('sessionState: $sessionState, ')
          ..write('lastActivityEpochMs: $lastActivityEpochMs, ')
          ..write('authenticatedAtEpochMs: $authenticatedAtEpochMs, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(deviceId, shopId, userId, sessionState,
      lastActivityEpochMs, authenticatedAtEpochMs, updatedAtEpochMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuthSessionRow &&
          other.deviceId == this.deviceId &&
          other.shopId == this.shopId &&
          other.userId == this.userId &&
          other.sessionState == this.sessionState &&
          other.lastActivityEpochMs == this.lastActivityEpochMs &&
          other.authenticatedAtEpochMs == this.authenticatedAtEpochMs &&
          other.updatedAtEpochMs == this.updatedAtEpochMs);
}

class AuthSessionsCompanion extends UpdateCompanion<AuthSessionRow> {
  final Value<String> deviceId;
  final Value<String> shopId;
  final Value<String> userId;
  final Value<AuthSessionState> sessionState;
  final Value<int> lastActivityEpochMs;
  final Value<int> authenticatedAtEpochMs;
  final Value<int> updatedAtEpochMs;
  final Value<int> rowid;
  const AuthSessionsCompanion({
    this.deviceId = const Value.absent(),
    this.shopId = const Value.absent(),
    this.userId = const Value.absent(),
    this.sessionState = const Value.absent(),
    this.lastActivityEpochMs = const Value.absent(),
    this.authenticatedAtEpochMs = const Value.absent(),
    this.updatedAtEpochMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AuthSessionsCompanion.insert({
    required String deviceId,
    required String shopId,
    required String userId,
    required AuthSessionState sessionState,
    required int lastActivityEpochMs,
    required int authenticatedAtEpochMs,
    required int updatedAtEpochMs,
    this.rowid = const Value.absent(),
  })  : deviceId = Value(deviceId),
        shopId = Value(shopId),
        userId = Value(userId),
        sessionState = Value(sessionState),
        lastActivityEpochMs = Value(lastActivityEpochMs),
        authenticatedAtEpochMs = Value(authenticatedAtEpochMs),
        updatedAtEpochMs = Value(updatedAtEpochMs);
  static Insertable<AuthSessionRow> custom({
    Expression<String>? deviceId,
    Expression<String>? shopId,
    Expression<String>? userId,
    Expression<String>? sessionState,
    Expression<int>? lastActivityEpochMs,
    Expression<int>? authenticatedAtEpochMs,
    Expression<int>? updatedAtEpochMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deviceId != null) 'device_id': deviceId,
      if (shopId != null) 'shop_id': shopId,
      if (userId != null) 'user_id': userId,
      if (sessionState != null) 'session_state': sessionState,
      if (lastActivityEpochMs != null)
        'last_activity_epoch_ms': lastActivityEpochMs,
      if (authenticatedAtEpochMs != null)
        'authenticated_at_epoch_ms': authenticatedAtEpochMs,
      if (updatedAtEpochMs != null) 'updated_at_epoch_ms': updatedAtEpochMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AuthSessionsCompanion copyWith(
      {Value<String>? deviceId,
      Value<String>? shopId,
      Value<String>? userId,
      Value<AuthSessionState>? sessionState,
      Value<int>? lastActivityEpochMs,
      Value<int>? authenticatedAtEpochMs,
      Value<int>? updatedAtEpochMs,
      Value<int>? rowid}) {
    return AuthSessionsCompanion(
      deviceId: deviceId ?? this.deviceId,
      shopId: shopId ?? this.shopId,
      userId: userId ?? this.userId,
      sessionState: sessionState ?? this.sessionState,
      lastActivityEpochMs: lastActivityEpochMs ?? this.lastActivityEpochMs,
      authenticatedAtEpochMs:
          authenticatedAtEpochMs ?? this.authenticatedAtEpochMs,
      updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (sessionState.present) {
      map['session_state'] = Variable<String>(
          $AuthSessionsTable.$convertersessionState.toSql(sessionState.value));
    }
    if (lastActivityEpochMs.present) {
      map['last_activity_epoch_ms'] = Variable<int>(lastActivityEpochMs.value);
    }
    if (authenticatedAtEpochMs.present) {
      map['authenticated_at_epoch_ms'] =
          Variable<int>(authenticatedAtEpochMs.value);
    }
    if (updatedAtEpochMs.present) {
      map['updated_at_epoch_ms'] = Variable<int>(updatedAtEpochMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuthSessionsCompanion(')
          ..write('deviceId: $deviceId, ')
          ..write('shopId: $shopId, ')
          ..write('userId: $userId, ')
          ..write('sessionState: $sessionState, ')
          ..write('lastActivityEpochMs: $lastActivityEpochMs, ')
          ..write('authenticatedAtEpochMs: $authenticatedAtEpochMs, ')
          ..write('updatedAtEpochMs: $updatedAtEpochMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$EssyPosDatabase extends GeneratedDatabase {
  _$EssyPosDatabase(QueryExecutor e) : super(e);
  $EssyPosDatabaseManager get managers => $EssyPosDatabaseManager(this);
  late final $ShopsTable shops = $ShopsTable(this);
  late final $UsersTable users = $UsersTable(this);
  late final $ShopMembersTable shopMembers = $ShopMembersTable(this);
  late final $DevicesTable devices = $DevicesTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $ProductsTable products = $ProductsTable(this);
  late final $CustomersTable customers = $CustomersTable(this);
  late final $SalesTable sales = $SalesTable(this);
  late final $SaleItemsTable saleItems = $SaleItemsTable(this);
  late final $SaleRefundsTable saleRefunds = $SaleRefundsTable(this);
  late final $SaleRefundItemsTable saleRefundItems =
      $SaleRefundItemsTable(this);
  late final $PaymentsTable payments = $PaymentsTable(this);
  late final $StockMovementsTable stockMovements = $StockMovementsTable(this);
  late final $SyncEventsTable syncEvents = $SyncEventsTable(this);
  late final $DeviceSyncCursorsTable deviceSyncCursors =
      $DeviceSyncCursorsTable(this);
  late final $CartDraftItemsTable cartDraftItems = $CartDraftItemsTable(this);
  late final $CheckoutSessionsTable checkoutSessions =
      $CheckoutSessionsTable(this);
  late final $AuthSessionsTable authSessions = $AuthSessionsTable(this);
  late final Index indexUsersPhoneOrUsername = Index(
      'index_users_phone_or_username',
      'CREATE UNIQUE INDEX index_users_phone_or_username ON users (phone_or_username)');
  late final Index indexShopMembersShopIdUserId = Index(
      'index_shop_members_shop_id_user_id',
      'CREATE UNIQUE INDEX index_shop_members_shop_id_user_id ON shop_members (shop_id, user_id)');
  late final Index indexShopMembersUserId = Index('index_shop_members_user_id',
      'CREATE INDEX index_shop_members_user_id ON shop_members (user_id)');
  late final Index indexShopMembersShopIdRole = Index(
      'index_shop_members_shop_id_role',
      'CREATE INDEX index_shop_members_shop_id_role ON shop_members (shop_id, role)');
  late final Index indexDevicesShopId = Index('index_devices_shop_id',
      'CREATE INDEX index_devices_shop_id ON devices (shop_id)');
  late final Index indexCategoriesShopIdName = Index(
      'index_categories_shop_id_name',
      'CREATE UNIQUE INDEX index_categories_shop_id_name ON categories (shop_id, name)');
  late final Index indexCategoriesShopIdIsActiveSortOrder = Index(
      'index_categories_shop_id_is_active_sort_order',
      'CREATE INDEX index_categories_shop_id_is_active_sort_order ON categories (shop_id, is_active, sort_order)');
  late final Index idxProductsShopActiveName = Index(
      'idx_products_shop_active_name',
      'CREATE INDEX idx_products_shop_active_name ON products (shop_id, is_active, name_search_key)');
  late final Index idxProductsShopBarcode = Index('idx_products_shop_barcode',
      'CREATE UNIQUE INDEX idx_products_shop_barcode ON products (shop_id, barcode)');
  late final Index idxProductsShopSku = Index('idx_products_shop_sku',
      'CREATE UNIQUE INDEX idx_products_shop_sku ON products (shop_id, sku)');
  late final Index idxProductsShopCategory = Index('idx_products_shop_category',
      'CREATE INDEX idx_products_shop_category ON products (shop_id, is_active, category_id)');
  late final Index idxProductsShopFrequent = Index('idx_products_shop_frequent',
      'CREATE INDEX idx_products_shop_frequent ON products (shop_id, is_active, sales_count, last_sold_at_epoch_ms)');
  late final Index idxProductsShopActiveStock = Index(
      'idx_products_shop_active_stock',
      'CREATE INDEX idx_products_shop_active_stock ON products (shop_id, is_active, current_stock_milli)');
  late final Index indexProductsCategoryId = Index('index_products_category_id',
      'CREATE INDEX index_products_category_id ON products (category_id)');
  late final Index indexCustomersShopIdName = Index(
      'index_customers_shop_id_name',
      'CREATE INDEX index_customers_shop_id_name ON customers (shop_id, name)');
  late final Index indexCustomersShopIdPhone = Index(
      'index_customers_shop_id_phone',
      'CREATE INDEX index_customers_shop_id_phone ON customers (shop_id, phone)');
  late final Index idxSalesClientTx = Index('idx_sales_client_tx',
      'CREATE UNIQUE INDEX idx_sales_client_tx ON sales (client_transaction_id)');
  late final Index idxSalesShopDate = Index('idx_sales_shop_date',
      'CREATE INDEX idx_sales_shop_date ON sales (shop_id, created_at_epoch_ms)');
  late final Index idxSalesShopCashier = Index('idx_sales_shop_cashier',
      'CREATE INDEX idx_sales_shop_cashier ON sales (shop_id, cashier_id, created_at_epoch_ms)');
  late final Index idxSalesSyncStatus = Index('idx_sales_sync_status',
      'CREATE INDEX idx_sales_sync_status ON sales (sync_status, created_at_epoch_ms)');
  late final Index indexSalesDeviceId = Index('index_sales_device_id',
      'CREATE INDEX index_sales_device_id ON sales (device_id)');
  late final Index indexSalesCashierId = Index('index_sales_cashier_id',
      'CREATE INDEX index_sales_cashier_id ON sales (cashier_id)');
  late final Index indexSalesCustomerId = Index('index_sales_customer_id',
      'CREATE INDEX index_sales_customer_id ON sales (customer_id)');
  late final Index indexSaleItemsSaleId = Index('index_sale_items_sale_id',
      'CREATE INDEX index_sale_items_sale_id ON sale_items (sale_id)');
  late final Index indexSaleItemsProductId = Index(
      'index_sale_items_product_id',
      'CREATE INDEX index_sale_items_product_id ON sale_items (product_id)');
  late final Index indexSaleRefundsOriginalSaleId = Index(
      'index_sale_refunds_original_sale_id',
      'CREATE INDEX index_sale_refunds_original_sale_id ON sale_refunds (original_sale_id)');
  late final Index indexSaleRefundsShopIdCreatedAtEpochMs = Index(
      'index_sale_refunds_shop_id_created_at_epoch_ms',
      'CREATE INDEX index_sale_refunds_shop_id_created_at_epoch_ms ON sale_refunds (shop_id, created_at_epoch_ms)');
  late final Index indexSaleRefundsDeviceId = Index(
      'index_sale_refunds_device_id',
      'CREATE INDEX index_sale_refunds_device_id ON sale_refunds (device_id)');
  late final Index indexSaleRefundsCashierId = Index(
      'index_sale_refunds_cashier_id',
      'CREATE INDEX index_sale_refunds_cashier_id ON sale_refunds (cashier_id)');
  late final Index indexSaleRefundItemsRefundId = Index(
      'index_sale_refund_items_refund_id',
      'CREATE INDEX index_sale_refund_items_refund_id ON sale_refund_items (refund_id)');
  late final Index indexSaleRefundItemsOriginalSaleItemId = Index(
      'index_sale_refund_items_original_sale_item_id',
      'CREATE INDEX index_sale_refund_items_original_sale_item_id ON sale_refund_items (original_sale_item_id)');
  late final Index indexSaleRefundItemsProductId = Index(
      'index_sale_refund_items_product_id',
      'CREATE INDEX index_sale_refund_items_product_id ON sale_refund_items (product_id)');
  late final Index indexPaymentsSaleId = Index('index_payments_sale_id',
      'CREATE INDEX index_payments_sale_id ON payments (sale_id)');
  late final Index indexPaymentsShopIdCreatedAtEpochMs = Index(
      'index_payments_shop_id_created_at_epoch_ms',
      'CREATE INDEX index_payments_shop_id_created_at_epoch_ms ON payments (shop_id, created_at_epoch_ms)');
  late final Index indexStockMovementsShopIdProductIdCreatedAtEpochMs = Index(
      'index_stock_movements_shop_id_product_id_created_at_epoch_ms',
      'CREATE INDEX index_stock_movements_shop_id_product_id_created_at_epoch_ms ON stock_movements (shop_id, product_id, created_at_epoch_ms)');
  late final Index indexStockMovementsProductId = Index(
      'index_stock_movements_product_id',
      'CREATE INDEX index_stock_movements_product_id ON stock_movements (product_id)');
  late final Index indexStockMovementsDeviceId = Index(
      'index_stock_movements_device_id',
      'CREATE INDEX index_stock_movements_device_id ON stock_movements (device_id)');
  late final Index indexStockMovementsUserId = Index(
      'index_stock_movements_user_id',
      'CREATE INDEX index_stock_movements_user_id ON stock_movements (user_id)');
  late final Index indexStockMovementsReferenceId = Index(
      'index_stock_movements_reference_id',
      'CREATE INDEX index_stock_movements_reference_id ON stock_movements (reference_id)');
  late final Index indexStockMovementsSyncStatus = Index(
      'index_stock_movements_sync_status',
      'CREATE INDEX index_stock_movements_sync_status ON stock_movements (sync_status)');
  late final Index idxStockMovementsClientOp = Index(
      'idx_stock_movements_client_op',
      'CREATE UNIQUE INDEX idx_stock_movements_client_op ON stock_movements (client_operation_id)');
  late final Index idxStockMovementsShopBusinessTs = Index(
      'idx_stock_movements_shop_business_ts',
      'CREATE INDEX idx_stock_movements_shop_business_ts ON stock_movements (shop_id, business_timestamp_epoch_ms)');
  late final Index idxSyncEventsStatusCreated = Index(
      'idx_sync_events_status_created',
      'CREATE INDEX idx_sync_events_status_created ON sync_events (sync_status, created_at_epoch_ms)');
  late final Index indexSyncEventsShopId = Index('index_sync_events_shop_id',
      'CREATE INDEX index_sync_events_shop_id ON sync_events (shop_id)');
  late final Index indexCartDraftItemsProductId = Index(
      'index_cart_draft_items_product_id',
      'CREATE INDEX index_cart_draft_items_product_id ON cart_draft_items (product_id)');
  late final Index idxCartDraftScopeOrder = Index('idx_cart_draft_scope_order',
      'CREATE INDEX idx_cart_draft_scope_order ON cart_draft_items (shop_id, cashier_id, device_id, added_order)');
  late final Index idxCheckoutSessionsClientTx = Index(
      'idx_checkout_sessions_client_tx',
      'CREATE UNIQUE INDEX idx_checkout_sessions_client_tx ON checkout_sessions (client_transaction_id)');
  late final Index idxAuthSessionsShopUser = Index(
      'idx_auth_sessions_shop_user',
      'CREATE INDEX idx_auth_sessions_shop_user ON auth_sessions (shop_id, user_id)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        shops,
        users,
        shopMembers,
        devices,
        categories,
        products,
        customers,
        sales,
        saleItems,
        saleRefunds,
        saleRefundItems,
        payments,
        stockMovements,
        syncEvents,
        deviceSyncCursors,
        cartDraftItems,
        checkoutSessions,
        authSessions,
        indexUsersPhoneOrUsername,
        indexShopMembersShopIdUserId,
        indexShopMembersUserId,
        indexShopMembersShopIdRole,
        indexDevicesShopId,
        indexCategoriesShopIdName,
        indexCategoriesShopIdIsActiveSortOrder,
        idxProductsShopActiveName,
        idxProductsShopBarcode,
        idxProductsShopSku,
        idxProductsShopCategory,
        idxProductsShopFrequent,
        idxProductsShopActiveStock,
        indexProductsCategoryId,
        indexCustomersShopIdName,
        indexCustomersShopIdPhone,
        idxSalesClientTx,
        idxSalesShopDate,
        idxSalesShopCashier,
        idxSalesSyncStatus,
        indexSalesDeviceId,
        indexSalesCashierId,
        indexSalesCustomerId,
        indexSaleItemsSaleId,
        indexSaleItemsProductId,
        indexSaleRefundsOriginalSaleId,
        indexSaleRefundsShopIdCreatedAtEpochMs,
        indexSaleRefundsDeviceId,
        indexSaleRefundsCashierId,
        indexSaleRefundItemsRefundId,
        indexSaleRefundItemsOriginalSaleItemId,
        indexSaleRefundItemsProductId,
        indexPaymentsSaleId,
        indexPaymentsShopIdCreatedAtEpochMs,
        indexStockMovementsShopIdProductIdCreatedAtEpochMs,
        indexStockMovementsProductId,
        indexStockMovementsDeviceId,
        indexStockMovementsUserId,
        indexStockMovementsReferenceId,
        indexStockMovementsSyncStatus,
        idxStockMovementsClientOp,
        idxStockMovementsShopBusinessTs,
        idxSyncEventsStatusCreated,
        indexSyncEventsShopId,
        indexCartDraftItemsProductId,
        idxCartDraftScopeOrder,
        idxCheckoutSessionsClientTx,
        idxAuthSessionsShopUser
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('shops',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('shop_members', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('shops',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('devices', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('shops',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('categories', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('shops',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('products', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('categories',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('products', kind: UpdateKind.update),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('shops',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('customers', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('customers',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('sales', kind: UpdateKind.update),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('sales',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('sale_items', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('sale_refunds',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('sale_refund_items', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('sales',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('payments', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('products',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('cart_draft_items', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('shops',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('checkout_sessions', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('users',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('checkout_sessions', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('devices',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('checkout_sessions', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('devices',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('auth_sessions', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('shops',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('auth_sessions', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('users',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('auth_sessions', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $$ShopsTableCreateCompanionBuilder = ShopsCompanion Function({
  required String id,
  required String name,
  Value<String?> address,
  Value<String?> phone,
  Value<String> currencyCode,
  Value<String> timezoneId,
  Value<int> nextSaleSequence,
  Value<int> inactivityLockSeconds,
  Value<bool> setupCompleted,
  required int createdAtEpochMs,
  required int updatedAtEpochMs,
  Value<int> rowid,
});
typedef $$ShopsTableUpdateCompanionBuilder = ShopsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> address,
  Value<String?> phone,
  Value<String> currencyCode,
  Value<String> timezoneId,
  Value<int> nextSaleSequence,
  Value<int> inactivityLockSeconds,
  Value<bool> setupCompleted,
  Value<int> createdAtEpochMs,
  Value<int> updatedAtEpochMs,
  Value<int> rowid,
});

final class $$ShopsTableReferences
    extends BaseReferences<_$EssyPosDatabase, $ShopsTable, ShopRow> {
  $$ShopsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ShopMembersTable, List<ShopMemberRow>>
      _shopMembersRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.shopMembers,
              aliasName:
                  $_aliasNameGenerator(db.shops.id, db.shopMembers.shopId));

  $$ShopMembersTableProcessedTableManager get shopMembersRefs {
    final manager = $$ShopMembersTableTableManager($_db, $_db.shopMembers)
        .filter((f) => f.shopId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_shopMembersRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$DevicesTable, List<DeviceRow>> _devicesRefsTable(
          _$EssyPosDatabase db) =>
      MultiTypedResultKey.fromTable(db.devices,
          aliasName: $_aliasNameGenerator(db.shops.id, db.devices.shopId));

  $$DevicesTableProcessedTableManager get devicesRefs {
    final manager = $$DevicesTableTableManager($_db, $_db.devices)
        .filter((f) => f.shopId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_devicesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CategoriesTable, List<CategoryRow>>
      _categoriesRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.categories,
              aliasName:
                  $_aliasNameGenerator(db.shops.id, db.categories.shopId));

  $$CategoriesTableProcessedTableManager get categoriesRefs {
    final manager = $$CategoriesTableTableManager($_db, $_db.categories)
        .filter((f) => f.shopId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_categoriesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ProductsTable, List<ProductRow>>
      _productsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.products,
              aliasName: $_aliasNameGenerator(db.shops.id, db.products.shopId));

  $$ProductsTableProcessedTableManager get productsRefs {
    final manager = $$ProductsTableTableManager($_db, $_db.products)
        .filter((f) => f.shopId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_productsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CustomersTable, List<CustomerRow>>
      _customersRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.customers,
              aliasName:
                  $_aliasNameGenerator(db.shops.id, db.customers.shopId));

  $$CustomersTableProcessedTableManager get customersRefs {
    final manager = $$CustomersTableTableManager($_db, $_db.customers)
        .filter((f) => f.shopId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_customersRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SalesTable, List<SaleRow>> _salesRefsTable(
          _$EssyPosDatabase db) =>
      MultiTypedResultKey.fromTable(db.sales,
          aliasName: $_aliasNameGenerator(db.shops.id, db.sales.shopId));

  $$SalesTableProcessedTableManager get salesRefs {
    final manager = $$SalesTableTableManager($_db, $_db.sales)
        .filter((f) => f.shopId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_salesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SaleRefundsTable, List<SaleRefundRow>>
      _saleRefundsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.saleRefunds,
              aliasName:
                  $_aliasNameGenerator(db.shops.id, db.saleRefunds.shopId));

  $$SaleRefundsTableProcessedTableManager get saleRefundsRefs {
    final manager = $$SaleRefundsTableTableManager($_db, $_db.saleRefunds)
        .filter((f) => f.shopId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_saleRefundsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$PaymentsTable, List<PaymentRow>>
      _paymentsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.payments,
              aliasName: $_aliasNameGenerator(db.shops.id, db.payments.shopId));

  $$PaymentsTableProcessedTableManager get paymentsRefs {
    final manager = $$PaymentsTableTableManager($_db, $_db.payments)
        .filter((f) => f.shopId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_paymentsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovementRow>>
      _stockMovementsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.stockMovements,
              aliasName:
                  $_aliasNameGenerator(db.shops.id, db.stockMovements.shopId));

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager($_db, $_db.stockMovements)
        .filter((f) => f.shopId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CheckoutSessionsTable, List<CheckoutSessionRow>>
      _checkoutSessionsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.checkoutSessions,
              aliasName: $_aliasNameGenerator(
                  db.shops.id, db.checkoutSessions.shopId));

  $$CheckoutSessionsTableProcessedTableManager get checkoutSessionsRefs {
    final manager =
        $$CheckoutSessionsTableTableManager($_db, $_db.checkoutSessions)
            .filter((f) => f.shopId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_checkoutSessionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$AuthSessionsTable, List<AuthSessionRow>>
      _authSessionsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.authSessions,
              aliasName:
                  $_aliasNameGenerator(db.shops.id, db.authSessions.shopId));

  $$AuthSessionsTableProcessedTableManager get authSessionsRefs {
    final manager = $$AuthSessionsTableTableManager($_db, $_db.authSessions)
        .filter((f) => f.shopId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_authSessionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ShopsTableFilterComposer
    extends Composer<_$EssyPosDatabase, $ShopsTable> {
  $$ShopsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get address => $composableBuilder(
      column: $table.address, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get timezoneId => $composableBuilder(
      column: $table.timezoneId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get nextSaleSequence => $composableBuilder(
      column: $table.nextSaleSequence,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get inactivityLockSeconds => $composableBuilder(
      column: $table.inactivityLockSeconds,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get setupCompleted => $composableBuilder(
      column: $table.setupCompleted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnFilters(column));

  Expression<bool> shopMembersRefs(
      Expression<bool> Function($$ShopMembersTableFilterComposer f) f) {
    final $$ShopMembersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.shopMembers,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopMembersTableFilterComposer(
              $db: $db,
              $table: $db.shopMembers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> devicesRefs(
      Expression<bool> Function($$DevicesTableFilterComposer f) f) {
    final $$DevicesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.devices,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DevicesTableFilterComposer(
              $db: $db,
              $table: $db.devices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> categoriesRefs(
      Expression<bool> Function($$CategoriesTableFilterComposer f) f) {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableFilterComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> productsRefs(
      Expression<bool> Function($$ProductsTableFilterComposer f) f) {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.products,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductsTableFilterComposer(
              $db: $db,
              $table: $db.products,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> customersRefs(
      Expression<bool> Function($$CustomersTableFilterComposer f) f) {
    final $$CustomersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.customers,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CustomersTableFilterComposer(
              $db: $db,
              $table: $db.customers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> salesRefs(
      Expression<bool> Function($$SalesTableFilterComposer f) f) {
    final $$SalesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sales,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SalesTableFilterComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> saleRefundsRefs(
      Expression<bool> Function($$SaleRefundsTableFilterComposer f) f) {
    final $$SaleRefundsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleRefunds,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleRefundsTableFilterComposer(
              $db: $db,
              $table: $db.saleRefunds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> paymentsRefs(
      Expression<bool> Function($$PaymentsTableFilterComposer f) f) {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.payments,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PaymentsTableFilterComposer(
              $db: $db,
              $table: $db.payments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> stockMovementsRefs(
      Expression<bool> Function($$StockMovementsTableFilterComposer f) f) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.stockMovements,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StockMovementsTableFilterComposer(
              $db: $db,
              $table: $db.stockMovements,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> checkoutSessionsRefs(
      Expression<bool> Function($$CheckoutSessionsTableFilterComposer f) f) {
    final $$CheckoutSessionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.checkoutSessions,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CheckoutSessionsTableFilterComposer(
              $db: $db,
              $table: $db.checkoutSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> authSessionsRefs(
      Expression<bool> Function($$AuthSessionsTableFilterComposer f) f) {
    final $$AuthSessionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.authSessions,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AuthSessionsTableFilterComposer(
              $db: $db,
              $table: $db.authSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ShopsTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $ShopsTable> {
  $$ShopsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get address => $composableBuilder(
      column: $table.address, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get timezoneId => $composableBuilder(
      column: $table.timezoneId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get nextSaleSequence => $composableBuilder(
      column: $table.nextSaleSequence,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get inactivityLockSeconds => $composableBuilder(
      column: $table.inactivityLockSeconds,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get setupCompleted => $composableBuilder(
      column: $table.setupCompleted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnOrderings(column));
}

class $$ShopsTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $ShopsTable> {
  $$ShopsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode, builder: (column) => column);

  GeneratedColumn<String> get timezoneId => $composableBuilder(
      column: $table.timezoneId, builder: (column) => column);

  GeneratedColumn<int> get nextSaleSequence => $composableBuilder(
      column: $table.nextSaleSequence, builder: (column) => column);

  GeneratedColumn<int> get inactivityLockSeconds => $composableBuilder(
      column: $table.inactivityLockSeconds, builder: (column) => column);

  GeneratedColumn<bool> get setupCompleted => $composableBuilder(
      column: $table.setupCompleted, builder: (column) => column);

  GeneratedColumn<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs, builder: (column) => column);

  GeneratedColumn<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs, builder: (column) => column);

  Expression<T> shopMembersRefs<T extends Object>(
      Expression<T> Function($$ShopMembersTableAnnotationComposer a) f) {
    final $$ShopMembersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.shopMembers,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopMembersTableAnnotationComposer(
              $db: $db,
              $table: $db.shopMembers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> devicesRefs<T extends Object>(
      Expression<T> Function($$DevicesTableAnnotationComposer a) f) {
    final $$DevicesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.devices,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DevicesTableAnnotationComposer(
              $db: $db,
              $table: $db.devices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> categoriesRefs<T extends Object>(
      Expression<T> Function($$CategoriesTableAnnotationComposer a) f) {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> productsRefs<T extends Object>(
      Expression<T> Function($$ProductsTableAnnotationComposer a) f) {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.products,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductsTableAnnotationComposer(
              $db: $db,
              $table: $db.products,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> customersRefs<T extends Object>(
      Expression<T> Function($$CustomersTableAnnotationComposer a) f) {
    final $$CustomersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.customers,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CustomersTableAnnotationComposer(
              $db: $db,
              $table: $db.customers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> salesRefs<T extends Object>(
      Expression<T> Function($$SalesTableAnnotationComposer a) f) {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sales,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SalesTableAnnotationComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> saleRefundsRefs<T extends Object>(
      Expression<T> Function($$SaleRefundsTableAnnotationComposer a) f) {
    final $$SaleRefundsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleRefunds,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleRefundsTableAnnotationComposer(
              $db: $db,
              $table: $db.saleRefunds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> paymentsRefs<T extends Object>(
      Expression<T> Function($$PaymentsTableAnnotationComposer a) f) {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.payments,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PaymentsTableAnnotationComposer(
              $db: $db,
              $table: $db.payments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> stockMovementsRefs<T extends Object>(
      Expression<T> Function($$StockMovementsTableAnnotationComposer a) f) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.stockMovements,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StockMovementsTableAnnotationComposer(
              $db: $db,
              $table: $db.stockMovements,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> checkoutSessionsRefs<T extends Object>(
      Expression<T> Function($$CheckoutSessionsTableAnnotationComposer a) f) {
    final $$CheckoutSessionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.checkoutSessions,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CheckoutSessionsTableAnnotationComposer(
              $db: $db,
              $table: $db.checkoutSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> authSessionsRefs<T extends Object>(
      Expression<T> Function($$AuthSessionsTableAnnotationComposer a) f) {
    final $$AuthSessionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.authSessions,
        getReferencedColumn: (t) => t.shopId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AuthSessionsTableAnnotationComposer(
              $db: $db,
              $table: $db.authSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ShopsTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $ShopsTable,
    ShopRow,
    $$ShopsTableFilterComposer,
    $$ShopsTableOrderingComposer,
    $$ShopsTableAnnotationComposer,
    $$ShopsTableCreateCompanionBuilder,
    $$ShopsTableUpdateCompanionBuilder,
    (ShopRow, $$ShopsTableReferences),
    ShopRow,
    PrefetchHooks Function(
        {bool shopMembersRefs,
        bool devicesRefs,
        bool categoriesRefs,
        bool productsRefs,
        bool customersRefs,
        bool salesRefs,
        bool saleRefundsRefs,
        bool paymentsRefs,
        bool stockMovementsRefs,
        bool checkoutSessionsRefs,
        bool authSessionsRefs})> {
  $$ShopsTableTableManager(_$EssyPosDatabase db, $ShopsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShopsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShopsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShopsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> address = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String> currencyCode = const Value.absent(),
            Value<String> timezoneId = const Value.absent(),
            Value<int> nextSaleSequence = const Value.absent(),
            Value<int> inactivityLockSeconds = const Value.absent(),
            Value<bool> setupCompleted = const Value.absent(),
            Value<int> createdAtEpochMs = const Value.absent(),
            Value<int> updatedAtEpochMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ShopsCompanion(
            id: id,
            name: name,
            address: address,
            phone: phone,
            currencyCode: currencyCode,
            timezoneId: timezoneId,
            nextSaleSequence: nextSaleSequence,
            inactivityLockSeconds: inactivityLockSeconds,
            setupCompleted: setupCompleted,
            createdAtEpochMs: createdAtEpochMs,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String?> address = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String> currencyCode = const Value.absent(),
            Value<String> timezoneId = const Value.absent(),
            Value<int> nextSaleSequence = const Value.absent(),
            Value<int> inactivityLockSeconds = const Value.absent(),
            Value<bool> setupCompleted = const Value.absent(),
            required int createdAtEpochMs,
            required int updatedAtEpochMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              ShopsCompanion.insert(
            id: id,
            name: name,
            address: address,
            phone: phone,
            currencyCode: currencyCode,
            timezoneId: timezoneId,
            nextSaleSequence: nextSaleSequence,
            inactivityLockSeconds: inactivityLockSeconds,
            setupCompleted: setupCompleted,
            createdAtEpochMs: createdAtEpochMs,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$ShopsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {shopMembersRefs = false,
              devicesRefs = false,
              categoriesRefs = false,
              productsRefs = false,
              customersRefs = false,
              salesRefs = false,
              saleRefundsRefs = false,
              paymentsRefs = false,
              stockMovementsRefs = false,
              checkoutSessionsRefs = false,
              authSessionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (shopMembersRefs) db.shopMembers,
                if (devicesRefs) db.devices,
                if (categoriesRefs) db.categories,
                if (productsRefs) db.products,
                if (customersRefs) db.customers,
                if (salesRefs) db.sales,
                if (saleRefundsRefs) db.saleRefunds,
                if (paymentsRefs) db.payments,
                if (stockMovementsRefs) db.stockMovements,
                if (checkoutSessionsRefs) db.checkoutSessions,
                if (authSessionsRefs) db.authSessions
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (shopMembersRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$ShopsTableReferences._shopMembersRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ShopsTableReferences(db, table, p0)
                                .shopMembersRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.shopId == item.id),
                        typedResults: items),
                  if (devicesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$ShopsTableReferences._devicesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ShopsTableReferences(db, table, p0).devicesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.shopId == item.id),
                        typedResults: items),
                  if (categoriesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$ShopsTableReferences._categoriesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ShopsTableReferences(db, table, p0)
                                .categoriesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.shopId == item.id),
                        typedResults: items),
                  if (productsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$ShopsTableReferences._productsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ShopsTableReferences(db, table, p0).productsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.shopId == item.id),
                        typedResults: items),
                  if (customersRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$ShopsTableReferences._customersRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ShopsTableReferences(db, table, p0).customersRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.shopId == item.id),
                        typedResults: items),
                  if (salesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$ShopsTableReferences._salesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ShopsTableReferences(db, table, p0).salesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.shopId == item.id),
                        typedResults: items),
                  if (saleRefundsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$ShopsTableReferences._saleRefundsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ShopsTableReferences(db, table, p0)
                                .saleRefundsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.shopId == item.id),
                        typedResults: items),
                  if (paymentsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$ShopsTableReferences._paymentsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ShopsTableReferences(db, table, p0).paymentsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.shopId == item.id),
                        typedResults: items),
                  if (stockMovementsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$ShopsTableReferences._stockMovementsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ShopsTableReferences(db, table, p0)
                                .stockMovementsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.shopId == item.id),
                        typedResults: items),
                  if (checkoutSessionsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$ShopsTableReferences
                            ._checkoutSessionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ShopsTableReferences(db, table, p0)
                                .checkoutSessionsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.shopId == item.id),
                        typedResults: items),
                  if (authSessionsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$ShopsTableReferences._authSessionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ShopsTableReferences(db, table, p0)
                                .authSessionsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.shopId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$ShopsTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $ShopsTable,
    ShopRow,
    $$ShopsTableFilterComposer,
    $$ShopsTableOrderingComposer,
    $$ShopsTableAnnotationComposer,
    $$ShopsTableCreateCompanionBuilder,
    $$ShopsTableUpdateCompanionBuilder,
    (ShopRow, $$ShopsTableReferences),
    ShopRow,
    PrefetchHooks Function(
        {bool shopMembersRefs,
        bool devicesRefs,
        bool categoriesRefs,
        bool productsRefs,
        bool customersRefs,
        bool salesRefs,
        bool saleRefundsRefs,
        bool paymentsRefs,
        bool stockMovementsRefs,
        bool checkoutSessionsRefs,
        bool authSessionsRefs})>;
typedef $$UsersTableCreateCompanionBuilder = UsersCompanion Function({
  required String id,
  required String fullName,
  required String phoneOrUsername,
  required String pinHash,
  Value<String?> passwordHash,
  Value<bool> isActive,
  Value<int> failedPinAttempts,
  Value<int?> pinLockedUntilEpochMs,
  Value<int?> pinUpdatedAtEpochMs,
  required int createdAtEpochMs,
  Value<int> rowid,
});
typedef $$UsersTableUpdateCompanionBuilder = UsersCompanion Function({
  Value<String> id,
  Value<String> fullName,
  Value<String> phoneOrUsername,
  Value<String> pinHash,
  Value<String?> passwordHash,
  Value<bool> isActive,
  Value<int> failedPinAttempts,
  Value<int?> pinLockedUntilEpochMs,
  Value<int?> pinUpdatedAtEpochMs,
  Value<int> createdAtEpochMs,
  Value<int> rowid,
});

final class $$UsersTableReferences
    extends BaseReferences<_$EssyPosDatabase, $UsersTable, UserRow> {
  $$UsersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ShopMembersTable, List<ShopMemberRow>>
      _shopMembersRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.shopMembers,
              aliasName:
                  $_aliasNameGenerator(db.users.id, db.shopMembers.userId));

  $$ShopMembersTableProcessedTableManager get shopMembersRefs {
    final manager = $$ShopMembersTableTableManager($_db, $_db.shopMembers)
        .filter((f) => f.userId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_shopMembersRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SalesTable, List<SaleRow>> _salesRefsTable(
          _$EssyPosDatabase db) =>
      MultiTypedResultKey.fromTable(db.sales,
          aliasName: $_aliasNameGenerator(db.users.id, db.sales.cashierId));

  $$SalesTableProcessedTableManager get salesRefs {
    final manager = $$SalesTableTableManager($_db, $_db.sales)
        .filter((f) => f.cashierId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_salesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SaleRefundsTable, List<SaleRefundRow>>
      _saleRefundsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.saleRefunds,
              aliasName:
                  $_aliasNameGenerator(db.users.id, db.saleRefunds.cashierId));

  $$SaleRefundsTableProcessedTableManager get saleRefundsRefs {
    final manager = $$SaleRefundsTableTableManager($_db, $_db.saleRefunds)
        .filter((f) => f.cashierId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_saleRefundsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovementRow>>
      _stockMovementsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.stockMovements,
              aliasName:
                  $_aliasNameGenerator(db.users.id, db.stockMovements.userId));

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager($_db, $_db.stockMovements)
        .filter((f) => f.userId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CheckoutSessionsTable, List<CheckoutSessionRow>>
      _checkoutSessionsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.checkoutSessions,
              aliasName: $_aliasNameGenerator(
                  db.users.id, db.checkoutSessions.cashierId));

  $$CheckoutSessionsTableProcessedTableManager get checkoutSessionsRefs {
    final manager =
        $$CheckoutSessionsTableTableManager($_db, $_db.checkoutSessions)
            .filter((f) => f.cashierId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_checkoutSessionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$AuthSessionsTable, List<AuthSessionRow>>
      _authSessionsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.authSessions,
              aliasName:
                  $_aliasNameGenerator(db.users.id, db.authSessions.userId));

  $$AuthSessionsTableProcessedTableManager get authSessionsRefs {
    final manager = $$AuthSessionsTableTableManager($_db, $_db.authSessions)
        .filter((f) => f.userId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_authSessionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$UsersTableFilterComposer
    extends Composer<_$EssyPosDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fullName => $composableBuilder(
      column: $table.fullName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phoneOrUsername => $composableBuilder(
      column: $table.phoneOrUsername,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pinHash => $composableBuilder(
      column: $table.pinHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get passwordHash => $composableBuilder(
      column: $table.passwordHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get failedPinAttempts => $composableBuilder(
      column: $table.failedPinAttempts,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pinLockedUntilEpochMs => $composableBuilder(
      column: $table.pinLockedUntilEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pinUpdatedAtEpochMs => $composableBuilder(
      column: $table.pinUpdatedAtEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnFilters(column));

  Expression<bool> shopMembersRefs(
      Expression<bool> Function($$ShopMembersTableFilterComposer f) f) {
    final $$ShopMembersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.shopMembers,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopMembersTableFilterComposer(
              $db: $db,
              $table: $db.shopMembers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> salesRefs(
      Expression<bool> Function($$SalesTableFilterComposer f) f) {
    final $$SalesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sales,
        getReferencedColumn: (t) => t.cashierId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SalesTableFilterComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> saleRefundsRefs(
      Expression<bool> Function($$SaleRefundsTableFilterComposer f) f) {
    final $$SaleRefundsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleRefunds,
        getReferencedColumn: (t) => t.cashierId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleRefundsTableFilterComposer(
              $db: $db,
              $table: $db.saleRefunds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> stockMovementsRefs(
      Expression<bool> Function($$StockMovementsTableFilterComposer f) f) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.stockMovements,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StockMovementsTableFilterComposer(
              $db: $db,
              $table: $db.stockMovements,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> checkoutSessionsRefs(
      Expression<bool> Function($$CheckoutSessionsTableFilterComposer f) f) {
    final $$CheckoutSessionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.checkoutSessions,
        getReferencedColumn: (t) => t.cashierId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CheckoutSessionsTableFilterComposer(
              $db: $db,
              $table: $db.checkoutSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> authSessionsRefs(
      Expression<bool> Function($$AuthSessionsTableFilterComposer f) f) {
    final $$AuthSessionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.authSessions,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AuthSessionsTableFilterComposer(
              $db: $db,
              $table: $db.authSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$UsersTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fullName => $composableBuilder(
      column: $table.fullName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phoneOrUsername => $composableBuilder(
      column: $table.phoneOrUsername,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pinHash => $composableBuilder(
      column: $table.pinHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get passwordHash => $composableBuilder(
      column: $table.passwordHash,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get failedPinAttempts => $composableBuilder(
      column: $table.failedPinAttempts,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pinLockedUntilEpochMs => $composableBuilder(
      column: $table.pinLockedUntilEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pinUpdatedAtEpochMs => $composableBuilder(
      column: $table.pinUpdatedAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnOrderings(column));
}

class $$UsersTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get phoneOrUsername => $composableBuilder(
      column: $table.phoneOrUsername, builder: (column) => column);

  GeneratedColumn<String> get pinHash =>
      $composableBuilder(column: $table.pinHash, builder: (column) => column);

  GeneratedColumn<String> get passwordHash => $composableBuilder(
      column: $table.passwordHash, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get failedPinAttempts => $composableBuilder(
      column: $table.failedPinAttempts, builder: (column) => column);

  GeneratedColumn<int> get pinLockedUntilEpochMs => $composableBuilder(
      column: $table.pinLockedUntilEpochMs, builder: (column) => column);

  GeneratedColumn<int> get pinUpdatedAtEpochMs => $composableBuilder(
      column: $table.pinUpdatedAtEpochMs, builder: (column) => column);

  GeneratedColumn<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs, builder: (column) => column);

  Expression<T> shopMembersRefs<T extends Object>(
      Expression<T> Function($$ShopMembersTableAnnotationComposer a) f) {
    final $$ShopMembersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.shopMembers,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopMembersTableAnnotationComposer(
              $db: $db,
              $table: $db.shopMembers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> salesRefs<T extends Object>(
      Expression<T> Function($$SalesTableAnnotationComposer a) f) {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sales,
        getReferencedColumn: (t) => t.cashierId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SalesTableAnnotationComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> saleRefundsRefs<T extends Object>(
      Expression<T> Function($$SaleRefundsTableAnnotationComposer a) f) {
    final $$SaleRefundsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleRefunds,
        getReferencedColumn: (t) => t.cashierId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleRefundsTableAnnotationComposer(
              $db: $db,
              $table: $db.saleRefunds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> stockMovementsRefs<T extends Object>(
      Expression<T> Function($$StockMovementsTableAnnotationComposer a) f) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.stockMovements,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StockMovementsTableAnnotationComposer(
              $db: $db,
              $table: $db.stockMovements,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> checkoutSessionsRefs<T extends Object>(
      Expression<T> Function($$CheckoutSessionsTableAnnotationComposer a) f) {
    final $$CheckoutSessionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.checkoutSessions,
        getReferencedColumn: (t) => t.cashierId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CheckoutSessionsTableAnnotationComposer(
              $db: $db,
              $table: $db.checkoutSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> authSessionsRefs<T extends Object>(
      Expression<T> Function($$AuthSessionsTableAnnotationComposer a) f) {
    final $$AuthSessionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.authSessions,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AuthSessionsTableAnnotationComposer(
              $db: $db,
              $table: $db.authSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$UsersTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $UsersTable,
    UserRow,
    $$UsersTableFilterComposer,
    $$UsersTableOrderingComposer,
    $$UsersTableAnnotationComposer,
    $$UsersTableCreateCompanionBuilder,
    $$UsersTableUpdateCompanionBuilder,
    (UserRow, $$UsersTableReferences),
    UserRow,
    PrefetchHooks Function(
        {bool shopMembersRefs,
        bool salesRefs,
        bool saleRefundsRefs,
        bool stockMovementsRefs,
        bool checkoutSessionsRefs,
        bool authSessionsRefs})> {
  $$UsersTableTableManager(_$EssyPosDatabase db, $UsersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> fullName = const Value.absent(),
            Value<String> phoneOrUsername = const Value.absent(),
            Value<String> pinHash = const Value.absent(),
            Value<String?> passwordHash = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> failedPinAttempts = const Value.absent(),
            Value<int?> pinLockedUntilEpochMs = const Value.absent(),
            Value<int?> pinUpdatedAtEpochMs = const Value.absent(),
            Value<int> createdAtEpochMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UsersCompanion(
            id: id,
            fullName: fullName,
            phoneOrUsername: phoneOrUsername,
            pinHash: pinHash,
            passwordHash: passwordHash,
            isActive: isActive,
            failedPinAttempts: failedPinAttempts,
            pinLockedUntilEpochMs: pinLockedUntilEpochMs,
            pinUpdatedAtEpochMs: pinUpdatedAtEpochMs,
            createdAtEpochMs: createdAtEpochMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String fullName,
            required String phoneOrUsername,
            required String pinHash,
            Value<String?> passwordHash = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> failedPinAttempts = const Value.absent(),
            Value<int?> pinLockedUntilEpochMs = const Value.absent(),
            Value<int?> pinUpdatedAtEpochMs = const Value.absent(),
            required int createdAtEpochMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              UsersCompanion.insert(
            id: id,
            fullName: fullName,
            phoneOrUsername: phoneOrUsername,
            pinHash: pinHash,
            passwordHash: passwordHash,
            isActive: isActive,
            failedPinAttempts: failedPinAttempts,
            pinLockedUntilEpochMs: pinLockedUntilEpochMs,
            pinUpdatedAtEpochMs: pinUpdatedAtEpochMs,
            createdAtEpochMs: createdAtEpochMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$UsersTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {shopMembersRefs = false,
              salesRefs = false,
              saleRefundsRefs = false,
              stockMovementsRefs = false,
              checkoutSessionsRefs = false,
              authSessionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (shopMembersRefs) db.shopMembers,
                if (salesRefs) db.sales,
                if (saleRefundsRefs) db.saleRefunds,
                if (stockMovementsRefs) db.stockMovements,
                if (checkoutSessionsRefs) db.checkoutSessions,
                if (authSessionsRefs) db.authSessions
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (shopMembersRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$UsersTableReferences._shopMembersRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UsersTableReferences(db, table, p0)
                                .shopMembersRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.userId == item.id),
                        typedResults: items),
                  if (salesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$UsersTableReferences._salesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UsersTableReferences(db, table, p0).salesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.cashierId == item.id),
                        typedResults: items),
                  if (saleRefundsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$UsersTableReferences._saleRefundsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UsersTableReferences(db, table, p0)
                                .saleRefundsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.cashierId == item.id),
                        typedResults: items),
                  if (stockMovementsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$UsersTableReferences._stockMovementsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UsersTableReferences(db, table, p0)
                                .stockMovementsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.userId == item.id),
                        typedResults: items),
                  if (checkoutSessionsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$UsersTableReferences
                            ._checkoutSessionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UsersTableReferences(db, table, p0)
                                .checkoutSessionsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.cashierId == item.id),
                        typedResults: items),
                  if (authSessionsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$UsersTableReferences._authSessionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UsersTableReferences(db, table, p0)
                                .authSessionsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.userId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$UsersTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $UsersTable,
    UserRow,
    $$UsersTableFilterComposer,
    $$UsersTableOrderingComposer,
    $$UsersTableAnnotationComposer,
    $$UsersTableCreateCompanionBuilder,
    $$UsersTableUpdateCompanionBuilder,
    (UserRow, $$UsersTableReferences),
    UserRow,
    PrefetchHooks Function(
        {bool shopMembersRefs,
        bool salesRefs,
        bool saleRefundsRefs,
        bool stockMovementsRefs,
        bool checkoutSessionsRefs,
        bool authSessionsRefs})>;
typedef $$ShopMembersTableCreateCompanionBuilder = ShopMembersCompanion
    Function({
  required String id,
  required String shopId,
  required String userId,
  required UserRole role,
  Value<bool> isActive,
  Value<int> failedPinAttempts,
  Value<int?> pinLockedUntilEpochMs,
  Value<int?> pinUpdatedAtEpochMs,
  required int createdAtEpochMs,
  Value<int> rowid,
});
typedef $$ShopMembersTableUpdateCompanionBuilder = ShopMembersCompanion
    Function({
  Value<String> id,
  Value<String> shopId,
  Value<String> userId,
  Value<UserRole> role,
  Value<bool> isActive,
  Value<int> failedPinAttempts,
  Value<int?> pinLockedUntilEpochMs,
  Value<int?> pinUpdatedAtEpochMs,
  Value<int> createdAtEpochMs,
  Value<int> rowid,
});

final class $$ShopMembersTableReferences extends BaseReferences<
    _$EssyPosDatabase, $ShopMembersTable, ShopMemberRow> {
  $$ShopMembersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShopsTable _shopIdTable(_$EssyPosDatabase db) => db.shops
      .createAlias($_aliasNameGenerator(db.shopMembers.shopId, db.shops.id));

  $$ShopsTableProcessedTableManager get shopId {
    final manager = $$ShopsTableTableManager($_db, $_db.shops)
        .filter((f) => f.id($_item.shopId));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $UsersTable _userIdTable(_$EssyPosDatabase db) => db.users
      .createAlias($_aliasNameGenerator(db.shopMembers.userId, db.users.id));

  $$UsersTableProcessedTableManager get userId {
    final manager = $$UsersTableTableManager($_db, $_db.users)
        .filter((f) => f.id($_item.userId));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ShopMembersTableFilterComposer
    extends Composer<_$EssyPosDatabase, $ShopMembersTable> {
  $$ShopMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<UserRole, UserRole, String> get role =>
      $composableBuilder(
          column: $table.role,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get failedPinAttempts => $composableBuilder(
      column: $table.failedPinAttempts,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pinLockedUntilEpochMs => $composableBuilder(
      column: $table.pinLockedUntilEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pinUpdatedAtEpochMs => $composableBuilder(
      column: $table.pinUpdatedAtEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnFilters(column));

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableFilterComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableFilterComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ShopMembersTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $ShopMembersTable> {
  $$ShopMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get failedPinAttempts => $composableBuilder(
      column: $table.failedPinAttempts,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pinLockedUntilEpochMs => $composableBuilder(
      column: $table.pinLockedUntilEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pinUpdatedAtEpochMs => $composableBuilder(
      column: $table.pinUpdatedAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableOrderingComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableOrderingComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ShopMembersTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $ShopMembersTable> {
  $$ShopMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<UserRole, String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get failedPinAttempts => $composableBuilder(
      column: $table.failedPinAttempts, builder: (column) => column);

  GeneratedColumn<int> get pinLockedUntilEpochMs => $composableBuilder(
      column: $table.pinLockedUntilEpochMs, builder: (column) => column);

  GeneratedColumn<int> get pinUpdatedAtEpochMs => $composableBuilder(
      column: $table.pinUpdatedAtEpochMs, builder: (column) => column);

  GeneratedColumn<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs, builder: (column) => column);

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableAnnotationComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableAnnotationComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ShopMembersTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $ShopMembersTable,
    ShopMemberRow,
    $$ShopMembersTableFilterComposer,
    $$ShopMembersTableOrderingComposer,
    $$ShopMembersTableAnnotationComposer,
    $$ShopMembersTableCreateCompanionBuilder,
    $$ShopMembersTableUpdateCompanionBuilder,
    (ShopMemberRow, $$ShopMembersTableReferences),
    ShopMemberRow,
    PrefetchHooks Function({bool shopId, bool userId})> {
  $$ShopMembersTableTableManager(_$EssyPosDatabase db, $ShopMembersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShopMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShopMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShopMembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> shopId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<UserRole> role = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> failedPinAttempts = const Value.absent(),
            Value<int?> pinLockedUntilEpochMs = const Value.absent(),
            Value<int?> pinUpdatedAtEpochMs = const Value.absent(),
            Value<int> createdAtEpochMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ShopMembersCompanion(
            id: id,
            shopId: shopId,
            userId: userId,
            role: role,
            isActive: isActive,
            failedPinAttempts: failedPinAttempts,
            pinLockedUntilEpochMs: pinLockedUntilEpochMs,
            pinUpdatedAtEpochMs: pinUpdatedAtEpochMs,
            createdAtEpochMs: createdAtEpochMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String shopId,
            required String userId,
            required UserRole role,
            Value<bool> isActive = const Value.absent(),
            Value<int> failedPinAttempts = const Value.absent(),
            Value<int?> pinLockedUntilEpochMs = const Value.absent(),
            Value<int?> pinUpdatedAtEpochMs = const Value.absent(),
            required int createdAtEpochMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              ShopMembersCompanion.insert(
            id: id,
            shopId: shopId,
            userId: userId,
            role: role,
            isActive: isActive,
            failedPinAttempts: failedPinAttempts,
            pinLockedUntilEpochMs: pinLockedUntilEpochMs,
            pinUpdatedAtEpochMs: pinUpdatedAtEpochMs,
            createdAtEpochMs: createdAtEpochMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$ShopMembersTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({shopId = false, userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (shopId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.shopId,
                    referencedTable:
                        $$ShopMembersTableReferences._shopIdTable(db),
                    referencedColumn:
                        $$ShopMembersTableReferences._shopIdTable(db).id,
                  ) as T;
                }
                if (userId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.userId,
                    referencedTable:
                        $$ShopMembersTableReferences._userIdTable(db),
                    referencedColumn:
                        $$ShopMembersTableReferences._userIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ShopMembersTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $ShopMembersTable,
    ShopMemberRow,
    $$ShopMembersTableFilterComposer,
    $$ShopMembersTableOrderingComposer,
    $$ShopMembersTableAnnotationComposer,
    $$ShopMembersTableCreateCompanionBuilder,
    $$ShopMembersTableUpdateCompanionBuilder,
    (ShopMemberRow, $$ShopMembersTableReferences),
    ShopMemberRow,
    PrefetchHooks Function({bool shopId, bool userId})>;
typedef $$DevicesTableCreateCompanionBuilder = DevicesCompanion Function({
  required String id,
  required String shopId,
  required String deviceName,
  required String deviceCode,
  Value<int?> lastSyncedAtEpochMs,
  required int registeredAtEpochMs,
  Value<int> rowid,
});
typedef $$DevicesTableUpdateCompanionBuilder = DevicesCompanion Function({
  Value<String> id,
  Value<String> shopId,
  Value<String> deviceName,
  Value<String> deviceCode,
  Value<int?> lastSyncedAtEpochMs,
  Value<int> registeredAtEpochMs,
  Value<int> rowid,
});

final class $$DevicesTableReferences
    extends BaseReferences<_$EssyPosDatabase, $DevicesTable, DeviceRow> {
  $$DevicesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShopsTable _shopIdTable(_$EssyPosDatabase db) => db.shops
      .createAlias($_aliasNameGenerator(db.devices.shopId, db.shops.id));

  $$ShopsTableProcessedTableManager get shopId {
    final manager = $$ShopsTableTableManager($_db, $_db.shops)
        .filter((f) => f.id($_item.shopId));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$SalesTable, List<SaleRow>> _salesRefsTable(
          _$EssyPosDatabase db) =>
      MultiTypedResultKey.fromTable(db.sales,
          aliasName: $_aliasNameGenerator(db.devices.id, db.sales.deviceId));

  $$SalesTableProcessedTableManager get salesRefs {
    final manager = $$SalesTableTableManager($_db, $_db.sales)
        .filter((f) => f.deviceId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_salesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SaleRefundsTable, List<SaleRefundRow>>
      _saleRefundsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.saleRefunds,
              aliasName:
                  $_aliasNameGenerator(db.devices.id, db.saleRefunds.deviceId));

  $$SaleRefundsTableProcessedTableManager get saleRefundsRefs {
    final manager = $$SaleRefundsTableTableManager($_db, $_db.saleRefunds)
        .filter((f) => f.deviceId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_saleRefundsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovementRow>>
      _stockMovementsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.stockMovements,
              aliasName: $_aliasNameGenerator(
                  db.devices.id, db.stockMovements.deviceId));

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager($_db, $_db.stockMovements)
        .filter((f) => f.deviceId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CheckoutSessionsTable, List<CheckoutSessionRow>>
      _checkoutSessionsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.checkoutSessions,
              aliasName: $_aliasNameGenerator(
                  db.devices.id, db.checkoutSessions.deviceId));

  $$CheckoutSessionsTableProcessedTableManager get checkoutSessionsRefs {
    final manager =
        $$CheckoutSessionsTableTableManager($_db, $_db.checkoutSessions)
            .filter((f) => f.deviceId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_checkoutSessionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$AuthSessionsTable, List<AuthSessionRow>>
      _authSessionsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.authSessions,
              aliasName: $_aliasNameGenerator(
                  db.devices.id, db.authSessions.deviceId));

  $$AuthSessionsTableProcessedTableManager get authSessionsRefs {
    final manager = $$AuthSessionsTableTableManager($_db, $_db.authSessions)
        .filter((f) => f.deviceId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_authSessionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$DevicesTableFilterComposer
    extends Composer<_$EssyPosDatabase, $DevicesTable> {
  $$DevicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceName => $composableBuilder(
      column: $table.deviceName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceCode => $composableBuilder(
      column: $table.deviceCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastSyncedAtEpochMs => $composableBuilder(
      column: $table.lastSyncedAtEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get registeredAtEpochMs => $composableBuilder(
      column: $table.registeredAtEpochMs,
      builder: (column) => ColumnFilters(column));

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableFilterComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> salesRefs(
      Expression<bool> Function($$SalesTableFilterComposer f) f) {
    final $$SalesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sales,
        getReferencedColumn: (t) => t.deviceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SalesTableFilterComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> saleRefundsRefs(
      Expression<bool> Function($$SaleRefundsTableFilterComposer f) f) {
    final $$SaleRefundsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleRefunds,
        getReferencedColumn: (t) => t.deviceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleRefundsTableFilterComposer(
              $db: $db,
              $table: $db.saleRefunds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> stockMovementsRefs(
      Expression<bool> Function($$StockMovementsTableFilterComposer f) f) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.stockMovements,
        getReferencedColumn: (t) => t.deviceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StockMovementsTableFilterComposer(
              $db: $db,
              $table: $db.stockMovements,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> checkoutSessionsRefs(
      Expression<bool> Function($$CheckoutSessionsTableFilterComposer f) f) {
    final $$CheckoutSessionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.checkoutSessions,
        getReferencedColumn: (t) => t.deviceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CheckoutSessionsTableFilterComposer(
              $db: $db,
              $table: $db.checkoutSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> authSessionsRefs(
      Expression<bool> Function($$AuthSessionsTableFilterComposer f) f) {
    final $$AuthSessionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.authSessions,
        getReferencedColumn: (t) => t.deviceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AuthSessionsTableFilterComposer(
              $db: $db,
              $table: $db.authSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$DevicesTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $DevicesTable> {
  $$DevicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceName => $composableBuilder(
      column: $table.deviceName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceCode => $composableBuilder(
      column: $table.deviceCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastSyncedAtEpochMs => $composableBuilder(
      column: $table.lastSyncedAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get registeredAtEpochMs => $composableBuilder(
      column: $table.registeredAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableOrderingComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DevicesTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $DevicesTable> {
  $$DevicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deviceName => $composableBuilder(
      column: $table.deviceName, builder: (column) => column);

  GeneratedColumn<String> get deviceCode => $composableBuilder(
      column: $table.deviceCode, builder: (column) => column);

  GeneratedColumn<int> get lastSyncedAtEpochMs => $composableBuilder(
      column: $table.lastSyncedAtEpochMs, builder: (column) => column);

  GeneratedColumn<int> get registeredAtEpochMs => $composableBuilder(
      column: $table.registeredAtEpochMs, builder: (column) => column);

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableAnnotationComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> salesRefs<T extends Object>(
      Expression<T> Function($$SalesTableAnnotationComposer a) f) {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sales,
        getReferencedColumn: (t) => t.deviceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SalesTableAnnotationComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> saleRefundsRefs<T extends Object>(
      Expression<T> Function($$SaleRefundsTableAnnotationComposer a) f) {
    final $$SaleRefundsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleRefunds,
        getReferencedColumn: (t) => t.deviceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleRefundsTableAnnotationComposer(
              $db: $db,
              $table: $db.saleRefunds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> stockMovementsRefs<T extends Object>(
      Expression<T> Function($$StockMovementsTableAnnotationComposer a) f) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.stockMovements,
        getReferencedColumn: (t) => t.deviceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StockMovementsTableAnnotationComposer(
              $db: $db,
              $table: $db.stockMovements,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> checkoutSessionsRefs<T extends Object>(
      Expression<T> Function($$CheckoutSessionsTableAnnotationComposer a) f) {
    final $$CheckoutSessionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.checkoutSessions,
        getReferencedColumn: (t) => t.deviceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CheckoutSessionsTableAnnotationComposer(
              $db: $db,
              $table: $db.checkoutSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> authSessionsRefs<T extends Object>(
      Expression<T> Function($$AuthSessionsTableAnnotationComposer a) f) {
    final $$AuthSessionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.authSessions,
        getReferencedColumn: (t) => t.deviceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AuthSessionsTableAnnotationComposer(
              $db: $db,
              $table: $db.authSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$DevicesTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $DevicesTable,
    DeviceRow,
    $$DevicesTableFilterComposer,
    $$DevicesTableOrderingComposer,
    $$DevicesTableAnnotationComposer,
    $$DevicesTableCreateCompanionBuilder,
    $$DevicesTableUpdateCompanionBuilder,
    (DeviceRow, $$DevicesTableReferences),
    DeviceRow,
    PrefetchHooks Function(
        {bool shopId,
        bool salesRefs,
        bool saleRefundsRefs,
        bool stockMovementsRefs,
        bool checkoutSessionsRefs,
        bool authSessionsRefs})> {
  $$DevicesTableTableManager(_$EssyPosDatabase db, $DevicesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DevicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DevicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DevicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> shopId = const Value.absent(),
            Value<String> deviceName = const Value.absent(),
            Value<String> deviceCode = const Value.absent(),
            Value<int?> lastSyncedAtEpochMs = const Value.absent(),
            Value<int> registeredAtEpochMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DevicesCompanion(
            id: id,
            shopId: shopId,
            deviceName: deviceName,
            deviceCode: deviceCode,
            lastSyncedAtEpochMs: lastSyncedAtEpochMs,
            registeredAtEpochMs: registeredAtEpochMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String shopId,
            required String deviceName,
            required String deviceCode,
            Value<int?> lastSyncedAtEpochMs = const Value.absent(),
            required int registeredAtEpochMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              DevicesCompanion.insert(
            id: id,
            shopId: shopId,
            deviceName: deviceName,
            deviceCode: deviceCode,
            lastSyncedAtEpochMs: lastSyncedAtEpochMs,
            registeredAtEpochMs: registeredAtEpochMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$DevicesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {shopId = false,
              salesRefs = false,
              saleRefundsRefs = false,
              stockMovementsRefs = false,
              checkoutSessionsRefs = false,
              authSessionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (salesRefs) db.sales,
                if (saleRefundsRefs) db.saleRefunds,
                if (stockMovementsRefs) db.stockMovements,
                if (checkoutSessionsRefs) db.checkoutSessions,
                if (authSessionsRefs) db.authSessions
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (shopId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.shopId,
                    referencedTable: $$DevicesTableReferences._shopIdTable(db),
                    referencedColumn:
                        $$DevicesTableReferences._shopIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (salesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$DevicesTableReferences._salesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$DevicesTableReferences(db, table, p0).salesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.deviceId == item.id),
                        typedResults: items),
                  if (saleRefundsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$DevicesTableReferences._saleRefundsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$DevicesTableReferences(db, table, p0)
                                .saleRefundsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.deviceId == item.id),
                        typedResults: items),
                  if (stockMovementsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$DevicesTableReferences
                            ._stockMovementsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$DevicesTableReferences(db, table, p0)
                                .stockMovementsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.deviceId == item.id),
                        typedResults: items),
                  if (checkoutSessionsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$DevicesTableReferences
                            ._checkoutSessionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$DevicesTableReferences(db, table, p0)
                                .checkoutSessionsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.deviceId == item.id),
                        typedResults: items),
                  if (authSessionsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$DevicesTableReferences._authSessionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$DevicesTableReferences(db, table, p0)
                                .authSessionsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.deviceId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$DevicesTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $DevicesTable,
    DeviceRow,
    $$DevicesTableFilterComposer,
    $$DevicesTableOrderingComposer,
    $$DevicesTableAnnotationComposer,
    $$DevicesTableCreateCompanionBuilder,
    $$DevicesTableUpdateCompanionBuilder,
    (DeviceRow, $$DevicesTableReferences),
    DeviceRow,
    PrefetchHooks Function(
        {bool shopId,
        bool salesRefs,
        bool saleRefundsRefs,
        bool stockMovementsRefs,
        bool checkoutSessionsRefs,
        bool authSessionsRefs})>;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  required String id,
  required String shopId,
  required String name,
  Value<int> sortOrder,
  Value<bool> isActive,
  Value<int> failedPinAttempts,
  Value<int?> pinLockedUntilEpochMs,
  Value<int?> pinUpdatedAtEpochMs,
  required int createdAtEpochMs,
  required int updatedAtEpochMs,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> shopId,
  Value<String> name,
  Value<int> sortOrder,
  Value<bool> isActive,
  Value<int> failedPinAttempts,
  Value<int?> pinLockedUntilEpochMs,
  Value<int?> pinUpdatedAtEpochMs,
  Value<int> createdAtEpochMs,
  Value<int> updatedAtEpochMs,
  Value<int> rowid,
});

final class $$CategoriesTableReferences
    extends BaseReferences<_$EssyPosDatabase, $CategoriesTable, CategoryRow> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShopsTable _shopIdTable(_$EssyPosDatabase db) => db.shops
      .createAlias($_aliasNameGenerator(db.categories.shopId, db.shops.id));

  $$ShopsTableProcessedTableManager get shopId {
    final manager = $$ShopsTableTableManager($_db, $_db.shops)
        .filter((f) => f.id($_item.shopId));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$ProductsTable, List<ProductRow>>
      _productsRefsTable(_$EssyPosDatabase db) => MultiTypedResultKey.fromTable(
          db.products,
          aliasName:
              $_aliasNameGenerator(db.categories.id, db.products.categoryId));

  $$ProductsTableProcessedTableManager get productsRefs {
    final manager = $$ProductsTableTableManager($_db, $_db.products)
        .filter((f) => f.categoryId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_productsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$EssyPosDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get failedPinAttempts => $composableBuilder(
      column: $table.failedPinAttempts,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pinLockedUntilEpochMs => $composableBuilder(
      column: $table.pinLockedUntilEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pinUpdatedAtEpochMs => $composableBuilder(
      column: $table.pinUpdatedAtEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnFilters(column));

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableFilterComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> productsRefs(
      Expression<bool> Function($$ProductsTableFilterComposer f) f) {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.products,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductsTableFilterComposer(
              $db: $db,
              $table: $db.products,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get failedPinAttempts => $composableBuilder(
      column: $table.failedPinAttempts,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pinLockedUntilEpochMs => $composableBuilder(
      column: $table.pinLockedUntilEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pinUpdatedAtEpochMs => $composableBuilder(
      column: $table.pinUpdatedAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableOrderingComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get failedPinAttempts => $composableBuilder(
      column: $table.failedPinAttempts, builder: (column) => column);

  GeneratedColumn<int> get pinLockedUntilEpochMs => $composableBuilder(
      column: $table.pinLockedUntilEpochMs, builder: (column) => column);

  GeneratedColumn<int> get pinUpdatedAtEpochMs => $composableBuilder(
      column: $table.pinUpdatedAtEpochMs, builder: (column) => column);

  GeneratedColumn<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs, builder: (column) => column);

  GeneratedColumn<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs, builder: (column) => column);

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableAnnotationComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> productsRefs<T extends Object>(
      Expression<T> Function($$ProductsTableAnnotationComposer a) f) {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.products,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductsTableAnnotationComposer(
              $db: $db,
              $table: $db.products,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CategoriesTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $CategoriesTable,
    CategoryRow,
    $$CategoriesTableFilterComposer,
    $$CategoriesTableOrderingComposer,
    $$CategoriesTableAnnotationComposer,
    $$CategoriesTableCreateCompanionBuilder,
    $$CategoriesTableUpdateCompanionBuilder,
    (CategoryRow, $$CategoriesTableReferences),
    CategoryRow,
    PrefetchHooks Function({bool shopId, bool productsRefs})> {
  $$CategoriesTableTableManager(_$EssyPosDatabase db, $CategoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> shopId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> failedPinAttempts = const Value.absent(),
            Value<int?> pinLockedUntilEpochMs = const Value.absent(),
            Value<int?> pinUpdatedAtEpochMs = const Value.absent(),
            Value<int> createdAtEpochMs = const Value.absent(),
            Value<int> updatedAtEpochMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoriesCompanion(
            id: id,
            shopId: shopId,
            name: name,
            sortOrder: sortOrder,
            isActive: isActive,
            failedPinAttempts: failedPinAttempts,
            pinLockedUntilEpochMs: pinLockedUntilEpochMs,
            pinUpdatedAtEpochMs: pinUpdatedAtEpochMs,
            createdAtEpochMs: createdAtEpochMs,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String shopId,
            required String name,
            Value<int> sortOrder = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> failedPinAttempts = const Value.absent(),
            Value<int?> pinLockedUntilEpochMs = const Value.absent(),
            Value<int?> pinUpdatedAtEpochMs = const Value.absent(),
            required int createdAtEpochMs,
            required int updatedAtEpochMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoriesCompanion.insert(
            id: id,
            shopId: shopId,
            name: name,
            sortOrder: sortOrder,
            isActive: isActive,
            failedPinAttempts: failedPinAttempts,
            pinLockedUntilEpochMs: pinLockedUntilEpochMs,
            pinUpdatedAtEpochMs: pinUpdatedAtEpochMs,
            createdAtEpochMs: createdAtEpochMs,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$CategoriesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({shopId = false, productsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (productsRefs) db.products],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (shopId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.shopId,
                    referencedTable:
                        $$CategoriesTableReferences._shopIdTable(db),
                    referencedColumn:
                        $$CategoriesTableReferences._shopIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (productsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$CategoriesTableReferences._productsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CategoriesTableReferences(db, table, p0)
                                .productsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.categoryId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$CategoriesTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $CategoriesTable,
    CategoryRow,
    $$CategoriesTableFilterComposer,
    $$CategoriesTableOrderingComposer,
    $$CategoriesTableAnnotationComposer,
    $$CategoriesTableCreateCompanionBuilder,
    $$CategoriesTableUpdateCompanionBuilder,
    (CategoryRow, $$CategoriesTableReferences),
    CategoryRow,
    PrefetchHooks Function({bool shopId, bool productsRefs})>;
typedef $$ProductsTableCreateCompanionBuilder = ProductsCompanion Function({
  required String id,
  required String shopId,
  Value<String?> categoryId,
  required String name,
  required String nameSearchKey,
  Value<String?> sku,
  Value<String?> barcode,
  Value<String?> imageUrl,
  required int sellingPriceCents,
  Value<int?> costPriceCents,
  required int currentStockMilli,
  required int minStockMilli,
  Value<UnitType> unitType,
  Value<int> salesCount,
  Value<int?> lastSoldAtEpochMs,
  Value<bool> isActive,
  Value<int> failedPinAttempts,
  Value<int?> pinLockedUntilEpochMs,
  Value<int?> pinUpdatedAtEpochMs,
  required int createdAtEpochMs,
  required int updatedAtEpochMs,
  Value<int> rowid,
});
typedef $$ProductsTableUpdateCompanionBuilder = ProductsCompanion Function({
  Value<String> id,
  Value<String> shopId,
  Value<String?> categoryId,
  Value<String> name,
  Value<String> nameSearchKey,
  Value<String?> sku,
  Value<String?> barcode,
  Value<String?> imageUrl,
  Value<int> sellingPriceCents,
  Value<int?> costPriceCents,
  Value<int> currentStockMilli,
  Value<int> minStockMilli,
  Value<UnitType> unitType,
  Value<int> salesCount,
  Value<int?> lastSoldAtEpochMs,
  Value<bool> isActive,
  Value<int> failedPinAttempts,
  Value<int?> pinLockedUntilEpochMs,
  Value<int?> pinUpdatedAtEpochMs,
  Value<int> createdAtEpochMs,
  Value<int> updatedAtEpochMs,
  Value<int> rowid,
});

final class $$ProductsTableReferences
    extends BaseReferences<_$EssyPosDatabase, $ProductsTable, ProductRow> {
  $$ProductsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShopsTable _shopIdTable(_$EssyPosDatabase db) => db.shops
      .createAlias($_aliasNameGenerator(db.products.shopId, db.shops.id));

  $$ShopsTableProcessedTableManager get shopId {
    final manager = $$ShopsTableTableManager($_db, $_db.shops)
        .filter((f) => f.id($_item.shopId));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CategoriesTable _categoryIdTable(_$EssyPosDatabase db) =>
      db.categories.createAlias(
          $_aliasNameGenerator(db.products.categoryId, db.categories.id));

  $$CategoriesTableProcessedTableManager? get categoryId {
    if ($_item.categoryId == null) return null;
    final manager = $$CategoriesTableTableManager($_db, $_db.categories)
        .filter((f) => f.id($_item.categoryId!));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$SaleItemsTable, List<SaleItemRow>>
      _saleItemsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.saleItems,
              aliasName:
                  $_aliasNameGenerator(db.products.id, db.saleItems.productId));

  $$SaleItemsTableProcessedTableManager get saleItemsRefs {
    final manager = $$SaleItemsTableTableManager($_db, $_db.saleItems)
        .filter((f) => f.productId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_saleItemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SaleRefundItemsTable, List<SaleRefundItemRow>>
      _saleRefundItemsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.saleRefundItems,
              aliasName: $_aliasNameGenerator(
                  db.products.id, db.saleRefundItems.productId));

  $$SaleRefundItemsTableProcessedTableManager get saleRefundItemsRefs {
    final manager =
        $$SaleRefundItemsTableTableManager($_db, $_db.saleRefundItems)
            .filter((f) => f.productId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_saleRefundItemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovementRow>>
      _stockMovementsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.stockMovements,
              aliasName: $_aliasNameGenerator(
                  db.products.id, db.stockMovements.productId));

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager($_db, $_db.stockMovements)
        .filter((f) => f.productId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CartDraftItemsTable, List<CartDraftItemRow>>
      _cartDraftItemsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.cartDraftItems,
              aliasName: $_aliasNameGenerator(
                  db.products.id, db.cartDraftItems.productId));

  $$CartDraftItemsTableProcessedTableManager get cartDraftItemsRefs {
    final manager = $$CartDraftItemsTableTableManager($_db, $_db.cartDraftItems)
        .filter((f) => f.productId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_cartDraftItemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ProductsTableFilterComposer
    extends Composer<_$EssyPosDatabase, $ProductsTable> {
  $$ProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameSearchKey => $composableBuilder(
      column: $table.nameSearchKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sku => $composableBuilder(
      column: $table.sku, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get barcode => $composableBuilder(
      column: $table.barcode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get imageUrl => $composableBuilder(
      column: $table.imageUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sellingPriceCents => $composableBuilder(
      column: $table.sellingPriceCents,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get costPriceCents => $composableBuilder(
      column: $table.costPriceCents,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get currentStockMilli => $composableBuilder(
      column: $table.currentStockMilli,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get minStockMilli => $composableBuilder(
      column: $table.minStockMilli, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<UnitType, UnitType, String> get unitType =>
      $composableBuilder(
          column: $table.unitType,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get salesCount => $composableBuilder(
      column: $table.salesCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastSoldAtEpochMs => $composableBuilder(
      column: $table.lastSoldAtEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get failedPinAttempts => $composableBuilder(
      column: $table.failedPinAttempts,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pinLockedUntilEpochMs => $composableBuilder(
      column: $table.pinLockedUntilEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pinUpdatedAtEpochMs => $composableBuilder(
      column: $table.pinUpdatedAtEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnFilters(column));

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableFilterComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableFilterComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> saleItemsRefs(
      Expression<bool> Function($$SaleItemsTableFilterComposer f) f) {
    final $$SaleItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleItems,
        getReferencedColumn: (t) => t.productId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleItemsTableFilterComposer(
              $db: $db,
              $table: $db.saleItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> saleRefundItemsRefs(
      Expression<bool> Function($$SaleRefundItemsTableFilterComposer f) f) {
    final $$SaleRefundItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleRefundItems,
        getReferencedColumn: (t) => t.productId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleRefundItemsTableFilterComposer(
              $db: $db,
              $table: $db.saleRefundItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> stockMovementsRefs(
      Expression<bool> Function($$StockMovementsTableFilterComposer f) f) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.stockMovements,
        getReferencedColumn: (t) => t.productId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StockMovementsTableFilterComposer(
              $db: $db,
              $table: $db.stockMovements,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> cartDraftItemsRefs(
      Expression<bool> Function($$CartDraftItemsTableFilterComposer f) f) {
    final $$CartDraftItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.cartDraftItems,
        getReferencedColumn: (t) => t.productId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CartDraftItemsTableFilterComposer(
              $db: $db,
              $table: $db.cartDraftItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ProductsTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $ProductsTable> {
  $$ProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameSearchKey => $composableBuilder(
      column: $table.nameSearchKey,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sku => $composableBuilder(
      column: $table.sku, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get barcode => $composableBuilder(
      column: $table.barcode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get imageUrl => $composableBuilder(
      column: $table.imageUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sellingPriceCents => $composableBuilder(
      column: $table.sellingPriceCents,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get costPriceCents => $composableBuilder(
      column: $table.costPriceCents,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get currentStockMilli => $composableBuilder(
      column: $table.currentStockMilli,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get minStockMilli => $composableBuilder(
      column: $table.minStockMilli,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unitType => $composableBuilder(
      column: $table.unitType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get salesCount => $composableBuilder(
      column: $table.salesCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastSoldAtEpochMs => $composableBuilder(
      column: $table.lastSoldAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get failedPinAttempts => $composableBuilder(
      column: $table.failedPinAttempts,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pinLockedUntilEpochMs => $composableBuilder(
      column: $table.pinLockedUntilEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pinUpdatedAtEpochMs => $composableBuilder(
      column: $table.pinUpdatedAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableOrderingComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableOrderingComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nameSearchKey => $composableBuilder(
      column: $table.nameSearchKey, builder: (column) => column);

  GeneratedColumn<String> get sku =>
      $composableBuilder(column: $table.sku, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<int> get sellingPriceCents => $composableBuilder(
      column: $table.sellingPriceCents, builder: (column) => column);

  GeneratedColumn<int> get costPriceCents => $composableBuilder(
      column: $table.costPriceCents, builder: (column) => column);

  GeneratedColumn<int> get currentStockMilli => $composableBuilder(
      column: $table.currentStockMilli, builder: (column) => column);

  GeneratedColumn<int> get minStockMilli => $composableBuilder(
      column: $table.minStockMilli, builder: (column) => column);

  GeneratedColumnWithTypeConverter<UnitType, String> get unitType =>
      $composableBuilder(column: $table.unitType, builder: (column) => column);

  GeneratedColumn<int> get salesCount => $composableBuilder(
      column: $table.salesCount, builder: (column) => column);

  GeneratedColumn<int> get lastSoldAtEpochMs => $composableBuilder(
      column: $table.lastSoldAtEpochMs, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get failedPinAttempts => $composableBuilder(
      column: $table.failedPinAttempts, builder: (column) => column);

  GeneratedColumn<int> get pinLockedUntilEpochMs => $composableBuilder(
      column: $table.pinLockedUntilEpochMs, builder: (column) => column);

  GeneratedColumn<int> get pinUpdatedAtEpochMs => $composableBuilder(
      column: $table.pinUpdatedAtEpochMs, builder: (column) => column);

  GeneratedColumn<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs, builder: (column) => column);

  GeneratedColumn<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs, builder: (column) => column);

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableAnnotationComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> saleItemsRefs<T extends Object>(
      Expression<T> Function($$SaleItemsTableAnnotationComposer a) f) {
    final $$SaleItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleItems,
        getReferencedColumn: (t) => t.productId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.saleItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> saleRefundItemsRefs<T extends Object>(
      Expression<T> Function($$SaleRefundItemsTableAnnotationComposer a) f) {
    final $$SaleRefundItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleRefundItems,
        getReferencedColumn: (t) => t.productId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleRefundItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.saleRefundItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> stockMovementsRefs<T extends Object>(
      Expression<T> Function($$StockMovementsTableAnnotationComposer a) f) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.stockMovements,
        getReferencedColumn: (t) => t.productId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StockMovementsTableAnnotationComposer(
              $db: $db,
              $table: $db.stockMovements,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> cartDraftItemsRefs<T extends Object>(
      Expression<T> Function($$CartDraftItemsTableAnnotationComposer a) f) {
    final $$CartDraftItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.cartDraftItems,
        getReferencedColumn: (t) => t.productId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CartDraftItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.cartDraftItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ProductsTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $ProductsTable,
    ProductRow,
    $$ProductsTableFilterComposer,
    $$ProductsTableOrderingComposer,
    $$ProductsTableAnnotationComposer,
    $$ProductsTableCreateCompanionBuilder,
    $$ProductsTableUpdateCompanionBuilder,
    (ProductRow, $$ProductsTableReferences),
    ProductRow,
    PrefetchHooks Function(
        {bool shopId,
        bool categoryId,
        bool saleItemsRefs,
        bool saleRefundItemsRefs,
        bool stockMovementsRefs,
        bool cartDraftItemsRefs})> {
  $$ProductsTableTableManager(_$EssyPosDatabase db, $ProductsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> shopId = const Value.absent(),
            Value<String?> categoryId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> nameSearchKey = const Value.absent(),
            Value<String?> sku = const Value.absent(),
            Value<String?> barcode = const Value.absent(),
            Value<String?> imageUrl = const Value.absent(),
            Value<int> sellingPriceCents = const Value.absent(),
            Value<int?> costPriceCents = const Value.absent(),
            Value<int> currentStockMilli = const Value.absent(),
            Value<int> minStockMilli = const Value.absent(),
            Value<UnitType> unitType = const Value.absent(),
            Value<int> salesCount = const Value.absent(),
            Value<int?> lastSoldAtEpochMs = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> failedPinAttempts = const Value.absent(),
            Value<int?> pinLockedUntilEpochMs = const Value.absent(),
            Value<int?> pinUpdatedAtEpochMs = const Value.absent(),
            Value<int> createdAtEpochMs = const Value.absent(),
            Value<int> updatedAtEpochMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProductsCompanion(
            id: id,
            shopId: shopId,
            categoryId: categoryId,
            name: name,
            nameSearchKey: nameSearchKey,
            sku: sku,
            barcode: barcode,
            imageUrl: imageUrl,
            sellingPriceCents: sellingPriceCents,
            costPriceCents: costPriceCents,
            currentStockMilli: currentStockMilli,
            minStockMilli: minStockMilli,
            unitType: unitType,
            salesCount: salesCount,
            lastSoldAtEpochMs: lastSoldAtEpochMs,
            isActive: isActive,
            failedPinAttempts: failedPinAttempts,
            pinLockedUntilEpochMs: pinLockedUntilEpochMs,
            pinUpdatedAtEpochMs: pinUpdatedAtEpochMs,
            createdAtEpochMs: createdAtEpochMs,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String shopId,
            Value<String?> categoryId = const Value.absent(),
            required String name,
            required String nameSearchKey,
            Value<String?> sku = const Value.absent(),
            Value<String?> barcode = const Value.absent(),
            Value<String?> imageUrl = const Value.absent(),
            required int sellingPriceCents,
            Value<int?> costPriceCents = const Value.absent(),
            required int currentStockMilli,
            required int minStockMilli,
            Value<UnitType> unitType = const Value.absent(),
            Value<int> salesCount = const Value.absent(),
            Value<int?> lastSoldAtEpochMs = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> failedPinAttempts = const Value.absent(),
            Value<int?> pinLockedUntilEpochMs = const Value.absent(),
            Value<int?> pinUpdatedAtEpochMs = const Value.absent(),
            required int createdAtEpochMs,
            required int updatedAtEpochMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              ProductsCompanion.insert(
            id: id,
            shopId: shopId,
            categoryId: categoryId,
            name: name,
            nameSearchKey: nameSearchKey,
            sku: sku,
            barcode: barcode,
            imageUrl: imageUrl,
            sellingPriceCents: sellingPriceCents,
            costPriceCents: costPriceCents,
            currentStockMilli: currentStockMilli,
            minStockMilli: minStockMilli,
            unitType: unitType,
            salesCount: salesCount,
            lastSoldAtEpochMs: lastSoldAtEpochMs,
            isActive: isActive,
            failedPinAttempts: failedPinAttempts,
            pinLockedUntilEpochMs: pinLockedUntilEpochMs,
            pinUpdatedAtEpochMs: pinUpdatedAtEpochMs,
            createdAtEpochMs: createdAtEpochMs,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$ProductsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {shopId = false,
              categoryId = false,
              saleItemsRefs = false,
              saleRefundItemsRefs = false,
              stockMovementsRefs = false,
              cartDraftItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (saleItemsRefs) db.saleItems,
                if (saleRefundItemsRefs) db.saleRefundItems,
                if (stockMovementsRefs) db.stockMovements,
                if (cartDraftItemsRefs) db.cartDraftItems
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (shopId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.shopId,
                    referencedTable: $$ProductsTableReferences._shopIdTable(db),
                    referencedColumn:
                        $$ProductsTableReferences._shopIdTable(db).id,
                  ) as T;
                }
                if (categoryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.categoryId,
                    referencedTable:
                        $$ProductsTableReferences._categoryIdTable(db),
                    referencedColumn:
                        $$ProductsTableReferences._categoryIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (saleItemsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$ProductsTableReferences._saleItemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ProductsTableReferences(db, table, p0)
                                .saleItemsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.productId == item.id),
                        typedResults: items),
                  if (saleRefundItemsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$ProductsTableReferences
                            ._saleRefundItemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ProductsTableReferences(db, table, p0)
                                .saleRefundItemsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.productId == item.id),
                        typedResults: items),
                  if (stockMovementsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$ProductsTableReferences
                            ._stockMovementsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ProductsTableReferences(db, table, p0)
                                .stockMovementsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.productId == item.id),
                        typedResults: items),
                  if (cartDraftItemsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$ProductsTableReferences
                            ._cartDraftItemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ProductsTableReferences(db, table, p0)
                                .cartDraftItemsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.productId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$ProductsTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $ProductsTable,
    ProductRow,
    $$ProductsTableFilterComposer,
    $$ProductsTableOrderingComposer,
    $$ProductsTableAnnotationComposer,
    $$ProductsTableCreateCompanionBuilder,
    $$ProductsTableUpdateCompanionBuilder,
    (ProductRow, $$ProductsTableReferences),
    ProductRow,
    PrefetchHooks Function(
        {bool shopId,
        bool categoryId,
        bool saleItemsRefs,
        bool saleRefundItemsRefs,
        bool stockMovementsRefs,
        bool cartDraftItemsRefs})>;
typedef $$CustomersTableCreateCompanionBuilder = CustomersCompanion Function({
  required String id,
  required String shopId,
  required String name,
  Value<String?> phone,
  Value<String?> notes,
  Value<bool> isActive,
  Value<int> failedPinAttempts,
  Value<int?> pinLockedUntilEpochMs,
  Value<int?> pinUpdatedAtEpochMs,
  required int createdAtEpochMs,
  required int updatedAtEpochMs,
  Value<int> rowid,
});
typedef $$CustomersTableUpdateCompanionBuilder = CustomersCompanion Function({
  Value<String> id,
  Value<String> shopId,
  Value<String> name,
  Value<String?> phone,
  Value<String?> notes,
  Value<bool> isActive,
  Value<int> failedPinAttempts,
  Value<int?> pinLockedUntilEpochMs,
  Value<int?> pinUpdatedAtEpochMs,
  Value<int> createdAtEpochMs,
  Value<int> updatedAtEpochMs,
  Value<int> rowid,
});

final class $$CustomersTableReferences
    extends BaseReferences<_$EssyPosDatabase, $CustomersTable, CustomerRow> {
  $$CustomersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShopsTable _shopIdTable(_$EssyPosDatabase db) => db.shops
      .createAlias($_aliasNameGenerator(db.customers.shopId, db.shops.id));

  $$ShopsTableProcessedTableManager get shopId {
    final manager = $$ShopsTableTableManager($_db, $_db.shops)
        .filter((f) => f.id($_item.shopId));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$SalesTable, List<SaleRow>> _salesRefsTable(
          _$EssyPosDatabase db) =>
      MultiTypedResultKey.fromTable(db.sales,
          aliasName:
              $_aliasNameGenerator(db.customers.id, db.sales.customerId));

  $$SalesTableProcessedTableManager get salesRefs {
    final manager = $$SalesTableTableManager($_db, $_db.sales)
        .filter((f) => f.customerId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_salesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CustomersTableFilterComposer
    extends Composer<_$EssyPosDatabase, $CustomersTable> {
  $$CustomersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get failedPinAttempts => $composableBuilder(
      column: $table.failedPinAttempts,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pinLockedUntilEpochMs => $composableBuilder(
      column: $table.pinLockedUntilEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pinUpdatedAtEpochMs => $composableBuilder(
      column: $table.pinUpdatedAtEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnFilters(column));

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableFilterComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> salesRefs(
      Expression<bool> Function($$SalesTableFilterComposer f) f) {
    final $$SalesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sales,
        getReferencedColumn: (t) => t.customerId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SalesTableFilterComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CustomersTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $CustomersTable> {
  $$CustomersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get failedPinAttempts => $composableBuilder(
      column: $table.failedPinAttempts,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pinLockedUntilEpochMs => $composableBuilder(
      column: $table.pinLockedUntilEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pinUpdatedAtEpochMs => $composableBuilder(
      column: $table.pinUpdatedAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableOrderingComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CustomersTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $CustomersTable> {
  $$CustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get failedPinAttempts => $composableBuilder(
      column: $table.failedPinAttempts, builder: (column) => column);

  GeneratedColumn<int> get pinLockedUntilEpochMs => $composableBuilder(
      column: $table.pinLockedUntilEpochMs, builder: (column) => column);

  GeneratedColumn<int> get pinUpdatedAtEpochMs => $composableBuilder(
      column: $table.pinUpdatedAtEpochMs, builder: (column) => column);

  GeneratedColumn<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs, builder: (column) => column);

  GeneratedColumn<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs, builder: (column) => column);

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableAnnotationComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> salesRefs<T extends Object>(
      Expression<T> Function($$SalesTableAnnotationComposer a) f) {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sales,
        getReferencedColumn: (t) => t.customerId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SalesTableAnnotationComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CustomersTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $CustomersTable,
    CustomerRow,
    $$CustomersTableFilterComposer,
    $$CustomersTableOrderingComposer,
    $$CustomersTableAnnotationComposer,
    $$CustomersTableCreateCompanionBuilder,
    $$CustomersTableUpdateCompanionBuilder,
    (CustomerRow, $$CustomersTableReferences),
    CustomerRow,
    PrefetchHooks Function({bool shopId, bool salesRefs})> {
  $$CustomersTableTableManager(_$EssyPosDatabase db, $CustomersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> shopId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> failedPinAttempts = const Value.absent(),
            Value<int?> pinLockedUntilEpochMs = const Value.absent(),
            Value<int?> pinUpdatedAtEpochMs = const Value.absent(),
            Value<int> createdAtEpochMs = const Value.absent(),
            Value<int> updatedAtEpochMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CustomersCompanion(
            id: id,
            shopId: shopId,
            name: name,
            phone: phone,
            notes: notes,
            isActive: isActive,
            failedPinAttempts: failedPinAttempts,
            pinLockedUntilEpochMs: pinLockedUntilEpochMs,
            pinUpdatedAtEpochMs: pinUpdatedAtEpochMs,
            createdAtEpochMs: createdAtEpochMs,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String shopId,
            required String name,
            Value<String?> phone = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> failedPinAttempts = const Value.absent(),
            Value<int?> pinLockedUntilEpochMs = const Value.absent(),
            Value<int?> pinUpdatedAtEpochMs = const Value.absent(),
            required int createdAtEpochMs,
            required int updatedAtEpochMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              CustomersCompanion.insert(
            id: id,
            shopId: shopId,
            name: name,
            phone: phone,
            notes: notes,
            isActive: isActive,
            failedPinAttempts: failedPinAttempts,
            pinLockedUntilEpochMs: pinLockedUntilEpochMs,
            pinUpdatedAtEpochMs: pinUpdatedAtEpochMs,
            createdAtEpochMs: createdAtEpochMs,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$CustomersTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({shopId = false, salesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (salesRefs) db.sales],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (shopId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.shopId,
                    referencedTable:
                        $$CustomersTableReferences._shopIdTable(db),
                    referencedColumn:
                        $$CustomersTableReferences._shopIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (salesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$CustomersTableReferences._salesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CustomersTableReferences(db, table, p0).salesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.customerId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$CustomersTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $CustomersTable,
    CustomerRow,
    $$CustomersTableFilterComposer,
    $$CustomersTableOrderingComposer,
    $$CustomersTableAnnotationComposer,
    $$CustomersTableCreateCompanionBuilder,
    $$CustomersTableUpdateCompanionBuilder,
    (CustomerRow, $$CustomersTableReferences),
    CustomerRow,
    PrefetchHooks Function({bool shopId, bool salesRefs})>;
typedef $$SalesTableCreateCompanionBuilder = SalesCompanion Function({
  required String id,
  required String shopId,
  required String deviceId,
  required String cashierId,
  Value<String?> customerId,
  required String saleNumber,
  required String clientTransactionId,
  Value<SaleStatus> status,
  required int subtotalCents,
  required int discountCents,
  required int totalCents,
  required int amountPaidCents,
  required int changeGivenCents,
  Value<PaymentMethod> paymentMethod,
  Value<SyncStatus> syncStatus,
  Value<String?> reversalOfSaleId,
  required int createdAtEpochMs,
  Value<int> rowid,
});
typedef $$SalesTableUpdateCompanionBuilder = SalesCompanion Function({
  Value<String> id,
  Value<String> shopId,
  Value<String> deviceId,
  Value<String> cashierId,
  Value<String?> customerId,
  Value<String> saleNumber,
  Value<String> clientTransactionId,
  Value<SaleStatus> status,
  Value<int> subtotalCents,
  Value<int> discountCents,
  Value<int> totalCents,
  Value<int> amountPaidCents,
  Value<int> changeGivenCents,
  Value<PaymentMethod> paymentMethod,
  Value<SyncStatus> syncStatus,
  Value<String?> reversalOfSaleId,
  Value<int> createdAtEpochMs,
  Value<int> rowid,
});

final class $$SalesTableReferences
    extends BaseReferences<_$EssyPosDatabase, $SalesTable, SaleRow> {
  $$SalesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShopsTable _shopIdTable(_$EssyPosDatabase db) =>
      db.shops.createAlias($_aliasNameGenerator(db.sales.shopId, db.shops.id));

  $$ShopsTableProcessedTableManager get shopId {
    final manager = $$ShopsTableTableManager($_db, $_db.shops)
        .filter((f) => f.id($_item.shopId));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $DevicesTable _deviceIdTable(_$EssyPosDatabase db) => db.devices
      .createAlias($_aliasNameGenerator(db.sales.deviceId, db.devices.id));

  $$DevicesTableProcessedTableManager get deviceId {
    final manager = $$DevicesTableTableManager($_db, $_db.devices)
        .filter((f) => f.id($_item.deviceId));
    final item = $_typedResult.readTableOrNull(_deviceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $UsersTable _cashierIdTable(_$EssyPosDatabase db) => db.users
      .createAlias($_aliasNameGenerator(db.sales.cashierId, db.users.id));

  $$UsersTableProcessedTableManager get cashierId {
    final manager = $$UsersTableTableManager($_db, $_db.users)
        .filter((f) => f.id($_item.cashierId));
    final item = $_typedResult.readTableOrNull(_cashierIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CustomersTable _customerIdTable(_$EssyPosDatabase db) => db.customers
      .createAlias($_aliasNameGenerator(db.sales.customerId, db.customers.id));

  $$CustomersTableProcessedTableManager? get customerId {
    if ($_item.customerId == null) return null;
    final manager = $$CustomersTableTableManager($_db, $_db.customers)
        .filter((f) => f.id($_item.customerId!));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$SaleItemsTable, List<SaleItemRow>>
      _saleItemsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.saleItems,
              aliasName:
                  $_aliasNameGenerator(db.sales.id, db.saleItems.saleId));

  $$SaleItemsTableProcessedTableManager get saleItemsRefs {
    final manager = $$SaleItemsTableTableManager($_db, $_db.saleItems)
        .filter((f) => f.saleId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_saleItemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SaleRefundsTable, List<SaleRefundRow>>
      _saleRefundsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.saleRefunds,
              aliasName: $_aliasNameGenerator(
                  db.sales.id, db.saleRefunds.originalSaleId));

  $$SaleRefundsTableProcessedTableManager get saleRefundsRefs {
    final manager = $$SaleRefundsTableTableManager($_db, $_db.saleRefunds)
        .filter((f) => f.originalSaleId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_saleRefundsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$PaymentsTable, List<PaymentRow>>
      _paymentsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.payments,
              aliasName: $_aliasNameGenerator(db.sales.id, db.payments.saleId));

  $$PaymentsTableProcessedTableManager get paymentsRefs {
    final manager = $$PaymentsTableTableManager($_db, $_db.payments)
        .filter((f) => f.saleId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_paymentsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$SalesTableFilterComposer
    extends Composer<_$EssyPosDatabase, $SalesTable> {
  $$SalesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get saleNumber => $composableBuilder(
      column: $table.saleNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clientTransactionId => $composableBuilder(
      column: $table.clientTransactionId,
      builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SaleStatus, SaleStatus, String> get status =>
      $composableBuilder(
          column: $table.status,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get subtotalCents => $composableBuilder(
      column: $table.subtotalCents, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get discountCents => $composableBuilder(
      column: $table.discountCents, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalCents => $composableBuilder(
      column: $table.totalCents, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountPaidCents => $composableBuilder(
      column: $table.amountPaidCents,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get changeGivenCents => $composableBuilder(
      column: $table.changeGivenCents,
      builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<PaymentMethod, PaymentMethod, String>
      get paymentMethod => $composableBuilder(
          column: $table.paymentMethod,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<SyncStatus, SyncStatus, String>
      get syncStatus => $composableBuilder(
          column: $table.syncStatus,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get reversalOfSaleId => $composableBuilder(
      column: $table.reversalOfSaleId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnFilters(column));

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableFilterComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$DevicesTableFilterComposer get deviceId {
    final $$DevicesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.deviceId,
        referencedTable: $db.devices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DevicesTableFilterComposer(
              $db: $db,
              $table: $db.devices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableFilterComposer get cashierId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.cashierId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableFilterComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CustomersTableFilterComposer get customerId {
    final $$CustomersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.customerId,
        referencedTable: $db.customers,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CustomersTableFilterComposer(
              $db: $db,
              $table: $db.customers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> saleItemsRefs(
      Expression<bool> Function($$SaleItemsTableFilterComposer f) f) {
    final $$SaleItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleItems,
        getReferencedColumn: (t) => t.saleId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleItemsTableFilterComposer(
              $db: $db,
              $table: $db.saleItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> saleRefundsRefs(
      Expression<bool> Function($$SaleRefundsTableFilterComposer f) f) {
    final $$SaleRefundsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleRefunds,
        getReferencedColumn: (t) => t.originalSaleId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleRefundsTableFilterComposer(
              $db: $db,
              $table: $db.saleRefunds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> paymentsRefs(
      Expression<bool> Function($$PaymentsTableFilterComposer f) f) {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.payments,
        getReferencedColumn: (t) => t.saleId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PaymentsTableFilterComposer(
              $db: $db,
              $table: $db.payments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SalesTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $SalesTable> {
  $$SalesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get saleNumber => $composableBuilder(
      column: $table.saleNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clientTransactionId => $composableBuilder(
      column: $table.clientTransactionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get subtotalCents => $composableBuilder(
      column: $table.subtotalCents,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get discountCents => $composableBuilder(
      column: $table.discountCents,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalCents => $composableBuilder(
      column: $table.totalCents, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountPaidCents => $composableBuilder(
      column: $table.amountPaidCents,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get changeGivenCents => $composableBuilder(
      column: $table.changeGivenCents,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
      column: $table.paymentMethod,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reversalOfSaleId => $composableBuilder(
      column: $table.reversalOfSaleId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableOrderingComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$DevicesTableOrderingComposer get deviceId {
    final $$DevicesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.deviceId,
        referencedTable: $db.devices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DevicesTableOrderingComposer(
              $db: $db,
              $table: $db.devices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableOrderingComposer get cashierId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.cashierId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableOrderingComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CustomersTableOrderingComposer get customerId {
    final $$CustomersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.customerId,
        referencedTable: $db.customers,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CustomersTableOrderingComposer(
              $db: $db,
              $table: $db.customers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SalesTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $SalesTable> {
  $$SalesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get saleNumber => $composableBuilder(
      column: $table.saleNumber, builder: (column) => column);

  GeneratedColumn<String> get clientTransactionId => $composableBuilder(
      column: $table.clientTransactionId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SaleStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get subtotalCents => $composableBuilder(
      column: $table.subtotalCents, builder: (column) => column);

  GeneratedColumn<int> get discountCents => $composableBuilder(
      column: $table.discountCents, builder: (column) => column);

  GeneratedColumn<int> get totalCents => $composableBuilder(
      column: $table.totalCents, builder: (column) => column);

  GeneratedColumn<int> get amountPaidCents => $composableBuilder(
      column: $table.amountPaidCents, builder: (column) => column);

  GeneratedColumn<int> get changeGivenCents => $composableBuilder(
      column: $table.changeGivenCents, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PaymentMethod, String> get paymentMethod =>
      $composableBuilder(
          column: $table.paymentMethod, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncStatus, String> get syncStatus =>
      $composableBuilder(
          column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<String> get reversalOfSaleId => $composableBuilder(
      column: $table.reversalOfSaleId, builder: (column) => column);

  GeneratedColumn<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs, builder: (column) => column);

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableAnnotationComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$DevicesTableAnnotationComposer get deviceId {
    final $$DevicesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.deviceId,
        referencedTable: $db.devices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DevicesTableAnnotationComposer(
              $db: $db,
              $table: $db.devices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableAnnotationComposer get cashierId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.cashierId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableAnnotationComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CustomersTableAnnotationComposer get customerId {
    final $$CustomersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.customerId,
        referencedTable: $db.customers,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CustomersTableAnnotationComposer(
              $db: $db,
              $table: $db.customers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> saleItemsRefs<T extends Object>(
      Expression<T> Function($$SaleItemsTableAnnotationComposer a) f) {
    final $$SaleItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleItems,
        getReferencedColumn: (t) => t.saleId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.saleItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> saleRefundsRefs<T extends Object>(
      Expression<T> Function($$SaleRefundsTableAnnotationComposer a) f) {
    final $$SaleRefundsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleRefunds,
        getReferencedColumn: (t) => t.originalSaleId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleRefundsTableAnnotationComposer(
              $db: $db,
              $table: $db.saleRefunds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> paymentsRefs<T extends Object>(
      Expression<T> Function($$PaymentsTableAnnotationComposer a) f) {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.payments,
        getReferencedColumn: (t) => t.saleId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PaymentsTableAnnotationComposer(
              $db: $db,
              $table: $db.payments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SalesTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $SalesTable,
    SaleRow,
    $$SalesTableFilterComposer,
    $$SalesTableOrderingComposer,
    $$SalesTableAnnotationComposer,
    $$SalesTableCreateCompanionBuilder,
    $$SalesTableUpdateCompanionBuilder,
    (SaleRow, $$SalesTableReferences),
    SaleRow,
    PrefetchHooks Function(
        {bool shopId,
        bool deviceId,
        bool cashierId,
        bool customerId,
        bool saleItemsRefs,
        bool saleRefundsRefs,
        bool paymentsRefs})> {
  $$SalesTableTableManager(_$EssyPosDatabase db, $SalesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SalesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SalesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SalesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> shopId = const Value.absent(),
            Value<String> deviceId = const Value.absent(),
            Value<String> cashierId = const Value.absent(),
            Value<String?> customerId = const Value.absent(),
            Value<String> saleNumber = const Value.absent(),
            Value<String> clientTransactionId = const Value.absent(),
            Value<SaleStatus> status = const Value.absent(),
            Value<int> subtotalCents = const Value.absent(),
            Value<int> discountCents = const Value.absent(),
            Value<int> totalCents = const Value.absent(),
            Value<int> amountPaidCents = const Value.absent(),
            Value<int> changeGivenCents = const Value.absent(),
            Value<PaymentMethod> paymentMethod = const Value.absent(),
            Value<SyncStatus> syncStatus = const Value.absent(),
            Value<String?> reversalOfSaleId = const Value.absent(),
            Value<int> createdAtEpochMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SalesCompanion(
            id: id,
            shopId: shopId,
            deviceId: deviceId,
            cashierId: cashierId,
            customerId: customerId,
            saleNumber: saleNumber,
            clientTransactionId: clientTransactionId,
            status: status,
            subtotalCents: subtotalCents,
            discountCents: discountCents,
            totalCents: totalCents,
            amountPaidCents: amountPaidCents,
            changeGivenCents: changeGivenCents,
            paymentMethod: paymentMethod,
            syncStatus: syncStatus,
            reversalOfSaleId: reversalOfSaleId,
            createdAtEpochMs: createdAtEpochMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String shopId,
            required String deviceId,
            required String cashierId,
            Value<String?> customerId = const Value.absent(),
            required String saleNumber,
            required String clientTransactionId,
            Value<SaleStatus> status = const Value.absent(),
            required int subtotalCents,
            required int discountCents,
            required int totalCents,
            required int amountPaidCents,
            required int changeGivenCents,
            Value<PaymentMethod> paymentMethod = const Value.absent(),
            Value<SyncStatus> syncStatus = const Value.absent(),
            Value<String?> reversalOfSaleId = const Value.absent(),
            required int createdAtEpochMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              SalesCompanion.insert(
            id: id,
            shopId: shopId,
            deviceId: deviceId,
            cashierId: cashierId,
            customerId: customerId,
            saleNumber: saleNumber,
            clientTransactionId: clientTransactionId,
            status: status,
            subtotalCents: subtotalCents,
            discountCents: discountCents,
            totalCents: totalCents,
            amountPaidCents: amountPaidCents,
            changeGivenCents: changeGivenCents,
            paymentMethod: paymentMethod,
            syncStatus: syncStatus,
            reversalOfSaleId: reversalOfSaleId,
            createdAtEpochMs: createdAtEpochMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$SalesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {shopId = false,
              deviceId = false,
              cashierId = false,
              customerId = false,
              saleItemsRefs = false,
              saleRefundsRefs = false,
              paymentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (saleItemsRefs) db.saleItems,
                if (saleRefundsRefs) db.saleRefunds,
                if (paymentsRefs) db.payments
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (shopId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.shopId,
                    referencedTable: $$SalesTableReferences._shopIdTable(db),
                    referencedColumn:
                        $$SalesTableReferences._shopIdTable(db).id,
                  ) as T;
                }
                if (deviceId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.deviceId,
                    referencedTable: $$SalesTableReferences._deviceIdTable(db),
                    referencedColumn:
                        $$SalesTableReferences._deviceIdTable(db).id,
                  ) as T;
                }
                if (cashierId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.cashierId,
                    referencedTable: $$SalesTableReferences._cashierIdTable(db),
                    referencedColumn:
                        $$SalesTableReferences._cashierIdTable(db).id,
                  ) as T;
                }
                if (customerId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.customerId,
                    referencedTable:
                        $$SalesTableReferences._customerIdTable(db),
                    referencedColumn:
                        $$SalesTableReferences._customerIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (saleItemsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$SalesTableReferences._saleItemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SalesTableReferences(db, table, p0).saleItemsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.saleId == item.id),
                        typedResults: items),
                  if (saleRefundsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$SalesTableReferences._saleRefundsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SalesTableReferences(db, table, p0)
                                .saleRefundsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.originalSaleId == item.id),
                        typedResults: items),
                  if (paymentsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$SalesTableReferences._paymentsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SalesTableReferences(db, table, p0).paymentsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.saleId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$SalesTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $SalesTable,
    SaleRow,
    $$SalesTableFilterComposer,
    $$SalesTableOrderingComposer,
    $$SalesTableAnnotationComposer,
    $$SalesTableCreateCompanionBuilder,
    $$SalesTableUpdateCompanionBuilder,
    (SaleRow, $$SalesTableReferences),
    SaleRow,
    PrefetchHooks Function(
        {bool shopId,
        bool deviceId,
        bool cashierId,
        bool customerId,
        bool saleItemsRefs,
        bool saleRefundsRefs,
        bool paymentsRefs})>;
typedef $$SaleItemsTableCreateCompanionBuilder = SaleItemsCompanion Function({
  required String id,
  required String saleId,
  required String productId,
  required String productNameSnapshot,
  required UnitType unitTypeSnapshot,
  required int unitPriceCentsSnapshot,
  Value<int?> unitCostCentsSnapshot,
  required int quantityMilli,
  Value<int> lineDiscountCents,
  required int lineTotalCents,
  Value<int> rowid,
});
typedef $$SaleItemsTableUpdateCompanionBuilder = SaleItemsCompanion Function({
  Value<String> id,
  Value<String> saleId,
  Value<String> productId,
  Value<String> productNameSnapshot,
  Value<UnitType> unitTypeSnapshot,
  Value<int> unitPriceCentsSnapshot,
  Value<int?> unitCostCentsSnapshot,
  Value<int> quantityMilli,
  Value<int> lineDiscountCents,
  Value<int> lineTotalCents,
  Value<int> rowid,
});

final class $$SaleItemsTableReferences
    extends BaseReferences<_$EssyPosDatabase, $SaleItemsTable, SaleItemRow> {
  $$SaleItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SalesTable _saleIdTable(_$EssyPosDatabase db) => db.sales
      .createAlias($_aliasNameGenerator(db.saleItems.saleId, db.sales.id));

  $$SalesTableProcessedTableManager get saleId {
    final manager = $$SalesTableTableManager($_db, $_db.sales)
        .filter((f) => f.id($_item.saleId));
    final item = $_typedResult.readTableOrNull(_saleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ProductsTable _productIdTable(_$EssyPosDatabase db) =>
      db.products.createAlias(
          $_aliasNameGenerator(db.saleItems.productId, db.products.id));

  $$ProductsTableProcessedTableManager get productId {
    final manager = $$ProductsTableTableManager($_db, $_db.products)
        .filter((f) => f.id($_item.productId));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$SaleRefundItemsTable, List<SaleRefundItemRow>>
      _saleRefundItemsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.saleRefundItems,
              aliasName: $_aliasNameGenerator(
                  db.saleItems.id, db.saleRefundItems.originalSaleItemId));

  $$SaleRefundItemsTableProcessedTableManager get saleRefundItemsRefs {
    final manager =
        $$SaleRefundItemsTableTableManager($_db, $_db.saleRefundItems)
            .filter((f) => f.originalSaleItemId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_saleRefundItemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$SaleItemsTableFilterComposer
    extends Composer<_$EssyPosDatabase, $SaleItemsTable> {
  $$SaleItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get productNameSnapshot => $composableBuilder(
      column: $table.productNameSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<UnitType, UnitType, String>
      get unitTypeSnapshot => $composableBuilder(
          column: $table.unitTypeSnapshot,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get unitPriceCentsSnapshot => $composableBuilder(
      column: $table.unitPriceCentsSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get unitCostCentsSnapshot => $composableBuilder(
      column: $table.unitCostCentsSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quantityMilli => $composableBuilder(
      column: $table.quantityMilli, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lineDiscountCents => $composableBuilder(
      column: $table.lineDiscountCents,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lineTotalCents => $composableBuilder(
      column: $table.lineTotalCents,
      builder: (column) => ColumnFilters(column));

  $$SalesTableFilterComposer get saleId {
    final $$SalesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.saleId,
        referencedTable: $db.sales,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SalesTableFilterComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productId,
        referencedTable: $db.products,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductsTableFilterComposer(
              $db: $db,
              $table: $db.products,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> saleRefundItemsRefs(
      Expression<bool> Function($$SaleRefundItemsTableFilterComposer f) f) {
    final $$SaleRefundItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleRefundItems,
        getReferencedColumn: (t) => t.originalSaleItemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleRefundItemsTableFilterComposer(
              $db: $db,
              $table: $db.saleRefundItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SaleItemsTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $SaleItemsTable> {
  $$SaleItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get productNameSnapshot => $composableBuilder(
      column: $table.productNameSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unitTypeSnapshot => $composableBuilder(
      column: $table.unitTypeSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get unitPriceCentsSnapshot => $composableBuilder(
      column: $table.unitPriceCentsSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get unitCostCentsSnapshot => $composableBuilder(
      column: $table.unitCostCentsSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quantityMilli => $composableBuilder(
      column: $table.quantityMilli,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lineDiscountCents => $composableBuilder(
      column: $table.lineDiscountCents,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lineTotalCents => $composableBuilder(
      column: $table.lineTotalCents,
      builder: (column) => ColumnOrderings(column));

  $$SalesTableOrderingComposer get saleId {
    final $$SalesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.saleId,
        referencedTable: $db.sales,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SalesTableOrderingComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productId,
        referencedTable: $db.products,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductsTableOrderingComposer(
              $db: $db,
              $table: $db.products,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SaleItemsTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $SaleItemsTable> {
  $$SaleItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get productNameSnapshot => $composableBuilder(
      column: $table.productNameSnapshot, builder: (column) => column);

  GeneratedColumnWithTypeConverter<UnitType, String> get unitTypeSnapshot =>
      $composableBuilder(
          column: $table.unitTypeSnapshot, builder: (column) => column);

  GeneratedColumn<int> get unitPriceCentsSnapshot => $composableBuilder(
      column: $table.unitPriceCentsSnapshot, builder: (column) => column);

  GeneratedColumn<int> get unitCostCentsSnapshot => $composableBuilder(
      column: $table.unitCostCentsSnapshot, builder: (column) => column);

  GeneratedColumn<int> get quantityMilli => $composableBuilder(
      column: $table.quantityMilli, builder: (column) => column);

  GeneratedColumn<int> get lineDiscountCents => $composableBuilder(
      column: $table.lineDiscountCents, builder: (column) => column);

  GeneratedColumn<int> get lineTotalCents => $composableBuilder(
      column: $table.lineTotalCents, builder: (column) => column);

  $$SalesTableAnnotationComposer get saleId {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.saleId,
        referencedTable: $db.sales,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SalesTableAnnotationComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productId,
        referencedTable: $db.products,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductsTableAnnotationComposer(
              $db: $db,
              $table: $db.products,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> saleRefundItemsRefs<T extends Object>(
      Expression<T> Function($$SaleRefundItemsTableAnnotationComposer a) f) {
    final $$SaleRefundItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleRefundItems,
        getReferencedColumn: (t) => t.originalSaleItemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleRefundItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.saleRefundItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SaleItemsTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $SaleItemsTable,
    SaleItemRow,
    $$SaleItemsTableFilterComposer,
    $$SaleItemsTableOrderingComposer,
    $$SaleItemsTableAnnotationComposer,
    $$SaleItemsTableCreateCompanionBuilder,
    $$SaleItemsTableUpdateCompanionBuilder,
    (SaleItemRow, $$SaleItemsTableReferences),
    SaleItemRow,
    PrefetchHooks Function(
        {bool saleId, bool productId, bool saleRefundItemsRefs})> {
  $$SaleItemsTableTableManager(_$EssyPosDatabase db, $SaleItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SaleItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SaleItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SaleItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> saleId = const Value.absent(),
            Value<String> productId = const Value.absent(),
            Value<String> productNameSnapshot = const Value.absent(),
            Value<UnitType> unitTypeSnapshot = const Value.absent(),
            Value<int> unitPriceCentsSnapshot = const Value.absent(),
            Value<int?> unitCostCentsSnapshot = const Value.absent(),
            Value<int> quantityMilli = const Value.absent(),
            Value<int> lineDiscountCents = const Value.absent(),
            Value<int> lineTotalCents = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SaleItemsCompanion(
            id: id,
            saleId: saleId,
            productId: productId,
            productNameSnapshot: productNameSnapshot,
            unitTypeSnapshot: unitTypeSnapshot,
            unitPriceCentsSnapshot: unitPriceCentsSnapshot,
            unitCostCentsSnapshot: unitCostCentsSnapshot,
            quantityMilli: quantityMilli,
            lineDiscountCents: lineDiscountCents,
            lineTotalCents: lineTotalCents,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String saleId,
            required String productId,
            required String productNameSnapshot,
            required UnitType unitTypeSnapshot,
            required int unitPriceCentsSnapshot,
            Value<int?> unitCostCentsSnapshot = const Value.absent(),
            required int quantityMilli,
            Value<int> lineDiscountCents = const Value.absent(),
            required int lineTotalCents,
            Value<int> rowid = const Value.absent(),
          }) =>
              SaleItemsCompanion.insert(
            id: id,
            saleId: saleId,
            productId: productId,
            productNameSnapshot: productNameSnapshot,
            unitTypeSnapshot: unitTypeSnapshot,
            unitPriceCentsSnapshot: unitPriceCentsSnapshot,
            unitCostCentsSnapshot: unitCostCentsSnapshot,
            quantityMilli: quantityMilli,
            lineDiscountCents: lineDiscountCents,
            lineTotalCents: lineTotalCents,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SaleItemsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {saleId = false,
              productId = false,
              saleRefundItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (saleRefundItemsRefs) db.saleRefundItems
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (saleId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.saleId,
                    referencedTable:
                        $$SaleItemsTableReferences._saleIdTable(db),
                    referencedColumn:
                        $$SaleItemsTableReferences._saleIdTable(db).id,
                  ) as T;
                }
                if (productId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.productId,
                    referencedTable:
                        $$SaleItemsTableReferences._productIdTable(db),
                    referencedColumn:
                        $$SaleItemsTableReferences._productIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (saleRefundItemsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$SaleItemsTableReferences
                            ._saleRefundItemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SaleItemsTableReferences(db, table, p0)
                                .saleRefundItemsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.originalSaleItemId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$SaleItemsTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $SaleItemsTable,
    SaleItemRow,
    $$SaleItemsTableFilterComposer,
    $$SaleItemsTableOrderingComposer,
    $$SaleItemsTableAnnotationComposer,
    $$SaleItemsTableCreateCompanionBuilder,
    $$SaleItemsTableUpdateCompanionBuilder,
    (SaleItemRow, $$SaleItemsTableReferences),
    SaleItemRow,
    PrefetchHooks Function(
        {bool saleId, bool productId, bool saleRefundItemsRefs})>;
typedef $$SaleRefundsTableCreateCompanionBuilder = SaleRefundsCompanion
    Function({
  required String id,
  required String shopId,
  required String originalSaleId,
  required String deviceId,
  required String cashierId,
  required String refundNumber,
  required String reason,
  required int totalRefundCents,
  Value<bool> returnToStock,
  Value<SyncStatus> syncStatus,
  required int createdAtEpochMs,
  Value<int> rowid,
});
typedef $$SaleRefundsTableUpdateCompanionBuilder = SaleRefundsCompanion
    Function({
  Value<String> id,
  Value<String> shopId,
  Value<String> originalSaleId,
  Value<String> deviceId,
  Value<String> cashierId,
  Value<String> refundNumber,
  Value<String> reason,
  Value<int> totalRefundCents,
  Value<bool> returnToStock,
  Value<SyncStatus> syncStatus,
  Value<int> createdAtEpochMs,
  Value<int> rowid,
});

final class $$SaleRefundsTableReferences extends BaseReferences<
    _$EssyPosDatabase, $SaleRefundsTable, SaleRefundRow> {
  $$SaleRefundsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShopsTable _shopIdTable(_$EssyPosDatabase db) => db.shops
      .createAlias($_aliasNameGenerator(db.saleRefunds.shopId, db.shops.id));

  $$ShopsTableProcessedTableManager get shopId {
    final manager = $$ShopsTableTableManager($_db, $_db.shops)
        .filter((f) => f.id($_item.shopId));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $SalesTable _originalSaleIdTable(_$EssyPosDatabase db) =>
      db.sales.createAlias(
          $_aliasNameGenerator(db.saleRefunds.originalSaleId, db.sales.id));

  $$SalesTableProcessedTableManager get originalSaleId {
    final manager = $$SalesTableTableManager($_db, $_db.sales)
        .filter((f) => f.id($_item.originalSaleId));
    final item = $_typedResult.readTableOrNull(_originalSaleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $DevicesTable _deviceIdTable(_$EssyPosDatabase db) =>
      db.devices.createAlias(
          $_aliasNameGenerator(db.saleRefunds.deviceId, db.devices.id));

  $$DevicesTableProcessedTableManager get deviceId {
    final manager = $$DevicesTableTableManager($_db, $_db.devices)
        .filter((f) => f.id($_item.deviceId));
    final item = $_typedResult.readTableOrNull(_deviceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $UsersTable _cashierIdTable(_$EssyPosDatabase db) => db.users
      .createAlias($_aliasNameGenerator(db.saleRefunds.cashierId, db.users.id));

  $$UsersTableProcessedTableManager get cashierId {
    final manager = $$UsersTableTableManager($_db, $_db.users)
        .filter((f) => f.id($_item.cashierId));
    final item = $_typedResult.readTableOrNull(_cashierIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$SaleRefundItemsTable, List<SaleRefundItemRow>>
      _saleRefundItemsRefsTable(_$EssyPosDatabase db) =>
          MultiTypedResultKey.fromTable(db.saleRefundItems,
              aliasName: $_aliasNameGenerator(
                  db.saleRefunds.id, db.saleRefundItems.refundId));

  $$SaleRefundItemsTableProcessedTableManager get saleRefundItemsRefs {
    final manager =
        $$SaleRefundItemsTableTableManager($_db, $_db.saleRefundItems)
            .filter((f) => f.refundId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_saleRefundItemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$SaleRefundsTableFilterComposer
    extends Composer<_$EssyPosDatabase, $SaleRefundsTable> {
  $$SaleRefundsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get refundNumber => $composableBuilder(
      column: $table.refundNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalRefundCents => $composableBuilder(
      column: $table.totalRefundCents,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get returnToStock => $composableBuilder(
      column: $table.returnToStock, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncStatus, SyncStatus, String>
      get syncStatus => $composableBuilder(
          column: $table.syncStatus,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnFilters(column));

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableFilterComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SalesTableFilterComposer get originalSaleId {
    final $$SalesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.originalSaleId,
        referencedTable: $db.sales,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SalesTableFilterComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$DevicesTableFilterComposer get deviceId {
    final $$DevicesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.deviceId,
        referencedTable: $db.devices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DevicesTableFilterComposer(
              $db: $db,
              $table: $db.devices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableFilterComposer get cashierId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.cashierId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableFilterComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> saleRefundItemsRefs(
      Expression<bool> Function($$SaleRefundItemsTableFilterComposer f) f) {
    final $$SaleRefundItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleRefundItems,
        getReferencedColumn: (t) => t.refundId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleRefundItemsTableFilterComposer(
              $db: $db,
              $table: $db.saleRefundItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SaleRefundsTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $SaleRefundsTable> {
  $$SaleRefundsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get refundNumber => $composableBuilder(
      column: $table.refundNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalRefundCents => $composableBuilder(
      column: $table.totalRefundCents,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get returnToStock => $composableBuilder(
      column: $table.returnToStock,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableOrderingComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SalesTableOrderingComposer get originalSaleId {
    final $$SalesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.originalSaleId,
        referencedTable: $db.sales,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SalesTableOrderingComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$DevicesTableOrderingComposer get deviceId {
    final $$DevicesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.deviceId,
        referencedTable: $db.devices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DevicesTableOrderingComposer(
              $db: $db,
              $table: $db.devices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableOrderingComposer get cashierId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.cashierId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableOrderingComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SaleRefundsTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $SaleRefundsTable> {
  $$SaleRefundsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get refundNumber => $composableBuilder(
      column: $table.refundNumber, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get totalRefundCents => $composableBuilder(
      column: $table.totalRefundCents, builder: (column) => column);

  GeneratedColumn<bool> get returnToStock => $composableBuilder(
      column: $table.returnToStock, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncStatus, String> get syncStatus =>
      $composableBuilder(
          column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs, builder: (column) => column);

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableAnnotationComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SalesTableAnnotationComposer get originalSaleId {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.originalSaleId,
        referencedTable: $db.sales,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SalesTableAnnotationComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$DevicesTableAnnotationComposer get deviceId {
    final $$DevicesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.deviceId,
        referencedTable: $db.devices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DevicesTableAnnotationComposer(
              $db: $db,
              $table: $db.devices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableAnnotationComposer get cashierId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.cashierId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableAnnotationComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> saleRefundItemsRefs<T extends Object>(
      Expression<T> Function($$SaleRefundItemsTableAnnotationComposer a) f) {
    final $$SaleRefundItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.saleRefundItems,
        getReferencedColumn: (t) => t.refundId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleRefundItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.saleRefundItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SaleRefundsTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $SaleRefundsTable,
    SaleRefundRow,
    $$SaleRefundsTableFilterComposer,
    $$SaleRefundsTableOrderingComposer,
    $$SaleRefundsTableAnnotationComposer,
    $$SaleRefundsTableCreateCompanionBuilder,
    $$SaleRefundsTableUpdateCompanionBuilder,
    (SaleRefundRow, $$SaleRefundsTableReferences),
    SaleRefundRow,
    PrefetchHooks Function(
        {bool shopId,
        bool originalSaleId,
        bool deviceId,
        bool cashierId,
        bool saleRefundItemsRefs})> {
  $$SaleRefundsTableTableManager(_$EssyPosDatabase db, $SaleRefundsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SaleRefundsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SaleRefundsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SaleRefundsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> shopId = const Value.absent(),
            Value<String> originalSaleId = const Value.absent(),
            Value<String> deviceId = const Value.absent(),
            Value<String> cashierId = const Value.absent(),
            Value<String> refundNumber = const Value.absent(),
            Value<String> reason = const Value.absent(),
            Value<int> totalRefundCents = const Value.absent(),
            Value<bool> returnToStock = const Value.absent(),
            Value<SyncStatus> syncStatus = const Value.absent(),
            Value<int> createdAtEpochMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SaleRefundsCompanion(
            id: id,
            shopId: shopId,
            originalSaleId: originalSaleId,
            deviceId: deviceId,
            cashierId: cashierId,
            refundNumber: refundNumber,
            reason: reason,
            totalRefundCents: totalRefundCents,
            returnToStock: returnToStock,
            syncStatus: syncStatus,
            createdAtEpochMs: createdAtEpochMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String shopId,
            required String originalSaleId,
            required String deviceId,
            required String cashierId,
            required String refundNumber,
            required String reason,
            required int totalRefundCents,
            Value<bool> returnToStock = const Value.absent(),
            Value<SyncStatus> syncStatus = const Value.absent(),
            required int createdAtEpochMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              SaleRefundsCompanion.insert(
            id: id,
            shopId: shopId,
            originalSaleId: originalSaleId,
            deviceId: deviceId,
            cashierId: cashierId,
            refundNumber: refundNumber,
            reason: reason,
            totalRefundCents: totalRefundCents,
            returnToStock: returnToStock,
            syncStatus: syncStatus,
            createdAtEpochMs: createdAtEpochMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SaleRefundsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {shopId = false,
              originalSaleId = false,
              deviceId = false,
              cashierId = false,
              saleRefundItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (saleRefundItemsRefs) db.saleRefundItems
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (shopId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.shopId,
                    referencedTable:
                        $$SaleRefundsTableReferences._shopIdTable(db),
                    referencedColumn:
                        $$SaleRefundsTableReferences._shopIdTable(db).id,
                  ) as T;
                }
                if (originalSaleId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.originalSaleId,
                    referencedTable:
                        $$SaleRefundsTableReferences._originalSaleIdTable(db),
                    referencedColumn: $$SaleRefundsTableReferences
                        ._originalSaleIdTable(db)
                        .id,
                  ) as T;
                }
                if (deviceId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.deviceId,
                    referencedTable:
                        $$SaleRefundsTableReferences._deviceIdTable(db),
                    referencedColumn:
                        $$SaleRefundsTableReferences._deviceIdTable(db).id,
                  ) as T;
                }
                if (cashierId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.cashierId,
                    referencedTable:
                        $$SaleRefundsTableReferences._cashierIdTable(db),
                    referencedColumn:
                        $$SaleRefundsTableReferences._cashierIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (saleRefundItemsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$SaleRefundsTableReferences
                            ._saleRefundItemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SaleRefundsTableReferences(db, table, p0)
                                .saleRefundItemsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.refundId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$SaleRefundsTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $SaleRefundsTable,
    SaleRefundRow,
    $$SaleRefundsTableFilterComposer,
    $$SaleRefundsTableOrderingComposer,
    $$SaleRefundsTableAnnotationComposer,
    $$SaleRefundsTableCreateCompanionBuilder,
    $$SaleRefundsTableUpdateCompanionBuilder,
    (SaleRefundRow, $$SaleRefundsTableReferences),
    SaleRefundRow,
    PrefetchHooks Function(
        {bool shopId,
        bool originalSaleId,
        bool deviceId,
        bool cashierId,
        bool saleRefundItemsRefs})>;
typedef $$SaleRefundItemsTableCreateCompanionBuilder = SaleRefundItemsCompanion
    Function({
  required String id,
  required String refundId,
  required String originalSaleItemId,
  required String productId,
  required int quantityRefundedMilli,
  required int refundAmountCents,
  Value<int> rowid,
});
typedef $$SaleRefundItemsTableUpdateCompanionBuilder = SaleRefundItemsCompanion
    Function({
  Value<String> id,
  Value<String> refundId,
  Value<String> originalSaleItemId,
  Value<String> productId,
  Value<int> quantityRefundedMilli,
  Value<int> refundAmountCents,
  Value<int> rowid,
});

final class $$SaleRefundItemsTableReferences extends BaseReferences<
    _$EssyPosDatabase, $SaleRefundItemsTable, SaleRefundItemRow> {
  $$SaleRefundItemsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $SaleRefundsTable _refundIdTable(_$EssyPosDatabase db) =>
      db.saleRefunds.createAlias(
          $_aliasNameGenerator(db.saleRefundItems.refundId, db.saleRefunds.id));

  $$SaleRefundsTableProcessedTableManager get refundId {
    final manager = $$SaleRefundsTableTableManager($_db, $_db.saleRefunds)
        .filter((f) => f.id($_item.refundId));
    final item = $_typedResult.readTableOrNull(_refundIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $SaleItemsTable _originalSaleItemIdTable(_$EssyPosDatabase db) =>
      db.saleItems.createAlias($_aliasNameGenerator(
          db.saleRefundItems.originalSaleItemId, db.saleItems.id));

  $$SaleItemsTableProcessedTableManager get originalSaleItemId {
    final manager = $$SaleItemsTableTableManager($_db, $_db.saleItems)
        .filter((f) => f.id($_item.originalSaleItemId));
    final item = $_typedResult.readTableOrNull(_originalSaleItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ProductsTable _productIdTable(_$EssyPosDatabase db) =>
      db.products.createAlias(
          $_aliasNameGenerator(db.saleRefundItems.productId, db.products.id));

  $$ProductsTableProcessedTableManager get productId {
    final manager = $$ProductsTableTableManager($_db, $_db.products)
        .filter((f) => f.id($_item.productId));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SaleRefundItemsTableFilterComposer
    extends Composer<_$EssyPosDatabase, $SaleRefundItemsTable> {
  $$SaleRefundItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quantityRefundedMilli => $composableBuilder(
      column: $table.quantityRefundedMilli,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get refundAmountCents => $composableBuilder(
      column: $table.refundAmountCents,
      builder: (column) => ColumnFilters(column));

  $$SaleRefundsTableFilterComposer get refundId {
    final $$SaleRefundsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.refundId,
        referencedTable: $db.saleRefunds,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleRefundsTableFilterComposer(
              $db: $db,
              $table: $db.saleRefunds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SaleItemsTableFilterComposer get originalSaleItemId {
    final $$SaleItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.originalSaleItemId,
        referencedTable: $db.saleItems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleItemsTableFilterComposer(
              $db: $db,
              $table: $db.saleItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productId,
        referencedTable: $db.products,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductsTableFilterComposer(
              $db: $db,
              $table: $db.products,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SaleRefundItemsTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $SaleRefundItemsTable> {
  $$SaleRefundItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quantityRefundedMilli => $composableBuilder(
      column: $table.quantityRefundedMilli,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get refundAmountCents => $composableBuilder(
      column: $table.refundAmountCents,
      builder: (column) => ColumnOrderings(column));

  $$SaleRefundsTableOrderingComposer get refundId {
    final $$SaleRefundsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.refundId,
        referencedTable: $db.saleRefunds,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleRefundsTableOrderingComposer(
              $db: $db,
              $table: $db.saleRefunds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SaleItemsTableOrderingComposer get originalSaleItemId {
    final $$SaleItemsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.originalSaleItemId,
        referencedTable: $db.saleItems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleItemsTableOrderingComposer(
              $db: $db,
              $table: $db.saleItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productId,
        referencedTable: $db.products,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductsTableOrderingComposer(
              $db: $db,
              $table: $db.products,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SaleRefundItemsTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $SaleRefundItemsTable> {
  $$SaleRefundItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get quantityRefundedMilli => $composableBuilder(
      column: $table.quantityRefundedMilli, builder: (column) => column);

  GeneratedColumn<int> get refundAmountCents => $composableBuilder(
      column: $table.refundAmountCents, builder: (column) => column);

  $$SaleRefundsTableAnnotationComposer get refundId {
    final $$SaleRefundsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.refundId,
        referencedTable: $db.saleRefunds,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleRefundsTableAnnotationComposer(
              $db: $db,
              $table: $db.saleRefunds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SaleItemsTableAnnotationComposer get originalSaleItemId {
    final $$SaleItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.originalSaleItemId,
        referencedTable: $db.saleItems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SaleItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.saleItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productId,
        referencedTable: $db.products,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductsTableAnnotationComposer(
              $db: $db,
              $table: $db.products,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SaleRefundItemsTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $SaleRefundItemsTable,
    SaleRefundItemRow,
    $$SaleRefundItemsTableFilterComposer,
    $$SaleRefundItemsTableOrderingComposer,
    $$SaleRefundItemsTableAnnotationComposer,
    $$SaleRefundItemsTableCreateCompanionBuilder,
    $$SaleRefundItemsTableUpdateCompanionBuilder,
    (SaleRefundItemRow, $$SaleRefundItemsTableReferences),
    SaleRefundItemRow,
    PrefetchHooks Function(
        {bool refundId, bool originalSaleItemId, bool productId})> {
  $$SaleRefundItemsTableTableManager(
      _$EssyPosDatabase db, $SaleRefundItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SaleRefundItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SaleRefundItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SaleRefundItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> refundId = const Value.absent(),
            Value<String> originalSaleItemId = const Value.absent(),
            Value<String> productId = const Value.absent(),
            Value<int> quantityRefundedMilli = const Value.absent(),
            Value<int> refundAmountCents = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SaleRefundItemsCompanion(
            id: id,
            refundId: refundId,
            originalSaleItemId: originalSaleItemId,
            productId: productId,
            quantityRefundedMilli: quantityRefundedMilli,
            refundAmountCents: refundAmountCents,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String refundId,
            required String originalSaleItemId,
            required String productId,
            required int quantityRefundedMilli,
            required int refundAmountCents,
            Value<int> rowid = const Value.absent(),
          }) =>
              SaleRefundItemsCompanion.insert(
            id: id,
            refundId: refundId,
            originalSaleItemId: originalSaleItemId,
            productId: productId,
            quantityRefundedMilli: quantityRefundedMilli,
            refundAmountCents: refundAmountCents,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SaleRefundItemsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {refundId = false,
              originalSaleItemId = false,
              productId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (refundId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.refundId,
                    referencedTable:
                        $$SaleRefundItemsTableReferences._refundIdTable(db),
                    referencedColumn:
                        $$SaleRefundItemsTableReferences._refundIdTable(db).id,
                  ) as T;
                }
                if (originalSaleItemId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.originalSaleItemId,
                    referencedTable: $$SaleRefundItemsTableReferences
                        ._originalSaleItemIdTable(db),
                    referencedColumn: $$SaleRefundItemsTableReferences
                        ._originalSaleItemIdTable(db)
                        .id,
                  ) as T;
                }
                if (productId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.productId,
                    referencedTable:
                        $$SaleRefundItemsTableReferences._productIdTable(db),
                    referencedColumn:
                        $$SaleRefundItemsTableReferences._productIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$SaleRefundItemsTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $SaleRefundItemsTable,
    SaleRefundItemRow,
    $$SaleRefundItemsTableFilterComposer,
    $$SaleRefundItemsTableOrderingComposer,
    $$SaleRefundItemsTableAnnotationComposer,
    $$SaleRefundItemsTableCreateCompanionBuilder,
    $$SaleRefundItemsTableUpdateCompanionBuilder,
    (SaleRefundItemRow, $$SaleRefundItemsTableReferences),
    SaleRefundItemRow,
    PrefetchHooks Function(
        {bool refundId, bool originalSaleItemId, bool productId})>;
typedef $$PaymentsTableCreateCompanionBuilder = PaymentsCompanion Function({
  required String id,
  required String saleId,
  required String shopId,
  Value<PaymentMethod> method,
  required int amountTenderedCents,
  required int changeGivenCents,
  required int netAmountCents,
  required int createdAtEpochMs,
  Value<int> rowid,
});
typedef $$PaymentsTableUpdateCompanionBuilder = PaymentsCompanion Function({
  Value<String> id,
  Value<String> saleId,
  Value<String> shopId,
  Value<PaymentMethod> method,
  Value<int> amountTenderedCents,
  Value<int> changeGivenCents,
  Value<int> netAmountCents,
  Value<int> createdAtEpochMs,
  Value<int> rowid,
});

final class $$PaymentsTableReferences
    extends BaseReferences<_$EssyPosDatabase, $PaymentsTable, PaymentRow> {
  $$PaymentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SalesTable _saleIdTable(_$EssyPosDatabase db) => db.sales
      .createAlias($_aliasNameGenerator(db.payments.saleId, db.sales.id));

  $$SalesTableProcessedTableManager get saleId {
    final manager = $$SalesTableTableManager($_db, $_db.sales)
        .filter((f) => f.id($_item.saleId));
    final item = $_typedResult.readTableOrNull(_saleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ShopsTable _shopIdTable(_$EssyPosDatabase db) => db.shops
      .createAlias($_aliasNameGenerator(db.payments.shopId, db.shops.id));

  $$ShopsTableProcessedTableManager get shopId {
    final manager = $$ShopsTableTableManager($_db, $_db.shops)
        .filter((f) => f.id($_item.shopId));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$PaymentsTableFilterComposer
    extends Composer<_$EssyPosDatabase, $PaymentsTable> {
  $$PaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<PaymentMethod, PaymentMethod, String>
      get method => $composableBuilder(
          column: $table.method,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get amountTenderedCents => $composableBuilder(
      column: $table.amountTenderedCents,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get changeGivenCents => $composableBuilder(
      column: $table.changeGivenCents,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get netAmountCents => $composableBuilder(
      column: $table.netAmountCents,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnFilters(column));

  $$SalesTableFilterComposer get saleId {
    final $$SalesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.saleId,
        referencedTable: $db.sales,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SalesTableFilterComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableFilterComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PaymentsTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $PaymentsTable> {
  $$PaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountTenderedCents => $composableBuilder(
      column: $table.amountTenderedCents,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get changeGivenCents => $composableBuilder(
      column: $table.changeGivenCents,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get netAmountCents => $composableBuilder(
      column: $table.netAmountCents,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  $$SalesTableOrderingComposer get saleId {
    final $$SalesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.saleId,
        referencedTable: $db.sales,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SalesTableOrderingComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableOrderingComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PaymentsTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $PaymentsTable> {
  $$PaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PaymentMethod, String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<int> get amountTenderedCents => $composableBuilder(
      column: $table.amountTenderedCents, builder: (column) => column);

  GeneratedColumn<int> get changeGivenCents => $composableBuilder(
      column: $table.changeGivenCents, builder: (column) => column);

  GeneratedColumn<int> get netAmountCents => $composableBuilder(
      column: $table.netAmountCents, builder: (column) => column);

  GeneratedColumn<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs, builder: (column) => column);

  $$SalesTableAnnotationComposer get saleId {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.saleId,
        referencedTable: $db.sales,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SalesTableAnnotationComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableAnnotationComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PaymentsTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $PaymentsTable,
    PaymentRow,
    $$PaymentsTableFilterComposer,
    $$PaymentsTableOrderingComposer,
    $$PaymentsTableAnnotationComposer,
    $$PaymentsTableCreateCompanionBuilder,
    $$PaymentsTableUpdateCompanionBuilder,
    (PaymentRow, $$PaymentsTableReferences),
    PaymentRow,
    PrefetchHooks Function({bool saleId, bool shopId})> {
  $$PaymentsTableTableManager(_$EssyPosDatabase db, $PaymentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> saleId = const Value.absent(),
            Value<String> shopId = const Value.absent(),
            Value<PaymentMethod> method = const Value.absent(),
            Value<int> amountTenderedCents = const Value.absent(),
            Value<int> changeGivenCents = const Value.absent(),
            Value<int> netAmountCents = const Value.absent(),
            Value<int> createdAtEpochMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PaymentsCompanion(
            id: id,
            saleId: saleId,
            shopId: shopId,
            method: method,
            amountTenderedCents: amountTenderedCents,
            changeGivenCents: changeGivenCents,
            netAmountCents: netAmountCents,
            createdAtEpochMs: createdAtEpochMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String saleId,
            required String shopId,
            Value<PaymentMethod> method = const Value.absent(),
            required int amountTenderedCents,
            required int changeGivenCents,
            required int netAmountCents,
            required int createdAtEpochMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              PaymentsCompanion.insert(
            id: id,
            saleId: saleId,
            shopId: shopId,
            method: method,
            amountTenderedCents: amountTenderedCents,
            changeGivenCents: changeGivenCents,
            netAmountCents: netAmountCents,
            createdAtEpochMs: createdAtEpochMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$PaymentsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({saleId = false, shopId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (saleId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.saleId,
                    referencedTable: $$PaymentsTableReferences._saleIdTable(db),
                    referencedColumn:
                        $$PaymentsTableReferences._saleIdTable(db).id,
                  ) as T;
                }
                if (shopId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.shopId,
                    referencedTable: $$PaymentsTableReferences._shopIdTable(db),
                    referencedColumn:
                        $$PaymentsTableReferences._shopIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$PaymentsTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $PaymentsTable,
    PaymentRow,
    $$PaymentsTableFilterComposer,
    $$PaymentsTableOrderingComposer,
    $$PaymentsTableAnnotationComposer,
    $$PaymentsTableCreateCompanionBuilder,
    $$PaymentsTableUpdateCompanionBuilder,
    (PaymentRow, $$PaymentsTableReferences),
    PaymentRow,
    PrefetchHooks Function({bool saleId, bool shopId})>;
typedef $$StockMovementsTableCreateCompanionBuilder = StockMovementsCompanion
    Function({
  required String id,
  required String shopId,
  required String productId,
  required String deviceId,
  required String userId,
  required StockMovementType movementType,
  required int quantityDeltaMilli,
  required int balanceAfterMilli,
  Value<String?> referenceId,
  Value<String?> note,
  Value<String?> clientOperationId,
  Value<int> businessTimestampEpochMs,
  Value<SyncStatus> syncStatus,
  required int createdAtEpochMs,
  Value<int> rowid,
});
typedef $$StockMovementsTableUpdateCompanionBuilder = StockMovementsCompanion
    Function({
  Value<String> id,
  Value<String> shopId,
  Value<String> productId,
  Value<String> deviceId,
  Value<String> userId,
  Value<StockMovementType> movementType,
  Value<int> quantityDeltaMilli,
  Value<int> balanceAfterMilli,
  Value<String?> referenceId,
  Value<String?> note,
  Value<String?> clientOperationId,
  Value<int> businessTimestampEpochMs,
  Value<SyncStatus> syncStatus,
  Value<int> createdAtEpochMs,
  Value<int> rowid,
});

final class $$StockMovementsTableReferences extends BaseReferences<
    _$EssyPosDatabase, $StockMovementsTable, StockMovementRow> {
  $$StockMovementsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $ShopsTable _shopIdTable(_$EssyPosDatabase db) => db.shops
      .createAlias($_aliasNameGenerator(db.stockMovements.shopId, db.shops.id));

  $$ShopsTableProcessedTableManager get shopId {
    final manager = $$ShopsTableTableManager($_db, $_db.shops)
        .filter((f) => f.id($_item.shopId));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ProductsTable _productIdTable(_$EssyPosDatabase db) =>
      db.products.createAlias(
          $_aliasNameGenerator(db.stockMovements.productId, db.products.id));

  $$ProductsTableProcessedTableManager get productId {
    final manager = $$ProductsTableTableManager($_db, $_db.products)
        .filter((f) => f.id($_item.productId));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $DevicesTable _deviceIdTable(_$EssyPosDatabase db) =>
      db.devices.createAlias(
          $_aliasNameGenerator(db.stockMovements.deviceId, db.devices.id));

  $$DevicesTableProcessedTableManager get deviceId {
    final manager = $$DevicesTableTableManager($_db, $_db.devices)
        .filter((f) => f.id($_item.deviceId));
    final item = $_typedResult.readTableOrNull(_deviceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $UsersTable _userIdTable(_$EssyPosDatabase db) => db.users
      .createAlias($_aliasNameGenerator(db.stockMovements.userId, db.users.id));

  $$UsersTableProcessedTableManager get userId {
    final manager = $$UsersTableTableManager($_db, $_db.users)
        .filter((f) => f.id($_item.userId));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$StockMovementsTableFilterComposer
    extends Composer<_$EssyPosDatabase, $StockMovementsTable> {
  $$StockMovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<StockMovementType, StockMovementType, String>
      get movementType => $composableBuilder(
          column: $table.movementType,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get quantityDeltaMilli => $composableBuilder(
      column: $table.quantityDeltaMilli,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get balanceAfterMilli => $composableBuilder(
      column: $table.balanceAfterMilli,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get referenceId => $composableBuilder(
      column: $table.referenceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clientOperationId => $composableBuilder(
      column: $table.clientOperationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get businessTimestampEpochMs => $composableBuilder(
      column: $table.businessTimestampEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncStatus, SyncStatus, String>
      get syncStatus => $composableBuilder(
          column: $table.syncStatus,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnFilters(column));

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableFilterComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productId,
        referencedTable: $db.products,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductsTableFilterComposer(
              $db: $db,
              $table: $db.products,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$DevicesTableFilterComposer get deviceId {
    final $$DevicesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.deviceId,
        referencedTable: $db.devices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DevicesTableFilterComposer(
              $db: $db,
              $table: $db.devices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableFilterComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StockMovementsTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $StockMovementsTable> {
  $$StockMovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get movementType => $composableBuilder(
      column: $table.movementType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quantityDeltaMilli => $composableBuilder(
      column: $table.quantityDeltaMilli,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get balanceAfterMilli => $composableBuilder(
      column: $table.balanceAfterMilli,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get referenceId => $composableBuilder(
      column: $table.referenceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clientOperationId => $composableBuilder(
      column: $table.clientOperationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get businessTimestampEpochMs => $composableBuilder(
      column: $table.businessTimestampEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableOrderingComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productId,
        referencedTable: $db.products,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductsTableOrderingComposer(
              $db: $db,
              $table: $db.products,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$DevicesTableOrderingComposer get deviceId {
    final $$DevicesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.deviceId,
        referencedTable: $db.devices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DevicesTableOrderingComposer(
              $db: $db,
              $table: $db.devices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableOrderingComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StockMovementsTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $StockMovementsTable> {
  $$StockMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StockMovementType, String>
      get movementType => $composableBuilder(
          column: $table.movementType, builder: (column) => column);

  GeneratedColumn<int> get quantityDeltaMilli => $composableBuilder(
      column: $table.quantityDeltaMilli, builder: (column) => column);

  GeneratedColumn<int> get balanceAfterMilli => $composableBuilder(
      column: $table.balanceAfterMilli, builder: (column) => column);

  GeneratedColumn<String> get referenceId => $composableBuilder(
      column: $table.referenceId, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get clientOperationId => $composableBuilder(
      column: $table.clientOperationId, builder: (column) => column);

  GeneratedColumn<int> get businessTimestampEpochMs => $composableBuilder(
      column: $table.businessTimestampEpochMs, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncStatus, String> get syncStatus =>
      $composableBuilder(
          column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs, builder: (column) => column);

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableAnnotationComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productId,
        referencedTable: $db.products,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductsTableAnnotationComposer(
              $db: $db,
              $table: $db.products,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$DevicesTableAnnotationComposer get deviceId {
    final $$DevicesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.deviceId,
        referencedTable: $db.devices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DevicesTableAnnotationComposer(
              $db: $db,
              $table: $db.devices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableAnnotationComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StockMovementsTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $StockMovementsTable,
    StockMovementRow,
    $$StockMovementsTableFilterComposer,
    $$StockMovementsTableOrderingComposer,
    $$StockMovementsTableAnnotationComposer,
    $$StockMovementsTableCreateCompanionBuilder,
    $$StockMovementsTableUpdateCompanionBuilder,
    (StockMovementRow, $$StockMovementsTableReferences),
    StockMovementRow,
    PrefetchHooks Function(
        {bool shopId, bool productId, bool deviceId, bool userId})> {
  $$StockMovementsTableTableManager(
      _$EssyPosDatabase db, $StockMovementsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> shopId = const Value.absent(),
            Value<String> productId = const Value.absent(),
            Value<String> deviceId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<StockMovementType> movementType = const Value.absent(),
            Value<int> quantityDeltaMilli = const Value.absent(),
            Value<int> balanceAfterMilli = const Value.absent(),
            Value<String?> referenceId = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> clientOperationId = const Value.absent(),
            Value<int> businessTimestampEpochMs = const Value.absent(),
            Value<SyncStatus> syncStatus = const Value.absent(),
            Value<int> createdAtEpochMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StockMovementsCompanion(
            id: id,
            shopId: shopId,
            productId: productId,
            deviceId: deviceId,
            userId: userId,
            movementType: movementType,
            quantityDeltaMilli: quantityDeltaMilli,
            balanceAfterMilli: balanceAfterMilli,
            referenceId: referenceId,
            note: note,
            clientOperationId: clientOperationId,
            businessTimestampEpochMs: businessTimestampEpochMs,
            syncStatus: syncStatus,
            createdAtEpochMs: createdAtEpochMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String shopId,
            required String productId,
            required String deviceId,
            required String userId,
            required StockMovementType movementType,
            required int quantityDeltaMilli,
            required int balanceAfterMilli,
            Value<String?> referenceId = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> clientOperationId = const Value.absent(),
            Value<int> businessTimestampEpochMs = const Value.absent(),
            Value<SyncStatus> syncStatus = const Value.absent(),
            required int createdAtEpochMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              StockMovementsCompanion.insert(
            id: id,
            shopId: shopId,
            productId: productId,
            deviceId: deviceId,
            userId: userId,
            movementType: movementType,
            quantityDeltaMilli: quantityDeltaMilli,
            balanceAfterMilli: balanceAfterMilli,
            referenceId: referenceId,
            note: note,
            clientOperationId: clientOperationId,
            businessTimestampEpochMs: businessTimestampEpochMs,
            syncStatus: syncStatus,
            createdAtEpochMs: createdAtEpochMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$StockMovementsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {shopId = false,
              productId = false,
              deviceId = false,
              userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (shopId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.shopId,
                    referencedTable:
                        $$StockMovementsTableReferences._shopIdTable(db),
                    referencedColumn:
                        $$StockMovementsTableReferences._shopIdTable(db).id,
                  ) as T;
                }
                if (productId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.productId,
                    referencedTable:
                        $$StockMovementsTableReferences._productIdTable(db),
                    referencedColumn:
                        $$StockMovementsTableReferences._productIdTable(db).id,
                  ) as T;
                }
                if (deviceId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.deviceId,
                    referencedTable:
                        $$StockMovementsTableReferences._deviceIdTable(db),
                    referencedColumn:
                        $$StockMovementsTableReferences._deviceIdTable(db).id,
                  ) as T;
                }
                if (userId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.userId,
                    referencedTable:
                        $$StockMovementsTableReferences._userIdTable(db),
                    referencedColumn:
                        $$StockMovementsTableReferences._userIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$StockMovementsTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $StockMovementsTable,
    StockMovementRow,
    $$StockMovementsTableFilterComposer,
    $$StockMovementsTableOrderingComposer,
    $$StockMovementsTableAnnotationComposer,
    $$StockMovementsTableCreateCompanionBuilder,
    $$StockMovementsTableUpdateCompanionBuilder,
    (StockMovementRow, $$StockMovementsTableReferences),
    StockMovementRow,
    PrefetchHooks Function(
        {bool shopId, bool productId, bool deviceId, bool userId})>;
typedef $$SyncEventsTableCreateCompanionBuilder = SyncEventsCompanion Function({
  required String eventId,
  required String shopId,
  required String deviceId,
  required SyncEntityType entityType,
  required String entityId,
  required SyncOperation operation,
  required String payloadJson,
  Value<SyncStatus> syncStatus,
  Value<int> retryCount,
  Value<String?> lastError,
  required int createdAtEpochMs,
  required int updatedAtEpochMs,
  Value<int> rowid,
});
typedef $$SyncEventsTableUpdateCompanionBuilder = SyncEventsCompanion Function({
  Value<String> eventId,
  Value<String> shopId,
  Value<String> deviceId,
  Value<SyncEntityType> entityType,
  Value<String> entityId,
  Value<SyncOperation> operation,
  Value<String> payloadJson,
  Value<SyncStatus> syncStatus,
  Value<int> retryCount,
  Value<String?> lastError,
  Value<int> createdAtEpochMs,
  Value<int> updatedAtEpochMs,
  Value<int> rowid,
});

class $$SyncEventsTableFilterComposer
    extends Composer<_$EssyPosDatabase, $SyncEventsTable> {
  $$SyncEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get eventId => $composableBuilder(
      column: $table.eventId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get shopId => $composableBuilder(
      column: $table.shopId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncEntityType, SyncEntityType, String>
      get entityType => $composableBuilder(
          column: $table.entityType,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncOperation, SyncOperation, String>
      get operation => $composableBuilder(
          column: $table.operation,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncStatus, SyncStatus, String>
      get syncStatus => $composableBuilder(
          column: $table.syncStatus,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnFilters(column));
}

class $$SyncEventsTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $SyncEventsTable> {
  $$SyncEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get eventId => $composableBuilder(
      column: $table.eventId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get shopId => $composableBuilder(
      column: $table.shopId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get operation => $composableBuilder(
      column: $table.operation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnOrderings(column));
}

class $$SyncEventsTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $SyncEventsTable> {
  $$SyncEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get shopId =>
      $composableBuilder(column: $table.shopId, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncEntityType, String> get entityType =>
      $composableBuilder(
          column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncOperation, String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncStatus, String> get syncStatus =>
      $composableBuilder(
          column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs, builder: (column) => column);

  GeneratedColumn<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs, builder: (column) => column);
}

class $$SyncEventsTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $SyncEventsTable,
    SyncEventRow,
    $$SyncEventsTableFilterComposer,
    $$SyncEventsTableOrderingComposer,
    $$SyncEventsTableAnnotationComposer,
    $$SyncEventsTableCreateCompanionBuilder,
    $$SyncEventsTableUpdateCompanionBuilder,
    (
      SyncEventRow,
      BaseReferences<_$EssyPosDatabase, $SyncEventsTable, SyncEventRow>
    ),
    SyncEventRow,
    PrefetchHooks Function()> {
  $$SyncEventsTableTableManager(_$EssyPosDatabase db, $SyncEventsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> eventId = const Value.absent(),
            Value<String> shopId = const Value.absent(),
            Value<String> deviceId = const Value.absent(),
            Value<SyncEntityType> entityType = const Value.absent(),
            Value<String> entityId = const Value.absent(),
            Value<SyncOperation> operation = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<SyncStatus> syncStatus = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<int> createdAtEpochMs = const Value.absent(),
            Value<int> updatedAtEpochMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncEventsCompanion(
            eventId: eventId,
            shopId: shopId,
            deviceId: deviceId,
            entityType: entityType,
            entityId: entityId,
            operation: operation,
            payloadJson: payloadJson,
            syncStatus: syncStatus,
            retryCount: retryCount,
            lastError: lastError,
            createdAtEpochMs: createdAtEpochMs,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String eventId,
            required String shopId,
            required String deviceId,
            required SyncEntityType entityType,
            required String entityId,
            required SyncOperation operation,
            required String payloadJson,
            Value<SyncStatus> syncStatus = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            required int createdAtEpochMs,
            required int updatedAtEpochMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncEventsCompanion.insert(
            eventId: eventId,
            shopId: shopId,
            deviceId: deviceId,
            entityType: entityType,
            entityId: entityId,
            operation: operation,
            payloadJson: payloadJson,
            syncStatus: syncStatus,
            retryCount: retryCount,
            lastError: lastError,
            createdAtEpochMs: createdAtEpochMs,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncEventsTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $SyncEventsTable,
    SyncEventRow,
    $$SyncEventsTableFilterComposer,
    $$SyncEventsTableOrderingComposer,
    $$SyncEventsTableAnnotationComposer,
    $$SyncEventsTableCreateCompanionBuilder,
    $$SyncEventsTableUpdateCompanionBuilder,
    (
      SyncEventRow,
      BaseReferences<_$EssyPosDatabase, $SyncEventsTable, SyncEventRow>
    ),
    SyncEventRow,
    PrefetchHooks Function()>;
typedef $$DeviceSyncCursorsTableCreateCompanionBuilder
    = DeviceSyncCursorsCompanion Function({
  required String shopId,
  required String streamName,
  required String serverCursor,
  required int updatedAtEpochMs,
  Value<int> rowid,
});
typedef $$DeviceSyncCursorsTableUpdateCompanionBuilder
    = DeviceSyncCursorsCompanion Function({
  Value<String> shopId,
  Value<String> streamName,
  Value<String> serverCursor,
  Value<int> updatedAtEpochMs,
  Value<int> rowid,
});

class $$DeviceSyncCursorsTableFilterComposer
    extends Composer<_$EssyPosDatabase, $DeviceSyncCursorsTable> {
  $$DeviceSyncCursorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get shopId => $composableBuilder(
      column: $table.shopId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get streamName => $composableBuilder(
      column: $table.streamName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serverCursor => $composableBuilder(
      column: $table.serverCursor, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnFilters(column));
}

class $$DeviceSyncCursorsTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $DeviceSyncCursorsTable> {
  $$DeviceSyncCursorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get shopId => $composableBuilder(
      column: $table.shopId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get streamName => $composableBuilder(
      column: $table.streamName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serverCursor => $composableBuilder(
      column: $table.serverCursor,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnOrderings(column));
}

class $$DeviceSyncCursorsTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $DeviceSyncCursorsTable> {
  $$DeviceSyncCursorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get shopId =>
      $composableBuilder(column: $table.shopId, builder: (column) => column);

  GeneratedColumn<String> get streamName => $composableBuilder(
      column: $table.streamName, builder: (column) => column);

  GeneratedColumn<String> get serverCursor => $composableBuilder(
      column: $table.serverCursor, builder: (column) => column);

  GeneratedColumn<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs, builder: (column) => column);
}

class $$DeviceSyncCursorsTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $DeviceSyncCursorsTable,
    DeviceSyncCursorRow,
    $$DeviceSyncCursorsTableFilterComposer,
    $$DeviceSyncCursorsTableOrderingComposer,
    $$DeviceSyncCursorsTableAnnotationComposer,
    $$DeviceSyncCursorsTableCreateCompanionBuilder,
    $$DeviceSyncCursorsTableUpdateCompanionBuilder,
    (
      DeviceSyncCursorRow,
      BaseReferences<_$EssyPosDatabase, $DeviceSyncCursorsTable,
          DeviceSyncCursorRow>
    ),
    DeviceSyncCursorRow,
    PrefetchHooks Function()> {
  $$DeviceSyncCursorsTableTableManager(
      _$EssyPosDatabase db, $DeviceSyncCursorsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeviceSyncCursorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeviceSyncCursorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeviceSyncCursorsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> shopId = const Value.absent(),
            Value<String> streamName = const Value.absent(),
            Value<String> serverCursor = const Value.absent(),
            Value<int> updatedAtEpochMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DeviceSyncCursorsCompanion(
            shopId: shopId,
            streamName: streamName,
            serverCursor: serverCursor,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String shopId,
            required String streamName,
            required String serverCursor,
            required int updatedAtEpochMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              DeviceSyncCursorsCompanion.insert(
            shopId: shopId,
            streamName: streamName,
            serverCursor: serverCursor,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DeviceSyncCursorsTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $DeviceSyncCursorsTable,
    DeviceSyncCursorRow,
    $$DeviceSyncCursorsTableFilterComposer,
    $$DeviceSyncCursorsTableOrderingComposer,
    $$DeviceSyncCursorsTableAnnotationComposer,
    $$DeviceSyncCursorsTableCreateCompanionBuilder,
    $$DeviceSyncCursorsTableUpdateCompanionBuilder,
    (
      DeviceSyncCursorRow,
      BaseReferences<_$EssyPosDatabase, $DeviceSyncCursorsTable,
          DeviceSyncCursorRow>
    ),
    DeviceSyncCursorRow,
    PrefetchHooks Function()>;
typedef $$CartDraftItemsTableCreateCompanionBuilder = CartDraftItemsCompanion
    Function({
  required String shopId,
  Value<String> cashierId,
  Value<String> deviceId,
  required String productId,
  required int quantityMilli,
  Value<int> unitPriceCentsSnapshot,
  required int addedOrder,
  required int updatedAtEpochMs,
  Value<int> rowid,
});
typedef $$CartDraftItemsTableUpdateCompanionBuilder = CartDraftItemsCompanion
    Function({
  Value<String> shopId,
  Value<String> cashierId,
  Value<String> deviceId,
  Value<String> productId,
  Value<int> quantityMilli,
  Value<int> unitPriceCentsSnapshot,
  Value<int> addedOrder,
  Value<int> updatedAtEpochMs,
  Value<int> rowid,
});

final class $$CartDraftItemsTableReferences extends BaseReferences<
    _$EssyPosDatabase, $CartDraftItemsTable, CartDraftItemRow> {
  $$CartDraftItemsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $ProductsTable _productIdTable(_$EssyPosDatabase db) =>
      db.products.createAlias(
          $_aliasNameGenerator(db.cartDraftItems.productId, db.products.id));

  $$ProductsTableProcessedTableManager get productId {
    final manager = $$ProductsTableTableManager($_db, $_db.products)
        .filter((f) => f.id($_item.productId));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CartDraftItemsTableFilterComposer
    extends Composer<_$EssyPosDatabase, $CartDraftItemsTable> {
  $$CartDraftItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get shopId => $composableBuilder(
      column: $table.shopId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cashierId => $composableBuilder(
      column: $table.cashierId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quantityMilli => $composableBuilder(
      column: $table.quantityMilli, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get unitPriceCentsSnapshot => $composableBuilder(
      column: $table.unitPriceCentsSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get addedOrder => $composableBuilder(
      column: $table.addedOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnFilters(column));

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productId,
        referencedTable: $db.products,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductsTableFilterComposer(
              $db: $db,
              $table: $db.products,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CartDraftItemsTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $CartDraftItemsTable> {
  $$CartDraftItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get shopId => $composableBuilder(
      column: $table.shopId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cashierId => $composableBuilder(
      column: $table.cashierId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quantityMilli => $composableBuilder(
      column: $table.quantityMilli,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get unitPriceCentsSnapshot => $composableBuilder(
      column: $table.unitPriceCentsSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get addedOrder => $composableBuilder(
      column: $table.addedOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productId,
        referencedTable: $db.products,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductsTableOrderingComposer(
              $db: $db,
              $table: $db.products,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CartDraftItemsTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $CartDraftItemsTable> {
  $$CartDraftItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get shopId =>
      $composableBuilder(column: $table.shopId, builder: (column) => column);

  GeneratedColumn<String> get cashierId =>
      $composableBuilder(column: $table.cashierId, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get quantityMilli => $composableBuilder(
      column: $table.quantityMilli, builder: (column) => column);

  GeneratedColumn<int> get unitPriceCentsSnapshot => $composableBuilder(
      column: $table.unitPriceCentsSnapshot, builder: (column) => column);

  GeneratedColumn<int> get addedOrder => $composableBuilder(
      column: $table.addedOrder, builder: (column) => column);

  GeneratedColumn<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs, builder: (column) => column);

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productId,
        referencedTable: $db.products,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductsTableAnnotationComposer(
              $db: $db,
              $table: $db.products,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CartDraftItemsTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $CartDraftItemsTable,
    CartDraftItemRow,
    $$CartDraftItemsTableFilterComposer,
    $$CartDraftItemsTableOrderingComposer,
    $$CartDraftItemsTableAnnotationComposer,
    $$CartDraftItemsTableCreateCompanionBuilder,
    $$CartDraftItemsTableUpdateCompanionBuilder,
    (CartDraftItemRow, $$CartDraftItemsTableReferences),
    CartDraftItemRow,
    PrefetchHooks Function({bool productId})> {
  $$CartDraftItemsTableTableManager(
      _$EssyPosDatabase db, $CartDraftItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CartDraftItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CartDraftItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CartDraftItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> shopId = const Value.absent(),
            Value<String> cashierId = const Value.absent(),
            Value<String> deviceId = const Value.absent(),
            Value<String> productId = const Value.absent(),
            Value<int> quantityMilli = const Value.absent(),
            Value<int> unitPriceCentsSnapshot = const Value.absent(),
            Value<int> addedOrder = const Value.absent(),
            Value<int> updatedAtEpochMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CartDraftItemsCompanion(
            shopId: shopId,
            cashierId: cashierId,
            deviceId: deviceId,
            productId: productId,
            quantityMilli: quantityMilli,
            unitPriceCentsSnapshot: unitPriceCentsSnapshot,
            addedOrder: addedOrder,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String shopId,
            Value<String> cashierId = const Value.absent(),
            Value<String> deviceId = const Value.absent(),
            required String productId,
            required int quantityMilli,
            Value<int> unitPriceCentsSnapshot = const Value.absent(),
            required int addedOrder,
            required int updatedAtEpochMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              CartDraftItemsCompanion.insert(
            shopId: shopId,
            cashierId: cashierId,
            deviceId: deviceId,
            productId: productId,
            quantityMilli: quantityMilli,
            unitPriceCentsSnapshot: unitPriceCentsSnapshot,
            addedOrder: addedOrder,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$CartDraftItemsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({productId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (productId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.productId,
                    referencedTable:
                        $$CartDraftItemsTableReferences._productIdTable(db),
                    referencedColumn:
                        $$CartDraftItemsTableReferences._productIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$CartDraftItemsTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $CartDraftItemsTable,
    CartDraftItemRow,
    $$CartDraftItemsTableFilterComposer,
    $$CartDraftItemsTableOrderingComposer,
    $$CartDraftItemsTableAnnotationComposer,
    $$CartDraftItemsTableCreateCompanionBuilder,
    $$CartDraftItemsTableUpdateCompanionBuilder,
    (CartDraftItemRow, $$CartDraftItemsTableReferences),
    CartDraftItemRow,
    PrefetchHooks Function({bool productId})>;
typedef $$CheckoutSessionsTableCreateCompanionBuilder
    = CheckoutSessionsCompanion Function({
  required String shopId,
  required String cashierId,
  required String deviceId,
  required String clientTransactionId,
  required int createdAtEpochMs,
  required int updatedAtEpochMs,
  Value<int> rowid,
});
typedef $$CheckoutSessionsTableUpdateCompanionBuilder
    = CheckoutSessionsCompanion Function({
  Value<String> shopId,
  Value<String> cashierId,
  Value<String> deviceId,
  Value<String> clientTransactionId,
  Value<int> createdAtEpochMs,
  Value<int> updatedAtEpochMs,
  Value<int> rowid,
});

final class $$CheckoutSessionsTableReferences extends BaseReferences<
    _$EssyPosDatabase, $CheckoutSessionsTable, CheckoutSessionRow> {
  $$CheckoutSessionsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $ShopsTable _shopIdTable(_$EssyPosDatabase db) => db.shops.createAlias(
      $_aliasNameGenerator(db.checkoutSessions.shopId, db.shops.id));

  $$ShopsTableProcessedTableManager get shopId {
    final manager = $$ShopsTableTableManager($_db, $_db.shops)
        .filter((f) => f.id($_item.shopId));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $UsersTable _cashierIdTable(_$EssyPosDatabase db) =>
      db.users.createAlias(
          $_aliasNameGenerator(db.checkoutSessions.cashierId, db.users.id));

  $$UsersTableProcessedTableManager get cashierId {
    final manager = $$UsersTableTableManager($_db, $_db.users)
        .filter((f) => f.id($_item.cashierId));
    final item = $_typedResult.readTableOrNull(_cashierIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $DevicesTable _deviceIdTable(_$EssyPosDatabase db) =>
      db.devices.createAlias(
          $_aliasNameGenerator(db.checkoutSessions.deviceId, db.devices.id));

  $$DevicesTableProcessedTableManager get deviceId {
    final manager = $$DevicesTableTableManager($_db, $_db.devices)
        .filter((f) => f.id($_item.deviceId));
    final item = $_typedResult.readTableOrNull(_deviceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CheckoutSessionsTableFilterComposer
    extends Composer<_$EssyPosDatabase, $CheckoutSessionsTable> {
  $$CheckoutSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientTransactionId => $composableBuilder(
      column: $table.clientTransactionId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnFilters(column));

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableFilterComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableFilterComposer get cashierId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.cashierId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableFilterComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$DevicesTableFilterComposer get deviceId {
    final $$DevicesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.deviceId,
        referencedTable: $db.devices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DevicesTableFilterComposer(
              $db: $db,
              $table: $db.devices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CheckoutSessionsTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $CheckoutSessionsTable> {
  $$CheckoutSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientTransactionId => $composableBuilder(
      column: $table.clientTransactionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableOrderingComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableOrderingComposer get cashierId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.cashierId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableOrderingComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$DevicesTableOrderingComposer get deviceId {
    final $$DevicesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.deviceId,
        referencedTable: $db.devices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DevicesTableOrderingComposer(
              $db: $db,
              $table: $db.devices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CheckoutSessionsTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $CheckoutSessionsTable> {
  $$CheckoutSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientTransactionId => $composableBuilder(
      column: $table.clientTransactionId, builder: (column) => column);

  GeneratedColumn<int> get createdAtEpochMs => $composableBuilder(
      column: $table.createdAtEpochMs, builder: (column) => column);

  GeneratedColumn<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs, builder: (column) => column);

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableAnnotationComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableAnnotationComposer get cashierId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.cashierId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableAnnotationComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$DevicesTableAnnotationComposer get deviceId {
    final $$DevicesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.deviceId,
        referencedTable: $db.devices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DevicesTableAnnotationComposer(
              $db: $db,
              $table: $db.devices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CheckoutSessionsTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $CheckoutSessionsTable,
    CheckoutSessionRow,
    $$CheckoutSessionsTableFilterComposer,
    $$CheckoutSessionsTableOrderingComposer,
    $$CheckoutSessionsTableAnnotationComposer,
    $$CheckoutSessionsTableCreateCompanionBuilder,
    $$CheckoutSessionsTableUpdateCompanionBuilder,
    (CheckoutSessionRow, $$CheckoutSessionsTableReferences),
    CheckoutSessionRow,
    PrefetchHooks Function({bool shopId, bool cashierId, bool deviceId})> {
  $$CheckoutSessionsTableTableManager(
      _$EssyPosDatabase db, $CheckoutSessionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CheckoutSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CheckoutSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CheckoutSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> shopId = const Value.absent(),
            Value<String> cashierId = const Value.absent(),
            Value<String> deviceId = const Value.absent(),
            Value<String> clientTransactionId = const Value.absent(),
            Value<int> createdAtEpochMs = const Value.absent(),
            Value<int> updatedAtEpochMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CheckoutSessionsCompanion(
            shopId: shopId,
            cashierId: cashierId,
            deviceId: deviceId,
            clientTransactionId: clientTransactionId,
            createdAtEpochMs: createdAtEpochMs,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String shopId,
            required String cashierId,
            required String deviceId,
            required String clientTransactionId,
            required int createdAtEpochMs,
            required int updatedAtEpochMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              CheckoutSessionsCompanion.insert(
            shopId: shopId,
            cashierId: cashierId,
            deviceId: deviceId,
            clientTransactionId: clientTransactionId,
            createdAtEpochMs: createdAtEpochMs,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$CheckoutSessionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {shopId = false, cashierId = false, deviceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (shopId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.shopId,
                    referencedTable:
                        $$CheckoutSessionsTableReferences._shopIdTable(db),
                    referencedColumn:
                        $$CheckoutSessionsTableReferences._shopIdTable(db).id,
                  ) as T;
                }
                if (cashierId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.cashierId,
                    referencedTable:
                        $$CheckoutSessionsTableReferences._cashierIdTable(db),
                    referencedColumn: $$CheckoutSessionsTableReferences
                        ._cashierIdTable(db)
                        .id,
                  ) as T;
                }
                if (deviceId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.deviceId,
                    referencedTable:
                        $$CheckoutSessionsTableReferences._deviceIdTable(db),
                    referencedColumn:
                        $$CheckoutSessionsTableReferences._deviceIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$CheckoutSessionsTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $CheckoutSessionsTable,
    CheckoutSessionRow,
    $$CheckoutSessionsTableFilterComposer,
    $$CheckoutSessionsTableOrderingComposer,
    $$CheckoutSessionsTableAnnotationComposer,
    $$CheckoutSessionsTableCreateCompanionBuilder,
    $$CheckoutSessionsTableUpdateCompanionBuilder,
    (CheckoutSessionRow, $$CheckoutSessionsTableReferences),
    CheckoutSessionRow,
    PrefetchHooks Function({bool shopId, bool cashierId, bool deviceId})>;
typedef $$AuthSessionsTableCreateCompanionBuilder = AuthSessionsCompanion
    Function({
  required String deviceId,
  required String shopId,
  required String userId,
  required AuthSessionState sessionState,
  required int lastActivityEpochMs,
  required int authenticatedAtEpochMs,
  required int updatedAtEpochMs,
  Value<int> rowid,
});
typedef $$AuthSessionsTableUpdateCompanionBuilder = AuthSessionsCompanion
    Function({
  Value<String> deviceId,
  Value<String> shopId,
  Value<String> userId,
  Value<AuthSessionState> sessionState,
  Value<int> lastActivityEpochMs,
  Value<int> authenticatedAtEpochMs,
  Value<int> updatedAtEpochMs,
  Value<int> rowid,
});

final class $$AuthSessionsTableReferences extends BaseReferences<
    _$EssyPosDatabase, $AuthSessionsTable, AuthSessionRow> {
  $$AuthSessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DevicesTable _deviceIdTable(_$EssyPosDatabase db) =>
      db.devices.createAlias(
          $_aliasNameGenerator(db.authSessions.deviceId, db.devices.id));

  $$DevicesTableProcessedTableManager get deviceId {
    final manager = $$DevicesTableTableManager($_db, $_db.devices)
        .filter((f) => f.id($_item.deviceId));
    final item = $_typedResult.readTableOrNull(_deviceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ShopsTable _shopIdTable(_$EssyPosDatabase db) => db.shops
      .createAlias($_aliasNameGenerator(db.authSessions.shopId, db.shops.id));

  $$ShopsTableProcessedTableManager get shopId {
    final manager = $$ShopsTableTableManager($_db, $_db.shops)
        .filter((f) => f.id($_item.shopId));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $UsersTable _userIdTable(_$EssyPosDatabase db) => db.users
      .createAlias($_aliasNameGenerator(db.authSessions.userId, db.users.id));

  $$UsersTableProcessedTableManager get userId {
    final manager = $$UsersTableTableManager($_db, $_db.users)
        .filter((f) => f.id($_item.userId));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$AuthSessionsTableFilterComposer
    extends Composer<_$EssyPosDatabase, $AuthSessionsTable> {
  $$AuthSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<AuthSessionState, AuthSessionState, String>
      get sessionState => $composableBuilder(
          column: $table.sessionState,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get lastActivityEpochMs => $composableBuilder(
      column: $table.lastActivityEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get authenticatedAtEpochMs => $composableBuilder(
      column: $table.authenticatedAtEpochMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnFilters(column));

  $$DevicesTableFilterComposer get deviceId {
    final $$DevicesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.deviceId,
        referencedTable: $db.devices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DevicesTableFilterComposer(
              $db: $db,
              $table: $db.devices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableFilterComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableFilterComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AuthSessionsTableOrderingComposer
    extends Composer<_$EssyPosDatabase, $AuthSessionsTable> {
  $$AuthSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sessionState => $composableBuilder(
      column: $table.sessionState,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastActivityEpochMs => $composableBuilder(
      column: $table.lastActivityEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get authenticatedAtEpochMs => $composableBuilder(
      column: $table.authenticatedAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs,
      builder: (column) => ColumnOrderings(column));

  $$DevicesTableOrderingComposer get deviceId {
    final $$DevicesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.deviceId,
        referencedTable: $db.devices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DevicesTableOrderingComposer(
              $db: $db,
              $table: $db.devices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableOrderingComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableOrderingComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AuthSessionsTableAnnotationComposer
    extends Composer<_$EssyPosDatabase, $AuthSessionsTable> {
  $$AuthSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<AuthSessionState, String> get sessionState =>
      $composableBuilder(
          column: $table.sessionState, builder: (column) => column);

  GeneratedColumn<int> get lastActivityEpochMs => $composableBuilder(
      column: $table.lastActivityEpochMs, builder: (column) => column);

  GeneratedColumn<int> get authenticatedAtEpochMs => $composableBuilder(
      column: $table.authenticatedAtEpochMs, builder: (column) => column);

  GeneratedColumn<int> get updatedAtEpochMs => $composableBuilder(
      column: $table.updatedAtEpochMs, builder: (column) => column);

  $$DevicesTableAnnotationComposer get deviceId {
    final $$DevicesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.deviceId,
        referencedTable: $db.devices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DevicesTableAnnotationComposer(
              $db: $db,
              $table: $db.devices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shopId,
        referencedTable: $db.shops,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShopsTableAnnotationComposer(
              $db: $db,
              $table: $db.shops,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableAnnotationComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AuthSessionsTableTableManager extends RootTableManager<
    _$EssyPosDatabase,
    $AuthSessionsTable,
    AuthSessionRow,
    $$AuthSessionsTableFilterComposer,
    $$AuthSessionsTableOrderingComposer,
    $$AuthSessionsTableAnnotationComposer,
    $$AuthSessionsTableCreateCompanionBuilder,
    $$AuthSessionsTableUpdateCompanionBuilder,
    (AuthSessionRow, $$AuthSessionsTableReferences),
    AuthSessionRow,
    PrefetchHooks Function({bool deviceId, bool shopId, bool userId})> {
  $$AuthSessionsTableTableManager(
      _$EssyPosDatabase db, $AuthSessionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuthSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuthSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuthSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> deviceId = const Value.absent(),
            Value<String> shopId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<AuthSessionState> sessionState = const Value.absent(),
            Value<int> lastActivityEpochMs = const Value.absent(),
            Value<int> authenticatedAtEpochMs = const Value.absent(),
            Value<int> updatedAtEpochMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AuthSessionsCompanion(
            deviceId: deviceId,
            shopId: shopId,
            userId: userId,
            sessionState: sessionState,
            lastActivityEpochMs: lastActivityEpochMs,
            authenticatedAtEpochMs: authenticatedAtEpochMs,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String deviceId,
            required String shopId,
            required String userId,
            required AuthSessionState sessionState,
            required int lastActivityEpochMs,
            required int authenticatedAtEpochMs,
            required int updatedAtEpochMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              AuthSessionsCompanion.insert(
            deviceId: deviceId,
            shopId: shopId,
            userId: userId,
            sessionState: sessionState,
            lastActivityEpochMs: lastActivityEpochMs,
            authenticatedAtEpochMs: authenticatedAtEpochMs,
            updatedAtEpochMs: updatedAtEpochMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$AuthSessionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {deviceId = false, shopId = false, userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (deviceId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.deviceId,
                    referencedTable:
                        $$AuthSessionsTableReferences._deviceIdTable(db),
                    referencedColumn:
                        $$AuthSessionsTableReferences._deviceIdTable(db).id,
                  ) as T;
                }
                if (shopId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.shopId,
                    referencedTable:
                        $$AuthSessionsTableReferences._shopIdTable(db),
                    referencedColumn:
                        $$AuthSessionsTableReferences._shopIdTable(db).id,
                  ) as T;
                }
                if (userId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.userId,
                    referencedTable:
                        $$AuthSessionsTableReferences._userIdTable(db),
                    referencedColumn:
                        $$AuthSessionsTableReferences._userIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$AuthSessionsTableProcessedTableManager = ProcessedTableManager<
    _$EssyPosDatabase,
    $AuthSessionsTable,
    AuthSessionRow,
    $$AuthSessionsTableFilterComposer,
    $$AuthSessionsTableOrderingComposer,
    $$AuthSessionsTableAnnotationComposer,
    $$AuthSessionsTableCreateCompanionBuilder,
    $$AuthSessionsTableUpdateCompanionBuilder,
    (AuthSessionRow, $$AuthSessionsTableReferences),
    AuthSessionRow,
    PrefetchHooks Function({bool deviceId, bool shopId, bool userId})>;

class $EssyPosDatabaseManager {
  final _$EssyPosDatabase _db;
  $EssyPosDatabaseManager(this._db);
  $$ShopsTableTableManager get shops =>
      $$ShopsTableTableManager(_db, _db.shops);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$ShopMembersTableTableManager get shopMembers =>
      $$ShopMembersTableTableManager(_db, _db.shopMembers);
  $$DevicesTableTableManager get devices =>
      $$DevicesTableTableManager(_db, _db.devices);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db, _db.customers);
  $$SalesTableTableManager get sales =>
      $$SalesTableTableManager(_db, _db.sales);
  $$SaleItemsTableTableManager get saleItems =>
      $$SaleItemsTableTableManager(_db, _db.saleItems);
  $$SaleRefundsTableTableManager get saleRefunds =>
      $$SaleRefundsTableTableManager(_db, _db.saleRefunds);
  $$SaleRefundItemsTableTableManager get saleRefundItems =>
      $$SaleRefundItemsTableTableManager(_db, _db.saleRefundItems);
  $$PaymentsTableTableManager get payments =>
      $$PaymentsTableTableManager(_db, _db.payments);
  $$StockMovementsTableTableManager get stockMovements =>
      $$StockMovementsTableTableManager(_db, _db.stockMovements);
  $$SyncEventsTableTableManager get syncEvents =>
      $$SyncEventsTableTableManager(_db, _db.syncEvents);
  $$DeviceSyncCursorsTableTableManager get deviceSyncCursors =>
      $$DeviceSyncCursorsTableTableManager(_db, _db.deviceSyncCursors);
  $$CartDraftItemsTableTableManager get cartDraftItems =>
      $$CartDraftItemsTableTableManager(_db, _db.cartDraftItems);
  $$CheckoutSessionsTableTableManager get checkoutSessions =>
      $$CheckoutSessionsTableTableManager(_db, _db.checkoutSessions);
  $$AuthSessionsTableTableManager get authSessions =>
      $$AuthSessionsTableTableManager(_db, _db.authSessions);
}
