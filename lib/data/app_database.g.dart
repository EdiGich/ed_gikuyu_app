// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UnitsTable extends Units with TableInfo<$UnitsTable, Unit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _titleKikuyuMeta =
      const VerificationMeta('titleKikuyu');
  @override
  late final GeneratedColumn<String> titleKikuyu = GeneratedColumn<String>(
      'title_kikuyu', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleSwahiliMeta =
      const VerificationMeta('titleSwahili');
  @override
  late final GeneratedColumn<String> titleSwahili = GeneratedColumn<String>(
      'title_swahili', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _totalLessonsMeta =
      const VerificationMeta('totalLessons');
  @override
  late final GeneratedColumn<int> totalLessons = GeneratedColumn<int>(
      'total_lessons', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(6));
  static const VerificationMeta _completedLessonsMeta =
      const VerificationMeta('completedLessons');
  @override
  late final GeneratedColumn<int> completedLessons = GeneratedColumn<int>(
      'completed_lessons', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isDownloadedMeta =
      const VerificationMeta('isDownloaded');
  @override
  late final GeneratedColumn<bool> isDownloaded = GeneratedColumn<bool>(
      'is_downloaded', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_downloaded" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        titleKikuyu,
        titleSwahili,
        description,
        totalLessons,
        completedLessons,
        isDownloaded
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'units';
  @override
  VerificationContext validateIntegrity(Insertable<Unit> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title_kikuyu')) {
      context.handle(
          _titleKikuyuMeta,
          titleKikuyu.isAcceptableOrUnknown(
              data['title_kikuyu']!, _titleKikuyuMeta));
    } else if (isInserting) {
      context.missing(_titleKikuyuMeta);
    }
    if (data.containsKey('title_swahili')) {
      context.handle(
          _titleSwahiliMeta,
          titleSwahili.isAcceptableOrUnknown(
              data['title_swahili']!, _titleSwahiliMeta));
    } else if (isInserting) {
      context.missing(_titleSwahiliMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('total_lessons')) {
      context.handle(
          _totalLessonsMeta,
          totalLessons.isAcceptableOrUnknown(
              data['total_lessons']!, _totalLessonsMeta));
    }
    if (data.containsKey('completed_lessons')) {
      context.handle(
          _completedLessonsMeta,
          completedLessons.isAcceptableOrUnknown(
              data['completed_lessons']!, _completedLessonsMeta));
    }
    if (data.containsKey('is_downloaded')) {
      context.handle(
          _isDownloadedMeta,
          isDownloaded.isAcceptableOrUnknown(
              data['is_downloaded']!, _isDownloadedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Unit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Unit(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      titleKikuyu: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title_kikuyu'])!,
      titleSwahili: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title_swahili'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      totalLessons: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_lessons'])!,
      completedLessons: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}completed_lessons'])!,
      isDownloaded: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_downloaded'])!,
    );
  }

  @override
  $UnitsTable createAlias(String alias) {
    return $UnitsTable(attachedDatabase, alias);
  }
}

class Unit extends DataClass implements Insertable<Unit> {
  final int id;
  final String titleKikuyu;
  final String titleSwahili;
  final String description;
  final int totalLessons;
  final int completedLessons;
  final bool isDownloaded;
  const Unit(
      {required this.id,
      required this.titleKikuyu,
      required this.titleSwahili,
      required this.description,
      required this.totalLessons,
      required this.completedLessons,
      required this.isDownloaded});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title_kikuyu'] = Variable<String>(titleKikuyu);
    map['title_swahili'] = Variable<String>(titleSwahili);
    map['description'] = Variable<String>(description);
    map['total_lessons'] = Variable<int>(totalLessons);
    map['completed_lessons'] = Variable<int>(completedLessons);
    map['is_downloaded'] = Variable<bool>(isDownloaded);
    return map;
  }

  UnitsCompanion toCompanion(bool nullToAbsent) {
    return UnitsCompanion(
      id: Value(id),
      titleKikuyu: Value(titleKikuyu),
      titleSwahili: Value(titleSwahili),
      description: Value(description),
      totalLessons: Value(totalLessons),
      completedLessons: Value(completedLessons),
      isDownloaded: Value(isDownloaded),
    );
  }

  factory Unit.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Unit(
      id: serializer.fromJson<int>(json['id']),
      titleKikuyu: serializer.fromJson<String>(json['titleKikuyu']),
      titleSwahili: serializer.fromJson<String>(json['titleSwahili']),
      description: serializer.fromJson<String>(json['description']),
      totalLessons: serializer.fromJson<int>(json['totalLessons']),
      completedLessons: serializer.fromJson<int>(json['completedLessons']),
      isDownloaded: serializer.fromJson<bool>(json['isDownloaded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'titleKikuyu': serializer.toJson<String>(titleKikuyu),
      'titleSwahili': serializer.toJson<String>(titleSwahili),
      'description': serializer.toJson<String>(description),
      'totalLessons': serializer.toJson<int>(totalLessons),
      'completedLessons': serializer.toJson<int>(completedLessons),
      'isDownloaded': serializer.toJson<bool>(isDownloaded),
    };
  }

  Unit copyWith(
          {int? id,
          String? titleKikuyu,
          String? titleSwahili,
          String? description,
          int? totalLessons,
          int? completedLessons,
          bool? isDownloaded}) =>
      Unit(
        id: id ?? this.id,
        titleKikuyu: titleKikuyu ?? this.titleKikuyu,
        titleSwahili: titleSwahili ?? this.titleSwahili,
        description: description ?? this.description,
        totalLessons: totalLessons ?? this.totalLessons,
        completedLessons: completedLessons ?? this.completedLessons,
        isDownloaded: isDownloaded ?? this.isDownloaded,
      );
  Unit copyWithCompanion(UnitsCompanion data) {
    return Unit(
      id: data.id.present ? data.id.value : this.id,
      titleKikuyu:
          data.titleKikuyu.present ? data.titleKikuyu.value : this.titleKikuyu,
      titleSwahili: data.titleSwahili.present
          ? data.titleSwahili.value
          : this.titleSwahili,
      description:
          data.description.present ? data.description.value : this.description,
      totalLessons: data.totalLessons.present
          ? data.totalLessons.value
          : this.totalLessons,
      completedLessons: data.completedLessons.present
          ? data.completedLessons.value
          : this.completedLessons,
      isDownloaded: data.isDownloaded.present
          ? data.isDownloaded.value
          : this.isDownloaded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Unit(')
          ..write('id: $id, ')
          ..write('titleKikuyu: $titleKikuyu, ')
          ..write('titleSwahili: $titleSwahili, ')
          ..write('description: $description, ')
          ..write('totalLessons: $totalLessons, ')
          ..write('completedLessons: $completedLessons, ')
          ..write('isDownloaded: $isDownloaded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, titleKikuyu, titleSwahili, description,
      totalLessons, completedLessons, isDownloaded);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Unit &&
          other.id == this.id &&
          other.titleKikuyu == this.titleKikuyu &&
          other.titleSwahili == this.titleSwahili &&
          other.description == this.description &&
          other.totalLessons == this.totalLessons &&
          other.completedLessons == this.completedLessons &&
          other.isDownloaded == this.isDownloaded);
}

class UnitsCompanion extends UpdateCompanion<Unit> {
  final Value<int> id;
  final Value<String> titleKikuyu;
  final Value<String> titleSwahili;
  final Value<String> description;
  final Value<int> totalLessons;
  final Value<int> completedLessons;
  final Value<bool> isDownloaded;
  const UnitsCompanion({
    this.id = const Value.absent(),
    this.titleKikuyu = const Value.absent(),
    this.titleSwahili = const Value.absent(),
    this.description = const Value.absent(),
    this.totalLessons = const Value.absent(),
    this.completedLessons = const Value.absent(),
    this.isDownloaded = const Value.absent(),
  });
  UnitsCompanion.insert({
    this.id = const Value.absent(),
    required String titleKikuyu,
    required String titleSwahili,
    required String description,
    this.totalLessons = const Value.absent(),
    this.completedLessons = const Value.absent(),
    this.isDownloaded = const Value.absent(),
  })  : titleKikuyu = Value(titleKikuyu),
        titleSwahili = Value(titleSwahili),
        description = Value(description);
  static Insertable<Unit> custom({
    Expression<int>? id,
    Expression<String>? titleKikuyu,
    Expression<String>? titleSwahili,
    Expression<String>? description,
    Expression<int>? totalLessons,
    Expression<int>? completedLessons,
    Expression<bool>? isDownloaded,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (titleKikuyu != null) 'title_kikuyu': titleKikuyu,
      if (titleSwahili != null) 'title_swahili': titleSwahili,
      if (description != null) 'description': description,
      if (totalLessons != null) 'total_lessons': totalLessons,
      if (completedLessons != null) 'completed_lessons': completedLessons,
      if (isDownloaded != null) 'is_downloaded': isDownloaded,
    });
  }

  UnitsCompanion copyWith(
      {Value<int>? id,
      Value<String>? titleKikuyu,
      Value<String>? titleSwahili,
      Value<String>? description,
      Value<int>? totalLessons,
      Value<int>? completedLessons,
      Value<bool>? isDownloaded}) {
    return UnitsCompanion(
      id: id ?? this.id,
      titleKikuyu: titleKikuyu ?? this.titleKikuyu,
      titleSwahili: titleSwahili ?? this.titleSwahili,
      description: description ?? this.description,
      totalLessons: totalLessons ?? this.totalLessons,
      completedLessons: completedLessons ?? this.completedLessons,
      isDownloaded: isDownloaded ?? this.isDownloaded,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (titleKikuyu.present) {
      map['title_kikuyu'] = Variable<String>(titleKikuyu.value);
    }
    if (titleSwahili.present) {
      map['title_swahili'] = Variable<String>(titleSwahili.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (totalLessons.present) {
      map['total_lessons'] = Variable<int>(totalLessons.value);
    }
    if (completedLessons.present) {
      map['completed_lessons'] = Variable<int>(completedLessons.value);
    }
    if (isDownloaded.present) {
      map['is_downloaded'] = Variable<bool>(isDownloaded.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnitsCompanion(')
          ..write('id: $id, ')
          ..write('titleKikuyu: $titleKikuyu, ')
          ..write('titleSwahili: $titleSwahili, ')
          ..write('description: $description, ')
          ..write('totalLessons: $totalLessons, ')
          ..write('completedLessons: $completedLessons, ')
          ..write('isDownloaded: $isDownloaded')
          ..write(')'))
        .toString();
  }
}

class $FlashcardsTable extends Flashcards
    with TableInfo<$FlashcardsTable, Flashcard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FlashcardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<int> unitId = GeneratedColumn<int>(
      'unit_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES units (id)'));
  static const VerificationMeta _kikuyuPhraseMeta =
      const VerificationMeta('kikuyuPhrase');
  @override
  late final GeneratedColumn<String> kikuyuPhrase = GeneratedColumn<String>(
      'kikuyu_phrase', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _swahiliTranslationMeta =
      const VerificationMeta('swahiliTranslation');
  @override
  late final GeneratedColumn<String> swahiliTranslation =
      GeneratedColumn<String>('swahili_translation', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _englishTranslationMeta =
      const VerificationMeta('englishTranslation');
  @override
  late final GeneratedColumn<String> englishTranslation =
      GeneratedColumn<String>('english_translation', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _phoneticGuideMeta =
      const VerificationMeta('phoneticGuide');
  @override
  late final GeneratedColumn<String> phoneticGuide = GeneratedColumn<String>(
      'phonetic_guide', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _grammarNoteMeta =
      const VerificationMeta('grammarNote');
  @override
  late final GeneratedColumn<String> grammarNote = GeneratedColumn<String>(
      'grammar_note', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _audioAssetPathMeta =
      const VerificationMeta('audioAssetPath');
  @override
  late final GeneratedColumn<String> audioAssetPath = GeneratedColumn<String>(
      'audio_asset_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lessonIdMeta =
      const VerificationMeta('lessonId');
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
      'lesson_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cardTypeMeta =
      const VerificationMeta('cardType');
  @override
  late final GeneratedColumn<String> cardType = GeneratedColumn<String>(
      'card_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('vocab'));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('draft'));
  static const VerificationMeta _sourceRefMeta =
      const VerificationMeta('sourceRef');
  @override
  late final GeneratedColumn<String> sourceRef = GeneratedColumn<String>(
      'source_ref', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _exampleKikuyuMeta =
      const VerificationMeta('exampleKikuyu');
  @override
  late final GeneratedColumn<String> exampleKikuyu = GeneratedColumn<String>(
      'example_kikuyu', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _exampleEnglishMeta =
      const VerificationMeta('exampleEnglish');
  @override
  late final GeneratedColumn<String> exampleEnglish = GeneratedColumn<String>(
      'example_english', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _frontJsonMeta =
      const VerificationMeta('frontJson');
  @override
  late final GeneratedColumn<String> frontJson = GeneratedColumn<String>(
      'front_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _backJsonMeta =
      const VerificationMeta('backJson');
  @override
  late final GeneratedColumn<String> backJson = GeneratedColumn<String>(
      'back_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _repetitionsMeta =
      const VerificationMeta('repetitions');
  @override
  late final GeneratedColumn<int> repetitions = GeneratedColumn<int>(
      'repetitions', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _easeFactorMeta =
      const VerificationMeta('easeFactor');
  @override
  late final GeneratedColumn<double> easeFactor = GeneratedColumn<double>(
      'ease_factor', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(2.5));
  static const VerificationMeta _intervalDaysMeta =
      const VerificationMeta('intervalDays');
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
      'interval_days', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _nextReviewAtMeta =
      const VerificationMeta('nextReviewAt');
  @override
  late final GeneratedColumn<DateTime> nextReviewAt = GeneratedColumn<DateTime>(
      'next_review_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        unitId,
        kikuyuPhrase,
        swahiliTranslation,
        englishTranslation,
        phoneticGuide,
        grammarNote,
        audioAssetPath,
        lessonId,
        cardType,
        status,
        sourceRef,
        exampleKikuyu,
        exampleEnglish,
        frontJson,
        backJson,
        repetitions,
        easeFactor,
        intervalDays,
        nextReviewAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'flashcards';
  @override
  VerificationContext validateIntegrity(Insertable<Flashcard> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('unit_id')) {
      context.handle(_unitIdMeta,
          unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta));
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('kikuyu_phrase')) {
      context.handle(
          _kikuyuPhraseMeta,
          kikuyuPhrase.isAcceptableOrUnknown(
              data['kikuyu_phrase']!, _kikuyuPhraseMeta));
    } else if (isInserting) {
      context.missing(_kikuyuPhraseMeta);
    }
    if (data.containsKey('swahili_translation')) {
      context.handle(
          _swahiliTranslationMeta,
          swahiliTranslation.isAcceptableOrUnknown(
              data['swahili_translation']!, _swahiliTranslationMeta));
    } else if (isInserting) {
      context.missing(_swahiliTranslationMeta);
    }
    if (data.containsKey('english_translation')) {
      context.handle(
          _englishTranslationMeta,
          englishTranslation.isAcceptableOrUnknown(
              data['english_translation']!, _englishTranslationMeta));
    } else if (isInserting) {
      context.missing(_englishTranslationMeta);
    }
    if (data.containsKey('phonetic_guide')) {
      context.handle(
          _phoneticGuideMeta,
          phoneticGuide.isAcceptableOrUnknown(
              data['phonetic_guide']!, _phoneticGuideMeta));
    } else if (isInserting) {
      context.missing(_phoneticGuideMeta);
    }
    if (data.containsKey('grammar_note')) {
      context.handle(
          _grammarNoteMeta,
          grammarNote.isAcceptableOrUnknown(
              data['grammar_note']!, _grammarNoteMeta));
    } else if (isInserting) {
      context.missing(_grammarNoteMeta);
    }
    if (data.containsKey('audio_asset_path')) {
      context.handle(
          _audioAssetPathMeta,
          audioAssetPath.isAcceptableOrUnknown(
              data['audio_asset_path']!, _audioAssetPathMeta));
    }
    if (data.containsKey('lesson_id')) {
      context.handle(_lessonIdMeta,
          lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta));
    }
    if (data.containsKey('card_type')) {
      context.handle(_cardTypeMeta,
          cardType.isAcceptableOrUnknown(data['card_type']!, _cardTypeMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('source_ref')) {
      context.handle(_sourceRefMeta,
          sourceRef.isAcceptableOrUnknown(data['source_ref']!, _sourceRefMeta));
    }
    if (data.containsKey('example_kikuyu')) {
      context.handle(
          _exampleKikuyuMeta,
          exampleKikuyu.isAcceptableOrUnknown(
              data['example_kikuyu']!, _exampleKikuyuMeta));
    }
    if (data.containsKey('example_english')) {
      context.handle(
          _exampleEnglishMeta,
          exampleEnglish.isAcceptableOrUnknown(
              data['example_english']!, _exampleEnglishMeta));
    }
    if (data.containsKey('front_json')) {
      context.handle(_frontJsonMeta,
          frontJson.isAcceptableOrUnknown(data['front_json']!, _frontJsonMeta));
    }
    if (data.containsKey('back_json')) {
      context.handle(_backJsonMeta,
          backJson.isAcceptableOrUnknown(data['back_json']!, _backJsonMeta));
    }
    if (data.containsKey('repetitions')) {
      context.handle(
          _repetitionsMeta,
          repetitions.isAcceptableOrUnknown(
              data['repetitions']!, _repetitionsMeta));
    }
    if (data.containsKey('ease_factor')) {
      context.handle(
          _easeFactorMeta,
          easeFactor.isAcceptableOrUnknown(
              data['ease_factor']!, _easeFactorMeta));
    }
    if (data.containsKey('interval_days')) {
      context.handle(
          _intervalDaysMeta,
          intervalDays.isAcceptableOrUnknown(
              data['interval_days']!, _intervalDaysMeta));
    }
    if (data.containsKey('next_review_at')) {
      context.handle(
          _nextReviewAtMeta,
          nextReviewAt.isAcceptableOrUnknown(
              data['next_review_at']!, _nextReviewAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Flashcard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Flashcard(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      unitId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}unit_id'])!,
      kikuyuPhrase: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kikuyu_phrase'])!,
      swahiliTranslation: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}swahili_translation'])!,
      englishTranslation: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}english_translation'])!,
      phoneticGuide: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phonetic_guide'])!,
      grammarNote: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}grammar_note'])!,
      audioAssetPath: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}audio_asset_path']),
      lessonId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}lesson_id']),
      cardType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}card_type'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      sourceRef: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_ref']),
      exampleKikuyu: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}example_kikuyu'])!,
      exampleEnglish: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}example_english'])!,
      frontJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}front_json']),
      backJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}back_json']),
      repetitions: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}repetitions'])!,
      easeFactor: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}ease_factor'])!,
      intervalDays: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}interval_days'])!,
      nextReviewAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}next_review_at'])!,
    );
  }

  @override
  $FlashcardsTable createAlias(String alias) {
    return $FlashcardsTable(attachedDatabase, alias);
  }
}

class Flashcard extends DataClass implements Insertable<Flashcard> {
  final int id;
  final int unitId;
  final String kikuyuPhrase;
  final String swahiliTranslation;
  final String englishTranslation;
  final String phoneticGuide;
  final String grammarNote;
  final String? audioAssetPath;
  final String? lessonId;
  final String cardType;
  final String status;
  final String? sourceRef;
  final String exampleKikuyu;
  final String exampleEnglish;
  final String? frontJson;
  final String? backJson;
  final int repetitions;
  final double easeFactor;
  final int intervalDays;
  final DateTime nextReviewAt;
  const Flashcard(
      {required this.id,
      required this.unitId,
      required this.kikuyuPhrase,
      required this.swahiliTranslation,
      required this.englishTranslation,
      required this.phoneticGuide,
      required this.grammarNote,
      this.audioAssetPath,
      this.lessonId,
      required this.cardType,
      required this.status,
      this.sourceRef,
      required this.exampleKikuyu,
      required this.exampleEnglish,
      this.frontJson,
      this.backJson,
      required this.repetitions,
      required this.easeFactor,
      required this.intervalDays,
      required this.nextReviewAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['unit_id'] = Variable<int>(unitId);
    map['kikuyu_phrase'] = Variable<String>(kikuyuPhrase);
    map['swahili_translation'] = Variable<String>(swahiliTranslation);
    map['english_translation'] = Variable<String>(englishTranslation);
    map['phonetic_guide'] = Variable<String>(phoneticGuide);
    map['grammar_note'] = Variable<String>(grammarNote);
    if (!nullToAbsent || audioAssetPath != null) {
      map['audio_asset_path'] = Variable<String>(audioAssetPath);
    }
    if (!nullToAbsent || lessonId != null) {
      map['lesson_id'] = Variable<String>(lessonId);
    }
    map['card_type'] = Variable<String>(cardType);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || sourceRef != null) {
      map['source_ref'] = Variable<String>(sourceRef);
    }
    map['example_kikuyu'] = Variable<String>(exampleKikuyu);
    map['example_english'] = Variable<String>(exampleEnglish);
    if (!nullToAbsent || frontJson != null) {
      map['front_json'] = Variable<String>(frontJson);
    }
    if (!nullToAbsent || backJson != null) {
      map['back_json'] = Variable<String>(backJson);
    }
    map['repetitions'] = Variable<int>(repetitions);
    map['ease_factor'] = Variable<double>(easeFactor);
    map['interval_days'] = Variable<int>(intervalDays);
    map['next_review_at'] = Variable<DateTime>(nextReviewAt);
    return map;
  }

  FlashcardsCompanion toCompanion(bool nullToAbsent) {
    return FlashcardsCompanion(
      id: Value(id),
      unitId: Value(unitId),
      kikuyuPhrase: Value(kikuyuPhrase),
      swahiliTranslation: Value(swahiliTranslation),
      englishTranslation: Value(englishTranslation),
      phoneticGuide: Value(phoneticGuide),
      grammarNote: Value(grammarNote),
      audioAssetPath: audioAssetPath == null && nullToAbsent
          ? const Value.absent()
          : Value(audioAssetPath),
      lessonId: lessonId == null && nullToAbsent
          ? const Value.absent()
          : Value(lessonId),
      cardType: Value(cardType),
      status: Value(status),
      sourceRef: sourceRef == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceRef),
      exampleKikuyu: Value(exampleKikuyu),
      exampleEnglish: Value(exampleEnglish),
      frontJson: frontJson == null && nullToAbsent
          ? const Value.absent()
          : Value(frontJson),
      backJson: backJson == null && nullToAbsent
          ? const Value.absent()
          : Value(backJson),
      repetitions: Value(repetitions),
      easeFactor: Value(easeFactor),
      intervalDays: Value(intervalDays),
      nextReviewAt: Value(nextReviewAt),
    );
  }

  factory Flashcard.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Flashcard(
      id: serializer.fromJson<int>(json['id']),
      unitId: serializer.fromJson<int>(json['unitId']),
      kikuyuPhrase: serializer.fromJson<String>(json['kikuyuPhrase']),
      swahiliTranslation:
          serializer.fromJson<String>(json['swahiliTranslation']),
      englishTranslation:
          serializer.fromJson<String>(json['englishTranslation']),
      phoneticGuide: serializer.fromJson<String>(json['phoneticGuide']),
      grammarNote: serializer.fromJson<String>(json['grammarNote']),
      audioAssetPath: serializer.fromJson<String?>(json['audioAssetPath']),
      lessonId: serializer.fromJson<String?>(json['lessonId']),
      cardType: serializer.fromJson<String>(json['cardType']),
      status: serializer.fromJson<String>(json['status']),
      sourceRef: serializer.fromJson<String?>(json['sourceRef']),
      exampleKikuyu: serializer.fromJson<String>(json['exampleKikuyu']),
      exampleEnglish: serializer.fromJson<String>(json['exampleEnglish']),
      frontJson: serializer.fromJson<String?>(json['frontJson']),
      backJson: serializer.fromJson<String?>(json['backJson']),
      repetitions: serializer.fromJson<int>(json['repetitions']),
      easeFactor: serializer.fromJson<double>(json['easeFactor']),
      intervalDays: serializer.fromJson<int>(json['intervalDays']),
      nextReviewAt: serializer.fromJson<DateTime>(json['nextReviewAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'unitId': serializer.toJson<int>(unitId),
      'kikuyuPhrase': serializer.toJson<String>(kikuyuPhrase),
      'swahiliTranslation': serializer.toJson<String>(swahiliTranslation),
      'englishTranslation': serializer.toJson<String>(englishTranslation),
      'phoneticGuide': serializer.toJson<String>(phoneticGuide),
      'grammarNote': serializer.toJson<String>(grammarNote),
      'audioAssetPath': serializer.toJson<String?>(audioAssetPath),
      'lessonId': serializer.toJson<String?>(lessonId),
      'cardType': serializer.toJson<String>(cardType),
      'status': serializer.toJson<String>(status),
      'sourceRef': serializer.toJson<String?>(sourceRef),
      'exampleKikuyu': serializer.toJson<String>(exampleKikuyu),
      'exampleEnglish': serializer.toJson<String>(exampleEnglish),
      'frontJson': serializer.toJson<String?>(frontJson),
      'backJson': serializer.toJson<String?>(backJson),
      'repetitions': serializer.toJson<int>(repetitions),
      'easeFactor': serializer.toJson<double>(easeFactor),
      'intervalDays': serializer.toJson<int>(intervalDays),
      'nextReviewAt': serializer.toJson<DateTime>(nextReviewAt),
    };
  }

  Flashcard copyWith(
          {int? id,
          int? unitId,
          String? kikuyuPhrase,
          String? swahiliTranslation,
          String? englishTranslation,
          String? phoneticGuide,
          String? grammarNote,
          Value<String?> audioAssetPath = const Value.absent(),
          Value<String?> lessonId = const Value.absent(),
          String? cardType,
          String? status,
          Value<String?> sourceRef = const Value.absent(),
          String? exampleKikuyu,
          String? exampleEnglish,
          Value<String?> frontJson = const Value.absent(),
          Value<String?> backJson = const Value.absent(),
          int? repetitions,
          double? easeFactor,
          int? intervalDays,
          DateTime? nextReviewAt}) =>
      Flashcard(
        id: id ?? this.id,
        unitId: unitId ?? this.unitId,
        kikuyuPhrase: kikuyuPhrase ?? this.kikuyuPhrase,
        swahiliTranslation: swahiliTranslation ?? this.swahiliTranslation,
        englishTranslation: englishTranslation ?? this.englishTranslation,
        phoneticGuide: phoneticGuide ?? this.phoneticGuide,
        grammarNote: grammarNote ?? this.grammarNote,
        audioAssetPath:
            audioAssetPath.present ? audioAssetPath.value : this.audioAssetPath,
        lessonId: lessonId.present ? lessonId.value : this.lessonId,
        cardType: cardType ?? this.cardType,
        status: status ?? this.status,
        sourceRef: sourceRef.present ? sourceRef.value : this.sourceRef,
        exampleKikuyu: exampleKikuyu ?? this.exampleKikuyu,
        exampleEnglish: exampleEnglish ?? this.exampleEnglish,
        frontJson: frontJson.present ? frontJson.value : this.frontJson,
        backJson: backJson.present ? backJson.value : this.backJson,
        repetitions: repetitions ?? this.repetitions,
        easeFactor: easeFactor ?? this.easeFactor,
        intervalDays: intervalDays ?? this.intervalDays,
        nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      );
  Flashcard copyWithCompanion(FlashcardsCompanion data) {
    return Flashcard(
      id: data.id.present ? data.id.value : this.id,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      kikuyuPhrase: data.kikuyuPhrase.present
          ? data.kikuyuPhrase.value
          : this.kikuyuPhrase,
      swahiliTranslation: data.swahiliTranslation.present
          ? data.swahiliTranslation.value
          : this.swahiliTranslation,
      englishTranslation: data.englishTranslation.present
          ? data.englishTranslation.value
          : this.englishTranslation,
      phoneticGuide: data.phoneticGuide.present
          ? data.phoneticGuide.value
          : this.phoneticGuide,
      grammarNote:
          data.grammarNote.present ? data.grammarNote.value : this.grammarNote,
      audioAssetPath: data.audioAssetPath.present
          ? data.audioAssetPath.value
          : this.audioAssetPath,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      cardType: data.cardType.present ? data.cardType.value : this.cardType,
      status: data.status.present ? data.status.value : this.status,
      sourceRef: data.sourceRef.present ? data.sourceRef.value : this.sourceRef,
      exampleKikuyu: data.exampleKikuyu.present
          ? data.exampleKikuyu.value
          : this.exampleKikuyu,
      exampleEnglish: data.exampleEnglish.present
          ? data.exampleEnglish.value
          : this.exampleEnglish,
      frontJson: data.frontJson.present ? data.frontJson.value : this.frontJson,
      backJson: data.backJson.present ? data.backJson.value : this.backJson,
      repetitions:
          data.repetitions.present ? data.repetitions.value : this.repetitions,
      easeFactor:
          data.easeFactor.present ? data.easeFactor.value : this.easeFactor,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      nextReviewAt: data.nextReviewAt.present
          ? data.nextReviewAt.value
          : this.nextReviewAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Flashcard(')
          ..write('id: $id, ')
          ..write('unitId: $unitId, ')
          ..write('kikuyuPhrase: $kikuyuPhrase, ')
          ..write('swahiliTranslation: $swahiliTranslation, ')
          ..write('englishTranslation: $englishTranslation, ')
          ..write('phoneticGuide: $phoneticGuide, ')
          ..write('grammarNote: $grammarNote, ')
          ..write('audioAssetPath: $audioAssetPath, ')
          ..write('lessonId: $lessonId, ')
          ..write('cardType: $cardType, ')
          ..write('status: $status, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('exampleKikuyu: $exampleKikuyu, ')
          ..write('exampleEnglish: $exampleEnglish, ')
          ..write('frontJson: $frontJson, ')
          ..write('backJson: $backJson, ')
          ..write('repetitions: $repetitions, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('nextReviewAt: $nextReviewAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      unitId,
      kikuyuPhrase,
      swahiliTranslation,
      englishTranslation,
      phoneticGuide,
      grammarNote,
      audioAssetPath,
      lessonId,
      cardType,
      status,
      sourceRef,
      exampleKikuyu,
      exampleEnglish,
      frontJson,
      backJson,
      repetitions,
      easeFactor,
      intervalDays,
      nextReviewAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Flashcard &&
          other.id == this.id &&
          other.unitId == this.unitId &&
          other.kikuyuPhrase == this.kikuyuPhrase &&
          other.swahiliTranslation == this.swahiliTranslation &&
          other.englishTranslation == this.englishTranslation &&
          other.phoneticGuide == this.phoneticGuide &&
          other.grammarNote == this.grammarNote &&
          other.audioAssetPath == this.audioAssetPath &&
          other.lessonId == this.lessonId &&
          other.cardType == this.cardType &&
          other.status == this.status &&
          other.sourceRef == this.sourceRef &&
          other.exampleKikuyu == this.exampleKikuyu &&
          other.exampleEnglish == this.exampleEnglish &&
          other.frontJson == this.frontJson &&
          other.backJson == this.backJson &&
          other.repetitions == this.repetitions &&
          other.easeFactor == this.easeFactor &&
          other.intervalDays == this.intervalDays &&
          other.nextReviewAt == this.nextReviewAt);
}

class FlashcardsCompanion extends UpdateCompanion<Flashcard> {
  final Value<int> id;
  final Value<int> unitId;
  final Value<String> kikuyuPhrase;
  final Value<String> swahiliTranslation;
  final Value<String> englishTranslation;
  final Value<String> phoneticGuide;
  final Value<String> grammarNote;
  final Value<String?> audioAssetPath;
  final Value<String?> lessonId;
  final Value<String> cardType;
  final Value<String> status;
  final Value<String?> sourceRef;
  final Value<String> exampleKikuyu;
  final Value<String> exampleEnglish;
  final Value<String?> frontJson;
  final Value<String?> backJson;
  final Value<int> repetitions;
  final Value<double> easeFactor;
  final Value<int> intervalDays;
  final Value<DateTime> nextReviewAt;
  const FlashcardsCompanion({
    this.id = const Value.absent(),
    this.unitId = const Value.absent(),
    this.kikuyuPhrase = const Value.absent(),
    this.swahiliTranslation = const Value.absent(),
    this.englishTranslation = const Value.absent(),
    this.phoneticGuide = const Value.absent(),
    this.grammarNote = const Value.absent(),
    this.audioAssetPath = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.cardType = const Value.absent(),
    this.status = const Value.absent(),
    this.sourceRef = const Value.absent(),
    this.exampleKikuyu = const Value.absent(),
    this.exampleEnglish = const Value.absent(),
    this.frontJson = const Value.absent(),
    this.backJson = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.nextReviewAt = const Value.absent(),
  });
  FlashcardsCompanion.insert({
    this.id = const Value.absent(),
    required int unitId,
    required String kikuyuPhrase,
    required String swahiliTranslation,
    required String englishTranslation,
    required String phoneticGuide,
    required String grammarNote,
    this.audioAssetPath = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.cardType = const Value.absent(),
    this.status = const Value.absent(),
    this.sourceRef = const Value.absent(),
    this.exampleKikuyu = const Value.absent(),
    this.exampleEnglish = const Value.absent(),
    this.frontJson = const Value.absent(),
    this.backJson = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.nextReviewAt = const Value.absent(),
  })  : unitId = Value(unitId),
        kikuyuPhrase = Value(kikuyuPhrase),
        swahiliTranslation = Value(swahiliTranslation),
        englishTranslation = Value(englishTranslation),
        phoneticGuide = Value(phoneticGuide),
        grammarNote = Value(grammarNote);
  static Insertable<Flashcard> custom({
    Expression<int>? id,
    Expression<int>? unitId,
    Expression<String>? kikuyuPhrase,
    Expression<String>? swahiliTranslation,
    Expression<String>? englishTranslation,
    Expression<String>? phoneticGuide,
    Expression<String>? grammarNote,
    Expression<String>? audioAssetPath,
    Expression<String>? lessonId,
    Expression<String>? cardType,
    Expression<String>? status,
    Expression<String>? sourceRef,
    Expression<String>? exampleKikuyu,
    Expression<String>? exampleEnglish,
    Expression<String>? frontJson,
    Expression<String>? backJson,
    Expression<int>? repetitions,
    Expression<double>? easeFactor,
    Expression<int>? intervalDays,
    Expression<DateTime>? nextReviewAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (unitId != null) 'unit_id': unitId,
      if (kikuyuPhrase != null) 'kikuyu_phrase': kikuyuPhrase,
      if (swahiliTranslation != null) 'swahili_translation': swahiliTranslation,
      if (englishTranslation != null) 'english_translation': englishTranslation,
      if (phoneticGuide != null) 'phonetic_guide': phoneticGuide,
      if (grammarNote != null) 'grammar_note': grammarNote,
      if (audioAssetPath != null) 'audio_asset_path': audioAssetPath,
      if (lessonId != null) 'lesson_id': lessonId,
      if (cardType != null) 'card_type': cardType,
      if (status != null) 'status': status,
      if (sourceRef != null) 'source_ref': sourceRef,
      if (exampleKikuyu != null) 'example_kikuyu': exampleKikuyu,
      if (exampleEnglish != null) 'example_english': exampleEnglish,
      if (frontJson != null) 'front_json': frontJson,
      if (backJson != null) 'back_json': backJson,
      if (repetitions != null) 'repetitions': repetitions,
      if (easeFactor != null) 'ease_factor': easeFactor,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (nextReviewAt != null) 'next_review_at': nextReviewAt,
    });
  }

  FlashcardsCompanion copyWith(
      {Value<int>? id,
      Value<int>? unitId,
      Value<String>? kikuyuPhrase,
      Value<String>? swahiliTranslation,
      Value<String>? englishTranslation,
      Value<String>? phoneticGuide,
      Value<String>? grammarNote,
      Value<String?>? audioAssetPath,
      Value<String?>? lessonId,
      Value<String>? cardType,
      Value<String>? status,
      Value<String?>? sourceRef,
      Value<String>? exampleKikuyu,
      Value<String>? exampleEnglish,
      Value<String?>? frontJson,
      Value<String?>? backJson,
      Value<int>? repetitions,
      Value<double>? easeFactor,
      Value<int>? intervalDays,
      Value<DateTime>? nextReviewAt}) {
    return FlashcardsCompanion(
      id: id ?? this.id,
      unitId: unitId ?? this.unitId,
      kikuyuPhrase: kikuyuPhrase ?? this.kikuyuPhrase,
      swahiliTranslation: swahiliTranslation ?? this.swahiliTranslation,
      englishTranslation: englishTranslation ?? this.englishTranslation,
      phoneticGuide: phoneticGuide ?? this.phoneticGuide,
      grammarNote: grammarNote ?? this.grammarNote,
      audioAssetPath: audioAssetPath ?? this.audioAssetPath,
      lessonId: lessonId ?? this.lessonId,
      cardType: cardType ?? this.cardType,
      status: status ?? this.status,
      sourceRef: sourceRef ?? this.sourceRef,
      exampleKikuyu: exampleKikuyu ?? this.exampleKikuyu,
      exampleEnglish: exampleEnglish ?? this.exampleEnglish,
      frontJson: frontJson ?? this.frontJson,
      backJson: backJson ?? this.backJson,
      repetitions: repetitions ?? this.repetitions,
      easeFactor: easeFactor ?? this.easeFactor,
      intervalDays: intervalDays ?? this.intervalDays,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<int>(unitId.value);
    }
    if (kikuyuPhrase.present) {
      map['kikuyu_phrase'] = Variable<String>(kikuyuPhrase.value);
    }
    if (swahiliTranslation.present) {
      map['swahili_translation'] = Variable<String>(swahiliTranslation.value);
    }
    if (englishTranslation.present) {
      map['english_translation'] = Variable<String>(englishTranslation.value);
    }
    if (phoneticGuide.present) {
      map['phonetic_guide'] = Variable<String>(phoneticGuide.value);
    }
    if (grammarNote.present) {
      map['grammar_note'] = Variable<String>(grammarNote.value);
    }
    if (audioAssetPath.present) {
      map['audio_asset_path'] = Variable<String>(audioAssetPath.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (cardType.present) {
      map['card_type'] = Variable<String>(cardType.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (sourceRef.present) {
      map['source_ref'] = Variable<String>(sourceRef.value);
    }
    if (exampleKikuyu.present) {
      map['example_kikuyu'] = Variable<String>(exampleKikuyu.value);
    }
    if (exampleEnglish.present) {
      map['example_english'] = Variable<String>(exampleEnglish.value);
    }
    if (frontJson.present) {
      map['front_json'] = Variable<String>(frontJson.value);
    }
    if (backJson.present) {
      map['back_json'] = Variable<String>(backJson.value);
    }
    if (repetitions.present) {
      map['repetitions'] = Variable<int>(repetitions.value);
    }
    if (easeFactor.present) {
      map['ease_factor'] = Variable<double>(easeFactor.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (nextReviewAt.present) {
      map['next_review_at'] = Variable<DateTime>(nextReviewAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FlashcardsCompanion(')
          ..write('id: $id, ')
          ..write('unitId: $unitId, ')
          ..write('kikuyuPhrase: $kikuyuPhrase, ')
          ..write('swahiliTranslation: $swahiliTranslation, ')
          ..write('englishTranslation: $englishTranslation, ')
          ..write('phoneticGuide: $phoneticGuide, ')
          ..write('grammarNote: $grammarNote, ')
          ..write('audioAssetPath: $audioAssetPath, ')
          ..write('lessonId: $lessonId, ')
          ..write('cardType: $cardType, ')
          ..write('status: $status, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('exampleKikuyu: $exampleKikuyu, ')
          ..write('exampleEnglish: $exampleEnglish, ')
          ..write('frontJson: $frontJson, ')
          ..write('backJson: $backJson, ')
          ..write('repetitions: $repetitions, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('nextReviewAt: $nextReviewAt')
          ..write(')'))
        .toString();
  }
}

class $SavedTutorNotesTable extends SavedTutorNotes
    with TableInfo<$SavedTutorNotesTable, SavedTutorNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedTutorNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _userPromptMeta =
      const VerificationMeta('userPrompt');
  @override
  late final GeneratedColumn<String> userPrompt = GeneratedColumn<String>(
      'user_prompt', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _aiCorrectionMeta =
      const VerificationMeta('aiCorrection');
  @override
  late final GeneratedColumn<String> aiCorrection = GeneratedColumn<String>(
      'ai_correction', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _swahiliEquivalentMeta =
      const VerificationMeta('swahiliEquivalent');
  @override
  late final GeneratedColumn<String> swahiliEquivalent =
      GeneratedColumn<String>('swahili_equivalent', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, userPrompt, aiCorrection, swahiliEquivalent, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_tutor_notes';
  @override
  VerificationContext validateIntegrity(Insertable<SavedTutorNote> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_prompt')) {
      context.handle(
          _userPromptMeta,
          userPrompt.isAcceptableOrUnknown(
              data['user_prompt']!, _userPromptMeta));
    } else if (isInserting) {
      context.missing(_userPromptMeta);
    }
    if (data.containsKey('ai_correction')) {
      context.handle(
          _aiCorrectionMeta,
          aiCorrection.isAcceptableOrUnknown(
              data['ai_correction']!, _aiCorrectionMeta));
    } else if (isInserting) {
      context.missing(_aiCorrectionMeta);
    }
    if (data.containsKey('swahili_equivalent')) {
      context.handle(
          _swahiliEquivalentMeta,
          swahiliEquivalent.isAcceptableOrUnknown(
              data['swahili_equivalent']!, _swahiliEquivalentMeta));
    } else if (isInserting) {
      context.missing(_swahiliEquivalentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedTutorNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedTutorNote(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      userPrompt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_prompt'])!,
      aiCorrection: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ai_correction'])!,
      swahiliEquivalent: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}swahili_equivalent'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SavedTutorNotesTable createAlias(String alias) {
    return $SavedTutorNotesTable(attachedDatabase, alias);
  }
}

class SavedTutorNote extends DataClass implements Insertable<SavedTutorNote> {
  final int id;
  final String userPrompt;
  final String aiCorrection;
  final String swahiliEquivalent;
  final DateTime createdAt;
  const SavedTutorNote(
      {required this.id,
      required this.userPrompt,
      required this.aiCorrection,
      required this.swahiliEquivalent,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_prompt'] = Variable<String>(userPrompt);
    map['ai_correction'] = Variable<String>(aiCorrection);
    map['swahili_equivalent'] = Variable<String>(swahiliEquivalent);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SavedTutorNotesCompanion toCompanion(bool nullToAbsent) {
    return SavedTutorNotesCompanion(
      id: Value(id),
      userPrompt: Value(userPrompt),
      aiCorrection: Value(aiCorrection),
      swahiliEquivalent: Value(swahiliEquivalent),
      createdAt: Value(createdAt),
    );
  }

  factory SavedTutorNote.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedTutorNote(
      id: serializer.fromJson<int>(json['id']),
      userPrompt: serializer.fromJson<String>(json['userPrompt']),
      aiCorrection: serializer.fromJson<String>(json['aiCorrection']),
      swahiliEquivalent: serializer.fromJson<String>(json['swahiliEquivalent']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userPrompt': serializer.toJson<String>(userPrompt),
      'aiCorrection': serializer.toJson<String>(aiCorrection),
      'swahiliEquivalent': serializer.toJson<String>(swahiliEquivalent),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SavedTutorNote copyWith(
          {int? id,
          String? userPrompt,
          String? aiCorrection,
          String? swahiliEquivalent,
          DateTime? createdAt}) =>
      SavedTutorNote(
        id: id ?? this.id,
        userPrompt: userPrompt ?? this.userPrompt,
        aiCorrection: aiCorrection ?? this.aiCorrection,
        swahiliEquivalent: swahiliEquivalent ?? this.swahiliEquivalent,
        createdAt: createdAt ?? this.createdAt,
      );
  SavedTutorNote copyWithCompanion(SavedTutorNotesCompanion data) {
    return SavedTutorNote(
      id: data.id.present ? data.id.value : this.id,
      userPrompt:
          data.userPrompt.present ? data.userPrompt.value : this.userPrompt,
      aiCorrection: data.aiCorrection.present
          ? data.aiCorrection.value
          : this.aiCorrection,
      swahiliEquivalent: data.swahiliEquivalent.present
          ? data.swahiliEquivalent.value
          : this.swahiliEquivalent,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedTutorNote(')
          ..write('id: $id, ')
          ..write('userPrompt: $userPrompt, ')
          ..write('aiCorrection: $aiCorrection, ')
          ..write('swahiliEquivalent: $swahiliEquivalent, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, userPrompt, aiCorrection, swahiliEquivalent, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedTutorNote &&
          other.id == this.id &&
          other.userPrompt == this.userPrompt &&
          other.aiCorrection == this.aiCorrection &&
          other.swahiliEquivalent == this.swahiliEquivalent &&
          other.createdAt == this.createdAt);
}

class SavedTutorNotesCompanion extends UpdateCompanion<SavedTutorNote> {
  final Value<int> id;
  final Value<String> userPrompt;
  final Value<String> aiCorrection;
  final Value<String> swahiliEquivalent;
  final Value<DateTime> createdAt;
  const SavedTutorNotesCompanion({
    this.id = const Value.absent(),
    this.userPrompt = const Value.absent(),
    this.aiCorrection = const Value.absent(),
    this.swahiliEquivalent = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SavedTutorNotesCompanion.insert({
    this.id = const Value.absent(),
    required String userPrompt,
    required String aiCorrection,
    required String swahiliEquivalent,
    this.createdAt = const Value.absent(),
  })  : userPrompt = Value(userPrompt),
        aiCorrection = Value(aiCorrection),
        swahiliEquivalent = Value(swahiliEquivalent);
  static Insertable<SavedTutorNote> custom({
    Expression<int>? id,
    Expression<String>? userPrompt,
    Expression<String>? aiCorrection,
    Expression<String>? swahiliEquivalent,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userPrompt != null) 'user_prompt': userPrompt,
      if (aiCorrection != null) 'ai_correction': aiCorrection,
      if (swahiliEquivalent != null) 'swahili_equivalent': swahiliEquivalent,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SavedTutorNotesCompanion copyWith(
      {Value<int>? id,
      Value<String>? userPrompt,
      Value<String>? aiCorrection,
      Value<String>? swahiliEquivalent,
      Value<DateTime>? createdAt}) {
    return SavedTutorNotesCompanion(
      id: id ?? this.id,
      userPrompt: userPrompt ?? this.userPrompt,
      aiCorrection: aiCorrection ?? this.aiCorrection,
      swahiliEquivalent: swahiliEquivalent ?? this.swahiliEquivalent,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userPrompt.present) {
      map['user_prompt'] = Variable<String>(userPrompt.value);
    }
    if (aiCorrection.present) {
      map['ai_correction'] = Variable<String>(aiCorrection.value);
    }
    if (swahiliEquivalent.present) {
      map['swahili_equivalent'] = Variable<String>(swahiliEquivalent.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedTutorNotesCompanion(')
          ..write('id: $id, ')
          ..write('userPrompt: $userPrompt, ')
          ..write('aiCorrection: $aiCorrection, ')
          ..write('swahiliEquivalent: $swahiliEquivalent, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $LessonsTable extends Lessons with TableInfo<$LessonsTable, Lesson> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<int> unitId = GeneratedColumn<int>(
      'unit_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES units (id)'));
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
      'position', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _generatedAtMeta =
      const VerificationMeta('generatedAt');
  @override
  late final GeneratedColumn<DateTime> generatedAt = GeneratedColumn<DateTime>(
      'generated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, unitId, position, title, status, generatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lessons';
  @override
  VerificationContext validateIntegrity(Insertable<Lesson> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(_unitIdMeta,
          unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta));
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('generated_at')) {
      context.handle(
          _generatedAtMeta,
          generatedAt.isAcceptableOrUnknown(
              data['generated_at']!, _generatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Lesson map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Lesson(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      unitId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}unit_id'])!,
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      generatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}generated_at']),
    );
  }

  @override
  $LessonsTable createAlias(String alias) {
    return $LessonsTable(attachedDatabase, alias);
  }
}

class Lesson extends DataClass implements Insertable<Lesson> {
  final String id;
  final int unitId;
  final int position;
  final String title;

  /// pending | generated | seed_only (generation failed or no key; retry later)
  final String status;
  final DateTime? generatedAt;
  const Lesson(
      {required this.id,
      required this.unitId,
      required this.position,
      required this.title,
      required this.status,
      this.generatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['unit_id'] = Variable<int>(unitId);
    map['position'] = Variable<int>(position);
    map['title'] = Variable<String>(title);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || generatedAt != null) {
      map['generated_at'] = Variable<DateTime>(generatedAt);
    }
    return map;
  }

  LessonsCompanion toCompanion(bool nullToAbsent) {
    return LessonsCompanion(
      id: Value(id),
      unitId: Value(unitId),
      position: Value(position),
      title: Value(title),
      status: Value(status),
      generatedAt: generatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(generatedAt),
    );
  }

  factory Lesson.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Lesson(
      id: serializer.fromJson<String>(json['id']),
      unitId: serializer.fromJson<int>(json['unitId']),
      position: serializer.fromJson<int>(json['position']),
      title: serializer.fromJson<String>(json['title']),
      status: serializer.fromJson<String>(json['status']),
      generatedAt: serializer.fromJson<DateTime?>(json['generatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'unitId': serializer.toJson<int>(unitId),
      'position': serializer.toJson<int>(position),
      'title': serializer.toJson<String>(title),
      'status': serializer.toJson<String>(status),
      'generatedAt': serializer.toJson<DateTime?>(generatedAt),
    };
  }

  Lesson copyWith(
          {String? id,
          int? unitId,
          int? position,
          String? title,
          String? status,
          Value<DateTime?> generatedAt = const Value.absent()}) =>
      Lesson(
        id: id ?? this.id,
        unitId: unitId ?? this.unitId,
        position: position ?? this.position,
        title: title ?? this.title,
        status: status ?? this.status,
        generatedAt: generatedAt.present ? generatedAt.value : this.generatedAt,
      );
  Lesson copyWithCompanion(LessonsCompanion data) {
    return Lesson(
      id: data.id.present ? data.id.value : this.id,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      position: data.position.present ? data.position.value : this.position,
      title: data.title.present ? data.title.value : this.title,
      status: data.status.present ? data.status.value : this.status,
      generatedAt:
          data.generatedAt.present ? data.generatedAt.value : this.generatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Lesson(')
          ..write('id: $id, ')
          ..write('unitId: $unitId, ')
          ..write('position: $position, ')
          ..write('title: $title, ')
          ..write('status: $status, ')
          ..write('generatedAt: $generatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, unitId, position, title, status, generatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Lesson &&
          other.id == this.id &&
          other.unitId == this.unitId &&
          other.position == this.position &&
          other.title == this.title &&
          other.status == this.status &&
          other.generatedAt == this.generatedAt);
}

class LessonsCompanion extends UpdateCompanion<Lesson> {
  final Value<String> id;
  final Value<int> unitId;
  final Value<int> position;
  final Value<String> title;
  final Value<String> status;
  final Value<DateTime?> generatedAt;
  final Value<int> rowid;
  const LessonsCompanion({
    this.id = const Value.absent(),
    this.unitId = const Value.absent(),
    this.position = const Value.absent(),
    this.title = const Value.absent(),
    this.status = const Value.absent(),
    this.generatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LessonsCompanion.insert({
    required String id,
    required int unitId,
    required int position,
    required String title,
    this.status = const Value.absent(),
    this.generatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        unitId = Value(unitId),
        position = Value(position),
        title = Value(title);
  static Insertable<Lesson> custom({
    Expression<String>? id,
    Expression<int>? unitId,
    Expression<int>? position,
    Expression<String>? title,
    Expression<String>? status,
    Expression<DateTime>? generatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (unitId != null) 'unit_id': unitId,
      if (position != null) 'position': position,
      if (title != null) 'title': title,
      if (status != null) 'status': status,
      if (generatedAt != null) 'generated_at': generatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LessonsCompanion copyWith(
      {Value<String>? id,
      Value<int>? unitId,
      Value<int>? position,
      Value<String>? title,
      Value<String>? status,
      Value<DateTime?>? generatedAt,
      Value<int>? rowid}) {
    return LessonsCompanion(
      id: id ?? this.id,
      unitId: unitId ?? this.unitId,
      position: position ?? this.position,
      title: title ?? this.title,
      status: status ?? this.status,
      generatedAt: generatedAt ?? this.generatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<int>(unitId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (generatedAt.present) {
      map['generated_at'] = Variable<DateTime>(generatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonsCompanion(')
          ..write('id: $id, ')
          ..write('unitId: $unitId, ')
          ..write('position: $position, ')
          ..write('title: $title, ')
          ..write('status: $status, ')
          ..write('generatedAt: $generatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PracticeSessionsTable extends PracticeSessions
    with TableInfo<$PracticeSessionsTable, PracticeSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PracticeSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('generated'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _currentIndexMeta =
      const VerificationMeta('currentIndex');
  @override
  late final GeneratedColumn<int> currentIndex = GeneratedColumn<int>(
      'current_index', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isCompletedMeta =
      const VerificationMeta('isCompleted');
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
      'is_completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_completed" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _completedAtMeta =
      const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
      'completed_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
      'score', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, source, createdAt, currentIndex, isCompleted, completedAt, score];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'practice_sessions';
  @override
  VerificationContext validateIntegrity(Insertable<PracticeSessionRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('current_index')) {
      context.handle(
          _currentIndexMeta,
          currentIndex.isAcceptableOrUnknown(
              data['current_index']!, _currentIndexMeta));
    }
    if (data.containsKey('is_completed')) {
      context.handle(
          _isCompletedMeta,
          isCompleted.isAcceptableOrUnknown(
              data['is_completed']!, _isCompletedMeta));
    }
    if (data.containsKey('completed_at')) {
      context.handle(
          _completedAtMeta,
          completedAt.isAcceptableOrUnknown(
              data['completed_at']!, _completedAtMeta));
    }
    if (data.containsKey('score')) {
      context.handle(
          _scoreMeta, score.isAcceptableOrUnknown(data['score']!, _scoreMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PracticeSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PracticeSessionRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      currentIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}current_index'])!,
      isCompleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_completed'])!,
      completedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}completed_at']),
      score: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}score']),
    );
  }

  @override
  $PracticeSessionsTable createAlias(String alias) {
    return $PracticeSessionsTable(attachedDatabase, alias);
  }
}

class PracticeSessionRow extends DataClass
    implements Insertable<PracticeSessionRow> {
  final String id;
  final String source;
  final DateTime createdAt;
  final int currentIndex;
  final bool isCompleted;
  final DateTime? completedAt;
  final int? score;
  const PracticeSessionRow(
      {required this.id,
      required this.source,
      required this.createdAt,
      required this.currentIndex,
      required this.isCompleted,
      this.completedAt,
      this.score});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['source'] = Variable<String>(source);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['current_index'] = Variable<int>(currentIndex);
    map['is_completed'] = Variable<bool>(isCompleted);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || score != null) {
      map['score'] = Variable<int>(score);
    }
    return map;
  }

  PracticeSessionsCompanion toCompanion(bool nullToAbsent) {
    return PracticeSessionsCompanion(
      id: Value(id),
      source: Value(source),
      createdAt: Value(createdAt),
      currentIndex: Value(currentIndex),
      isCompleted: Value(isCompleted),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      score:
          score == null && nullToAbsent ? const Value.absent() : Value(score),
    );
  }

  factory PracticeSessionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PracticeSessionRow(
      id: serializer.fromJson<String>(json['id']),
      source: serializer.fromJson<String>(json['source']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      currentIndex: serializer.fromJson<int>(json['currentIndex']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      score: serializer.fromJson<int?>(json['score']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'source': serializer.toJson<String>(source),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'currentIndex': serializer.toJson<int>(currentIndex),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'score': serializer.toJson<int?>(score),
    };
  }

  PracticeSessionRow copyWith(
          {String? id,
          String? source,
          DateTime? createdAt,
          int? currentIndex,
          bool? isCompleted,
          Value<DateTime?> completedAt = const Value.absent(),
          Value<int?> score = const Value.absent()}) =>
      PracticeSessionRow(
        id: id ?? this.id,
        source: source ?? this.source,
        createdAt: createdAt ?? this.createdAt,
        currentIndex: currentIndex ?? this.currentIndex,
        isCompleted: isCompleted ?? this.isCompleted,
        completedAt: completedAt.present ? completedAt.value : this.completedAt,
        score: score.present ? score.value : this.score,
      );
  PracticeSessionRow copyWithCompanion(PracticeSessionsCompanion data) {
    return PracticeSessionRow(
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      currentIndex: data.currentIndex.present
          ? data.currentIndex.value
          : this.currentIndex,
      isCompleted:
          data.isCompleted.present ? data.isCompleted.value : this.isCompleted,
      completedAt:
          data.completedAt.present ? data.completedAt.value : this.completedAt,
      score: data.score.present ? data.score.value : this.score,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PracticeSessionRow(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('currentIndex: $currentIndex, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('completedAt: $completedAt, ')
          ..write('score: $score')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, source, createdAt, currentIndex, isCompleted, completedAt, score);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PracticeSessionRow &&
          other.id == this.id &&
          other.source == this.source &&
          other.createdAt == this.createdAt &&
          other.currentIndex == this.currentIndex &&
          other.isCompleted == this.isCompleted &&
          other.completedAt == this.completedAt &&
          other.score == this.score);
}

class PracticeSessionsCompanion extends UpdateCompanion<PracticeSessionRow> {
  final Value<String> id;
  final Value<String> source;
  final Value<DateTime> createdAt;
  final Value<int> currentIndex;
  final Value<bool> isCompleted;
  final Value<DateTime?> completedAt;
  final Value<int?> score;
  final Value<int> rowid;
  const PracticeSessionsCompanion({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.currentIndex = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.score = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PracticeSessionsCompanion.insert({
    required String id,
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.currentIndex = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.score = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<PracticeSessionRow> custom({
    Expression<String>? id,
    Expression<String>? source,
    Expression<DateTime>? createdAt,
    Expression<int>? currentIndex,
    Expression<bool>? isCompleted,
    Expression<DateTime>? completedAt,
    Expression<int>? score,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
      if (currentIndex != null) 'current_index': currentIndex,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (completedAt != null) 'completed_at': completedAt,
      if (score != null) 'score': score,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PracticeSessionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? source,
      Value<DateTime>? createdAt,
      Value<int>? currentIndex,
      Value<bool>? isCompleted,
      Value<DateTime?>? completedAt,
      Value<int?>? score,
      Value<int>? rowid}) {
    return PracticeSessionsCompanion(
      id: id ?? this.id,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      currentIndex: currentIndex ?? this.currentIndex,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      score: score ?? this.score,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (currentIndex.present) {
      map['current_index'] = Variable<int>(currentIndex.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PracticeSessionsCompanion(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('currentIndex: $currentIndex, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('completedAt: $completedAt, ')
          ..write('score: $score, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PracticeQuestionsTable extends PracticeQuestions
    with TableInfo<$PracticeQuestionsTable, PracticeQuestionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PracticeQuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sessionIdMeta =
      const VerificationMeta('sessionId');
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
      'session_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES practice_sessions (id)'));
  static const VerificationMeta _promptMeta = const VerificationMeta('prompt');
  @override
  late final GeneratedColumn<String> prompt = GeneratedColumn<String>(
      'prompt', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _optionsJsonMeta =
      const VerificationMeta('optionsJson');
  @override
  late final GeneratedColumn<String> optionsJson = GeneratedColumn<String>(
      'options_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _correctIndexMeta =
      const VerificationMeta('correctIndex');
  @override
  late final GeneratedColumn<int> correctIndex = GeneratedColumn<int>(
      'correct_index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _explanationMeta =
      const VerificationMeta('explanation');
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
      'explanation', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _swahiliMeta =
      const VerificationMeta('swahili');
  @override
  late final GeneratedColumn<String> swahili = GeneratedColumn<String>(
      'swahili', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('multipleChoice'));
  static const VerificationMeta _clozeAnswerMeta =
      const VerificationMeta('clozeAnswer');
  @override
  late final GeneratedColumn<String> clozeAnswer = GeneratedColumn<String>(
      'cloze_answer', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isArchivedMeta =
      const VerificationMeta('isArchived');
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
      'is_archived', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_archived" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isAnsweredMeta =
      const VerificationMeta('isAnswered');
  @override
  late final GeneratedColumn<bool> isAnswered = GeneratedColumn<bool>(
      'is_answered', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_answered" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _userAnswerMeta =
      const VerificationMeta('userAnswer');
  @override
  late final GeneratedColumn<int> userAnswer = GeneratedColumn<int>(
      'user_answer', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _answeredAtMeta =
      const VerificationMeta('answeredAt');
  @override
  late final GeneratedColumn<DateTime> answeredAt = GeneratedColumn<DateTime>(
      'answered_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _repetitionsMeta =
      const VerificationMeta('repetitions');
  @override
  late final GeneratedColumn<int> repetitions = GeneratedColumn<int>(
      'repetitions', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _easeFactorMeta =
      const VerificationMeta('easeFactor');
  @override
  late final GeneratedColumn<double> easeFactor = GeneratedColumn<double>(
      'ease_factor', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(2.5));
  static const VerificationMeta _intervalDaysMeta =
      const VerificationMeta('intervalDays');
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
      'interval_days', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _nextReviewMeta =
      const VerificationMeta('nextReview');
  @override
  late final GeneratedColumn<DateTime> nextReview = GeneratedColumn<DateTime>(
      'next_review', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        sessionId,
        prompt,
        optionsJson,
        correctIndex,
        explanation,
        swahili,
        type,
        clozeAnswer,
        isArchived,
        isAnswered,
        userAnswer,
        answeredAt,
        repetitions,
        easeFactor,
        intervalDays,
        nextReview
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'practice_questions';
  @override
  VerificationContext validateIntegrity(
      Insertable<PracticeQuestionRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(_sessionIdMeta,
          sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta));
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('prompt')) {
      context.handle(_promptMeta,
          prompt.isAcceptableOrUnknown(data['prompt']!, _promptMeta));
    } else if (isInserting) {
      context.missing(_promptMeta);
    }
    if (data.containsKey('options_json')) {
      context.handle(
          _optionsJsonMeta,
          optionsJson.isAcceptableOrUnknown(
              data['options_json']!, _optionsJsonMeta));
    } else if (isInserting) {
      context.missing(_optionsJsonMeta);
    }
    if (data.containsKey('correct_index')) {
      context.handle(
          _correctIndexMeta,
          correctIndex.isAcceptableOrUnknown(
              data['correct_index']!, _correctIndexMeta));
    } else if (isInserting) {
      context.missing(_correctIndexMeta);
    }
    if (data.containsKey('explanation')) {
      context.handle(
          _explanationMeta,
          explanation.isAcceptableOrUnknown(
              data['explanation']!, _explanationMeta));
    } else if (isInserting) {
      context.missing(_explanationMeta);
    }
    if (data.containsKey('swahili')) {
      context.handle(_swahiliMeta,
          swahili.isAcceptableOrUnknown(data['swahili']!, _swahiliMeta));
    } else if (isInserting) {
      context.missing(_swahiliMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    }
    if (data.containsKey('cloze_answer')) {
      context.handle(
          _clozeAnswerMeta,
          clozeAnswer.isAcceptableOrUnknown(
              data['cloze_answer']!, _clozeAnswerMeta));
    }
    if (data.containsKey('is_archived')) {
      context.handle(
          _isArchivedMeta,
          isArchived.isAcceptableOrUnknown(
              data['is_archived']!, _isArchivedMeta));
    }
    if (data.containsKey('is_answered')) {
      context.handle(
          _isAnsweredMeta,
          isAnswered.isAcceptableOrUnknown(
              data['is_answered']!, _isAnsweredMeta));
    }
    if (data.containsKey('user_answer')) {
      context.handle(
          _userAnswerMeta,
          userAnswer.isAcceptableOrUnknown(
              data['user_answer']!, _userAnswerMeta));
    }
    if (data.containsKey('answered_at')) {
      context.handle(
          _answeredAtMeta,
          answeredAt.isAcceptableOrUnknown(
              data['answered_at']!, _answeredAtMeta));
    }
    if (data.containsKey('repetitions')) {
      context.handle(
          _repetitionsMeta,
          repetitions.isAcceptableOrUnknown(
              data['repetitions']!, _repetitionsMeta));
    }
    if (data.containsKey('ease_factor')) {
      context.handle(
          _easeFactorMeta,
          easeFactor.isAcceptableOrUnknown(
              data['ease_factor']!, _easeFactorMeta));
    }
    if (data.containsKey('interval_days')) {
      context.handle(
          _intervalDaysMeta,
          intervalDays.isAcceptableOrUnknown(
              data['interval_days']!, _intervalDaysMeta));
    }
    if (data.containsKey('next_review')) {
      context.handle(
          _nextReviewMeta,
          nextReview.isAcceptableOrUnknown(
              data['next_review']!, _nextReviewMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PracticeQuestionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PracticeQuestionRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      sessionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}session_id'])!,
      prompt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}prompt'])!,
      optionsJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}options_json'])!,
      correctIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}correct_index'])!,
      explanation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}explanation'])!,
      swahili: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}swahili'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      clozeAnswer: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cloze_answer']),
      isArchived: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_archived'])!,
      isAnswered: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_answered'])!,
      userAnswer: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}user_answer']),
      answeredAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}answered_at']),
      repetitions: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}repetitions'])!,
      easeFactor: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}ease_factor'])!,
      intervalDays: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}interval_days'])!,
      nextReview: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}next_review']),
    );
  }

  @override
  $PracticeQuestionsTable createAlias(String alias) {
    return $PracticeQuestionsTable(attachedDatabase, alias);
  }
}

class PracticeQuestionRow extends DataClass
    implements Insertable<PracticeQuestionRow> {
  final String id;
  final String sessionId;
  final String prompt;
  final String optionsJson;
  final int correctIndex;
  final String explanation;
  final String swahili;
  final String type;
  final String? clozeAnswer;
  final bool isArchived;
  final bool isAnswered;
  final int? userAnswer;
  final DateTime? answeredAt;
  final int repetitions;
  final double easeFactor;
  final int intervalDays;
  final DateTime? nextReview;
  const PracticeQuestionRow(
      {required this.id,
      required this.sessionId,
      required this.prompt,
      required this.optionsJson,
      required this.correctIndex,
      required this.explanation,
      required this.swahili,
      required this.type,
      this.clozeAnswer,
      required this.isArchived,
      required this.isAnswered,
      this.userAnswer,
      this.answeredAt,
      required this.repetitions,
      required this.easeFactor,
      required this.intervalDays,
      this.nextReview});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['prompt'] = Variable<String>(prompt);
    map['options_json'] = Variable<String>(optionsJson);
    map['correct_index'] = Variable<int>(correctIndex);
    map['explanation'] = Variable<String>(explanation);
    map['swahili'] = Variable<String>(swahili);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || clozeAnswer != null) {
      map['cloze_answer'] = Variable<String>(clozeAnswer);
    }
    map['is_archived'] = Variable<bool>(isArchived);
    map['is_answered'] = Variable<bool>(isAnswered);
    if (!nullToAbsent || userAnswer != null) {
      map['user_answer'] = Variable<int>(userAnswer);
    }
    if (!nullToAbsent || answeredAt != null) {
      map['answered_at'] = Variable<DateTime>(answeredAt);
    }
    map['repetitions'] = Variable<int>(repetitions);
    map['ease_factor'] = Variable<double>(easeFactor);
    map['interval_days'] = Variable<int>(intervalDays);
    if (!nullToAbsent || nextReview != null) {
      map['next_review'] = Variable<DateTime>(nextReview);
    }
    return map;
  }

  PracticeQuestionsCompanion toCompanion(bool nullToAbsent) {
    return PracticeQuestionsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      prompt: Value(prompt),
      optionsJson: Value(optionsJson),
      correctIndex: Value(correctIndex),
      explanation: Value(explanation),
      swahili: Value(swahili),
      type: Value(type),
      clozeAnswer: clozeAnswer == null && nullToAbsent
          ? const Value.absent()
          : Value(clozeAnswer),
      isArchived: Value(isArchived),
      isAnswered: Value(isAnswered),
      userAnswer: userAnswer == null && nullToAbsent
          ? const Value.absent()
          : Value(userAnswer),
      answeredAt: answeredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(answeredAt),
      repetitions: Value(repetitions),
      easeFactor: Value(easeFactor),
      intervalDays: Value(intervalDays),
      nextReview: nextReview == null && nullToAbsent
          ? const Value.absent()
          : Value(nextReview),
    );
  }

  factory PracticeQuestionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PracticeQuestionRow(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      prompt: serializer.fromJson<String>(json['prompt']),
      optionsJson: serializer.fromJson<String>(json['optionsJson']),
      correctIndex: serializer.fromJson<int>(json['correctIndex']),
      explanation: serializer.fromJson<String>(json['explanation']),
      swahili: serializer.fromJson<String>(json['swahili']),
      type: serializer.fromJson<String>(json['type']),
      clozeAnswer: serializer.fromJson<String?>(json['clozeAnswer']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      isAnswered: serializer.fromJson<bool>(json['isAnswered']),
      userAnswer: serializer.fromJson<int?>(json['userAnswer']),
      answeredAt: serializer.fromJson<DateTime?>(json['answeredAt']),
      repetitions: serializer.fromJson<int>(json['repetitions']),
      easeFactor: serializer.fromJson<double>(json['easeFactor']),
      intervalDays: serializer.fromJson<int>(json['intervalDays']),
      nextReview: serializer.fromJson<DateTime?>(json['nextReview']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'prompt': serializer.toJson<String>(prompt),
      'optionsJson': serializer.toJson<String>(optionsJson),
      'correctIndex': serializer.toJson<int>(correctIndex),
      'explanation': serializer.toJson<String>(explanation),
      'swahili': serializer.toJson<String>(swahili),
      'type': serializer.toJson<String>(type),
      'clozeAnswer': serializer.toJson<String?>(clozeAnswer),
      'isArchived': serializer.toJson<bool>(isArchived),
      'isAnswered': serializer.toJson<bool>(isAnswered),
      'userAnswer': serializer.toJson<int?>(userAnswer),
      'answeredAt': serializer.toJson<DateTime?>(answeredAt),
      'repetitions': serializer.toJson<int>(repetitions),
      'easeFactor': serializer.toJson<double>(easeFactor),
      'intervalDays': serializer.toJson<int>(intervalDays),
      'nextReview': serializer.toJson<DateTime?>(nextReview),
    };
  }

  PracticeQuestionRow copyWith(
          {String? id,
          String? sessionId,
          String? prompt,
          String? optionsJson,
          int? correctIndex,
          String? explanation,
          String? swahili,
          String? type,
          Value<String?> clozeAnswer = const Value.absent(),
          bool? isArchived,
          bool? isAnswered,
          Value<int?> userAnswer = const Value.absent(),
          Value<DateTime?> answeredAt = const Value.absent(),
          int? repetitions,
          double? easeFactor,
          int? intervalDays,
          Value<DateTime?> nextReview = const Value.absent()}) =>
      PracticeQuestionRow(
        id: id ?? this.id,
        sessionId: sessionId ?? this.sessionId,
        prompt: prompt ?? this.prompt,
        optionsJson: optionsJson ?? this.optionsJson,
        correctIndex: correctIndex ?? this.correctIndex,
        explanation: explanation ?? this.explanation,
        swahili: swahili ?? this.swahili,
        type: type ?? this.type,
        clozeAnswer: clozeAnswer.present ? clozeAnswer.value : this.clozeAnswer,
        isArchived: isArchived ?? this.isArchived,
        isAnswered: isAnswered ?? this.isAnswered,
        userAnswer: userAnswer.present ? userAnswer.value : this.userAnswer,
        answeredAt: answeredAt.present ? answeredAt.value : this.answeredAt,
        repetitions: repetitions ?? this.repetitions,
        easeFactor: easeFactor ?? this.easeFactor,
        intervalDays: intervalDays ?? this.intervalDays,
        nextReview: nextReview.present ? nextReview.value : this.nextReview,
      );
  PracticeQuestionRow copyWithCompanion(PracticeQuestionsCompanion data) {
    return PracticeQuestionRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      prompt: data.prompt.present ? data.prompt.value : this.prompt,
      optionsJson:
          data.optionsJson.present ? data.optionsJson.value : this.optionsJson,
      correctIndex: data.correctIndex.present
          ? data.correctIndex.value
          : this.correctIndex,
      explanation:
          data.explanation.present ? data.explanation.value : this.explanation,
      swahili: data.swahili.present ? data.swahili.value : this.swahili,
      type: data.type.present ? data.type.value : this.type,
      clozeAnswer:
          data.clozeAnswer.present ? data.clozeAnswer.value : this.clozeAnswer,
      isArchived:
          data.isArchived.present ? data.isArchived.value : this.isArchived,
      isAnswered:
          data.isAnswered.present ? data.isAnswered.value : this.isAnswered,
      userAnswer:
          data.userAnswer.present ? data.userAnswer.value : this.userAnswer,
      answeredAt:
          data.answeredAt.present ? data.answeredAt.value : this.answeredAt,
      repetitions:
          data.repetitions.present ? data.repetitions.value : this.repetitions,
      easeFactor:
          data.easeFactor.present ? data.easeFactor.value : this.easeFactor,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      nextReview:
          data.nextReview.present ? data.nextReview.value : this.nextReview,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PracticeQuestionRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('prompt: $prompt, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('correctIndex: $correctIndex, ')
          ..write('explanation: $explanation, ')
          ..write('swahili: $swahili, ')
          ..write('type: $type, ')
          ..write('clozeAnswer: $clozeAnswer, ')
          ..write('isArchived: $isArchived, ')
          ..write('isAnswered: $isAnswered, ')
          ..write('userAnswer: $userAnswer, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('repetitions: $repetitions, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('nextReview: $nextReview')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      sessionId,
      prompt,
      optionsJson,
      correctIndex,
      explanation,
      swahili,
      type,
      clozeAnswer,
      isArchived,
      isAnswered,
      userAnswer,
      answeredAt,
      repetitions,
      easeFactor,
      intervalDays,
      nextReview);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PracticeQuestionRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.prompt == this.prompt &&
          other.optionsJson == this.optionsJson &&
          other.correctIndex == this.correctIndex &&
          other.explanation == this.explanation &&
          other.swahili == this.swahili &&
          other.type == this.type &&
          other.clozeAnswer == this.clozeAnswer &&
          other.isArchived == this.isArchived &&
          other.isAnswered == this.isAnswered &&
          other.userAnswer == this.userAnswer &&
          other.answeredAt == this.answeredAt &&
          other.repetitions == this.repetitions &&
          other.easeFactor == this.easeFactor &&
          other.intervalDays == this.intervalDays &&
          other.nextReview == this.nextReview);
}

class PracticeQuestionsCompanion extends UpdateCompanion<PracticeQuestionRow> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> prompt;
  final Value<String> optionsJson;
  final Value<int> correctIndex;
  final Value<String> explanation;
  final Value<String> swahili;
  final Value<String> type;
  final Value<String?> clozeAnswer;
  final Value<bool> isArchived;
  final Value<bool> isAnswered;
  final Value<int?> userAnswer;
  final Value<DateTime?> answeredAt;
  final Value<int> repetitions;
  final Value<double> easeFactor;
  final Value<int> intervalDays;
  final Value<DateTime?> nextReview;
  final Value<int> rowid;
  const PracticeQuestionsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.prompt = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.correctIndex = const Value.absent(),
    this.explanation = const Value.absent(),
    this.swahili = const Value.absent(),
    this.type = const Value.absent(),
    this.clozeAnswer = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isAnswered = const Value.absent(),
    this.userAnswer = const Value.absent(),
    this.answeredAt = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.nextReview = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PracticeQuestionsCompanion.insert({
    required String id,
    required String sessionId,
    required String prompt,
    required String optionsJson,
    required int correctIndex,
    required String explanation,
    required String swahili,
    this.type = const Value.absent(),
    this.clozeAnswer = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isAnswered = const Value.absent(),
    this.userAnswer = const Value.absent(),
    this.answeredAt = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.nextReview = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        sessionId = Value(sessionId),
        prompt = Value(prompt),
        optionsJson = Value(optionsJson),
        correctIndex = Value(correctIndex),
        explanation = Value(explanation),
        swahili = Value(swahili);
  static Insertable<PracticeQuestionRow> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? prompt,
    Expression<String>? optionsJson,
    Expression<int>? correctIndex,
    Expression<String>? explanation,
    Expression<String>? swahili,
    Expression<String>? type,
    Expression<String>? clozeAnswer,
    Expression<bool>? isArchived,
    Expression<bool>? isAnswered,
    Expression<int>? userAnswer,
    Expression<DateTime>? answeredAt,
    Expression<int>? repetitions,
    Expression<double>? easeFactor,
    Expression<int>? intervalDays,
    Expression<DateTime>? nextReview,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (prompt != null) 'prompt': prompt,
      if (optionsJson != null) 'options_json': optionsJson,
      if (correctIndex != null) 'correct_index': correctIndex,
      if (explanation != null) 'explanation': explanation,
      if (swahili != null) 'swahili': swahili,
      if (type != null) 'type': type,
      if (clozeAnswer != null) 'cloze_answer': clozeAnswer,
      if (isArchived != null) 'is_archived': isArchived,
      if (isAnswered != null) 'is_answered': isAnswered,
      if (userAnswer != null) 'user_answer': userAnswer,
      if (answeredAt != null) 'answered_at': answeredAt,
      if (repetitions != null) 'repetitions': repetitions,
      if (easeFactor != null) 'ease_factor': easeFactor,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (nextReview != null) 'next_review': nextReview,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PracticeQuestionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? sessionId,
      Value<String>? prompt,
      Value<String>? optionsJson,
      Value<int>? correctIndex,
      Value<String>? explanation,
      Value<String>? swahili,
      Value<String>? type,
      Value<String?>? clozeAnswer,
      Value<bool>? isArchived,
      Value<bool>? isAnswered,
      Value<int?>? userAnswer,
      Value<DateTime?>? answeredAt,
      Value<int>? repetitions,
      Value<double>? easeFactor,
      Value<int>? intervalDays,
      Value<DateTime?>? nextReview,
      Value<int>? rowid}) {
    return PracticeQuestionsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      prompt: prompt ?? this.prompt,
      optionsJson: optionsJson ?? this.optionsJson,
      correctIndex: correctIndex ?? this.correctIndex,
      explanation: explanation ?? this.explanation,
      swahili: swahili ?? this.swahili,
      type: type ?? this.type,
      clozeAnswer: clozeAnswer ?? this.clozeAnswer,
      isArchived: isArchived ?? this.isArchived,
      isAnswered: isAnswered ?? this.isAnswered,
      userAnswer: userAnswer ?? this.userAnswer,
      answeredAt: answeredAt ?? this.answeredAt,
      repetitions: repetitions ?? this.repetitions,
      easeFactor: easeFactor ?? this.easeFactor,
      intervalDays: intervalDays ?? this.intervalDays,
      nextReview: nextReview ?? this.nextReview,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (prompt.present) {
      map['prompt'] = Variable<String>(prompt.value);
    }
    if (optionsJson.present) {
      map['options_json'] = Variable<String>(optionsJson.value);
    }
    if (correctIndex.present) {
      map['correct_index'] = Variable<int>(correctIndex.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (swahili.present) {
      map['swahili'] = Variable<String>(swahili.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (clozeAnswer.present) {
      map['cloze_answer'] = Variable<String>(clozeAnswer.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (isAnswered.present) {
      map['is_answered'] = Variable<bool>(isAnswered.value);
    }
    if (userAnswer.present) {
      map['user_answer'] = Variable<int>(userAnswer.value);
    }
    if (answeredAt.present) {
      map['answered_at'] = Variable<DateTime>(answeredAt.value);
    }
    if (repetitions.present) {
      map['repetitions'] = Variable<int>(repetitions.value);
    }
    if (easeFactor.present) {
      map['ease_factor'] = Variable<double>(easeFactor.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (nextReview.present) {
      map['next_review'] = Variable<DateTime>(nextReview.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PracticeQuestionsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('prompt: $prompt, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('correctIndex: $correctIndex, ')
          ..write('explanation: $explanation, ')
          ..write('swahili: $swahili, ')
          ..write('type: $type, ')
          ..write('clozeAnswer: $clozeAnswer, ')
          ..write('isArchived: $isArchived, ')
          ..write('isAnswered: $isAnswered, ')
          ..write('userAnswer: $userAnswer, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('repetitions: $repetitions, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('nextReview: $nextReview, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UnitsTable units = $UnitsTable(this);
  late final $FlashcardsTable flashcards = $FlashcardsTable(this);
  late final $SavedTutorNotesTable savedTutorNotes =
      $SavedTutorNotesTable(this);
  late final $LessonsTable lessons = $LessonsTable(this);
  late final $PracticeSessionsTable practiceSessions =
      $PracticeSessionsTable(this);
  late final $PracticeQuestionsTable practiceQuestions =
      $PracticeQuestionsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        units,
        flashcards,
        savedTutorNotes,
        lessons,
        practiceSessions,
        practiceQuestions
      ];
}

typedef $$UnitsTableCreateCompanionBuilder = UnitsCompanion Function({
  Value<int> id,
  required String titleKikuyu,
  required String titleSwahili,
  required String description,
  Value<int> totalLessons,
  Value<int> completedLessons,
  Value<bool> isDownloaded,
});
typedef $$UnitsTableUpdateCompanionBuilder = UnitsCompanion Function({
  Value<int> id,
  Value<String> titleKikuyu,
  Value<String> titleSwahili,
  Value<String> description,
  Value<int> totalLessons,
  Value<int> completedLessons,
  Value<bool> isDownloaded,
});

final class $$UnitsTableReferences
    extends BaseReferences<_$AppDatabase, $UnitsTable, Unit> {
  $$UnitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FlashcardsTable, List<Flashcard>>
      _flashcardsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.flashcards,
              aliasName: 'units__id__flashcards__unit_id');

  $$FlashcardsTableProcessedTableManager get flashcardsRefs {
    final manager = $$FlashcardsTableTableManager($_db, $_db.flashcards)
        .filter((f) => f.unitId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_flashcardsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$LessonsTable, List<Lesson>> _lessonsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.lessons,
          aliasName: 'units__id__lessons__unit_id');

  $$LessonsTableProcessedTableManager get lessonsRefs {
    final manager = $$LessonsTableTableManager($_db, $_db.lessons)
        .filter((f) => f.unitId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_lessonsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$UnitsTableFilterComposer extends Composer<_$AppDatabase, $UnitsTable> {
  $$UnitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get titleKikuyu => $composableBuilder(
      column: $table.titleKikuyu, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get titleSwahili => $composableBuilder(
      column: $table.titleSwahili, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalLessons => $composableBuilder(
      column: $table.totalLessons, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get completedLessons => $composableBuilder(
      column: $table.completedLessons,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDownloaded => $composableBuilder(
      column: $table.isDownloaded, builder: (column) => ColumnFilters(column));

  Expression<bool> flashcardsRefs(
      Expression<bool> Function($$FlashcardsTableFilterComposer f) f) {
    final $$FlashcardsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.flashcards,
        getReferencedColumn: (t) => t.unitId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FlashcardsTableFilterComposer(
              $db: $db,
              $table: $db.flashcards,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> lessonsRefs(
      Expression<bool> Function($$LessonsTableFilterComposer f) f) {
    final $$LessonsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.lessons,
        getReferencedColumn: (t) => t.unitId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LessonsTableFilterComposer(
              $db: $db,
              $table: $db.lessons,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$UnitsTableOrderingComposer
    extends Composer<_$AppDatabase, $UnitsTable> {
  $$UnitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get titleKikuyu => $composableBuilder(
      column: $table.titleKikuyu, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get titleSwahili => $composableBuilder(
      column: $table.titleSwahili,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalLessons => $composableBuilder(
      column: $table.totalLessons,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get completedLessons => $composableBuilder(
      column: $table.completedLessons,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDownloaded => $composableBuilder(
      column: $table.isDownloaded,
      builder: (column) => ColumnOrderings(column));
}

class $$UnitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UnitsTable> {
  $$UnitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get titleKikuyu => $composableBuilder(
      column: $table.titleKikuyu, builder: (column) => column);

  GeneratedColumn<String> get titleSwahili => $composableBuilder(
      column: $table.titleSwahili, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<int> get totalLessons => $composableBuilder(
      column: $table.totalLessons, builder: (column) => column);

  GeneratedColumn<int> get completedLessons => $composableBuilder(
      column: $table.completedLessons, builder: (column) => column);

  GeneratedColumn<bool> get isDownloaded => $composableBuilder(
      column: $table.isDownloaded, builder: (column) => column);

  Expression<T> flashcardsRefs<T extends Object>(
      Expression<T> Function($$FlashcardsTableAnnotationComposer a) f) {
    final $$FlashcardsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.flashcards,
        getReferencedColumn: (t) => t.unitId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FlashcardsTableAnnotationComposer(
              $db: $db,
              $table: $db.flashcards,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> lessonsRefs<T extends Object>(
      Expression<T> Function($$LessonsTableAnnotationComposer a) f) {
    final $$LessonsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.lessons,
        getReferencedColumn: (t) => t.unitId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LessonsTableAnnotationComposer(
              $db: $db,
              $table: $db.lessons,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$UnitsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UnitsTable,
    Unit,
    $$UnitsTableFilterComposer,
    $$UnitsTableOrderingComposer,
    $$UnitsTableAnnotationComposer,
    $$UnitsTableCreateCompanionBuilder,
    $$UnitsTableUpdateCompanionBuilder,
    (Unit, $$UnitsTableReferences),
    Unit,
    PrefetchHooks Function({bool flashcardsRefs, bool lessonsRefs})> {
  $$UnitsTableTableManager(_$AppDatabase db, $UnitsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UnitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UnitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> titleKikuyu = const Value.absent(),
            Value<String> titleSwahili = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<int> totalLessons = const Value.absent(),
            Value<int> completedLessons = const Value.absent(),
            Value<bool> isDownloaded = const Value.absent(),
          }) =>
              UnitsCompanion(
            id: id,
            titleKikuyu: titleKikuyu,
            titleSwahili: titleSwahili,
            description: description,
            totalLessons: totalLessons,
            completedLessons: completedLessons,
            isDownloaded: isDownloaded,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String titleKikuyu,
            required String titleSwahili,
            required String description,
            Value<int> totalLessons = const Value.absent(),
            Value<int> completedLessons = const Value.absent(),
            Value<bool> isDownloaded = const Value.absent(),
          }) =>
              UnitsCompanion.insert(
            id: id,
            titleKikuyu: titleKikuyu,
            titleSwahili: titleSwahili,
            description: description,
            totalLessons: totalLessons,
            completedLessons: completedLessons,
            isDownloaded: isDownloaded,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$UnitsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {flashcardsRefs = false, lessonsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (flashcardsRefs) db.flashcards,
                if (lessonsRefs) db.lessons
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (flashcardsRefs)
                    await $_getPrefetchedData<Unit, $UnitsTable, Flashcard>(
                        currentTable: table,
                        referencedTable:
                            $$UnitsTableReferences._flashcardsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UnitsTableReferences(db, table, p0)
                                .flashcardsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.unitId == item.id),
                        typedResults: items),
                  if (lessonsRefs)
                    await $_getPrefetchedData<Unit, $UnitsTable, Lesson>(
                        currentTable: table,
                        referencedTable:
                            $$UnitsTableReferences._lessonsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UnitsTableReferences(db, table, p0).lessonsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.unitId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$UnitsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UnitsTable,
    Unit,
    $$UnitsTableFilterComposer,
    $$UnitsTableOrderingComposer,
    $$UnitsTableAnnotationComposer,
    $$UnitsTableCreateCompanionBuilder,
    $$UnitsTableUpdateCompanionBuilder,
    (Unit, $$UnitsTableReferences),
    Unit,
    PrefetchHooks Function({bool flashcardsRefs, bool lessonsRefs})>;
typedef $$FlashcardsTableCreateCompanionBuilder = FlashcardsCompanion Function({
  Value<int> id,
  required int unitId,
  required String kikuyuPhrase,
  required String swahiliTranslation,
  required String englishTranslation,
  required String phoneticGuide,
  required String grammarNote,
  Value<String?> audioAssetPath,
  Value<String?> lessonId,
  Value<String> cardType,
  Value<String> status,
  Value<String?> sourceRef,
  Value<String> exampleKikuyu,
  Value<String> exampleEnglish,
  Value<String?> frontJson,
  Value<String?> backJson,
  Value<int> repetitions,
  Value<double> easeFactor,
  Value<int> intervalDays,
  Value<DateTime> nextReviewAt,
});
typedef $$FlashcardsTableUpdateCompanionBuilder = FlashcardsCompanion Function({
  Value<int> id,
  Value<int> unitId,
  Value<String> kikuyuPhrase,
  Value<String> swahiliTranslation,
  Value<String> englishTranslation,
  Value<String> phoneticGuide,
  Value<String> grammarNote,
  Value<String?> audioAssetPath,
  Value<String?> lessonId,
  Value<String> cardType,
  Value<String> status,
  Value<String?> sourceRef,
  Value<String> exampleKikuyu,
  Value<String> exampleEnglish,
  Value<String?> frontJson,
  Value<String?> backJson,
  Value<int> repetitions,
  Value<double> easeFactor,
  Value<int> intervalDays,
  Value<DateTime> nextReviewAt,
});

final class $$FlashcardsTableReferences
    extends BaseReferences<_$AppDatabase, $FlashcardsTable, Flashcard> {
  $$FlashcardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UnitsTable _unitIdTable(_$AppDatabase db) =>
      db.units.createAlias('flashcards__unit_id__units__id');

  $$UnitsTableProcessedTableManager get unitId {
    final $_column = $_itemColumn<int>('unit_id')!;

    final manager = $$UnitsTableTableManager($_db, $_db.units)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_unitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$FlashcardsTableFilterComposer
    extends Composer<_$AppDatabase, $FlashcardsTable> {
  $$FlashcardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kikuyuPhrase => $composableBuilder(
      column: $table.kikuyuPhrase, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get swahiliTranslation => $composableBuilder(
      column: $table.swahiliTranslation,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get englishTranslation => $composableBuilder(
      column: $table.englishTranslation,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phoneticGuide => $composableBuilder(
      column: $table.phoneticGuide, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get grammarNote => $composableBuilder(
      column: $table.grammarNote, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get audioAssetPath => $composableBuilder(
      column: $table.audioAssetPath,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lessonId => $composableBuilder(
      column: $table.lessonId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cardType => $composableBuilder(
      column: $table.cardType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceRef => $composableBuilder(
      column: $table.sourceRef, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get exampleKikuyu => $composableBuilder(
      column: $table.exampleKikuyu, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get exampleEnglish => $composableBuilder(
      column: $table.exampleEnglish,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get frontJson => $composableBuilder(
      column: $table.frontJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get backJson => $composableBuilder(
      column: $table.backJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get repetitions => $composableBuilder(
      column: $table.repetitions, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get easeFactor => $composableBuilder(
      column: $table.easeFactor, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get intervalDays => $composableBuilder(
      column: $table.intervalDays, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextReviewAt => $composableBuilder(
      column: $table.nextReviewAt, builder: (column) => ColumnFilters(column));

  $$UnitsTableFilterComposer get unitId {
    final $$UnitsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.unitId,
        referencedTable: $db.units,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UnitsTableFilterComposer(
              $db: $db,
              $table: $db.units,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FlashcardsTableOrderingComposer
    extends Composer<_$AppDatabase, $FlashcardsTable> {
  $$FlashcardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kikuyuPhrase => $composableBuilder(
      column: $table.kikuyuPhrase,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get swahiliTranslation => $composableBuilder(
      column: $table.swahiliTranslation,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get englishTranslation => $composableBuilder(
      column: $table.englishTranslation,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phoneticGuide => $composableBuilder(
      column: $table.phoneticGuide,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get grammarNote => $composableBuilder(
      column: $table.grammarNote, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get audioAssetPath => $composableBuilder(
      column: $table.audioAssetPath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lessonId => $composableBuilder(
      column: $table.lessonId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cardType => $composableBuilder(
      column: $table.cardType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceRef => $composableBuilder(
      column: $table.sourceRef, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get exampleKikuyu => $composableBuilder(
      column: $table.exampleKikuyu,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get exampleEnglish => $composableBuilder(
      column: $table.exampleEnglish,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get frontJson => $composableBuilder(
      column: $table.frontJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get backJson => $composableBuilder(
      column: $table.backJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get repetitions => $composableBuilder(
      column: $table.repetitions, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get easeFactor => $composableBuilder(
      column: $table.easeFactor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get intervalDays => $composableBuilder(
      column: $table.intervalDays,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextReviewAt => $composableBuilder(
      column: $table.nextReviewAt,
      builder: (column) => ColumnOrderings(column));

  $$UnitsTableOrderingComposer get unitId {
    final $$UnitsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.unitId,
        referencedTable: $db.units,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UnitsTableOrderingComposer(
              $db: $db,
              $table: $db.units,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FlashcardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FlashcardsTable> {
  $$FlashcardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kikuyuPhrase => $composableBuilder(
      column: $table.kikuyuPhrase, builder: (column) => column);

  GeneratedColumn<String> get swahiliTranslation => $composableBuilder(
      column: $table.swahiliTranslation, builder: (column) => column);

  GeneratedColumn<String> get englishTranslation => $composableBuilder(
      column: $table.englishTranslation, builder: (column) => column);

  GeneratedColumn<String> get phoneticGuide => $composableBuilder(
      column: $table.phoneticGuide, builder: (column) => column);

  GeneratedColumn<String> get grammarNote => $composableBuilder(
      column: $table.grammarNote, builder: (column) => column);

  GeneratedColumn<String> get audioAssetPath => $composableBuilder(
      column: $table.audioAssetPath, builder: (column) => column);

  GeneratedColumn<String> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<String> get cardType =>
      $composableBuilder(column: $table.cardType, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get sourceRef =>
      $composableBuilder(column: $table.sourceRef, builder: (column) => column);

  GeneratedColumn<String> get exampleKikuyu => $composableBuilder(
      column: $table.exampleKikuyu, builder: (column) => column);

  GeneratedColumn<String> get exampleEnglish => $composableBuilder(
      column: $table.exampleEnglish, builder: (column) => column);

  GeneratedColumn<String> get frontJson =>
      $composableBuilder(column: $table.frontJson, builder: (column) => column);

  GeneratedColumn<String> get backJson =>
      $composableBuilder(column: $table.backJson, builder: (column) => column);

  GeneratedColumn<int> get repetitions => $composableBuilder(
      column: $table.repetitions, builder: (column) => column);

  GeneratedColumn<double> get easeFactor => $composableBuilder(
      column: $table.easeFactor, builder: (column) => column);

  GeneratedColumn<int> get intervalDays => $composableBuilder(
      column: $table.intervalDays, builder: (column) => column);

  GeneratedColumn<DateTime> get nextReviewAt => $composableBuilder(
      column: $table.nextReviewAt, builder: (column) => column);

  $$UnitsTableAnnotationComposer get unitId {
    final $$UnitsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.unitId,
        referencedTable: $db.units,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UnitsTableAnnotationComposer(
              $db: $db,
              $table: $db.units,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FlashcardsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FlashcardsTable,
    Flashcard,
    $$FlashcardsTableFilterComposer,
    $$FlashcardsTableOrderingComposer,
    $$FlashcardsTableAnnotationComposer,
    $$FlashcardsTableCreateCompanionBuilder,
    $$FlashcardsTableUpdateCompanionBuilder,
    (Flashcard, $$FlashcardsTableReferences),
    Flashcard,
    PrefetchHooks Function({bool unitId})> {
  $$FlashcardsTableTableManager(_$AppDatabase db, $FlashcardsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FlashcardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FlashcardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FlashcardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> unitId = const Value.absent(),
            Value<String> kikuyuPhrase = const Value.absent(),
            Value<String> swahiliTranslation = const Value.absent(),
            Value<String> englishTranslation = const Value.absent(),
            Value<String> phoneticGuide = const Value.absent(),
            Value<String> grammarNote = const Value.absent(),
            Value<String?> audioAssetPath = const Value.absent(),
            Value<String?> lessonId = const Value.absent(),
            Value<String> cardType = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> sourceRef = const Value.absent(),
            Value<String> exampleKikuyu = const Value.absent(),
            Value<String> exampleEnglish = const Value.absent(),
            Value<String?> frontJson = const Value.absent(),
            Value<String?> backJson = const Value.absent(),
            Value<int> repetitions = const Value.absent(),
            Value<double> easeFactor = const Value.absent(),
            Value<int> intervalDays = const Value.absent(),
            Value<DateTime> nextReviewAt = const Value.absent(),
          }) =>
              FlashcardsCompanion(
            id: id,
            unitId: unitId,
            kikuyuPhrase: kikuyuPhrase,
            swahiliTranslation: swahiliTranslation,
            englishTranslation: englishTranslation,
            phoneticGuide: phoneticGuide,
            grammarNote: grammarNote,
            audioAssetPath: audioAssetPath,
            lessonId: lessonId,
            cardType: cardType,
            status: status,
            sourceRef: sourceRef,
            exampleKikuyu: exampleKikuyu,
            exampleEnglish: exampleEnglish,
            frontJson: frontJson,
            backJson: backJson,
            repetitions: repetitions,
            easeFactor: easeFactor,
            intervalDays: intervalDays,
            nextReviewAt: nextReviewAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int unitId,
            required String kikuyuPhrase,
            required String swahiliTranslation,
            required String englishTranslation,
            required String phoneticGuide,
            required String grammarNote,
            Value<String?> audioAssetPath = const Value.absent(),
            Value<String?> lessonId = const Value.absent(),
            Value<String> cardType = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> sourceRef = const Value.absent(),
            Value<String> exampleKikuyu = const Value.absent(),
            Value<String> exampleEnglish = const Value.absent(),
            Value<String?> frontJson = const Value.absent(),
            Value<String?> backJson = const Value.absent(),
            Value<int> repetitions = const Value.absent(),
            Value<double> easeFactor = const Value.absent(),
            Value<int> intervalDays = const Value.absent(),
            Value<DateTime> nextReviewAt = const Value.absent(),
          }) =>
              FlashcardsCompanion.insert(
            id: id,
            unitId: unitId,
            kikuyuPhrase: kikuyuPhrase,
            swahiliTranslation: swahiliTranslation,
            englishTranslation: englishTranslation,
            phoneticGuide: phoneticGuide,
            grammarNote: grammarNote,
            audioAssetPath: audioAssetPath,
            lessonId: lessonId,
            cardType: cardType,
            status: status,
            sourceRef: sourceRef,
            exampleKikuyu: exampleKikuyu,
            exampleEnglish: exampleEnglish,
            frontJson: frontJson,
            backJson: backJson,
            repetitions: repetitions,
            easeFactor: easeFactor,
            intervalDays: intervalDays,
            nextReviewAt: nextReviewAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$FlashcardsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({unitId = false}) {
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
                if (unitId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.unitId,
                    referencedTable:
                        $$FlashcardsTableReferences._unitIdTable(db),
                    referencedColumn:
                        $$FlashcardsTableReferences._unitIdTable(db).id,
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

typedef $$FlashcardsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FlashcardsTable,
    Flashcard,
    $$FlashcardsTableFilterComposer,
    $$FlashcardsTableOrderingComposer,
    $$FlashcardsTableAnnotationComposer,
    $$FlashcardsTableCreateCompanionBuilder,
    $$FlashcardsTableUpdateCompanionBuilder,
    (Flashcard, $$FlashcardsTableReferences),
    Flashcard,
    PrefetchHooks Function({bool unitId})>;
typedef $$SavedTutorNotesTableCreateCompanionBuilder = SavedTutorNotesCompanion
    Function({
  Value<int> id,
  required String userPrompt,
  required String aiCorrection,
  required String swahiliEquivalent,
  Value<DateTime> createdAt,
});
typedef $$SavedTutorNotesTableUpdateCompanionBuilder = SavedTutorNotesCompanion
    Function({
  Value<int> id,
  Value<String> userPrompt,
  Value<String> aiCorrection,
  Value<String> swahiliEquivalent,
  Value<DateTime> createdAt,
});

class $$SavedTutorNotesTableFilterComposer
    extends Composer<_$AppDatabase, $SavedTutorNotesTable> {
  $$SavedTutorNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userPrompt => $composableBuilder(
      column: $table.userPrompt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get aiCorrection => $composableBuilder(
      column: $table.aiCorrection, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get swahiliEquivalent => $composableBuilder(
      column: $table.swahiliEquivalent,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$SavedTutorNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedTutorNotesTable> {
  $$SavedTutorNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userPrompt => $composableBuilder(
      column: $table.userPrompt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get aiCorrection => $composableBuilder(
      column: $table.aiCorrection,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get swahiliEquivalent => $composableBuilder(
      column: $table.swahiliEquivalent,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$SavedTutorNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedTutorNotesTable> {
  $$SavedTutorNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userPrompt => $composableBuilder(
      column: $table.userPrompt, builder: (column) => column);

  GeneratedColumn<String> get aiCorrection => $composableBuilder(
      column: $table.aiCorrection, builder: (column) => column);

  GeneratedColumn<String> get swahiliEquivalent => $composableBuilder(
      column: $table.swahiliEquivalent, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SavedTutorNotesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SavedTutorNotesTable,
    SavedTutorNote,
    $$SavedTutorNotesTableFilterComposer,
    $$SavedTutorNotesTableOrderingComposer,
    $$SavedTutorNotesTableAnnotationComposer,
    $$SavedTutorNotesTableCreateCompanionBuilder,
    $$SavedTutorNotesTableUpdateCompanionBuilder,
    (
      SavedTutorNote,
      BaseReferences<_$AppDatabase, $SavedTutorNotesTable, SavedTutorNote>
    ),
    SavedTutorNote,
    PrefetchHooks Function()> {
  $$SavedTutorNotesTableTableManager(
      _$AppDatabase db, $SavedTutorNotesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedTutorNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedTutorNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedTutorNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> userPrompt = const Value.absent(),
            Value<String> aiCorrection = const Value.absent(),
            Value<String> swahiliEquivalent = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              SavedTutorNotesCompanion(
            id: id,
            userPrompt: userPrompt,
            aiCorrection: aiCorrection,
            swahiliEquivalent: swahiliEquivalent,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String userPrompt,
            required String aiCorrection,
            required String swahiliEquivalent,
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              SavedTutorNotesCompanion.insert(
            id: id,
            userPrompt: userPrompt,
            aiCorrection: aiCorrection,
            swahiliEquivalent: swahiliEquivalent,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SavedTutorNotesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SavedTutorNotesTable,
    SavedTutorNote,
    $$SavedTutorNotesTableFilterComposer,
    $$SavedTutorNotesTableOrderingComposer,
    $$SavedTutorNotesTableAnnotationComposer,
    $$SavedTutorNotesTableCreateCompanionBuilder,
    $$SavedTutorNotesTableUpdateCompanionBuilder,
    (
      SavedTutorNote,
      BaseReferences<_$AppDatabase, $SavedTutorNotesTable, SavedTutorNote>
    ),
    SavedTutorNote,
    PrefetchHooks Function()>;
typedef $$LessonsTableCreateCompanionBuilder = LessonsCompanion Function({
  required String id,
  required int unitId,
  required int position,
  required String title,
  Value<String> status,
  Value<DateTime?> generatedAt,
  Value<int> rowid,
});
typedef $$LessonsTableUpdateCompanionBuilder = LessonsCompanion Function({
  Value<String> id,
  Value<int> unitId,
  Value<int> position,
  Value<String> title,
  Value<String> status,
  Value<DateTime?> generatedAt,
  Value<int> rowid,
});

final class $$LessonsTableReferences
    extends BaseReferences<_$AppDatabase, $LessonsTable, Lesson> {
  $$LessonsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UnitsTable _unitIdTable(_$AppDatabase db) =>
      db.units.createAlias('lessons__unit_id__units__id');

  $$UnitsTableProcessedTableManager get unitId {
    final $_column = $_itemColumn<int>('unit_id')!;

    final manager = $$UnitsTableTableManager($_db, $_db.units)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_unitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$LessonsTableFilterComposer
    extends Composer<_$AppDatabase, $LessonsTable> {
  $$LessonsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get generatedAt => $composableBuilder(
      column: $table.generatedAt, builder: (column) => ColumnFilters(column));

  $$UnitsTableFilterComposer get unitId {
    final $$UnitsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.unitId,
        referencedTable: $db.units,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UnitsTableFilterComposer(
              $db: $db,
              $table: $db.units,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LessonsTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonsTable> {
  $$LessonsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get generatedAt => $composableBuilder(
      column: $table.generatedAt, builder: (column) => ColumnOrderings(column));

  $$UnitsTableOrderingComposer get unitId {
    final $$UnitsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.unitId,
        referencedTable: $db.units,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UnitsTableOrderingComposer(
              $db: $db,
              $table: $db.units,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LessonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonsTable> {
  $$LessonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get generatedAt => $composableBuilder(
      column: $table.generatedAt, builder: (column) => column);

  $$UnitsTableAnnotationComposer get unitId {
    final $$UnitsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.unitId,
        referencedTable: $db.units,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UnitsTableAnnotationComposer(
              $db: $db,
              $table: $db.units,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LessonsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LessonsTable,
    Lesson,
    $$LessonsTableFilterComposer,
    $$LessonsTableOrderingComposer,
    $$LessonsTableAnnotationComposer,
    $$LessonsTableCreateCompanionBuilder,
    $$LessonsTableUpdateCompanionBuilder,
    (Lesson, $$LessonsTableReferences),
    Lesson,
    PrefetchHooks Function({bool unitId})> {
  $$LessonsTableTableManager(_$AppDatabase db, $LessonsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LessonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<int> unitId = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime?> generatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LessonsCompanion(
            id: id,
            unitId: unitId,
            position: position,
            title: title,
            status: status,
            generatedAt: generatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required int unitId,
            required int position,
            required String title,
            Value<String> status = const Value.absent(),
            Value<DateTime?> generatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LessonsCompanion.insert(
            id: id,
            unitId: unitId,
            position: position,
            title: title,
            status: status,
            generatedAt: generatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$LessonsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({unitId = false}) {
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
                if (unitId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.unitId,
                    referencedTable: $$LessonsTableReferences._unitIdTable(db),
                    referencedColumn:
                        $$LessonsTableReferences._unitIdTable(db).id,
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

typedef $$LessonsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LessonsTable,
    Lesson,
    $$LessonsTableFilterComposer,
    $$LessonsTableOrderingComposer,
    $$LessonsTableAnnotationComposer,
    $$LessonsTableCreateCompanionBuilder,
    $$LessonsTableUpdateCompanionBuilder,
    (Lesson, $$LessonsTableReferences),
    Lesson,
    PrefetchHooks Function({bool unitId})>;
typedef $$PracticeSessionsTableCreateCompanionBuilder
    = PracticeSessionsCompanion Function({
  required String id,
  Value<String> source,
  Value<DateTime> createdAt,
  Value<int> currentIndex,
  Value<bool> isCompleted,
  Value<DateTime?> completedAt,
  Value<int?> score,
  Value<int> rowid,
});
typedef $$PracticeSessionsTableUpdateCompanionBuilder
    = PracticeSessionsCompanion Function({
  Value<String> id,
  Value<String> source,
  Value<DateTime> createdAt,
  Value<int> currentIndex,
  Value<bool> isCompleted,
  Value<DateTime?> completedAt,
  Value<int?> score,
  Value<int> rowid,
});

final class $$PracticeSessionsTableReferences extends BaseReferences<
    _$AppDatabase, $PracticeSessionsTable, PracticeSessionRow> {
  $$PracticeSessionsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PracticeQuestionsTable, List<PracticeQuestionRow>>
      _practiceQuestionsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.practiceQuestions,
              aliasName:
                  'practice_sessions__id__practice_questions__session_id');

  $$PracticeQuestionsTableProcessedTableManager get practiceQuestionsRefs {
    final manager = $$PracticeQuestionsTableTableManager(
            $_db, $_db.practiceQuestions)
        .filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_practiceQuestionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$PracticeSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $PracticeSessionsTable> {
  $$PracticeSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get currentIndex => $composableBuilder(
      column: $table.currentIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isCompleted => $composableBuilder(
      column: $table.isCompleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnFilters(column));

  Expression<bool> practiceQuestionsRefs(
      Expression<bool> Function($$PracticeQuestionsTableFilterComposer f) f) {
    final $$PracticeQuestionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.practiceQuestions,
        getReferencedColumn: (t) => t.sessionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PracticeQuestionsTableFilterComposer(
              $db: $db,
              $table: $db.practiceQuestions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$PracticeSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PracticeSessionsTable> {
  $$PracticeSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get currentIndex => $composableBuilder(
      column: $table.currentIndex,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
      column: $table.isCompleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnOrderings(column));
}

class $$PracticeSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PracticeSessionsTable> {
  $$PracticeSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get currentIndex => $composableBuilder(
      column: $table.currentIndex, builder: (column) => column);

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
      column: $table.isCompleted, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => column);

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  Expression<T> practiceQuestionsRefs<T extends Object>(
      Expression<T> Function($$PracticeQuestionsTableAnnotationComposer a) f) {
    final $$PracticeQuestionsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.practiceQuestions,
            getReferencedColumn: (t) => t.sessionId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$PracticeQuestionsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.practiceQuestions,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$PracticeSessionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PracticeSessionsTable,
    PracticeSessionRow,
    $$PracticeSessionsTableFilterComposer,
    $$PracticeSessionsTableOrderingComposer,
    $$PracticeSessionsTableAnnotationComposer,
    $$PracticeSessionsTableCreateCompanionBuilder,
    $$PracticeSessionsTableUpdateCompanionBuilder,
    (PracticeSessionRow, $$PracticeSessionsTableReferences),
    PracticeSessionRow,
    PrefetchHooks Function({bool practiceQuestionsRefs})> {
  $$PracticeSessionsTableTableManager(
      _$AppDatabase db, $PracticeSessionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PracticeSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PracticeSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PracticeSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> currentIndex = const Value.absent(),
            Value<bool> isCompleted = const Value.absent(),
            Value<DateTime?> completedAt = const Value.absent(),
            Value<int?> score = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PracticeSessionsCompanion(
            id: id,
            source: source,
            createdAt: createdAt,
            currentIndex: currentIndex,
            isCompleted: isCompleted,
            completedAt: completedAt,
            score: score,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String> source = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> currentIndex = const Value.absent(),
            Value<bool> isCompleted = const Value.absent(),
            Value<DateTime?> completedAt = const Value.absent(),
            Value<int?> score = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PracticeSessionsCompanion.insert(
            id: id,
            source: source,
            createdAt: createdAt,
            currentIndex: currentIndex,
            isCompleted: isCompleted,
            completedAt: completedAt,
            score: score,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$PracticeSessionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({practiceQuestionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (practiceQuestionsRefs) db.practiceQuestions
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (practiceQuestionsRefs)
                    await $_getPrefetchedData<PracticeSessionRow,
                            $PracticeSessionsTable, PracticeQuestionRow>(
                        currentTable: table,
                        referencedTable: $$PracticeSessionsTableReferences
                            ._practiceQuestionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PracticeSessionsTableReferences(db, table, p0)
                                .practiceQuestionsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.sessionId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$PracticeSessionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PracticeSessionsTable,
    PracticeSessionRow,
    $$PracticeSessionsTableFilterComposer,
    $$PracticeSessionsTableOrderingComposer,
    $$PracticeSessionsTableAnnotationComposer,
    $$PracticeSessionsTableCreateCompanionBuilder,
    $$PracticeSessionsTableUpdateCompanionBuilder,
    (PracticeSessionRow, $$PracticeSessionsTableReferences),
    PracticeSessionRow,
    PrefetchHooks Function({bool practiceQuestionsRefs})>;
typedef $$PracticeQuestionsTableCreateCompanionBuilder
    = PracticeQuestionsCompanion Function({
  required String id,
  required String sessionId,
  required String prompt,
  required String optionsJson,
  required int correctIndex,
  required String explanation,
  required String swahili,
  Value<String> type,
  Value<String?> clozeAnswer,
  Value<bool> isArchived,
  Value<bool> isAnswered,
  Value<int?> userAnswer,
  Value<DateTime?> answeredAt,
  Value<int> repetitions,
  Value<double> easeFactor,
  Value<int> intervalDays,
  Value<DateTime?> nextReview,
  Value<int> rowid,
});
typedef $$PracticeQuestionsTableUpdateCompanionBuilder
    = PracticeQuestionsCompanion Function({
  Value<String> id,
  Value<String> sessionId,
  Value<String> prompt,
  Value<String> optionsJson,
  Value<int> correctIndex,
  Value<String> explanation,
  Value<String> swahili,
  Value<String> type,
  Value<String?> clozeAnswer,
  Value<bool> isArchived,
  Value<bool> isAnswered,
  Value<int?> userAnswer,
  Value<DateTime?> answeredAt,
  Value<int> repetitions,
  Value<double> easeFactor,
  Value<int> intervalDays,
  Value<DateTime?> nextReview,
  Value<int> rowid,
});

final class $$PracticeQuestionsTableReferences extends BaseReferences<
    _$AppDatabase, $PracticeQuestionsTable, PracticeQuestionRow> {
  $$PracticeQuestionsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $PracticeSessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.practiceSessions
          .createAlias('practice_questions__session_id__practice_sessions__id');

  $$PracticeSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager =
        $$PracticeSessionsTableTableManager($_db, $_db.practiceSessions)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$PracticeQuestionsTableFilterComposer
    extends Composer<_$AppDatabase, $PracticeQuestionsTable> {
  $$PracticeQuestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get prompt => $composableBuilder(
      column: $table.prompt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get optionsJson => $composableBuilder(
      column: $table.optionsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get correctIndex => $composableBuilder(
      column: $table.correctIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get explanation => $composableBuilder(
      column: $table.explanation, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get swahili => $composableBuilder(
      column: $table.swahili, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clozeAnswer => $composableBuilder(
      column: $table.clozeAnswer, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isAnswered => $composableBuilder(
      column: $table.isAnswered, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get userAnswer => $composableBuilder(
      column: $table.userAnswer, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get answeredAt => $composableBuilder(
      column: $table.answeredAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get repetitions => $composableBuilder(
      column: $table.repetitions, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get easeFactor => $composableBuilder(
      column: $table.easeFactor, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get intervalDays => $composableBuilder(
      column: $table.intervalDays, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextReview => $composableBuilder(
      column: $table.nextReview, builder: (column) => ColumnFilters(column));

  $$PracticeSessionsTableFilterComposer get sessionId {
    final $$PracticeSessionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionId,
        referencedTable: $db.practiceSessions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PracticeSessionsTableFilterComposer(
              $db: $db,
              $table: $db.practiceSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PracticeQuestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PracticeQuestionsTable> {
  $$PracticeQuestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get prompt => $composableBuilder(
      column: $table.prompt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get optionsJson => $composableBuilder(
      column: $table.optionsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get correctIndex => $composableBuilder(
      column: $table.correctIndex,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get explanation => $composableBuilder(
      column: $table.explanation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get swahili => $composableBuilder(
      column: $table.swahili, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clozeAnswer => $composableBuilder(
      column: $table.clozeAnswer, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isAnswered => $composableBuilder(
      column: $table.isAnswered, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get userAnswer => $composableBuilder(
      column: $table.userAnswer, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get answeredAt => $composableBuilder(
      column: $table.answeredAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get repetitions => $composableBuilder(
      column: $table.repetitions, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get easeFactor => $composableBuilder(
      column: $table.easeFactor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get intervalDays => $composableBuilder(
      column: $table.intervalDays,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextReview => $composableBuilder(
      column: $table.nextReview, builder: (column) => ColumnOrderings(column));

  $$PracticeSessionsTableOrderingComposer get sessionId {
    final $$PracticeSessionsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionId,
        referencedTable: $db.practiceSessions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PracticeSessionsTableOrderingComposer(
              $db: $db,
              $table: $db.practiceSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PracticeQuestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PracticeQuestionsTable> {
  $$PracticeQuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get prompt =>
      $composableBuilder(column: $table.prompt, builder: (column) => column);

  GeneratedColumn<String> get optionsJson => $composableBuilder(
      column: $table.optionsJson, builder: (column) => column);

  GeneratedColumn<int> get correctIndex => $composableBuilder(
      column: $table.correctIndex, builder: (column) => column);

  GeneratedColumn<String> get explanation => $composableBuilder(
      column: $table.explanation, builder: (column) => column);

  GeneratedColumn<String> get swahili =>
      $composableBuilder(column: $table.swahili, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get clozeAnswer => $composableBuilder(
      column: $table.clozeAnswer, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => column);

  GeneratedColumn<bool> get isAnswered => $composableBuilder(
      column: $table.isAnswered, builder: (column) => column);

  GeneratedColumn<int> get userAnswer => $composableBuilder(
      column: $table.userAnswer, builder: (column) => column);

  GeneratedColumn<DateTime> get answeredAt => $composableBuilder(
      column: $table.answeredAt, builder: (column) => column);

  GeneratedColumn<int> get repetitions => $composableBuilder(
      column: $table.repetitions, builder: (column) => column);

  GeneratedColumn<double> get easeFactor => $composableBuilder(
      column: $table.easeFactor, builder: (column) => column);

  GeneratedColumn<int> get intervalDays => $composableBuilder(
      column: $table.intervalDays, builder: (column) => column);

  GeneratedColumn<DateTime> get nextReview => $composableBuilder(
      column: $table.nextReview, builder: (column) => column);

  $$PracticeSessionsTableAnnotationComposer get sessionId {
    final $$PracticeSessionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionId,
        referencedTable: $db.practiceSessions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PracticeSessionsTableAnnotationComposer(
              $db: $db,
              $table: $db.practiceSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PracticeQuestionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PracticeQuestionsTable,
    PracticeQuestionRow,
    $$PracticeQuestionsTableFilterComposer,
    $$PracticeQuestionsTableOrderingComposer,
    $$PracticeQuestionsTableAnnotationComposer,
    $$PracticeQuestionsTableCreateCompanionBuilder,
    $$PracticeQuestionsTableUpdateCompanionBuilder,
    (PracticeQuestionRow, $$PracticeQuestionsTableReferences),
    PracticeQuestionRow,
    PrefetchHooks Function({bool sessionId})> {
  $$PracticeQuestionsTableTableManager(
      _$AppDatabase db, $PracticeQuestionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PracticeQuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PracticeQuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PracticeQuestionsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> sessionId = const Value.absent(),
            Value<String> prompt = const Value.absent(),
            Value<String> optionsJson = const Value.absent(),
            Value<int> correctIndex = const Value.absent(),
            Value<String> explanation = const Value.absent(),
            Value<String> swahili = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String?> clozeAnswer = const Value.absent(),
            Value<bool> isArchived = const Value.absent(),
            Value<bool> isAnswered = const Value.absent(),
            Value<int?> userAnswer = const Value.absent(),
            Value<DateTime?> answeredAt = const Value.absent(),
            Value<int> repetitions = const Value.absent(),
            Value<double> easeFactor = const Value.absent(),
            Value<int> intervalDays = const Value.absent(),
            Value<DateTime?> nextReview = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PracticeQuestionsCompanion(
            id: id,
            sessionId: sessionId,
            prompt: prompt,
            optionsJson: optionsJson,
            correctIndex: correctIndex,
            explanation: explanation,
            swahili: swahili,
            type: type,
            clozeAnswer: clozeAnswer,
            isArchived: isArchived,
            isAnswered: isAnswered,
            userAnswer: userAnswer,
            answeredAt: answeredAt,
            repetitions: repetitions,
            easeFactor: easeFactor,
            intervalDays: intervalDays,
            nextReview: nextReview,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String sessionId,
            required String prompt,
            required String optionsJson,
            required int correctIndex,
            required String explanation,
            required String swahili,
            Value<String> type = const Value.absent(),
            Value<String?> clozeAnswer = const Value.absent(),
            Value<bool> isArchived = const Value.absent(),
            Value<bool> isAnswered = const Value.absent(),
            Value<int?> userAnswer = const Value.absent(),
            Value<DateTime?> answeredAt = const Value.absent(),
            Value<int> repetitions = const Value.absent(),
            Value<double> easeFactor = const Value.absent(),
            Value<int> intervalDays = const Value.absent(),
            Value<DateTime?> nextReview = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PracticeQuestionsCompanion.insert(
            id: id,
            sessionId: sessionId,
            prompt: prompt,
            optionsJson: optionsJson,
            correctIndex: correctIndex,
            explanation: explanation,
            swahili: swahili,
            type: type,
            clozeAnswer: clozeAnswer,
            isArchived: isArchived,
            isAnswered: isAnswered,
            userAnswer: userAnswer,
            answeredAt: answeredAt,
            repetitions: repetitions,
            easeFactor: easeFactor,
            intervalDays: intervalDays,
            nextReview: nextReview,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$PracticeQuestionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                if (sessionId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.sessionId,
                    referencedTable:
                        $$PracticeQuestionsTableReferences._sessionIdTable(db),
                    referencedColumn: $$PracticeQuestionsTableReferences
                        ._sessionIdTable(db)
                        .id,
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

typedef $$PracticeQuestionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PracticeQuestionsTable,
    PracticeQuestionRow,
    $$PracticeQuestionsTableFilterComposer,
    $$PracticeQuestionsTableOrderingComposer,
    $$PracticeQuestionsTableAnnotationComposer,
    $$PracticeQuestionsTableCreateCompanionBuilder,
    $$PracticeQuestionsTableUpdateCompanionBuilder,
    (PracticeQuestionRow, $$PracticeQuestionsTableReferences),
    PracticeQuestionRow,
    PrefetchHooks Function({bool sessionId})>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UnitsTableTableManager get units =>
      $$UnitsTableTableManager(_db, _db.units);
  $$FlashcardsTableTableManager get flashcards =>
      $$FlashcardsTableTableManager(_db, _db.flashcards);
  $$SavedTutorNotesTableTableManager get savedTutorNotes =>
      $$SavedTutorNotesTableTableManager(_db, _db.savedTutorNotes);
  $$LessonsTableTableManager get lessons =>
      $$LessonsTableTableManager(_db, _db.lessons);
  $$PracticeSessionsTableTableManager get practiceSessions =>
      $$PracticeSessionsTableTableManager(_db, _db.practiceSessions);
  $$PracticeQuestionsTableTableManager get practiceQuestions =>
      $$PracticeQuestionsTableTableManager(_db, _db.practiceQuestions);
}
