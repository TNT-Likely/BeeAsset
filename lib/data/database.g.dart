// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AssetsTable extends Assets with TableInfo<$AssetsTable, Asset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
      'symbol', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _displayNameMeta =
      const VerificationMeta('displayName');
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
      'display_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<AssetCategory, String> category =
      GeneratedColumn<String>('category', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<AssetCategory>($AssetsTable.$convertercategory);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<String> quantity = GeneratedColumn<String>(
      'quantity', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _costPriceMeta =
      const VerificationMeta('costPrice');
  @override
  late final GeneratedColumn<String> costPrice = GeneratedColumn<String>(
      'cost_price', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _manualPriceMeta =
      const VerificationMeta('manualPrice');
  @override
  late final GeneratedColumn<String> manualPrice = GeneratedColumn<String>(
      'manual_price', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 3, maxTextLength: 8),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        symbol,
        displayName,
        category,
        quantity,
        costPrice,
        manualPrice,
        currency,
        notes,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assets';
  @override
  VerificationContext validateIntegrity(Insertable<Asset> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('symbol')) {
      context.handle(_symbolMeta,
          symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta));
    } else if (isInserting) {
      context.missing(_symbolMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
          _displayNameMeta,
          displayName.isAcceptableOrUnknown(
              data['display_name']!, _displayNameMeta));
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('cost_price')) {
      context.handle(_costPriceMeta,
          costPrice.isAcceptableOrUnknown(data['cost_price']!, _costPriceMeta));
    } else if (isInserting) {
      context.missing(_costPriceMeta);
    }
    if (data.containsKey('manual_price')) {
      context.handle(
          _manualPriceMeta,
          manualPrice.isAcceptableOrUnknown(
              data['manual_price']!, _manualPriceMeta));
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {symbol, category},
      ];
  @override
  Asset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Asset(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      symbol: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}symbol'])!,
      displayName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}display_name'])!,
      category: $AssetsTable.$convertercategory.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!),
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}quantity'])!,
      costPrice: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cost_price'])!,
      manualPrice: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}manual_price']),
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $AssetsTable createAlias(String alias) {
    return $AssetsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AssetCategory, String, String> $convertercategory =
      const EnumNameConverter<AssetCategory>(AssetCategory.values);
}

