// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UserProfilesTable extends UserProfiles
    with TableInfo<$UserProfilesTable, UserProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('default'));
  static const VerificationMeta _profileTypeMeta =
      const VerificationMeta('profileType');
  @override
  late final GeneratedColumn<String> profileType = GeneratedColumn<String>(
      'profile_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('brother'));
  static const VerificationMeta _asrSchoolMeta =
      const VerificationMeta('asrSchool');
  @override
  late final GeneratedColumn<int> asrSchool = GeneratedColumn<int>(
      'asr_school', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _earnedEffortPointsMeta =
      const VerificationMeta('earnedEffortPoints');
  @override
  late final GeneratedColumn<int> earnedEffortPoints = GeneratedColumn<int>(
      'earned_effort_points', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _spentEffortPointsMeta =
      const VerificationMeta('spentEffortPoints');
  @override
  late final GeneratedColumn<int> spentEffortPoints = GeneratedColumn<int>(
      'spent_effort_points', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isExemptActiveMeta =
      const VerificationMeta('isExemptActive');
  @override
  late final GeneratedColumn<bool> isExemptActive = GeneratedColumn<bool>(
      'is_exempt_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_exempt_active" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _exemptMutedAtMeta =
      const VerificationMeta('exemptMutedAt');
  @override
  late final GeneratedColumn<DateTime> exemptMutedAt =
      GeneratedColumn<DateTime>('exempt_muted_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _exemptPauseUntilMeta =
      const VerificationMeta('exemptPauseUntil');
  @override
  late final GeneratedColumn<DateTime> exemptPauseUntil =
      GeneratedColumn<DateTime>('exempt_pause_until', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _exemptRepromptAtMeta =
      const VerificationMeta('exemptRepromptAt');
  @override
  late final GeneratedColumn<DateTime> exemptRepromptAt =
      GeneratedColumn<DateTime>('exempt_reprompt_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastLoggedPrayerDayKeyMeta =
      const VerificationMeta('lastLoggedPrayerDayKey');
  @override
  late final GeneratedColumn<String> lastLoggedPrayerDayKey =
      GeneratedColumn<String>('last_logged_prayer_day_key', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isGuestMeta =
      const VerificationMeta('isGuest');
  @override
  late final GeneratedColumn<bool> isGuest = GeneratedColumn<bool>(
      'is_guest', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_guest" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _linkedAccountIdMeta =
      const VerificationMeta('linkedAccountId');
  @override
  late final GeneratedColumn<String> linkedAccountId = GeneratedColumn<String>(
      'linked_account_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _guestMergedAtMeta =
      const VerificationMeta('guestMergedAt');
  @override
  late final GeneratedColumn<DateTime> guestMergedAt =
      GeneratedColumn<DateTime>('guest_merged_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        profileType,
        asrSchool,
        earnedEffortPoints,
        spentEffortPoints,
        isExemptActive,
        exemptMutedAt,
        exemptPauseUntil,
        exemptRepromptAt,
        lastLoggedPrayerDayKey,
        isGuest,
        linkedAccountId,
        guestMergedAt,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profiles';
  @override
  VerificationContext validateIntegrity(Insertable<UserProfile> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('profile_type')) {
      context.handle(
          _profileTypeMeta,
          profileType.isAcceptableOrUnknown(
              data['profile_type']!, _profileTypeMeta));
    }
    if (data.containsKey('asr_school')) {
      context.handle(_asrSchoolMeta,
          asrSchool.isAcceptableOrUnknown(data['asr_school']!, _asrSchoolMeta));
    }
    if (data.containsKey('earned_effort_points')) {
      context.handle(
          _earnedEffortPointsMeta,
          earnedEffortPoints.isAcceptableOrUnknown(
              data['earned_effort_points']!, _earnedEffortPointsMeta));
    }
    if (data.containsKey('spent_effort_points')) {
      context.handle(
          _spentEffortPointsMeta,
          spentEffortPoints.isAcceptableOrUnknown(
              data['spent_effort_points']!, _spentEffortPointsMeta));
    }
    if (data.containsKey('is_exempt_active')) {
      context.handle(
          _isExemptActiveMeta,
          isExemptActive.isAcceptableOrUnknown(
              data['is_exempt_active']!, _isExemptActiveMeta));
    }
    if (data.containsKey('exempt_muted_at')) {
      context.handle(
          _exemptMutedAtMeta,
          exemptMutedAt.isAcceptableOrUnknown(
              data['exempt_muted_at']!, _exemptMutedAtMeta));
    }
    if (data.containsKey('exempt_pause_until')) {
      context.handle(
          _exemptPauseUntilMeta,
          exemptPauseUntil.isAcceptableOrUnknown(
              data['exempt_pause_until']!, _exemptPauseUntilMeta));
    }
    if (data.containsKey('exempt_reprompt_at')) {
      context.handle(
          _exemptRepromptAtMeta,
          exemptRepromptAt.isAcceptableOrUnknown(
              data['exempt_reprompt_at']!, _exemptRepromptAtMeta));
    }
    if (data.containsKey('last_logged_prayer_day_key')) {
      context.handle(
          _lastLoggedPrayerDayKeyMeta,
          lastLoggedPrayerDayKey.isAcceptableOrUnknown(
              data['last_logged_prayer_day_key']!,
              _lastLoggedPrayerDayKeyMeta));
    }
    if (data.containsKey('is_guest')) {
      context.handle(_isGuestMeta,
          isGuest.isAcceptableOrUnknown(data['is_guest']!, _isGuestMeta));
    }
    if (data.containsKey('linked_account_id')) {
      context.handle(
          _linkedAccountIdMeta,
          linkedAccountId.isAcceptableOrUnknown(
              data['linked_account_id']!, _linkedAccountIdMeta));
    }
    if (data.containsKey('guest_merged_at')) {
      context.handle(
          _guestMergedAtMeta,
          guestMergedAt.isAcceptableOrUnknown(
              data['guest_merged_at']!, _guestMergedAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfile(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      profileType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}profile_type'])!,
      asrSchool: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}asr_school'])!,
      earnedEffortPoints: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}earned_effort_points'])!,
      spentEffortPoints: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}spent_effort_points'])!,
      isExemptActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_exempt_active'])!,
      exemptMutedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}exempt_muted_at']),
      exemptPauseUntil: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}exempt_pause_until']),
      exemptRepromptAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}exempt_reprompt_at']),
      lastLoggedPrayerDayKey: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}last_logged_prayer_day_key']),
      isGuest: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_guest'])!,
      linkedAccountId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}linked_account_id']),
      guestMergedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}guest_merged_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $UserProfilesTable createAlias(String alias) {
    return $UserProfilesTable(attachedDatabase, alias);
  }
}

class UserProfile extends DataClass implements Insertable<UserProfile> {
  final String id;

  /// `'brother'` or `'sister'` (matches [UserProfileType.name]).
  final String profileType;

  /// Asr juristic school: `1` = Hanafi (default), `0` = Shafi/Standard.
  final int asrSchool;

  /// Total Effort Points earned (1 per 7 completed all-5 days; non-revocable).
  final int earnedEffortPoints;

  /// Effort Points spent unlocking Sahaba Cards.
  final int spentEffortPoints;

  /// Women's Exempt Days notification mute state.
  final bool isExemptActive;
  final DateTime? exemptMutedAt;
  final DateTime? exemptPauseUntil;
  final DateTime? exemptRepromptAt;

  /// Last Fajr-to-Fajr `YYYY-MM-DD` key where a prayer was logged.
  final String? lastLoggedPrayerDayKey;

  /// Guest-to-account merge flags.
  final bool isGuest;
  final String? linkedAccountId;
  final DateTime? guestMergedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const UserProfile(
      {required this.id,
      required this.profileType,
      required this.asrSchool,
      required this.earnedEffortPoints,
      required this.spentEffortPoints,
      required this.isExemptActive,
      this.exemptMutedAt,
      this.exemptPauseUntil,
      this.exemptRepromptAt,
      this.lastLoggedPrayerDayKey,
      required this.isGuest,
      this.linkedAccountId,
      this.guestMergedAt,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_type'] = Variable<String>(profileType);
    map['asr_school'] = Variable<int>(asrSchool);
    map['earned_effort_points'] = Variable<int>(earnedEffortPoints);
    map['spent_effort_points'] = Variable<int>(spentEffortPoints);
    map['is_exempt_active'] = Variable<bool>(isExemptActive);
    if (!nullToAbsent || exemptMutedAt != null) {
      map['exempt_muted_at'] = Variable<DateTime>(exemptMutedAt);
    }
    if (!nullToAbsent || exemptPauseUntil != null) {
      map['exempt_pause_until'] = Variable<DateTime>(exemptPauseUntil);
    }
    if (!nullToAbsent || exemptRepromptAt != null) {
      map['exempt_reprompt_at'] = Variable<DateTime>(exemptRepromptAt);
    }
    if (!nullToAbsent || lastLoggedPrayerDayKey != null) {
      map['last_logged_prayer_day_key'] =
          Variable<String>(lastLoggedPrayerDayKey);
    }
    map['is_guest'] = Variable<bool>(isGuest);
    if (!nullToAbsent || linkedAccountId != null) {
      map['linked_account_id'] = Variable<String>(linkedAccountId);
    }
    if (!nullToAbsent || guestMergedAt != null) {
      map['guest_merged_at'] = Variable<DateTime>(guestMergedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      id: Value(id),
      profileType: Value(profileType),
      asrSchool: Value(asrSchool),
      earnedEffortPoints: Value(earnedEffortPoints),
      spentEffortPoints: Value(spentEffortPoints),
      isExemptActive: Value(isExemptActive),
      exemptMutedAt: exemptMutedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(exemptMutedAt),
      exemptPauseUntil: exemptPauseUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(exemptPauseUntil),
      exemptRepromptAt: exemptRepromptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(exemptRepromptAt),
      lastLoggedPrayerDayKey: lastLoggedPrayerDayKey == null && nullToAbsent
          ? const Value.absent()
          : Value(lastLoggedPrayerDayKey),
      isGuest: Value(isGuest),
      linkedAccountId: linkedAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedAccountId),
      guestMergedAt: guestMergedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(guestMergedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfile(
      id: serializer.fromJson<String>(json['id']),
      profileType: serializer.fromJson<String>(json['profileType']),
      asrSchool: serializer.fromJson<int>(json['asrSchool']),
      earnedEffortPoints: serializer.fromJson<int>(json['earnedEffortPoints']),
      spentEffortPoints: serializer.fromJson<int>(json['spentEffortPoints']),
      isExemptActive: serializer.fromJson<bool>(json['isExemptActive']),
      exemptMutedAt: serializer.fromJson<DateTime?>(json['exemptMutedAt']),
      exemptPauseUntil:
          serializer.fromJson<DateTime?>(json['exemptPauseUntil']),
      exemptRepromptAt:
          serializer.fromJson<DateTime?>(json['exemptRepromptAt']),
      lastLoggedPrayerDayKey:
          serializer.fromJson<String?>(json['lastLoggedPrayerDayKey']),
      isGuest: serializer.fromJson<bool>(json['isGuest']),
      linkedAccountId: serializer.fromJson<String?>(json['linkedAccountId']),
      guestMergedAt: serializer.fromJson<DateTime?>(json['guestMergedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileType': serializer.toJson<String>(profileType),
      'asrSchool': serializer.toJson<int>(asrSchool),
      'earnedEffortPoints': serializer.toJson<int>(earnedEffortPoints),
      'spentEffortPoints': serializer.toJson<int>(spentEffortPoints),
      'isExemptActive': serializer.toJson<bool>(isExemptActive),
      'exemptMutedAt': serializer.toJson<DateTime?>(exemptMutedAt),
      'exemptPauseUntil': serializer.toJson<DateTime?>(exemptPauseUntil),
      'exemptRepromptAt': serializer.toJson<DateTime?>(exemptRepromptAt),
      'lastLoggedPrayerDayKey':
          serializer.toJson<String?>(lastLoggedPrayerDayKey),
      'isGuest': serializer.toJson<bool>(isGuest),
      'linkedAccountId': serializer.toJson<String?>(linkedAccountId),
      'guestMergedAt': serializer.toJson<DateTime?>(guestMergedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserProfile copyWith(
          {String? id,
          String? profileType,
          int? asrSchool,
          int? earnedEffortPoints,
          int? spentEffortPoints,
          bool? isExemptActive,
          Value<DateTime?> exemptMutedAt = const Value.absent(),
          Value<DateTime?> exemptPauseUntil = const Value.absent(),
          Value<DateTime?> exemptRepromptAt = const Value.absent(),
          Value<String?> lastLoggedPrayerDayKey = const Value.absent(),
          bool? isGuest,
          Value<String?> linkedAccountId = const Value.absent(),
          Value<DateTime?> guestMergedAt = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      UserProfile(
        id: id ?? this.id,
        profileType: profileType ?? this.profileType,
        asrSchool: asrSchool ?? this.asrSchool,
        earnedEffortPoints: earnedEffortPoints ?? this.earnedEffortPoints,
        spentEffortPoints: spentEffortPoints ?? this.spentEffortPoints,
        isExemptActive: isExemptActive ?? this.isExemptActive,
        exemptMutedAt:
            exemptMutedAt.present ? exemptMutedAt.value : this.exemptMutedAt,
        exemptPauseUntil: exemptPauseUntil.present
            ? exemptPauseUntil.value
            : this.exemptPauseUntil,
        exemptRepromptAt: exemptRepromptAt.present
            ? exemptRepromptAt.value
            : this.exemptRepromptAt,
        lastLoggedPrayerDayKey: lastLoggedPrayerDayKey.present
            ? lastLoggedPrayerDayKey.value
            : this.lastLoggedPrayerDayKey,
        isGuest: isGuest ?? this.isGuest,
        linkedAccountId: linkedAccountId.present
            ? linkedAccountId.value
            : this.linkedAccountId,
        guestMergedAt:
            guestMergedAt.present ? guestMergedAt.value : this.guestMergedAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  UserProfile copyWithCompanion(UserProfilesCompanion data) {
    return UserProfile(
      id: data.id.present ? data.id.value : this.id,
      profileType:
          data.profileType.present ? data.profileType.value : this.profileType,
      asrSchool: data.asrSchool.present ? data.asrSchool.value : this.asrSchool,
      earnedEffortPoints: data.earnedEffortPoints.present
          ? data.earnedEffortPoints.value
          : this.earnedEffortPoints,
      spentEffortPoints: data.spentEffortPoints.present
          ? data.spentEffortPoints.value
          : this.spentEffortPoints,
      isExemptActive: data.isExemptActive.present
          ? data.isExemptActive.value
          : this.isExemptActive,
      exemptMutedAt: data.exemptMutedAt.present
          ? data.exemptMutedAt.value
          : this.exemptMutedAt,
      exemptPauseUntil: data.exemptPauseUntil.present
          ? data.exemptPauseUntil.value
          : this.exemptPauseUntil,
      exemptRepromptAt: data.exemptRepromptAt.present
          ? data.exemptRepromptAt.value
          : this.exemptRepromptAt,
      lastLoggedPrayerDayKey: data.lastLoggedPrayerDayKey.present
          ? data.lastLoggedPrayerDayKey.value
          : this.lastLoggedPrayerDayKey,
      isGuest: data.isGuest.present ? data.isGuest.value : this.isGuest,
      linkedAccountId: data.linkedAccountId.present
          ? data.linkedAccountId.value
          : this.linkedAccountId,
      guestMergedAt: data.guestMergedAt.present
          ? data.guestMergedAt.value
          : this.guestMergedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfile(')
          ..write('id: $id, ')
          ..write('profileType: $profileType, ')
          ..write('asrSchool: $asrSchool, ')
          ..write('earnedEffortPoints: $earnedEffortPoints, ')
          ..write('spentEffortPoints: $spentEffortPoints, ')
          ..write('isExemptActive: $isExemptActive, ')
          ..write('exemptMutedAt: $exemptMutedAt, ')
          ..write('exemptPauseUntil: $exemptPauseUntil, ')
          ..write('exemptRepromptAt: $exemptRepromptAt, ')
          ..write('lastLoggedPrayerDayKey: $lastLoggedPrayerDayKey, ')
          ..write('isGuest: $isGuest, ')
          ..write('linkedAccountId: $linkedAccountId, ')
          ..write('guestMergedAt: $guestMergedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      profileType,
      asrSchool,
      earnedEffortPoints,
      spentEffortPoints,
      isExemptActive,
      exemptMutedAt,
      exemptPauseUntil,
      exemptRepromptAt,
      lastLoggedPrayerDayKey,
      isGuest,
      linkedAccountId,
      guestMergedAt,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfile &&
          other.id == this.id &&
          other.profileType == this.profileType &&
          other.asrSchool == this.asrSchool &&
          other.earnedEffortPoints == this.earnedEffortPoints &&
          other.spentEffortPoints == this.spentEffortPoints &&
          other.isExemptActive == this.isExemptActive &&
          other.exemptMutedAt == this.exemptMutedAt &&
          other.exemptPauseUntil == this.exemptPauseUntil &&
          other.exemptRepromptAt == this.exemptRepromptAt &&
          other.lastLoggedPrayerDayKey == this.lastLoggedPrayerDayKey &&
          other.isGuest == this.isGuest &&
          other.linkedAccountId == this.linkedAccountId &&
          other.guestMergedAt == this.guestMergedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UserProfilesCompanion extends UpdateCompanion<UserProfile> {
  final Value<String> id;
  final Value<String> profileType;
  final Value<int> asrSchool;
  final Value<int> earnedEffortPoints;
  final Value<int> spentEffortPoints;
  final Value<bool> isExemptActive;
  final Value<DateTime?> exemptMutedAt;
  final Value<DateTime?> exemptPauseUntil;
  final Value<DateTime?> exemptRepromptAt;
  final Value<String?> lastLoggedPrayerDayKey;
  final Value<bool> isGuest;
  final Value<String?> linkedAccountId;
  final Value<DateTime?> guestMergedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UserProfilesCompanion({
    this.id = const Value.absent(),
    this.profileType = const Value.absent(),
    this.asrSchool = const Value.absent(),
    this.earnedEffortPoints = const Value.absent(),
    this.spentEffortPoints = const Value.absent(),
    this.isExemptActive = const Value.absent(),
    this.exemptMutedAt = const Value.absent(),
    this.exemptPauseUntil = const Value.absent(),
    this.exemptRepromptAt = const Value.absent(),
    this.lastLoggedPrayerDayKey = const Value.absent(),
    this.isGuest = const Value.absent(),
    this.linkedAccountId = const Value.absent(),
    this.guestMergedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    this.id = const Value.absent(),
    this.profileType = const Value.absent(),
    this.asrSchool = const Value.absent(),
    this.earnedEffortPoints = const Value.absent(),
    this.spentEffortPoints = const Value.absent(),
    this.isExemptActive = const Value.absent(),
    this.exemptMutedAt = const Value.absent(),
    this.exemptPauseUntil = const Value.absent(),
    this.exemptRepromptAt = const Value.absent(),
    this.lastLoggedPrayerDayKey = const Value.absent(),
    this.isGuest = const Value.absent(),
    this.linkedAccountId = const Value.absent(),
    this.guestMergedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<UserProfile> custom({
    Expression<String>? id,
    Expression<String>? profileType,
    Expression<int>? asrSchool,
    Expression<int>? earnedEffortPoints,
    Expression<int>? spentEffortPoints,
    Expression<bool>? isExemptActive,
    Expression<DateTime>? exemptMutedAt,
    Expression<DateTime>? exemptPauseUntil,
    Expression<DateTime>? exemptRepromptAt,
    Expression<String>? lastLoggedPrayerDayKey,
    Expression<bool>? isGuest,
    Expression<String>? linkedAccountId,
    Expression<DateTime>? guestMergedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileType != null) 'profile_type': profileType,
      if (asrSchool != null) 'asr_school': asrSchool,
      if (earnedEffortPoints != null)
        'earned_effort_points': earnedEffortPoints,
      if (spentEffortPoints != null) 'spent_effort_points': spentEffortPoints,
      if (isExemptActive != null) 'is_exempt_active': isExemptActive,
      if (exemptMutedAt != null) 'exempt_muted_at': exemptMutedAt,
      if (exemptPauseUntil != null) 'exempt_pause_until': exemptPauseUntil,
      if (exemptRepromptAt != null) 'exempt_reprompt_at': exemptRepromptAt,
      if (lastLoggedPrayerDayKey != null)
        'last_logged_prayer_day_key': lastLoggedPrayerDayKey,
      if (isGuest != null) 'is_guest': isGuest,
      if (linkedAccountId != null) 'linked_account_id': linkedAccountId,
      if (guestMergedAt != null) 'guest_merged_at': guestMergedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserProfilesCompanion copyWith(
      {Value<String>? id,
      Value<String>? profileType,
      Value<int>? asrSchool,
      Value<int>? earnedEffortPoints,
      Value<int>? spentEffortPoints,
      Value<bool>? isExemptActive,
      Value<DateTime?>? exemptMutedAt,
      Value<DateTime?>? exemptPauseUntil,
      Value<DateTime?>? exemptRepromptAt,
      Value<String?>? lastLoggedPrayerDayKey,
      Value<bool>? isGuest,
      Value<String?>? linkedAccountId,
      Value<DateTime?>? guestMergedAt,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return UserProfilesCompanion(
      id: id ?? this.id,
      profileType: profileType ?? this.profileType,
      asrSchool: asrSchool ?? this.asrSchool,
      earnedEffortPoints: earnedEffortPoints ?? this.earnedEffortPoints,
      spentEffortPoints: spentEffortPoints ?? this.spentEffortPoints,
      isExemptActive: isExemptActive ?? this.isExemptActive,
      exemptMutedAt: exemptMutedAt ?? this.exemptMutedAt,
      exemptPauseUntil: exemptPauseUntil ?? this.exemptPauseUntil,
      exemptRepromptAt: exemptRepromptAt ?? this.exemptRepromptAt,
      lastLoggedPrayerDayKey:
          lastLoggedPrayerDayKey ?? this.lastLoggedPrayerDayKey,
      isGuest: isGuest ?? this.isGuest,
      linkedAccountId: linkedAccountId ?? this.linkedAccountId,
      guestMergedAt: guestMergedAt ?? this.guestMergedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileType.present) {
      map['profile_type'] = Variable<String>(profileType.value);
    }
    if (asrSchool.present) {
      map['asr_school'] = Variable<int>(asrSchool.value);
    }
    if (earnedEffortPoints.present) {
      map['earned_effort_points'] = Variable<int>(earnedEffortPoints.value);
    }
    if (spentEffortPoints.present) {
      map['spent_effort_points'] = Variable<int>(spentEffortPoints.value);
    }
    if (isExemptActive.present) {
      map['is_exempt_active'] = Variable<bool>(isExemptActive.value);
    }
    if (exemptMutedAt.present) {
      map['exempt_muted_at'] = Variable<DateTime>(exemptMutedAt.value);
    }
    if (exemptPauseUntil.present) {
      map['exempt_pause_until'] = Variable<DateTime>(exemptPauseUntil.value);
    }
    if (exemptRepromptAt.present) {
      map['exempt_reprompt_at'] = Variable<DateTime>(exemptRepromptAt.value);
    }
    if (lastLoggedPrayerDayKey.present) {
      map['last_logged_prayer_day_key'] =
          Variable<String>(lastLoggedPrayerDayKey.value);
    }
    if (isGuest.present) {
      map['is_guest'] = Variable<bool>(isGuest.value);
    }
    if (linkedAccountId.present) {
      map['linked_account_id'] = Variable<String>(linkedAccountId.value);
    }
    if (guestMergedAt.present) {
      map['guest_merged_at'] = Variable<DateTime>(guestMergedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('UserProfilesCompanion(')
          ..write('id: $id, ')
          ..write('profileType: $profileType, ')
          ..write('asrSchool: $asrSchool, ')
          ..write('earnedEffortPoints: $earnedEffortPoints, ')
          ..write('spentEffortPoints: $spentEffortPoints, ')
          ..write('isExemptActive: $isExemptActive, ')
          ..write('exemptMutedAt: $exemptMutedAt, ')
          ..write('exemptPauseUntil: $exemptPauseUntil, ')
          ..write('exemptRepromptAt: $exemptRepromptAt, ')
          ..write('lastLoggedPrayerDayKey: $lastLoggedPrayerDayKey, ')
          ..write('isGuest: $isGuest, ')
          ..write('linkedAccountId: $linkedAccountId, ')
          ..write('guestMergedAt: $guestMergedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrayerDayLogsTable extends PrayerDayLogs
    with TableInfo<$PrayerDayLogsTable, PrayerDayLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrayerDayLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _prayerDayKeyMeta =
      const VerificationMeta('prayerDayKey');
  @override
  late final GeneratedColumn<String> prayerDayKey = GeneratedColumn<String>(
      'prayer_day_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fajrStatusMeta =
      const VerificationMeta('fajrStatus');
  @override
  late final GeneratedColumn<String> fajrStatus = GeneratedColumn<String>(
      'fajr_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('missed'));
  static const VerificationMeta _dhuhrStatusMeta =
      const VerificationMeta('dhuhrStatus');
  @override
  late final GeneratedColumn<String> dhuhrStatus = GeneratedColumn<String>(
      'dhuhr_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('missed'));
  static const VerificationMeta _asrStatusMeta =
      const VerificationMeta('asrStatus');
  @override
  late final GeneratedColumn<String> asrStatus = GeneratedColumn<String>(
      'asr_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('missed'));
  static const VerificationMeta _maghribStatusMeta =
      const VerificationMeta('maghribStatus');
  @override
  late final GeneratedColumn<String> maghribStatus = GeneratedColumn<String>(
      'maghrib_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('missed'));
  static const VerificationMeta _ishaStatusMeta =
      const VerificationMeta('ishaStatus');
  @override
  late final GeneratedColumn<String> ishaStatus = GeneratedColumn<String>(
      'isha_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('missed'));
  static const VerificationMeta _witrLoggedMeta =
      const VerificationMeta('witrLogged');
  @override
  late final GeneratedColumn<bool> witrLogged = GeneratedColumn<bool>(
      'witr_logged', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("witr_logged" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _tahajjudLoggedMeta =
      const VerificationMeta('tahajjudLogged');
  @override
  late final GeneratedColumn<bool> tahajjudLogged = GeneratedColumn<bool>(
      'tahajjud_logged', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("tahajjud_logged" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _sunnahLoggedMeta =
      const VerificationMeta('sunnahLogged');
  @override
  late final GeneratedColumn<bool> sunnahLogged = GeneratedColumn<bool>(
      'sunnah_logged', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("sunnah_logged" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isExemptMeta =
      const VerificationMeta('isExempt');
  @override
  late final GeneratedColumn<bool> isExempt = GeneratedColumn<bool>(
      'is_exempt', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_exempt" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _totalPointsTenthsMeta =
      const VerificationMeta('totalPointsTenths');
  @override
  late final GeneratedColumn<int> totalPointsTenths = GeneratedColumn<int>(
      'total_points_tenths', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isCompletedDayMeta =
      const VerificationMeta('isCompletedDay');
  @override
  late final GeneratedColumn<bool> isCompletedDay = GeneratedColumn<bool>(
      'is_completed_day', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_completed_day" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _loggedAtMeta =
      const VerificationMeta('loggedAt');
  @override
  late final GeneratedColumn<DateTime> loggedAt = GeneratedColumn<DateTime>(
      'logged_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        prayerDayKey,
        fajrStatus,
        dhuhrStatus,
        asrStatus,
        maghribStatus,
        ishaStatus,
        witrLogged,
        tahajjudLogged,
        sunnahLogged,
        isExempt,
        totalPointsTenths,
        isCompletedDay,
        loggedAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prayer_day_logs';
  @override
  VerificationContext validateIntegrity(Insertable<PrayerDayLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('prayer_day_key')) {
      context.handle(
          _prayerDayKeyMeta,
          prayerDayKey.isAcceptableOrUnknown(
              data['prayer_day_key']!, _prayerDayKeyMeta));
    } else if (isInserting) {
      context.missing(_prayerDayKeyMeta);
    }
    if (data.containsKey('fajr_status')) {
      context.handle(
          _fajrStatusMeta,
          fajrStatus.isAcceptableOrUnknown(
              data['fajr_status']!, _fajrStatusMeta));
    }
    if (data.containsKey('dhuhr_status')) {
      context.handle(
          _dhuhrStatusMeta,
          dhuhrStatus.isAcceptableOrUnknown(
              data['dhuhr_status']!, _dhuhrStatusMeta));
    }
    if (data.containsKey('asr_status')) {
      context.handle(_asrStatusMeta,
          asrStatus.isAcceptableOrUnknown(data['asr_status']!, _asrStatusMeta));
    }
    if (data.containsKey('maghrib_status')) {
      context.handle(
          _maghribStatusMeta,
          maghribStatus.isAcceptableOrUnknown(
              data['maghrib_status']!, _maghribStatusMeta));
    }
    if (data.containsKey('isha_status')) {
      context.handle(
          _ishaStatusMeta,
          ishaStatus.isAcceptableOrUnknown(
              data['isha_status']!, _ishaStatusMeta));
    }
    if (data.containsKey('witr_logged')) {
      context.handle(
          _witrLoggedMeta,
          witrLogged.isAcceptableOrUnknown(
              data['witr_logged']!, _witrLoggedMeta));
    }
    if (data.containsKey('tahajjud_logged')) {
      context.handle(
          _tahajjudLoggedMeta,
          tahajjudLogged.isAcceptableOrUnknown(
              data['tahajjud_logged']!, _tahajjudLoggedMeta));
    }
    if (data.containsKey('sunnah_logged')) {
      context.handle(
          _sunnahLoggedMeta,
          sunnahLogged.isAcceptableOrUnknown(
              data['sunnah_logged']!, _sunnahLoggedMeta));
    }
    if (data.containsKey('is_exempt')) {
      context.handle(_isExemptMeta,
          isExempt.isAcceptableOrUnknown(data['is_exempt']!, _isExemptMeta));
    }
    if (data.containsKey('total_points_tenths')) {
      context.handle(
          _totalPointsTenthsMeta,
          totalPointsTenths.isAcceptableOrUnknown(
              data['total_points_tenths']!, _totalPointsTenthsMeta));
    }
    if (data.containsKey('is_completed_day')) {
      context.handle(
          _isCompletedDayMeta,
          isCompletedDay.isAcceptableOrUnknown(
              data['is_completed_day']!, _isCompletedDayMeta));
    }
    if (data.containsKey('logged_at')) {
      context.handle(_loggedAtMeta,
          loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {prayerDayKey};
  @override
  PrayerDayLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrayerDayLog(
      prayerDayKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}prayer_day_key'])!,
      fajrStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fajr_status'])!,
      dhuhrStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}dhuhr_status'])!,
      asrStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}asr_status'])!,
      maghribStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}maghrib_status'])!,
      ishaStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}isha_status'])!,
      witrLogged: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}witr_logged'])!,
      tahajjudLogged: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}tahajjud_logged'])!,
      sunnahLogged: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}sunnah_logged'])!,
      isExempt: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_exempt'])!,
      totalPointsTenths: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}total_points_tenths'])!,
      isCompletedDay: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_completed_day'])!,
      loggedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}logged_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $PrayerDayLogsTable createAlias(String alias) {
    return $PrayerDayLogsTable(attachedDatabase, alias);
  }
}

class PrayerDayLog extends DataClass implements Insertable<PrayerDayLog> {
  final String prayerDayKey;
  final String fajrStatus;
  final String dhuhrStatus;
  final String asrStatus;
  final String maghribStatus;
  final String ishaStatus;
  final bool witrLogged;
  final bool tahajjudLogged;
  final bool sunnahLogged;
  final bool isExempt;

  /// Total points for the day stored as integer tenths (`1.0 pt = 10`).
  final int totalPointsTenths;

  /// True when all 5 obligatory prayers are logged (not missed).
  final bool isCompletedDay;
  final DateTime loggedAt;
  final DateTime updatedAt;
  const PrayerDayLog(
      {required this.prayerDayKey,
      required this.fajrStatus,
      required this.dhuhrStatus,
      required this.asrStatus,
      required this.maghribStatus,
      required this.ishaStatus,
      required this.witrLogged,
      required this.tahajjudLogged,
      required this.sunnahLogged,
      required this.isExempt,
      required this.totalPointsTenths,
      required this.isCompletedDay,
      required this.loggedAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['prayer_day_key'] = Variable<String>(prayerDayKey);
    map['fajr_status'] = Variable<String>(fajrStatus);
    map['dhuhr_status'] = Variable<String>(dhuhrStatus);
    map['asr_status'] = Variable<String>(asrStatus);
    map['maghrib_status'] = Variable<String>(maghribStatus);
    map['isha_status'] = Variable<String>(ishaStatus);
    map['witr_logged'] = Variable<bool>(witrLogged);
    map['tahajjud_logged'] = Variable<bool>(tahajjudLogged);
    map['sunnah_logged'] = Variable<bool>(sunnahLogged);
    map['is_exempt'] = Variable<bool>(isExempt);
    map['total_points_tenths'] = Variable<int>(totalPointsTenths);
    map['is_completed_day'] = Variable<bool>(isCompletedDay);
    map['logged_at'] = Variable<DateTime>(loggedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PrayerDayLogsCompanion toCompanion(bool nullToAbsent) {
    return PrayerDayLogsCompanion(
      prayerDayKey: Value(prayerDayKey),
      fajrStatus: Value(fajrStatus),
      dhuhrStatus: Value(dhuhrStatus),
      asrStatus: Value(asrStatus),
      maghribStatus: Value(maghribStatus),
      ishaStatus: Value(ishaStatus),
      witrLogged: Value(witrLogged),
      tahajjudLogged: Value(tahajjudLogged),
      sunnahLogged: Value(sunnahLogged),
      isExempt: Value(isExempt),
      totalPointsTenths: Value(totalPointsTenths),
      isCompletedDay: Value(isCompletedDay),
      loggedAt: Value(loggedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PrayerDayLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrayerDayLog(
      prayerDayKey: serializer.fromJson<String>(json['prayerDayKey']),
      fajrStatus: serializer.fromJson<String>(json['fajrStatus']),
      dhuhrStatus: serializer.fromJson<String>(json['dhuhrStatus']),
      asrStatus: serializer.fromJson<String>(json['asrStatus']),
      maghribStatus: serializer.fromJson<String>(json['maghribStatus']),
      ishaStatus: serializer.fromJson<String>(json['ishaStatus']),
      witrLogged: serializer.fromJson<bool>(json['witrLogged']),
      tahajjudLogged: serializer.fromJson<bool>(json['tahajjudLogged']),
      sunnahLogged: serializer.fromJson<bool>(json['sunnahLogged']),
      isExempt: serializer.fromJson<bool>(json['isExempt']),
      totalPointsTenths: serializer.fromJson<int>(json['totalPointsTenths']),
      isCompletedDay: serializer.fromJson<bool>(json['isCompletedDay']),
      loggedAt: serializer.fromJson<DateTime>(json['loggedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'prayerDayKey': serializer.toJson<String>(prayerDayKey),
      'fajrStatus': serializer.toJson<String>(fajrStatus),
      'dhuhrStatus': serializer.toJson<String>(dhuhrStatus),
      'asrStatus': serializer.toJson<String>(asrStatus),
      'maghribStatus': serializer.toJson<String>(maghribStatus),
      'ishaStatus': serializer.toJson<String>(ishaStatus),
      'witrLogged': serializer.toJson<bool>(witrLogged),
      'tahajjudLogged': serializer.toJson<bool>(tahajjudLogged),
      'sunnahLogged': serializer.toJson<bool>(sunnahLogged),
      'isExempt': serializer.toJson<bool>(isExempt),
      'totalPointsTenths': serializer.toJson<int>(totalPointsTenths),
      'isCompletedDay': serializer.toJson<bool>(isCompletedDay),
      'loggedAt': serializer.toJson<DateTime>(loggedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PrayerDayLog copyWith(
          {String? prayerDayKey,
          String? fajrStatus,
          String? dhuhrStatus,
          String? asrStatus,
          String? maghribStatus,
          String? ishaStatus,
          bool? witrLogged,
          bool? tahajjudLogged,
          bool? sunnahLogged,
          bool? isExempt,
          int? totalPointsTenths,
          bool? isCompletedDay,
          DateTime? loggedAt,
          DateTime? updatedAt}) =>
      PrayerDayLog(
        prayerDayKey: prayerDayKey ?? this.prayerDayKey,
        fajrStatus: fajrStatus ?? this.fajrStatus,
        dhuhrStatus: dhuhrStatus ?? this.dhuhrStatus,
        asrStatus: asrStatus ?? this.asrStatus,
        maghribStatus: maghribStatus ?? this.maghribStatus,
        ishaStatus: ishaStatus ?? this.ishaStatus,
        witrLogged: witrLogged ?? this.witrLogged,
        tahajjudLogged: tahajjudLogged ?? this.tahajjudLogged,
        sunnahLogged: sunnahLogged ?? this.sunnahLogged,
        isExempt: isExempt ?? this.isExempt,
        totalPointsTenths: totalPointsTenths ?? this.totalPointsTenths,
        isCompletedDay: isCompletedDay ?? this.isCompletedDay,
        loggedAt: loggedAt ?? this.loggedAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  PrayerDayLog copyWithCompanion(PrayerDayLogsCompanion data) {
    return PrayerDayLog(
      prayerDayKey: data.prayerDayKey.present
          ? data.prayerDayKey.value
          : this.prayerDayKey,
      fajrStatus:
          data.fajrStatus.present ? data.fajrStatus.value : this.fajrStatus,
      dhuhrStatus:
          data.dhuhrStatus.present ? data.dhuhrStatus.value : this.dhuhrStatus,
      asrStatus: data.asrStatus.present ? data.asrStatus.value : this.asrStatus,
      maghribStatus: data.maghribStatus.present
          ? data.maghribStatus.value
          : this.maghribStatus,
      ishaStatus:
          data.ishaStatus.present ? data.ishaStatus.value : this.ishaStatus,
      witrLogged:
          data.witrLogged.present ? data.witrLogged.value : this.witrLogged,
      tahajjudLogged: data.tahajjudLogged.present
          ? data.tahajjudLogged.value
          : this.tahajjudLogged,
      sunnahLogged: data.sunnahLogged.present
          ? data.sunnahLogged.value
          : this.sunnahLogged,
      isExempt: data.isExempt.present ? data.isExempt.value : this.isExempt,
      totalPointsTenths: data.totalPointsTenths.present
          ? data.totalPointsTenths.value
          : this.totalPointsTenths,
      isCompletedDay: data.isCompletedDay.present
          ? data.isCompletedDay.value
          : this.isCompletedDay,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrayerDayLog(')
          ..write('prayerDayKey: $prayerDayKey, ')
          ..write('fajrStatus: $fajrStatus, ')
          ..write('dhuhrStatus: $dhuhrStatus, ')
          ..write('asrStatus: $asrStatus, ')
          ..write('maghribStatus: $maghribStatus, ')
          ..write('ishaStatus: $ishaStatus, ')
          ..write('witrLogged: $witrLogged, ')
          ..write('tahajjudLogged: $tahajjudLogged, ')
          ..write('sunnahLogged: $sunnahLogged, ')
          ..write('isExempt: $isExempt, ')
          ..write('totalPointsTenths: $totalPointsTenths, ')
          ..write('isCompletedDay: $isCompletedDay, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      prayerDayKey,
      fajrStatus,
      dhuhrStatus,
      asrStatus,
      maghribStatus,
      ishaStatus,
      witrLogged,
      tahajjudLogged,
      sunnahLogged,
      isExempt,
      totalPointsTenths,
      isCompletedDay,
      loggedAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrayerDayLog &&
          other.prayerDayKey == this.prayerDayKey &&
          other.fajrStatus == this.fajrStatus &&
          other.dhuhrStatus == this.dhuhrStatus &&
          other.asrStatus == this.asrStatus &&
          other.maghribStatus == this.maghribStatus &&
          other.ishaStatus == this.ishaStatus &&
          other.witrLogged == this.witrLogged &&
          other.tahajjudLogged == this.tahajjudLogged &&
          other.sunnahLogged == this.sunnahLogged &&
          other.isExempt == this.isExempt &&
          other.totalPointsTenths == this.totalPointsTenths &&
          other.isCompletedDay == this.isCompletedDay &&
          other.loggedAt == this.loggedAt &&
          other.updatedAt == this.updatedAt);
}

class PrayerDayLogsCompanion extends UpdateCompanion<PrayerDayLog> {
  final Value<String> prayerDayKey;
  final Value<String> fajrStatus;
  final Value<String> dhuhrStatus;
  final Value<String> asrStatus;
  final Value<String> maghribStatus;
  final Value<String> ishaStatus;
  final Value<bool> witrLogged;
  final Value<bool> tahajjudLogged;
  final Value<bool> sunnahLogged;
  final Value<bool> isExempt;
  final Value<int> totalPointsTenths;
  final Value<bool> isCompletedDay;
  final Value<DateTime> loggedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PrayerDayLogsCompanion({
    this.prayerDayKey = const Value.absent(),
    this.fajrStatus = const Value.absent(),
    this.dhuhrStatus = const Value.absent(),
    this.asrStatus = const Value.absent(),
    this.maghribStatus = const Value.absent(),
    this.ishaStatus = const Value.absent(),
    this.witrLogged = const Value.absent(),
    this.tahajjudLogged = const Value.absent(),
    this.sunnahLogged = const Value.absent(),
    this.isExempt = const Value.absent(),
    this.totalPointsTenths = const Value.absent(),
    this.isCompletedDay = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrayerDayLogsCompanion.insert({
    required String prayerDayKey,
    this.fajrStatus = const Value.absent(),
    this.dhuhrStatus = const Value.absent(),
    this.asrStatus = const Value.absent(),
    this.maghribStatus = const Value.absent(),
    this.ishaStatus = const Value.absent(),
    this.witrLogged = const Value.absent(),
    this.tahajjudLogged = const Value.absent(),
    this.sunnahLogged = const Value.absent(),
    this.isExempt = const Value.absent(),
    this.totalPointsTenths = const Value.absent(),
    this.isCompletedDay = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : prayerDayKey = Value(prayerDayKey);
  static Insertable<PrayerDayLog> custom({
    Expression<String>? prayerDayKey,
    Expression<String>? fajrStatus,
    Expression<String>? dhuhrStatus,
    Expression<String>? asrStatus,
    Expression<String>? maghribStatus,
    Expression<String>? ishaStatus,
    Expression<bool>? witrLogged,
    Expression<bool>? tahajjudLogged,
    Expression<bool>? sunnahLogged,
    Expression<bool>? isExempt,
    Expression<int>? totalPointsTenths,
    Expression<bool>? isCompletedDay,
    Expression<DateTime>? loggedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (prayerDayKey != null) 'prayer_day_key': prayerDayKey,
      if (fajrStatus != null) 'fajr_status': fajrStatus,
      if (dhuhrStatus != null) 'dhuhr_status': dhuhrStatus,
      if (asrStatus != null) 'asr_status': asrStatus,
      if (maghribStatus != null) 'maghrib_status': maghribStatus,
      if (ishaStatus != null) 'isha_status': ishaStatus,
      if (witrLogged != null) 'witr_logged': witrLogged,
      if (tahajjudLogged != null) 'tahajjud_logged': tahajjudLogged,
      if (sunnahLogged != null) 'sunnah_logged': sunnahLogged,
      if (isExempt != null) 'is_exempt': isExempt,
      if (totalPointsTenths != null) 'total_points_tenths': totalPointsTenths,
      if (isCompletedDay != null) 'is_completed_day': isCompletedDay,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrayerDayLogsCompanion copyWith(
      {Value<String>? prayerDayKey,
      Value<String>? fajrStatus,
      Value<String>? dhuhrStatus,
      Value<String>? asrStatus,
      Value<String>? maghribStatus,
      Value<String>? ishaStatus,
      Value<bool>? witrLogged,
      Value<bool>? tahajjudLogged,
      Value<bool>? sunnahLogged,
      Value<bool>? isExempt,
      Value<int>? totalPointsTenths,
      Value<bool>? isCompletedDay,
      Value<DateTime>? loggedAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return PrayerDayLogsCompanion(
      prayerDayKey: prayerDayKey ?? this.prayerDayKey,
      fajrStatus: fajrStatus ?? this.fajrStatus,
      dhuhrStatus: dhuhrStatus ?? this.dhuhrStatus,
      asrStatus: asrStatus ?? this.asrStatus,
      maghribStatus: maghribStatus ?? this.maghribStatus,
      ishaStatus: ishaStatus ?? this.ishaStatus,
      witrLogged: witrLogged ?? this.witrLogged,
      tahajjudLogged: tahajjudLogged ?? this.tahajjudLogged,
      sunnahLogged: sunnahLogged ?? this.sunnahLogged,
      isExempt: isExempt ?? this.isExempt,
      totalPointsTenths: totalPointsTenths ?? this.totalPointsTenths,
      isCompletedDay: isCompletedDay ?? this.isCompletedDay,
      loggedAt: loggedAt ?? this.loggedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (prayerDayKey.present) {
      map['prayer_day_key'] = Variable<String>(prayerDayKey.value);
    }
    if (fajrStatus.present) {
      map['fajr_status'] = Variable<String>(fajrStatus.value);
    }
    if (dhuhrStatus.present) {
      map['dhuhr_status'] = Variable<String>(dhuhrStatus.value);
    }
    if (asrStatus.present) {
      map['asr_status'] = Variable<String>(asrStatus.value);
    }
    if (maghribStatus.present) {
      map['maghrib_status'] = Variable<String>(maghribStatus.value);
    }
    if (ishaStatus.present) {
      map['isha_status'] = Variable<String>(ishaStatus.value);
    }
    if (witrLogged.present) {
      map['witr_logged'] = Variable<bool>(witrLogged.value);
    }
    if (tahajjudLogged.present) {
      map['tahajjud_logged'] = Variable<bool>(tahajjudLogged.value);
    }
    if (sunnahLogged.present) {
      map['sunnah_logged'] = Variable<bool>(sunnahLogged.value);
    }
    if (isExempt.present) {
      map['is_exempt'] = Variable<bool>(isExempt.value);
    }
    if (totalPointsTenths.present) {
      map['total_points_tenths'] = Variable<int>(totalPointsTenths.value);
    }
    if (isCompletedDay.present) {
      map['is_completed_day'] = Variable<bool>(isCompletedDay.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<DateTime>(loggedAt.value);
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
    return (StringBuffer('PrayerDayLogsCompanion(')
          ..write('prayerDayKey: $prayerDayKey, ')
          ..write('fajrStatus: $fajrStatus, ')
          ..write('dhuhrStatus: $dhuhrStatus, ')
          ..write('asrStatus: $asrStatus, ')
          ..write('maghribStatus: $maghribStatus, ')
          ..write('ishaStatus: $ishaStatus, ')
          ..write('witrLogged: $witrLogged, ')
          ..write('tahajjudLogged: $tahajjudLogged, ')
          ..write('sunnahLogged: $sunnahLogged, ')
          ..write('isExempt: $isExempt, ')
          ..write('totalPointsTenths: $totalPointsTenths, ')
          ..write('isCompletedDay: $isCompletedDay, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UnlockedSahabaCardsTable extends UnlockedSahabaCards
    with TableInfo<$UnlockedSahabaCardsTable, UnlockedSahabaCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnlockedSahabaCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
      'card_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _schemaVersionMeta =
      const VerificationMeta('schemaVersion');
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
      'schema_version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _effortPointsSpentMeta =
      const VerificationMeta('effortPointsSpent');
  @override
  late final GeneratedColumn<int> effortPointsSpent = GeneratedColumn<int>(
      'effort_points_spent', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _unlockedAtMeta =
      const VerificationMeta('unlockedAt');
  @override
  late final GeneratedColumn<DateTime> unlockedAt = GeneratedColumn<DateTime>(
      'unlocked_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [cardId, schemaVersion, effortPointsSpent, unlockedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'unlocked_sahaba_cards';
  @override
  VerificationContext validateIntegrity(Insertable<UnlockedSahabaCard> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('card_id')) {
      context.handle(_cardIdMeta,
          cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta));
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('schema_version')) {
      context.handle(
          _schemaVersionMeta,
          schemaVersion.isAcceptableOrUnknown(
              data['schema_version']!, _schemaVersionMeta));
    }
    if (data.containsKey('effort_points_spent')) {
      context.handle(
          _effortPointsSpentMeta,
          effortPointsSpent.isAcceptableOrUnknown(
              data['effort_points_spent']!, _effortPointsSpentMeta));
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
          _unlockedAtMeta,
          unlockedAt.isAcceptableOrUnknown(
              data['unlocked_at']!, _unlockedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cardId};
  @override
  UnlockedSahabaCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UnlockedSahabaCard(
      cardId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}card_id'])!,
      schemaVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}schema_version'])!,
      effortPointsSpent: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}effort_points_spent'])!,
      unlockedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}unlocked_at'])!,
    );
  }

  @override
  $UnlockedSahabaCardsTable createAlias(String alias) {
    return $UnlockedSahabaCardsTable(attachedDatabase, alias);
  }
}

class UnlockedSahabaCard extends DataClass
    implements Insertable<UnlockedSahabaCard> {
  final String cardId;
  final int schemaVersion;
  final int effortPointsSpent;
  final DateTime unlockedAt;
  const UnlockedSahabaCard(
      {required this.cardId,
      required this.schemaVersion,
      required this.effortPointsSpent,
      required this.unlockedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['card_id'] = Variable<String>(cardId);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['effort_points_spent'] = Variable<int>(effortPointsSpent);
    map['unlocked_at'] = Variable<DateTime>(unlockedAt);
    return map;
  }

  UnlockedSahabaCardsCompanion toCompanion(bool nullToAbsent) {
    return UnlockedSahabaCardsCompanion(
      cardId: Value(cardId),
      schemaVersion: Value(schemaVersion),
      effortPointsSpent: Value(effortPointsSpent),
      unlockedAt: Value(unlockedAt),
    );
  }

  factory UnlockedSahabaCard.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UnlockedSahabaCard(
      cardId: serializer.fromJson<String>(json['cardId']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      effortPointsSpent: serializer.fromJson<int>(json['effortPointsSpent']),
      unlockedAt: serializer.fromJson<DateTime>(json['unlockedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cardId': serializer.toJson<String>(cardId),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'effortPointsSpent': serializer.toJson<int>(effortPointsSpent),
      'unlockedAt': serializer.toJson<DateTime>(unlockedAt),
    };
  }

  UnlockedSahabaCard copyWith(
          {String? cardId,
          int? schemaVersion,
          int? effortPointsSpent,
          DateTime? unlockedAt}) =>
      UnlockedSahabaCard(
        cardId: cardId ?? this.cardId,
        schemaVersion: schemaVersion ?? this.schemaVersion,
        effortPointsSpent: effortPointsSpent ?? this.effortPointsSpent,
        unlockedAt: unlockedAt ?? this.unlockedAt,
      );
  UnlockedSahabaCard copyWithCompanion(UnlockedSahabaCardsCompanion data) {
    return UnlockedSahabaCard(
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      effortPointsSpent: data.effortPointsSpent.present
          ? data.effortPointsSpent.value
          : this.effortPointsSpent,
      unlockedAt:
          data.unlockedAt.present ? data.unlockedAt.value : this.unlockedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UnlockedSahabaCard(')
          ..write('cardId: $cardId, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('effortPointsSpent: $effortPointsSpent, ')
          ..write('unlockedAt: $unlockedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(cardId, schemaVersion, effortPointsSpent, unlockedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnlockedSahabaCard &&
          other.cardId == this.cardId &&
          other.schemaVersion == this.schemaVersion &&
          other.effortPointsSpent == this.effortPointsSpent &&
          other.unlockedAt == this.unlockedAt);
}

class UnlockedSahabaCardsCompanion extends UpdateCompanion<UnlockedSahabaCard> {
  final Value<String> cardId;
  final Value<int> schemaVersion;
  final Value<int> effortPointsSpent;
  final Value<DateTime> unlockedAt;
  final Value<int> rowid;
  const UnlockedSahabaCardsCompanion({
    this.cardId = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.effortPointsSpent = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UnlockedSahabaCardsCompanion.insert({
    required String cardId,
    this.schemaVersion = const Value.absent(),
    this.effortPointsSpent = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : cardId = Value(cardId);
  static Insertable<UnlockedSahabaCard> custom({
    Expression<String>? cardId,
    Expression<int>? schemaVersion,
    Expression<int>? effortPointsSpent,
    Expression<DateTime>? unlockedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cardId != null) 'card_id': cardId,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (effortPointsSpent != null) 'effort_points_spent': effortPointsSpent,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UnlockedSahabaCardsCompanion copyWith(
      {Value<String>? cardId,
      Value<int>? schemaVersion,
      Value<int>? effortPointsSpent,
      Value<DateTime>? unlockedAt,
      Value<int>? rowid}) {
    return UnlockedSahabaCardsCompanion(
      cardId: cardId ?? this.cardId,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      effortPointsSpent: effortPointsSpent ?? this.effortPointsSpent,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (effortPointsSpent.present) {
      map['effort_points_spent'] = Variable<int>(effortPointsSpent.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnlockedSahabaCardsCompanion(')
          ..write('cardId: $cardId, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('effortPointsSpent: $effortPointsSpent, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EarnedMedalsTable extends EarnedMedals
    with TableInfo<$EarnedMedalsTable, EarnedMedal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EarnedMedalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _medalIdMeta =
      const VerificationMeta('medalId');
  @override
  late final GeneratedColumn<String> medalId = GeneratedColumn<String>(
      'medal_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _schemaVersionMeta =
      const VerificationMeta('schemaVersion');
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
      'schema_version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _earnedAtMeta =
      const VerificationMeta('earnedAt');
  @override
  late final GeneratedColumn<DateTime> earnedAt = GeneratedColumn<DateTime>(
      'earned_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [medalId, schemaVersion, category, earnedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'earned_medals';
  @override
  VerificationContext validateIntegrity(Insertable<EarnedMedal> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('medal_id')) {
      context.handle(_medalIdMeta,
          medalId.isAcceptableOrUnknown(data['medal_id']!, _medalIdMeta));
    } else if (isInserting) {
      context.missing(_medalIdMeta);
    }
    if (data.containsKey('schema_version')) {
      context.handle(
          _schemaVersionMeta,
          schemaVersion.isAcceptableOrUnknown(
              data['schema_version']!, _schemaVersionMeta));
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('earned_at')) {
      context.handle(_earnedAtMeta,
          earnedAt.isAcceptableOrUnknown(data['earned_at']!, _earnedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {medalId};
  @override
  EarnedMedal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EarnedMedal(
      medalId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}medal_id'])!,
      schemaVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}schema_version'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      earnedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}earned_at'])!,
    );
  }

  @override
  $EarnedMedalsTable createAlias(String alias) {
    return $EarnedMedalsTable(attachedDatabase, alias);
  }
}

class EarnedMedal extends DataClass implements Insertable<EarnedMedal> {
  final String medalId;
  final int schemaVersion;
  final String category;
  final DateTime earnedAt;
  const EarnedMedal(
      {required this.medalId,
      required this.schemaVersion,
      required this.category,
      required this.earnedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['medal_id'] = Variable<String>(medalId);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['category'] = Variable<String>(category);
    map['earned_at'] = Variable<DateTime>(earnedAt);
    return map;
  }

  EarnedMedalsCompanion toCompanion(bool nullToAbsent) {
    return EarnedMedalsCompanion(
      medalId: Value(medalId),
      schemaVersion: Value(schemaVersion),
      category: Value(category),
      earnedAt: Value(earnedAt),
    );
  }

  factory EarnedMedal.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EarnedMedal(
      medalId: serializer.fromJson<String>(json['medalId']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      category: serializer.fromJson<String>(json['category']),
      earnedAt: serializer.fromJson<DateTime>(json['earnedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'medalId': serializer.toJson<String>(medalId),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'category': serializer.toJson<String>(category),
      'earnedAt': serializer.toJson<DateTime>(earnedAt),
    };
  }

  EarnedMedal copyWith(
          {String? medalId,
          int? schemaVersion,
          String? category,
          DateTime? earnedAt}) =>
      EarnedMedal(
        medalId: medalId ?? this.medalId,
        schemaVersion: schemaVersion ?? this.schemaVersion,
        category: category ?? this.category,
        earnedAt: earnedAt ?? this.earnedAt,
      );
  EarnedMedal copyWithCompanion(EarnedMedalsCompanion data) {
    return EarnedMedal(
      medalId: data.medalId.present ? data.medalId.value : this.medalId,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      category: data.category.present ? data.category.value : this.category,
      earnedAt: data.earnedAt.present ? data.earnedAt.value : this.earnedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EarnedMedal(')
          ..write('medalId: $medalId, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('category: $category, ')
          ..write('earnedAt: $earnedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(medalId, schemaVersion, category, earnedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EarnedMedal &&
          other.medalId == this.medalId &&
          other.schemaVersion == this.schemaVersion &&
          other.category == this.category &&
          other.earnedAt == this.earnedAt);
}

class EarnedMedalsCompanion extends UpdateCompanion<EarnedMedal> {
  final Value<String> medalId;
  final Value<int> schemaVersion;
  final Value<String> category;
  final Value<DateTime> earnedAt;
  final Value<int> rowid;
  const EarnedMedalsCompanion({
    this.medalId = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.category = const Value.absent(),
    this.earnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EarnedMedalsCompanion.insert({
    required String medalId,
    this.schemaVersion = const Value.absent(),
    required String category,
    this.earnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : medalId = Value(medalId),
        category = Value(category);
  static Insertable<EarnedMedal> custom({
    Expression<String>? medalId,
    Expression<int>? schemaVersion,
    Expression<String>? category,
    Expression<DateTime>? earnedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (medalId != null) 'medal_id': medalId,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (category != null) 'category': category,
      if (earnedAt != null) 'earned_at': earnedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EarnedMedalsCompanion copyWith(
      {Value<String>? medalId,
      Value<int>? schemaVersion,
      Value<String>? category,
      Value<DateTime>? earnedAt,
      Value<int>? rowid}) {
    return EarnedMedalsCompanion(
      medalId: medalId ?? this.medalId,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      category: category ?? this.category,
      earnedAt: earnedAt ?? this.earnedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (medalId.present) {
      map['medal_id'] = Variable<String>(medalId.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (earnedAt.present) {
      map['earned_at'] = Variable<DateTime>(earnedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EarnedMedalsCompanion(')
          ..write('medalId: $medalId, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('category: $category, ')
          ..write('earnedAt: $earnedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedPrayerTimesTable extends CachedPrayerTimes
    with TableInfo<$CachedPrayerTimesTable, CachedPrayerTime> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedPrayerTimesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _prayerDayKeyMeta =
      const VerificationMeta('prayerDayKey');
  @override
  late final GeneratedColumn<String> prayerDayKey = GeneratedColumn<String>(
      'prayer_day_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _asrSchoolMeta =
      const VerificationMeta('asrSchool');
  @override
  late final GeneratedColumn<int> asrSchool = GeneratedColumn<int>(
      'asr_school', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _latitudeMeta =
      const VerificationMeta('latitude');
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
      'latitude', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _longitudeMeta =
      const VerificationMeta('longitude');
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
      'longitude', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _fajrTimeMeta =
      const VerificationMeta('fajrTime');
  @override
  late final GeneratedColumn<DateTime> fajrTime = GeneratedColumn<DateTime>(
      'fajr_time', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _dhuhrTimeMeta =
      const VerificationMeta('dhuhrTime');
  @override
  late final GeneratedColumn<DateTime> dhuhrTime = GeneratedColumn<DateTime>(
      'dhuhr_time', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _asrTimeMeta =
      const VerificationMeta('asrTime');
  @override
  late final GeneratedColumn<DateTime> asrTime = GeneratedColumn<DateTime>(
      'asr_time', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _maghribTimeMeta =
      const VerificationMeta('maghribTime');
  @override
  late final GeneratedColumn<DateTime> maghribTime = GeneratedColumn<DateTime>(
      'maghrib_time', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _ishaTimeMeta =
      const VerificationMeta('ishaTime');
  @override
  late final GeneratedColumn<DateTime> ishaTime = GeneratedColumn<DateTime>(
      'isha_time', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _fetchedAtMeta =
      const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
      'fetched_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        prayerDayKey,
        asrSchool,
        latitude,
        longitude,
        fajrTime,
        dhuhrTime,
        asrTime,
        maghribTime,
        ishaTime,
        fetchedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_prayer_times';
  @override
  VerificationContext validateIntegrity(Insertable<CachedPrayerTime> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('prayer_day_key')) {
      context.handle(
          _prayerDayKeyMeta,
          prayerDayKey.isAcceptableOrUnknown(
              data['prayer_day_key']!, _prayerDayKeyMeta));
    } else if (isInserting) {
      context.missing(_prayerDayKeyMeta);
    }
    if (data.containsKey('asr_school')) {
      context.handle(_asrSchoolMeta,
          asrSchool.isAcceptableOrUnknown(data['asr_school']!, _asrSchoolMeta));
    }
    if (data.containsKey('latitude')) {
      context.handle(_latitudeMeta,
          latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta));
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(_longitudeMeta,
          longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta));
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('fajr_time')) {
      context.handle(_fajrTimeMeta,
          fajrTime.isAcceptableOrUnknown(data['fajr_time']!, _fajrTimeMeta));
    } else if (isInserting) {
      context.missing(_fajrTimeMeta);
    }
    if (data.containsKey('dhuhr_time')) {
      context.handle(_dhuhrTimeMeta,
          dhuhrTime.isAcceptableOrUnknown(data['dhuhr_time']!, _dhuhrTimeMeta));
    } else if (isInserting) {
      context.missing(_dhuhrTimeMeta);
    }
    if (data.containsKey('asr_time')) {
      context.handle(_asrTimeMeta,
          asrTime.isAcceptableOrUnknown(data['asr_time']!, _asrTimeMeta));
    } else if (isInserting) {
      context.missing(_asrTimeMeta);
    }
    if (data.containsKey('maghrib_time')) {
      context.handle(
          _maghribTimeMeta,
          maghribTime.isAcceptableOrUnknown(
              data['maghrib_time']!, _maghribTimeMeta));
    } else if (isInserting) {
      context.missing(_maghribTimeMeta);
    }
    if (data.containsKey('isha_time')) {
      context.handle(_ishaTimeMeta,
          ishaTime.isAcceptableOrUnknown(data['isha_time']!, _ishaTimeMeta));
    } else if (isInserting) {
      context.missing(_ishaTimeMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta,
          fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {prayerDayKey};
  @override
  CachedPrayerTime map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedPrayerTime(
      prayerDayKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}prayer_day_key'])!,
      asrSchool: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}asr_school'])!,
      latitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}latitude'])!,
      longitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}longitude'])!,
      fajrTime: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}fajr_time'])!,
      dhuhrTime: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}dhuhr_time'])!,
      asrTime: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}asr_time'])!,
      maghribTime: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}maghrib_time'])!,
      ishaTime: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}isha_time'])!,
      fetchedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $CachedPrayerTimesTable createAlias(String alias) {
    return $CachedPrayerTimesTable(attachedDatabase, alias);
  }
}

class CachedPrayerTime extends DataClass
    implements Insertable<CachedPrayerTime> {
  final String prayerDayKey;
  final int asrSchool;
  final double latitude;
  final double longitude;
  final DateTime fajrTime;
  final DateTime dhuhrTime;
  final DateTime asrTime;
  final DateTime maghribTime;
  final DateTime ishaTime;
  final DateTime fetchedAt;
  const CachedPrayerTime(
      {required this.prayerDayKey,
      required this.asrSchool,
      required this.latitude,
      required this.longitude,
      required this.fajrTime,
      required this.dhuhrTime,
      required this.asrTime,
      required this.maghribTime,
      required this.ishaTime,
      required this.fetchedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['prayer_day_key'] = Variable<String>(prayerDayKey);
    map['asr_school'] = Variable<int>(asrSchool);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['fajr_time'] = Variable<DateTime>(fajrTime);
    map['dhuhr_time'] = Variable<DateTime>(dhuhrTime);
    map['asr_time'] = Variable<DateTime>(asrTime);
    map['maghrib_time'] = Variable<DateTime>(maghribTime);
    map['isha_time'] = Variable<DateTime>(ishaTime);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  CachedPrayerTimesCompanion toCompanion(bool nullToAbsent) {
    return CachedPrayerTimesCompanion(
      prayerDayKey: Value(prayerDayKey),
      asrSchool: Value(asrSchool),
      latitude: Value(latitude),
      longitude: Value(longitude),
      fajrTime: Value(fajrTime),
      dhuhrTime: Value(dhuhrTime),
      asrTime: Value(asrTime),
      maghribTime: Value(maghribTime),
      ishaTime: Value(ishaTime),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CachedPrayerTime.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedPrayerTime(
      prayerDayKey: serializer.fromJson<String>(json['prayerDayKey']),
      asrSchool: serializer.fromJson<int>(json['asrSchool']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      fajrTime: serializer.fromJson<DateTime>(json['fajrTime']),
      dhuhrTime: serializer.fromJson<DateTime>(json['dhuhrTime']),
      asrTime: serializer.fromJson<DateTime>(json['asrTime']),
      maghribTime: serializer.fromJson<DateTime>(json['maghribTime']),
      ishaTime: serializer.fromJson<DateTime>(json['ishaTime']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'prayerDayKey': serializer.toJson<String>(prayerDayKey),
      'asrSchool': serializer.toJson<int>(asrSchool),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'fajrTime': serializer.toJson<DateTime>(fajrTime),
      'dhuhrTime': serializer.toJson<DateTime>(dhuhrTime),
      'asrTime': serializer.toJson<DateTime>(asrTime),
      'maghribTime': serializer.toJson<DateTime>(maghribTime),
      'ishaTime': serializer.toJson<DateTime>(ishaTime),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  CachedPrayerTime copyWith(
          {String? prayerDayKey,
          int? asrSchool,
          double? latitude,
          double? longitude,
          DateTime? fajrTime,
          DateTime? dhuhrTime,
          DateTime? asrTime,
          DateTime? maghribTime,
          DateTime? ishaTime,
          DateTime? fetchedAt}) =>
      CachedPrayerTime(
        prayerDayKey: prayerDayKey ?? this.prayerDayKey,
        asrSchool: asrSchool ?? this.asrSchool,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        fajrTime: fajrTime ?? this.fajrTime,
        dhuhrTime: dhuhrTime ?? this.dhuhrTime,
        asrTime: asrTime ?? this.asrTime,
        maghribTime: maghribTime ?? this.maghribTime,
        ishaTime: ishaTime ?? this.ishaTime,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );
  CachedPrayerTime copyWithCompanion(CachedPrayerTimesCompanion data) {
    return CachedPrayerTime(
      prayerDayKey: data.prayerDayKey.present
          ? data.prayerDayKey.value
          : this.prayerDayKey,
      asrSchool: data.asrSchool.present ? data.asrSchool.value : this.asrSchool,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      fajrTime: data.fajrTime.present ? data.fajrTime.value : this.fajrTime,
      dhuhrTime: data.dhuhrTime.present ? data.dhuhrTime.value : this.dhuhrTime,
      asrTime: data.asrTime.present ? data.asrTime.value : this.asrTime,
      maghribTime:
          data.maghribTime.present ? data.maghribTime.value : this.maghribTime,
      ishaTime: data.ishaTime.present ? data.ishaTime.value : this.ishaTime,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedPrayerTime(')
          ..write('prayerDayKey: $prayerDayKey, ')
          ..write('asrSchool: $asrSchool, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('fajrTime: $fajrTime, ')
          ..write('dhuhrTime: $dhuhrTime, ')
          ..write('asrTime: $asrTime, ')
          ..write('maghribTime: $maghribTime, ')
          ..write('ishaTime: $ishaTime, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(prayerDayKey, asrSchool, latitude, longitude,
      fajrTime, dhuhrTime, asrTime, maghribTime, ishaTime, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedPrayerTime &&
          other.prayerDayKey == this.prayerDayKey &&
          other.asrSchool == this.asrSchool &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.fajrTime == this.fajrTime &&
          other.dhuhrTime == this.dhuhrTime &&
          other.asrTime == this.asrTime &&
          other.maghribTime == this.maghribTime &&
          other.ishaTime == this.ishaTime &&
          other.fetchedAt == this.fetchedAt);
}

class CachedPrayerTimesCompanion extends UpdateCompanion<CachedPrayerTime> {
  final Value<String> prayerDayKey;
  final Value<int> asrSchool;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<DateTime> fajrTime;
  final Value<DateTime> dhuhrTime;
  final Value<DateTime> asrTime;
  final Value<DateTime> maghribTime;
  final Value<DateTime> ishaTime;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CachedPrayerTimesCompanion({
    this.prayerDayKey = const Value.absent(),
    this.asrSchool = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.fajrTime = const Value.absent(),
    this.dhuhrTime = const Value.absent(),
    this.asrTime = const Value.absent(),
    this.maghribTime = const Value.absent(),
    this.ishaTime = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedPrayerTimesCompanion.insert({
    required String prayerDayKey,
    this.asrSchool = const Value.absent(),
    required double latitude,
    required double longitude,
    required DateTime fajrTime,
    required DateTime dhuhrTime,
    required DateTime asrTime,
    required DateTime maghribTime,
    required DateTime ishaTime,
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : prayerDayKey = Value(prayerDayKey),
        latitude = Value(latitude),
        longitude = Value(longitude),
        fajrTime = Value(fajrTime),
        dhuhrTime = Value(dhuhrTime),
        asrTime = Value(asrTime),
        maghribTime = Value(maghribTime),
        ishaTime = Value(ishaTime);
  static Insertable<CachedPrayerTime> custom({
    Expression<String>? prayerDayKey,
    Expression<int>? asrSchool,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<DateTime>? fajrTime,
    Expression<DateTime>? dhuhrTime,
    Expression<DateTime>? asrTime,
    Expression<DateTime>? maghribTime,
    Expression<DateTime>? ishaTime,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (prayerDayKey != null) 'prayer_day_key': prayerDayKey,
      if (asrSchool != null) 'asr_school': asrSchool,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (fajrTime != null) 'fajr_time': fajrTime,
      if (dhuhrTime != null) 'dhuhr_time': dhuhrTime,
      if (asrTime != null) 'asr_time': asrTime,
      if (maghribTime != null) 'maghrib_time': maghribTime,
      if (ishaTime != null) 'isha_time': ishaTime,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedPrayerTimesCompanion copyWith(
      {Value<String>? prayerDayKey,
      Value<int>? asrSchool,
      Value<double>? latitude,
      Value<double>? longitude,
      Value<DateTime>? fajrTime,
      Value<DateTime>? dhuhrTime,
      Value<DateTime>? asrTime,
      Value<DateTime>? maghribTime,
      Value<DateTime>? ishaTime,
      Value<DateTime>? fetchedAt,
      Value<int>? rowid}) {
    return CachedPrayerTimesCompanion(
      prayerDayKey: prayerDayKey ?? this.prayerDayKey,
      asrSchool: asrSchool ?? this.asrSchool,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      fajrTime: fajrTime ?? this.fajrTime,
      dhuhrTime: dhuhrTime ?? this.dhuhrTime,
      asrTime: asrTime ?? this.asrTime,
      maghribTime: maghribTime ?? this.maghribTime,
      ishaTime: ishaTime ?? this.ishaTime,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (prayerDayKey.present) {
      map['prayer_day_key'] = Variable<String>(prayerDayKey.value);
    }
    if (asrSchool.present) {
      map['asr_school'] = Variable<int>(asrSchool.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (fajrTime.present) {
      map['fajr_time'] = Variable<DateTime>(fajrTime.value);
    }
    if (dhuhrTime.present) {
      map['dhuhr_time'] = Variable<DateTime>(dhuhrTime.value);
    }
    if (asrTime.present) {
      map['asr_time'] = Variable<DateTime>(asrTime.value);
    }
    if (maghribTime.present) {
      map['maghrib_time'] = Variable<DateTime>(maghribTime.value);
    }
    if (ishaTime.present) {
      map['isha_time'] = Variable<DateTime>(ishaTime.value);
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
    return (StringBuffer('CachedPrayerTimesCompanion(')
          ..write('prayerDayKey: $prayerDayKey, ')
          ..write('asrSchool: $asrSchool, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('fajrTime: $fajrTime, ')
          ..write('dhuhrTime: $dhuhrTime, ')
          ..write('asrTime: $asrTime, ')
          ..write('maghribTime: $maghribTime, ')
          ..write('ishaTime: $ishaTime, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserProfilesTable userProfiles = $UserProfilesTable(this);
  late final $PrayerDayLogsTable prayerDayLogs = $PrayerDayLogsTable(this);
  late final $UnlockedSahabaCardsTable unlockedSahabaCards =
      $UnlockedSahabaCardsTable(this);
  late final $EarnedMedalsTable earnedMedals = $EarnedMedalsTable(this);
  late final $CachedPrayerTimesTable cachedPrayerTimes =
      $CachedPrayerTimesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        userProfiles,
        prayerDayLogs,
        unlockedSahabaCards,
        earnedMedals,
        cachedPrayerTimes
      ];
}

typedef $$UserProfilesTableCreateCompanionBuilder = UserProfilesCompanion
    Function({
  Value<String> id,
  Value<String> profileType,
  Value<int> asrSchool,
  Value<int> earnedEffortPoints,
  Value<int> spentEffortPoints,
  Value<bool> isExemptActive,
  Value<DateTime?> exemptMutedAt,
  Value<DateTime?> exemptPauseUntil,
  Value<DateTime?> exemptRepromptAt,
  Value<String?> lastLoggedPrayerDayKey,
  Value<bool> isGuest,
  Value<String?> linkedAccountId,
  Value<DateTime?> guestMergedAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$UserProfilesTableUpdateCompanionBuilder = UserProfilesCompanion
    Function({
  Value<String> id,
  Value<String> profileType,
  Value<int> asrSchool,
  Value<int> earnedEffortPoints,
  Value<int> spentEffortPoints,
  Value<bool> isExemptActive,
  Value<DateTime?> exemptMutedAt,
  Value<DateTime?> exemptPauseUntil,
  Value<DateTime?> exemptRepromptAt,
  Value<String?> lastLoggedPrayerDayKey,
  Value<bool> isGuest,
  Value<String?> linkedAccountId,
  Value<DateTime?> guestMergedAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$UserProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get profileType => $composableBuilder(
      column: $table.profileType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get asrSchool => $composableBuilder(
      column: $table.asrSchool, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get earnedEffortPoints => $composableBuilder(
      column: $table.earnedEffortPoints,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get spentEffortPoints => $composableBuilder(
      column: $table.spentEffortPoints,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isExemptActive => $composableBuilder(
      column: $table.isExemptActive,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get exemptMutedAt => $composableBuilder(
      column: $table.exemptMutedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get exemptPauseUntil => $composableBuilder(
      column: $table.exemptPauseUntil,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get exemptRepromptAt => $composableBuilder(
      column: $table.exemptRepromptAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastLoggedPrayerDayKey => $composableBuilder(
      column: $table.lastLoggedPrayerDayKey,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isGuest => $composableBuilder(
      column: $table.isGuest, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get linkedAccountId => $composableBuilder(
      column: $table.linkedAccountId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get guestMergedAt => $composableBuilder(
      column: $table.guestMergedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$UserProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get profileType => $composableBuilder(
      column: $table.profileType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get asrSchool => $composableBuilder(
      column: $table.asrSchool, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get earnedEffortPoints => $composableBuilder(
      column: $table.earnedEffortPoints,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get spentEffortPoints => $composableBuilder(
      column: $table.spentEffortPoints,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isExemptActive => $composableBuilder(
      column: $table.isExemptActive,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get exemptMutedAt => $composableBuilder(
      column: $table.exemptMutedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get exemptPauseUntil => $composableBuilder(
      column: $table.exemptPauseUntil,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get exemptRepromptAt => $composableBuilder(
      column: $table.exemptRepromptAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastLoggedPrayerDayKey => $composableBuilder(
      column: $table.lastLoggedPrayerDayKey,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isGuest => $composableBuilder(
      column: $table.isGuest, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get linkedAccountId => $composableBuilder(
      column: $table.linkedAccountId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get guestMergedAt => $composableBuilder(
      column: $table.guestMergedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$UserProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get profileType => $composableBuilder(
      column: $table.profileType, builder: (column) => column);

  GeneratedColumn<int> get asrSchool =>
      $composableBuilder(column: $table.asrSchool, builder: (column) => column);

  GeneratedColumn<int> get earnedEffortPoints => $composableBuilder(
      column: $table.earnedEffortPoints, builder: (column) => column);

  GeneratedColumn<int> get spentEffortPoints => $composableBuilder(
      column: $table.spentEffortPoints, builder: (column) => column);

  GeneratedColumn<bool> get isExemptActive => $composableBuilder(
      column: $table.isExemptActive, builder: (column) => column);

  GeneratedColumn<DateTime> get exemptMutedAt => $composableBuilder(
      column: $table.exemptMutedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get exemptPauseUntil => $composableBuilder(
      column: $table.exemptPauseUntil, builder: (column) => column);

  GeneratedColumn<DateTime> get exemptRepromptAt => $composableBuilder(
      column: $table.exemptRepromptAt, builder: (column) => column);

  GeneratedColumn<String> get lastLoggedPrayerDayKey => $composableBuilder(
      column: $table.lastLoggedPrayerDayKey, builder: (column) => column);

  GeneratedColumn<bool> get isGuest =>
      $composableBuilder(column: $table.isGuest, builder: (column) => column);

  GeneratedColumn<String> get linkedAccountId => $composableBuilder(
      column: $table.linkedAccountId, builder: (column) => column);

  GeneratedColumn<DateTime> get guestMergedAt => $composableBuilder(
      column: $table.guestMergedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserProfilesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UserProfilesTable,
    UserProfile,
    $$UserProfilesTableFilterComposer,
    $$UserProfilesTableOrderingComposer,
    $$UserProfilesTableAnnotationComposer,
    $$UserProfilesTableCreateCompanionBuilder,
    $$UserProfilesTableUpdateCompanionBuilder,
    (
      UserProfile,
      BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfile>
    ),
    UserProfile,
    PrefetchHooks Function()> {
  $$UserProfilesTableTableManager(_$AppDatabase db, $UserProfilesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> profileType = const Value.absent(),
            Value<int> asrSchool = const Value.absent(),
            Value<int> earnedEffortPoints = const Value.absent(),
            Value<int> spentEffortPoints = const Value.absent(),
            Value<bool> isExemptActive = const Value.absent(),
            Value<DateTime?> exemptMutedAt = const Value.absent(),
            Value<DateTime?> exemptPauseUntil = const Value.absent(),
            Value<DateTime?> exemptRepromptAt = const Value.absent(),
            Value<String?> lastLoggedPrayerDayKey = const Value.absent(),
            Value<bool> isGuest = const Value.absent(),
            Value<String?> linkedAccountId = const Value.absent(),
            Value<DateTime?> guestMergedAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserProfilesCompanion(
            id: id,
            profileType: profileType,
            asrSchool: asrSchool,
            earnedEffortPoints: earnedEffortPoints,
            spentEffortPoints: spentEffortPoints,
            isExemptActive: isExemptActive,
            exemptMutedAt: exemptMutedAt,
            exemptPauseUntil: exemptPauseUntil,
            exemptRepromptAt: exemptRepromptAt,
            lastLoggedPrayerDayKey: lastLoggedPrayerDayKey,
            isGuest: isGuest,
            linkedAccountId: linkedAccountId,
            guestMergedAt: guestMergedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> profileType = const Value.absent(),
            Value<int> asrSchool = const Value.absent(),
            Value<int> earnedEffortPoints = const Value.absent(),
            Value<int> spentEffortPoints = const Value.absent(),
            Value<bool> isExemptActive = const Value.absent(),
            Value<DateTime?> exemptMutedAt = const Value.absent(),
            Value<DateTime?> exemptPauseUntil = const Value.absent(),
            Value<DateTime?> exemptRepromptAt = const Value.absent(),
            Value<String?> lastLoggedPrayerDayKey = const Value.absent(),
            Value<bool> isGuest = const Value.absent(),
            Value<String?> linkedAccountId = const Value.absent(),
            Value<DateTime?> guestMergedAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserProfilesCompanion.insert(
            id: id,
            profileType: profileType,
            asrSchool: asrSchool,
            earnedEffortPoints: earnedEffortPoints,
            spentEffortPoints: spentEffortPoints,
            isExemptActive: isExemptActive,
            exemptMutedAt: exemptMutedAt,
            exemptPauseUntil: exemptPauseUntil,
            exemptRepromptAt: exemptRepromptAt,
            lastLoggedPrayerDayKey: lastLoggedPrayerDayKey,
            isGuest: isGuest,
            linkedAccountId: linkedAccountId,
            guestMergedAt: guestMergedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UserProfilesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UserProfilesTable,
    UserProfile,
    $$UserProfilesTableFilterComposer,
    $$UserProfilesTableOrderingComposer,
    $$UserProfilesTableAnnotationComposer,
    $$UserProfilesTableCreateCompanionBuilder,
    $$UserProfilesTableUpdateCompanionBuilder,
    (
      UserProfile,
      BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfile>
    ),
    UserProfile,
    PrefetchHooks Function()>;
typedef $$PrayerDayLogsTableCreateCompanionBuilder = PrayerDayLogsCompanion
    Function({
  required String prayerDayKey,
  Value<String> fajrStatus,
  Value<String> dhuhrStatus,
  Value<String> asrStatus,
  Value<String> maghribStatus,
  Value<String> ishaStatus,
  Value<bool> witrLogged,
  Value<bool> tahajjudLogged,
  Value<bool> sunnahLogged,
  Value<bool> isExempt,
  Value<int> totalPointsTenths,
  Value<bool> isCompletedDay,
  Value<DateTime> loggedAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$PrayerDayLogsTableUpdateCompanionBuilder = PrayerDayLogsCompanion
    Function({
  Value<String> prayerDayKey,
  Value<String> fajrStatus,
  Value<String> dhuhrStatus,
  Value<String> asrStatus,
  Value<String> maghribStatus,
  Value<String> ishaStatus,
  Value<bool> witrLogged,
  Value<bool> tahajjudLogged,
  Value<bool> sunnahLogged,
  Value<bool> isExempt,
  Value<int> totalPointsTenths,
  Value<bool> isCompletedDay,
  Value<DateTime> loggedAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$PrayerDayLogsTableFilterComposer
    extends Composer<_$AppDatabase, $PrayerDayLogsTable> {
  $$PrayerDayLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get prayerDayKey => $composableBuilder(
      column: $table.prayerDayKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fajrStatus => $composableBuilder(
      column: $table.fajrStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dhuhrStatus => $composableBuilder(
      column: $table.dhuhrStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get asrStatus => $composableBuilder(
      column: $table.asrStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get maghribStatus => $composableBuilder(
      column: $table.maghribStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ishaStatus => $composableBuilder(
      column: $table.ishaStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get witrLogged => $composableBuilder(
      column: $table.witrLogged, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get tahajjudLogged => $composableBuilder(
      column: $table.tahajjudLogged,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get sunnahLogged => $composableBuilder(
      column: $table.sunnahLogged, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isExempt => $composableBuilder(
      column: $table.isExempt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalPointsTenths => $composableBuilder(
      column: $table.totalPointsTenths,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isCompletedDay => $composableBuilder(
      column: $table.isCompletedDay,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get loggedAt => $composableBuilder(
      column: $table.loggedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$PrayerDayLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $PrayerDayLogsTable> {
  $$PrayerDayLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get prayerDayKey => $composableBuilder(
      column: $table.prayerDayKey,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fajrStatus => $composableBuilder(
      column: $table.fajrStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dhuhrStatus => $composableBuilder(
      column: $table.dhuhrStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get asrStatus => $composableBuilder(
      column: $table.asrStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get maghribStatus => $composableBuilder(
      column: $table.maghribStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ishaStatus => $composableBuilder(
      column: $table.ishaStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get witrLogged => $composableBuilder(
      column: $table.witrLogged, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get tahajjudLogged => $composableBuilder(
      column: $table.tahajjudLogged,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get sunnahLogged => $composableBuilder(
      column: $table.sunnahLogged,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isExempt => $composableBuilder(
      column: $table.isExempt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalPointsTenths => $composableBuilder(
      column: $table.totalPointsTenths,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isCompletedDay => $composableBuilder(
      column: $table.isCompletedDay,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get loggedAt => $composableBuilder(
      column: $table.loggedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$PrayerDayLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrayerDayLogsTable> {
  $$PrayerDayLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get prayerDayKey => $composableBuilder(
      column: $table.prayerDayKey, builder: (column) => column);

  GeneratedColumn<String> get fajrStatus => $composableBuilder(
      column: $table.fajrStatus, builder: (column) => column);

  GeneratedColumn<String> get dhuhrStatus => $composableBuilder(
      column: $table.dhuhrStatus, builder: (column) => column);

  GeneratedColumn<String> get asrStatus =>
      $composableBuilder(column: $table.asrStatus, builder: (column) => column);

  GeneratedColumn<String> get maghribStatus => $composableBuilder(
      column: $table.maghribStatus, builder: (column) => column);

  GeneratedColumn<String> get ishaStatus => $composableBuilder(
      column: $table.ishaStatus, builder: (column) => column);

  GeneratedColumn<bool> get witrLogged => $composableBuilder(
      column: $table.witrLogged, builder: (column) => column);

  GeneratedColumn<bool> get tahajjudLogged => $composableBuilder(
      column: $table.tahajjudLogged, builder: (column) => column);

  GeneratedColumn<bool> get sunnahLogged => $composableBuilder(
      column: $table.sunnahLogged, builder: (column) => column);

  GeneratedColumn<bool> get isExempt =>
      $composableBuilder(column: $table.isExempt, builder: (column) => column);

  GeneratedColumn<int> get totalPointsTenths => $composableBuilder(
      column: $table.totalPointsTenths, builder: (column) => column);

  GeneratedColumn<bool> get isCompletedDay => $composableBuilder(
      column: $table.isCompletedDay, builder: (column) => column);

  GeneratedColumn<DateTime> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PrayerDayLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PrayerDayLogsTable,
    PrayerDayLog,
    $$PrayerDayLogsTableFilterComposer,
    $$PrayerDayLogsTableOrderingComposer,
    $$PrayerDayLogsTableAnnotationComposer,
    $$PrayerDayLogsTableCreateCompanionBuilder,
    $$PrayerDayLogsTableUpdateCompanionBuilder,
    (
      PrayerDayLog,
      BaseReferences<_$AppDatabase, $PrayerDayLogsTable, PrayerDayLog>
    ),
    PrayerDayLog,
    PrefetchHooks Function()> {
  $$PrayerDayLogsTableTableManager(_$AppDatabase db, $PrayerDayLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrayerDayLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrayerDayLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrayerDayLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> prayerDayKey = const Value.absent(),
            Value<String> fajrStatus = const Value.absent(),
            Value<String> dhuhrStatus = const Value.absent(),
            Value<String> asrStatus = const Value.absent(),
            Value<String> maghribStatus = const Value.absent(),
            Value<String> ishaStatus = const Value.absent(),
            Value<bool> witrLogged = const Value.absent(),
            Value<bool> tahajjudLogged = const Value.absent(),
            Value<bool> sunnahLogged = const Value.absent(),
            Value<bool> isExempt = const Value.absent(),
            Value<int> totalPointsTenths = const Value.absent(),
            Value<bool> isCompletedDay = const Value.absent(),
            Value<DateTime> loggedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PrayerDayLogsCompanion(
            prayerDayKey: prayerDayKey,
            fajrStatus: fajrStatus,
            dhuhrStatus: dhuhrStatus,
            asrStatus: asrStatus,
            maghribStatus: maghribStatus,
            ishaStatus: ishaStatus,
            witrLogged: witrLogged,
            tahajjudLogged: tahajjudLogged,
            sunnahLogged: sunnahLogged,
            isExempt: isExempt,
            totalPointsTenths: totalPointsTenths,
            isCompletedDay: isCompletedDay,
            loggedAt: loggedAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String prayerDayKey,
            Value<String> fajrStatus = const Value.absent(),
            Value<String> dhuhrStatus = const Value.absent(),
            Value<String> asrStatus = const Value.absent(),
            Value<String> maghribStatus = const Value.absent(),
            Value<String> ishaStatus = const Value.absent(),
            Value<bool> witrLogged = const Value.absent(),
            Value<bool> tahajjudLogged = const Value.absent(),
            Value<bool> sunnahLogged = const Value.absent(),
            Value<bool> isExempt = const Value.absent(),
            Value<int> totalPointsTenths = const Value.absent(),
            Value<bool> isCompletedDay = const Value.absent(),
            Value<DateTime> loggedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PrayerDayLogsCompanion.insert(
            prayerDayKey: prayerDayKey,
            fajrStatus: fajrStatus,
            dhuhrStatus: dhuhrStatus,
            asrStatus: asrStatus,
            maghribStatus: maghribStatus,
            ishaStatus: ishaStatus,
            witrLogged: witrLogged,
            tahajjudLogged: tahajjudLogged,
            sunnahLogged: sunnahLogged,
            isExempt: isExempt,
            totalPointsTenths: totalPointsTenths,
            isCompletedDay: isCompletedDay,
            loggedAt: loggedAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PrayerDayLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PrayerDayLogsTable,
    PrayerDayLog,
    $$PrayerDayLogsTableFilterComposer,
    $$PrayerDayLogsTableOrderingComposer,
    $$PrayerDayLogsTableAnnotationComposer,
    $$PrayerDayLogsTableCreateCompanionBuilder,
    $$PrayerDayLogsTableUpdateCompanionBuilder,
    (
      PrayerDayLog,
      BaseReferences<_$AppDatabase, $PrayerDayLogsTable, PrayerDayLog>
    ),
    PrayerDayLog,
    PrefetchHooks Function()>;
typedef $$UnlockedSahabaCardsTableCreateCompanionBuilder
    = UnlockedSahabaCardsCompanion Function({
  required String cardId,
  Value<int> schemaVersion,
  Value<int> effortPointsSpent,
  Value<DateTime> unlockedAt,
  Value<int> rowid,
});
typedef $$UnlockedSahabaCardsTableUpdateCompanionBuilder
    = UnlockedSahabaCardsCompanion Function({
  Value<String> cardId,
  Value<int> schemaVersion,
  Value<int> effortPointsSpent,
  Value<DateTime> unlockedAt,
  Value<int> rowid,
});

class $$UnlockedSahabaCardsTableFilterComposer
    extends Composer<_$AppDatabase, $UnlockedSahabaCardsTable> {
  $$UnlockedSahabaCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cardId => $composableBuilder(
      column: $table.cardId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get schemaVersion => $composableBuilder(
      column: $table.schemaVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get effortPointsSpent => $composableBuilder(
      column: $table.effortPointsSpent,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get unlockedAt => $composableBuilder(
      column: $table.unlockedAt, builder: (column) => ColumnFilters(column));
}

class $$UnlockedSahabaCardsTableOrderingComposer
    extends Composer<_$AppDatabase, $UnlockedSahabaCardsTable> {
  $$UnlockedSahabaCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cardId => $composableBuilder(
      column: $table.cardId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
      column: $table.schemaVersion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get effortPointsSpent => $composableBuilder(
      column: $table.effortPointsSpent,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get unlockedAt => $composableBuilder(
      column: $table.unlockedAt, builder: (column) => ColumnOrderings(column));
}

class $$UnlockedSahabaCardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UnlockedSahabaCardsTable> {
  $$UnlockedSahabaCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
      column: $table.schemaVersion, builder: (column) => column);

  GeneratedColumn<int> get effortPointsSpent => $composableBuilder(
      column: $table.effortPointsSpent, builder: (column) => column);

  GeneratedColumn<DateTime> get unlockedAt => $composableBuilder(
      column: $table.unlockedAt, builder: (column) => column);
}

class $$UnlockedSahabaCardsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UnlockedSahabaCardsTable,
    UnlockedSahabaCard,
    $$UnlockedSahabaCardsTableFilterComposer,
    $$UnlockedSahabaCardsTableOrderingComposer,
    $$UnlockedSahabaCardsTableAnnotationComposer,
    $$UnlockedSahabaCardsTableCreateCompanionBuilder,
    $$UnlockedSahabaCardsTableUpdateCompanionBuilder,
    (
      UnlockedSahabaCard,
      BaseReferences<_$AppDatabase, $UnlockedSahabaCardsTable,
          UnlockedSahabaCard>
    ),
    UnlockedSahabaCard,
    PrefetchHooks Function()> {
  $$UnlockedSahabaCardsTableTableManager(
      _$AppDatabase db, $UnlockedSahabaCardsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnlockedSahabaCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UnlockedSahabaCardsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UnlockedSahabaCardsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> cardId = const Value.absent(),
            Value<int> schemaVersion = const Value.absent(),
            Value<int> effortPointsSpent = const Value.absent(),
            Value<DateTime> unlockedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UnlockedSahabaCardsCompanion(
            cardId: cardId,
            schemaVersion: schemaVersion,
            effortPointsSpent: effortPointsSpent,
            unlockedAt: unlockedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String cardId,
            Value<int> schemaVersion = const Value.absent(),
            Value<int> effortPointsSpent = const Value.absent(),
            Value<DateTime> unlockedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UnlockedSahabaCardsCompanion.insert(
            cardId: cardId,
            schemaVersion: schemaVersion,
            effortPointsSpent: effortPointsSpent,
            unlockedAt: unlockedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UnlockedSahabaCardsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UnlockedSahabaCardsTable,
    UnlockedSahabaCard,
    $$UnlockedSahabaCardsTableFilterComposer,
    $$UnlockedSahabaCardsTableOrderingComposer,
    $$UnlockedSahabaCardsTableAnnotationComposer,
    $$UnlockedSahabaCardsTableCreateCompanionBuilder,
    $$UnlockedSahabaCardsTableUpdateCompanionBuilder,
    (
      UnlockedSahabaCard,
      BaseReferences<_$AppDatabase, $UnlockedSahabaCardsTable,
          UnlockedSahabaCard>
    ),
    UnlockedSahabaCard,
    PrefetchHooks Function()>;
typedef $$EarnedMedalsTableCreateCompanionBuilder = EarnedMedalsCompanion
    Function({
  required String medalId,
  Value<int> schemaVersion,
  required String category,
  Value<DateTime> earnedAt,
  Value<int> rowid,
});
typedef $$EarnedMedalsTableUpdateCompanionBuilder = EarnedMedalsCompanion
    Function({
  Value<String> medalId,
  Value<int> schemaVersion,
  Value<String> category,
  Value<DateTime> earnedAt,
  Value<int> rowid,
});

class $$EarnedMedalsTableFilterComposer
    extends Composer<_$AppDatabase, $EarnedMedalsTable> {
  $$EarnedMedalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get medalId => $composableBuilder(
      column: $table.medalId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get schemaVersion => $composableBuilder(
      column: $table.schemaVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get earnedAt => $composableBuilder(
      column: $table.earnedAt, builder: (column) => ColumnFilters(column));
}

class $$EarnedMedalsTableOrderingComposer
    extends Composer<_$AppDatabase, $EarnedMedalsTable> {
  $$EarnedMedalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get medalId => $composableBuilder(
      column: $table.medalId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
      column: $table.schemaVersion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get earnedAt => $composableBuilder(
      column: $table.earnedAt, builder: (column) => ColumnOrderings(column));
}

class $$EarnedMedalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EarnedMedalsTable> {
  $$EarnedMedalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get medalId =>
      $composableBuilder(column: $table.medalId, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
      column: $table.schemaVersion, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<DateTime> get earnedAt =>
      $composableBuilder(column: $table.earnedAt, builder: (column) => column);
}

class $$EarnedMedalsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $EarnedMedalsTable,
    EarnedMedal,
    $$EarnedMedalsTableFilterComposer,
    $$EarnedMedalsTableOrderingComposer,
    $$EarnedMedalsTableAnnotationComposer,
    $$EarnedMedalsTableCreateCompanionBuilder,
    $$EarnedMedalsTableUpdateCompanionBuilder,
    (
      EarnedMedal,
      BaseReferences<_$AppDatabase, $EarnedMedalsTable, EarnedMedal>
    ),
    EarnedMedal,
    PrefetchHooks Function()> {
  $$EarnedMedalsTableTableManager(_$AppDatabase db, $EarnedMedalsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EarnedMedalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EarnedMedalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EarnedMedalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> medalId = const Value.absent(),
            Value<int> schemaVersion = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<DateTime> earnedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EarnedMedalsCompanion(
            medalId: medalId,
            schemaVersion: schemaVersion,
            category: category,
            earnedAt: earnedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String medalId,
            Value<int> schemaVersion = const Value.absent(),
            required String category,
            Value<DateTime> earnedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EarnedMedalsCompanion.insert(
            medalId: medalId,
            schemaVersion: schemaVersion,
            category: category,
            earnedAt: earnedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$EarnedMedalsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $EarnedMedalsTable,
    EarnedMedal,
    $$EarnedMedalsTableFilterComposer,
    $$EarnedMedalsTableOrderingComposer,
    $$EarnedMedalsTableAnnotationComposer,
    $$EarnedMedalsTableCreateCompanionBuilder,
    $$EarnedMedalsTableUpdateCompanionBuilder,
    (
      EarnedMedal,
      BaseReferences<_$AppDatabase, $EarnedMedalsTable, EarnedMedal>
    ),
    EarnedMedal,
    PrefetchHooks Function()>;
typedef $$CachedPrayerTimesTableCreateCompanionBuilder
    = CachedPrayerTimesCompanion Function({
  required String prayerDayKey,
  Value<int> asrSchool,
  required double latitude,
  required double longitude,
  required DateTime fajrTime,
  required DateTime dhuhrTime,
  required DateTime asrTime,
  required DateTime maghribTime,
  required DateTime ishaTime,
  Value<DateTime> fetchedAt,
  Value<int> rowid,
});
typedef $$CachedPrayerTimesTableUpdateCompanionBuilder
    = CachedPrayerTimesCompanion Function({
  Value<String> prayerDayKey,
  Value<int> asrSchool,
  Value<double> latitude,
  Value<double> longitude,
  Value<DateTime> fajrTime,
  Value<DateTime> dhuhrTime,
  Value<DateTime> asrTime,
  Value<DateTime> maghribTime,
  Value<DateTime> ishaTime,
  Value<DateTime> fetchedAt,
  Value<int> rowid,
});

class $$CachedPrayerTimesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedPrayerTimesTable> {
  $$CachedPrayerTimesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get prayerDayKey => $composableBuilder(
      column: $table.prayerDayKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get asrSchool => $composableBuilder(
      column: $table.asrSchool, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get latitude => $composableBuilder(
      column: $table.latitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get longitude => $composableBuilder(
      column: $table.longitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fajrTime => $composableBuilder(
      column: $table.fajrTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dhuhrTime => $composableBuilder(
      column: $table.dhuhrTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get asrTime => $composableBuilder(
      column: $table.asrTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get maghribTime => $composableBuilder(
      column: $table.maghribTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get ishaTime => $composableBuilder(
      column: $table.ishaTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnFilters(column));
}

class $$CachedPrayerTimesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedPrayerTimesTable> {
  $$CachedPrayerTimesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get prayerDayKey => $composableBuilder(
      column: $table.prayerDayKey,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get asrSchool => $composableBuilder(
      column: $table.asrSchool, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get latitude => $composableBuilder(
      column: $table.latitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get longitude => $composableBuilder(
      column: $table.longitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fajrTime => $composableBuilder(
      column: $table.fajrTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dhuhrTime => $composableBuilder(
      column: $table.dhuhrTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get asrTime => $composableBuilder(
      column: $table.asrTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get maghribTime => $composableBuilder(
      column: $table.maghribTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get ishaTime => $composableBuilder(
      column: $table.ishaTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$CachedPrayerTimesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedPrayerTimesTable> {
  $$CachedPrayerTimesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get prayerDayKey => $composableBuilder(
      column: $table.prayerDayKey, builder: (column) => column);

  GeneratedColumn<int> get asrSchool =>
      $composableBuilder(column: $table.asrSchool, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<DateTime> get fajrTime =>
      $composableBuilder(column: $table.fajrTime, builder: (column) => column);

  GeneratedColumn<DateTime> get dhuhrTime =>
      $composableBuilder(column: $table.dhuhrTime, builder: (column) => column);

  GeneratedColumn<DateTime> get asrTime =>
      $composableBuilder(column: $table.asrTime, builder: (column) => column);

  GeneratedColumn<DateTime> get maghribTime => $composableBuilder(
      column: $table.maghribTime, builder: (column) => column);

  GeneratedColumn<DateTime> get ishaTime =>
      $composableBuilder(column: $table.ishaTime, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CachedPrayerTimesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CachedPrayerTimesTable,
    CachedPrayerTime,
    $$CachedPrayerTimesTableFilterComposer,
    $$CachedPrayerTimesTableOrderingComposer,
    $$CachedPrayerTimesTableAnnotationComposer,
    $$CachedPrayerTimesTableCreateCompanionBuilder,
    $$CachedPrayerTimesTableUpdateCompanionBuilder,
    (
      CachedPrayerTime,
      BaseReferences<_$AppDatabase, $CachedPrayerTimesTable, CachedPrayerTime>
    ),
    CachedPrayerTime,
    PrefetchHooks Function()> {
  $$CachedPrayerTimesTableTableManager(
      _$AppDatabase db, $CachedPrayerTimesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedPrayerTimesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedPrayerTimesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedPrayerTimesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> prayerDayKey = const Value.absent(),
            Value<int> asrSchool = const Value.absent(),
            Value<double> latitude = const Value.absent(),
            Value<double> longitude = const Value.absent(),
            Value<DateTime> fajrTime = const Value.absent(),
            Value<DateTime> dhuhrTime = const Value.absent(),
            Value<DateTime> asrTime = const Value.absent(),
            Value<DateTime> maghribTime = const Value.absent(),
            Value<DateTime> ishaTime = const Value.absent(),
            Value<DateTime> fetchedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedPrayerTimesCompanion(
            prayerDayKey: prayerDayKey,
            asrSchool: asrSchool,
            latitude: latitude,
            longitude: longitude,
            fajrTime: fajrTime,
            dhuhrTime: dhuhrTime,
            asrTime: asrTime,
            maghribTime: maghribTime,
            ishaTime: ishaTime,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String prayerDayKey,
            Value<int> asrSchool = const Value.absent(),
            required double latitude,
            required double longitude,
            required DateTime fajrTime,
            required DateTime dhuhrTime,
            required DateTime asrTime,
            required DateTime maghribTime,
            required DateTime ishaTime,
            Value<DateTime> fetchedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedPrayerTimesCompanion.insert(
            prayerDayKey: prayerDayKey,
            asrSchool: asrSchool,
            latitude: latitude,
            longitude: longitude,
            fajrTime: fajrTime,
            dhuhrTime: dhuhrTime,
            asrTime: asrTime,
            maghribTime: maghribTime,
            ishaTime: ishaTime,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CachedPrayerTimesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CachedPrayerTimesTable,
    CachedPrayerTime,
    $$CachedPrayerTimesTableFilterComposer,
    $$CachedPrayerTimesTableOrderingComposer,
    $$CachedPrayerTimesTableAnnotationComposer,
    $$CachedPrayerTimesTableCreateCompanionBuilder,
    $$CachedPrayerTimesTableUpdateCompanionBuilder,
    (
      CachedPrayerTime,
      BaseReferences<_$AppDatabase, $CachedPrayerTimesTable, CachedPrayerTime>
    ),
    CachedPrayerTime,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserProfilesTableTableManager get userProfiles =>
      $$UserProfilesTableTableManager(_db, _db.userProfiles);
  $$PrayerDayLogsTableTableManager get prayerDayLogs =>
      $$PrayerDayLogsTableTableManager(_db, _db.prayerDayLogs);
  $$UnlockedSahabaCardsTableTableManager get unlockedSahabaCards =>
      $$UnlockedSahabaCardsTableTableManager(_db, _db.unlockedSahabaCards);
  $$EarnedMedalsTableTableManager get earnedMedals =>
      $$EarnedMedalsTableTableManager(_db, _db.earnedMedals);
  $$CachedPrayerTimesTableTableManager get cachedPrayerTimes =>
      $$CachedPrayerTimesTableTableManager(_db, _db.cachedPrayerTimes);
}