class Asset extends DataClass implements Insertable<Asset> {
  final int id;
  final String symbol;
  final String displayName;
  final AssetCategory category;
  final String quantity;
  final String costPrice;
  final String? manualPrice;
  final String currency;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Asset(
      {required this.id,
      required this.symbol,
      required this.displayName,
      required this.category,
      required this.quantity,
      required this.costPrice,
      this.manualPrice,
      required this.currency,
      this.notes,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['symbol'] = Variable<String>(symbol);
    map['display_name'] = Variable<String>(displayName);
    {
      map['category'] =
          Variable<String>($AssetsTable.$convertercategory.toSql(category));
    }
    map['quantity'] = Variable<String>(quantity);
    map['cost_price'] = Variable<String>(costPrice);
    if (!nullToAbsent || manualPrice != null) {
      map['manual_price'] = Variable<String>(manualPrice);
    }
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AssetsCompanion toCompanion(bool nullToAbsent) {
    return AssetsCompanion(
      id: Value(id),
      symbol: Value(symbol),
      displayName: Value(displayName),
      category: Value(category),
      quantity: Value(quantity),
      costPrice: Value(costPrice),
      manualPrice: manualPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(manualPrice),
      currency: Value(currency),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Asset.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Asset(
      id: serializer.fromJson<int>(json['id']),
      symbol: serializer.fromJson<String>(json['symbol']),
      displayName: serializer.fromJson<String>(json['displayName']),
      category: $AssetsTable.$convertercategory
          .fromJson(serializer.fromJson<String>(json['category'])),
      quantity: serializer.fromJson<String>(json['quantity']),
      costPrice: serializer.fromJson<String>(json['costPrice']),
      manualPrice: serializer.fromJson<String?>(json['manualPrice']),
      currency: serializer.fromJson<String>(json['currency']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'symbol': serializer.toJson<String>(symbol),
      'displayName': serializer.toJson<String>(displayName),
      'category': serializer
          .toJson<String>($AssetsTable.$convertercategory.toJson(category)),
      'quantity': serializer.toJson<String>(quantity),
      'costPrice': serializer.toJson<String>(costPrice),
      'manualPrice': serializer.toJson<String?>(manualPrice),
      'currency': serializer.toJson<String>(currency),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Asset copyWith(
          {int? id,
          String? symbol,
          String? displayName,
          AssetCategory? category,
          String? quantity,
          String? costPrice,
          Value<String?> manualPrice = const Value.absent(),
          String? currency,
          Value<String?> notes = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      Asset(
        id: id ?? this.id,
        symbol: symbol ?? this.symbol,
        displayName: displayName ?? this.displayName,
        category: category ?? this.category,
        quantity: quantity ?? this.quantity,
        costPrice: costPrice ?? this.costPrice,
        manualPrice: manualPrice.present ? manualPrice.value : this.manualPrice,
        currency: currency ?? this.currency,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Asset copyWithCompanion(AssetsCompanion data) {
    return Asset(
      id: data.id.present ? data.id.value : this.id,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      displayName:
          data.displayName.present ? data.displayName.value : this.displayName,
      category: data.category.present ? data.category.value : this.category,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      costPrice: data.costPrice.present ? data.costPrice.value : this.costPrice,
      manualPrice:
          data.manualPrice.present ? data.manualPrice.value : this.manualPrice,
      currency: data.currency.present ? data.currency.value : this.currency,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Asset(')
          ..write('id: $id, ')
          ..write('symbol: $symbol, ')
          ..write('displayName: $displayName, ')
          ..write('category: $category, ')
          ..write('quantity: $quantity, ')
          ..write('costPrice: $costPrice, ')
          ..write('manualPrice: $manualPrice, ')
          ..write('currency: $currency, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, symbol, displayName, category, quantity,
      costPrice, manualPrice, currency, notes, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Asset &&
          other.id == this.id &&
          other.symbol == this.symbol &&
          other.displayName == this.displayName &&
          other.category == this.category &&
          other.quantity == this.quantity &&
          other.costPrice == this.costPrice &&
          other.manualPrice == this.manualPrice &&
          other.currency == this.currency &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AssetsCompanion extends UpdateCompanion<Asset> {
  final Value<int> id;
  final Value<String> symbol;
  final Value<String> displayName;
  final Value<AssetCategory> category;
  final Value<String> quantity;
  final Value<String> costPrice;
  final Value<String?> manualPrice;
  final Value<String> currency;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const AssetsCompanion({
    this.id = const Value.absent(),
    this.symbol = const Value.absent(),
    this.displayName = const Value.absent(),
    this.category = const Value.absent(),
    this.quantity = const Value.absent(),
    this.costPrice = const Value.absent(),
    this.manualPrice = const Value.absent(),
    this.currency = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AssetsCompanion.insert({
    this.id = const Value.absent(),
    required String symbol,
    required String displayName,
    required AssetCategory category,
    required String quantity,
    required String costPrice,
    this.manualPrice = const Value.absent(),
    required String currency,
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  })  : symbol = Value(symbol),
        displayName = Value(displayName),
        category = Value(category),
        quantity = Value(quantity),
        costPrice = Value(costPrice),
        currency = Value(currency),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<Asset> custom({
    Expression<int>? id,
    Expression<String>? symbol,
    Expression<String>? displayName,
    Expression<String>? category,
    Expression<String>? quantity,
    Expression<String>? costPrice,
    Expression<String>? manualPrice,
    Expression<String>? currency,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (symbol != null) 'symbol': symbol,
      if (displayName != null) 'display_name': displayName,
      if (category != null) 'category': category,
      if (quantity != null) 'quantity': quantity,
      if (costPrice != null) 'cost_price': costPrice,
      if (manualPrice != null) 'manual_price': manualPrice,
      if (currency != null) 'currency': currency,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AssetsCompanion copyWith(
      {Value<int>? id,
      Value<String>? symbol,
      Value<String>? displayName,
      Value<AssetCategory>? category,
      Value<String>? quantity,
      Value<String>? costPrice,
      Value<String?>? manualPrice,
      Value<String>? currency,
      Value<String?>? notes,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return AssetsCompanion(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      displayName: displayName ?? this.displayName,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      costPrice: costPrice ?? this.costPrice,
      manualPrice: manualPrice ?? this.manualPrice,
      currency: currency ?? this.currency,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
          $AssetsTable.$convertercategory.toSql(category.value));
    }
    if (quantity.present) {
      map['quantity'] = Variable<String>(quantity.value);
    }
    if (costPrice.present) {
      map['cost_price'] = Variable<String>(costPrice.value);
    }
    if (manualPrice.present) {
      map['manual_price'] = Variable<String>(manualPrice.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetsCompanion(')
          ..write('id: $id, ')
          ..write('symbol: $symbol, ')
          ..write('displayName: $displayName, ')
          ..write('category: $category, ')
          ..write('quantity: $quantity, ')
          ..write('costPrice: $costPrice, ')
          ..write('manualPrice: $manualPrice, ')
          ..write('currency: $currency, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, Transaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _assetIdMeta =
      const VerificationMeta('assetId');
  @override
  late final GeneratedColumn<int> assetId = GeneratedColumn<int>(
      'asset_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES assets (id) ON DELETE CASCADE'));
  @override
  late final GeneratedColumnWithTypeConverter<TransactionType, String> type =
      GeneratedColumn<String>('type', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<TransactionType>($TransactionsTable.$convertertype);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<String> quantity = GeneratedColumn<String>(
      'quantity', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<String> price = GeneratedColumn<String>(
      'price', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<String> amount = GeneratedColumn<String>(
      'amount', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _feeMeta = const VerificationMeta('fee');
  @override
  late final GeneratedColumn<String> fee = GeneratedColumn<String>(
      'fee', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('0'));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, assetId, type, quantity, price, amount, fee, date, createdAt, notes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(Insertable<Transaction> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('asset_id')) {
      context.handle(_assetIdMeta,
          assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta));
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
          _priceMeta, price.isAcceptableOrUnknown(data['price']!, _priceMeta));
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('fee')) {
      context.handle(
          _feeMeta, fee.isAcceptableOrUnknown(data['fee']!, _feeMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Transaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transaction(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      assetId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}asset_id'])!,
      type: $TransactionsTable.$convertertype.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!),
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}quantity'])!,
      price: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}price'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}amount'])!,
      fee: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fee'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TransactionType, String, String> $convertertype =
      const EnumNameConverter<TransactionType>(TransactionType.values);
}

class Transaction extends DataClass implements Insertable<Transaction> {
  final int id;

  /// 外键 Assets.id。Asset 被删除时级联删除所有关联 transaction。
  final int assetId;
  final TransactionType type;
  final String quantity;
  final String price;
  final String amount;
  final String fee;
  final DateTime date;
  final DateTime createdAt;
  final String? notes;
  const Transaction(
      {required this.id,
      required this.assetId,
      required this.type,
      required this.quantity,
      required this.price,
      required this.amount,
      required this.fee,
      required this.date,
      required this.createdAt,
      this.notes});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['asset_id'] = Variable<int>(assetId);
    {
      map['type'] =
          Variable<String>($TransactionsTable.$convertertype.toSql(type));
    }
    map['quantity'] = Variable<String>(quantity);
    map['price'] = Variable<String>(price);
    map['amount'] = Variable<String>(amount);
    map['fee'] = Variable<String>(fee);
    map['date'] = Variable<DateTime>(date);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      assetId: Value(assetId),
      type: Value(type),
      quantity: Value(quantity),
      price: Value(price),
      amount: Value(amount),
      fee: Value(fee),
      date: Value(date),
      createdAt: Value(createdAt),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
    );
  }

  factory Transaction.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transaction(
      id: serializer.fromJson<int>(json['id']),
      assetId: serializer.fromJson<int>(json['assetId']),
      type: $TransactionsTable.$convertertype
          .fromJson(serializer.fromJson<String>(json['type'])),
      quantity: serializer.fromJson<String>(json['quantity']),
      price: serializer.fromJson<String>(json['price']),
      amount: serializer.fromJson<String>(json['amount']),
      fee: serializer.fromJson<String>(json['fee']),
      date: serializer.fromJson<DateTime>(json['date']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'assetId': serializer.toJson<int>(assetId),
      'type': serializer
          .toJson<String>($TransactionsTable.$convertertype.toJson(type)),
      'quantity': serializer.toJson<String>(quantity),
      'price': serializer.toJson<String>(price),
      'amount': serializer.toJson<String>(amount),
      'fee': serializer.toJson<String>(fee),
      'date': serializer.toJson<DateTime>(date),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  Transaction copyWith(
          {int? id,
          int? assetId,
          TransactionType? type,
          String? quantity,
          String? price,
          String? amount,
          String? fee,
          DateTime? date,
          DateTime? createdAt,
          Value<String?> notes = const Value.absent()}) =>
      Transaction(
        id: id ?? this.id,
        assetId: assetId ?? this.assetId,
        type: type ?? this.type,
        quantity: quantity ?? this.quantity,
        price: price ?? this.price,
        amount: amount ?? this.amount,
        fee: fee ?? this.fee,
        date: date ?? this.date,
        createdAt: createdAt ?? this.createdAt,
        notes: notes.present ? notes.value : this.notes,
      );
  Transaction copyWithCompanion(TransactionsCompanion data) {
    return Transaction(
      id: data.id.present ? data.id.value : this.id,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      type: data.type.present ? data.type.value : this.type,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      price: data.price.present ? data.price.value : this.price,
      amount: data.amount.present ? data.amount.value : this.amount,
      fee: data.fee.present ? data.fee.value : this.fee,
      date: data.date.present ? data.date.value : this.date,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transaction(')
          ..write('id: $id, ')
          ..write('assetId: $assetId, ')
          ..write('type: $type, ')
          ..write('quantity: $quantity, ')
          ..write('price: $price, ')
          ..write('amount: $amount, ')
          ..write('fee: $fee, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, assetId, type, quantity, price, amount, fee, date, createdAt, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transaction &&
          other.id == this.id &&
          other.assetId == this.assetId &&
          other.type == this.type &&
          other.quantity == this.quantity &&
          other.price == this.price &&
          other.amount == this.amount &&
          other.fee == this.fee &&
          other.date == this.date &&
          other.createdAt == this.createdAt &&
          other.notes == this.notes);
}

class TransactionsCompanion extends UpdateCompanion<Transaction> {
  final Value<int> id;
  final Value<int> assetId;
  final Value<TransactionType> type;
  final Value<String> quantity;
  final Value<String> price;
  final Value<String> amount;
  final Value<String> fee;
  final Value<DateTime> date;
  final Value<DateTime> createdAt;
  final Value<String?> notes;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.assetId = const Value.absent(),
    this.type = const Value.absent(),
    this.quantity = const Value.absent(),
    this.price = const Value.absent(),
    this.amount = const Value.absent(),
    this.fee = const Value.absent(),
    this.date = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.notes = const Value.absent(),
  });
  TransactionsCompanion.insert({
    this.id = const Value.absent(),
    required int assetId,
    required TransactionType type,
    required String quantity,
    required String price,
    required String amount,
    this.fee = const Value.absent(),
    required DateTime date,
    required DateTime createdAt,
    this.notes = const Value.absent(),
  })  : assetId = Value(assetId),
        type = Value(type),
        quantity = Value(quantity),
        price = Value(price),
        amount = Value(amount),
        date = Value(date),
        createdAt = Value(createdAt);
  static Insertable<Transaction> custom({
    Expression<int>? id,
    Expression<int>? assetId,
    Expression<String>? type,
    Expression<String>? quantity,
    Expression<String>? price,
    Expression<String>? amount,
    Expression<String>? fee,
    Expression<DateTime>? date,
    Expression<DateTime>? createdAt,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (assetId != null) 'asset_id': assetId,
      if (type != null) 'type': type,
      if (quantity != null) 'quantity': quantity,
      if (price != null) 'price': price,
      if (amount != null) 'amount': amount,
      if (fee != null) 'fee': fee,
      if (date != null) 'date': date,
      if (createdAt != null) 'created_at': createdAt,
      if (notes != null) 'notes': notes,
    });
  }

  TransactionsCompanion copyWith(
      {Value<int>? id,
      Value<int>? assetId,
      Value<TransactionType>? type,
      Value<String>? quantity,
      Value<String>? price,
      Value<String>? amount,
      Value<String>? fee,
      Value<DateTime>? date,
      Value<DateTime>? createdAt,
      Value<String?>? notes}) {
    return TransactionsCompanion(
      id: id ?? this.id,
      assetId: assetId ?? this.assetId,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      amount: amount ?? this.amount,
      fee: fee ?? this.fee,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (assetId.present) {
      map['asset_id'] = Variable<int>(assetId.value);
    }
    if (type.present) {
      map['type'] =
          Variable<String>($TransactionsTable.$convertertype.toSql(type.value));
    }
    if (quantity.present) {
      map['quantity'] = Variable<String>(quantity.value);
    }
    if (price.present) {
      map['price'] = Variable<String>(price.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(amount.value);
    }
    if (fee.present) {
      map['fee'] = Variable<String>(fee.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('assetId: $assetId, ')
          ..write('type: $type, ')
          ..write('quantity: $quantity, ')
          ..write('price: $price, ')
          ..write('amount: $amount, ')
          ..write('fee: $fee, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _themeMeta = const VerificationMeta('theme');
  @override
  late final GeneratedColumn<String> theme = GeneratedColumn<String>(
      'theme', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('system'));
  static const VerificationMeta _accentPaletteMeta =
      const VerificationMeta('accentPalette');
  @override
  late final GeneratedColumn<String> accentPalette = GeneratedColumn<String>(
      'accent_palette', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('honey'));
  static const VerificationMeta _languageMeta =
      const VerificationMeta('language');
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
      'language', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('en'));
  static const VerificationMeta _baseCurrencyMeta =
      const VerificationMeta('baseCurrency');
  @override
  late final GeneratedColumn<String> baseCurrency = GeneratedColumn<String>(
      'base_currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('CNY'));
  static const VerificationMeta _priceColorSchemeMeta =
      const VerificationMeta('priceColorScheme');
  @override
  late final GeneratedColumn<String> priceColorScheme = GeneratedColumn<String>(
      'price_color_scheme', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('follow_locale'));
  static const VerificationMeta _appLockEnabledMeta =
      const VerificationMeta('appLockEnabled');
  @override
  late final GeneratedColumn<bool> appLockEnabled = GeneratedColumn<bool>(
      'app_lock_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("app_lock_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _autoBackupEnabledMeta =
      const VerificationMeta('autoBackupEnabled');
  @override
  late final GeneratedColumn<bool> autoBackupEnabled = GeneratedColumn<bool>(
      'auto_backup_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("auto_backup_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _backupDirectoryMeta =
      const VerificationMeta('backupDirectory');
  @override
  late final GeneratedColumn<String> backupDirectory = GeneratedColumn<String>(
      'backup_directory', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastBackupAtMeta =
      const VerificationMeta('lastBackupAt');
  @override
  late final GeneratedColumn<DateTime> lastBackupAt = GeneratedColumn<DateTime>(
      'last_backup_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
      'onboarding_completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("onboarding_completed" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _disclaimerAcknowledgedMeta =
      const VerificationMeta('disclaimerAcknowledged');
  @override
  late final GeneratedColumn<bool> disclaimerAcknowledged =
      GeneratedColumn<bool>('disclaimer_acknowledged', aliasedName, false,
          type: DriftSqlType.bool,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("disclaimer_acknowledged" IN (0, 1))'),
          defaultValue: const Constant(false));
  static const VerificationMeta _dashboardRangeMeta =
      const VerificationMeta('dashboardRange');
  @override
  late final GeneratedColumn<String> dashboardRange = GeneratedColumn<String>(
      'dashboard_range', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _quoteGatewayUrlMeta =
      const VerificationMeta('quoteGatewayUrl');
  @override
  late final GeneratedColumn<String> quoteGatewayUrl = GeneratedColumn<String>(
      'quote_gateway_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        theme,
        accentPalette,
        language,
        baseCurrency,
        priceColorScheme,
        appLockEnabled,
        autoBackupEnabled,
        backupDirectory,
        lastBackupAt,
        onboardingCompleted,
        disclaimerAcknowledged,
        dashboardRange,
        quoteGatewayUrl
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
      Insertable<AppSettingsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('theme')) {
      context.handle(
          _themeMeta, theme.isAcceptableOrUnknown(data['theme']!, _themeMeta));
    }
    if (data.containsKey('accent_palette')) {
      context.handle(
          _accentPaletteMeta,
          accentPalette.isAcceptableOrUnknown(
              data['accent_palette']!, _accentPaletteMeta));
    }
    if (data.containsKey('language')) {
      context.handle(_languageMeta,
          language.isAcceptableOrUnknown(data['language']!, _languageMeta));
    }
    if (data.containsKey('base_currency')) {
      context.handle(
          _baseCurrencyMeta,
          baseCurrency.isAcceptableOrUnknown(
              data['base_currency']!, _baseCurrencyMeta));
    }
    if (data.containsKey('price_color_scheme')) {
      context.handle(
          _priceColorSchemeMeta,
          priceColorScheme.isAcceptableOrUnknown(
              data['price_color_scheme']!, _priceColorSchemeMeta));
    }
    if (data.containsKey('app_lock_enabled')) {
      context.handle(
          _appLockEnabledMeta,
          appLockEnabled.isAcceptableOrUnknown(
              data['app_lock_enabled']!, _appLockEnabledMeta));
    }
    if (data.containsKey('auto_backup_enabled')) {
      context.handle(
          _autoBackupEnabledMeta,
          autoBackupEnabled.isAcceptableOrUnknown(
              data['auto_backup_enabled']!, _autoBackupEnabledMeta));
    }
    if (data.containsKey('backup_directory')) {
      context.handle(
          _backupDirectoryMeta,
          backupDirectory.isAcceptableOrUnknown(
              data['backup_directory']!, _backupDirectoryMeta));
    }
    if (data.containsKey('last_backup_at')) {
      context.handle(
          _lastBackupAtMeta,
          lastBackupAt.isAcceptableOrUnknown(
              data['last_backup_at']!, _lastBackupAtMeta));
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
          _onboardingCompletedMeta,
          onboardingCompleted.isAcceptableOrUnknown(
              data['onboarding_completed']!, _onboardingCompletedMeta));
    }
    if (data.containsKey('disclaimer_acknowledged')) {
      context.handle(
          _disclaimerAcknowledgedMeta,
          disclaimerAcknowledged.isAcceptableOrUnknown(
              data['disclaimer_acknowledged']!, _disclaimerAcknowledgedMeta));
    }
    if (data.containsKey('dashboard_range')) {
      context.handle(
          _dashboardRangeMeta,
          dashboardRange.isAcceptableOrUnknown(
              data['dashboard_range']!, _dashboardRangeMeta));
    }
    if (data.containsKey('quote_gateway_url')) {
      context.handle(
          _quoteGatewayUrlMeta,
          quoteGatewayUrl.isAcceptableOrUnknown(
              data['quote_gateway_url']!, _quoteGatewayUrlMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      theme: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}theme'])!,
      accentPalette: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}accent_palette'])!,
      language: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}language'])!,
      baseCurrency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}base_currency'])!,
      priceColorScheme: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}price_color_scheme'])!,
      appLockEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}app_lock_enabled'])!,
      autoBackupEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}auto_backup_enabled'])!,
      backupDirectory: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}backup_directory']),
      lastBackupAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_backup_at']),
      onboardingCompleted: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}onboarding_completed'])!,
      disclaimerAcknowledged: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}disclaimer_acknowledged'])!,
      dashboardRange: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}dashboard_range']),
      quoteGatewayUrl: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}quote_gateway_url']),
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class AppSettingsTableData extends DataClass
    implements Insertable<AppSettingsTableData> {
  final int id;
  final String theme;
  final String accentPalette;
  final String language;
  final String baseCurrency;

  /// 涨跌配色方案：`follow_locale` / `red_up_green_down` / `green_up_red_down`
  /// - follow_locale: zh_CN/zh_HK → 红涨绿跌；其他 → 绿涨红跌（默认）
  /// - red_up_green_down: 国内惯例
  /// - green_up_red_down: 欧美惯例
  final String priceColorScheme;
  final bool appLockEnabled;
  final bool autoBackupEnabled;
  final String? backupDirectory;
  final DateTime? lastBackupAt;
  final bool onboardingCompleted;
  final bool disclaimerAcknowledged;

  /// Dashboard 顶部时间周期选择（DashboardRange.name：w1/m1/m3/y1/all）。
  /// null 代表用户从未切过 → UI 默认 w1。冷启动持久化用。
  final String? dashboardRange;

  /// 用户自建的行情网关地址（Worker）。null = 用官方默认网关。
  /// 只存归一化之后的值（见 `core/utils/gateway_url.dart`）；读取方仍会再
  /// 归一化一次，万一规则变了或 debug 构建存的本地地址被带进正式版，会自动
  /// 回退到官方网关而不是发不出请求。
  final String? quoteGatewayUrl;
  const AppSettingsTableData(
      {required this.id,
      required this.theme,
      required this.accentPalette,
      required this.language,
      required this.baseCurrency,
      required this.priceColorScheme,
      required this.appLockEnabled,
      required this.autoBackupEnabled,
      this.backupDirectory,
      this.lastBackupAt,
      required this.onboardingCompleted,
      required this.disclaimerAcknowledged,
      this.dashboardRange,
      this.quoteGatewayUrl});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['theme'] = Variable<String>(theme);
    map['accent_palette'] = Variable<String>(accentPalette);
    map['language'] = Variable<String>(language);
    map['base_currency'] = Variable<String>(baseCurrency);
    map['price_color_scheme'] = Variable<String>(priceColorScheme);
    map['app_lock_enabled'] = Variable<bool>(appLockEnabled);
    map['auto_backup_enabled'] = Variable<bool>(autoBackupEnabled);
    if (!nullToAbsent || backupDirectory != null) {
      map['backup_directory'] = Variable<String>(backupDirectory);
    }
    if (!nullToAbsent || lastBackupAt != null) {
      map['last_backup_at'] = Variable<DateTime>(lastBackupAt);
    }
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    map['disclaimer_acknowledged'] = Variable<bool>(disclaimerAcknowledged);
    if (!nullToAbsent || dashboardRange != null) {
      map['dashboard_range'] = Variable<String>(dashboardRange);
    }
    if (!nullToAbsent || quoteGatewayUrl != null) {
      map['quote_gateway_url'] = Variable<String>(quoteGatewayUrl);
    }
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      id: Value(id),
      theme: Value(theme),
      accentPalette: Value(accentPalette),
      language: Value(language),
      baseCurrency: Value(baseCurrency),
      priceColorScheme: Value(priceColorScheme),
      appLockEnabled: Value(appLockEnabled),
      autoBackupEnabled: Value(autoBackupEnabled),
      backupDirectory: backupDirectory == null && nullToAbsent
          ? const Value.absent()
          : Value(backupDirectory),
      lastBackupAt: lastBackupAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastBackupAt),
      onboardingCompleted: Value(onboardingCompleted),
      disclaimerAcknowledged: Value(disclaimerAcknowledged),
      dashboardRange: dashboardRange == null && nullToAbsent
          ? const Value.absent()
          : Value(dashboardRange),
      quoteGatewayUrl: quoteGatewayUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(quoteGatewayUrl),
    );
  }

  factory AppSettingsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsTableData(
      id: serializer.fromJson<int>(json['id']),
      theme: serializer.fromJson<String>(json['theme']),
      accentPalette: serializer.fromJson<String>(json['accentPalette']),
      language: serializer.fromJson<String>(json['language']),
      baseCurrency: serializer.fromJson<String>(json['baseCurrency']),
      priceColorScheme: serializer.fromJson<String>(json['priceColorScheme']),
      appLockEnabled: serializer.fromJson<bool>(json['appLockEnabled']),
      autoBackupEnabled: serializer.fromJson<bool>(json['autoBackupEnabled']),
      backupDirectory: serializer.fromJson<String?>(json['backupDirectory']),
      lastBackupAt: serializer.fromJson<DateTime?>(json['lastBackupAt']),
      onboardingCompleted:
          serializer.fromJson<bool>(json['onboardingCompleted']),
      disclaimerAcknowledged:
          serializer.fromJson<bool>(json['disclaimerAcknowledged']),
      dashboardRange: serializer.fromJson<String?>(json['dashboardRange']),
      quoteGatewayUrl: serializer.fromJson<String?>(json['quoteGatewayUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'theme': serializer.toJson<String>(theme),
      'accentPalette': serializer.toJson<String>(accentPalette),
      'language': serializer.toJson<String>(language),
      'baseCurrency': serializer.toJson<String>(baseCurrency),
      'priceColorScheme': serializer.toJson<String>(priceColorScheme),
      'appLockEnabled': serializer.toJson<bool>(appLockEnabled),
      'autoBackupEnabled': serializer.toJson<bool>(autoBackupEnabled),
      'backupDirectory': serializer.toJson<String?>(backupDirectory),
      'lastBackupAt': serializer.toJson<DateTime?>(lastBackupAt),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
      'disclaimerAcknowledged': serializer.toJson<bool>(disclaimerAcknowledged),
      'dashboardRange': serializer.toJson<String?>(dashboardRange),
      'quoteGatewayUrl': serializer.toJson<String?>(quoteGatewayUrl),
    };
  }

  AppSettingsTableData copyWith(
          {int? id,
          String? theme,
          String? accentPalette,
          String? language,
          String? baseCurrency,
          String? priceColorScheme,
          bool? appLockEnabled,
          bool? autoBackupEnabled,
          Value<String?> backupDirectory = const Value.absent(),
          Value<DateTime?> lastBackupAt = const Value.absent(),
          bool? onboardingCompleted,
          bool? disclaimerAcknowledged,
          Value<String?> dashboardRange = const Value.absent(),
          Value<String?> quoteGatewayUrl = const Value.absent()}) =>
      AppSettingsTableData(
        id: id ?? this.id,
        theme: theme ?? this.theme,
        accentPalette: accentPalette ?? this.accentPalette,
        language: language ?? this.language,
        baseCurrency: baseCurrency ?? this.baseCurrency,
        priceColorScheme: priceColorScheme ?? this.priceColorScheme,
        appLockEnabled: appLockEnabled ?? this.appLockEnabled,
        autoBackupEnabled: autoBackupEnabled ?? this.autoBackupEnabled,
        backupDirectory: backupDirectory.present
            ? backupDirectory.value
            : this.backupDirectory,
        lastBackupAt:
            lastBackupAt.present ? lastBackupAt.value : this.lastBackupAt,
        onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
        disclaimerAcknowledged:
            disclaimerAcknowledged ?? this.disclaimerAcknowledged,
        dashboardRange:
            dashboardRange.present ? dashboardRange.value : this.dashboardRange,
        quoteGatewayUrl: quoteGatewayUrl.present
            ? quoteGatewayUrl.value
            : this.quoteGatewayUrl,
      );
  AppSettingsTableData copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSettingsTableData(
      id: data.id.present ? data.id.value : this.id,
      theme: data.theme.present ? data.theme.value : this.theme,
      accentPalette: data.accentPalette.present
          ? data.accentPalette.value
          : this.accentPalette,
      language: data.language.present ? data.language.value : this.language,
      baseCurrency: data.baseCurrency.present
          ? data.baseCurrency.value
          : this.baseCurrency,
      priceColorScheme: data.priceColorScheme.present
          ? data.priceColorScheme.value
          : this.priceColorScheme,
      appLockEnabled: data.appLockEnabled.present
          ? data.appLockEnabled.value
          : this.appLockEnabled,
      autoBackupEnabled: data.autoBackupEnabled.present
          ? data.autoBackupEnabled.value
          : this.autoBackupEnabled,
      backupDirectory: data.backupDirectory.present
          ? data.backupDirectory.value
          : this.backupDirectory,
      lastBackupAt: data.lastBackupAt.present
          ? data.lastBackupAt.value
          : this.lastBackupAt,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
      disclaimerAcknowledged: data.disclaimerAcknowledged.present
          ? data.disclaimerAcknowledged.value
          : this.disclaimerAcknowledged,
      dashboardRange: data.dashboardRange.present
          ? data.dashboardRange.value
          : this.dashboardRange,
      quoteGatewayUrl: data.quoteGatewayUrl.present
          ? data.quoteGatewayUrl.value
          : this.quoteGatewayUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableData(')
          ..write('id: $id, ')
          ..write('theme: $theme, ')
          ..write('accentPalette: $accentPalette, ')
          ..write('language: $language, ')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('priceColorScheme: $priceColorScheme, ')
          ..write('appLockEnabled: $appLockEnabled, ')
          ..write('autoBackupEnabled: $autoBackupEnabled, ')
          ..write('backupDirectory: $backupDirectory, ')
          ..write('lastBackupAt: $lastBackupAt, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('disclaimerAcknowledged: $disclaimerAcknowledged, ')
          ..write('dashboardRange: $dashboardRange, ')
          ..write('quoteGatewayUrl: $quoteGatewayUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      theme,
      accentPalette,
      language,
      baseCurrency,
      priceColorScheme,
      appLockEnabled,
      autoBackupEnabled,
      backupDirectory,
      lastBackupAt,
      onboardingCompleted,
      disclaimerAcknowledged,
      dashboardRange,
      quoteGatewayUrl);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsTableData &&
          other.id == this.id &&
          other.theme == this.theme &&
          other.accentPalette == this.accentPalette &&
          other.language == this.language &&
          other.baseCurrency == this.baseCurrency &&
          other.priceColorScheme == this.priceColorScheme &&
          other.appLockEnabled == this.appLockEnabled &&
          other.autoBackupEnabled == this.autoBackupEnabled &&
          other.backupDirectory == this.backupDirectory &&
          other.lastBackupAt == this.lastBackupAt &&
          other.onboardingCompleted == this.onboardingCompleted &&
          other.disclaimerAcknowledged == this.disclaimerAcknowledged &&
          other.dashboardRange == this.dashboardRange &&
          other.quoteGatewayUrl == this.quoteGatewayUrl);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettingsTableData> {
  final Value<int> id;
  final Value<String> theme;
  final Value<String> accentPalette;
  final Value<String> language;
  final Value<String> baseCurrency;
  final Value<String> priceColorScheme;
  final Value<bool> appLockEnabled;
  final Value<bool> autoBackupEnabled;
  final Value<String?> backupDirectory;
  final Value<DateTime?> lastBackupAt;
  final Value<bool> onboardingCompleted;
  final Value<bool> disclaimerAcknowledged;
  final Value<String?> dashboardRange;
  final Value<String?> quoteGatewayUrl;
  const AppSettingsTableCompanion({
    this.id = const Value.absent(),
    this.theme = const Value.absent(),
    this.accentPalette = const Value.absent(),
    this.language = const Value.absent(),
    this.baseCurrency = const Value.absent(),
    this.priceColorScheme = const Value.absent(),
    this.appLockEnabled = const Value.absent(),
    this.autoBackupEnabled = const Value.absent(),
    this.backupDirectory = const Value.absent(),
    this.lastBackupAt = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.disclaimerAcknowledged = const Value.absent(),
    this.dashboardRange = const Value.absent(),
    this.quoteGatewayUrl = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    this.theme = const Value.absent(),
    this.accentPalette = const Value.absent(),
    this.language = const Value.absent(),
    this.baseCurrency = const Value.absent(),
    this.priceColorScheme = const Value.absent(),
    this.appLockEnabled = const Value.absent(),
    this.autoBackupEnabled = const Value.absent(),
    this.backupDirectory = const Value.absent(),
    this.lastBackupAt = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.disclaimerAcknowledged = const Value.absent(),
    this.dashboardRange = const Value.absent(),
    this.quoteGatewayUrl = const Value.absent(),
  });
  static Insertable<AppSettingsTableData> custom({
    Expression<int>? id,
    Expression<String>? theme,
    Expression<String>? accentPalette,
    Expression<String>? language,
    Expression<String>? baseCurrency,
    Expression<String>? priceColorScheme,
    Expression<bool>? appLockEnabled,
    Expression<bool>? autoBackupEnabled,
    Expression<String>? backupDirectory,
    Expression<DateTime>? lastBackupAt,
    Expression<bool>? onboardingCompleted,
    Expression<bool>? disclaimerAcknowledged,
    Expression<String>? dashboardRange,
    Expression<String>? quoteGatewayUrl,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (theme != null) 'theme': theme,
      if (accentPalette != null) 'accent_palette': accentPalette,
      if (language != null) 'language': language,
      if (baseCurrency != null) 'base_currency': baseCurrency,
      if (priceColorScheme != null) 'price_color_scheme': priceColorScheme,
      if (appLockEnabled != null) 'app_lock_enabled': appLockEnabled,
      if (autoBackupEnabled != null) 'auto_backup_enabled': autoBackupEnabled,
      if (backupDirectory != null) 'backup_directory': backupDirectory,
      if (lastBackupAt != null) 'last_backup_at': lastBackupAt,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
      if (disclaimerAcknowledged != null)
        'disclaimer_acknowledged': disclaimerAcknowledged,
      if (dashboardRange != null) 'dashboard_range': dashboardRange,
      if (quoteGatewayUrl != null) 'quote_gateway_url': quoteGatewayUrl,
    });
  }

  AppSettingsTableCompanion copyWith(
      {Value<int>? id,
      Value<String>? theme,
      Value<String>? accentPalette,
      Value<String>? language,
      Value<String>? baseCurrency,
      Value<String>? priceColorScheme,
      Value<bool>? appLockEnabled,
      Value<bool>? autoBackupEnabled,
      Value<String?>? backupDirectory,
      Value<DateTime?>? lastBackupAt,
      Value<bool>? onboardingCompleted,
      Value<bool>? disclaimerAcknowledged,
      Value<String?>? dashboardRange,
      Value<String?>? quoteGatewayUrl}) {
    return AppSettingsTableCompanion(
      id: id ?? this.id,
      theme: theme ?? this.theme,
      accentPalette: accentPalette ?? this.accentPalette,
      language: language ?? this.language,
      baseCurrency: baseCurrency ?? this.baseCurrency,
      priceColorScheme: priceColorScheme ?? this.priceColorScheme,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      autoBackupEnabled: autoBackupEnabled ?? this.autoBackupEnabled,
      backupDirectory: backupDirectory ?? this.backupDirectory,
      lastBackupAt: lastBackupAt ?? this.lastBackupAt,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      disclaimerAcknowledged:
          disclaimerAcknowledged ?? this.disclaimerAcknowledged,
      dashboardRange: dashboardRange ?? this.dashboardRange,
      quoteGatewayUrl: quoteGatewayUrl ?? this.quoteGatewayUrl,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (theme.present) {
      map['theme'] = Variable<String>(theme.value);
    }
    if (accentPalette.present) {
      map['accent_palette'] = Variable<String>(accentPalette.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (baseCurrency.present) {
      map['base_currency'] = Variable<String>(baseCurrency.value);
    }
    if (priceColorScheme.present) {
      map['price_color_scheme'] = Variable<String>(priceColorScheme.value);
    }
    if (appLockEnabled.present) {
      map['app_lock_enabled'] = Variable<bool>(appLockEnabled.value);
    }
    if (autoBackupEnabled.present) {
      map['auto_backup_enabled'] = Variable<bool>(autoBackupEnabled.value);
    }
    if (backupDirectory.present) {
      map['backup_directory'] = Variable<String>(backupDirectory.value);
    }
    if (lastBackupAt.present) {
      map['last_backup_at'] = Variable<DateTime>(lastBackupAt.value);
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    if (disclaimerAcknowledged.present) {
      map['disclaimer_acknowledged'] =
          Variable<bool>(disclaimerAcknowledged.value);
    }
    if (dashboardRange.present) {
      map['dashboard_range'] = Variable<String>(dashboardRange.value);
    }
    if (quoteGatewayUrl.present) {
      map['quote_gateway_url'] = Variable<String>(quoteGatewayUrl.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('theme: $theme, ')
          ..write('accentPalette: $accentPalette, ')
          ..write('language: $language, ')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('priceColorScheme: $priceColorScheme, ')
          ..write('appLockEnabled: $appLockEnabled, ')
          ..write('autoBackupEnabled: $autoBackupEnabled, ')
          ..write('backupDirectory: $backupDirectory, ')
          ..write('lastBackupAt: $lastBackupAt, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('disclaimerAcknowledged: $disclaimerAcknowledged, ')
          ..write('dashboardRange: $dashboardRange, ')
          ..write('quoteGatewayUrl: $quoteGatewayUrl')
          ..write(')'))
        .toString();
  }
}

class $PriceCachesTable extends PriceCaches
    with TableInfo<$PriceCachesTable, PriceCache> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PriceCachesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
      'symbol', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<AssetCategory, String> category =
      GeneratedColumn<String>('category', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<AssetCategory>($PriceCachesTable.$convertercategory);
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<String> price = GeneratedColumn<String>(
      'price', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 3, maxTextLength: 8),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _dayChangePercentMeta =
      const VerificationMeta('dayChangePercent');
  @override
  late final GeneratedColumn<String> dayChangePercent = GeneratedColumn<String>(
      'day_change_percent', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _fetchedAtMeta =
      const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
      'fetched_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<PriceSource, String> source =
      GeneratedColumn<String>('source', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<PriceSource>($PriceCachesTable.$convertersource);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        symbol,
        category,
        price,
        currency,
        dayChangePercent,
        fetchedAt,
        source
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'price_caches';
  @override
  VerificationContext validateIntegrity(Insertable<PriceCache> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('symbol')) {
      context.handle(_symbolMeta,
          symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta));
    } else if (isInserting) {
      context.missing(_symbolMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
          _priceMeta, price.isAcceptableOrUnknown(data['price']!, _priceMeta));
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('day_change_percent')) {
      context.handle(
          _dayChangePercentMeta,
          dayChangePercent.isAcceptableOrUnknown(
              data['day_change_percent']!, _dayChangePercentMeta));
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta,
          fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {symbol, category},
      ];
  @override
  PriceCache map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceCache(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      symbol: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}symbol'])!,
      category: $PriceCachesTable.$convertercategory.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!),
      price: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}price'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      dayChangePercent: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}day_change_percent']),
      fetchedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}fetched_at'])!,
      source: $PriceCachesTable.$convertersource.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!),
    );
  }

  @override
  $PriceCachesTable createAlias(String alias) {
    return $PriceCachesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AssetCategory, String, String> $convertercategory =
      const EnumNameConverter<AssetCategory>(AssetCategory.values);
  static JsonTypeConverter2<PriceSource, String, String> $convertersource =
      const EnumNameConverter<PriceSource>(PriceSource.values);
}

class PriceCache extends DataClass implements Insertable<PriceCache> {
  final int id;
  final String symbol;
  final AssetCategory category;
  final String price;
  final String currency;
  final String? dayChangePercent;
  final DateTime fetchedAt;
  final PriceSource source;
  const PriceCache(
      {required this.id,
      required this.symbol,
      required this.category,
      required this.price,
      required this.currency,
      this.dayChangePercent,
      required this.fetchedAt,
      required this.source});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['symbol'] = Variable<String>(symbol);
    {
      map['category'] = Variable<String>(
          $PriceCachesTable.$convertercategory.toSql(category));
    }
    map['price'] = Variable<String>(price);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || dayChangePercent != null) {
      map['day_change_percent'] = Variable<String>(dayChangePercent);
    }
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    {
      map['source'] =
          Variable<String>($PriceCachesTable.$convertersource.toSql(source));
    }
    return map;
  }

  PriceCachesCompanion toCompanion(bool nullToAbsent) {
    return PriceCachesCompanion(
      id: Value(id),
      symbol: Value(symbol),
      category: Value(category),
      price: Value(price),
      currency: Value(currency),
      dayChangePercent: dayChangePercent == null && nullToAbsent
          ? const Value.absent()
          : Value(dayChangePercent),
      fetchedAt: Value(fetchedAt),
      source: Value(source),
    );
  }

  factory PriceCache.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceCache(
      id: serializer.fromJson<int>(json['id']),
      symbol: serializer.fromJson<String>(json['symbol']),
      category: $PriceCachesTable.$convertercategory
          .fromJson(serializer.fromJson<String>(json['category'])),
      price: serializer.fromJson<String>(json['price']),
      currency: serializer.fromJson<String>(json['currency']),
      dayChangePercent: serializer.fromJson<String?>(json['dayChangePercent']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
      source: $PriceCachesTable.$convertersource
          .fromJson(serializer.fromJson<String>(json['source'])),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'symbol': serializer.toJson<String>(symbol),
      'category': serializer.toJson<String>(
          $PriceCachesTable.$convertercategory.toJson(category)),
      'price': serializer.toJson<String>(price),
      'currency': serializer.toJson<String>(currency),
      'dayChangePercent': serializer.toJson<String?>(dayChangePercent),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
      'source': serializer
          .toJson<String>($PriceCachesTable.$convertersource.toJson(source)),
    };
  }

  PriceCache copyWith(
          {int? id,
          String? symbol,
          AssetCategory? category,
          String? price,
          String? currency,
          Value<String?> dayChangePercent = const Value.absent(),
          DateTime? fetchedAt,
          PriceSource? source}) =>
      PriceCache(
        id: id ?? this.id,
        symbol: symbol ?? this.symbol,
        category: category ?? this.category,
        price: price ?? this.price,
        currency: currency ?? this.currency,
        dayChangePercent: dayChangePercent.present
            ? dayChangePercent.value
            : this.dayChangePercent,
        fetchedAt: fetchedAt ?? this.fetchedAt,
        source: source ?? this.source,
      );
  PriceCache copyWithCompanion(PriceCachesCompanion data) {
    return PriceCache(
      id: data.id.present ? data.id.value : this.id,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      category: data.category.present ? data.category.value : this.category,
      price: data.price.present ? data.price.value : this.price,
      currency: data.currency.present ? data.currency.value : this.currency,
      dayChangePercent: data.dayChangePercent.present
          ? data.dayChangePercent.value
          : this.dayChangePercent,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceCache(')
          ..write('id: $id, ')
          ..write('symbol: $symbol, ')
          ..write('category: $category, ')
          ..write('price: $price, ')
          ..write('currency: $currency, ')
          ..write('dayChangePercent: $dayChangePercent, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, symbol, category, price, currency,
      dayChangePercent, fetchedAt, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceCache &&
          other.id == this.id &&
          other.symbol == this.symbol &&
          other.category == this.category &&
          other.price == this.price &&
          other.currency == this.currency &&
          other.dayChangePercent == this.dayChangePercent &&
          other.fetchedAt == this.fetchedAt &&
          other.source == this.source);
}

class PriceCachesCompanion extends UpdateCompanion<PriceCache> {
  final Value<int> id;
  final Value<String> symbol;
  final Value<AssetCategory> category;
  final Value<String> price;
  final Value<String> currency;
  final Value<String?> dayChangePercent;
  final Value<DateTime> fetchedAt;
  final Value<PriceSource> source;
  const PriceCachesCompanion({
    this.id = const Value.absent(),
    this.symbol = const Value.absent(),
    this.category = const Value.absent(),
    this.price = const Value.absent(),
    this.currency = const Value.absent(),
    this.dayChangePercent = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.source = const Value.absent(),
  });
  PriceCachesCompanion.insert({
    this.id = const Value.absent(),
    required String symbol,
    required AssetCategory category,
    required String price,
    required String currency,
    this.dayChangePercent = const Value.absent(),
    required DateTime fetchedAt,
    required PriceSource source,
  })  : symbol = Value(symbol),
        category = Value(category),
        price = Value(price),
        currency = Value(currency),
        fetchedAt = Value(fetchedAt),
        source = Value(source);
  static Insertable<PriceCache> custom({
    Expression<int>? id,
    Expression<String>? symbol,
    Expression<String>? category,
    Expression<String>? price,
    Expression<String>? currency,
    Expression<String>? dayChangePercent,
    Expression<DateTime>? fetchedAt,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (symbol != null) 'symbol': symbol,
      if (category != null) 'category': category,
      if (price != null) 'price': price,
      if (currency != null) 'currency': currency,
      if (dayChangePercent != null) 'day_change_percent': dayChangePercent,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (source != null) 'source': source,
    });
  }

  PriceCachesCompanion copyWith(
      {Value<int>? id,
      Value<String>? symbol,
      Value<AssetCategory>? category,
      Value<String>? price,
      Value<String>? currency,
      Value<String?>? dayChangePercent,
      Value<DateTime>? fetchedAt,
      Value<PriceSource>? source}) {
    return PriceCachesCompanion(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      category: category ?? this.category,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      dayChangePercent: dayChangePercent ?? this.dayChangePercent,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      source: source ?? this.source,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
          $PriceCachesTable.$convertercategory.toSql(category.value));
    }
    if (price.present) {
      map['price'] = Variable<String>(price.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (dayChangePercent.present) {
      map['day_change_percent'] = Variable<String>(dayChangePercent.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
          $PriceCachesTable.$convertersource.toSql(source.value));
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PriceCachesCompanion(')
          ..write('id: $id, ')
          ..write('symbol: $symbol, ')
          ..write('category: $category, ')
          ..write('price: $price, ')
          ..write('currency: $currency, ')
          ..write('dayChangePercent: $dayChangePercent, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

class $PortfolioSnapshotsTable extends PortfolioSnapshots
    with TableInfo<$PortfolioSnapshotsTable, PortfolioSnapshot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PortfolioSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _totalValueMeta =
      const VerificationMeta('totalValue');
  @override
  late final GeneratedColumn<String> totalValue = GeneratedColumn<String>(
      'total_value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _totalCostMeta =
      const VerificationMeta('totalCost');
  @override
  late final GeneratedColumn<String> totalCost = GeneratedColumn<String>(
      'total_cost', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _baseCurrencyMeta =
      const VerificationMeta('baseCurrency');
  @override
  late final GeneratedColumn<String> baseCurrency = GeneratedColumn<String>(
      'base_currency', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 3, maxTextLength: 8),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _holdingCountMeta =
      const VerificationMeta('holdingCount');
  @override
  late final GeneratedColumn<int> holdingCount = GeneratedColumn<int>(
      'holding_count', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, date, totalValue, totalCost, baseCurrency, holdingCount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'portfolio_snapshots';
  @override
  VerificationContext validateIntegrity(Insertable<PortfolioSnapshot> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('total_value')) {
      context.handle(
          _totalValueMeta,
          totalValue.isAcceptableOrUnknown(
              data['total_value']!, _totalValueMeta));
    } else if (isInserting) {
      context.missing(_totalValueMeta);
    }
    if (data.containsKey('total_cost')) {
      context.handle(_totalCostMeta,
          totalCost.isAcceptableOrUnknown(data['total_cost']!, _totalCostMeta));
    } else if (isInserting) {
      context.missing(_totalCostMeta);
    }
    if (data.containsKey('base_currency')) {
      context.handle(
          _baseCurrencyMeta,
          baseCurrency.isAcceptableOrUnknown(
              data['base_currency']!, _baseCurrencyMeta));
    } else if (isInserting) {
      context.missing(_baseCurrencyMeta);
    }
    if (data.containsKey('holding_count')) {
      context.handle(
          _holdingCountMeta,
          holdingCount.isAcceptableOrUnknown(
              data['holding_count']!, _holdingCountMeta));
    } else if (isInserting) {
      context.missing(_holdingCountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PortfolioSnapshot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PortfolioSnapshot(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      totalValue: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}total_value'])!,
      totalCost: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}total_cost'])!,
      baseCurrency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}base_currency'])!,
      holdingCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}holding_count'])!,
    );
  }

  @override
  $PortfolioSnapshotsTable createAlias(String alias) {
    return $PortfolioSnapshotsTable(attachedDatabase, alias);
  }
}

class PortfolioSnapshot extends DataClass
    implements Insertable<PortfolioSnapshot> {
  final int id;

  /// 快照日期（截断到 00:00 本地时间）。每天唯一。
  final DateTime date;

  /// 折算到 baseCurrency 的总市值（quote 缺时回退到 cost basis）。Decimal 字符串。
  final String totalValue;

  /// 折算到 baseCurrency 的总成本。Decimal 字符串。
  final String totalCost;

  /// 写入这条 snapshot 时的主货币。后续主货币切换时 UI 用 FX 换算。
  final String baseCurrency;

  /// 持仓数（诊断用，方便排查"为什么这一天数值跳变"）。
  final int holdingCount;
  const PortfolioSnapshot(
      {required this.id,
      required this.date,
      required this.totalValue,
      required this.totalCost,
      required this.baseCurrency,
      required this.holdingCount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    map['total_value'] = Variable<String>(totalValue);
    map['total_cost'] = Variable<String>(totalCost);
    map['base_currency'] = Variable<String>(baseCurrency);
    map['holding_count'] = Variable<int>(holdingCount);
    return map;
  }

  PortfolioSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return PortfolioSnapshotsCompanion(
      id: Value(id),
      date: Value(date),
      totalValue: Value(totalValue),
      totalCost: Value(totalCost),
      baseCurrency: Value(baseCurrency),
      holdingCount: Value(holdingCount),
    );
  }

  factory PortfolioSnapshot.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PortfolioSnapshot(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      totalValue: serializer.fromJson<String>(json['totalValue']),
      totalCost: serializer.fromJson<String>(json['totalCost']),
      baseCurrency: serializer.fromJson<String>(json['baseCurrency']),
      holdingCount: serializer.fromJson<int>(json['holdingCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'totalValue': serializer.toJson<String>(totalValue),
      'totalCost': serializer.toJson<String>(totalCost),
      'baseCurrency': serializer.toJson<String>(baseCurrency),
      'holdingCount': serializer.toJson<int>(holdingCount),
    };
  }

  PortfolioSnapshot copyWith(
          {int? id,
          DateTime? date,
          String? totalValue,
          String? totalCost,
          String? baseCurrency,
          int? holdingCount}) =>
      PortfolioSnapshot(
        id: id ?? this.id,
        date: date ?? this.date,
        totalValue: totalValue ?? this.totalValue,
        totalCost: totalCost ?? this.totalCost,
        baseCurrency: baseCurrency ?? this.baseCurrency,
        holdingCount: holdingCount ?? this.holdingCount,
      );
  PortfolioSnapshot copyWithCompanion(PortfolioSnapshotsCompanion data) {
    return PortfolioSnapshot(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      totalValue:
          data.totalValue.present ? data.totalValue.value : this.totalValue,
      totalCost: data.totalCost.present ? data.totalCost.value : this.totalCost,
      baseCurrency: data.baseCurrency.present
          ? data.baseCurrency.value
          : this.baseCurrency,
      holdingCount: data.holdingCount.present
          ? data.holdingCount.value
          : this.holdingCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PortfolioSnapshot(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('totalValue: $totalValue, ')
          ..write('totalCost: $totalCost, ')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('holdingCount: $holdingCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, date, totalValue, totalCost, baseCurrency, holdingCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PortfolioSnapshot &&
          other.id == this.id &&
          other.date == this.date &&
          other.totalValue == this.totalValue &&
          other.totalCost == this.totalCost &&
          other.baseCurrency == this.baseCurrency &&
          other.holdingCount == this.holdingCount);
}

class PortfolioSnapshotsCompanion extends UpdateCompanion<PortfolioSnapshot> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<String> totalValue;
  final Value<String> totalCost;
  final Value<String> baseCurrency;
  final Value<int> holdingCount;
  const PortfolioSnapshotsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.totalValue = const Value.absent(),
    this.totalCost = const Value.absent(),
    this.baseCurrency = const Value.absent(),
    this.holdingCount = const Value.absent(),
  });
  PortfolioSnapshotsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime date,
    required String totalValue,
    required String totalCost,
    required String baseCurrency,
    required int holdingCount,
  })  : date = Value(date),
        totalValue = Value(totalValue),
        totalCost = Value(totalCost),
        baseCurrency = Value(baseCurrency),
        holdingCount = Value(holdingCount);
  static Insertable<PortfolioSnapshot> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<String>? totalValue,
    Expression<String>? totalCost,
    Expression<String>? baseCurrency,
    Expression<int>? holdingCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (totalValue != null) 'total_value': totalValue,
      if (totalCost != null) 'total_cost': totalCost,
      if (baseCurrency != null) 'base_currency': baseCurrency,
      if (holdingCount != null) 'holding_count': holdingCount,
    });
  }

  PortfolioSnapshotsCompanion copyWith(
      {Value<int>? id,
      Value<DateTime>? date,
      Value<String>? totalValue,
      Value<String>? totalCost,
      Value<String>? baseCurrency,
      Value<int>? holdingCount}) {
    return PortfolioSnapshotsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      totalValue: totalValue ?? this.totalValue,
      totalCost: totalCost ?? this.totalCost,
      baseCurrency: baseCurrency ?? this.baseCurrency,
      holdingCount: holdingCount ?? this.holdingCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (totalValue.present) {
      map['total_value'] = Variable<String>(totalValue.value);
    }
    if (totalCost.present) {
      map['total_cost'] = Variable<String>(totalCost.value);
    }
    if (baseCurrency.present) {
      map['base_currency'] = Variable<String>(baseCurrency.value);
    }
    if (holdingCount.present) {
      map['holding_count'] = Variable<int>(holdingCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PortfolioSnapshotsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('totalValue: $totalValue, ')
          ..write('totalCost: $totalCost, ')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('holdingCount: $holdingCount')
          ..write(')'))
        .toString();
  }
}

class $AllocationTargetsTable extends AllocationTargets
    with TableInfo<$AllocationTargetsTable, AllocationTarget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AllocationTargetsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<AssetCategory, String> category =
      GeneratedColumn<String>('category', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<AssetCategory>(
              $AllocationTargetsTable.$convertercategory);
  static const VerificationMeta _percentageMeta =
      const VerificationMeta('percentage');
  @override
  late final GeneratedColumn<int> percentage = GeneratedColumn<int>(
      'percentage', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [category, percentage, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'allocation_targets';
  @override
  VerificationContext validateIntegrity(Insertable<AllocationTarget> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('percentage')) {
      context.handle(
          _percentageMeta,
          percentage.isAcceptableOrUnknown(
              data['percentage']!, _percentageMeta));
    } else if (isInserting) {
      context.missing(_percentageMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {category};
  @override
  AllocationTarget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AllocationTarget(
      category: $AllocationTargetsTable.$convertercategory.fromSql(
          attachedDatabase.typeMapping
              .read(DriftSqlType.string, data['${effectivePrefix}category'])!),
      percentage: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}percentage'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $AllocationTargetsTable createAlias(String alias) {
    return $AllocationTargetsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AssetCategory, String, String> $convertercategory =
      const EnumNameConverter<AssetCategory>(AssetCategory.values);
}

class AllocationTarget extends DataClass
    implements Insertable<AllocationTarget> {
  final AssetCategory category;

  /// 0-100。所有类目和值不强制 = 100（剩余 = "其他/未分配"）。
  final int percentage;
  final DateTime updatedAt;
  const AllocationTarget(
      {required this.category,
      required this.percentage,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['category'] = Variable<String>(
          $AllocationTargetsTable.$convertercategory.toSql(category));
    }
    map['percentage'] = Variable<int>(percentage);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AllocationTargetsCompanion toCompanion(bool nullToAbsent) {
    return AllocationTargetsCompanion(
      category: Value(category),
      percentage: Value(percentage),
      updatedAt: Value(updatedAt),
    );
  }

  factory AllocationTarget.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AllocationTarget(
      category: $AllocationTargetsTable.$convertercategory
          .fromJson(serializer.fromJson<String>(json['category'])),
      percentage: serializer.fromJson<int>(json['percentage']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'category': serializer.toJson<String>(
          $AllocationTargetsTable.$convertercategory.toJson(category)),
      'percentage': serializer.toJson<int>(percentage),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AllocationTarget copyWith(
          {AssetCategory? category, int? percentage, DateTime? updatedAt}) =>
      AllocationTarget(
        category: category ?? this.category,
        percentage: percentage ?? this.percentage,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AllocationTarget copyWithCompanion(AllocationTargetsCompanion data) {
    return AllocationTarget(
      category: data.category.present ? data.category.value : this.category,
      percentage:
          data.percentage.present ? data.percentage.value : this.percentage,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AllocationTarget(')
          ..write('category: $category, ')
          ..write('percentage: $percentage, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(category, percentage, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AllocationTarget &&
          other.category == this.category &&
          other.percentage == this.percentage &&
          other.updatedAt == this.updatedAt);
}

class AllocationTargetsCompanion extends UpdateCompanion<AllocationTarget> {
  final Value<AssetCategory> category;
  final Value<int> percentage;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AllocationTargetsCompanion({
    this.category = const Value.absent(),
    this.percentage = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AllocationTargetsCompanion.insert({
    required AssetCategory category,
    required int percentage,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : category = Value(category),
        percentage = Value(percentage),
        updatedAt = Value(updatedAt);
  static Insertable<AllocationTarget> custom({
    Expression<String>? category,
    Expression<int>? percentage,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (category != null) 'category': category,
      if (percentage != null) 'percentage': percentage,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AllocationTargetsCompanion copyWith(
      {Value<AssetCategory>? category,
      Value<int>? percentage,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return AllocationTargetsCompanion(
      category: category ?? this.category,
      percentage: percentage ?? this.percentage,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (category.present) {
      map['category'] = Variable<String>(
          $AllocationTargetsTable.$convertercategory.toSql(category.value));
    }
    if (percentage.present) {
      map['percentage'] = Variable<int>(percentage.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AllocationTargetsCompanion(')
          ..write('category: $category, ')
          ..write('percentage: $percentage, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HistoryCachesTable extends HistoryCaches
    with TableInfo<$HistoryCachesTable, HistoryCache> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoryCachesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
      'symbol', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<AssetCategory, String> category =
      GeneratedColumn<String>('category', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<AssetCategory>($HistoryCachesTable.$convertercategory);
  static const VerificationMeta _rangeMeta = const VerificationMeta('range');
  @override
  late final GeneratedColumn<String> range = GeneratedColumn<String>(
      'range', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fetchedAtMeta =
      const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
      'fetched_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [symbol, category, range, payload, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'history_caches';
  @override
  VerificationContext validateIntegrity(Insertable<HistoryCache> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('symbol')) {
      context.handle(_symbolMeta,
          symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta));
    } else if (isInserting) {
      context.missing(_symbolMeta);
    }
    if (data.containsKey('range')) {
      context.handle(
          _rangeMeta, range.isAcceptableOrUnknown(data['range']!, _rangeMeta));
    } else if (isInserting) {
      context.missing(_rangeMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta,
          fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {symbol, category, range};
  @override
  HistoryCache map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistoryCache(
      symbol: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}symbol'])!,
      category: $HistoryCachesTable.$convertercategory.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!),
      range: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}range'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      fetchedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $HistoryCachesTable createAlias(String alias) {
    return $HistoryCachesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AssetCategory, String, String> $convertercategory =
      const EnumNameConverter<AssetCategory>(AssetCategory.values);
}

class HistoryCache extends DataClass implements Insertable<HistoryCache> {
  final String symbol;
  final AssetCategory category;
  final String range;

  /// JSON: [{"t": <ms>, "c": <close>}, ...]
  final String payload;
  final DateTime fetchedAt;
  const HistoryCache(
      {required this.symbol,
      required this.category,
      required this.range,
      required this.payload,
      required this.fetchedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['symbol'] = Variable<String>(symbol);
    {
      map['category'] = Variable<String>(
          $HistoryCachesTable.$convertercategory.toSql(category));
    }
    map['range'] = Variable<String>(range);
    map['payload'] = Variable<String>(payload);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  HistoryCachesCompanion toCompanion(bool nullToAbsent) {
    return HistoryCachesCompanion(
      symbol: Value(symbol),
      category: Value(category),
      range: Value(range),
      payload: Value(payload),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory HistoryCache.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistoryCache(
      symbol: serializer.fromJson<String>(json['symbol']),
      category: $HistoryCachesTable.$convertercategory
          .fromJson(serializer.fromJson<String>(json['category'])),
      range: serializer.fromJson<String>(json['range']),
      payload: serializer.fromJson<String>(json['payload']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'symbol': serializer.toJson<String>(symbol),
      'category': serializer.toJson<String>(
          $HistoryCachesTable.$convertercategory.toJson(category)),
      'range': serializer.toJson<String>(range),
      'payload': serializer.toJson<String>(payload),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  HistoryCache copyWith(
          {String? symbol,
          AssetCategory? category,
          String? range,
          String? payload,
          DateTime? fetchedAt}) =>
      HistoryCache(
        symbol: symbol ?? this.symbol,
        category: category ?? this.category,
        range: range ?? this.range,
        payload: payload ?? this.payload,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );
  HistoryCache copyWithCompanion(HistoryCachesCompanion data) {
    return HistoryCache(
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      category: data.category.present ? data.category.value : this.category,
      range: data.range.present ? data.range.value : this.range,
      payload: data.payload.present ? data.payload.value : this.payload,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistoryCache(')
          ..write('symbol: $symbol, ')
          ..write('category: $category, ')
          ..write('range: $range, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(symbol, category, range, payload, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistoryCache &&
          other.symbol == this.symbol &&
          other.category == this.category &&
          other.range == this.range &&
          other.payload == this.payload &&
          other.fetchedAt == this.fetchedAt);
}

class HistoryCachesCompanion extends UpdateCompanion<HistoryCache> {
  final Value<String> symbol;
  final Value<AssetCategory> category;
  final Value<String> range;
  final Value<String> payload;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const HistoryCachesCompanion({
    this.symbol = const Value.absent(),
    this.category = const Value.absent(),
    this.range = const Value.absent(),
    this.payload = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HistoryCachesCompanion.insert({
    required String symbol,
    required AssetCategory category,
    required String range,
    required String payload,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  })  : symbol = Value(symbol),
        category = Value(category),
        range = Value(range),
        payload = Value(payload),
        fetchedAt = Value(fetchedAt);
  static Insertable<HistoryCache> custom({
    Expression<String>? symbol,
    Expression<String>? category,
    Expression<String>? range,
    Expression<String>? payload,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (symbol != null) 'symbol': symbol,
      if (category != null) 'category': category,
      if (range != null) 'range': range,
      if (payload != null) 'payload': payload,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HistoryCachesCompanion copyWith(
      {Value<String>? symbol,
      Value<AssetCategory>? category,
      Value<String>? range,
      Value<String>? payload,
      Value<DateTime>? fetchedAt,
      Value<int>? rowid}) {
    return HistoryCachesCompanion(
      symbol: symbol ?? this.symbol,
      category: category ?? this.category,
      range: range ?? this.range,
      payload: payload ?? this.payload,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
          $HistoryCachesTable.$convertercategory.toSql(category.value));
    }
    if (range.present) {
      map['range'] = Variable<String>(range.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoryCachesCompanion(')
          ..write('symbol: $symbol, ')
          ..write('category: $category, ')
          ..write('range: $range, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FxHistoryCachesTable extends FxHistoryCaches
    with TableInfo<$FxHistoryCachesTable, FxHistoryCache> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FxHistoryCachesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _baseMeta = const VerificationMeta('base');
  @override
  late final GeneratedColumn<String> base = GeneratedColumn<String>(
      'base', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 3, maxTextLength: 8),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
      'target', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 3, maxTextLength: 8),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _rangeMeta = const VerificationMeta('range');
  @override
  late final GeneratedColumn<String> range = GeneratedColumn<String>(
      'range', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fetchedAtMeta =
      const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
      'fetched_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [base, target, range, payload, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fx_history_caches';
  @override
  VerificationContext validateIntegrity(Insertable<FxHistoryCache> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('base')) {
      context.handle(
          _baseMeta, base.isAcceptableOrUnknown(data['base']!, _baseMeta));
    } else if (isInserting) {
      context.missing(_baseMeta);
    }
    if (data.containsKey('target')) {
      context.handle(_targetMeta,
          target.isAcceptableOrUnknown(data['target']!, _targetMeta));
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('range')) {
      context.handle(
          _rangeMeta, range.isAcceptableOrUnknown(data['range']!, _rangeMeta));
    } else if (isInserting) {
      context.missing(_rangeMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta,
          fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {base, target, range};
  @override
  FxHistoryCache map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FxHistoryCache(
      base: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}base'])!,
      target: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}target'])!,
      range: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}range'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      fetchedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $FxHistoryCachesTable createAlias(String alias) {
    return $FxHistoryCachesTable(attachedDatabase, alias);
  }
}

class FxHistoryCache extends DataClass implements Insertable<FxHistoryCache> {
  final String base;
  final String target;
  final String range;

  /// JSON: [{"t": <ms>, "c": <close>}, ...]
  final String payload;
  final DateTime fetchedAt;
  const FxHistoryCache(
      {required this.base,
      required this.target,
      required this.range,
      required this.payload,
      required this.fetchedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['base'] = Variable<String>(base);
    map['target'] = Variable<String>(target);
    map['range'] = Variable<String>(range);
    map['payload'] = Variable<String>(payload);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  FxHistoryCachesCompanion toCompanion(bool nullToAbsent) {
    return FxHistoryCachesCompanion(
      base: Value(base),
      target: Value(target),
      range: Value(range),
      payload: Value(payload),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory FxHistoryCache.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FxHistoryCache(
      base: serializer.fromJson<String>(json['base']),
      target: serializer.fromJson<String>(json['target']),
      range: serializer.fromJson<String>(json['range']),
      payload: serializer.fromJson<String>(json['payload']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'base': serializer.toJson<String>(base),
      'target': serializer.toJson<String>(target),
      'range': serializer.toJson<String>(range),
      'payload': serializer.toJson<String>(payload),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  FxHistoryCache copyWith(
          {String? base,
          String? target,
          String? range,
          String? payload,
          DateTime? fetchedAt}) =>
      FxHistoryCache(
        base: base ?? this.base,
        target: target ?? this.target,
        range: range ?? this.range,
        payload: payload ?? this.payload,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );
  FxHistoryCache copyWithCompanion(FxHistoryCachesCompanion data) {
    return FxHistoryCache(
      base: data.base.present ? data.base.value : this.base,
      target: data.target.present ? data.target.value : this.target,
      range: data.range.present ? data.range.value : this.range,
      payload: data.payload.present ? data.payload.value : this.payload,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FxHistoryCache(')
          ..write('base: $base, ')
          ..write('target: $target, ')
          ..write('range: $range, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(base, target, range, payload, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FxHistoryCache &&
          other.base == this.base &&
          other.target == this.target &&
          other.range == this.range &&
          other.payload == this.payload &&
          other.fetchedAt == this.fetchedAt);
}

class FxHistoryCachesCompanion extends UpdateCompanion<FxHistoryCache> {
  final Value<String> base;
  final Value<String> target;
  final Value<String> range;
  final Value<String> payload;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const FxHistoryCachesCompanion({
    this.base = const Value.absent(),
    this.target = const Value.absent(),
    this.range = const Value.absent(),
    this.payload = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FxHistoryCachesCompanion.insert({
    required String base,
    required String target,
    required String range,
    required String payload,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  })  : base = Value(base),
        target = Value(target),
        range = Value(range),
        payload = Value(payload),
        fetchedAt = Value(fetchedAt);
  static Insertable<FxHistoryCache> custom({
    Expression<String>? base,
    Expression<String>? target,
    Expression<String>? range,
    Expression<String>? payload,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (base != null) 'base': base,
      if (target != null) 'target': target,
      if (range != null) 'range': range,
      if (payload != null) 'payload': payload,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FxHistoryCachesCompanion copyWith(
      {Value<String>? base,
      Value<String>? target,
      Value<String>? range,
      Value<String>? payload,
      Value<DateTime>? fetchedAt,
      Value<int>? rowid}) {
    return FxHistoryCachesCompanion(
      base: base ?? this.base,
      target: target ?? this.target,
      range: range ?? this.range,
      payload: payload ?? this.payload,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (base.present) {
      map['base'] = Variable<String>(base.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (range.present) {
      map['range'] = Variable<String>(range.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FxHistoryCachesCompanion(')
          ..write('base: $base, ')
          ..write('target: $target, ')
          ..write('range: $range, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FxRatesCachesTable extends FxRatesCaches
    with TableInfo<$FxRatesCachesTable, FxRatesCache> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FxRatesCachesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _baseMeta = const VerificationMeta('base');
  @override
  late final GeneratedColumn<String> base = GeneratedColumn<String>(
      'base', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 3, maxTextLength: 8),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fetchedAtMeta =
      const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
      'fetched_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [base, payload, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fx_rates_caches';
  @override
  VerificationContext validateIntegrity(Insertable<FxRatesCache> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('base')) {
      context.handle(
          _baseMeta, base.isAcceptableOrUnknown(data['base']!, _baseMeta));
    } else if (isInserting) {
      context.missing(_baseMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta,
          fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {base};
  @override
  FxRatesCache map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FxRatesCache(
      base: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}base'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      fetchedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $FxRatesCachesTable createAlias(String alias) {
    return $FxRatesCachesTable(attachedDatabase, alias);
  }
}

class FxRatesCache extends DataClass implements Insertable<FxRatesCache> {
  final String base;

  /// JSON: {"USD": "0.139", "JPY": "21.5", ...}（rate 用 string 保精度）
  final String payload;
  final DateTime fetchedAt;
  const FxRatesCache(
      {required this.base, required this.payload, required this.fetchedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['base'] = Variable<String>(base);
    map['payload'] = Variable<String>(payload);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  FxRatesCachesCompanion toCompanion(bool nullToAbsent) {
    return FxRatesCachesCompanion(
      base: Value(base),
      payload: Value(payload),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory FxRatesCache.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FxRatesCache(
      base: serializer.fromJson<String>(json['base']),
      payload: serializer.fromJson<String>(json['payload']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'base': serializer.toJson<String>(base),
      'payload': serializer.toJson<String>(payload),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  FxRatesCache copyWith({String? base, String? payload, DateTime? fetchedAt}) =>
      FxRatesCache(
        base: base ?? this.base,
        payload: payload ?? this.payload,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );
  FxRatesCache copyWithCompanion(FxRatesCachesCompanion data) {
    return FxRatesCache(
      base: data.base.present ? data.base.value : this.base,
      payload: data.payload.present ? data.payload.value : this.payload,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FxRatesCache(')
          ..write('base: $base, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(base, payload, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FxRatesCache &&
          other.base == this.base &&
          other.payload == this.payload &&
          other.fetchedAt == this.fetchedAt);
}

class FxRatesCachesCompanion extends UpdateCompanion<FxRatesCache> {
  final Value<String> base;
  final Value<String> payload;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const FxRatesCachesCompanion({
    this.base = const Value.absent(),
    this.payload = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FxRatesCachesCompanion.insert({
    required String base,
    required String payload,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  })  : base = Value(base),
        payload = Value(payload),
        fetchedAt = Value(fetchedAt);
  static Insertable<FxRatesCache> custom({
    Expression<String>? base,
    Expression<String>? payload,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (base != null) 'base': base,
      if (payload != null) 'payload': payload,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FxRatesCachesCompanion copyWith(
      {Value<String>? base,
      Value<String>? payload,
      Value<DateTime>? fetchedAt,
      Value<int>? rowid}) {
    return FxRatesCachesCompanion(
      base: base ?? this.base,
      payload: payload ?? this.payload,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (base.present) {
      map['base'] = Variable<String>(base.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FxRatesCachesCompanion(')
          ..write('base: $base, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrendSeriesCachesTable extends TrendSeriesCaches
    with TableInfo<$TrendSeriesCachesTable, TrendSeriesCache> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrendSeriesCachesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rangeMeta = const VerificationMeta('range');
  @override
  late final GeneratedColumn<String> range = GeneratedColumn<String>(
      'range', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _baseCurrencyMeta =
      const VerificationMeta('baseCurrency');
  @override
  late final GeneratedColumn<String> baseCurrency = GeneratedColumn<String>(
      'base_currency', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 3, maxTextLength: 8),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fetchedAtMeta =
      const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
      'fetched_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [range, baseCurrency, payload, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trend_series_caches';
  @override
  VerificationContext validateIntegrity(Insertable<TrendSeriesCache> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('range')) {
      context.handle(
          _rangeMeta, range.isAcceptableOrUnknown(data['range']!, _rangeMeta));
    } else if (isInserting) {
      context.missing(_rangeMeta);
    }
    if (data.containsKey('base_currency')) {
      context.handle(
          _baseCurrencyMeta,
          baseCurrency.isAcceptableOrUnknown(
              data['base_currency']!, _baseCurrencyMeta));
    } else if (isInserting) {
      context.missing(_baseCurrencyMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta,
          fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {range, baseCurrency};
  @override
  TrendSeriesCache map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrendSeriesCache(
      range: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}range'])!,
      baseCurrency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}base_currency'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      fetchedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $TrendSeriesCachesTable createAlias(String alias) {
    return $TrendSeriesCachesTable(attachedDatabase, alias);
  }
}

class TrendSeriesCache extends DataClass
    implements Insertable<TrendSeriesCache> {
  final String range;
  final String baseCurrency;

  /// JSON: [v0, v1, v2, ...]
  final String payload;
  final DateTime fetchedAt;
  const TrendSeriesCache(
      {required this.range,
      required this.baseCurrency,
      required this.payload,
      required this.fetchedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['range'] = Variable<String>(range);
    map['base_currency'] = Variable<String>(baseCurrency);
    map['payload'] = Variable<String>(payload);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  TrendSeriesCachesCompanion toCompanion(bool nullToAbsent) {
    return TrendSeriesCachesCompanion(
      range: Value(range),
      baseCurrency: Value(baseCurrency),
      payload: Value(payload),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory TrendSeriesCache.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrendSeriesCache(
      range: serializer.fromJson<String>(json['range']),
      baseCurrency: serializer.fromJson<String>(json['baseCurrency']),
      payload: serializer.fromJson<String>(json['payload']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'range': serializer.toJson<String>(range),
      'baseCurrency': serializer.toJson<String>(baseCurrency),
      'payload': serializer.toJson<String>(payload),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  TrendSeriesCache copyWith(
          {String? range,
          String? baseCurrency,
          String? payload,
          DateTime? fetchedAt}) =>
      TrendSeriesCache(
        range: range ?? this.range,
        baseCurrency: baseCurrency ?? this.baseCurrency,
        payload: payload ?? this.payload,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );
  TrendSeriesCache copyWithCompanion(TrendSeriesCachesCompanion data) {
    return TrendSeriesCache(
      range: data.range.present ? data.range.value : this.range,
      baseCurrency: data.baseCurrency.present
          ? data.baseCurrency.value
          : this.baseCurrency,
      payload: data.payload.present ? data.payload.value : this.payload,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrendSeriesCache(')
          ..write('range: $range, ')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(range, baseCurrency, payload, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrendSeriesCache &&
          other.range == this.range &&
          other.baseCurrency == this.baseCurrency &&
          other.payload == this.payload &&
          other.fetchedAt == this.fetchedAt);
}

class TrendSeriesCachesCompanion extends UpdateCompanion<TrendSeriesCache> {
  final Value<String> range;
  final Value<String> baseCurrency;
  final Value<String> payload;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const TrendSeriesCachesCompanion({
    this.range = const Value.absent(),
    this.baseCurrency = const Value.absent(),
    this.payload = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrendSeriesCachesCompanion.insert({
    required String range,
    required String baseCurrency,
    required String payload,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  })  : range = Value(range),
        baseCurrency = Value(baseCurrency),
        payload = Value(payload),
        fetchedAt = Value(fetchedAt);
  static Insertable<TrendSeriesCache> custom({
    Expression<String>? range,
    Expression<String>? baseCurrency,
    Expression<String>? payload,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (range != null) 'range': range,
      if (baseCurrency != null) 'base_currency': baseCurrency,
      if (payload != null) 'payload': payload,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrendSeriesCachesCompanion copyWith(
      {Value<String>? range,
      Value<String>? baseCurrency,
      Value<String>? payload,
      Value<DateTime>? fetchedAt,
      Value<int>? rowid}) {
    return TrendSeriesCachesCompanion(
      range: range ?? this.range,
      baseCurrency: baseCurrency ?? this.baseCurrency,
      payload: payload ?? this.payload,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (range.present) {
      map['range'] = Variable<String>(range.value);
    }
    if (baseCurrency.present) {
      map['base_currency'] = Variable<String>(baseCurrency.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrendSeriesCachesCompanion(')
          ..write('range: $range, ')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationSettingsTableTable extends NotificationSettingsTable
    with TableInfo<$NotificationSettingsTableTable, NotificationSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _enabledMeta =
      const VerificationMeta('enabled');
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
      'enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _timeOfDayMeta =
      const VerificationMeta('timeOfDay');
  @override
  late final GeneratedColumn<String> timeOfDay = GeneratedColumn<String>(
      'time_of_day', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _configJsonMeta =
      const VerificationMeta('configJson');
  @override
  late final GeneratedColumn<String> configJson = GeneratedColumn<String>(
      'config_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [kind, enabled, timeOfDay, configJson, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_settings';
  @override
  VerificationContext validateIntegrity(
      Insertable<NotificationSettingRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(_enabledMeta,
          enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta));
    }
    if (data.containsKey('time_of_day')) {
      context.handle(
          _timeOfDayMeta,
          timeOfDay.isAcceptableOrUnknown(
              data['time_of_day']!, _timeOfDayMeta));
    }
    if (data.containsKey('config_json')) {
      context.handle(
          _configJsonMeta,
          configJson.isAcceptableOrUnknown(
              data['config_json']!, _configJsonMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind};
  @override
  NotificationSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationSettingRow(
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      enabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}enabled'])!,
      timeOfDay: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}time_of_day']),
      configJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}config_json']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $NotificationSettingsTableTable createAlias(String alias) {
    return $NotificationSettingsTableTable(attachedDatabase, alias);
  }
}

class NotificationSettingRow extends DataClass
    implements Insertable<NotificationSettingRow> {
  final String kind;
  final bool enabled;
  final String? timeOfDay;
  final String? configJson;
  final DateTime updatedAt;
  const NotificationSettingRow(
      {required this.kind,
      required this.enabled,
      this.timeOfDay,
      this.configJson,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['enabled'] = Variable<bool>(enabled);
    if (!nullToAbsent || timeOfDay != null) {
      map['time_of_day'] = Variable<String>(timeOfDay);
    }
    if (!nullToAbsent || configJson != null) {
      map['config_json'] = Variable<String>(configJson);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NotificationSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return NotificationSettingsTableCompanion(
      kind: Value(kind),
      enabled: Value(enabled),
      timeOfDay: timeOfDay == null && nullToAbsent
          ? const Value.absent()
          : Value(timeOfDay),
      configJson: configJson == null && nullToAbsent
          ? const Value.absent()
          : Value(configJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory NotificationSettingRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationSettingRow(
      kind: serializer.fromJson<String>(json['kind']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      timeOfDay: serializer.fromJson<String?>(json['timeOfDay']),
      configJson: serializer.fromJson<String?>(json['configJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'enabled': serializer.toJson<bool>(enabled),
      'timeOfDay': serializer.toJson<String?>(timeOfDay),
      'configJson': serializer.toJson<String?>(configJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  NotificationSettingRow copyWith(
          {String? kind,
          bool? enabled,
          Value<String?> timeOfDay = const Value.absent(),
          Value<String?> configJson = const Value.absent(),
          DateTime? updatedAt}) =>
      NotificationSettingRow(
        kind: kind ?? this.kind,
        enabled: enabled ?? this.enabled,
        timeOfDay: timeOfDay.present ? timeOfDay.value : this.timeOfDay,
        configJson: configJson.present ? configJson.value : this.configJson,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  NotificationSettingRow copyWithCompanion(
      NotificationSettingsTableCompanion data) {
    return NotificationSettingRow(
      kind: data.kind.present ? data.kind.value : this.kind,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      timeOfDay: data.timeOfDay.present ? data.timeOfDay.value : this.timeOfDay,
      configJson:
          data.configJson.present ? data.configJson.value : this.configJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationSettingRow(')
          ..write('kind: $kind, ')
          ..write('enabled: $enabled, ')
          ..write('timeOfDay: $timeOfDay, ')
          ..write('configJson: $configJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(kind, enabled, timeOfDay, configJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationSettingRow &&
          other.kind == this.kind &&
          other.enabled == this.enabled &&
          other.timeOfDay == this.timeOfDay &&
          other.configJson == this.configJson &&
          other.updatedAt == this.updatedAt);
}

class NotificationSettingsTableCompanion
    extends UpdateCompanion<NotificationSettingRow> {
  final Value<String> kind;
  final Value<bool> enabled;
  final Value<String?> timeOfDay;
  final Value<String?> configJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const NotificationSettingsTableCompanion({
    this.kind = const Value.absent(),
    this.enabled = const Value.absent(),
    this.timeOfDay = const Value.absent(),
    this.configJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationSettingsTableCompanion.insert({
    required String kind,
    this.enabled = const Value.absent(),
    this.timeOfDay = const Value.absent(),
    this.configJson = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : kind = Value(kind),
        updatedAt = Value(updatedAt);
  static Insertable<NotificationSettingRow> custom({
    Expression<String>? kind,
    Expression<bool>? enabled,
    Expression<String>? timeOfDay,
    Expression<String>? configJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (enabled != null) 'enabled': enabled,
      if (timeOfDay != null) 'time_of_day': timeOfDay,
      if (configJson != null) 'config_json': configJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationSettingsTableCompanion copyWith(
      {Value<String>? kind,
      Value<bool>? enabled,
      Value<String?>? timeOfDay,
      Value<String?>? configJson,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return NotificationSettingsTableCompanion(
      kind: kind ?? this.kind,
      enabled: enabled ?? this.enabled,
      timeOfDay: timeOfDay ?? this.timeOfDay,
      configJson: configJson ?? this.configJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (timeOfDay.present) {
      map['time_of_day'] = Variable<String>(timeOfDay.value);
    }
    if (configJson.present) {
      map['config_json'] = Variable<String>(configJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationSettingsTableCompanion(')
          ..write('kind: $kind, ')
          ..write('enabled: $enabled, ')
          ..write('timeOfDay: $timeOfDay, ')
          ..write('configJson: $configJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationLogTableTable extends NotificationLogTable
    with TableInfo<$NotificationLogTableTable, NotificationLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationLogTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _refMeta = const VerificationMeta('ref');
  @override
  late final GeneratedColumn<String> ref = GeneratedColumn<String>(
      'ref', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _firedAtMeta =
      const VerificationMeta('firedAt');
  @override
  late final GeneratedColumn<DateTime> firedAt = GeneratedColumn<DateTime>(
      'fired_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _payloadSnapshotMeta =
      const VerificationMeta('payloadSnapshot');
  @override
  late final GeneratedColumn<String> payloadSnapshot = GeneratedColumn<String>(
      'payload_snapshot', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, kind, ref, firedAt, payloadSnapshot];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_log';
  @override
  VerificationContext validateIntegrity(Insertable<NotificationLogRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('ref')) {
      context.handle(
          _refMeta, ref.isAcceptableOrUnknown(data['ref']!, _refMeta));
    }
    if (data.containsKey('fired_at')) {
      context.handle(_firedAtMeta,
          firedAt.isAcceptableOrUnknown(data['fired_at']!, _firedAtMeta));
    } else if (isInserting) {
      context.missing(_firedAtMeta);
    }
    if (data.containsKey('payload_snapshot')) {
      context.handle(
          _payloadSnapshotMeta,
          payloadSnapshot.isAcceptableOrUnknown(
              data['payload_snapshot']!, _payloadSnapshotMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotificationLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationLogRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      ref: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ref']),
      firedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}fired_at'])!,
      payloadSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}payload_snapshot']),
    );
  }

  @override
  $NotificationLogTableTable createAlias(String alias) {
    return $NotificationLogTableTable(attachedDatabase, alias);
  }
}

class NotificationLogRow extends DataClass
    implements Insertable<NotificationLogRow> {
  final int id;
  final String kind;
  final String? ref;
  final DateTime firedAt;
  final String? payloadSnapshot;
  const NotificationLogRow(
      {required this.id,
      required this.kind,
      this.ref,
      required this.firedAt,
      this.payloadSnapshot});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || ref != null) {
      map['ref'] = Variable<String>(ref);
    }
    map['fired_at'] = Variable<DateTime>(firedAt);
    if (!nullToAbsent || payloadSnapshot != null) {
      map['payload_snapshot'] = Variable<String>(payloadSnapshot);
    }
    return map;
  }

  NotificationLogTableCompanion toCompanion(bool nullToAbsent) {
    return NotificationLogTableCompanion(
      id: Value(id),
      kind: Value(kind),
      ref: ref == null && nullToAbsent ? const Value.absent() : Value(ref),
      firedAt: Value(firedAt),
      payloadSnapshot: payloadSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(payloadSnapshot),
    );
  }

  factory NotificationLogRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationLogRow(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      ref: serializer.fromJson<String?>(json['ref']),
      firedAt: serializer.fromJson<DateTime>(json['firedAt']),
      payloadSnapshot: serializer.fromJson<String?>(json['payloadSnapshot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'ref': serializer.toJson<String?>(ref),
      'firedAt': serializer.toJson<DateTime>(firedAt),
      'payloadSnapshot': serializer.toJson<String?>(payloadSnapshot),
    };
  }

  NotificationLogRow copyWith(
          {int? id,
          String? kind,
          Value<String?> ref = const Value.absent(),
          DateTime? firedAt,
          Value<String?> payloadSnapshot = const Value.absent()}) =>
      NotificationLogRow(
        id: id ?? this.id,
        kind: kind ?? this.kind,
        ref: ref.present ? ref.value : this.ref,
        firedAt: firedAt ?? this.firedAt,
        payloadSnapshot: payloadSnapshot.present
            ? payloadSnapshot.value
            : this.payloadSnapshot,
      );
  NotificationLogRow copyWithCompanion(NotificationLogTableCompanion data) {
    return NotificationLogRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      ref: data.ref.present ? data.ref.value : this.ref,
      firedAt: data.firedAt.present ? data.firedAt.value : this.firedAt,
      payloadSnapshot: data.payloadSnapshot.present
          ? data.payloadSnapshot.value
          : this.payloadSnapshot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationLogRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('ref: $ref, ')
          ..write('firedAt: $firedAt, ')
          ..write('payloadSnapshot: $payloadSnapshot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, ref, firedAt, payloadSnapshot);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationLogRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.ref == this.ref &&
          other.firedAt == this.firedAt &&
          other.payloadSnapshot == this.payloadSnapshot);
}

class NotificationLogTableCompanion
    extends UpdateCompanion<NotificationLogRow> {
  final Value<int> id;
  final Value<String> kind;
  final Value<String?> ref;
  final Value<DateTime> firedAt;
  final Value<String?> payloadSnapshot;
  const NotificationLogTableCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.ref = const Value.absent(),
    this.firedAt = const Value.absent(),
    this.payloadSnapshot = const Value.absent(),
  });
  NotificationLogTableCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    this.ref = const Value.absent(),
    required DateTime firedAt,
    this.payloadSnapshot = const Value.absent(),
  })  : kind = Value(kind),
        firedAt = Value(firedAt);
  static Insertable<NotificationLogRow> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? ref,
    Expression<DateTime>? firedAt,
    Expression<String>? payloadSnapshot,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (ref != null) 'ref': ref,
      if (firedAt != null) 'fired_at': firedAt,
      if (payloadSnapshot != null) 'payload_snapshot': payloadSnapshot,
    });
  }

  NotificationLogTableCompanion copyWith(
      {Value<int>? id,
      Value<String>? kind,
      Value<String?>? ref,
      Value<DateTime>? firedAt,
      Value<String?>? payloadSnapshot}) {
    return NotificationLogTableCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      ref: ref ?? this.ref,
      firedAt: firedAt ?? this.firedAt,
      payloadSnapshot: payloadSnapshot ?? this.payloadSnapshot,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (ref.present) {
      map['ref'] = Variable<String>(ref.value);
    }
    if (firedAt.present) {
      map['fired_at'] = Variable<DateTime>(firedAt.value);
    }
    if (payloadSnapshot.present) {
      map['payload_snapshot'] = Variable<String>(payloadSnapshot.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationLogTableCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('ref: $ref, ')
          ..write('firedAt: $firedAt, ')
          ..write('payloadSnapshot: $payloadSnapshot')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AssetsTable assets = $AssetsTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $AppSettingsTableTable appSettingsTable =
      $AppSettingsTableTable(this);
  late final $PriceCachesTable priceCaches = $PriceCachesTable(this);
  late final $PortfolioSnapshotsTable portfolioSnapshots =
      $PortfolioSnapshotsTable(this);
  late final $AllocationTargetsTable allocationTargets =
      $AllocationTargetsTable(this);
  late final $HistoryCachesTable historyCaches = $HistoryCachesTable(this);
  late final $FxHistoryCachesTable fxHistoryCaches =
      $FxHistoryCachesTable(this);
  late final $FxRatesCachesTable fxRatesCaches = $FxRatesCachesTable(this);
  late final $TrendSeriesCachesTable trendSeriesCaches =
      $TrendSeriesCachesTable(this);
  late final $NotificationSettingsTableTable notificationSettingsTable =
      $NotificationSettingsTableTable(this);
  late final $NotificationLogTableTable notificationLogTable =
      $NotificationLogTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        assets,
        transactions,
        appSettingsTable,
        priceCaches,
        portfolioSnapshots,
        allocationTargets,
        historyCaches,
        fxHistoryCaches,
        fxRatesCaches,
        trendSeriesCaches,
        notificationSettingsTable,
        notificationLogTable
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('assets',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('transactions', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $$AssetsTableCreateCompanionBuilder = AssetsCompanion Function({
  Value<int> id,
  required String symbol,
  required String displayName,
  required AssetCategory category,
  required String quantity,
  required String costPrice,
  Value<String?> manualPrice,
  required String currency,
  Value<String?> notes,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $$AssetsTableUpdateCompanionBuilder = AssetsCompanion Function({
  Value<int> id,
  Value<String> symbol,
  Value<String> displayName,
  Value<AssetCategory> category,
  Value<String> quantity,
  Value<String> costPrice,
  Value<String?> manualPrice,
  Value<String> currency,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$AssetsTableReferences
    extends BaseReferences<_$AppDatabase, $AssetsTable, Asset> {
  $$AssetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TransactionsTable, List<Transaction>>
      _transactionsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.transactions,
              aliasName:
                  $_aliasNameGenerator(db.assets.id, db.transactions.assetId));

  $$TransactionsTableProcessedTableManager get transactionsRefs {
    final manager = $$TransactionsTableTableManager($_db, $_db.transactions)
        .filter((f) => f.assetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_transactionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$AssetsTableFilterComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get symbol => $composableBuilder(
      column: $table.symbol, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<AssetCategory, AssetCategory, String>
      get category => $composableBuilder(
          column: $table.category,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get costPrice => $composableBuilder(
      column: $table.costPrice, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get manualPrice => $composableBuilder(
      column: $table.manualPrice, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> transactionsRefs(
      Expression<bool> Function($$TransactionsTableFilterComposer f) f) {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.assetId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableFilterComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$AssetsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get symbol => $composableBuilder(
      column: $table.symbol, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get costPrice => $composableBuilder(
      column: $table.costPrice, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get manualPrice => $composableBuilder(
      column: $table.manualPrice, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$AssetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AssetCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get costPrice =>
      $composableBuilder(column: $table.costPrice, builder: (column) => column);

  GeneratedColumn<String> get manualPrice => $composableBuilder(
      column: $table.manualPrice, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> transactionsRefs<T extends Object>(
      Expression<T> Function($$TransactionsTableAnnotationComposer a) f) {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.assetId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableAnnotationComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$AssetsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AssetsTable,
    Asset,
    $$AssetsTableFilterComposer,
    $$AssetsTableOrderingComposer,
    $$AssetsTableAnnotationComposer,
    $$AssetsTableCreateCompanionBuilder,
    $$AssetsTableUpdateCompanionBuilder,
    (Asset, $$AssetsTableReferences),
    Asset,
    PrefetchHooks Function({bool transactionsRefs})> {
  $$AssetsTableTableManager(_$AppDatabase db, $AssetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> symbol = const Value.absent(),
            Value<String> displayName = const Value.absent(),
            Value<AssetCategory> category = const Value.absent(),
            Value<String> quantity = const Value.absent(),
            Value<String> costPrice = const Value.absent(),
            Value<String?> manualPrice = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              AssetsCompanion(
            id: id,
            symbol: symbol,
            displayName: displayName,
            category: category,
            quantity: quantity,
            costPrice: costPrice,
            manualPrice: manualPrice,
            currency: currency,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String symbol,
            required String displayName,
            required AssetCategory category,
            required String quantity,
            required String costPrice,
            Value<String?> manualPrice = const Value.absent(),
            required String currency,
            Value<String?> notes = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
          }) =>
              AssetsCompanion.insert(
            id: id,
            symbol: symbol,
            displayName: displayName,
            category: category,
            quantity: quantity,
            costPrice: costPrice,
            manualPrice: manualPrice,
            currency: currency,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$AssetsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({transactionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (transactionsRefs) db.transactions],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (transactionsRefs)
                    await $_getPrefetchedData<Asset, $AssetsTable, Transaction>(
                        currentTable: table,
                        referencedTable:
                            $$AssetsTableReferences._transactionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$AssetsTableReferences(db, table, p0)
                                .transactionsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.assetId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$AssetsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AssetsTable,
    Asset,
    $$AssetsTableFilterComposer,
    $$AssetsTableOrderingComposer,
    $$AssetsTableAnnotationComposer,
    $$AssetsTableCreateCompanionBuilder,
    $$AssetsTableUpdateCompanionBuilder,
    (Asset, $$AssetsTableReferences),
    Asset,
    PrefetchHooks Function({bool transactionsRefs})>;
typedef $$TransactionsTableCreateCompanionBuilder = TransactionsCompanion
    Function({
  Value<int> id,
  required int assetId,
  required TransactionType type,
  required String quantity,
  required String price,
  required String amount,
  Value<String> fee,
  required DateTime date,
  required DateTime createdAt,
  Value<String?> notes,
});
typedef $$TransactionsTableUpdateCompanionBuilder = TransactionsCompanion
    Function({
  Value<int> id,
  Value<int> assetId,
  Value<TransactionType> type,
  Value<String> quantity,
  Value<String> price,
  Value<String> amount,
  Value<String> fee,
  Value<DateTime> date,
  Value<DateTime> createdAt,
  Value<String?> notes,
});

final class $$TransactionsTableReferences
    extends BaseReferences<_$AppDatabase, $TransactionsTable, Transaction> {
  $$TransactionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AssetsTable _assetIdTable(_$AppDatabase db) => db.assets
      .createAlias($_aliasNameGenerator(db.transactions.assetId, db.assets.id));

  $$AssetsTableProcessedTableManager get assetId {
    final $_column = $_itemColumn<int>('asset_id')!;

    final manager = $$AssetsTableTableManager($_db, $_db.assets)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<TransactionType, TransactionType, String>
      get type => $composableBuilder(
          column: $table.type,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fee => $composableBuilder(
      column: $table.fee, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  $$AssetsTableFilterComposer get assetId {
    final $$AssetsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.assetId,
        referencedTable: $db.assets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AssetsTableFilterComposer(
              $db: $db,
              $table: $db.assets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fee => $composableBuilder(
      column: $table.fee, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  $$AssetsTableOrderingComposer get assetId {
    final $$AssetsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.assetId,
        referencedTable: $db.assets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AssetsTableOrderingComposer(
              $db: $db,
              $table: $db.assets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TransactionType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get fee =>
      $composableBuilder(column: $table.fee, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$AssetsTableAnnotationComposer get assetId {
    final $$AssetsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.assetId,
        referencedTable: $db.assets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AssetsTableAnnotationComposer(
              $db: $db,
              $table: $db.assets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$TransactionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TransactionsTable,
    Transaction,
    $$TransactionsTableFilterComposer,
    $$TransactionsTableOrderingComposer,
    $$TransactionsTableAnnotationComposer,
    $$TransactionsTableCreateCompanionBuilder,
    $$TransactionsTableUpdateCompanionBuilder,
    (Transaction, $$TransactionsTableReferences),
    Transaction,
    PrefetchHooks Function({bool assetId})> {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> assetId = const Value.absent(),
            Value<TransactionType> type = const Value.absent(),
            Value<String> quantity = const Value.absent(),
            Value<String> price = const Value.absent(),
            Value<String> amount = const Value.absent(),
            Value<String> fee = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<String?> notes = const Value.absent(),
          }) =>
              TransactionsCompanion(
            id: id,
            assetId: assetId,
            type: type,
            quantity: quantity,
            price: price,
            amount: amount,
            fee: fee,
            date: date,
            createdAt: createdAt,
            notes: notes,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int assetId,
            required TransactionType type,
            required String quantity,
            required String price,
            required String amount,
            Value<String> fee = const Value.absent(),
            required DateTime date,
            required DateTime createdAt,
            Value<String?> notes = const Value.absent(),
          }) =>
              TransactionsCompanion.insert(
            id: id,
            assetId: assetId,
            type: type,
            quantity: quantity,
            price: price,
            amount: amount,
            fee: fee,
            date: date,
            createdAt: createdAt,
            notes: notes,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$TransactionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({assetId = false}) {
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
                if (assetId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.assetId,
                    referencedTable:
                        $$TransactionsTableReferences._assetIdTable(db),
                    referencedColumn:
                        $$TransactionsTableReferences._assetIdTable(db).id,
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

typedef $$TransactionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TransactionsTable,
    Transaction,
    $$TransactionsTableFilterComposer,
    $$TransactionsTableOrderingComposer,
    $$TransactionsTableAnnotationComposer,
    $$TransactionsTableCreateCompanionBuilder,
    $$TransactionsTableUpdateCompanionBuilder,
    (Transaction, $$TransactionsTableReferences),
    Transaction,
    PrefetchHooks Function({bool assetId})>;
typedef $$AppSettingsTableTableCreateCompanionBuilder
    = AppSettingsTableCompanion Function({
  Value<int> id,
  Value<String> theme,
  Value<String> accentPalette,
  Value<String> language,
  Value<String> baseCurrency,
  Value<String> priceColorScheme,
  Value<bool> appLockEnabled,
  Value<bool> autoBackupEnabled,
  Value<String?> backupDirectory,
  Value<DateTime?> lastBackupAt,
  Value<bool> onboardingCompleted,
  Value<bool> disclaimerAcknowledged,
  Value<String?> dashboardRange,
  Value<String?> quoteGatewayUrl,
});
typedef $$AppSettingsTableTableUpdateCompanionBuilder
    = AppSettingsTableCompanion Function({
  Value<int> id,
  Value<String> theme,
  Value<String> accentPalette,
  Value<String> language,
  Value<String> baseCurrency,
  Value<String> priceColorScheme,
  Value<bool> appLockEnabled,
  Value<bool> autoBackupEnabled,
  Value<String?> backupDirectory,
  Value<DateTime?> lastBackupAt,
  Value<bool> onboardingCompleted,
  Value<bool> disclaimerAcknowledged,
  Value<String?> dashboardRange,
  Value<String?> quoteGatewayUrl,
});

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get theme => $composableBuilder(
      column: $table.theme, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accentPalette => $composableBuilder(
      column: $table.accentPalette, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get language => $composableBuilder(
      column: $table.language, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get priceColorScheme => $composableBuilder(
      column: $table.priceColorScheme,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get appLockEnabled => $composableBuilder(
      column: $table.appLockEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get autoBackupEnabled => $composableBuilder(
      column: $table.autoBackupEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get backupDirectory => $composableBuilder(
      column: $table.backupDirectory,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastBackupAt => $composableBuilder(
      column: $table.lastBackupAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
      column: $table.onboardingCompleted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get disclaimerAcknowledged => $composableBuilder(
      column: $table.disclaimerAcknowledged,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dashboardRange => $composableBuilder(
      column: $table.dashboardRange,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get quoteGatewayUrl => $composableBuilder(
      column: $table.quoteGatewayUrl,
      builder: (column) => ColumnFilters(column));
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get theme => $composableBuilder(
      column: $table.theme, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accentPalette => $composableBuilder(
      column: $table.accentPalette,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get language => $composableBuilder(
      column: $table.language, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get priceColorScheme => $composableBuilder(
      column: $table.priceColorScheme,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get appLockEnabled => $composableBuilder(
      column: $table.appLockEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get autoBackupEnabled => $composableBuilder(
      column: $table.autoBackupEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get backupDirectory => $composableBuilder(
      column: $table.backupDirectory,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastBackupAt => $composableBuilder(
      column: $table.lastBackupAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
      column: $table.onboardingCompleted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get disclaimerAcknowledged => $composableBuilder(
      column: $table.disclaimerAcknowledged,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dashboardRange => $composableBuilder(
      column: $table.dashboardRange,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get quoteGatewayUrl => $composableBuilder(
      column: $table.quoteGatewayUrl,
      builder: (column) => ColumnOrderings(column));
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get theme =>
      $composableBuilder(column: $table.theme, builder: (column) => column);

  GeneratedColumn<String> get accentPalette => $composableBuilder(
      column: $table.accentPalette, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency, builder: (column) => column);

  GeneratedColumn<String> get priceColorScheme => $composableBuilder(
      column: $table.priceColorScheme, builder: (column) => column);

  GeneratedColumn<bool> get appLockEnabled => $composableBuilder(
      column: $table.appLockEnabled, builder: (column) => column);

  GeneratedColumn<bool> get autoBackupEnabled => $composableBuilder(
      column: $table.autoBackupEnabled, builder: (column) => column);

  GeneratedColumn<String> get backupDirectory => $composableBuilder(
      column: $table.backupDirectory, builder: (column) => column);

  GeneratedColumn<DateTime> get lastBackupAt => $composableBuilder(
      column: $table.lastBackupAt, builder: (column) => column);

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
      column: $table.onboardingCompleted, builder: (column) => column);

  GeneratedColumn<bool> get disclaimerAcknowledged => $composableBuilder(
      column: $table.disclaimerAcknowledged, builder: (column) => column);

  GeneratedColumn<String> get dashboardRange => $composableBuilder(
      column: $table.dashboardRange, builder: (column) => column);

  GeneratedColumn<String> get quoteGatewayUrl => $composableBuilder(
      column: $table.quoteGatewayUrl, builder: (column) => column);
}

class $$AppSettingsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AppSettingsTableTable,
    AppSettingsTableData,
    $$AppSettingsTableTableFilterComposer,
    $$AppSettingsTableTableOrderingComposer,
    $$AppSettingsTableTableAnnotationComposer,
    $$AppSettingsTableTableCreateCompanionBuilder,
    $$AppSettingsTableTableUpdateCompanionBuilder,
    (
      AppSettingsTableData,
      BaseReferences<_$AppDatabase, $AppSettingsTableTable,
          AppSettingsTableData>
    ),
    AppSettingsTableData,
    PrefetchHooks Function()> {
  $$AppSettingsTableTableTableManager(
      _$AppDatabase db, $AppSettingsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> theme = const Value.absent(),
            Value<String> accentPalette = const Value.absent(),
            Value<String> language = const Value.absent(),
            Value<String> baseCurrency = const Value.absent(),
            Value<String> priceColorScheme = const Value.absent(),
            Value<bool> appLockEnabled = const Value.absent(),
            Value<bool> autoBackupEnabled = const Value.absent(),
            Value<String?> backupDirectory = const Value.absent(),
            Value<DateTime?> lastBackupAt = const Value.absent(),
            Value<bool> onboardingCompleted = const Value.absent(),
            Value<bool> disclaimerAcknowledged = const Value.absent(),
            Value<String?> dashboardRange = const Value.absent(),
            Value<String?> quoteGatewayUrl = const Value.absent(),
          }) =>
              AppSettingsTableCompanion(
            id: id,
            theme: theme,
            accentPalette: accentPalette,
            language: language,
            baseCurrency: baseCurrency,
            priceColorScheme: priceColorScheme,
            appLockEnabled: appLockEnabled,
            autoBackupEnabled: autoBackupEnabled,
            backupDirectory: backupDirectory,
            lastBackupAt: lastBackupAt,
            onboardingCompleted: onboardingCompleted,
            disclaimerAcknowledged: disclaimerAcknowledged,
            dashboardRange: dashboardRange,
            quoteGatewayUrl: quoteGatewayUrl,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> theme = const Value.absent(),
            Value<String> accentPalette = const Value.absent(),
            Value<String> language = const Value.absent(),
            Value<String> baseCurrency = const Value.absent(),
            Value<String> priceColorScheme = const Value.absent(),
            Value<bool> appLockEnabled = const Value.absent(),
            Value<bool> autoBackupEnabled = const Value.absent(),
            Value<String?> backupDirectory = const Value.absent(),
            Value<DateTime?> lastBackupAt = const Value.absent(),
            Value<bool> onboardingCompleted = const Value.absent(),
            Value<bool> disclaimerAcknowledged = const Value.absent(),
            Value<String?> dashboardRange = const Value.absent(),
            Value<String?> quoteGatewayUrl = const Value.absent(),
          }) =>
              AppSettingsTableCompanion.insert(
            id: id,
            theme: theme,
            accentPalette: accentPalette,
            language: language,
            baseCurrency: baseCurrency,
            priceColorScheme: priceColorScheme,
            appLockEnabled: appLockEnabled,
            autoBackupEnabled: autoBackupEnabled,
            backupDirectory: backupDirectory,
            lastBackupAt: lastBackupAt,
            onboardingCompleted: onboardingCompleted,
            disclaimerAcknowledged: disclaimerAcknowledged,
            dashboardRange: dashboardRange,
            quoteGatewayUrl: quoteGatewayUrl,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AppSettingsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AppSettingsTableTable,
    AppSettingsTableData,
    $$AppSettingsTableTableFilterComposer,
    $$AppSettingsTableTableOrderingComposer,
    $$AppSettingsTableTableAnnotationComposer,
    $$AppSettingsTableTableCreateCompanionBuilder,
    $$AppSettingsTableTableUpdateCompanionBuilder,
    (
      AppSettingsTableData,
      BaseReferences<_$AppDatabase, $AppSettingsTableTable,
          AppSettingsTableData>
    ),
    AppSettingsTableData,
    PrefetchHooks Function()>;
typedef $$PriceCachesTableCreateCompanionBuilder = PriceCachesCompanion
    Function({
  Value<int> id,
  required String symbol,
  required AssetCategory category,
  required String price,
  required String currency,
  Value<String?> dayChangePercent,
  required DateTime fetchedAt,
  required PriceSource source,
});
typedef $$PriceCachesTableUpdateCompanionBuilder = PriceCachesCompanion
    Function({
  Value<int> id,
  Value<String> symbol,
  Value<AssetCategory> category,
  Value<String> price,
  Value<String> currency,
  Value<String?> dayChangePercent,
  Value<DateTime> fetchedAt,
  Value<PriceSource> source,
});

class $$PriceCachesTableFilterComposer
    extends Composer<_$AppDatabase, $PriceCachesTable> {
  $$PriceCachesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get symbol => $composableBuilder(
      column: $table.symbol, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<AssetCategory, AssetCategory, String>
      get category => $composableBuilder(
          column: $table.category,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dayChangePercent => $composableBuilder(
      column: $table.dayChangePercent,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<PriceSource, PriceSource, String> get source =>
      $composableBuilder(
          column: $table.source,
          builder: (column) => ColumnWithTypeConverterFilters(column));
}

class $$PriceCachesTableOrderingComposer
    extends Composer<_$AppDatabase, $PriceCachesTable> {
  $$PriceCachesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get symbol => $composableBuilder(
      column: $table.symbol, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dayChangePercent => $composableBuilder(
      column: $table.dayChangePercent,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));
}

class $$PriceCachesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PriceCachesTable> {
  $$PriceCachesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AssetCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get dayChangePercent => $composableBuilder(
      column: $table.dayChangePercent, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PriceSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$PriceCachesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PriceCachesTable,
    PriceCache,
    $$PriceCachesTableFilterComposer,
    $$PriceCachesTableOrderingComposer,
    $$PriceCachesTableAnnotationComposer,
    $$PriceCachesTableCreateCompanionBuilder,
    $$PriceCachesTableUpdateCompanionBuilder,
    (PriceCache, BaseReferences<_$AppDatabase, $PriceCachesTable, PriceCache>),
    PriceCache,
    PrefetchHooks Function()> {
  $$PriceCachesTableTableManager(_$AppDatabase db, $PriceCachesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PriceCachesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PriceCachesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PriceCachesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> symbol = const Value.absent(),
            Value<AssetCategory> category = const Value.absent(),
            Value<String> price = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String?> dayChangePercent = const Value.absent(),
            Value<DateTime> fetchedAt = const Value.absent(),
            Value<PriceSource> source = const Value.absent(),
          }) =>
              PriceCachesCompanion(
            id: id,
            symbol: symbol,
            category: category,
            price: price,
            currency: currency,
            dayChangePercent: dayChangePercent,
            fetchedAt: fetchedAt,
            source: source,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String symbol,
            required AssetCategory category,
            required String price,
            required String currency,
            Value<String?> dayChangePercent = const Value.absent(),
            required DateTime fetchedAt,
            required PriceSource source,
          }) =>
              PriceCachesCompanion.insert(
            id: id,
            symbol: symbol,
            category: category,
            price: price,
            currency: currency,
            dayChangePercent: dayChangePercent,
            fetchedAt: fetchedAt,
            source: source,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PriceCachesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PriceCachesTable,
    PriceCache,
    $$PriceCachesTableFilterComposer,
    $$PriceCachesTableOrderingComposer,
    $$PriceCachesTableAnnotationComposer,
    $$PriceCachesTableCreateCompanionBuilder,
    $$PriceCachesTableUpdateCompanionBuilder,
    (PriceCache, BaseReferences<_$AppDatabase, $PriceCachesTable, PriceCache>),
    PriceCache,
    PrefetchHooks Function()>;
typedef $$PortfolioSnapshotsTableCreateCompanionBuilder
    = PortfolioSnapshotsCompanion Function({
  Value<int> id,
  required DateTime date,
  required String totalValue,
  required String totalCost,
  required String baseCurrency,
  required int holdingCount,
});
typedef $$PortfolioSnapshotsTableUpdateCompanionBuilder
    = PortfolioSnapshotsCompanion Function({
  Value<int> id,
  Value<DateTime> date,
  Value<String> totalValue,
  Value<String> totalCost,
  Value<String> baseCurrency,
  Value<int> holdingCount,
});

class $$PortfolioSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $PortfolioSnapshotsTable> {
  $$PortfolioSnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get totalValue => $composableBuilder(
      column: $table.totalValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get totalCost => $composableBuilder(
      column: $table.totalCost, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get holdingCount => $composableBuilder(
      column: $table.holdingCount, builder: (column) => ColumnFilters(column));
}

class $$PortfolioSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $PortfolioSnapshotsTable> {
  $$PortfolioSnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get totalValue => $composableBuilder(
      column: $table.totalValue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get totalCost => $composableBuilder(
      column: $table.totalCost, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get holdingCount => $composableBuilder(
      column: $table.holdingCount,
      builder: (column) => ColumnOrderings(column));
}

class $$PortfolioSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PortfolioSnapshotsTable> {
  $$PortfolioSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get totalValue => $composableBuilder(
      column: $table.totalValue, builder: (column) => column);

  GeneratedColumn<String> get totalCost =>
      $composableBuilder(column: $table.totalCost, builder: (column) => column);

  GeneratedColumn<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency, builder: (column) => column);

  GeneratedColumn<int> get holdingCount => $composableBuilder(
      column: $table.holdingCount, builder: (column) => column);
}

class $$PortfolioSnapshotsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PortfolioSnapshotsTable,
    PortfolioSnapshot,
    $$PortfolioSnapshotsTableFilterComposer,
    $$PortfolioSnapshotsTableOrderingComposer,
    $$PortfolioSnapshotsTableAnnotationComposer,
    $$PortfolioSnapshotsTableCreateCompanionBuilder,
    $$PortfolioSnapshotsTableUpdateCompanionBuilder,
    (
      PortfolioSnapshot,
      BaseReferences<_$AppDatabase, $PortfolioSnapshotsTable, PortfolioSnapshot>
    ),
    PortfolioSnapshot,
    PrefetchHooks Function()> {
  $$PortfolioSnapshotsTableTableManager(
      _$AppDatabase db, $PortfolioSnapshotsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PortfolioSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PortfolioSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PortfolioSnapshotsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<String> totalValue = const Value.absent(),
            Value<String> totalCost = const Value.absent(),
            Value<String> baseCurrency = const Value.absent(),
            Value<int> holdingCount = const Value.absent(),
          }) =>
              PortfolioSnapshotsCompanion(
            id: id,
            date: date,
            totalValue: totalValue,
            totalCost: totalCost,
            baseCurrency: baseCurrency,
            holdingCount: holdingCount,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime date,
            required String totalValue,
            required String totalCost,
            required String baseCurrency,
            required int holdingCount,
          }) =>
              PortfolioSnapshotsCompanion.insert(
            id: id,
            date: date,
            totalValue: totalValue,
            totalCost: totalCost,
            baseCurrency: baseCurrency,
            holdingCount: holdingCount,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PortfolioSnapshotsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PortfolioSnapshotsTable,
    PortfolioSnapshot,
    $$PortfolioSnapshotsTableFilterComposer,
    $$PortfolioSnapshotsTableOrderingComposer,
    $$PortfolioSnapshotsTableAnnotationComposer,
    $$PortfolioSnapshotsTableCreateCompanionBuilder,
    $$PortfolioSnapshotsTableUpdateCompanionBuilder,
    (
      PortfolioSnapshot,
      BaseReferences<_$AppDatabase, $PortfolioSnapshotsTable, PortfolioSnapshot>
    ),
    PortfolioSnapshot,
    PrefetchHooks Function()>;
typedef $$AllocationTargetsTableCreateCompanionBuilder
    = AllocationTargetsCompanion Function({
  required AssetCategory category,
  required int percentage,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$AllocationTargetsTableUpdateCompanionBuilder
    = AllocationTargetsCompanion Function({
  Value<AssetCategory> category,
  Value<int> percentage,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$AllocationTargetsTableFilterComposer
    extends Composer<_$AppDatabase, $AllocationTargetsTable> {
  $$AllocationTargetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<AssetCategory, AssetCategory, String>
      get category => $composableBuilder(
          column: $table.category,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get percentage => $composableBuilder(
      column: $table.percentage, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$AllocationTargetsTableOrderingComposer
    extends Composer<_$AppDatabase, $AllocationTargetsTable> {
  $$AllocationTargetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get percentage => $composableBuilder(
      column: $table.percentage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$AllocationTargetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AllocationTargetsTable> {
  $$AllocationTargetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<AssetCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get percentage => $composableBuilder(
      column: $table.percentage, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AllocationTargetsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AllocationTargetsTable,
    AllocationTarget,
    $$AllocationTargetsTableFilterComposer,
    $$AllocationTargetsTableOrderingComposer,
    $$AllocationTargetsTableAnnotationComposer,
    $$AllocationTargetsTableCreateCompanionBuilder,
    $$AllocationTargetsTableUpdateCompanionBuilder,
    (
      AllocationTarget,
      BaseReferences<_$AppDatabase, $AllocationTargetsTable, AllocationTarget>
    ),
    AllocationTarget,
    PrefetchHooks Function()> {
  $$AllocationTargetsTableTableManager(
      _$AppDatabase db, $AllocationTargetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AllocationTargetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AllocationTargetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AllocationTargetsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<AssetCategory> category = const Value.absent(),
            Value<int> percentage = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AllocationTargetsCompanion(
            category: category,
            percentage: percentage,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required AssetCategory category,
            required int percentage,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              AllocationTargetsCompanion.insert(
            category: category,
            percentage: percentage,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AllocationTargetsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AllocationTargetsTable,
    AllocationTarget,
    $$AllocationTargetsTableFilterComposer,
    $$AllocationTargetsTableOrderingComposer,
    $$AllocationTargetsTableAnnotationComposer,
    $$AllocationTargetsTableCreateCompanionBuilder,
    $$AllocationTargetsTableUpdateCompanionBuilder,
    (
      AllocationTarget,
      BaseReferences<_$AppDatabase, $AllocationTargetsTable, AllocationTarget>
    ),
    AllocationTarget,
    PrefetchHooks Function()>;
typedef $$HistoryCachesTableCreateCompanionBuilder = HistoryCachesCompanion
    Function({
  required String symbol,
  required AssetCategory category,
  required String range,
  required String payload,
  required DateTime fetchedAt,
  Value<int> rowid,
});
typedef $$HistoryCachesTableUpdateCompanionBuilder = HistoryCachesCompanion
    Function({
  Value<String> symbol,
  Value<AssetCategory> category,
  Value<String> range,
  Value<String> payload,
  Value<DateTime> fetchedAt,
  Value<int> rowid,
});

class $$HistoryCachesTableFilterComposer
    extends Composer<_$AppDatabase, $HistoryCachesTable> {
  $$HistoryCachesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get symbol => $composableBuilder(
      column: $table.symbol, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<AssetCategory, AssetCategory, String>
      get category => $composableBuilder(
          column: $table.category,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get range => $composableBuilder(
      column: $table.range, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnFilters(column));
}

class $$HistoryCachesTableOrderingComposer
    extends Composer<_$AppDatabase, $HistoryCachesTable> {
  $$HistoryCachesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get symbol => $composableBuilder(
      column: $table.symbol, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get range => $composableBuilder(
      column: $table.range, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$HistoryCachesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HistoryCachesTable> {
  $$HistoryCachesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AssetCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get range =>
      $composableBuilder(column: $table.range, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$HistoryCachesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $HistoryCachesTable,
    HistoryCache,
    $$HistoryCachesTableFilterComposer,
    $$HistoryCachesTableOrderingComposer,
    $$HistoryCachesTableAnnotationComposer,
    $$HistoryCachesTableCreateCompanionBuilder,
    $$HistoryCachesTableUpdateCompanionBuilder,
    (
      HistoryCache,
      BaseReferences<_$AppDatabase, $HistoryCachesTable, HistoryCache>
    ),
    HistoryCache,
    PrefetchHooks Function()> {
  $$HistoryCachesTableTableManager(_$AppDatabase db, $HistoryCachesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistoryCachesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HistoryCachesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HistoryCachesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> symbol = const Value.absent(),
            Value<AssetCategory> category = const Value.absent(),
            Value<String> range = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<DateTime> fetchedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HistoryCachesCompanion(
            symbol: symbol,
            category: category,
            range: range,
            payload: payload,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String symbol,
            required AssetCategory category,
            required String range,
            required String payload,
            required DateTime fetchedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              HistoryCachesCompanion.insert(
            symbol: symbol,
            category: category,
            range: range,
            payload: payload,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$HistoryCachesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $HistoryCachesTable,
    HistoryCache,
    $$HistoryCachesTableFilterComposer,
    $$HistoryCachesTableOrderingComposer,
    $$HistoryCachesTableAnnotationComposer,
    $$HistoryCachesTableCreateCompanionBuilder,
    $$HistoryCachesTableUpdateCompanionBuilder,
    (
      HistoryCache,
      BaseReferences<_$AppDatabase, $HistoryCachesTable, HistoryCache>
    ),
    HistoryCache,
    PrefetchHooks Function()>;
typedef $$FxHistoryCachesTableCreateCompanionBuilder = FxHistoryCachesCompanion
    Function({
  required String base,
  required String target,
  required String range,
  required String payload,
  required DateTime fetchedAt,
  Value<int> rowid,
});
typedef $$FxHistoryCachesTableUpdateCompanionBuilder = FxHistoryCachesCompanion
    Function({
  Value<String> base,
  Value<String> target,
  Value<String> range,
  Value<String> payload,
  Value<DateTime> fetchedAt,
  Value<int> rowid,
});

class $$FxHistoryCachesTableFilterComposer
    extends Composer<_$AppDatabase, $FxHistoryCachesTable> {
  $$FxHistoryCachesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get base => $composableBuilder(
      column: $table.base, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get target => $composableBuilder(
      column: $table.target, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get range => $composableBuilder(
      column: $table.range, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnFilters(column));
}

class $$FxHistoryCachesTableOrderingComposer
    extends Composer<_$AppDatabase, $FxHistoryCachesTable> {
  $$FxHistoryCachesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get base => $composableBuilder(
      column: $table.base, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get target => $composableBuilder(
      column: $table.target, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get range => $composableBuilder(
      column: $table.range, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$FxHistoryCachesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FxHistoryCachesTable> {
  $$FxHistoryCachesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get base =>
      $composableBuilder(column: $table.base, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get range =>
      $composableBuilder(column: $table.range, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$FxHistoryCachesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FxHistoryCachesTable,
    FxHistoryCache,
    $$FxHistoryCachesTableFilterComposer,
    $$FxHistoryCachesTableOrderingComposer,
    $$FxHistoryCachesTableAnnotationComposer,
    $$FxHistoryCachesTableCreateCompanionBuilder,
    $$FxHistoryCachesTableUpdateCompanionBuilder,
    (
      FxHistoryCache,
      BaseReferences<_$AppDatabase, $FxHistoryCachesTable, FxHistoryCache>
    ),
    FxHistoryCache,
    PrefetchHooks Function()> {
  $$FxHistoryCachesTableTableManager(
      _$AppDatabase db, $FxHistoryCachesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FxHistoryCachesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FxHistoryCachesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FxHistoryCachesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> base = const Value.absent(),
            Value<String> target = const Value.absent(),
            Value<String> range = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<DateTime> fetchedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FxHistoryCachesCompanion(
            base: base,
            target: target,
            range: range,
            payload: payload,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String base,
            required String target,
            required String range,
            required String payload,
            required DateTime fetchedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              FxHistoryCachesCompanion.insert(
            base: base,
            target: target,
            range: range,
            payload: payload,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$FxHistoryCachesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FxHistoryCachesTable,
    FxHistoryCache,
    $$FxHistoryCachesTableFilterComposer,
    $$FxHistoryCachesTableOrderingComposer,
    $$FxHistoryCachesTableAnnotationComposer,
    $$FxHistoryCachesTableCreateCompanionBuilder,
    $$FxHistoryCachesTableUpdateCompanionBuilder,
    (
      FxHistoryCache,
      BaseReferences<_$AppDatabase, $FxHistoryCachesTable, FxHistoryCache>
    ),
    FxHistoryCache,
    PrefetchHooks Function()>;
typedef $$FxRatesCachesTableCreateCompanionBuilder = FxRatesCachesCompanion
    Function({
  required String base,
  required String payload,
  required DateTime fetchedAt,
  Value<int> rowid,
});
typedef $$FxRatesCachesTableUpdateCompanionBuilder = FxRatesCachesCompanion
    Function({
  Value<String> base,
  Value<String> payload,
  Value<DateTime> fetchedAt,
  Value<int> rowid,
});

class $$FxRatesCachesTableFilterComposer
    extends Composer<_$AppDatabase, $FxRatesCachesTable> {
  $$FxRatesCachesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get base => $composableBuilder(
      column: $table.base, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnFilters(column));
}

class $$FxRatesCachesTableOrderingComposer
    extends Composer<_$AppDatabase, $FxRatesCachesTable> {
  $$FxRatesCachesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get base => $composableBuilder(
      column: $table.base, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$FxRatesCachesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FxRatesCachesTable> {
  $$FxRatesCachesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get base =>
      $composableBuilder(column: $table.base, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$FxRatesCachesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FxRatesCachesTable,
    FxRatesCache,
    $$FxRatesCachesTableFilterComposer,
    $$FxRatesCachesTableOrderingComposer,
    $$FxRatesCachesTableAnnotationComposer,
    $$FxRatesCachesTableCreateCompanionBuilder,
    $$FxRatesCachesTableUpdateCompanionBuilder,
    (
      FxRatesCache,
      BaseReferences<_$AppDatabase, $FxRatesCachesTable, FxRatesCache>
    ),
    FxRatesCache,
    PrefetchHooks Function()> {
  $$FxRatesCachesTableTableManager(_$AppDatabase db, $FxRatesCachesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FxRatesCachesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FxRatesCachesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FxRatesCachesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> base = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<DateTime> fetchedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FxRatesCachesCompanion(
            base: base,
            payload: payload,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String base,
            required String payload,
            required DateTime fetchedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              FxRatesCachesCompanion.insert(
            base: base,
            payload: payload,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$FxRatesCachesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FxRatesCachesTable,
    FxRatesCache,
    $$FxRatesCachesTableFilterComposer,
    $$FxRatesCachesTableOrderingComposer,
    $$FxRatesCachesTableAnnotationComposer,
    $$FxRatesCachesTableCreateCompanionBuilder,
    $$FxRatesCachesTableUpdateCompanionBuilder,
    (
      FxRatesCache,
      BaseReferences<_$AppDatabase, $FxRatesCachesTable, FxRatesCache>
    ),
    FxRatesCache,
    PrefetchHooks Function()>;
typedef $$TrendSeriesCachesTableCreateCompanionBuilder
    = TrendSeriesCachesCompanion Function({
  required String range,
  required String baseCurrency,
  required String payload,
  required DateTime fetchedAt,
  Value<int> rowid,
});
typedef $$TrendSeriesCachesTableUpdateCompanionBuilder
    = TrendSeriesCachesCompanion Function({
  Value<String> range,
  Value<String> baseCurrency,
  Value<String> payload,
  Value<DateTime> fetchedAt,
  Value<int> rowid,
});

class $$TrendSeriesCachesTableFilterComposer
    extends Composer<_$AppDatabase, $TrendSeriesCachesTable> {
  $$TrendSeriesCachesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get range => $composableBuilder(
      column: $table.range, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnFilters(column));
}

class $$TrendSeriesCachesTableOrderingComposer
    extends Composer<_$AppDatabase, $TrendSeriesCachesTable> {
  $$TrendSeriesCachesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get range => $composableBuilder(
      column: $table.range, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$TrendSeriesCachesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrendSeriesCachesTable> {
  $$TrendSeriesCachesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get range =>
      $composableBuilder(column: $table.range, builder: (column) => column);

  GeneratedColumn<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$TrendSeriesCachesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TrendSeriesCachesTable,
    TrendSeriesCache,
    $$TrendSeriesCachesTableFilterComposer,
    $$TrendSeriesCachesTableOrderingComposer,
    $$TrendSeriesCachesTableAnnotationComposer,
    $$TrendSeriesCachesTableCreateCompanionBuilder,
    $$TrendSeriesCachesTableUpdateCompanionBuilder,
    (
      TrendSeriesCache,
      BaseReferences<_$AppDatabase, $TrendSeriesCachesTable, TrendSeriesCache>
    ),
    TrendSeriesCache,
    PrefetchHooks Function()> {
  $$TrendSeriesCachesTableTableManager(
      _$AppDatabase db, $TrendSeriesCachesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrendSeriesCachesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrendSeriesCachesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrendSeriesCachesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> range = const Value.absent(),
            Value<String> baseCurrency = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<DateTime> fetchedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TrendSeriesCachesCompanion(
            range: range,
            baseCurrency: baseCurrency,
            payload: payload,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String range,
            required String baseCurrency,
            required String payload,
            required DateTime fetchedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              TrendSeriesCachesCompanion.insert(
            range: range,
            baseCurrency: baseCurrency,
            payload: payload,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TrendSeriesCachesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TrendSeriesCachesTable,
    TrendSeriesCache,
    $$TrendSeriesCachesTableFilterComposer,
    $$TrendSeriesCachesTableOrderingComposer,
    $$TrendSeriesCachesTableAnnotationComposer,
    $$TrendSeriesCachesTableCreateCompanionBuilder,
    $$TrendSeriesCachesTableUpdateCompanionBuilder,
    (
      TrendSeriesCache,
      BaseReferences<_$AppDatabase, $TrendSeriesCachesTable, TrendSeriesCache>
    ),
    TrendSeriesCache,
    PrefetchHooks Function()>;
typedef $$NotificationSettingsTableTableCreateCompanionBuilder
    = NotificationSettingsTableCompanion Function({
  required String kind,
  Value<bool> enabled,
  Value<String?> timeOfDay,
  Value<String?> configJson,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$NotificationSettingsTableTableUpdateCompanionBuilder
    = NotificationSettingsTableCompanion Function({
  Value<String> kind,
  Value<bool> enabled,
  Value<String?> timeOfDay,
  Value<String?> configJson,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$NotificationSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationSettingsTableTable> {
  $$NotificationSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get timeOfDay => $composableBuilder(
      column: $table.timeOfDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get configJson => $composableBuilder(
      column: $table.configJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$NotificationSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationSettingsTableTable> {
  $$NotificationSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get timeOfDay => $composableBuilder(
      column: $table.timeOfDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get configJson => $composableBuilder(
      column: $table.configJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$NotificationSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationSettingsTableTable> {
  $$NotificationSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get timeOfDay =>
      $composableBuilder(column: $table.timeOfDay, builder: (column) => column);

  GeneratedColumn<String> get configJson => $composableBuilder(
      column: $table.configJson, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$NotificationSettingsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $NotificationSettingsTableTable,
    NotificationSettingRow,
    $$NotificationSettingsTableTableFilterComposer,
    $$NotificationSettingsTableTableOrderingComposer,
    $$NotificationSettingsTableTableAnnotationComposer,
    $$NotificationSettingsTableTableCreateCompanionBuilder,
    $$NotificationSettingsTableTableUpdateCompanionBuilder,
    (
      NotificationSettingRow,
      BaseReferences<_$AppDatabase, $NotificationSettingsTableTable,
          NotificationSettingRow>
    ),
    NotificationSettingRow,
    PrefetchHooks Function()> {
  $$NotificationSettingsTableTableTableManager(
      _$AppDatabase db, $NotificationSettingsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationSettingsTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationSettingsTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotificationSettingsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> kind = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<String?> timeOfDay = const Value.absent(),
            Value<String?> configJson = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NotificationSettingsTableCompanion(
            kind: kind,
            enabled: enabled,
            timeOfDay: timeOfDay,
            configJson: configJson,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String kind,
            Value<bool> enabled = const Value.absent(),
            Value<String?> timeOfDay = const Value.absent(),
            Value<String?> configJson = const Value.absent(),
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              NotificationSettingsTableCompanion.insert(
            kind: kind,
            enabled: enabled,
            timeOfDay: timeOfDay,
            configJson: configJson,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$NotificationSettingsTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $NotificationSettingsTableTable,
        NotificationSettingRow,
        $$NotificationSettingsTableTableFilterComposer,
        $$NotificationSettingsTableTableOrderingComposer,
        $$NotificationSettingsTableTableAnnotationComposer,
        $$NotificationSettingsTableTableCreateCompanionBuilder,
        $$NotificationSettingsTableTableUpdateCompanionBuilder,
        (
          NotificationSettingRow,
          BaseReferences<_$AppDatabase, $NotificationSettingsTableTable,
              NotificationSettingRow>
        ),
        NotificationSettingRow,
        PrefetchHooks Function()>;
typedef $$NotificationLogTableTableCreateCompanionBuilder
    = NotificationLogTableCompanion Function({
  Value<int> id,
  required String kind,
  Value<String?> ref,
  required DateTime firedAt,
  Value<String?> payloadSnapshot,
});
typedef $$NotificationLogTableTableUpdateCompanionBuilder
    = NotificationLogTableCompanion Function({
  Value<int> id,
  Value<String> kind,
  Value<String?> ref,
  Value<DateTime> firedAt,
  Value<String?> payloadSnapshot,
});

class $$NotificationLogTableTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationLogTableTable> {
  $$NotificationLogTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ref => $composableBuilder(
      column: $table.ref, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get firedAt => $composableBuilder(
      column: $table.firedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadSnapshot => $composableBuilder(
      column: $table.payloadSnapshot,
      builder: (column) => ColumnFilters(column));
}

class $$NotificationLogTableTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationLogTableTable> {
  $$NotificationLogTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ref => $composableBuilder(
      column: $table.ref, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get firedAt => $composableBuilder(
      column: $table.firedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadSnapshot => $composableBuilder(
      column: $table.payloadSnapshot,
      builder: (column) => ColumnOrderings(column));
}

class $$NotificationLogTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationLogTableTable> {
  $$NotificationLogTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get ref =>
      $composableBuilder(column: $table.ref, builder: (column) => column);

  GeneratedColumn<DateTime> get firedAt =>
      $composableBuilder(column: $table.firedAt, builder: (column) => column);

  GeneratedColumn<String> get payloadSnapshot => $composableBuilder(
      column: $table.payloadSnapshot, builder: (column) => column);
}

class $$NotificationLogTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $NotificationLogTableTable,
    NotificationLogRow,
    $$NotificationLogTableTableFilterComposer,
    $$NotificationLogTableTableOrderingComposer,
    $$NotificationLogTableTableAnnotationComposer,
    $$NotificationLogTableTableCreateCompanionBuilder,
    $$NotificationLogTableTableUpdateCompanionBuilder,
    (
      NotificationLogRow,
      BaseReferences<_$AppDatabase, $NotificationLogTableTable,
          NotificationLogRow>
    ),
    NotificationLogRow,
    PrefetchHooks Function()> {
  $$NotificationLogTableTableTableManager(
      _$AppDatabase db, $NotificationLogTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationLogTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationLogTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotificationLogTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String?> ref = const Value.absent(),
            Value<DateTime> firedAt = const Value.absent(),
            Value<String?> payloadSnapshot = const Value.absent(),
          }) =>
              NotificationLogTableCompanion(
            id: id,
            kind: kind,
            ref: ref,
            firedAt: firedAt,
            payloadSnapshot: payloadSnapshot,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String kind,
            Value<String?> ref = const Value.absent(),
            required DateTime firedAt,
            Value<String?> payloadSnapshot = const Value.absent(),
          }) =>
              NotificationLogTableCompanion.insert(
            id: id,
            kind: kind,
            ref: ref,
            firedAt: firedAt,
            payloadSnapshot: payloadSnapshot,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$NotificationLogTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $NotificationLogTableTable,
        NotificationLogRow,
        $$NotificationLogTableTableFilterComposer,
        $$NotificationLogTableTableOrderingComposer,
        $$NotificationLogTableTableAnnotationComposer,
        $$NotificationLogTableTableCreateCompanionBuilder,
        $$NotificationLogTableTableUpdateCompanionBuilder,
        (
          NotificationLogRow,
          BaseReferences<_$AppDatabase, $NotificationLogTableTable,
              NotificationLogRow>
        ),
        NotificationLogRow,
        PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AssetsTableTableManager get assets =>
      $$AssetsTableTableManager(_db, _db.assets);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
  $$PriceCachesTableTableManager get priceCaches =>
      $$PriceCachesTableTableManager(_db, _db.priceCaches);
  $$PortfolioSnapshotsTableTableManager get portfolioSnapshots =>
      $$PortfolioSnapshotsTableTableManager(_db, _db.portfolioSnapshots);
  $$AllocationTargetsTableTableManager get allocationTargets =>
      $$AllocationTargetsTableTableManager(_db, _db.allocationTargets);
  $$HistoryCachesTableTableManager get historyCaches =>
      $$HistoryCachesTableTableManager(_db, _db.historyCaches);
  $$FxHistoryCachesTableTableManager get fxHistoryCaches =>
      $$FxHistoryCachesTableTableManager(_db, _db.fxHistoryCaches);
  $$FxRatesCachesTableTableManager get fxRatesCaches =>
      $$FxRatesCachesTableTableManager(_db, _db.fxRatesCaches);
  $$TrendSeriesCachesTableTableManager get trendSeriesCaches =>
      $$TrendSeriesCachesTableTableManager(_db, _db.trendSeriesCaches);
  $$NotificationSettingsTableTableTableManager get notificationSettingsTable =>
      $$NotificationSettingsTableTableTableManager(
          _db, _db.notificationSettingsTable);
  $$NotificationLogTableTableTableManager get notificationLogTable =>
      $$NotificationLogTableTableTableManager(_db, _db.notificationLogTable);
}
