// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _dayStartHourMeta = const VerificationMeta(
    'dayStartHour',
  );
  @override
  late final GeneratedColumn<int> dayStartHour = GeneratedColumn<int>(
    'day_start_hour',
    aliasedName,
    false,
    check: () => ComparableExpr(dayStartHour).isBetweenValues(0, 23),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(4),
  );
  static const VerificationMeta _weekStartMeta = const VerificationMeta(
    'weekStart',
  );
  @override
  late final GeneratedColumn<int> weekStart = GeneratedColumn<int>(
    'week_start',
    aliasedName,
    false,
    check: () => ComparableExpr(weekStart).isBetweenValues(1, 7),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7),
  );
  static const VerificationMeta _gridMinutesMeta = const VerificationMeta(
    'gridMinutes',
  );
  @override
  late final GeneratedColumn<int> gridMinutes = GeneratedColumn<int>(
    'grid_minutes',
    aliasedName,
    false,
    check: () => gridMinutes.isIn(const [10, 30, 60]),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _autoConfirmPlanMeta = const VerificationMeta(
    'autoConfirmPlan',
  );
  @override
  late final GeneratedColumn<bool> autoConfirmPlan = GeneratedColumn<bool>(
    'auto_confirm_plan',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_confirm_plan" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _lastEntryKindMeta = const VerificationMeta(
    'lastEntryKind',
  );
  @override
  late final GeneratedColumn<String> lastEntryKind = GeneratedColumn<String>(
    'last_entry_kind',
    aliasedName,
    false,
    check: () => lastEntryKind.isIn(const ['plan', 'actual']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('plan'),
  );
  static const VerificationMeta _backgroundMeta = const VerificationMeta(
    'background',
  );
  @override
  late final GeneratedColumn<String> background = GeneratedColumn<String>(
    'background',
    aliasedName,
    false,
    check: () => background.isIn(const ['plain', 'dot', 'line']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('plain'),
  );
  static const VerificationMeta _longTimerMinutesMeta = const VerificationMeta(
    'longTimerMinutes',
  );
  @override
  late final GeneratedColumn<int> longTimerMinutes = GeneratedColumn<int>(
    'long_timer_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(180),
  );
  static const VerificationMeta _onboardedMeta = const VerificationMeta(
    'onboarded',
  );
  @override
  late final GeneratedColumn<bool> onboarded = GeneratedColumn<bool>(
    'onboarded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _autoConfirmedThroughMeta =
      const VerificationMeta('autoConfirmedThrough');
  @override
  late final GeneratedColumn<int> autoConfirmedThrough = GeneratedColumn<int>(
    'auto_confirmed_through',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _todoPromptedDateMeta = const VerificationMeta(
    'todoPromptedDate',
  );
  @override
  late final GeneratedColumn<int> todoPromptedDate = GeneratedColumn<int>(
    'todo_prompted_date',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notificationsOnMeta = const VerificationMeta(
    'notificationsOn',
  );
  @override
  late final GeneratedColumn<bool> notificationsOn = GeneratedColumn<bool>(
    'notifications_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notifications_on" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _dndStartMinuteMeta = const VerificationMeta(
    'dndStartMinute',
  );
  @override
  late final GeneratedColumn<int> dndStartMinute = GeneratedColumn<int>(
    'dnd_start_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dndEndMinuteMeta = const VerificationMeta(
    'dndEndMinute',
  );
  @override
  late final GeneratedColumn<int> dndEndMinute = GeneratedColumn<int>(
    'dnd_end_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remindersSeededMeta = const VerificationMeta(
    'remindersSeeded',
  );
  @override
  late final GeneratedColumn<bool> remindersSeeded = GeneratedColumn<bool>(
    'reminders_seeded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminders_seeded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    check: () => themeMode.isIn(const ['system', 'light', 'dark']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _appLockMeta = const VerificationMeta(
    'appLock',
  );
  @override
  late final GeneratedColumn<bool> appLock = GeneratedColumn<bool>(
    'app_lock',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("app_lock" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dayStartHour,
    weekStart,
    gridMinutes,
    autoConfirmPlan,
    lastEntryKind,
    background,
    longTimerMinutes,
    onboarded,
    autoConfirmedThrough,
    todoPromptedDate,
    notificationsOn,
    dndStartMinute,
    dndEndMinute,
    remindersSeeded,
    themeMode,
    appLock,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('day_start_hour')) {
      context.handle(
        _dayStartHourMeta,
        dayStartHour.isAcceptableOrUnknown(
          data['day_start_hour']!,
          _dayStartHourMeta,
        ),
      );
    }
    if (data.containsKey('week_start')) {
      context.handle(
        _weekStartMeta,
        weekStart.isAcceptableOrUnknown(data['week_start']!, _weekStartMeta),
      );
    }
    if (data.containsKey('grid_minutes')) {
      context.handle(
        _gridMinutesMeta,
        gridMinutes.isAcceptableOrUnknown(
          data['grid_minutes']!,
          _gridMinutesMeta,
        ),
      );
    }
    if (data.containsKey('auto_confirm_plan')) {
      context.handle(
        _autoConfirmPlanMeta,
        autoConfirmPlan.isAcceptableOrUnknown(
          data['auto_confirm_plan']!,
          _autoConfirmPlanMeta,
        ),
      );
    }
    if (data.containsKey('last_entry_kind')) {
      context.handle(
        _lastEntryKindMeta,
        lastEntryKind.isAcceptableOrUnknown(
          data['last_entry_kind']!,
          _lastEntryKindMeta,
        ),
      );
    }
    if (data.containsKey('background')) {
      context.handle(
        _backgroundMeta,
        background.isAcceptableOrUnknown(data['background']!, _backgroundMeta),
      );
    }
    if (data.containsKey('long_timer_minutes')) {
      context.handle(
        _longTimerMinutesMeta,
        longTimerMinutes.isAcceptableOrUnknown(
          data['long_timer_minutes']!,
          _longTimerMinutesMeta,
        ),
      );
    }
    if (data.containsKey('onboarded')) {
      context.handle(
        _onboardedMeta,
        onboarded.isAcceptableOrUnknown(data['onboarded']!, _onboardedMeta),
      );
    }
    if (data.containsKey('auto_confirmed_through')) {
      context.handle(
        _autoConfirmedThroughMeta,
        autoConfirmedThrough.isAcceptableOrUnknown(
          data['auto_confirmed_through']!,
          _autoConfirmedThroughMeta,
        ),
      );
    }
    if (data.containsKey('todo_prompted_date')) {
      context.handle(
        _todoPromptedDateMeta,
        todoPromptedDate.isAcceptableOrUnknown(
          data['todo_prompted_date']!,
          _todoPromptedDateMeta,
        ),
      );
    }
    if (data.containsKey('notifications_on')) {
      context.handle(
        _notificationsOnMeta,
        notificationsOn.isAcceptableOrUnknown(
          data['notifications_on']!,
          _notificationsOnMeta,
        ),
      );
    }
    if (data.containsKey('dnd_start_minute')) {
      context.handle(
        _dndStartMinuteMeta,
        dndStartMinute.isAcceptableOrUnknown(
          data['dnd_start_minute']!,
          _dndStartMinuteMeta,
        ),
      );
    }
    if (data.containsKey('dnd_end_minute')) {
      context.handle(
        _dndEndMinuteMeta,
        dndEndMinute.isAcceptableOrUnknown(
          data['dnd_end_minute']!,
          _dndEndMinuteMeta,
        ),
      );
    }
    if (data.containsKey('reminders_seeded')) {
      context.handle(
        _remindersSeededMeta,
        remindersSeeded.isAcceptableOrUnknown(
          data['reminders_seeded']!,
          _remindersSeededMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('app_lock')) {
      context.handle(
        _appLockMeta,
        appLock.isAcceptableOrUnknown(data['app_lock']!, _appLockMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dayStartHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_start_hour'],
      )!,
      weekStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_start'],
      )!,
      gridMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grid_minutes'],
      )!,
      autoConfirmPlan: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_confirm_plan'],
      )!,
      lastEntryKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_entry_kind'],
      )!,
      background: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}background'],
      )!,
      longTimerMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}long_timer_minutes'],
      )!,
      onboarded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarded'],
      )!,
      autoConfirmedThrough: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}auto_confirmed_through'],
      ),
      todoPromptedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}todo_prompted_date'],
      ),
      notificationsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_on'],
      )!,
      dndStartMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dnd_start_minute'],
      ),
      dndEndMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dnd_end_minute'],
      ),
      remindersSeeded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminders_seeded'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      appLock: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}app_lock'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final int id;
  final int dayStartHour;
  final int weekStart;
  final int gridMinutes;
  final bool autoConfirmPlan;
  final String lastEntryKind;
  final String background;
  final int longTimerMinutes;
  final bool onboarded;
  final int? autoConfirmedThrough;
  final int? todoPromptedDate;
  final bool notificationsOn;
  final int? dndStartMinute;
  final int? dndEndMinute;
  final bool remindersSeeded;
  final String themeMode;
  final bool appLock;
  const AppSetting({
    required this.id,
    required this.dayStartHour,
    required this.weekStart,
    required this.gridMinutes,
    required this.autoConfirmPlan,
    required this.lastEntryKind,
    required this.background,
    required this.longTimerMinutes,
    required this.onboarded,
    this.autoConfirmedThrough,
    this.todoPromptedDate,
    required this.notificationsOn,
    this.dndStartMinute,
    this.dndEndMinute,
    required this.remindersSeeded,
    required this.themeMode,
    required this.appLock,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['day_start_hour'] = Variable<int>(dayStartHour);
    map['week_start'] = Variable<int>(weekStart);
    map['grid_minutes'] = Variable<int>(gridMinutes);
    map['auto_confirm_plan'] = Variable<bool>(autoConfirmPlan);
    map['last_entry_kind'] = Variable<String>(lastEntryKind);
    map['background'] = Variable<String>(background);
    map['long_timer_minutes'] = Variable<int>(longTimerMinutes);
    map['onboarded'] = Variable<bool>(onboarded);
    if (!nullToAbsent || autoConfirmedThrough != null) {
      map['auto_confirmed_through'] = Variable<int>(autoConfirmedThrough);
    }
    if (!nullToAbsent || todoPromptedDate != null) {
      map['todo_prompted_date'] = Variable<int>(todoPromptedDate);
    }
    map['notifications_on'] = Variable<bool>(notificationsOn);
    if (!nullToAbsent || dndStartMinute != null) {
      map['dnd_start_minute'] = Variable<int>(dndStartMinute);
    }
    if (!nullToAbsent || dndEndMinute != null) {
      map['dnd_end_minute'] = Variable<int>(dndEndMinute);
    }
    map['reminders_seeded'] = Variable<bool>(remindersSeeded);
    map['theme_mode'] = Variable<String>(themeMode);
    map['app_lock'] = Variable<bool>(appLock);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      dayStartHour: Value(dayStartHour),
      weekStart: Value(weekStart),
      gridMinutes: Value(gridMinutes),
      autoConfirmPlan: Value(autoConfirmPlan),
      lastEntryKind: Value(lastEntryKind),
      background: Value(background),
      longTimerMinutes: Value(longTimerMinutes),
      onboarded: Value(onboarded),
      autoConfirmedThrough: autoConfirmedThrough == null && nullToAbsent
          ? const Value.absent()
          : Value(autoConfirmedThrough),
      todoPromptedDate: todoPromptedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(todoPromptedDate),
      notificationsOn: Value(notificationsOn),
      dndStartMinute: dndStartMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(dndStartMinute),
      dndEndMinute: dndEndMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(dndEndMinute),
      remindersSeeded: Value(remindersSeeded),
      themeMode: Value(themeMode),
      appLock: Value(appLock),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      id: serializer.fromJson<int>(json['id']),
      dayStartHour: serializer.fromJson<int>(json['dayStartHour']),
      weekStart: serializer.fromJson<int>(json['weekStart']),
      gridMinutes: serializer.fromJson<int>(json['gridMinutes']),
      autoConfirmPlan: serializer.fromJson<bool>(json['autoConfirmPlan']),
      lastEntryKind: serializer.fromJson<String>(json['lastEntryKind']),
      background: serializer.fromJson<String>(json['background']),
      longTimerMinutes: serializer.fromJson<int>(json['longTimerMinutes']),
      onboarded: serializer.fromJson<bool>(json['onboarded']),
      autoConfirmedThrough: serializer.fromJson<int?>(
        json['autoConfirmedThrough'],
      ),
      todoPromptedDate: serializer.fromJson<int?>(json['todoPromptedDate']),
      notificationsOn: serializer.fromJson<bool>(json['notificationsOn']),
      dndStartMinute: serializer.fromJson<int?>(json['dndStartMinute']),
      dndEndMinute: serializer.fromJson<int?>(json['dndEndMinute']),
      remindersSeeded: serializer.fromJson<bool>(json['remindersSeeded']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      appLock: serializer.fromJson<bool>(json['appLock']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dayStartHour': serializer.toJson<int>(dayStartHour),
      'weekStart': serializer.toJson<int>(weekStart),
      'gridMinutes': serializer.toJson<int>(gridMinutes),
      'autoConfirmPlan': serializer.toJson<bool>(autoConfirmPlan),
      'lastEntryKind': serializer.toJson<String>(lastEntryKind),
      'background': serializer.toJson<String>(background),
      'longTimerMinutes': serializer.toJson<int>(longTimerMinutes),
      'onboarded': serializer.toJson<bool>(onboarded),
      'autoConfirmedThrough': serializer.toJson<int?>(autoConfirmedThrough),
      'todoPromptedDate': serializer.toJson<int?>(todoPromptedDate),
      'notificationsOn': serializer.toJson<bool>(notificationsOn),
      'dndStartMinute': serializer.toJson<int?>(dndStartMinute),
      'dndEndMinute': serializer.toJson<int?>(dndEndMinute),
      'remindersSeeded': serializer.toJson<bool>(remindersSeeded),
      'themeMode': serializer.toJson<String>(themeMode),
      'appLock': serializer.toJson<bool>(appLock),
    };
  }

  AppSetting copyWith({
    int? id,
    int? dayStartHour,
    int? weekStart,
    int? gridMinutes,
    bool? autoConfirmPlan,
    String? lastEntryKind,
    String? background,
    int? longTimerMinutes,
    bool? onboarded,
    Value<int?> autoConfirmedThrough = const Value.absent(),
    Value<int?> todoPromptedDate = const Value.absent(),
    bool? notificationsOn,
    Value<int?> dndStartMinute = const Value.absent(),
    Value<int?> dndEndMinute = const Value.absent(),
    bool? remindersSeeded,
    String? themeMode,
    bool? appLock,
  }) => AppSetting(
    id: id ?? this.id,
    dayStartHour: dayStartHour ?? this.dayStartHour,
    weekStart: weekStart ?? this.weekStart,
    gridMinutes: gridMinutes ?? this.gridMinutes,
    autoConfirmPlan: autoConfirmPlan ?? this.autoConfirmPlan,
    lastEntryKind: lastEntryKind ?? this.lastEntryKind,
    background: background ?? this.background,
    longTimerMinutes: longTimerMinutes ?? this.longTimerMinutes,
    onboarded: onboarded ?? this.onboarded,
    autoConfirmedThrough: autoConfirmedThrough.present
        ? autoConfirmedThrough.value
        : this.autoConfirmedThrough,
    todoPromptedDate: todoPromptedDate.present
        ? todoPromptedDate.value
        : this.todoPromptedDate,
    notificationsOn: notificationsOn ?? this.notificationsOn,
    dndStartMinute: dndStartMinute.present
        ? dndStartMinute.value
        : this.dndStartMinute,
    dndEndMinute: dndEndMinute.present ? dndEndMinute.value : this.dndEndMinute,
    remindersSeeded: remindersSeeded ?? this.remindersSeeded,
    themeMode: themeMode ?? this.themeMode,
    appLock: appLock ?? this.appLock,
  );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      id: data.id.present ? data.id.value : this.id,
      dayStartHour: data.dayStartHour.present
          ? data.dayStartHour.value
          : this.dayStartHour,
      weekStart: data.weekStart.present ? data.weekStart.value : this.weekStart,
      gridMinutes: data.gridMinutes.present
          ? data.gridMinutes.value
          : this.gridMinutes,
      autoConfirmPlan: data.autoConfirmPlan.present
          ? data.autoConfirmPlan.value
          : this.autoConfirmPlan,
      lastEntryKind: data.lastEntryKind.present
          ? data.lastEntryKind.value
          : this.lastEntryKind,
      background: data.background.present
          ? data.background.value
          : this.background,
      longTimerMinutes: data.longTimerMinutes.present
          ? data.longTimerMinutes.value
          : this.longTimerMinutes,
      onboarded: data.onboarded.present ? data.onboarded.value : this.onboarded,
      autoConfirmedThrough: data.autoConfirmedThrough.present
          ? data.autoConfirmedThrough.value
          : this.autoConfirmedThrough,
      todoPromptedDate: data.todoPromptedDate.present
          ? data.todoPromptedDate.value
          : this.todoPromptedDate,
      notificationsOn: data.notificationsOn.present
          ? data.notificationsOn.value
          : this.notificationsOn,
      dndStartMinute: data.dndStartMinute.present
          ? data.dndStartMinute.value
          : this.dndStartMinute,
      dndEndMinute: data.dndEndMinute.present
          ? data.dndEndMinute.value
          : this.dndEndMinute,
      remindersSeeded: data.remindersSeeded.present
          ? data.remindersSeeded.value
          : this.remindersSeeded,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      appLock: data.appLock.present ? data.appLock.value : this.appLock,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('id: $id, ')
          ..write('dayStartHour: $dayStartHour, ')
          ..write('weekStart: $weekStart, ')
          ..write('gridMinutes: $gridMinutes, ')
          ..write('autoConfirmPlan: $autoConfirmPlan, ')
          ..write('lastEntryKind: $lastEntryKind, ')
          ..write('background: $background, ')
          ..write('longTimerMinutes: $longTimerMinutes, ')
          ..write('onboarded: $onboarded, ')
          ..write('autoConfirmedThrough: $autoConfirmedThrough, ')
          ..write('todoPromptedDate: $todoPromptedDate, ')
          ..write('notificationsOn: $notificationsOn, ')
          ..write('dndStartMinute: $dndStartMinute, ')
          ..write('dndEndMinute: $dndEndMinute, ')
          ..write('remindersSeeded: $remindersSeeded, ')
          ..write('themeMode: $themeMode, ')
          ..write('appLock: $appLock')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dayStartHour,
    weekStart,
    gridMinutes,
    autoConfirmPlan,
    lastEntryKind,
    background,
    longTimerMinutes,
    onboarded,
    autoConfirmedThrough,
    todoPromptedDate,
    notificationsOn,
    dndStartMinute,
    dndEndMinute,
    remindersSeeded,
    themeMode,
    appLock,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.id == this.id &&
          other.dayStartHour == this.dayStartHour &&
          other.weekStart == this.weekStart &&
          other.gridMinutes == this.gridMinutes &&
          other.autoConfirmPlan == this.autoConfirmPlan &&
          other.lastEntryKind == this.lastEntryKind &&
          other.background == this.background &&
          other.longTimerMinutes == this.longTimerMinutes &&
          other.onboarded == this.onboarded &&
          other.autoConfirmedThrough == this.autoConfirmedThrough &&
          other.todoPromptedDate == this.todoPromptedDate &&
          other.notificationsOn == this.notificationsOn &&
          other.dndStartMinute == this.dndStartMinute &&
          other.dndEndMinute == this.dndEndMinute &&
          other.remindersSeeded == this.remindersSeeded &&
          other.themeMode == this.themeMode &&
          other.appLock == this.appLock);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<int> id;
  final Value<int> dayStartHour;
  final Value<int> weekStart;
  final Value<int> gridMinutes;
  final Value<bool> autoConfirmPlan;
  final Value<String> lastEntryKind;
  final Value<String> background;
  final Value<int> longTimerMinutes;
  final Value<bool> onboarded;
  final Value<int?> autoConfirmedThrough;
  final Value<int?> todoPromptedDate;
  final Value<bool> notificationsOn;
  final Value<int?> dndStartMinute;
  final Value<int?> dndEndMinute;
  final Value<bool> remindersSeeded;
  final Value<String> themeMode;
  final Value<bool> appLock;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.dayStartHour = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.gridMinutes = const Value.absent(),
    this.autoConfirmPlan = const Value.absent(),
    this.lastEntryKind = const Value.absent(),
    this.background = const Value.absent(),
    this.longTimerMinutes = const Value.absent(),
    this.onboarded = const Value.absent(),
    this.autoConfirmedThrough = const Value.absent(),
    this.todoPromptedDate = const Value.absent(),
    this.notificationsOn = const Value.absent(),
    this.dndStartMinute = const Value.absent(),
    this.dndEndMinute = const Value.absent(),
    this.remindersSeeded = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.appLock = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.dayStartHour = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.gridMinutes = const Value.absent(),
    this.autoConfirmPlan = const Value.absent(),
    this.lastEntryKind = const Value.absent(),
    this.background = const Value.absent(),
    this.longTimerMinutes = const Value.absent(),
    this.onboarded = const Value.absent(),
    this.autoConfirmedThrough = const Value.absent(),
    this.todoPromptedDate = const Value.absent(),
    this.notificationsOn = const Value.absent(),
    this.dndStartMinute = const Value.absent(),
    this.dndEndMinute = const Value.absent(),
    this.remindersSeeded = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.appLock = const Value.absent(),
  });
  static Insertable<AppSetting> custom({
    Expression<int>? id,
    Expression<int>? dayStartHour,
    Expression<int>? weekStart,
    Expression<int>? gridMinutes,
    Expression<bool>? autoConfirmPlan,
    Expression<String>? lastEntryKind,
    Expression<String>? background,
    Expression<int>? longTimerMinutes,
    Expression<bool>? onboarded,
    Expression<int>? autoConfirmedThrough,
    Expression<int>? todoPromptedDate,
    Expression<bool>? notificationsOn,
    Expression<int>? dndStartMinute,
    Expression<int>? dndEndMinute,
    Expression<bool>? remindersSeeded,
    Expression<String>? themeMode,
    Expression<bool>? appLock,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dayStartHour != null) 'day_start_hour': dayStartHour,
      if (weekStart != null) 'week_start': weekStart,
      if (gridMinutes != null) 'grid_minutes': gridMinutes,
      if (autoConfirmPlan != null) 'auto_confirm_plan': autoConfirmPlan,
      if (lastEntryKind != null) 'last_entry_kind': lastEntryKind,
      if (background != null) 'background': background,
      if (longTimerMinutes != null) 'long_timer_minutes': longTimerMinutes,
      if (onboarded != null) 'onboarded': onboarded,
      if (autoConfirmedThrough != null)
        'auto_confirmed_through': autoConfirmedThrough,
      if (todoPromptedDate != null) 'todo_prompted_date': todoPromptedDate,
      if (notificationsOn != null) 'notifications_on': notificationsOn,
      if (dndStartMinute != null) 'dnd_start_minute': dndStartMinute,
      if (dndEndMinute != null) 'dnd_end_minute': dndEndMinute,
      if (remindersSeeded != null) 'reminders_seeded': remindersSeeded,
      if (themeMode != null) 'theme_mode': themeMode,
      if (appLock != null) 'app_lock': appLock,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<int>? dayStartHour,
    Value<int>? weekStart,
    Value<int>? gridMinutes,
    Value<bool>? autoConfirmPlan,
    Value<String>? lastEntryKind,
    Value<String>? background,
    Value<int>? longTimerMinutes,
    Value<bool>? onboarded,
    Value<int?>? autoConfirmedThrough,
    Value<int?>? todoPromptedDate,
    Value<bool>? notificationsOn,
    Value<int?>? dndStartMinute,
    Value<int?>? dndEndMinute,
    Value<bool>? remindersSeeded,
    Value<String>? themeMode,
    Value<bool>? appLock,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      dayStartHour: dayStartHour ?? this.dayStartHour,
      weekStart: weekStart ?? this.weekStart,
      gridMinutes: gridMinutes ?? this.gridMinutes,
      autoConfirmPlan: autoConfirmPlan ?? this.autoConfirmPlan,
      lastEntryKind: lastEntryKind ?? this.lastEntryKind,
      background: background ?? this.background,
      longTimerMinutes: longTimerMinutes ?? this.longTimerMinutes,
      onboarded: onboarded ?? this.onboarded,
      autoConfirmedThrough: autoConfirmedThrough ?? this.autoConfirmedThrough,
      todoPromptedDate: todoPromptedDate ?? this.todoPromptedDate,
      notificationsOn: notificationsOn ?? this.notificationsOn,
      dndStartMinute: dndStartMinute ?? this.dndStartMinute,
      dndEndMinute: dndEndMinute ?? this.dndEndMinute,
      remindersSeeded: remindersSeeded ?? this.remindersSeeded,
      themeMode: themeMode ?? this.themeMode,
      appLock: appLock ?? this.appLock,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dayStartHour.present) {
      map['day_start_hour'] = Variable<int>(dayStartHour.value);
    }
    if (weekStart.present) {
      map['week_start'] = Variable<int>(weekStart.value);
    }
    if (gridMinutes.present) {
      map['grid_minutes'] = Variable<int>(gridMinutes.value);
    }
    if (autoConfirmPlan.present) {
      map['auto_confirm_plan'] = Variable<bool>(autoConfirmPlan.value);
    }
    if (lastEntryKind.present) {
      map['last_entry_kind'] = Variable<String>(lastEntryKind.value);
    }
    if (background.present) {
      map['background'] = Variable<String>(background.value);
    }
    if (longTimerMinutes.present) {
      map['long_timer_minutes'] = Variable<int>(longTimerMinutes.value);
    }
    if (onboarded.present) {
      map['onboarded'] = Variable<bool>(onboarded.value);
    }
    if (autoConfirmedThrough.present) {
      map['auto_confirmed_through'] = Variable<int>(autoConfirmedThrough.value);
    }
    if (todoPromptedDate.present) {
      map['todo_prompted_date'] = Variable<int>(todoPromptedDate.value);
    }
    if (notificationsOn.present) {
      map['notifications_on'] = Variable<bool>(notificationsOn.value);
    }
    if (dndStartMinute.present) {
      map['dnd_start_minute'] = Variable<int>(dndStartMinute.value);
    }
    if (dndEndMinute.present) {
      map['dnd_end_minute'] = Variable<int>(dndEndMinute.value);
    }
    if (remindersSeeded.present) {
      map['reminders_seeded'] = Variable<bool>(remindersSeeded.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (appLock.present) {
      map['app_lock'] = Variable<bool>(appLock.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('dayStartHour: $dayStartHour, ')
          ..write('weekStart: $weekStart, ')
          ..write('gridMinutes: $gridMinutes, ')
          ..write('autoConfirmPlan: $autoConfirmPlan, ')
          ..write('lastEntryKind: $lastEntryKind, ')
          ..write('background: $background, ')
          ..write('longTimerMinutes: $longTimerMinutes, ')
          ..write('onboarded: $onboarded, ')
          ..write('autoConfirmedThrough: $autoConfirmedThrough, ')
          ..write('todoPromptedDate: $todoPromptedDate, ')
          ..write('notificationsOn: $notificationsOn, ')
          ..write('dndStartMinute: $dndStartMinute, ')
          ..write('dndEndMinute: $dndEndMinute, ')
          ..write('remindersSeeded: $remindersSeeded, ')
          ..write('themeMode: $themeMode, ')
          ..write('appLock: $appLock')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, CategoryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    check: () => type.isIn(const ['focus', 'waste', 'neutral']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultAlarmMeta = const VerificationMeta(
    'defaultAlarm',
  );
  @override
  late final GeneratedColumn<String> defaultAlarm = GeneratedColumn<String>(
    'default_alarm',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    color,
    icon,
    isFavorite,
    sortOrder,
    archived,
    createdAt,
    defaultAlarm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('default_alarm')) {
      context.handle(
        _defaultAlarmMeta,
        defaultAlarm.isAcceptableOrUnknown(
          data['default_alarm']!,
          _defaultAlarmMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      ),
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      defaultAlarm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_alarm'],
      ),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class CategoryEntry extends DataClass implements Insertable<CategoryEntry> {
  final int id;
  final String name;
  final String type;
  final int color;
  final String? icon;
  final bool isFavorite;
  final int sortOrder;
  final bool archived;
  final int createdAt;

  /// v3: 카테고리 기본 일정 알림 JSON (06-m3 3절).
  final String? defaultAlarm;
  const CategoryEntry({
    required this.id,
    required this.name,
    required this.type,
    required this.color,
    this.icon,
    required this.isFavorite,
    required this.sortOrder,
    required this.archived,
    required this.createdAt,
    this.defaultAlarm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['color'] = Variable<int>(color);
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['sort_order'] = Variable<int>(sortOrder);
    map['archived'] = Variable<bool>(archived);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || defaultAlarm != null) {
      map['default_alarm'] = Variable<String>(defaultAlarm);
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      color: Value(color),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
      isFavorite: Value(isFavorite),
      sortOrder: Value(sortOrder),
      archived: Value(archived),
      createdAt: Value(createdAt),
      defaultAlarm: defaultAlarm == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultAlarm),
    );
  }

  factory CategoryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryEntry(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      color: serializer.fromJson<int>(json['color']),
      icon: serializer.fromJson<String?>(json['icon']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      archived: serializer.fromJson<bool>(json['archived']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      defaultAlarm: serializer.fromJson<String?>(json['defaultAlarm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'color': serializer.toJson<int>(color),
      'icon': serializer.toJson<String?>(icon),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'archived': serializer.toJson<bool>(archived),
      'createdAt': serializer.toJson<int>(createdAt),
      'defaultAlarm': serializer.toJson<String?>(defaultAlarm),
    };
  }

  CategoryEntry copyWith({
    int? id,
    String? name,
    String? type,
    int? color,
    Value<String?> icon = const Value.absent(),
    bool? isFavorite,
    int? sortOrder,
    bool? archived,
    int? createdAt,
    Value<String?> defaultAlarm = const Value.absent(),
  }) => CategoryEntry(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    color: color ?? this.color,
    icon: icon.present ? icon.value : this.icon,
    isFavorite: isFavorite ?? this.isFavorite,
    sortOrder: sortOrder ?? this.sortOrder,
    archived: archived ?? this.archived,
    createdAt: createdAt ?? this.createdAt,
    defaultAlarm: defaultAlarm.present ? defaultAlarm.value : this.defaultAlarm,
  );
  CategoryEntry copyWithCompanion(CategoriesCompanion data) {
    return CategoryEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      color: data.color.present ? data.color.value : this.color,
      icon: data.icon.present ? data.icon.value : this.icon,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      archived: data.archived.present ? data.archived.value : this.archived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      defaultAlarm: data.defaultAlarm.present
          ? data.defaultAlarm.value
          : this.defaultAlarm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('color: $color, ')
          ..write('icon: $icon, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('defaultAlarm: $defaultAlarm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    color,
    icon,
    isFavorite,
    sortOrder,
    archived,
    createdAt,
    defaultAlarm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.color == this.color &&
          other.icon == this.icon &&
          other.isFavorite == this.isFavorite &&
          other.sortOrder == this.sortOrder &&
          other.archived == this.archived &&
          other.createdAt == this.createdAt &&
          other.defaultAlarm == this.defaultAlarm);
}

class CategoriesCompanion extends UpdateCompanion<CategoryEntry> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> type;
  final Value<int> color;
  final Value<String?> icon;
  final Value<bool> isFavorite;
  final Value<int> sortOrder;
  final Value<bool> archived;
  final Value<int> createdAt;
  final Value<String?> defaultAlarm;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.color = const Value.absent(),
    this.icon = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.archived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.defaultAlarm = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String type,
    required int color,
    this.icon = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.archived = const Value.absent(),
    required int createdAt,
    this.defaultAlarm = const Value.absent(),
  }) : name = Value(name),
       type = Value(type),
       color = Value(color),
       createdAt = Value(createdAt);
  static Insertable<CategoryEntry> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<int>? color,
    Expression<String>? icon,
    Expression<bool>? isFavorite,
    Expression<int>? sortOrder,
    Expression<bool>? archived,
    Expression<int>? createdAt,
    Expression<String>? defaultAlarm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (color != null) 'color': color,
      if (icon != null) 'icon': icon,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (archived != null) 'archived': archived,
      if (createdAt != null) 'created_at': createdAt,
      if (defaultAlarm != null) 'default_alarm': defaultAlarm,
    });
  }

  CategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? type,
    Value<int>? color,
    Value<String?>? icon,
    Value<bool>? isFavorite,
    Value<int>? sortOrder,
    Value<bool>? archived,
    Value<int>? createdAt,
    Value<String?>? defaultAlarm,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      isFavorite: isFavorite ?? this.isFavorite,
      sortOrder: sortOrder ?? this.sortOrder,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
      defaultAlarm: defaultAlarm ?? this.defaultAlarm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (defaultAlarm.present) {
      map['default_alarm'] = Variable<String>(defaultAlarm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('color: $color, ')
          ..write('icon: $icon, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('defaultAlarm: $defaultAlarm')
          ..write(')'))
        .toString();
  }
}

class $RecurrencesTable extends Recurrences
    with TableInfo<$RecurrencesTable, Recurrence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecurrencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ruleMeta = const VerificationMeta('rule');
  @override
  late final GeneratedColumn<String> rule = GeneratedColumn<String>(
    'rule',
    aliasedName,
    false,
    check: () => rule.isIn(const ['daily', 'weekdays', 'weekly']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekdayMaskMeta = const VerificationMeta(
    'weekdayMask',
  );
  @override
  late final GeneratedColumn<int> weekdayMask = GeneratedColumn<int>(
    'weekday_mask',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _startMinuteMeta = const VerificationMeta(
    'startMinute',
  );
  @override
  late final GeneratedColumn<int> startMinute = GeneratedColumn<int>(
    'start_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    false,
    check: () => ComparableExpr(durationMinutes).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _untilDateKeyMeta = const VerificationMeta(
    'untilDateKey',
  );
  @override
  late final GeneratedColumn<int> untilDateKey = GeneratedColumn<int>(
    'until_date_key',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDateKeyMeta = const VerificationMeta(
    'startDateKey',
  );
  @override
  late final GeneratedColumn<int> startDateKey = GeneratedColumn<int>(
    'start_date_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _generatedUntilMeta = const VerificationMeta(
    'generatedUntil',
  );
  @override
  late final GeneratedColumn<int> generatedUntil = GeneratedColumn<int>(
    'generated_until',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    rule,
    weekdayMask,
    startMinute,
    durationMinutes,
    categoryId,
    title,
    untilDateKey,
    startDateKey,
    generatedUntil,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recurrences';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recurrence> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('rule')) {
      context.handle(
        _ruleMeta,
        rule.isAcceptableOrUnknown(data['rule']!, _ruleMeta),
      );
    } else if (isInserting) {
      context.missing(_ruleMeta);
    }
    if (data.containsKey('weekday_mask')) {
      context.handle(
        _weekdayMaskMeta,
        weekdayMask.isAcceptableOrUnknown(
          data['weekday_mask']!,
          _weekdayMaskMeta,
        ),
      );
    }
    if (data.containsKey('start_minute')) {
      context.handle(
        _startMinuteMeta,
        startMinute.isAcceptableOrUnknown(
          data['start_minute']!,
          _startMinuteMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startMinuteMeta);
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMinutesMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('until_date_key')) {
      context.handle(
        _untilDateKeyMeta,
        untilDateKey.isAcceptableOrUnknown(
          data['until_date_key']!,
          _untilDateKeyMeta,
        ),
      );
    }
    if (data.containsKey('start_date_key')) {
      context.handle(
        _startDateKeyMeta,
        startDateKey.isAcceptableOrUnknown(
          data['start_date_key']!,
          _startDateKeyMeta,
        ),
      );
    }
    if (data.containsKey('generated_until')) {
      context.handle(
        _generatedUntilMeta,
        generatedUntil.isAcceptableOrUnknown(
          data['generated_until']!,
          _generatedUntilMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Recurrence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recurrence(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      rule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule'],
      )!,
      weekdayMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday_mask'],
      )!,
      startMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_minute'],
      )!,
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      untilDateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}until_date_key'],
      ),
      startDateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_date_key'],
      )!,
      generatedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}generated_until'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $RecurrencesTable createAlias(String alias) {
    return $RecurrencesTable(attachedDatabase, alias);
  }
}

class Recurrence extends DataClass implements Insertable<Recurrence> {
  final int id;
  final String rule;
  final int weekdayMask;
  final int startMinute;
  final int durationMinutes;
  final int categoryId;
  final String? title;
  final int? untilDateKey;
  final int startDateKey;
  final int? generatedUntil;
  final String? note;
  const Recurrence({
    required this.id,
    required this.rule,
    required this.weekdayMask,
    required this.startMinute,
    required this.durationMinutes,
    required this.categoryId,
    this.title,
    this.untilDateKey,
    required this.startDateKey,
    this.generatedUntil,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['rule'] = Variable<String>(rule);
    map['weekday_mask'] = Variable<int>(weekdayMask);
    map['start_minute'] = Variable<int>(startMinute);
    map['duration_minutes'] = Variable<int>(durationMinutes);
    map['category_id'] = Variable<int>(categoryId);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || untilDateKey != null) {
      map['until_date_key'] = Variable<int>(untilDateKey);
    }
    map['start_date_key'] = Variable<int>(startDateKey);
    if (!nullToAbsent || generatedUntil != null) {
      map['generated_until'] = Variable<int>(generatedUntil);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  RecurrencesCompanion toCompanion(bool nullToAbsent) {
    return RecurrencesCompanion(
      id: Value(id),
      rule: Value(rule),
      weekdayMask: Value(weekdayMask),
      startMinute: Value(startMinute),
      durationMinutes: Value(durationMinutes),
      categoryId: Value(categoryId),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      untilDateKey: untilDateKey == null && nullToAbsent
          ? const Value.absent()
          : Value(untilDateKey),
      startDateKey: Value(startDateKey),
      generatedUntil: generatedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(generatedUntil),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory Recurrence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recurrence(
      id: serializer.fromJson<int>(json['id']),
      rule: serializer.fromJson<String>(json['rule']),
      weekdayMask: serializer.fromJson<int>(json['weekdayMask']),
      startMinute: serializer.fromJson<int>(json['startMinute']),
      durationMinutes: serializer.fromJson<int>(json['durationMinutes']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      title: serializer.fromJson<String?>(json['title']),
      untilDateKey: serializer.fromJson<int?>(json['untilDateKey']),
      startDateKey: serializer.fromJson<int>(json['startDateKey']),
      generatedUntil: serializer.fromJson<int?>(json['generatedUntil']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'rule': serializer.toJson<String>(rule),
      'weekdayMask': serializer.toJson<int>(weekdayMask),
      'startMinute': serializer.toJson<int>(startMinute),
      'durationMinutes': serializer.toJson<int>(durationMinutes),
      'categoryId': serializer.toJson<int>(categoryId),
      'title': serializer.toJson<String?>(title),
      'untilDateKey': serializer.toJson<int?>(untilDateKey),
      'startDateKey': serializer.toJson<int>(startDateKey),
      'generatedUntil': serializer.toJson<int?>(generatedUntil),
      'note': serializer.toJson<String?>(note),
    };
  }

  Recurrence copyWith({
    int? id,
    String? rule,
    int? weekdayMask,
    int? startMinute,
    int? durationMinutes,
    int? categoryId,
    Value<String?> title = const Value.absent(),
    Value<int?> untilDateKey = const Value.absent(),
    int? startDateKey,
    Value<int?> generatedUntil = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => Recurrence(
    id: id ?? this.id,
    rule: rule ?? this.rule,
    weekdayMask: weekdayMask ?? this.weekdayMask,
    startMinute: startMinute ?? this.startMinute,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    categoryId: categoryId ?? this.categoryId,
    title: title.present ? title.value : this.title,
    untilDateKey: untilDateKey.present ? untilDateKey.value : this.untilDateKey,
    startDateKey: startDateKey ?? this.startDateKey,
    generatedUntil: generatedUntil.present
        ? generatedUntil.value
        : this.generatedUntil,
    note: note.present ? note.value : this.note,
  );
  Recurrence copyWithCompanion(RecurrencesCompanion data) {
    return Recurrence(
      id: data.id.present ? data.id.value : this.id,
      rule: data.rule.present ? data.rule.value : this.rule,
      weekdayMask: data.weekdayMask.present
          ? data.weekdayMask.value
          : this.weekdayMask,
      startMinute: data.startMinute.present
          ? data.startMinute.value
          : this.startMinute,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      title: data.title.present ? data.title.value : this.title,
      untilDateKey: data.untilDateKey.present
          ? data.untilDateKey.value
          : this.untilDateKey,
      startDateKey: data.startDateKey.present
          ? data.startDateKey.value
          : this.startDateKey,
      generatedUntil: data.generatedUntil.present
          ? data.generatedUntil.value
          : this.generatedUntil,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recurrence(')
          ..write('id: $id, ')
          ..write('rule: $rule, ')
          ..write('weekdayMask: $weekdayMask, ')
          ..write('startMinute: $startMinute, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('categoryId: $categoryId, ')
          ..write('title: $title, ')
          ..write('untilDateKey: $untilDateKey, ')
          ..write('startDateKey: $startDateKey, ')
          ..write('generatedUntil: $generatedUntil, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    rule,
    weekdayMask,
    startMinute,
    durationMinutes,
    categoryId,
    title,
    untilDateKey,
    startDateKey,
    generatedUntil,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recurrence &&
          other.id == this.id &&
          other.rule == this.rule &&
          other.weekdayMask == this.weekdayMask &&
          other.startMinute == this.startMinute &&
          other.durationMinutes == this.durationMinutes &&
          other.categoryId == this.categoryId &&
          other.title == this.title &&
          other.untilDateKey == this.untilDateKey &&
          other.startDateKey == this.startDateKey &&
          other.generatedUntil == this.generatedUntil &&
          other.note == this.note);
}

class RecurrencesCompanion extends UpdateCompanion<Recurrence> {
  final Value<int> id;
  final Value<String> rule;
  final Value<int> weekdayMask;
  final Value<int> startMinute;
  final Value<int> durationMinutes;
  final Value<int> categoryId;
  final Value<String?> title;
  final Value<int?> untilDateKey;
  final Value<int> startDateKey;
  final Value<int?> generatedUntil;
  final Value<String?> note;
  const RecurrencesCompanion({
    this.id = const Value.absent(),
    this.rule = const Value.absent(),
    this.weekdayMask = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.title = const Value.absent(),
    this.untilDateKey = const Value.absent(),
    this.startDateKey = const Value.absent(),
    this.generatedUntil = const Value.absent(),
    this.note = const Value.absent(),
  });
  RecurrencesCompanion.insert({
    this.id = const Value.absent(),
    required String rule,
    this.weekdayMask = const Value.absent(),
    required int startMinute,
    required int durationMinutes,
    required int categoryId,
    this.title = const Value.absent(),
    this.untilDateKey = const Value.absent(),
    this.startDateKey = const Value.absent(),
    this.generatedUntil = const Value.absent(),
    this.note = const Value.absent(),
  }) : rule = Value(rule),
       startMinute = Value(startMinute),
       durationMinutes = Value(durationMinutes),
       categoryId = Value(categoryId);
  static Insertable<Recurrence> custom({
    Expression<int>? id,
    Expression<String>? rule,
    Expression<int>? weekdayMask,
    Expression<int>? startMinute,
    Expression<int>? durationMinutes,
    Expression<int>? categoryId,
    Expression<String>? title,
    Expression<int>? untilDateKey,
    Expression<int>? startDateKey,
    Expression<int>? generatedUntil,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (rule != null) 'rule': rule,
      if (weekdayMask != null) 'weekday_mask': weekdayMask,
      if (startMinute != null) 'start_minute': startMinute,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (categoryId != null) 'category_id': categoryId,
      if (title != null) 'title': title,
      if (untilDateKey != null) 'until_date_key': untilDateKey,
      if (startDateKey != null) 'start_date_key': startDateKey,
      if (generatedUntil != null) 'generated_until': generatedUntil,
      if (note != null) 'note': note,
    });
  }

  RecurrencesCompanion copyWith({
    Value<int>? id,
    Value<String>? rule,
    Value<int>? weekdayMask,
    Value<int>? startMinute,
    Value<int>? durationMinutes,
    Value<int>? categoryId,
    Value<String?>? title,
    Value<int?>? untilDateKey,
    Value<int>? startDateKey,
    Value<int?>? generatedUntil,
    Value<String?>? note,
  }) {
    return RecurrencesCompanion(
      id: id ?? this.id,
      rule: rule ?? this.rule,
      weekdayMask: weekdayMask ?? this.weekdayMask,
      startMinute: startMinute ?? this.startMinute,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      untilDateKey: untilDateKey ?? this.untilDateKey,
      startDateKey: startDateKey ?? this.startDateKey,
      generatedUntil: generatedUntil ?? this.generatedUntil,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (rule.present) {
      map['rule'] = Variable<String>(rule.value);
    }
    if (weekdayMask.present) {
      map['weekday_mask'] = Variable<int>(weekdayMask.value);
    }
    if (startMinute.present) {
      map['start_minute'] = Variable<int>(startMinute.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (untilDateKey.present) {
      map['until_date_key'] = Variable<int>(untilDateKey.value);
    }
    if (startDateKey.present) {
      map['start_date_key'] = Variable<int>(startDateKey.value);
    }
    if (generatedUntil.present) {
      map['generated_until'] = Variable<int>(generatedUntil.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecurrencesCompanion(')
          ..write('id: $id, ')
          ..write('rule: $rule, ')
          ..write('weekdayMask: $weekdayMask, ')
          ..write('startMinute: $startMinute, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('categoryId: $categoryId, ')
          ..write('title: $title, ')
          ..write('untilDateKey: $untilDateKey, ')
          ..write('startDateKey: $startDateKey, ')
          ..write('generatedUntil: $generatedUntil, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $TimeBlocksTable extends TimeBlocks
    with TableInfo<$TimeBlocksTable, TimeBlock> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimeBlocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    check: () => kind.isIn(const ['plan', 'actual']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startAtMeta = const VerificationMeta(
    'startAt',
  );
  @override
  late final GeneratedColumn<int> startAt = GeneratedColumn<int>(
    'start_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endAtMeta = const VerificationMeta('endAt');
  @override
  late final GeneratedColumn<int> endAt = GeneratedColumn<int>(
    'end_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planStatusMeta = const VerificationMeta(
    'planStatus',
  );
  @override
  late final GeneratedColumn<String> planStatus = GeneratedColumn<String>(
    'plan_status',
    aliasedName,
    true,
    check: () => planStatus.isIn(const ['pending', 'done', 'skipped', 'auto']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planBlockIdMeta = const VerificationMeta(
    'planBlockId',
  );
  @override
  late final GeneratedColumn<int> planBlockId = GeneratedColumn<int>(
    'plan_block_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES time_blocks (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _recurrenceIdMeta = const VerificationMeta(
    'recurrenceId',
  );
  @override
  late final GeneratedColumn<int> recurrenceId = GeneratedColumn<int>(
    'recurrence_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recurrences (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    categoryId,
    title,
    startAt,
    endAt,
    note,
    tags,
    planStatus,
    planBlockId,
    recurrenceId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'time_blocks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimeBlock> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('start_at')) {
      context.handle(
        _startAtMeta,
        startAt.isAcceptableOrUnknown(data['start_at']!, _startAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startAtMeta);
    }
    if (data.containsKey('end_at')) {
      context.handle(
        _endAtMeta,
        endAt.isAcceptableOrUnknown(data['end_at']!, _endAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('tags')) {
      context.handle(
        _tagsMeta,
        tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta),
      );
    }
    if (data.containsKey('plan_status')) {
      context.handle(
        _planStatusMeta,
        planStatus.isAcceptableOrUnknown(data['plan_status']!, _planStatusMeta),
      );
    }
    if (data.containsKey('plan_block_id')) {
      context.handle(
        _planBlockIdMeta,
        planBlockId.isAcceptableOrUnknown(
          data['plan_block_id']!,
          _planBlockIdMeta,
        ),
      );
    }
    if (data.containsKey('recurrence_id')) {
      context.handle(
        _recurrenceIdMeta,
        recurrenceId.isAcceptableOrUnknown(
          data['recurrence_id']!,
          _recurrenceIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TimeBlock map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimeBlock(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      startAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_at'],
      )!,
      endAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      tags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags'],
      ),
      planStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_status'],
      ),
      planBlockId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_block_id'],
      ),
      recurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurrence_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TimeBlocksTable createAlias(String alias) {
    return $TimeBlocksTable(attachedDatabase, alias);
  }
}

class TimeBlock extends DataClass implements Insertable<TimeBlock> {
  final int id;
  final String kind;
  final int categoryId;
  final String? title;
  final int startAt;
  final int endAt;
  final String? note;
  final String? tags;
  final String? planStatus;
  final int? planBlockId;
  final int? recurrenceId;
  final int createdAt;
  final int updatedAt;
  const TimeBlock({
    required this.id,
    required this.kind,
    required this.categoryId,
    this.title,
    required this.startAt,
    required this.endAt,
    this.note,
    this.tags,
    this.planStatus,
    this.planBlockId,
    this.recurrenceId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['category_id'] = Variable<int>(categoryId);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    map['start_at'] = Variable<int>(startAt);
    map['end_at'] = Variable<int>(endAt);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || tags != null) {
      map['tags'] = Variable<String>(tags);
    }
    if (!nullToAbsent || planStatus != null) {
      map['plan_status'] = Variable<String>(planStatus);
    }
    if (!nullToAbsent || planBlockId != null) {
      map['plan_block_id'] = Variable<int>(planBlockId);
    }
    if (!nullToAbsent || recurrenceId != null) {
      map['recurrence_id'] = Variable<int>(recurrenceId);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  TimeBlocksCompanion toCompanion(bool nullToAbsent) {
    return TimeBlocksCompanion(
      id: Value(id),
      kind: Value(kind),
      categoryId: Value(categoryId),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      startAt: Value(startAt),
      endAt: Value(endAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      tags: tags == null && nullToAbsent ? const Value.absent() : Value(tags),
      planStatus: planStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(planStatus),
      planBlockId: planBlockId == null && nullToAbsent
          ? const Value.absent()
          : Value(planBlockId),
      recurrenceId: recurrenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenceId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TimeBlock.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimeBlock(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      title: serializer.fromJson<String?>(json['title']),
      startAt: serializer.fromJson<int>(json['startAt']),
      endAt: serializer.fromJson<int>(json['endAt']),
      note: serializer.fromJson<String?>(json['note']),
      tags: serializer.fromJson<String?>(json['tags']),
      planStatus: serializer.fromJson<String?>(json['planStatus']),
      planBlockId: serializer.fromJson<int?>(json['planBlockId']),
      recurrenceId: serializer.fromJson<int?>(json['recurrenceId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'categoryId': serializer.toJson<int>(categoryId),
      'title': serializer.toJson<String?>(title),
      'startAt': serializer.toJson<int>(startAt),
      'endAt': serializer.toJson<int>(endAt),
      'note': serializer.toJson<String?>(note),
      'tags': serializer.toJson<String?>(tags),
      'planStatus': serializer.toJson<String?>(planStatus),
      'planBlockId': serializer.toJson<int?>(planBlockId),
      'recurrenceId': serializer.toJson<int?>(recurrenceId),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  TimeBlock copyWith({
    int? id,
    String? kind,
    int? categoryId,
    Value<String?> title = const Value.absent(),
    int? startAt,
    int? endAt,
    Value<String?> note = const Value.absent(),
    Value<String?> tags = const Value.absent(),
    Value<String?> planStatus = const Value.absent(),
    Value<int?> planBlockId = const Value.absent(),
    Value<int?> recurrenceId = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => TimeBlock(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    categoryId: categoryId ?? this.categoryId,
    title: title.present ? title.value : this.title,
    startAt: startAt ?? this.startAt,
    endAt: endAt ?? this.endAt,
    note: note.present ? note.value : this.note,
    tags: tags.present ? tags.value : this.tags,
    planStatus: planStatus.present ? planStatus.value : this.planStatus,
    planBlockId: planBlockId.present ? planBlockId.value : this.planBlockId,
    recurrenceId: recurrenceId.present ? recurrenceId.value : this.recurrenceId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TimeBlock copyWithCompanion(TimeBlocksCompanion data) {
    return TimeBlock(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      title: data.title.present ? data.title.value : this.title,
      startAt: data.startAt.present ? data.startAt.value : this.startAt,
      endAt: data.endAt.present ? data.endAt.value : this.endAt,
      note: data.note.present ? data.note.value : this.note,
      tags: data.tags.present ? data.tags.value : this.tags,
      planStatus: data.planStatus.present
          ? data.planStatus.value
          : this.planStatus,
      planBlockId: data.planBlockId.present
          ? data.planBlockId.value
          : this.planBlockId,
      recurrenceId: data.recurrenceId.present
          ? data.recurrenceId.value
          : this.recurrenceId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimeBlock(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('categoryId: $categoryId, ')
          ..write('title: $title, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('note: $note, ')
          ..write('tags: $tags, ')
          ..write('planStatus: $planStatus, ')
          ..write('planBlockId: $planBlockId, ')
          ..write('recurrenceId: $recurrenceId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    categoryId,
    title,
    startAt,
    endAt,
    note,
    tags,
    planStatus,
    planBlockId,
    recurrenceId,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimeBlock &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.categoryId == this.categoryId &&
          other.title == this.title &&
          other.startAt == this.startAt &&
          other.endAt == this.endAt &&
          other.note == this.note &&
          other.tags == this.tags &&
          other.planStatus == this.planStatus &&
          other.planBlockId == this.planBlockId &&
          other.recurrenceId == this.recurrenceId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TimeBlocksCompanion extends UpdateCompanion<TimeBlock> {
  final Value<int> id;
  final Value<String> kind;
  final Value<int> categoryId;
  final Value<String?> title;
  final Value<int> startAt;
  final Value<int> endAt;
  final Value<String?> note;
  final Value<String?> tags;
  final Value<String?> planStatus;
  final Value<int?> planBlockId;
  final Value<int?> recurrenceId;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  const TimeBlocksCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.title = const Value.absent(),
    this.startAt = const Value.absent(),
    this.endAt = const Value.absent(),
    this.note = const Value.absent(),
    this.tags = const Value.absent(),
    this.planStatus = const Value.absent(),
    this.planBlockId = const Value.absent(),
    this.recurrenceId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  TimeBlocksCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required int categoryId,
    this.title = const Value.absent(),
    required int startAt,
    required int endAt,
    this.note = const Value.absent(),
    this.tags = const Value.absent(),
    this.planStatus = const Value.absent(),
    this.planBlockId = const Value.absent(),
    this.recurrenceId = const Value.absent(),
    required int createdAt,
    required int updatedAt,
  }) : kind = Value(kind),
       categoryId = Value(categoryId),
       startAt = Value(startAt),
       endAt = Value(endAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TimeBlock> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<int>? categoryId,
    Expression<String>? title,
    Expression<int>? startAt,
    Expression<int>? endAt,
    Expression<String>? note,
    Expression<String>? tags,
    Expression<String>? planStatus,
    Expression<int>? planBlockId,
    Expression<int>? recurrenceId,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (categoryId != null) 'category_id': categoryId,
      if (title != null) 'title': title,
      if (startAt != null) 'start_at': startAt,
      if (endAt != null) 'end_at': endAt,
      if (note != null) 'note': note,
      if (tags != null) 'tags': tags,
      if (planStatus != null) 'plan_status': planStatus,
      if (planBlockId != null) 'plan_block_id': planBlockId,
      if (recurrenceId != null) 'recurrence_id': recurrenceId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  TimeBlocksCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<int>? categoryId,
    Value<String?>? title,
    Value<int>? startAt,
    Value<int>? endAt,
    Value<String?>? note,
    Value<String?>? tags,
    Value<String?>? planStatus,
    Value<int?>? planBlockId,
    Value<int?>? recurrenceId,
    Value<int>? createdAt,
    Value<int>? updatedAt,
  }) {
    return TimeBlocksCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      note: note ?? this.note,
      tags: tags ?? this.tags,
      planStatus: planStatus ?? this.planStatus,
      planBlockId: planBlockId ?? this.planBlockId,
      recurrenceId: recurrenceId ?? this.recurrenceId,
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
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startAt.present) {
      map['start_at'] = Variable<int>(startAt.value);
    }
    if (endAt.present) {
      map['end_at'] = Variable<int>(endAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (planStatus.present) {
      map['plan_status'] = Variable<String>(planStatus.value);
    }
    if (planBlockId.present) {
      map['plan_block_id'] = Variable<int>(planBlockId.value);
    }
    if (recurrenceId.present) {
      map['recurrence_id'] = Variable<int>(recurrenceId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimeBlocksCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('categoryId: $categoryId, ')
          ..write('title: $title, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('note: $note, ')
          ..write('tags: $tags, ')
          ..write('planStatus: $planStatus, ')
          ..write('planBlockId: $planBlockId, ')
          ..write('recurrenceId: $recurrenceId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $RunningTimersTable extends RunningTimers
    with TableInfo<$RunningTimersTable, RunningTimer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RunningTimersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planBlockIdMeta = const VerificationMeta(
    'planBlockId',
  );
  @override
  late final GeneratedColumn<int> planBlockId = GeneratedColumn<int>(
    'plan_block_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES time_blocks (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    categoryId,
    title,
    startedAt,
    planBlockId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'running_timer';
  @override
  VerificationContext validateIntegrity(
    Insertable<RunningTimer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('plan_block_id')) {
      context.handle(
        _planBlockIdMeta,
        planBlockId.isAcceptableOrUnknown(
          data['plan_block_id']!,
          _planBlockIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RunningTimer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RunningTimer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      )!,
      planBlockId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_block_id'],
      ),
    );
  }

  @override
  $RunningTimersTable createAlias(String alias) {
    return $RunningTimersTable(attachedDatabase, alias);
  }
}

class RunningTimer extends DataClass implements Insertable<RunningTimer> {
  final int id;
  final int categoryId;
  final String? title;
  final int startedAt;
  final int? planBlockId;
  const RunningTimer({
    required this.id,
    required this.categoryId,
    this.title,
    required this.startedAt,
    this.planBlockId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category_id'] = Variable<int>(categoryId);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    map['started_at'] = Variable<int>(startedAt);
    if (!nullToAbsent || planBlockId != null) {
      map['plan_block_id'] = Variable<int>(planBlockId);
    }
    return map;
  }

  RunningTimersCompanion toCompanion(bool nullToAbsent) {
    return RunningTimersCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      startedAt: Value(startedAt),
      planBlockId: planBlockId == null && nullToAbsent
          ? const Value.absent()
          : Value(planBlockId),
    );
  }

  factory RunningTimer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RunningTimer(
      id: serializer.fromJson<int>(json['id']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      title: serializer.fromJson<String?>(json['title']),
      startedAt: serializer.fromJson<int>(json['startedAt']),
      planBlockId: serializer.fromJson<int?>(json['planBlockId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'categoryId': serializer.toJson<int>(categoryId),
      'title': serializer.toJson<String?>(title),
      'startedAt': serializer.toJson<int>(startedAt),
      'planBlockId': serializer.toJson<int?>(planBlockId),
    };
  }

  RunningTimer copyWith({
    int? id,
    int? categoryId,
    Value<String?> title = const Value.absent(),
    int? startedAt,
    Value<int?> planBlockId = const Value.absent(),
  }) => RunningTimer(
    id: id ?? this.id,
    categoryId: categoryId ?? this.categoryId,
    title: title.present ? title.value : this.title,
    startedAt: startedAt ?? this.startedAt,
    planBlockId: planBlockId.present ? planBlockId.value : this.planBlockId,
  );
  RunningTimer copyWithCompanion(RunningTimersCompanion data) {
    return RunningTimer(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      title: data.title.present ? data.title.value : this.title,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      planBlockId: data.planBlockId.present
          ? data.planBlockId.value
          : this.planBlockId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RunningTimer(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('title: $title, ')
          ..write('startedAt: $startedAt, ')
          ..write('planBlockId: $planBlockId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, categoryId, title, startedAt, planBlockId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RunningTimer &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.title == this.title &&
          other.startedAt == this.startedAt &&
          other.planBlockId == this.planBlockId);
}

class RunningTimersCompanion extends UpdateCompanion<RunningTimer> {
  final Value<int> id;
  final Value<int> categoryId;
  final Value<String?> title;
  final Value<int> startedAt;
  final Value<int?> planBlockId;
  const RunningTimersCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.title = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.planBlockId = const Value.absent(),
  });
  RunningTimersCompanion.insert({
    this.id = const Value.absent(),
    required int categoryId,
    this.title = const Value.absent(),
    required int startedAt,
    this.planBlockId = const Value.absent(),
  }) : categoryId = Value(categoryId),
       startedAt = Value(startedAt);
  static Insertable<RunningTimer> custom({
    Expression<int>? id,
    Expression<int>? categoryId,
    Expression<String>? title,
    Expression<int>? startedAt,
    Expression<int>? planBlockId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (title != null) 'title': title,
      if (startedAt != null) 'started_at': startedAt,
      if (planBlockId != null) 'plan_block_id': planBlockId,
    });
  }

  RunningTimersCompanion copyWith({
    Value<int>? id,
    Value<int>? categoryId,
    Value<String?>? title,
    Value<int>? startedAt,
    Value<int?>? planBlockId,
  }) {
    return RunningTimersCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      startedAt: startedAt ?? this.startedAt,
      planBlockId: planBlockId ?? this.planBlockId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (planBlockId.present) {
      map['plan_block_id'] = Variable<int>(planBlockId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RunningTimersCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('title: $title, ')
          ..write('startedAt: $startedAt, ')
          ..write('planBlockId: $planBlockId')
          ..write(')'))
        .toString();
  }
}

class $MonthsTable extends Months with TableInfo<$MonthsTable, Month> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MonthsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _monthKeyMeta = const VerificationMeta(
    'monthKey',
  );
  @override
  late final GeneratedColumn<int> monthKey = GeneratedColumn<int>(
    'month_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeSlotsMeta = const VerificationMeta(
    'timeSlots',
  );
  @override
  late final GeneratedColumn<String> timeSlots = GeneratedColumn<String>(
    'time_slots',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeSlotCustomMeta = const VerificationMeta(
    'timeSlotCustom',
  );
  @override
  late final GeneratedColumn<String> timeSlotCustom = GeneratedColumn<String>(
    'time_slot_custom',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _placeMeta = const VerificationMeta('place');
  @override
  late final GeneratedColumn<String> place = GeneratedColumn<String>(
    'place',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planStartMinuteMeta = const VerificationMeta(
    'planStartMinute',
  );
  @override
  late final GeneratedColumn<int> planStartMinute = GeneratedColumn<int>(
    'plan_start_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planEndMinuteMeta = const VerificationMeta(
    'planEndMinute',
  );
  @override
  late final GeneratedColumn<int> planEndMinute = GeneratedColumn<int>(
    'plan_end_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyMinutesMeta = const VerificationMeta(
    'dailyMinutes',
  );
  @override
  late final GeneratedColumn<int> dailyMinutes = GeneratedColumn<int>(
    'daily_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weeklyMinutesMeta = const VerificationMeta(
    'weeklyMinutes',
  );
  @override
  late final GeneratedColumn<int> weeklyMinutes = GeneratedColumn<int>(
    'weekly_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _smartTextMeta = const VerificationMeta(
    'smartText',
  );
  @override
  late final GeneratedColumn<String> smartText = GeneratedColumn<String>(
    'smart_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _smartParentGoalMeta = const VerificationMeta(
    'smartParentGoal',
  );
  @override
  late final GeneratedColumn<String> smartParentGoal = GeneratedColumn<String>(
    'smart_parent_goal',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _smartSMeta = const VerificationMeta('smartS');
  @override
  late final GeneratedColumn<bool> smartS = GeneratedColumn<bool>(
    'smart_s',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("smart_s" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _smartMMeta = const VerificationMeta('smartM');
  @override
  late final GeneratedColumn<bool> smartM = GeneratedColumn<bool>(
    'smart_m',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("smart_m" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _smartAMeta = const VerificationMeta('smartA');
  @override
  late final GeneratedColumn<bool> smartA = GeneratedColumn<bool>(
    'smart_a',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("smart_a" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _smartRMeta = const VerificationMeta('smartR');
  @override
  late final GeneratedColumn<bool> smartR = GeneratedColumn<bool>(
    'smart_r',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("smart_r" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _smartTMeta = const VerificationMeta('smartT');
  @override
  late final GeneratedColumn<bool> smartT = GeneratedColumn<bool>(
    'smart_t',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("smart_t" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    monthKey,
    timeSlots,
    timeSlotCustom,
    place,
    planStartMinute,
    planEndMinute,
    dailyMinutes,
    weeklyMinutes,
    smartText,
    smartParentGoal,
    smartS,
    smartM,
    smartA,
    smartR,
    smartT,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'months';
  @override
  VerificationContext validateIntegrity(
    Insertable<Month> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('month_key')) {
      context.handle(
        _monthKeyMeta,
        monthKey.isAcceptableOrUnknown(data['month_key']!, _monthKeyMeta),
      );
    }
    if (data.containsKey('time_slots')) {
      context.handle(
        _timeSlotsMeta,
        timeSlots.isAcceptableOrUnknown(data['time_slots']!, _timeSlotsMeta),
      );
    }
    if (data.containsKey('time_slot_custom')) {
      context.handle(
        _timeSlotCustomMeta,
        timeSlotCustom.isAcceptableOrUnknown(
          data['time_slot_custom']!,
          _timeSlotCustomMeta,
        ),
      );
    }
    if (data.containsKey('place')) {
      context.handle(
        _placeMeta,
        place.isAcceptableOrUnknown(data['place']!, _placeMeta),
      );
    }
    if (data.containsKey('plan_start_minute')) {
      context.handle(
        _planStartMinuteMeta,
        planStartMinute.isAcceptableOrUnknown(
          data['plan_start_minute']!,
          _planStartMinuteMeta,
        ),
      );
    }
    if (data.containsKey('plan_end_minute')) {
      context.handle(
        _planEndMinuteMeta,
        planEndMinute.isAcceptableOrUnknown(
          data['plan_end_minute']!,
          _planEndMinuteMeta,
        ),
      );
    }
    if (data.containsKey('daily_minutes')) {
      context.handle(
        _dailyMinutesMeta,
        dailyMinutes.isAcceptableOrUnknown(
          data['daily_minutes']!,
          _dailyMinutesMeta,
        ),
      );
    }
    if (data.containsKey('weekly_minutes')) {
      context.handle(
        _weeklyMinutesMeta,
        weeklyMinutes.isAcceptableOrUnknown(
          data['weekly_minutes']!,
          _weeklyMinutesMeta,
        ),
      );
    }
    if (data.containsKey('smart_text')) {
      context.handle(
        _smartTextMeta,
        smartText.isAcceptableOrUnknown(data['smart_text']!, _smartTextMeta),
      );
    }
    if (data.containsKey('smart_parent_goal')) {
      context.handle(
        _smartParentGoalMeta,
        smartParentGoal.isAcceptableOrUnknown(
          data['smart_parent_goal']!,
          _smartParentGoalMeta,
        ),
      );
    }
    if (data.containsKey('smart_s')) {
      context.handle(
        _smartSMeta,
        smartS.isAcceptableOrUnknown(data['smart_s']!, _smartSMeta),
      );
    }
    if (data.containsKey('smart_m')) {
      context.handle(
        _smartMMeta,
        smartM.isAcceptableOrUnknown(data['smart_m']!, _smartMMeta),
      );
    }
    if (data.containsKey('smart_a')) {
      context.handle(
        _smartAMeta,
        smartA.isAcceptableOrUnknown(data['smart_a']!, _smartAMeta),
      );
    }
    if (data.containsKey('smart_r')) {
      context.handle(
        _smartRMeta,
        smartR.isAcceptableOrUnknown(data['smart_r']!, _smartRMeta),
      );
    }
    if (data.containsKey('smart_t')) {
      context.handle(
        _smartTMeta,
        smartT.isAcceptableOrUnknown(data['smart_t']!, _smartTMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {monthKey};
  @override
  Month map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Month(
      monthKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month_key'],
      )!,
      timeSlots: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_slots'],
      ),
      timeSlotCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_slot_custom'],
      ),
      place: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place'],
      ),
      planStartMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_start_minute'],
      ),
      planEndMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_end_minute'],
      ),
      dailyMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_minutes'],
      ),
      weeklyMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekly_minutes'],
      ),
      smartText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}smart_text'],
      ),
      smartParentGoal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}smart_parent_goal'],
      ),
      smartS: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}smart_s'],
      )!,
      smartM: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}smart_m'],
      )!,
      smartA: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}smart_a'],
      )!,
      smartR: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}smart_r'],
      )!,
      smartT: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}smart_t'],
      )!,
    );
  }

  @override
  $MonthsTable createAlias(String alias) {
    return $MonthsTable(attachedDatabase, alias);
  }
}

class Month extends DataClass implements Insertable<Month> {
  final int monthKey;
  final String? timeSlots;
  final String? timeSlotCustom;
  final String? place;
  final int? planStartMinute;
  final int? planEndMinute;
  final int? dailyMinutes;
  final int? weeklyMinutes;
  final String? smartText;
  final String? smartParentGoal;
  final bool smartS;
  final bool smartM;
  final bool smartA;
  final bool smartR;
  final bool smartT;
  const Month({
    required this.monthKey,
    this.timeSlots,
    this.timeSlotCustom,
    this.place,
    this.planStartMinute,
    this.planEndMinute,
    this.dailyMinutes,
    this.weeklyMinutes,
    this.smartText,
    this.smartParentGoal,
    required this.smartS,
    required this.smartM,
    required this.smartA,
    required this.smartR,
    required this.smartT,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['month_key'] = Variable<int>(monthKey);
    if (!nullToAbsent || timeSlots != null) {
      map['time_slots'] = Variable<String>(timeSlots);
    }
    if (!nullToAbsent || timeSlotCustom != null) {
      map['time_slot_custom'] = Variable<String>(timeSlotCustom);
    }
    if (!nullToAbsent || place != null) {
      map['place'] = Variable<String>(place);
    }
    if (!nullToAbsent || planStartMinute != null) {
      map['plan_start_minute'] = Variable<int>(planStartMinute);
    }
    if (!nullToAbsent || planEndMinute != null) {
      map['plan_end_minute'] = Variable<int>(planEndMinute);
    }
    if (!nullToAbsent || dailyMinutes != null) {
      map['daily_minutes'] = Variable<int>(dailyMinutes);
    }
    if (!nullToAbsent || weeklyMinutes != null) {
      map['weekly_minutes'] = Variable<int>(weeklyMinutes);
    }
    if (!nullToAbsent || smartText != null) {
      map['smart_text'] = Variable<String>(smartText);
    }
    if (!nullToAbsent || smartParentGoal != null) {
      map['smart_parent_goal'] = Variable<String>(smartParentGoal);
    }
    map['smart_s'] = Variable<bool>(smartS);
    map['smart_m'] = Variable<bool>(smartM);
    map['smart_a'] = Variable<bool>(smartA);
    map['smart_r'] = Variable<bool>(smartR);
    map['smart_t'] = Variable<bool>(smartT);
    return map;
  }

  MonthsCompanion toCompanion(bool nullToAbsent) {
    return MonthsCompanion(
      monthKey: Value(monthKey),
      timeSlots: timeSlots == null && nullToAbsent
          ? const Value.absent()
          : Value(timeSlots),
      timeSlotCustom: timeSlotCustom == null && nullToAbsent
          ? const Value.absent()
          : Value(timeSlotCustom),
      place: place == null && nullToAbsent
          ? const Value.absent()
          : Value(place),
      planStartMinute: planStartMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(planStartMinute),
      planEndMinute: planEndMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(planEndMinute),
      dailyMinutes: dailyMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyMinutes),
      weeklyMinutes: weeklyMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(weeklyMinutes),
      smartText: smartText == null && nullToAbsent
          ? const Value.absent()
          : Value(smartText),
      smartParentGoal: smartParentGoal == null && nullToAbsent
          ? const Value.absent()
          : Value(smartParentGoal),
      smartS: Value(smartS),
      smartM: Value(smartM),
      smartA: Value(smartA),
      smartR: Value(smartR),
      smartT: Value(smartT),
    );
  }

  factory Month.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Month(
      monthKey: serializer.fromJson<int>(json['monthKey']),
      timeSlots: serializer.fromJson<String?>(json['timeSlots']),
      timeSlotCustom: serializer.fromJson<String?>(json['timeSlotCustom']),
      place: serializer.fromJson<String?>(json['place']),
      planStartMinute: serializer.fromJson<int?>(json['planStartMinute']),
      planEndMinute: serializer.fromJson<int?>(json['planEndMinute']),
      dailyMinutes: serializer.fromJson<int?>(json['dailyMinutes']),
      weeklyMinutes: serializer.fromJson<int?>(json['weeklyMinutes']),
      smartText: serializer.fromJson<String?>(json['smartText']),
      smartParentGoal: serializer.fromJson<String?>(json['smartParentGoal']),
      smartS: serializer.fromJson<bool>(json['smartS']),
      smartM: serializer.fromJson<bool>(json['smartM']),
      smartA: serializer.fromJson<bool>(json['smartA']),
      smartR: serializer.fromJson<bool>(json['smartR']),
      smartT: serializer.fromJson<bool>(json['smartT']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'monthKey': serializer.toJson<int>(monthKey),
      'timeSlots': serializer.toJson<String?>(timeSlots),
      'timeSlotCustom': serializer.toJson<String?>(timeSlotCustom),
      'place': serializer.toJson<String?>(place),
      'planStartMinute': serializer.toJson<int?>(planStartMinute),
      'planEndMinute': serializer.toJson<int?>(planEndMinute),
      'dailyMinutes': serializer.toJson<int?>(dailyMinutes),
      'weeklyMinutes': serializer.toJson<int?>(weeklyMinutes),
      'smartText': serializer.toJson<String?>(smartText),
      'smartParentGoal': serializer.toJson<String?>(smartParentGoal),
      'smartS': serializer.toJson<bool>(smartS),
      'smartM': serializer.toJson<bool>(smartM),
      'smartA': serializer.toJson<bool>(smartA),
      'smartR': serializer.toJson<bool>(smartR),
      'smartT': serializer.toJson<bool>(smartT),
    };
  }

  Month copyWith({
    int? monthKey,
    Value<String?> timeSlots = const Value.absent(),
    Value<String?> timeSlotCustom = const Value.absent(),
    Value<String?> place = const Value.absent(),
    Value<int?> planStartMinute = const Value.absent(),
    Value<int?> planEndMinute = const Value.absent(),
    Value<int?> dailyMinutes = const Value.absent(),
    Value<int?> weeklyMinutes = const Value.absent(),
    Value<String?> smartText = const Value.absent(),
    Value<String?> smartParentGoal = const Value.absent(),
    bool? smartS,
    bool? smartM,
    bool? smartA,
    bool? smartR,
    bool? smartT,
  }) => Month(
    monthKey: monthKey ?? this.monthKey,
    timeSlots: timeSlots.present ? timeSlots.value : this.timeSlots,
    timeSlotCustom: timeSlotCustom.present
        ? timeSlotCustom.value
        : this.timeSlotCustom,
    place: place.present ? place.value : this.place,
    planStartMinute: planStartMinute.present
        ? planStartMinute.value
        : this.planStartMinute,
    planEndMinute: planEndMinute.present
        ? planEndMinute.value
        : this.planEndMinute,
    dailyMinutes: dailyMinutes.present ? dailyMinutes.value : this.dailyMinutes,
    weeklyMinutes: weeklyMinutes.present
        ? weeklyMinutes.value
        : this.weeklyMinutes,
    smartText: smartText.present ? smartText.value : this.smartText,
    smartParentGoal: smartParentGoal.present
        ? smartParentGoal.value
        : this.smartParentGoal,
    smartS: smartS ?? this.smartS,
    smartM: smartM ?? this.smartM,
    smartA: smartA ?? this.smartA,
    smartR: smartR ?? this.smartR,
    smartT: smartT ?? this.smartT,
  );
  Month copyWithCompanion(MonthsCompanion data) {
    return Month(
      monthKey: data.monthKey.present ? data.monthKey.value : this.monthKey,
      timeSlots: data.timeSlots.present ? data.timeSlots.value : this.timeSlots,
      timeSlotCustom: data.timeSlotCustom.present
          ? data.timeSlotCustom.value
          : this.timeSlotCustom,
      place: data.place.present ? data.place.value : this.place,
      planStartMinute: data.planStartMinute.present
          ? data.planStartMinute.value
          : this.planStartMinute,
      planEndMinute: data.planEndMinute.present
          ? data.planEndMinute.value
          : this.planEndMinute,
      dailyMinutes: data.dailyMinutes.present
          ? data.dailyMinutes.value
          : this.dailyMinutes,
      weeklyMinutes: data.weeklyMinutes.present
          ? data.weeklyMinutes.value
          : this.weeklyMinutes,
      smartText: data.smartText.present ? data.smartText.value : this.smartText,
      smartParentGoal: data.smartParentGoal.present
          ? data.smartParentGoal.value
          : this.smartParentGoal,
      smartS: data.smartS.present ? data.smartS.value : this.smartS,
      smartM: data.smartM.present ? data.smartM.value : this.smartM,
      smartA: data.smartA.present ? data.smartA.value : this.smartA,
      smartR: data.smartR.present ? data.smartR.value : this.smartR,
      smartT: data.smartT.present ? data.smartT.value : this.smartT,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Month(')
          ..write('monthKey: $monthKey, ')
          ..write('timeSlots: $timeSlots, ')
          ..write('timeSlotCustom: $timeSlotCustom, ')
          ..write('place: $place, ')
          ..write('planStartMinute: $planStartMinute, ')
          ..write('planEndMinute: $planEndMinute, ')
          ..write('dailyMinutes: $dailyMinutes, ')
          ..write('weeklyMinutes: $weeklyMinutes, ')
          ..write('smartText: $smartText, ')
          ..write('smartParentGoal: $smartParentGoal, ')
          ..write('smartS: $smartS, ')
          ..write('smartM: $smartM, ')
          ..write('smartA: $smartA, ')
          ..write('smartR: $smartR, ')
          ..write('smartT: $smartT')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    monthKey,
    timeSlots,
    timeSlotCustom,
    place,
    planStartMinute,
    planEndMinute,
    dailyMinutes,
    weeklyMinutes,
    smartText,
    smartParentGoal,
    smartS,
    smartM,
    smartA,
    smartR,
    smartT,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Month &&
          other.monthKey == this.monthKey &&
          other.timeSlots == this.timeSlots &&
          other.timeSlotCustom == this.timeSlotCustom &&
          other.place == this.place &&
          other.planStartMinute == this.planStartMinute &&
          other.planEndMinute == this.planEndMinute &&
          other.dailyMinutes == this.dailyMinutes &&
          other.weeklyMinutes == this.weeklyMinutes &&
          other.smartText == this.smartText &&
          other.smartParentGoal == this.smartParentGoal &&
          other.smartS == this.smartS &&
          other.smartM == this.smartM &&
          other.smartA == this.smartA &&
          other.smartR == this.smartR &&
          other.smartT == this.smartT);
}

class MonthsCompanion extends UpdateCompanion<Month> {
  final Value<int> monthKey;
  final Value<String?> timeSlots;
  final Value<String?> timeSlotCustom;
  final Value<String?> place;
  final Value<int?> planStartMinute;
  final Value<int?> planEndMinute;
  final Value<int?> dailyMinutes;
  final Value<int?> weeklyMinutes;
  final Value<String?> smartText;
  final Value<String?> smartParentGoal;
  final Value<bool> smartS;
  final Value<bool> smartM;
  final Value<bool> smartA;
  final Value<bool> smartR;
  final Value<bool> smartT;
  const MonthsCompanion({
    this.monthKey = const Value.absent(),
    this.timeSlots = const Value.absent(),
    this.timeSlotCustom = const Value.absent(),
    this.place = const Value.absent(),
    this.planStartMinute = const Value.absent(),
    this.planEndMinute = const Value.absent(),
    this.dailyMinutes = const Value.absent(),
    this.weeklyMinutes = const Value.absent(),
    this.smartText = const Value.absent(),
    this.smartParentGoal = const Value.absent(),
    this.smartS = const Value.absent(),
    this.smartM = const Value.absent(),
    this.smartA = const Value.absent(),
    this.smartR = const Value.absent(),
    this.smartT = const Value.absent(),
  });
  MonthsCompanion.insert({
    this.monthKey = const Value.absent(),
    this.timeSlots = const Value.absent(),
    this.timeSlotCustom = const Value.absent(),
    this.place = const Value.absent(),
    this.planStartMinute = const Value.absent(),
    this.planEndMinute = const Value.absent(),
    this.dailyMinutes = const Value.absent(),
    this.weeklyMinutes = const Value.absent(),
    this.smartText = const Value.absent(),
    this.smartParentGoal = const Value.absent(),
    this.smartS = const Value.absent(),
    this.smartM = const Value.absent(),
    this.smartA = const Value.absent(),
    this.smartR = const Value.absent(),
    this.smartT = const Value.absent(),
  });
  static Insertable<Month> custom({
    Expression<int>? monthKey,
    Expression<String>? timeSlots,
    Expression<String>? timeSlotCustom,
    Expression<String>? place,
    Expression<int>? planStartMinute,
    Expression<int>? planEndMinute,
    Expression<int>? dailyMinutes,
    Expression<int>? weeklyMinutes,
    Expression<String>? smartText,
    Expression<String>? smartParentGoal,
    Expression<bool>? smartS,
    Expression<bool>? smartM,
    Expression<bool>? smartA,
    Expression<bool>? smartR,
    Expression<bool>? smartT,
  }) {
    return RawValuesInsertable({
      if (monthKey != null) 'month_key': monthKey,
      if (timeSlots != null) 'time_slots': timeSlots,
      if (timeSlotCustom != null) 'time_slot_custom': timeSlotCustom,
      if (place != null) 'place': place,
      if (planStartMinute != null) 'plan_start_minute': planStartMinute,
      if (planEndMinute != null) 'plan_end_minute': planEndMinute,
      if (dailyMinutes != null) 'daily_minutes': dailyMinutes,
      if (weeklyMinutes != null) 'weekly_minutes': weeklyMinutes,
      if (smartText != null) 'smart_text': smartText,
      if (smartParentGoal != null) 'smart_parent_goal': smartParentGoal,
      if (smartS != null) 'smart_s': smartS,
      if (smartM != null) 'smart_m': smartM,
      if (smartA != null) 'smart_a': smartA,
      if (smartR != null) 'smart_r': smartR,
      if (smartT != null) 'smart_t': smartT,
    });
  }

  MonthsCompanion copyWith({
    Value<int>? monthKey,
    Value<String?>? timeSlots,
    Value<String?>? timeSlotCustom,
    Value<String?>? place,
    Value<int?>? planStartMinute,
    Value<int?>? planEndMinute,
    Value<int?>? dailyMinutes,
    Value<int?>? weeklyMinutes,
    Value<String?>? smartText,
    Value<String?>? smartParentGoal,
    Value<bool>? smartS,
    Value<bool>? smartM,
    Value<bool>? smartA,
    Value<bool>? smartR,
    Value<bool>? smartT,
  }) {
    return MonthsCompanion(
      monthKey: monthKey ?? this.monthKey,
      timeSlots: timeSlots ?? this.timeSlots,
      timeSlotCustom: timeSlotCustom ?? this.timeSlotCustom,
      place: place ?? this.place,
      planStartMinute: planStartMinute ?? this.planStartMinute,
      planEndMinute: planEndMinute ?? this.planEndMinute,
      dailyMinutes: dailyMinutes ?? this.dailyMinutes,
      weeklyMinutes: weeklyMinutes ?? this.weeklyMinutes,
      smartText: smartText ?? this.smartText,
      smartParentGoal: smartParentGoal ?? this.smartParentGoal,
      smartS: smartS ?? this.smartS,
      smartM: smartM ?? this.smartM,
      smartA: smartA ?? this.smartA,
      smartR: smartR ?? this.smartR,
      smartT: smartT ?? this.smartT,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (monthKey.present) {
      map['month_key'] = Variable<int>(monthKey.value);
    }
    if (timeSlots.present) {
      map['time_slots'] = Variable<String>(timeSlots.value);
    }
    if (timeSlotCustom.present) {
      map['time_slot_custom'] = Variable<String>(timeSlotCustom.value);
    }
    if (place.present) {
      map['place'] = Variable<String>(place.value);
    }
    if (planStartMinute.present) {
      map['plan_start_minute'] = Variable<int>(planStartMinute.value);
    }
    if (planEndMinute.present) {
      map['plan_end_minute'] = Variable<int>(planEndMinute.value);
    }
    if (dailyMinutes.present) {
      map['daily_minutes'] = Variable<int>(dailyMinutes.value);
    }
    if (weeklyMinutes.present) {
      map['weekly_minutes'] = Variable<int>(weeklyMinutes.value);
    }
    if (smartText.present) {
      map['smart_text'] = Variable<String>(smartText.value);
    }
    if (smartParentGoal.present) {
      map['smart_parent_goal'] = Variable<String>(smartParentGoal.value);
    }
    if (smartS.present) {
      map['smart_s'] = Variable<bool>(smartS.value);
    }
    if (smartM.present) {
      map['smart_m'] = Variable<bool>(smartM.value);
    }
    if (smartA.present) {
      map['smart_a'] = Variable<bool>(smartA.value);
    }
    if (smartR.present) {
      map['smart_r'] = Variable<bool>(smartR.value);
    }
    if (smartT.present) {
      map['smart_t'] = Variable<bool>(smartT.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MonthsCompanion(')
          ..write('monthKey: $monthKey, ')
          ..write('timeSlots: $timeSlots, ')
          ..write('timeSlotCustom: $timeSlotCustom, ')
          ..write('place: $place, ')
          ..write('planStartMinute: $planStartMinute, ')
          ..write('planEndMinute: $planEndMinute, ')
          ..write('dailyMinutes: $dailyMinutes, ')
          ..write('weeklyMinutes: $weeklyMinutes, ')
          ..write('smartText: $smartText, ')
          ..write('smartParentGoal: $smartParentGoal, ')
          ..write('smartS: $smartS, ')
          ..write('smartM: $smartM, ')
          ..write('smartA: $smartA, ')
          ..write('smartR: $smartR, ')
          ..write('smartT: $smartT')
          ..write(')'))
        .toString();
  }
}

class $FocusBoardItemsTable extends FocusBoardItems
    with TableInfo<$FocusBoardItemsTable, FocusBoardItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FocusBoardItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _monthKeyMeta = const VerificationMeta(
    'monthKey',
  );
  @override
  late final GeneratedColumn<int> monthKey = GeneratedColumn<int>(
    'month_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quadrantMeta = const VerificationMeta(
    'quadrant',
  );
  @override
  late final GeneratedColumn<String> quadrant = GeneratedColumn<String>(
    'quadrant',
    aliasedName,
    true,
    check: () => quadrant.isIn(const ['ui', 'in', 'un', 'nn']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    monthKey,
    body,
    quadrant,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'focus_board_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<FocusBoardItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('month_key')) {
      context.handle(
        _monthKeyMeta,
        monthKey.isAcceptableOrUnknown(data['month_key']!, _monthKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_monthKeyMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['text']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('quadrant')) {
      context.handle(
        _quadrantMeta,
        quadrant.isAcceptableOrUnknown(data['quadrant']!, _quadrantMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FocusBoardItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FocusBoardItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      monthKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month_key'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      quadrant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quadrant'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $FocusBoardItemsTable createAlias(String alias) {
    return $FocusBoardItemsTable(attachedDatabase, alias);
  }
}

class FocusBoardItem extends DataClass implements Insertable<FocusBoardItem> {
  final int id;
  final int monthKey;
  final String body;
  final String? quadrant;
  final int sortOrder;
  const FocusBoardItem({
    required this.id,
    required this.monthKey,
    required this.body,
    this.quadrant,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['month_key'] = Variable<int>(monthKey);
    map['text'] = Variable<String>(body);
    if (!nullToAbsent || quadrant != null) {
      map['quadrant'] = Variable<String>(quadrant);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  FocusBoardItemsCompanion toCompanion(bool nullToAbsent) {
    return FocusBoardItemsCompanion(
      id: Value(id),
      monthKey: Value(monthKey),
      body: Value(body),
      quadrant: quadrant == null && nullToAbsent
          ? const Value.absent()
          : Value(quadrant),
      sortOrder: Value(sortOrder),
    );
  }

  factory FocusBoardItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FocusBoardItem(
      id: serializer.fromJson<int>(json['id']),
      monthKey: serializer.fromJson<int>(json['monthKey']),
      body: serializer.fromJson<String>(json['body']),
      quadrant: serializer.fromJson<String?>(json['quadrant']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'monthKey': serializer.toJson<int>(monthKey),
      'body': serializer.toJson<String>(body),
      'quadrant': serializer.toJson<String?>(quadrant),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  FocusBoardItem copyWith({
    int? id,
    int? monthKey,
    String? body,
    Value<String?> quadrant = const Value.absent(),
    int? sortOrder,
  }) => FocusBoardItem(
    id: id ?? this.id,
    monthKey: monthKey ?? this.monthKey,
    body: body ?? this.body,
    quadrant: quadrant.present ? quadrant.value : this.quadrant,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  FocusBoardItem copyWithCompanion(FocusBoardItemsCompanion data) {
    return FocusBoardItem(
      id: data.id.present ? data.id.value : this.id,
      monthKey: data.monthKey.present ? data.monthKey.value : this.monthKey,
      body: data.body.present ? data.body.value : this.body,
      quadrant: data.quadrant.present ? data.quadrant.value : this.quadrant,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FocusBoardItem(')
          ..write('id: $id, ')
          ..write('monthKey: $monthKey, ')
          ..write('body: $body, ')
          ..write('quadrant: $quadrant, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, monthKey, body, quadrant, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FocusBoardItem &&
          other.id == this.id &&
          other.monthKey == this.monthKey &&
          other.body == this.body &&
          other.quadrant == this.quadrant &&
          other.sortOrder == this.sortOrder);
}

class FocusBoardItemsCompanion extends UpdateCompanion<FocusBoardItem> {
  final Value<int> id;
  final Value<int> monthKey;
  final Value<String> body;
  final Value<String?> quadrant;
  final Value<int> sortOrder;
  const FocusBoardItemsCompanion({
    this.id = const Value.absent(),
    this.monthKey = const Value.absent(),
    this.body = const Value.absent(),
    this.quadrant = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  FocusBoardItemsCompanion.insert({
    this.id = const Value.absent(),
    required int monthKey,
    required String body,
    this.quadrant = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : monthKey = Value(monthKey),
       body = Value(body);
  static Insertable<FocusBoardItem> custom({
    Expression<int>? id,
    Expression<int>? monthKey,
    Expression<String>? body,
    Expression<String>? quadrant,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monthKey != null) 'month_key': monthKey,
      if (body != null) 'text': body,
      if (quadrant != null) 'quadrant': quadrant,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  FocusBoardItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? monthKey,
    Value<String>? body,
    Value<String?>? quadrant,
    Value<int>? sortOrder,
  }) {
    return FocusBoardItemsCompanion(
      id: id ?? this.id,
      monthKey: monthKey ?? this.monthKey,
      body: body ?? this.body,
      quadrant: quadrant ?? this.quadrant,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (monthKey.present) {
      map['month_key'] = Variable<int>(monthKey.value);
    }
    if (body.present) {
      map['text'] = Variable<String>(body.value);
    }
    if (quadrant.present) {
      map['quadrant'] = Variable<String>(quadrant.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FocusBoardItemsCompanion(')
          ..write('id: $id, ')
          ..write('monthKey: $monthKey, ')
          ..write('body: $body, ')
          ..write('quadrant: $quadrant, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $MonthlyGoalsTable extends MonthlyGoals
    with TableInfo<$MonthlyGoalsTable, MonthlyGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MonthlyGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _monthKeyMeta = const VerificationMeta(
    'monthKey',
  );
  @override
  late final GeneratedColumn<int> monthKey = GeneratedColumn<int>(
    'month_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  @override
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    false,
    check: () => ComparableExpr(rank).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isFocusMeta = const VerificationMeta(
    'isFocus',
  );
  @override
  late final GeneratedColumn<bool> isFocus = GeneratedColumn<bool>(
    'is_focus',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_focus" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sourceItemIdMeta = const VerificationMeta(
    'sourceItemId',
  );
  @override
  late final GeneratedColumn<int> sourceItemId = GeneratedColumn<int>(
    'source_item_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES focus_board_items (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _targetValueMeta = const VerificationMeta(
    'targetValue',
  );
  @override
  late final GeneratedColumn<double> targetValue = GeneratedColumn<double>(
    'target_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resultValueMeta = const VerificationMeta(
    'resultValue',
  );
  @override
  late final GeneratedColumn<double> resultValue = GeneratedColumn<double>(
    'result_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deadlineDateKeyMeta = const VerificationMeta(
    'deadlineDateKey',
  );
  @override
  late final GeneratedColumn<int> deadlineDateKey = GeneratedColumn<int>(
    'deadline_date_key',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    monthKey,
    body,
    rank,
    isFocus,
    sourceItemId,
    targetValue,
    unit,
    resultValue,
    deadlineDateKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'monthly_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<MonthlyGoal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('month_key')) {
      context.handle(
        _monthKeyMeta,
        monthKey.isAcceptableOrUnknown(data['month_key']!, _monthKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_monthKeyMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['text']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('rank')) {
      context.handle(
        _rankMeta,
        rank.isAcceptableOrUnknown(data['rank']!, _rankMeta),
      );
    } else if (isInserting) {
      context.missing(_rankMeta);
    }
    if (data.containsKey('is_focus')) {
      context.handle(
        _isFocusMeta,
        isFocus.isAcceptableOrUnknown(data['is_focus']!, _isFocusMeta),
      );
    }
    if (data.containsKey('source_item_id')) {
      context.handle(
        _sourceItemIdMeta,
        sourceItemId.isAcceptableOrUnknown(
          data['source_item_id']!,
          _sourceItemIdMeta,
        ),
      );
    }
    if (data.containsKey('target_value')) {
      context.handle(
        _targetValueMeta,
        targetValue.isAcceptableOrUnknown(
          data['target_value']!,
          _targetValueMeta,
        ),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('result_value')) {
      context.handle(
        _resultValueMeta,
        resultValue.isAcceptableOrUnknown(
          data['result_value']!,
          _resultValueMeta,
        ),
      );
    }
    if (data.containsKey('deadline_date_key')) {
      context.handle(
        _deadlineDateKeyMeta,
        deadlineDateKey.isAcceptableOrUnknown(
          data['deadline_date_key']!,
          _deadlineDateKeyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MonthlyGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthlyGoal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      monthKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month_key'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      rank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank'],
      )!,
      isFocus: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_focus'],
      )!,
      sourceItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_item_id'],
      ),
      targetValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_value'],
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      resultValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}result_value'],
      ),
      deadlineDateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deadline_date_key'],
      ),
    );
  }

  @override
  $MonthlyGoalsTable createAlias(String alias) {
    return $MonthlyGoalsTable(attachedDatabase, alias);
  }
}

class MonthlyGoal extends DataClass implements Insertable<MonthlyGoal> {
  final int id;
  final int monthKey;
  final String body;
  final int rank;
  final bool isFocus;
  final int? sourceItemId;
  final double? targetValue;
  final String? unit;
  final double? resultValue;
  final int? deadlineDateKey;
  const MonthlyGoal({
    required this.id,
    required this.monthKey,
    required this.body,
    required this.rank,
    required this.isFocus,
    this.sourceItemId,
    this.targetValue,
    this.unit,
    this.resultValue,
    this.deadlineDateKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['month_key'] = Variable<int>(monthKey);
    map['text'] = Variable<String>(body);
    map['rank'] = Variable<int>(rank);
    map['is_focus'] = Variable<bool>(isFocus);
    if (!nullToAbsent || sourceItemId != null) {
      map['source_item_id'] = Variable<int>(sourceItemId);
    }
    if (!nullToAbsent || targetValue != null) {
      map['target_value'] = Variable<double>(targetValue);
    }
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || resultValue != null) {
      map['result_value'] = Variable<double>(resultValue);
    }
    if (!nullToAbsent || deadlineDateKey != null) {
      map['deadline_date_key'] = Variable<int>(deadlineDateKey);
    }
    return map;
  }

  MonthlyGoalsCompanion toCompanion(bool nullToAbsent) {
    return MonthlyGoalsCompanion(
      id: Value(id),
      monthKey: Value(monthKey),
      body: Value(body),
      rank: Value(rank),
      isFocus: Value(isFocus),
      sourceItemId: sourceItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceItemId),
      targetValue: targetValue == null && nullToAbsent
          ? const Value.absent()
          : Value(targetValue),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      resultValue: resultValue == null && nullToAbsent
          ? const Value.absent()
          : Value(resultValue),
      deadlineDateKey: deadlineDateKey == null && nullToAbsent
          ? const Value.absent()
          : Value(deadlineDateKey),
    );
  }

  factory MonthlyGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthlyGoal(
      id: serializer.fromJson<int>(json['id']),
      monthKey: serializer.fromJson<int>(json['monthKey']),
      body: serializer.fromJson<String>(json['body']),
      rank: serializer.fromJson<int>(json['rank']),
      isFocus: serializer.fromJson<bool>(json['isFocus']),
      sourceItemId: serializer.fromJson<int?>(json['sourceItemId']),
      targetValue: serializer.fromJson<double?>(json['targetValue']),
      unit: serializer.fromJson<String?>(json['unit']),
      resultValue: serializer.fromJson<double?>(json['resultValue']),
      deadlineDateKey: serializer.fromJson<int?>(json['deadlineDateKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'monthKey': serializer.toJson<int>(monthKey),
      'body': serializer.toJson<String>(body),
      'rank': serializer.toJson<int>(rank),
      'isFocus': serializer.toJson<bool>(isFocus),
      'sourceItemId': serializer.toJson<int?>(sourceItemId),
      'targetValue': serializer.toJson<double?>(targetValue),
      'unit': serializer.toJson<String?>(unit),
      'resultValue': serializer.toJson<double?>(resultValue),
      'deadlineDateKey': serializer.toJson<int?>(deadlineDateKey),
    };
  }

  MonthlyGoal copyWith({
    int? id,
    int? monthKey,
    String? body,
    int? rank,
    bool? isFocus,
    Value<int?> sourceItemId = const Value.absent(),
    Value<double?> targetValue = const Value.absent(),
    Value<String?> unit = const Value.absent(),
    Value<double?> resultValue = const Value.absent(),
    Value<int?> deadlineDateKey = const Value.absent(),
  }) => MonthlyGoal(
    id: id ?? this.id,
    monthKey: monthKey ?? this.monthKey,
    body: body ?? this.body,
    rank: rank ?? this.rank,
    isFocus: isFocus ?? this.isFocus,
    sourceItemId: sourceItemId.present ? sourceItemId.value : this.sourceItemId,
    targetValue: targetValue.present ? targetValue.value : this.targetValue,
    unit: unit.present ? unit.value : this.unit,
    resultValue: resultValue.present ? resultValue.value : this.resultValue,
    deadlineDateKey: deadlineDateKey.present
        ? deadlineDateKey.value
        : this.deadlineDateKey,
  );
  MonthlyGoal copyWithCompanion(MonthlyGoalsCompanion data) {
    return MonthlyGoal(
      id: data.id.present ? data.id.value : this.id,
      monthKey: data.monthKey.present ? data.monthKey.value : this.monthKey,
      body: data.body.present ? data.body.value : this.body,
      rank: data.rank.present ? data.rank.value : this.rank,
      isFocus: data.isFocus.present ? data.isFocus.value : this.isFocus,
      sourceItemId: data.sourceItemId.present
          ? data.sourceItemId.value
          : this.sourceItemId,
      targetValue: data.targetValue.present
          ? data.targetValue.value
          : this.targetValue,
      unit: data.unit.present ? data.unit.value : this.unit,
      resultValue: data.resultValue.present
          ? data.resultValue.value
          : this.resultValue,
      deadlineDateKey: data.deadlineDateKey.present
          ? data.deadlineDateKey.value
          : this.deadlineDateKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthlyGoal(')
          ..write('id: $id, ')
          ..write('monthKey: $monthKey, ')
          ..write('body: $body, ')
          ..write('rank: $rank, ')
          ..write('isFocus: $isFocus, ')
          ..write('sourceItemId: $sourceItemId, ')
          ..write('targetValue: $targetValue, ')
          ..write('unit: $unit, ')
          ..write('resultValue: $resultValue, ')
          ..write('deadlineDateKey: $deadlineDateKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    monthKey,
    body,
    rank,
    isFocus,
    sourceItemId,
    targetValue,
    unit,
    resultValue,
    deadlineDateKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthlyGoal &&
          other.id == this.id &&
          other.monthKey == this.monthKey &&
          other.body == this.body &&
          other.rank == this.rank &&
          other.isFocus == this.isFocus &&
          other.sourceItemId == this.sourceItemId &&
          other.targetValue == this.targetValue &&
          other.unit == this.unit &&
          other.resultValue == this.resultValue &&
          other.deadlineDateKey == this.deadlineDateKey);
}

class MonthlyGoalsCompanion extends UpdateCompanion<MonthlyGoal> {
  final Value<int> id;
  final Value<int> monthKey;
  final Value<String> body;
  final Value<int> rank;
  final Value<bool> isFocus;
  final Value<int?> sourceItemId;
  final Value<double?> targetValue;
  final Value<String?> unit;
  final Value<double?> resultValue;
  final Value<int?> deadlineDateKey;
  const MonthlyGoalsCompanion({
    this.id = const Value.absent(),
    this.monthKey = const Value.absent(),
    this.body = const Value.absent(),
    this.rank = const Value.absent(),
    this.isFocus = const Value.absent(),
    this.sourceItemId = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.unit = const Value.absent(),
    this.resultValue = const Value.absent(),
    this.deadlineDateKey = const Value.absent(),
  });
  MonthlyGoalsCompanion.insert({
    this.id = const Value.absent(),
    required int monthKey,
    required String body,
    required int rank,
    this.isFocus = const Value.absent(),
    this.sourceItemId = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.unit = const Value.absent(),
    this.resultValue = const Value.absent(),
    this.deadlineDateKey = const Value.absent(),
  }) : monthKey = Value(monthKey),
       body = Value(body),
       rank = Value(rank);
  static Insertable<MonthlyGoal> custom({
    Expression<int>? id,
    Expression<int>? monthKey,
    Expression<String>? body,
    Expression<int>? rank,
    Expression<bool>? isFocus,
    Expression<int>? sourceItemId,
    Expression<double>? targetValue,
    Expression<String>? unit,
    Expression<double>? resultValue,
    Expression<int>? deadlineDateKey,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monthKey != null) 'month_key': monthKey,
      if (body != null) 'text': body,
      if (rank != null) 'rank': rank,
      if (isFocus != null) 'is_focus': isFocus,
      if (sourceItemId != null) 'source_item_id': sourceItemId,
      if (targetValue != null) 'target_value': targetValue,
      if (unit != null) 'unit': unit,
      if (resultValue != null) 'result_value': resultValue,
      if (deadlineDateKey != null) 'deadline_date_key': deadlineDateKey,
    });
  }

  MonthlyGoalsCompanion copyWith({
    Value<int>? id,
    Value<int>? monthKey,
    Value<String>? body,
    Value<int>? rank,
    Value<bool>? isFocus,
    Value<int?>? sourceItemId,
    Value<double?>? targetValue,
    Value<String?>? unit,
    Value<double?>? resultValue,
    Value<int?>? deadlineDateKey,
  }) {
    return MonthlyGoalsCompanion(
      id: id ?? this.id,
      monthKey: monthKey ?? this.monthKey,
      body: body ?? this.body,
      rank: rank ?? this.rank,
      isFocus: isFocus ?? this.isFocus,
      sourceItemId: sourceItemId ?? this.sourceItemId,
      targetValue: targetValue ?? this.targetValue,
      unit: unit ?? this.unit,
      resultValue: resultValue ?? this.resultValue,
      deadlineDateKey: deadlineDateKey ?? this.deadlineDateKey,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (monthKey.present) {
      map['month_key'] = Variable<int>(monthKey.value);
    }
    if (body.present) {
      map['text'] = Variable<String>(body.value);
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    if (isFocus.present) {
      map['is_focus'] = Variable<bool>(isFocus.value);
    }
    if (sourceItemId.present) {
      map['source_item_id'] = Variable<int>(sourceItemId.value);
    }
    if (targetValue.present) {
      map['target_value'] = Variable<double>(targetValue.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (resultValue.present) {
      map['result_value'] = Variable<double>(resultValue.value);
    }
    if (deadlineDateKey.present) {
      map['deadline_date_key'] = Variable<int>(deadlineDateKey.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MonthlyGoalsCompanion(')
          ..write('id: $id, ')
          ..write('monthKey: $monthKey, ')
          ..write('body: $body, ')
          ..write('rank: $rank, ')
          ..write('isFocus: $isFocus, ')
          ..write('sourceItemId: $sourceItemId, ')
          ..write('targetValue: $targetValue, ')
          ..write('unit: $unit, ')
          ..write('resultValue: $resultValue, ')
          ..write('deadlineDateKey: $deadlineDateKey')
          ..write(')'))
        .toString();
  }
}

class $ActionItemsTable extends ActionItems
    with TableInfo<$ActionItemsTable, ActionItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActionItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _monthKeyMeta = const VerificationMeta(
    'monthKey',
  );
  @override
  late final GeneratedColumn<int> monthKey = GeneratedColumn<int>(
    'month_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    check: () => kind.isIn(const ['todo', 'obstacle']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estMinutesMeta = const VerificationMeta(
    'estMinutes',
  );
  @override
  late final GeneratedColumn<int> estMinutes = GeneratedColumn<int>(
    'est_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    monthKey,
    kind,
    body,
    estMinutes,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'action_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActionItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('month_key')) {
      context.handle(
        _monthKeyMeta,
        monthKey.isAcceptableOrUnknown(data['month_key']!, _monthKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_monthKeyMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['text']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('est_minutes')) {
      context.handle(
        _estMinutesMeta,
        estMinutes.isAcceptableOrUnknown(data['est_minutes']!, _estMinutesMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActionItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActionItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      monthKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month_key'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      estMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}est_minutes'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $ActionItemsTable createAlias(String alias) {
    return $ActionItemsTable(attachedDatabase, alias);
  }
}

class ActionItem extends DataClass implements Insertable<ActionItem> {
  final int id;
  final int monthKey;
  final String kind;
  final String body;
  final int? estMinutes;
  final int sortOrder;
  const ActionItem({
    required this.id,
    required this.monthKey,
    required this.kind,
    required this.body,
    this.estMinutes,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['month_key'] = Variable<int>(monthKey);
    map['kind'] = Variable<String>(kind);
    map['text'] = Variable<String>(body);
    if (!nullToAbsent || estMinutes != null) {
      map['est_minutes'] = Variable<int>(estMinutes);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  ActionItemsCompanion toCompanion(bool nullToAbsent) {
    return ActionItemsCompanion(
      id: Value(id),
      monthKey: Value(monthKey),
      kind: Value(kind),
      body: Value(body),
      estMinutes: estMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(estMinutes),
      sortOrder: Value(sortOrder),
    );
  }

  factory ActionItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActionItem(
      id: serializer.fromJson<int>(json['id']),
      monthKey: serializer.fromJson<int>(json['monthKey']),
      kind: serializer.fromJson<String>(json['kind']),
      body: serializer.fromJson<String>(json['body']),
      estMinutes: serializer.fromJson<int?>(json['estMinutes']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'monthKey': serializer.toJson<int>(monthKey),
      'kind': serializer.toJson<String>(kind),
      'body': serializer.toJson<String>(body),
      'estMinutes': serializer.toJson<int?>(estMinutes),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  ActionItem copyWith({
    int? id,
    int? monthKey,
    String? kind,
    String? body,
    Value<int?> estMinutes = const Value.absent(),
    int? sortOrder,
  }) => ActionItem(
    id: id ?? this.id,
    monthKey: monthKey ?? this.monthKey,
    kind: kind ?? this.kind,
    body: body ?? this.body,
    estMinutes: estMinutes.present ? estMinutes.value : this.estMinutes,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  ActionItem copyWithCompanion(ActionItemsCompanion data) {
    return ActionItem(
      id: data.id.present ? data.id.value : this.id,
      monthKey: data.monthKey.present ? data.monthKey.value : this.monthKey,
      kind: data.kind.present ? data.kind.value : this.kind,
      body: data.body.present ? data.body.value : this.body,
      estMinutes: data.estMinutes.present
          ? data.estMinutes.value
          : this.estMinutes,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActionItem(')
          ..write('id: $id, ')
          ..write('monthKey: $monthKey, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('estMinutes: $estMinutes, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, monthKey, kind, body, estMinutes, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActionItem &&
          other.id == this.id &&
          other.monthKey == this.monthKey &&
          other.kind == this.kind &&
          other.body == this.body &&
          other.estMinutes == this.estMinutes &&
          other.sortOrder == this.sortOrder);
}

class ActionItemsCompanion extends UpdateCompanion<ActionItem> {
  final Value<int> id;
  final Value<int> monthKey;
  final Value<String> kind;
  final Value<String> body;
  final Value<int?> estMinutes;
  final Value<int> sortOrder;
  const ActionItemsCompanion({
    this.id = const Value.absent(),
    this.monthKey = const Value.absent(),
    this.kind = const Value.absent(),
    this.body = const Value.absent(),
    this.estMinutes = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  ActionItemsCompanion.insert({
    this.id = const Value.absent(),
    required int monthKey,
    required String kind,
    required String body,
    this.estMinutes = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : monthKey = Value(monthKey),
       kind = Value(kind),
       body = Value(body);
  static Insertable<ActionItem> custom({
    Expression<int>? id,
    Expression<int>? monthKey,
    Expression<String>? kind,
    Expression<String>? body,
    Expression<int>? estMinutes,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monthKey != null) 'month_key': monthKey,
      if (kind != null) 'kind': kind,
      if (body != null) 'text': body,
      if (estMinutes != null) 'est_minutes': estMinutes,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  ActionItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? monthKey,
    Value<String>? kind,
    Value<String>? body,
    Value<int?>? estMinutes,
    Value<int>? sortOrder,
  }) {
    return ActionItemsCompanion(
      id: id ?? this.id,
      monthKey: monthKey ?? this.monthKey,
      kind: kind ?? this.kind,
      body: body ?? this.body,
      estMinutes: estMinutes ?? this.estMinutes,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (monthKey.present) {
      map['month_key'] = Variable<int>(monthKey.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (body.present) {
      map['text'] = Variable<String>(body.value);
    }
    if (estMinutes.present) {
      map['est_minutes'] = Variable<int>(estMinutes.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActionItemsCompanion(')
          ..write('id: $id, ')
          ..write('monthKey: $monthKey, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('estMinutes: $estMinutes, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $WeekPlanTextsTable extends WeekPlanTexts
    with TableInfo<$WeekPlanTextsTable, WeekPlanText> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeekPlanTextsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _monthKeyMeta = const VerificationMeta(
    'monthKey',
  );
  @override
  late final GeneratedColumn<int> monthKey = GeneratedColumn<int>(
    'month_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekIndexMeta = const VerificationMeta(
    'weekIndex',
  );
  @override
  late final GeneratedColumn<int> weekIndex = GeneratedColumn<int>(
    'week_index',
    aliasedName,
    false,
    check: () => ComparableExpr(weekIndex).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [monthKey, weekIndex, body];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'week_plan_texts';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeekPlanText> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('month_key')) {
      context.handle(
        _monthKeyMeta,
        monthKey.isAcceptableOrUnknown(data['month_key']!, _monthKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_monthKeyMeta);
    }
    if (data.containsKey('week_index')) {
      context.handle(
        _weekIndexMeta,
        weekIndex.isAcceptableOrUnknown(data['week_index']!, _weekIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_weekIndexMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['text']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {monthKey, weekIndex};
  @override
  WeekPlanText map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeekPlanText(
      monthKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month_key'],
      )!,
      weekIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_index'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
    );
  }

  @override
  $WeekPlanTextsTable createAlias(String alias) {
    return $WeekPlanTextsTable(attachedDatabase, alias);
  }
}

class WeekPlanText extends DataClass implements Insertable<WeekPlanText> {
  final int monthKey;
  final int weekIndex;
  final String body;
  const WeekPlanText({
    required this.monthKey,
    required this.weekIndex,
    required this.body,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['month_key'] = Variable<int>(monthKey);
    map['week_index'] = Variable<int>(weekIndex);
    map['text'] = Variable<String>(body);
    return map;
  }

  WeekPlanTextsCompanion toCompanion(bool nullToAbsent) {
    return WeekPlanTextsCompanion(
      monthKey: Value(monthKey),
      weekIndex: Value(weekIndex),
      body: Value(body),
    );
  }

  factory WeekPlanText.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeekPlanText(
      monthKey: serializer.fromJson<int>(json['monthKey']),
      weekIndex: serializer.fromJson<int>(json['weekIndex']),
      body: serializer.fromJson<String>(json['body']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'monthKey': serializer.toJson<int>(monthKey),
      'weekIndex': serializer.toJson<int>(weekIndex),
      'body': serializer.toJson<String>(body),
    };
  }

  WeekPlanText copyWith({int? monthKey, int? weekIndex, String? body}) =>
      WeekPlanText(
        monthKey: monthKey ?? this.monthKey,
        weekIndex: weekIndex ?? this.weekIndex,
        body: body ?? this.body,
      );
  WeekPlanText copyWithCompanion(WeekPlanTextsCompanion data) {
    return WeekPlanText(
      monthKey: data.monthKey.present ? data.monthKey.value : this.monthKey,
      weekIndex: data.weekIndex.present ? data.weekIndex.value : this.weekIndex,
      body: data.body.present ? data.body.value : this.body,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeekPlanText(')
          ..write('monthKey: $monthKey, ')
          ..write('weekIndex: $weekIndex, ')
          ..write('body: $body')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(monthKey, weekIndex, body);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeekPlanText &&
          other.monthKey == this.monthKey &&
          other.weekIndex == this.weekIndex &&
          other.body == this.body);
}

class WeekPlanTextsCompanion extends UpdateCompanion<WeekPlanText> {
  final Value<int> monthKey;
  final Value<int> weekIndex;
  final Value<String> body;
  final Value<int> rowid;
  const WeekPlanTextsCompanion({
    this.monthKey = const Value.absent(),
    this.weekIndex = const Value.absent(),
    this.body = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeekPlanTextsCompanion.insert({
    required int monthKey,
    required int weekIndex,
    required String body,
    this.rowid = const Value.absent(),
  }) : monthKey = Value(monthKey),
       weekIndex = Value(weekIndex),
       body = Value(body);
  static Insertable<WeekPlanText> custom({
    Expression<int>? monthKey,
    Expression<int>? weekIndex,
    Expression<String>? body,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (monthKey != null) 'month_key': monthKey,
      if (weekIndex != null) 'week_index': weekIndex,
      if (body != null) 'text': body,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeekPlanTextsCompanion copyWith({
    Value<int>? monthKey,
    Value<int>? weekIndex,
    Value<String>? body,
    Value<int>? rowid,
  }) {
    return WeekPlanTextsCompanion(
      monthKey: monthKey ?? this.monthKey,
      weekIndex: weekIndex ?? this.weekIndex,
      body: body ?? this.body,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (monthKey.present) {
      map['month_key'] = Variable<int>(monthKey.value);
    }
    if (weekIndex.present) {
      map['week_index'] = Variable<int>(weekIndex.value);
    }
    if (body.present) {
      map['text'] = Variable<String>(body.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeekPlanTextsCompanion(')
          ..write('monthKey: $monthKey, ')
          ..write('weekIndex: $weekIndex, ')
          ..write('body: $body, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChallengesTable extends Challenges
    with TableInfo<$ChallengesTable, Challenge> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChallengesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _monthKeyMeta = const VerificationMeta(
    'monthKey',
  );
  @override
  late final GeneratedColumn<int> monthKey = GeneratedColumn<int>(
    'month_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, monthKey, title, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'challenges';
  @override
  VerificationContext validateIntegrity(
    Insertable<Challenge> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('month_key')) {
      context.handle(
        _monthKeyMeta,
        monthKey.isAcceptableOrUnknown(data['month_key']!, _monthKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_monthKeyMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Challenge map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Challenge(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      monthKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month_key'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $ChallengesTable createAlias(String alias) {
    return $ChallengesTable(attachedDatabase, alias);
  }
}

class Challenge extends DataClass implements Insertable<Challenge> {
  final int id;
  final int monthKey;
  final String title;
  final int sortOrder;
  const Challenge({
    required this.id,
    required this.monthKey,
    required this.title,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['month_key'] = Variable<int>(monthKey);
    map['title'] = Variable<String>(title);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  ChallengesCompanion toCompanion(bool nullToAbsent) {
    return ChallengesCompanion(
      id: Value(id),
      monthKey: Value(monthKey),
      title: Value(title),
      sortOrder: Value(sortOrder),
    );
  }

  factory Challenge.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Challenge(
      id: serializer.fromJson<int>(json['id']),
      monthKey: serializer.fromJson<int>(json['monthKey']),
      title: serializer.fromJson<String>(json['title']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'monthKey': serializer.toJson<int>(monthKey),
      'title': serializer.toJson<String>(title),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  Challenge copyWith({int? id, int? monthKey, String? title, int? sortOrder}) =>
      Challenge(
        id: id ?? this.id,
        monthKey: monthKey ?? this.monthKey,
        title: title ?? this.title,
        sortOrder: sortOrder ?? this.sortOrder,
      );
  Challenge copyWithCompanion(ChallengesCompanion data) {
    return Challenge(
      id: data.id.present ? data.id.value : this.id,
      monthKey: data.monthKey.present ? data.monthKey.value : this.monthKey,
      title: data.title.present ? data.title.value : this.title,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Challenge(')
          ..write('id: $id, ')
          ..write('monthKey: $monthKey, ')
          ..write('title: $title, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, monthKey, title, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Challenge &&
          other.id == this.id &&
          other.monthKey == this.monthKey &&
          other.title == this.title &&
          other.sortOrder == this.sortOrder);
}

class ChallengesCompanion extends UpdateCompanion<Challenge> {
  final Value<int> id;
  final Value<int> monthKey;
  final Value<String> title;
  final Value<int> sortOrder;
  const ChallengesCompanion({
    this.id = const Value.absent(),
    this.monthKey = const Value.absent(),
    this.title = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  ChallengesCompanion.insert({
    this.id = const Value.absent(),
    required int monthKey,
    required String title,
    this.sortOrder = const Value.absent(),
  }) : monthKey = Value(monthKey),
       title = Value(title);
  static Insertable<Challenge> custom({
    Expression<int>? id,
    Expression<int>? monthKey,
    Expression<String>? title,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monthKey != null) 'month_key': monthKey,
      if (title != null) 'title': title,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  ChallengesCompanion copyWith({
    Value<int>? id,
    Value<int>? monthKey,
    Value<String>? title,
    Value<int>? sortOrder,
  }) {
    return ChallengesCompanion(
      id: id ?? this.id,
      monthKey: monthKey ?? this.monthKey,
      title: title ?? this.title,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (monthKey.present) {
      map['month_key'] = Variable<int>(monthKey.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChallengesCompanion(')
          ..write('id: $id, ')
          ..write('monthKey: $monthKey, ')
          ..write('title: $title, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $ChallengeChecksTable extends ChallengeChecks
    with TableInfo<$ChallengeChecksTable, ChallengeCheck> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChallengeChecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _challengeIdMeta = const VerificationMeta(
    'challengeId',
  );
  @override
  late final GeneratedColumn<int> challengeId = GeneratedColumn<int>(
    'challenge_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES challenges (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<int> dateKey = GeneratedColumn<int>(
    'date_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [challengeId, dateKey];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'challenge_checks';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChallengeCheck> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('challenge_id')) {
      context.handle(
        _challengeIdMeta,
        challengeId.isAcceptableOrUnknown(
          data['challenge_id']!,
          _challengeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_challengeIdMeta);
    }
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {challengeId, dateKey};
  @override
  ChallengeCheck map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChallengeCheck(
      challengeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}challenge_id'],
      )!,
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date_key'],
      )!,
    );
  }

  @override
  $ChallengeChecksTable createAlias(String alias) {
    return $ChallengeChecksTable(attachedDatabase, alias);
  }
}

class ChallengeCheck extends DataClass implements Insertable<ChallengeCheck> {
  final int challengeId;
  final int dateKey;
  const ChallengeCheck({required this.challengeId, required this.dateKey});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['challenge_id'] = Variable<int>(challengeId);
    map['date_key'] = Variable<int>(dateKey);
    return map;
  }

  ChallengeChecksCompanion toCompanion(bool nullToAbsent) {
    return ChallengeChecksCompanion(
      challengeId: Value(challengeId),
      dateKey: Value(dateKey),
    );
  }

  factory ChallengeCheck.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChallengeCheck(
      challengeId: serializer.fromJson<int>(json['challengeId']),
      dateKey: serializer.fromJson<int>(json['dateKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'challengeId': serializer.toJson<int>(challengeId),
      'dateKey': serializer.toJson<int>(dateKey),
    };
  }

  ChallengeCheck copyWith({int? challengeId, int? dateKey}) => ChallengeCheck(
    challengeId: challengeId ?? this.challengeId,
    dateKey: dateKey ?? this.dateKey,
  );
  ChallengeCheck copyWithCompanion(ChallengeChecksCompanion data) {
    return ChallengeCheck(
      challengeId: data.challengeId.present
          ? data.challengeId.value
          : this.challengeId,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChallengeCheck(')
          ..write('challengeId: $challengeId, ')
          ..write('dateKey: $dateKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(challengeId, dateKey);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChallengeCheck &&
          other.challengeId == this.challengeId &&
          other.dateKey == this.dateKey);
}

class ChallengeChecksCompanion extends UpdateCompanion<ChallengeCheck> {
  final Value<int> challengeId;
  final Value<int> dateKey;
  final Value<int> rowid;
  const ChallengeChecksCompanion({
    this.challengeId = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChallengeChecksCompanion.insert({
    required int challengeId,
    required int dateKey,
    this.rowid = const Value.absent(),
  }) : challengeId = Value(challengeId),
       dateKey = Value(dateKey);
  static Insertable<ChallengeCheck> custom({
    Expression<int>? challengeId,
    Expression<int>? dateKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (challengeId != null) 'challenge_id': challengeId,
      if (dateKey != null) 'date_key': dateKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChallengeChecksCompanion copyWith({
    Value<int>? challengeId,
    Value<int>? dateKey,
    Value<int>? rowid,
  }) {
    return ChallengeChecksCompanion(
      challengeId: challengeId ?? this.challengeId,
      dateKey: dateKey ?? this.dateKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (challengeId.present) {
      map['challenge_id'] = Variable<int>(challengeId.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<int>(dateKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChallengeChecksCompanion(')
          ..write('challengeId: $challengeId, ')
          ..write('dateKey: $dateKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CalendarNotesTable extends CalendarNotes
    with TableInfo<$CalendarNotesTable, CalendarNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalendarNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<int> dateKey = GeneratedColumn<int>(
    'date_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    check: () => kind.isIn(const ['memo', 'event']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startAtMeta = const VerificationMeta(
    'startAt',
  );
  @override
  late final GeneratedColumn<int> startAt = GeneratedColumn<int>(
    'start_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endAtMeta = const VerificationMeta('endAt');
  @override
  late final GeneratedColumn<int> endAt = GeneratedColumn<int>(
    'end_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dateKey,
    kind,
    body,
    startAt,
    endAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calendar_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<CalendarNote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['text']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('start_at')) {
      context.handle(
        _startAtMeta,
        startAt.isAcceptableOrUnknown(data['start_at']!, _startAtMeta),
      );
    }
    if (data.containsKey('end_at')) {
      context.handle(
        _endAtMeta,
        endAt.isAcceptableOrUnknown(data['end_at']!, _endAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CalendarNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CalendarNote(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date_key'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      startAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_at'],
      ),
      endAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_at'],
      ),
    );
  }

  @override
  $CalendarNotesTable createAlias(String alias) {
    return $CalendarNotesTable(attachedDatabase, alias);
  }
}

class CalendarNote extends DataClass implements Insertable<CalendarNote> {
  final int id;
  final int dateKey;
  final String kind;
  final String body;
  final int? startAt;
  final int? endAt;
  const CalendarNote({
    required this.id,
    required this.dateKey,
    required this.kind,
    required this.body,
    this.startAt,
    this.endAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date_key'] = Variable<int>(dateKey);
    map['kind'] = Variable<String>(kind);
    map['text'] = Variable<String>(body);
    if (!nullToAbsent || startAt != null) {
      map['start_at'] = Variable<int>(startAt);
    }
    if (!nullToAbsent || endAt != null) {
      map['end_at'] = Variable<int>(endAt);
    }
    return map;
  }

  CalendarNotesCompanion toCompanion(bool nullToAbsent) {
    return CalendarNotesCompanion(
      id: Value(id),
      dateKey: Value(dateKey),
      kind: Value(kind),
      body: Value(body),
      startAt: startAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startAt),
      endAt: endAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endAt),
    );
  }

  factory CalendarNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CalendarNote(
      id: serializer.fromJson<int>(json['id']),
      dateKey: serializer.fromJson<int>(json['dateKey']),
      kind: serializer.fromJson<String>(json['kind']),
      body: serializer.fromJson<String>(json['body']),
      startAt: serializer.fromJson<int?>(json['startAt']),
      endAt: serializer.fromJson<int?>(json['endAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dateKey': serializer.toJson<int>(dateKey),
      'kind': serializer.toJson<String>(kind),
      'body': serializer.toJson<String>(body),
      'startAt': serializer.toJson<int?>(startAt),
      'endAt': serializer.toJson<int?>(endAt),
    };
  }

  CalendarNote copyWith({
    int? id,
    int? dateKey,
    String? kind,
    String? body,
    Value<int?> startAt = const Value.absent(),
    Value<int?> endAt = const Value.absent(),
  }) => CalendarNote(
    id: id ?? this.id,
    dateKey: dateKey ?? this.dateKey,
    kind: kind ?? this.kind,
    body: body ?? this.body,
    startAt: startAt.present ? startAt.value : this.startAt,
    endAt: endAt.present ? endAt.value : this.endAt,
  );
  CalendarNote copyWithCompanion(CalendarNotesCompanion data) {
    return CalendarNote(
      id: data.id.present ? data.id.value : this.id,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      kind: data.kind.present ? data.kind.value : this.kind,
      body: data.body.present ? data.body.value : this.body,
      startAt: data.startAt.present ? data.startAt.value : this.startAt,
      endAt: data.endAt.present ? data.endAt.value : this.endAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CalendarNote(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, dateKey, kind, body, startAt, endAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CalendarNote &&
          other.id == this.id &&
          other.dateKey == this.dateKey &&
          other.kind == this.kind &&
          other.body == this.body &&
          other.startAt == this.startAt &&
          other.endAt == this.endAt);
}

class CalendarNotesCompanion extends UpdateCompanion<CalendarNote> {
  final Value<int> id;
  final Value<int> dateKey;
  final Value<String> kind;
  final Value<String> body;
  final Value<int?> startAt;
  final Value<int?> endAt;
  const CalendarNotesCompanion({
    this.id = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.kind = const Value.absent(),
    this.body = const Value.absent(),
    this.startAt = const Value.absent(),
    this.endAt = const Value.absent(),
  });
  CalendarNotesCompanion.insert({
    this.id = const Value.absent(),
    required int dateKey,
    required String kind,
    required String body,
    this.startAt = const Value.absent(),
    this.endAt = const Value.absent(),
  }) : dateKey = Value(dateKey),
       kind = Value(kind),
       body = Value(body);
  static Insertable<CalendarNote> custom({
    Expression<int>? id,
    Expression<int>? dateKey,
    Expression<String>? kind,
    Expression<String>? body,
    Expression<int>? startAt,
    Expression<int>? endAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dateKey != null) 'date_key': dateKey,
      if (kind != null) 'kind': kind,
      if (body != null) 'text': body,
      if (startAt != null) 'start_at': startAt,
      if (endAt != null) 'end_at': endAt,
    });
  }

  CalendarNotesCompanion copyWith({
    Value<int>? id,
    Value<int>? dateKey,
    Value<String>? kind,
    Value<String>? body,
    Value<int?>? startAt,
    Value<int?>? endAt,
  }) {
    return CalendarNotesCompanion(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      kind: kind ?? this.kind,
      body: body ?? this.body,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<int>(dateKey.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (body.present) {
      map['text'] = Variable<String>(body.value);
    }
    if (startAt.present) {
      map['start_at'] = Variable<int>(startAt.value);
    }
    if (endAt.present) {
      map['end_at'] = Variable<int>(endAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalendarNotesCompanion(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt')
          ..write(')'))
        .toString();
  }
}

class $WeeksTable extends Weeks with TableInfo<$WeeksTable, Week> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeeksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _weekKeyMeta = const VerificationMeta(
    'weekKey',
  );
  @override
  late final GeneratedColumn<int> weekKey = GeneratedColumn<int>(
    'week_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _monthKeyMeta = const VerificationMeta(
    'monthKey',
  );
  @override
  late final GeneratedColumn<int> monthKey = GeneratedColumn<int>(
    'month_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekIndexMeta = const VerificationMeta(
    'weekIndex',
  );
  @override
  late final GeneratedColumn<int> weekIndex = GeneratedColumn<int>(
    'week_index',
    aliasedName,
    false,
    check: () => ComparableExpr(weekIndex).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weeklyFocusMeta = const VerificationMeta(
    'weeklyFocus',
  );
  @override
  late final GeneratedColumn<String> weeklyFocus = GeneratedColumn<String>(
    'weekly_focus',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetValueMeta = const VerificationMeta(
    'targetValue',
  );
  @override
  late final GeneratedColumn<double> targetValue = GeneratedColumn<double>(
    'target_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resultValueMeta = const VerificationMeta(
    'resultValue',
  );
  @override
  late final GeneratedColumn<double> resultValue = GeneratedColumn<double>(
    'result_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  @override
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
    'memo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _freeMemoMeta = const VerificationMeta(
    'freeMemo',
  );
  @override
  late final GeneratedColumn<String> freeMemo = GeneratedColumn<String>(
    'free_memo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetFocusMinutesMeta =
      const VerificationMeta('targetFocusMinutes');
  @override
  late final GeneratedColumn<int> targetFocusMinutes = GeneratedColumn<int>(
    'target_focus_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wasteLimitMinutesMeta = const VerificationMeta(
    'wasteLimitMinutes',
  );
  @override
  late final GeneratedColumn<int> wasteLimitMinutes = GeneratedColumn<int>(
    'waste_limit_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    weekKey,
    monthKey,
    weekIndex,
    weeklyFocus,
    targetValue,
    unit,
    resultValue,
    memo,
    freeMemo,
    targetFocusMinutes,
    wasteLimitMinutes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weeks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Week> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('week_key')) {
      context.handle(
        _weekKeyMeta,
        weekKey.isAcceptableOrUnknown(data['week_key']!, _weekKeyMeta),
      );
    }
    if (data.containsKey('month_key')) {
      context.handle(
        _monthKeyMeta,
        monthKey.isAcceptableOrUnknown(data['month_key']!, _monthKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_monthKeyMeta);
    }
    if (data.containsKey('week_index')) {
      context.handle(
        _weekIndexMeta,
        weekIndex.isAcceptableOrUnknown(data['week_index']!, _weekIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_weekIndexMeta);
    }
    if (data.containsKey('weekly_focus')) {
      context.handle(
        _weeklyFocusMeta,
        weeklyFocus.isAcceptableOrUnknown(
          data['weekly_focus']!,
          _weeklyFocusMeta,
        ),
      );
    }
    if (data.containsKey('target_value')) {
      context.handle(
        _targetValueMeta,
        targetValue.isAcceptableOrUnknown(
          data['target_value']!,
          _targetValueMeta,
        ),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('result_value')) {
      context.handle(
        _resultValueMeta,
        resultValue.isAcceptableOrUnknown(
          data['result_value']!,
          _resultValueMeta,
        ),
      );
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
      );
    }
    if (data.containsKey('free_memo')) {
      context.handle(
        _freeMemoMeta,
        freeMemo.isAcceptableOrUnknown(data['free_memo']!, _freeMemoMeta),
      );
    }
    if (data.containsKey('target_focus_minutes')) {
      context.handle(
        _targetFocusMinutesMeta,
        targetFocusMinutes.isAcceptableOrUnknown(
          data['target_focus_minutes']!,
          _targetFocusMinutesMeta,
        ),
      );
    }
    if (data.containsKey('waste_limit_minutes')) {
      context.handle(
        _wasteLimitMinutesMeta,
        wasteLimitMinutes.isAcceptableOrUnknown(
          data['waste_limit_minutes']!,
          _wasteLimitMinutesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {weekKey};
  @override
  Week map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Week(
      weekKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_key'],
      )!,
      monthKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month_key'],
      )!,
      weekIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_index'],
      )!,
      weeklyFocus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weekly_focus'],
      ),
      targetValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_value'],
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      resultValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}result_value'],
      ),
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo'],
      ),
      freeMemo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}free_memo'],
      ),
      targetFocusMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_focus_minutes'],
      ),
      wasteLimitMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}waste_limit_minutes'],
      ),
    );
  }

  @override
  $WeeksTable createAlias(String alias) {
    return $WeeksTable(attachedDatabase, alias);
  }
}

class Week extends DataClass implements Insertable<Week> {
  final int weekKey;
  final int monthKey;
  final int weekIndex;
  final String? weeklyFocus;
  final double? targetValue;
  final String? unit;
  final double? resultValue;
  final String? memo;
  final String? freeMemo;
  final int? targetFocusMinutes;
  final int? wasteLimitMinutes;
  const Week({
    required this.weekKey,
    required this.monthKey,
    required this.weekIndex,
    this.weeklyFocus,
    this.targetValue,
    this.unit,
    this.resultValue,
    this.memo,
    this.freeMemo,
    this.targetFocusMinutes,
    this.wasteLimitMinutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['week_key'] = Variable<int>(weekKey);
    map['month_key'] = Variable<int>(monthKey);
    map['week_index'] = Variable<int>(weekIndex);
    if (!nullToAbsent || weeklyFocus != null) {
      map['weekly_focus'] = Variable<String>(weeklyFocus);
    }
    if (!nullToAbsent || targetValue != null) {
      map['target_value'] = Variable<double>(targetValue);
    }
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || resultValue != null) {
      map['result_value'] = Variable<double>(resultValue);
    }
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    if (!nullToAbsent || freeMemo != null) {
      map['free_memo'] = Variable<String>(freeMemo);
    }
    if (!nullToAbsent || targetFocusMinutes != null) {
      map['target_focus_minutes'] = Variable<int>(targetFocusMinutes);
    }
    if (!nullToAbsent || wasteLimitMinutes != null) {
      map['waste_limit_minutes'] = Variable<int>(wasteLimitMinutes);
    }
    return map;
  }

  WeeksCompanion toCompanion(bool nullToAbsent) {
    return WeeksCompanion(
      weekKey: Value(weekKey),
      monthKey: Value(monthKey),
      weekIndex: Value(weekIndex),
      weeklyFocus: weeklyFocus == null && nullToAbsent
          ? const Value.absent()
          : Value(weeklyFocus),
      targetValue: targetValue == null && nullToAbsent
          ? const Value.absent()
          : Value(targetValue),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      resultValue: resultValue == null && nullToAbsent
          ? const Value.absent()
          : Value(resultValue),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
      freeMemo: freeMemo == null && nullToAbsent
          ? const Value.absent()
          : Value(freeMemo),
      targetFocusMinutes: targetFocusMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(targetFocusMinutes),
      wasteLimitMinutes: wasteLimitMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(wasteLimitMinutes),
    );
  }

  factory Week.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Week(
      weekKey: serializer.fromJson<int>(json['weekKey']),
      monthKey: serializer.fromJson<int>(json['monthKey']),
      weekIndex: serializer.fromJson<int>(json['weekIndex']),
      weeklyFocus: serializer.fromJson<String?>(json['weeklyFocus']),
      targetValue: serializer.fromJson<double?>(json['targetValue']),
      unit: serializer.fromJson<String?>(json['unit']),
      resultValue: serializer.fromJson<double?>(json['resultValue']),
      memo: serializer.fromJson<String?>(json['memo']),
      freeMemo: serializer.fromJson<String?>(json['freeMemo']),
      targetFocusMinutes: serializer.fromJson<int?>(json['targetFocusMinutes']),
      wasteLimitMinutes: serializer.fromJson<int?>(json['wasteLimitMinutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'weekKey': serializer.toJson<int>(weekKey),
      'monthKey': serializer.toJson<int>(monthKey),
      'weekIndex': serializer.toJson<int>(weekIndex),
      'weeklyFocus': serializer.toJson<String?>(weeklyFocus),
      'targetValue': serializer.toJson<double?>(targetValue),
      'unit': serializer.toJson<String?>(unit),
      'resultValue': serializer.toJson<double?>(resultValue),
      'memo': serializer.toJson<String?>(memo),
      'freeMemo': serializer.toJson<String?>(freeMemo),
      'targetFocusMinutes': serializer.toJson<int?>(targetFocusMinutes),
      'wasteLimitMinutes': serializer.toJson<int?>(wasteLimitMinutes),
    };
  }

  Week copyWith({
    int? weekKey,
    int? monthKey,
    int? weekIndex,
    Value<String?> weeklyFocus = const Value.absent(),
    Value<double?> targetValue = const Value.absent(),
    Value<String?> unit = const Value.absent(),
    Value<double?> resultValue = const Value.absent(),
    Value<String?> memo = const Value.absent(),
    Value<String?> freeMemo = const Value.absent(),
    Value<int?> targetFocusMinutes = const Value.absent(),
    Value<int?> wasteLimitMinutes = const Value.absent(),
  }) => Week(
    weekKey: weekKey ?? this.weekKey,
    monthKey: monthKey ?? this.monthKey,
    weekIndex: weekIndex ?? this.weekIndex,
    weeklyFocus: weeklyFocus.present ? weeklyFocus.value : this.weeklyFocus,
    targetValue: targetValue.present ? targetValue.value : this.targetValue,
    unit: unit.present ? unit.value : this.unit,
    resultValue: resultValue.present ? resultValue.value : this.resultValue,
    memo: memo.present ? memo.value : this.memo,
    freeMemo: freeMemo.present ? freeMemo.value : this.freeMemo,
    targetFocusMinutes: targetFocusMinutes.present
        ? targetFocusMinutes.value
        : this.targetFocusMinutes,
    wasteLimitMinutes: wasteLimitMinutes.present
        ? wasteLimitMinutes.value
        : this.wasteLimitMinutes,
  );
  Week copyWithCompanion(WeeksCompanion data) {
    return Week(
      weekKey: data.weekKey.present ? data.weekKey.value : this.weekKey,
      monthKey: data.monthKey.present ? data.monthKey.value : this.monthKey,
      weekIndex: data.weekIndex.present ? data.weekIndex.value : this.weekIndex,
      weeklyFocus: data.weeklyFocus.present
          ? data.weeklyFocus.value
          : this.weeklyFocus,
      targetValue: data.targetValue.present
          ? data.targetValue.value
          : this.targetValue,
      unit: data.unit.present ? data.unit.value : this.unit,
      resultValue: data.resultValue.present
          ? data.resultValue.value
          : this.resultValue,
      memo: data.memo.present ? data.memo.value : this.memo,
      freeMemo: data.freeMemo.present ? data.freeMemo.value : this.freeMemo,
      targetFocusMinutes: data.targetFocusMinutes.present
          ? data.targetFocusMinutes.value
          : this.targetFocusMinutes,
      wasteLimitMinutes: data.wasteLimitMinutes.present
          ? data.wasteLimitMinutes.value
          : this.wasteLimitMinutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Week(')
          ..write('weekKey: $weekKey, ')
          ..write('monthKey: $monthKey, ')
          ..write('weekIndex: $weekIndex, ')
          ..write('weeklyFocus: $weeklyFocus, ')
          ..write('targetValue: $targetValue, ')
          ..write('unit: $unit, ')
          ..write('resultValue: $resultValue, ')
          ..write('memo: $memo, ')
          ..write('freeMemo: $freeMemo, ')
          ..write('targetFocusMinutes: $targetFocusMinutes, ')
          ..write('wasteLimitMinutes: $wasteLimitMinutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    weekKey,
    monthKey,
    weekIndex,
    weeklyFocus,
    targetValue,
    unit,
    resultValue,
    memo,
    freeMemo,
    targetFocusMinutes,
    wasteLimitMinutes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Week &&
          other.weekKey == this.weekKey &&
          other.monthKey == this.monthKey &&
          other.weekIndex == this.weekIndex &&
          other.weeklyFocus == this.weeklyFocus &&
          other.targetValue == this.targetValue &&
          other.unit == this.unit &&
          other.resultValue == this.resultValue &&
          other.memo == this.memo &&
          other.freeMemo == this.freeMemo &&
          other.targetFocusMinutes == this.targetFocusMinutes &&
          other.wasteLimitMinutes == this.wasteLimitMinutes);
}

class WeeksCompanion extends UpdateCompanion<Week> {
  final Value<int> weekKey;
  final Value<int> monthKey;
  final Value<int> weekIndex;
  final Value<String?> weeklyFocus;
  final Value<double?> targetValue;
  final Value<String?> unit;
  final Value<double?> resultValue;
  final Value<String?> memo;
  final Value<String?> freeMemo;
  final Value<int?> targetFocusMinutes;
  final Value<int?> wasteLimitMinutes;
  const WeeksCompanion({
    this.weekKey = const Value.absent(),
    this.monthKey = const Value.absent(),
    this.weekIndex = const Value.absent(),
    this.weeklyFocus = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.unit = const Value.absent(),
    this.resultValue = const Value.absent(),
    this.memo = const Value.absent(),
    this.freeMemo = const Value.absent(),
    this.targetFocusMinutes = const Value.absent(),
    this.wasteLimitMinutes = const Value.absent(),
  });
  WeeksCompanion.insert({
    this.weekKey = const Value.absent(),
    required int monthKey,
    required int weekIndex,
    this.weeklyFocus = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.unit = const Value.absent(),
    this.resultValue = const Value.absent(),
    this.memo = const Value.absent(),
    this.freeMemo = const Value.absent(),
    this.targetFocusMinutes = const Value.absent(),
    this.wasteLimitMinutes = const Value.absent(),
  }) : monthKey = Value(monthKey),
       weekIndex = Value(weekIndex);
  static Insertable<Week> custom({
    Expression<int>? weekKey,
    Expression<int>? monthKey,
    Expression<int>? weekIndex,
    Expression<String>? weeklyFocus,
    Expression<double>? targetValue,
    Expression<String>? unit,
    Expression<double>? resultValue,
    Expression<String>? memo,
    Expression<String>? freeMemo,
    Expression<int>? targetFocusMinutes,
    Expression<int>? wasteLimitMinutes,
  }) {
    return RawValuesInsertable({
      if (weekKey != null) 'week_key': weekKey,
      if (monthKey != null) 'month_key': monthKey,
      if (weekIndex != null) 'week_index': weekIndex,
      if (weeklyFocus != null) 'weekly_focus': weeklyFocus,
      if (targetValue != null) 'target_value': targetValue,
      if (unit != null) 'unit': unit,
      if (resultValue != null) 'result_value': resultValue,
      if (memo != null) 'memo': memo,
      if (freeMemo != null) 'free_memo': freeMemo,
      if (targetFocusMinutes != null)
        'target_focus_minutes': targetFocusMinutes,
      if (wasteLimitMinutes != null) 'waste_limit_minutes': wasteLimitMinutes,
    });
  }

  WeeksCompanion copyWith({
    Value<int>? weekKey,
    Value<int>? monthKey,
    Value<int>? weekIndex,
    Value<String?>? weeklyFocus,
    Value<double?>? targetValue,
    Value<String?>? unit,
    Value<double?>? resultValue,
    Value<String?>? memo,
    Value<String?>? freeMemo,
    Value<int?>? targetFocusMinutes,
    Value<int?>? wasteLimitMinutes,
  }) {
    return WeeksCompanion(
      weekKey: weekKey ?? this.weekKey,
      monthKey: monthKey ?? this.monthKey,
      weekIndex: weekIndex ?? this.weekIndex,
      weeklyFocus: weeklyFocus ?? this.weeklyFocus,
      targetValue: targetValue ?? this.targetValue,
      unit: unit ?? this.unit,
      resultValue: resultValue ?? this.resultValue,
      memo: memo ?? this.memo,
      freeMemo: freeMemo ?? this.freeMemo,
      targetFocusMinutes: targetFocusMinutes ?? this.targetFocusMinutes,
      wasteLimitMinutes: wasteLimitMinutes ?? this.wasteLimitMinutes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (weekKey.present) {
      map['week_key'] = Variable<int>(weekKey.value);
    }
    if (monthKey.present) {
      map['month_key'] = Variable<int>(monthKey.value);
    }
    if (weekIndex.present) {
      map['week_index'] = Variable<int>(weekIndex.value);
    }
    if (weeklyFocus.present) {
      map['weekly_focus'] = Variable<String>(weeklyFocus.value);
    }
    if (targetValue.present) {
      map['target_value'] = Variable<double>(targetValue.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (resultValue.present) {
      map['result_value'] = Variable<double>(resultValue.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (freeMemo.present) {
      map['free_memo'] = Variable<String>(freeMemo.value);
    }
    if (targetFocusMinutes.present) {
      map['target_focus_minutes'] = Variable<int>(targetFocusMinutes.value);
    }
    if (wasteLimitMinutes.present) {
      map['waste_limit_minutes'] = Variable<int>(wasteLimitMinutes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeeksCompanion(')
          ..write('weekKey: $weekKey, ')
          ..write('monthKey: $monthKey, ')
          ..write('weekIndex: $weekIndex, ')
          ..write('weeklyFocus: $weeklyFocus, ')
          ..write('targetValue: $targetValue, ')
          ..write('unit: $unit, ')
          ..write('resultValue: $resultValue, ')
          ..write('memo: $memo, ')
          ..write('freeMemo: $freeMemo, ')
          ..write('targetFocusMinutes: $targetFocusMinutes, ')
          ..write('wasteLimitMinutes: $wasteLimitMinutes')
          ..write(')'))
        .toString();
  }
}

class $TimeTrackerReviewsTable extends TimeTrackerReviews
    with TableInfo<$TimeTrackerReviewsTable, TimeTrackerReview> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimeTrackerReviewsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _weekKeyMeta = const VerificationMeta(
    'weekKey',
  );
  @override
  late final GeneratedColumn<int> weekKey = GeneratedColumn<int>(
    'week_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _focusNoteMeta = const VerificationMeta(
    'focusNote',
  );
  @override
  late final GeneratedColumn<String> focusNote = GeneratedColumn<String>(
    'focus_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wasteReasonMeta = const VerificationMeta(
    'wasteReason',
  );
  @override
  late final GeneratedColumn<String> wasteReason = GeneratedColumn<String>(
    'waste_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _envMeta = const VerificationMeta('env');
  @override
  late final GeneratedColumn<String> env = GeneratedColumn<String>(
    'env',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _peakHourMeta = const VerificationMeta(
    'peakHour',
  );
  @override
  late final GeneratedColumn<String> peakHour = GeneratedColumn<String>(
    'peak_hour',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _personMeta = const VerificationMeta('person');
  @override
  late final GeneratedColumn<String> person = GeneratedColumn<String>(
    'person',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediumMeta = const VerificationMeta('medium');
  @override
  late final GeneratedColumn<String> medium = GeneratedColumn<String>(
    'medium',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emotionMeta = const VerificationMeta(
    'emotion',
  );
  @override
  late final GeneratedColumn<String> emotion = GeneratedColumn<String>(
    'emotion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fixEnvMeta = const VerificationMeta('fixEnv');
  @override
  late final GeneratedColumn<String> fixEnv = GeneratedColumn<String>(
    'fix_env',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fixTimeMeta = const VerificationMeta(
    'fixTime',
  );
  @override
  late final GeneratedColumn<String> fixTime = GeneratedColumn<String>(
    'fix_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fixPersonMeta = const VerificationMeta(
    'fixPerson',
  );
  @override
  late final GeneratedColumn<String> fixPerson = GeneratedColumn<String>(
    'fix_person',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fixRemoveMeta = const VerificationMeta(
    'fixRemove',
  );
  @override
  late final GeneratedColumn<String> fixRemove = GeneratedColumn<String>(
    'fix_remove',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fixEmotionMeta = const VerificationMeta(
    'fixEmotion',
  );
  @override
  late final GeneratedColumn<String> fixEmotion = GeneratedColumn<String>(
    'fix_emotion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextWeekApplyMeta = const VerificationMeta(
    'nextWeekApply',
  );
  @override
  late final GeneratedColumn<String> nextWeekApply = GeneratedColumn<String>(
    'next_week_apply',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    weekKey,
    focusNote,
    wasteReason,
    env,
    peakHour,
    person,
    medium,
    emotion,
    fixEnv,
    fixTime,
    fixPerson,
    fixRemove,
    fixEmotion,
    nextWeekApply,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'time_tracker_reviews';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimeTrackerReview> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('week_key')) {
      context.handle(
        _weekKeyMeta,
        weekKey.isAcceptableOrUnknown(data['week_key']!, _weekKeyMeta),
      );
    }
    if (data.containsKey('focus_note')) {
      context.handle(
        _focusNoteMeta,
        focusNote.isAcceptableOrUnknown(data['focus_note']!, _focusNoteMeta),
      );
    }
    if (data.containsKey('waste_reason')) {
      context.handle(
        _wasteReasonMeta,
        wasteReason.isAcceptableOrUnknown(
          data['waste_reason']!,
          _wasteReasonMeta,
        ),
      );
    }
    if (data.containsKey('env')) {
      context.handle(
        _envMeta,
        env.isAcceptableOrUnknown(data['env']!, _envMeta),
      );
    }
    if (data.containsKey('peak_hour')) {
      context.handle(
        _peakHourMeta,
        peakHour.isAcceptableOrUnknown(data['peak_hour']!, _peakHourMeta),
      );
    }
    if (data.containsKey('person')) {
      context.handle(
        _personMeta,
        person.isAcceptableOrUnknown(data['person']!, _personMeta),
      );
    }
    if (data.containsKey('medium')) {
      context.handle(
        _mediumMeta,
        medium.isAcceptableOrUnknown(data['medium']!, _mediumMeta),
      );
    }
    if (data.containsKey('emotion')) {
      context.handle(
        _emotionMeta,
        emotion.isAcceptableOrUnknown(data['emotion']!, _emotionMeta),
      );
    }
    if (data.containsKey('fix_env')) {
      context.handle(
        _fixEnvMeta,
        fixEnv.isAcceptableOrUnknown(data['fix_env']!, _fixEnvMeta),
      );
    }
    if (data.containsKey('fix_time')) {
      context.handle(
        _fixTimeMeta,
        fixTime.isAcceptableOrUnknown(data['fix_time']!, _fixTimeMeta),
      );
    }
    if (data.containsKey('fix_person')) {
      context.handle(
        _fixPersonMeta,
        fixPerson.isAcceptableOrUnknown(data['fix_person']!, _fixPersonMeta),
      );
    }
    if (data.containsKey('fix_remove')) {
      context.handle(
        _fixRemoveMeta,
        fixRemove.isAcceptableOrUnknown(data['fix_remove']!, _fixRemoveMeta),
      );
    }
    if (data.containsKey('fix_emotion')) {
      context.handle(
        _fixEmotionMeta,
        fixEmotion.isAcceptableOrUnknown(data['fix_emotion']!, _fixEmotionMeta),
      );
    }
    if (data.containsKey('next_week_apply')) {
      context.handle(
        _nextWeekApplyMeta,
        nextWeekApply.isAcceptableOrUnknown(
          data['next_week_apply']!,
          _nextWeekApplyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {weekKey};
  @override
  TimeTrackerReview map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimeTrackerReview(
      weekKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_key'],
      )!,
      focusNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}focus_note'],
      ),
      wasteReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}waste_reason'],
      ),
      env: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}env'],
      ),
      peakHour: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}peak_hour'],
      ),
      person: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person'],
      ),
      medium: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medium'],
      ),
      emotion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emotion'],
      ),
      fixEnv: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fix_env'],
      ),
      fixTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fix_time'],
      ),
      fixPerson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fix_person'],
      ),
      fixRemove: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fix_remove'],
      ),
      fixEmotion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fix_emotion'],
      ),
      nextWeekApply: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_week_apply'],
      ),
    );
  }

  @override
  $TimeTrackerReviewsTable createAlias(String alias) {
    return $TimeTrackerReviewsTable(attachedDatabase, alias);
  }
}

class TimeTrackerReview extends DataClass
    implements Insertable<TimeTrackerReview> {
  final int weekKey;
  final String? focusNote;
  final String? wasteReason;
  final String? env;
  final String? peakHour;
  final String? person;
  final String? medium;
  final String? emotion;
  final String? fixEnv;
  final String? fixTime;
  final String? fixPerson;
  final String? fixRemove;
  final String? fixEmotion;
  final String? nextWeekApply;
  const TimeTrackerReview({
    required this.weekKey,
    this.focusNote,
    this.wasteReason,
    this.env,
    this.peakHour,
    this.person,
    this.medium,
    this.emotion,
    this.fixEnv,
    this.fixTime,
    this.fixPerson,
    this.fixRemove,
    this.fixEmotion,
    this.nextWeekApply,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['week_key'] = Variable<int>(weekKey);
    if (!nullToAbsent || focusNote != null) {
      map['focus_note'] = Variable<String>(focusNote);
    }
    if (!nullToAbsent || wasteReason != null) {
      map['waste_reason'] = Variable<String>(wasteReason);
    }
    if (!nullToAbsent || env != null) {
      map['env'] = Variable<String>(env);
    }
    if (!nullToAbsent || peakHour != null) {
      map['peak_hour'] = Variable<String>(peakHour);
    }
    if (!nullToAbsent || person != null) {
      map['person'] = Variable<String>(person);
    }
    if (!nullToAbsent || medium != null) {
      map['medium'] = Variable<String>(medium);
    }
    if (!nullToAbsent || emotion != null) {
      map['emotion'] = Variable<String>(emotion);
    }
    if (!nullToAbsent || fixEnv != null) {
      map['fix_env'] = Variable<String>(fixEnv);
    }
    if (!nullToAbsent || fixTime != null) {
      map['fix_time'] = Variable<String>(fixTime);
    }
    if (!nullToAbsent || fixPerson != null) {
      map['fix_person'] = Variable<String>(fixPerson);
    }
    if (!nullToAbsent || fixRemove != null) {
      map['fix_remove'] = Variable<String>(fixRemove);
    }
    if (!nullToAbsent || fixEmotion != null) {
      map['fix_emotion'] = Variable<String>(fixEmotion);
    }
    if (!nullToAbsent || nextWeekApply != null) {
      map['next_week_apply'] = Variable<String>(nextWeekApply);
    }
    return map;
  }

  TimeTrackerReviewsCompanion toCompanion(bool nullToAbsent) {
    return TimeTrackerReviewsCompanion(
      weekKey: Value(weekKey),
      focusNote: focusNote == null && nullToAbsent
          ? const Value.absent()
          : Value(focusNote),
      wasteReason: wasteReason == null && nullToAbsent
          ? const Value.absent()
          : Value(wasteReason),
      env: env == null && nullToAbsent ? const Value.absent() : Value(env),
      peakHour: peakHour == null && nullToAbsent
          ? const Value.absent()
          : Value(peakHour),
      person: person == null && nullToAbsent
          ? const Value.absent()
          : Value(person),
      medium: medium == null && nullToAbsent
          ? const Value.absent()
          : Value(medium),
      emotion: emotion == null && nullToAbsent
          ? const Value.absent()
          : Value(emotion),
      fixEnv: fixEnv == null && nullToAbsent
          ? const Value.absent()
          : Value(fixEnv),
      fixTime: fixTime == null && nullToAbsent
          ? const Value.absent()
          : Value(fixTime),
      fixPerson: fixPerson == null && nullToAbsent
          ? const Value.absent()
          : Value(fixPerson),
      fixRemove: fixRemove == null && nullToAbsent
          ? const Value.absent()
          : Value(fixRemove),
      fixEmotion: fixEmotion == null && nullToAbsent
          ? const Value.absent()
          : Value(fixEmotion),
      nextWeekApply: nextWeekApply == null && nullToAbsent
          ? const Value.absent()
          : Value(nextWeekApply),
    );
  }

  factory TimeTrackerReview.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimeTrackerReview(
      weekKey: serializer.fromJson<int>(json['weekKey']),
      focusNote: serializer.fromJson<String?>(json['focusNote']),
      wasteReason: serializer.fromJson<String?>(json['wasteReason']),
      env: serializer.fromJson<String?>(json['env']),
      peakHour: serializer.fromJson<String?>(json['peakHour']),
      person: serializer.fromJson<String?>(json['person']),
      medium: serializer.fromJson<String?>(json['medium']),
      emotion: serializer.fromJson<String?>(json['emotion']),
      fixEnv: serializer.fromJson<String?>(json['fixEnv']),
      fixTime: serializer.fromJson<String?>(json['fixTime']),
      fixPerson: serializer.fromJson<String?>(json['fixPerson']),
      fixRemove: serializer.fromJson<String?>(json['fixRemove']),
      fixEmotion: serializer.fromJson<String?>(json['fixEmotion']),
      nextWeekApply: serializer.fromJson<String?>(json['nextWeekApply']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'weekKey': serializer.toJson<int>(weekKey),
      'focusNote': serializer.toJson<String?>(focusNote),
      'wasteReason': serializer.toJson<String?>(wasteReason),
      'env': serializer.toJson<String?>(env),
      'peakHour': serializer.toJson<String?>(peakHour),
      'person': serializer.toJson<String?>(person),
      'medium': serializer.toJson<String?>(medium),
      'emotion': serializer.toJson<String?>(emotion),
      'fixEnv': serializer.toJson<String?>(fixEnv),
      'fixTime': serializer.toJson<String?>(fixTime),
      'fixPerson': serializer.toJson<String?>(fixPerson),
      'fixRemove': serializer.toJson<String?>(fixRemove),
      'fixEmotion': serializer.toJson<String?>(fixEmotion),
      'nextWeekApply': serializer.toJson<String?>(nextWeekApply),
    };
  }

  TimeTrackerReview copyWith({
    int? weekKey,
    Value<String?> focusNote = const Value.absent(),
    Value<String?> wasteReason = const Value.absent(),
    Value<String?> env = const Value.absent(),
    Value<String?> peakHour = const Value.absent(),
    Value<String?> person = const Value.absent(),
    Value<String?> medium = const Value.absent(),
    Value<String?> emotion = const Value.absent(),
    Value<String?> fixEnv = const Value.absent(),
    Value<String?> fixTime = const Value.absent(),
    Value<String?> fixPerson = const Value.absent(),
    Value<String?> fixRemove = const Value.absent(),
    Value<String?> fixEmotion = const Value.absent(),
    Value<String?> nextWeekApply = const Value.absent(),
  }) => TimeTrackerReview(
    weekKey: weekKey ?? this.weekKey,
    focusNote: focusNote.present ? focusNote.value : this.focusNote,
    wasteReason: wasteReason.present ? wasteReason.value : this.wasteReason,
    env: env.present ? env.value : this.env,
    peakHour: peakHour.present ? peakHour.value : this.peakHour,
    person: person.present ? person.value : this.person,
    medium: medium.present ? medium.value : this.medium,
    emotion: emotion.present ? emotion.value : this.emotion,
    fixEnv: fixEnv.present ? fixEnv.value : this.fixEnv,
    fixTime: fixTime.present ? fixTime.value : this.fixTime,
    fixPerson: fixPerson.present ? fixPerson.value : this.fixPerson,
    fixRemove: fixRemove.present ? fixRemove.value : this.fixRemove,
    fixEmotion: fixEmotion.present ? fixEmotion.value : this.fixEmotion,
    nextWeekApply: nextWeekApply.present
        ? nextWeekApply.value
        : this.nextWeekApply,
  );
  TimeTrackerReview copyWithCompanion(TimeTrackerReviewsCompanion data) {
    return TimeTrackerReview(
      weekKey: data.weekKey.present ? data.weekKey.value : this.weekKey,
      focusNote: data.focusNote.present ? data.focusNote.value : this.focusNote,
      wasteReason: data.wasteReason.present
          ? data.wasteReason.value
          : this.wasteReason,
      env: data.env.present ? data.env.value : this.env,
      peakHour: data.peakHour.present ? data.peakHour.value : this.peakHour,
      person: data.person.present ? data.person.value : this.person,
      medium: data.medium.present ? data.medium.value : this.medium,
      emotion: data.emotion.present ? data.emotion.value : this.emotion,
      fixEnv: data.fixEnv.present ? data.fixEnv.value : this.fixEnv,
      fixTime: data.fixTime.present ? data.fixTime.value : this.fixTime,
      fixPerson: data.fixPerson.present ? data.fixPerson.value : this.fixPerson,
      fixRemove: data.fixRemove.present ? data.fixRemove.value : this.fixRemove,
      fixEmotion: data.fixEmotion.present
          ? data.fixEmotion.value
          : this.fixEmotion,
      nextWeekApply: data.nextWeekApply.present
          ? data.nextWeekApply.value
          : this.nextWeekApply,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimeTrackerReview(')
          ..write('weekKey: $weekKey, ')
          ..write('focusNote: $focusNote, ')
          ..write('wasteReason: $wasteReason, ')
          ..write('env: $env, ')
          ..write('peakHour: $peakHour, ')
          ..write('person: $person, ')
          ..write('medium: $medium, ')
          ..write('emotion: $emotion, ')
          ..write('fixEnv: $fixEnv, ')
          ..write('fixTime: $fixTime, ')
          ..write('fixPerson: $fixPerson, ')
          ..write('fixRemove: $fixRemove, ')
          ..write('fixEmotion: $fixEmotion, ')
          ..write('nextWeekApply: $nextWeekApply')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    weekKey,
    focusNote,
    wasteReason,
    env,
    peakHour,
    person,
    medium,
    emotion,
    fixEnv,
    fixTime,
    fixPerson,
    fixRemove,
    fixEmotion,
    nextWeekApply,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimeTrackerReview &&
          other.weekKey == this.weekKey &&
          other.focusNote == this.focusNote &&
          other.wasteReason == this.wasteReason &&
          other.env == this.env &&
          other.peakHour == this.peakHour &&
          other.person == this.person &&
          other.medium == this.medium &&
          other.emotion == this.emotion &&
          other.fixEnv == this.fixEnv &&
          other.fixTime == this.fixTime &&
          other.fixPerson == this.fixPerson &&
          other.fixRemove == this.fixRemove &&
          other.fixEmotion == this.fixEmotion &&
          other.nextWeekApply == this.nextWeekApply);
}

class TimeTrackerReviewsCompanion extends UpdateCompanion<TimeTrackerReview> {
  final Value<int> weekKey;
  final Value<String?> focusNote;
  final Value<String?> wasteReason;
  final Value<String?> env;
  final Value<String?> peakHour;
  final Value<String?> person;
  final Value<String?> medium;
  final Value<String?> emotion;
  final Value<String?> fixEnv;
  final Value<String?> fixTime;
  final Value<String?> fixPerson;
  final Value<String?> fixRemove;
  final Value<String?> fixEmotion;
  final Value<String?> nextWeekApply;
  const TimeTrackerReviewsCompanion({
    this.weekKey = const Value.absent(),
    this.focusNote = const Value.absent(),
    this.wasteReason = const Value.absent(),
    this.env = const Value.absent(),
    this.peakHour = const Value.absent(),
    this.person = const Value.absent(),
    this.medium = const Value.absent(),
    this.emotion = const Value.absent(),
    this.fixEnv = const Value.absent(),
    this.fixTime = const Value.absent(),
    this.fixPerson = const Value.absent(),
    this.fixRemove = const Value.absent(),
    this.fixEmotion = const Value.absent(),
    this.nextWeekApply = const Value.absent(),
  });
  TimeTrackerReviewsCompanion.insert({
    this.weekKey = const Value.absent(),
    this.focusNote = const Value.absent(),
    this.wasteReason = const Value.absent(),
    this.env = const Value.absent(),
    this.peakHour = const Value.absent(),
    this.person = const Value.absent(),
    this.medium = const Value.absent(),
    this.emotion = const Value.absent(),
    this.fixEnv = const Value.absent(),
    this.fixTime = const Value.absent(),
    this.fixPerson = const Value.absent(),
    this.fixRemove = const Value.absent(),
    this.fixEmotion = const Value.absent(),
    this.nextWeekApply = const Value.absent(),
  });
  static Insertable<TimeTrackerReview> custom({
    Expression<int>? weekKey,
    Expression<String>? focusNote,
    Expression<String>? wasteReason,
    Expression<String>? env,
    Expression<String>? peakHour,
    Expression<String>? person,
    Expression<String>? medium,
    Expression<String>? emotion,
    Expression<String>? fixEnv,
    Expression<String>? fixTime,
    Expression<String>? fixPerson,
    Expression<String>? fixRemove,
    Expression<String>? fixEmotion,
    Expression<String>? nextWeekApply,
  }) {
    return RawValuesInsertable({
      if (weekKey != null) 'week_key': weekKey,
      if (focusNote != null) 'focus_note': focusNote,
      if (wasteReason != null) 'waste_reason': wasteReason,
      if (env != null) 'env': env,
      if (peakHour != null) 'peak_hour': peakHour,
      if (person != null) 'person': person,
      if (medium != null) 'medium': medium,
      if (emotion != null) 'emotion': emotion,
      if (fixEnv != null) 'fix_env': fixEnv,
      if (fixTime != null) 'fix_time': fixTime,
      if (fixPerson != null) 'fix_person': fixPerson,
      if (fixRemove != null) 'fix_remove': fixRemove,
      if (fixEmotion != null) 'fix_emotion': fixEmotion,
      if (nextWeekApply != null) 'next_week_apply': nextWeekApply,
    });
  }

  TimeTrackerReviewsCompanion copyWith({
    Value<int>? weekKey,
    Value<String?>? focusNote,
    Value<String?>? wasteReason,
    Value<String?>? env,
    Value<String?>? peakHour,
    Value<String?>? person,
    Value<String?>? medium,
    Value<String?>? emotion,
    Value<String?>? fixEnv,
    Value<String?>? fixTime,
    Value<String?>? fixPerson,
    Value<String?>? fixRemove,
    Value<String?>? fixEmotion,
    Value<String?>? nextWeekApply,
  }) {
    return TimeTrackerReviewsCompanion(
      weekKey: weekKey ?? this.weekKey,
      focusNote: focusNote ?? this.focusNote,
      wasteReason: wasteReason ?? this.wasteReason,
      env: env ?? this.env,
      peakHour: peakHour ?? this.peakHour,
      person: person ?? this.person,
      medium: medium ?? this.medium,
      emotion: emotion ?? this.emotion,
      fixEnv: fixEnv ?? this.fixEnv,
      fixTime: fixTime ?? this.fixTime,
      fixPerson: fixPerson ?? this.fixPerson,
      fixRemove: fixRemove ?? this.fixRemove,
      fixEmotion: fixEmotion ?? this.fixEmotion,
      nextWeekApply: nextWeekApply ?? this.nextWeekApply,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (weekKey.present) {
      map['week_key'] = Variable<int>(weekKey.value);
    }
    if (focusNote.present) {
      map['focus_note'] = Variable<String>(focusNote.value);
    }
    if (wasteReason.present) {
      map['waste_reason'] = Variable<String>(wasteReason.value);
    }
    if (env.present) {
      map['env'] = Variable<String>(env.value);
    }
    if (peakHour.present) {
      map['peak_hour'] = Variable<String>(peakHour.value);
    }
    if (person.present) {
      map['person'] = Variable<String>(person.value);
    }
    if (medium.present) {
      map['medium'] = Variable<String>(medium.value);
    }
    if (emotion.present) {
      map['emotion'] = Variable<String>(emotion.value);
    }
    if (fixEnv.present) {
      map['fix_env'] = Variable<String>(fixEnv.value);
    }
    if (fixTime.present) {
      map['fix_time'] = Variable<String>(fixTime.value);
    }
    if (fixPerson.present) {
      map['fix_person'] = Variable<String>(fixPerson.value);
    }
    if (fixRemove.present) {
      map['fix_remove'] = Variable<String>(fixRemove.value);
    }
    if (fixEmotion.present) {
      map['fix_emotion'] = Variable<String>(fixEmotion.value);
    }
    if (nextWeekApply.present) {
      map['next_week_apply'] = Variable<String>(nextWeekApply.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimeTrackerReviewsCompanion(')
          ..write('weekKey: $weekKey, ')
          ..write('focusNote: $focusNote, ')
          ..write('wasteReason: $wasteReason, ')
          ..write('env: $env, ')
          ..write('peakHour: $peakHour, ')
          ..write('person: $person, ')
          ..write('medium: $medium, ')
          ..write('emotion: $emotion, ')
          ..write('fixEnv: $fixEnv, ')
          ..write('fixTime: $fixTime, ')
          ..write('fixPerson: $fixPerson, ')
          ..write('fixRemove: $fixRemove, ')
          ..write('fixEmotion: $fixEmotion, ')
          ..write('nextWeekApply: $nextWeekApply')
          ..write(')'))
        .toString();
  }
}

class $TodoItemsTable extends TodoItems
    with TableInfo<$TodoItemsTable, TodoItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TodoItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<int> dateKey = GeneratedColumn<int>(
    'date_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _carriedFromIdMeta = const VerificationMeta(
    'carriedFromId',
  );
  @override
  late final GeneratedColumn<int> carriedFromId = GeneratedColumn<int>(
    'carried_from_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES todo_items (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _remindAtMeta = const VerificationMeta(
    'remindAt',
  );
  @override
  late final GeneratedColumn<int> remindAt = GeneratedColumn<int>(
    'remind_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dateKey,
    body,
    done,
    sortOrder,
    carriedFromId,
    remindAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'todo_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<TodoItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['text']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('carried_from_id')) {
      context.handle(
        _carriedFromIdMeta,
        carriedFromId.isAcceptableOrUnknown(
          data['carried_from_id']!,
          _carriedFromIdMeta,
        ),
      );
    }
    if (data.containsKey('remind_at')) {
      context.handle(
        _remindAtMeta,
        remindAt.isAcceptableOrUnknown(data['remind_at']!, _remindAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TodoItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TodoItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date_key'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      carriedFromId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}carried_from_id'],
      ),
      remindAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remind_at'],
      ),
    );
  }

  @override
  $TodoItemsTable createAlias(String alias) {
    return $TodoItemsTable(attachedDatabase, alias);
  }
}

class TodoItem extends DataClass implements Insertable<TodoItem> {
  final int id;
  final int dateKey;
  final String body;
  final bool done;
  final int sortOrder;
  final int? carriedFromId;
  final int? remindAt;
  const TodoItem({
    required this.id,
    required this.dateKey,
    required this.body,
    required this.done,
    required this.sortOrder,
    this.carriedFromId,
    this.remindAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date_key'] = Variable<int>(dateKey);
    map['text'] = Variable<String>(body);
    map['done'] = Variable<bool>(done);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || carriedFromId != null) {
      map['carried_from_id'] = Variable<int>(carriedFromId);
    }
    if (!nullToAbsent || remindAt != null) {
      map['remind_at'] = Variable<int>(remindAt);
    }
    return map;
  }

  TodoItemsCompanion toCompanion(bool nullToAbsent) {
    return TodoItemsCompanion(
      id: Value(id),
      dateKey: Value(dateKey),
      body: Value(body),
      done: Value(done),
      sortOrder: Value(sortOrder),
      carriedFromId: carriedFromId == null && nullToAbsent
          ? const Value.absent()
          : Value(carriedFromId),
      remindAt: remindAt == null && nullToAbsent
          ? const Value.absent()
          : Value(remindAt),
    );
  }

  factory TodoItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TodoItem(
      id: serializer.fromJson<int>(json['id']),
      dateKey: serializer.fromJson<int>(json['dateKey']),
      body: serializer.fromJson<String>(json['body']),
      done: serializer.fromJson<bool>(json['done']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      carriedFromId: serializer.fromJson<int?>(json['carriedFromId']),
      remindAt: serializer.fromJson<int?>(json['remindAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dateKey': serializer.toJson<int>(dateKey),
      'body': serializer.toJson<String>(body),
      'done': serializer.toJson<bool>(done),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'carriedFromId': serializer.toJson<int?>(carriedFromId),
      'remindAt': serializer.toJson<int?>(remindAt),
    };
  }

  TodoItem copyWith({
    int? id,
    int? dateKey,
    String? body,
    bool? done,
    int? sortOrder,
    Value<int?> carriedFromId = const Value.absent(),
    Value<int?> remindAt = const Value.absent(),
  }) => TodoItem(
    id: id ?? this.id,
    dateKey: dateKey ?? this.dateKey,
    body: body ?? this.body,
    done: done ?? this.done,
    sortOrder: sortOrder ?? this.sortOrder,
    carriedFromId: carriedFromId.present
        ? carriedFromId.value
        : this.carriedFromId,
    remindAt: remindAt.present ? remindAt.value : this.remindAt,
  );
  TodoItem copyWithCompanion(TodoItemsCompanion data) {
    return TodoItem(
      id: data.id.present ? data.id.value : this.id,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      body: data.body.present ? data.body.value : this.body,
      done: data.done.present ? data.done.value : this.done,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      carriedFromId: data.carriedFromId.present
          ? data.carriedFromId.value
          : this.carriedFromId,
      remindAt: data.remindAt.present ? data.remindAt.value : this.remindAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TodoItem(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('body: $body, ')
          ..write('done: $done, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('carriedFromId: $carriedFromId, ')
          ..write('remindAt: $remindAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, dateKey, body, done, sortOrder, carriedFromId, remindAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TodoItem &&
          other.id == this.id &&
          other.dateKey == this.dateKey &&
          other.body == this.body &&
          other.done == this.done &&
          other.sortOrder == this.sortOrder &&
          other.carriedFromId == this.carriedFromId &&
          other.remindAt == this.remindAt);
}

class TodoItemsCompanion extends UpdateCompanion<TodoItem> {
  final Value<int> id;
  final Value<int> dateKey;
  final Value<String> body;
  final Value<bool> done;
  final Value<int> sortOrder;
  final Value<int?> carriedFromId;
  final Value<int?> remindAt;
  const TodoItemsCompanion({
    this.id = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.body = const Value.absent(),
    this.done = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.carriedFromId = const Value.absent(),
    this.remindAt = const Value.absent(),
  });
  TodoItemsCompanion.insert({
    this.id = const Value.absent(),
    required int dateKey,
    required String body,
    this.done = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.carriedFromId = const Value.absent(),
    this.remindAt = const Value.absent(),
  }) : dateKey = Value(dateKey),
       body = Value(body);
  static Insertable<TodoItem> custom({
    Expression<int>? id,
    Expression<int>? dateKey,
    Expression<String>? body,
    Expression<bool>? done,
    Expression<int>? sortOrder,
    Expression<int>? carriedFromId,
    Expression<int>? remindAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dateKey != null) 'date_key': dateKey,
      if (body != null) 'text': body,
      if (done != null) 'done': done,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (carriedFromId != null) 'carried_from_id': carriedFromId,
      if (remindAt != null) 'remind_at': remindAt,
    });
  }

  TodoItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? dateKey,
    Value<String>? body,
    Value<bool>? done,
    Value<int>? sortOrder,
    Value<int?>? carriedFromId,
    Value<int?>? remindAt,
  }) {
    return TodoItemsCompanion(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      body: body ?? this.body,
      done: done ?? this.done,
      sortOrder: sortOrder ?? this.sortOrder,
      carriedFromId: carriedFromId ?? this.carriedFromId,
      remindAt: remindAt ?? this.remindAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<int>(dateKey.value);
    }
    if (body.present) {
      map['text'] = Variable<String>(body.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (carriedFromId.present) {
      map['carried_from_id'] = Variable<int>(carriedFromId.value);
    }
    if (remindAt.present) {
      map['remind_at'] = Variable<int>(remindAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TodoItemsCompanion(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('body: $body, ')
          ..write('done: $done, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('carriedFromId: $carriedFromId, ')
          ..write('remindAt: $remindAt')
          ..write(')'))
        .toString();
  }
}

class $DailyFeedbacksTable extends DailyFeedbacks
    with TableInfo<$DailyFeedbacksTable, DailyFeedback> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyFeedbacksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<int> dateKey = GeneratedColumn<int>(
    'date_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _observedMeta = const VerificationMeta(
    'observed',
  );
  @override
  late final GeneratedColumn<String> observed = GeneratedColumn<String>(
    'observed',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _applyMeta = const VerificationMeta('apply');
  @override
  late final GeneratedColumn<String> apply = GeneratedColumn<String>(
    'apply',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gratitudeMeta = const VerificationMeta(
    'gratitude',
  );
  @override
  late final GeneratedColumn<String> gratitude = GeneratedColumn<String>(
    'gratitude',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [dateKey, observed, apply, gratitude];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_feedbacks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyFeedback> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    }
    if (data.containsKey('observed')) {
      context.handle(
        _observedMeta,
        observed.isAcceptableOrUnknown(data['observed']!, _observedMeta),
      );
    }
    if (data.containsKey('apply')) {
      context.handle(
        _applyMeta,
        apply.isAcceptableOrUnknown(data['apply']!, _applyMeta),
      );
    }
    if (data.containsKey('gratitude')) {
      context.handle(
        _gratitudeMeta,
        gratitude.isAcceptableOrUnknown(data['gratitude']!, _gratitudeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dateKey};
  @override
  DailyFeedback map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyFeedback(
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date_key'],
      )!,
      observed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observed'],
      ),
      apply: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}apply'],
      ),
      gratitude: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gratitude'],
      ),
    );
  }

  @override
  $DailyFeedbacksTable createAlias(String alias) {
    return $DailyFeedbacksTable(attachedDatabase, alias);
  }
}

class DailyFeedback extends DataClass implements Insertable<DailyFeedback> {
  final int dateKey;
  final String? observed;
  final String? apply;
  final String? gratitude;
  const DailyFeedback({
    required this.dateKey,
    this.observed,
    this.apply,
    this.gratitude,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date_key'] = Variable<int>(dateKey);
    if (!nullToAbsent || observed != null) {
      map['observed'] = Variable<String>(observed);
    }
    if (!nullToAbsent || apply != null) {
      map['apply'] = Variable<String>(apply);
    }
    if (!nullToAbsent || gratitude != null) {
      map['gratitude'] = Variable<String>(gratitude);
    }
    return map;
  }

  DailyFeedbacksCompanion toCompanion(bool nullToAbsent) {
    return DailyFeedbacksCompanion(
      dateKey: Value(dateKey),
      observed: observed == null && nullToAbsent
          ? const Value.absent()
          : Value(observed),
      apply: apply == null && nullToAbsent
          ? const Value.absent()
          : Value(apply),
      gratitude: gratitude == null && nullToAbsent
          ? const Value.absent()
          : Value(gratitude),
    );
  }

  factory DailyFeedback.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyFeedback(
      dateKey: serializer.fromJson<int>(json['dateKey']),
      observed: serializer.fromJson<String?>(json['observed']),
      apply: serializer.fromJson<String?>(json['apply']),
      gratitude: serializer.fromJson<String?>(json['gratitude']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dateKey': serializer.toJson<int>(dateKey),
      'observed': serializer.toJson<String?>(observed),
      'apply': serializer.toJson<String?>(apply),
      'gratitude': serializer.toJson<String?>(gratitude),
    };
  }

  DailyFeedback copyWith({
    int? dateKey,
    Value<String?> observed = const Value.absent(),
    Value<String?> apply = const Value.absent(),
    Value<String?> gratitude = const Value.absent(),
  }) => DailyFeedback(
    dateKey: dateKey ?? this.dateKey,
    observed: observed.present ? observed.value : this.observed,
    apply: apply.present ? apply.value : this.apply,
    gratitude: gratitude.present ? gratitude.value : this.gratitude,
  );
  DailyFeedback copyWithCompanion(DailyFeedbacksCompanion data) {
    return DailyFeedback(
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      observed: data.observed.present ? data.observed.value : this.observed,
      apply: data.apply.present ? data.apply.value : this.apply,
      gratitude: data.gratitude.present ? data.gratitude.value : this.gratitude,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyFeedback(')
          ..write('dateKey: $dateKey, ')
          ..write('observed: $observed, ')
          ..write('apply: $apply, ')
          ..write('gratitude: $gratitude')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(dateKey, observed, apply, gratitude);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyFeedback &&
          other.dateKey == this.dateKey &&
          other.observed == this.observed &&
          other.apply == this.apply &&
          other.gratitude == this.gratitude);
}

class DailyFeedbacksCompanion extends UpdateCompanion<DailyFeedback> {
  final Value<int> dateKey;
  final Value<String?> observed;
  final Value<String?> apply;
  final Value<String?> gratitude;
  const DailyFeedbacksCompanion({
    this.dateKey = const Value.absent(),
    this.observed = const Value.absent(),
    this.apply = const Value.absent(),
    this.gratitude = const Value.absent(),
  });
  DailyFeedbacksCompanion.insert({
    this.dateKey = const Value.absent(),
    this.observed = const Value.absent(),
    this.apply = const Value.absent(),
    this.gratitude = const Value.absent(),
  });
  static Insertable<DailyFeedback> custom({
    Expression<int>? dateKey,
    Expression<String>? observed,
    Expression<String>? apply,
    Expression<String>? gratitude,
  }) {
    return RawValuesInsertable({
      if (dateKey != null) 'date_key': dateKey,
      if (observed != null) 'observed': observed,
      if (apply != null) 'apply': apply,
      if (gratitude != null) 'gratitude': gratitude,
    });
  }

  DailyFeedbacksCompanion copyWith({
    Value<int>? dateKey,
    Value<String?>? observed,
    Value<String?>? apply,
    Value<String?>? gratitude,
  }) {
    return DailyFeedbacksCompanion(
      dateKey: dateKey ?? this.dateKey,
      observed: observed ?? this.observed,
      apply: apply ?? this.apply,
      gratitude: gratitude ?? this.gratitude,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dateKey.present) {
      map['date_key'] = Variable<int>(dateKey.value);
    }
    if (observed.present) {
      map['observed'] = Variable<String>(observed.value);
    }
    if (apply.present) {
      map['apply'] = Variable<String>(apply.value);
    }
    if (gratitude.present) {
      map['gratitude'] = Variable<String>(gratitude.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyFeedbacksCompanion(')
          ..write('dateKey: $dateKey, ')
          ..write('observed: $observed, ')
          ..write('apply: $apply, ')
          ..write('gratitude: $gratitude')
          ..write(')'))
        .toString();
  }
}

class $FeedbacksTable extends Feedbacks
    with TableInfo<$FeedbacksTable, FeedbackEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeedbacksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    false,
    check: () => scope.isIn(const ['week', 'month']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodKeyMeta = const VerificationMeta(
    'periodKey',
  );
  @override
  late final GeneratedColumn<int> periodKey = GeneratedColumn<int>(
    'period_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalTextMeta = const VerificationMeta(
    'goalText',
  );
  @override
  late final GeneratedColumn<String> goalText = GeneratedColumn<String>(
    'goal_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
    'result',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _achievedMeta = const VerificationMeta(
    'achieved',
  );
  @override
  late final GeneratedColumn<bool> achieved = GeneratedColumn<bool>(
    'achieved',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("achieved" IN (0, 1))',
    ),
  );
  static const VerificationMeta _successPrincipleMeta = const VerificationMeta(
    'successPrinciple',
  );
  @override
  late final GeneratedColumn<String> successPrinciple = GeneratedColumn<String>(
    'success_principle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _failCauseMeta = const VerificationMeta(
    'failCause',
  );
  @override
  late final GeneratedColumn<String> failCause = GeneratedColumn<String>(
    'fail_cause',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fixActionMeta = const VerificationMeta(
    'fixAction',
  );
  @override
  late final GeneratedColumn<String> fixAction = GeneratedColumn<String>(
    'fix_action',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _q1MarkMeta = const VerificationMeta('q1Mark');
  @override
  late final GeneratedColumn<String> q1Mark = GeneratedColumn<String>(
    'q1_mark',
    aliasedName,
    true,
    check: () => q1Mark.isIn(const ['O', 'T', 'X']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _q1ReflectMeta = const VerificationMeta(
    'q1Reflect',
  );
  @override
  late final GeneratedColumn<String> q1Reflect = GeneratedColumn<String>(
    'q1_reflect',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _q1NextMeta = const VerificationMeta('q1Next');
  @override
  late final GeneratedColumn<String> q1Next = GeneratedColumn<String>(
    'q1_next',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _q2MarkMeta = const VerificationMeta('q2Mark');
  @override
  late final GeneratedColumn<String> q2Mark = GeneratedColumn<String>(
    'q2_mark',
    aliasedName,
    true,
    check: () => q2Mark.isIn(const ['O', 'T', 'X']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _q2ReflectMeta = const VerificationMeta(
    'q2Reflect',
  );
  @override
  late final GeneratedColumn<String> q2Reflect = GeneratedColumn<String>(
    'q2_reflect',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _q2NextMeta = const VerificationMeta('q2Next');
  @override
  late final GeneratedColumn<String> q2Next = GeneratedColumn<String>(
    'q2_next',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _q3MarkMeta = const VerificationMeta('q3Mark');
  @override
  late final GeneratedColumn<String> q3Mark = GeneratedColumn<String>(
    'q3_mark',
    aliasedName,
    true,
    check: () => q3Mark.isIn(const ['O', 'T', 'X']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _q3ReflectMeta = const VerificationMeta(
    'q3Reflect',
  );
  @override
  late final GeneratedColumn<String> q3Reflect = GeneratedColumn<String>(
    'q3_reflect',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _q3NextMeta = const VerificationMeta('q3Next');
  @override
  late final GeneratedColumn<String> q3Next = GeneratedColumn<String>(
    'q3_next',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _freeNoteMeta = const VerificationMeta(
    'freeNote',
  );
  @override
  late final GeneratedColumn<String> freeNote = GeneratedColumn<String>(
    'free_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    scope,
    periodKey,
    goalText,
    result,
    achieved,
    successPrinciple,
    failCause,
    fixAction,
    q1Mark,
    q1Reflect,
    q1Next,
    q2Mark,
    q2Reflect,
    q2Next,
    q3Mark,
    q3Reflect,
    q3Next,
    freeNote,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feedbacks';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeedbackEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('scope')) {
      context.handle(
        _scopeMeta,
        scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeMeta);
    }
    if (data.containsKey('period_key')) {
      context.handle(
        _periodKeyMeta,
        periodKey.isAcceptableOrUnknown(data['period_key']!, _periodKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_periodKeyMeta);
    }
    if (data.containsKey('goal_text')) {
      context.handle(
        _goalTextMeta,
        goalText.isAcceptableOrUnknown(data['goal_text']!, _goalTextMeta),
      );
    }
    if (data.containsKey('result')) {
      context.handle(
        _resultMeta,
        result.isAcceptableOrUnknown(data['result']!, _resultMeta),
      );
    }
    if (data.containsKey('achieved')) {
      context.handle(
        _achievedMeta,
        achieved.isAcceptableOrUnknown(data['achieved']!, _achievedMeta),
      );
    }
    if (data.containsKey('success_principle')) {
      context.handle(
        _successPrincipleMeta,
        successPrinciple.isAcceptableOrUnknown(
          data['success_principle']!,
          _successPrincipleMeta,
        ),
      );
    }
    if (data.containsKey('fail_cause')) {
      context.handle(
        _failCauseMeta,
        failCause.isAcceptableOrUnknown(data['fail_cause']!, _failCauseMeta),
      );
    }
    if (data.containsKey('fix_action')) {
      context.handle(
        _fixActionMeta,
        fixAction.isAcceptableOrUnknown(data['fix_action']!, _fixActionMeta),
      );
    }
    if (data.containsKey('q1_mark')) {
      context.handle(
        _q1MarkMeta,
        q1Mark.isAcceptableOrUnknown(data['q1_mark']!, _q1MarkMeta),
      );
    }
    if (data.containsKey('q1_reflect')) {
      context.handle(
        _q1ReflectMeta,
        q1Reflect.isAcceptableOrUnknown(data['q1_reflect']!, _q1ReflectMeta),
      );
    }
    if (data.containsKey('q1_next')) {
      context.handle(
        _q1NextMeta,
        q1Next.isAcceptableOrUnknown(data['q1_next']!, _q1NextMeta),
      );
    }
    if (data.containsKey('q2_mark')) {
      context.handle(
        _q2MarkMeta,
        q2Mark.isAcceptableOrUnknown(data['q2_mark']!, _q2MarkMeta),
      );
    }
    if (data.containsKey('q2_reflect')) {
      context.handle(
        _q2ReflectMeta,
        q2Reflect.isAcceptableOrUnknown(data['q2_reflect']!, _q2ReflectMeta),
      );
    }
    if (data.containsKey('q2_next')) {
      context.handle(
        _q2NextMeta,
        q2Next.isAcceptableOrUnknown(data['q2_next']!, _q2NextMeta),
      );
    }
    if (data.containsKey('q3_mark')) {
      context.handle(
        _q3MarkMeta,
        q3Mark.isAcceptableOrUnknown(data['q3_mark']!, _q3MarkMeta),
      );
    }
    if (data.containsKey('q3_reflect')) {
      context.handle(
        _q3ReflectMeta,
        q3Reflect.isAcceptableOrUnknown(data['q3_reflect']!, _q3ReflectMeta),
      );
    }
    if (data.containsKey('q3_next')) {
      context.handle(
        _q3NextMeta,
        q3Next.isAcceptableOrUnknown(data['q3_next']!, _q3NextMeta),
      );
    }
    if (data.containsKey('free_note')) {
      context.handle(
        _freeNoteMeta,
        freeNote.isAcceptableOrUnknown(data['free_note']!, _freeNoteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {scope, periodKey},
  ];
  @override
  FeedbackEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeedbackEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      scope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope'],
      )!,
      periodKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_key'],
      )!,
      goalText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal_text'],
      ),
      result: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result'],
      ),
      achieved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}achieved'],
      ),
      successPrinciple: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}success_principle'],
      ),
      failCause: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fail_cause'],
      ),
      fixAction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fix_action'],
      ),
      q1Mark: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}q1_mark'],
      ),
      q1Reflect: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}q1_reflect'],
      ),
      q1Next: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}q1_next'],
      ),
      q2Mark: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}q2_mark'],
      ),
      q2Reflect: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}q2_reflect'],
      ),
      q2Next: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}q2_next'],
      ),
      q3Mark: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}q3_mark'],
      ),
      q3Reflect: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}q3_reflect'],
      ),
      q3Next: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}q3_next'],
      ),
      freeNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}free_note'],
      ),
    );
  }

  @override
  $FeedbacksTable createAlias(String alias) {
    return $FeedbacksTable(attachedDatabase, alias);
  }
}

class FeedbackEntry extends DataClass implements Insertable<FeedbackEntry> {
  final int id;
  final String scope;
  final int periodKey;
  final String? goalText;
  final String? result;
  final bool? achieved;
  final String? successPrinciple;
  final String? failCause;
  final String? fixAction;
  final String? q1Mark;
  final String? q1Reflect;
  final String? q1Next;
  final String? q2Mark;
  final String? q2Reflect;
  final String? q2Next;
  final String? q3Mark;
  final String? q3Reflect;
  final String? q3Next;
  final String? freeNote;
  const FeedbackEntry({
    required this.id,
    required this.scope,
    required this.periodKey,
    this.goalText,
    this.result,
    this.achieved,
    this.successPrinciple,
    this.failCause,
    this.fixAction,
    this.q1Mark,
    this.q1Reflect,
    this.q1Next,
    this.q2Mark,
    this.q2Reflect,
    this.q2Next,
    this.q3Mark,
    this.q3Reflect,
    this.q3Next,
    this.freeNote,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['scope'] = Variable<String>(scope);
    map['period_key'] = Variable<int>(periodKey);
    if (!nullToAbsent || goalText != null) {
      map['goal_text'] = Variable<String>(goalText);
    }
    if (!nullToAbsent || result != null) {
      map['result'] = Variable<String>(result);
    }
    if (!nullToAbsent || achieved != null) {
      map['achieved'] = Variable<bool>(achieved);
    }
    if (!nullToAbsent || successPrinciple != null) {
      map['success_principle'] = Variable<String>(successPrinciple);
    }
    if (!nullToAbsent || failCause != null) {
      map['fail_cause'] = Variable<String>(failCause);
    }
    if (!nullToAbsent || fixAction != null) {
      map['fix_action'] = Variable<String>(fixAction);
    }
    if (!nullToAbsent || q1Mark != null) {
      map['q1_mark'] = Variable<String>(q1Mark);
    }
    if (!nullToAbsent || q1Reflect != null) {
      map['q1_reflect'] = Variable<String>(q1Reflect);
    }
    if (!nullToAbsent || q1Next != null) {
      map['q1_next'] = Variable<String>(q1Next);
    }
    if (!nullToAbsent || q2Mark != null) {
      map['q2_mark'] = Variable<String>(q2Mark);
    }
    if (!nullToAbsent || q2Reflect != null) {
      map['q2_reflect'] = Variable<String>(q2Reflect);
    }
    if (!nullToAbsent || q2Next != null) {
      map['q2_next'] = Variable<String>(q2Next);
    }
    if (!nullToAbsent || q3Mark != null) {
      map['q3_mark'] = Variable<String>(q3Mark);
    }
    if (!nullToAbsent || q3Reflect != null) {
      map['q3_reflect'] = Variable<String>(q3Reflect);
    }
    if (!nullToAbsent || q3Next != null) {
      map['q3_next'] = Variable<String>(q3Next);
    }
    if (!nullToAbsent || freeNote != null) {
      map['free_note'] = Variable<String>(freeNote);
    }
    return map;
  }

  FeedbacksCompanion toCompanion(bool nullToAbsent) {
    return FeedbacksCompanion(
      id: Value(id),
      scope: Value(scope),
      periodKey: Value(periodKey),
      goalText: goalText == null && nullToAbsent
          ? const Value.absent()
          : Value(goalText),
      result: result == null && nullToAbsent
          ? const Value.absent()
          : Value(result),
      achieved: achieved == null && nullToAbsent
          ? const Value.absent()
          : Value(achieved),
      successPrinciple: successPrinciple == null && nullToAbsent
          ? const Value.absent()
          : Value(successPrinciple),
      failCause: failCause == null && nullToAbsent
          ? const Value.absent()
          : Value(failCause),
      fixAction: fixAction == null && nullToAbsent
          ? const Value.absent()
          : Value(fixAction),
      q1Mark: q1Mark == null && nullToAbsent
          ? const Value.absent()
          : Value(q1Mark),
      q1Reflect: q1Reflect == null && nullToAbsent
          ? const Value.absent()
          : Value(q1Reflect),
      q1Next: q1Next == null && nullToAbsent
          ? const Value.absent()
          : Value(q1Next),
      q2Mark: q2Mark == null && nullToAbsent
          ? const Value.absent()
          : Value(q2Mark),
      q2Reflect: q2Reflect == null && nullToAbsent
          ? const Value.absent()
          : Value(q2Reflect),
      q2Next: q2Next == null && nullToAbsent
          ? const Value.absent()
          : Value(q2Next),
      q3Mark: q3Mark == null && nullToAbsent
          ? const Value.absent()
          : Value(q3Mark),
      q3Reflect: q3Reflect == null && nullToAbsent
          ? const Value.absent()
          : Value(q3Reflect),
      q3Next: q3Next == null && nullToAbsent
          ? const Value.absent()
          : Value(q3Next),
      freeNote: freeNote == null && nullToAbsent
          ? const Value.absent()
          : Value(freeNote),
    );
  }

  factory FeedbackEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeedbackEntry(
      id: serializer.fromJson<int>(json['id']),
      scope: serializer.fromJson<String>(json['scope']),
      periodKey: serializer.fromJson<int>(json['periodKey']),
      goalText: serializer.fromJson<String?>(json['goalText']),
      result: serializer.fromJson<String?>(json['result']),
      achieved: serializer.fromJson<bool?>(json['achieved']),
      successPrinciple: serializer.fromJson<String?>(json['successPrinciple']),
      failCause: serializer.fromJson<String?>(json['failCause']),
      fixAction: serializer.fromJson<String?>(json['fixAction']),
      q1Mark: serializer.fromJson<String?>(json['q1Mark']),
      q1Reflect: serializer.fromJson<String?>(json['q1Reflect']),
      q1Next: serializer.fromJson<String?>(json['q1Next']),
      q2Mark: serializer.fromJson<String?>(json['q2Mark']),
      q2Reflect: serializer.fromJson<String?>(json['q2Reflect']),
      q2Next: serializer.fromJson<String?>(json['q2Next']),
      q3Mark: serializer.fromJson<String?>(json['q3Mark']),
      q3Reflect: serializer.fromJson<String?>(json['q3Reflect']),
      q3Next: serializer.fromJson<String?>(json['q3Next']),
      freeNote: serializer.fromJson<String?>(json['freeNote']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'scope': serializer.toJson<String>(scope),
      'periodKey': serializer.toJson<int>(periodKey),
      'goalText': serializer.toJson<String?>(goalText),
      'result': serializer.toJson<String?>(result),
      'achieved': serializer.toJson<bool?>(achieved),
      'successPrinciple': serializer.toJson<String?>(successPrinciple),
      'failCause': serializer.toJson<String?>(failCause),
      'fixAction': serializer.toJson<String?>(fixAction),
      'q1Mark': serializer.toJson<String?>(q1Mark),
      'q1Reflect': serializer.toJson<String?>(q1Reflect),
      'q1Next': serializer.toJson<String?>(q1Next),
      'q2Mark': serializer.toJson<String?>(q2Mark),
      'q2Reflect': serializer.toJson<String?>(q2Reflect),
      'q2Next': serializer.toJson<String?>(q2Next),
      'q3Mark': serializer.toJson<String?>(q3Mark),
      'q3Reflect': serializer.toJson<String?>(q3Reflect),
      'q3Next': serializer.toJson<String?>(q3Next),
      'freeNote': serializer.toJson<String?>(freeNote),
    };
  }

  FeedbackEntry copyWith({
    int? id,
    String? scope,
    int? periodKey,
    Value<String?> goalText = const Value.absent(),
    Value<String?> result = const Value.absent(),
    Value<bool?> achieved = const Value.absent(),
    Value<String?> successPrinciple = const Value.absent(),
    Value<String?> failCause = const Value.absent(),
    Value<String?> fixAction = const Value.absent(),
    Value<String?> q1Mark = const Value.absent(),
    Value<String?> q1Reflect = const Value.absent(),
    Value<String?> q1Next = const Value.absent(),
    Value<String?> q2Mark = const Value.absent(),
    Value<String?> q2Reflect = const Value.absent(),
    Value<String?> q2Next = const Value.absent(),
    Value<String?> q3Mark = const Value.absent(),
    Value<String?> q3Reflect = const Value.absent(),
    Value<String?> q3Next = const Value.absent(),
    Value<String?> freeNote = const Value.absent(),
  }) => FeedbackEntry(
    id: id ?? this.id,
    scope: scope ?? this.scope,
    periodKey: periodKey ?? this.periodKey,
    goalText: goalText.present ? goalText.value : this.goalText,
    result: result.present ? result.value : this.result,
    achieved: achieved.present ? achieved.value : this.achieved,
    successPrinciple: successPrinciple.present
        ? successPrinciple.value
        : this.successPrinciple,
    failCause: failCause.present ? failCause.value : this.failCause,
    fixAction: fixAction.present ? fixAction.value : this.fixAction,
    q1Mark: q1Mark.present ? q1Mark.value : this.q1Mark,
    q1Reflect: q1Reflect.present ? q1Reflect.value : this.q1Reflect,
    q1Next: q1Next.present ? q1Next.value : this.q1Next,
    q2Mark: q2Mark.present ? q2Mark.value : this.q2Mark,
    q2Reflect: q2Reflect.present ? q2Reflect.value : this.q2Reflect,
    q2Next: q2Next.present ? q2Next.value : this.q2Next,
    q3Mark: q3Mark.present ? q3Mark.value : this.q3Mark,
    q3Reflect: q3Reflect.present ? q3Reflect.value : this.q3Reflect,
    q3Next: q3Next.present ? q3Next.value : this.q3Next,
    freeNote: freeNote.present ? freeNote.value : this.freeNote,
  );
  FeedbackEntry copyWithCompanion(FeedbacksCompanion data) {
    return FeedbackEntry(
      id: data.id.present ? data.id.value : this.id,
      scope: data.scope.present ? data.scope.value : this.scope,
      periodKey: data.periodKey.present ? data.periodKey.value : this.periodKey,
      goalText: data.goalText.present ? data.goalText.value : this.goalText,
      result: data.result.present ? data.result.value : this.result,
      achieved: data.achieved.present ? data.achieved.value : this.achieved,
      successPrinciple: data.successPrinciple.present
          ? data.successPrinciple.value
          : this.successPrinciple,
      failCause: data.failCause.present ? data.failCause.value : this.failCause,
      fixAction: data.fixAction.present ? data.fixAction.value : this.fixAction,
      q1Mark: data.q1Mark.present ? data.q1Mark.value : this.q1Mark,
      q1Reflect: data.q1Reflect.present ? data.q1Reflect.value : this.q1Reflect,
      q1Next: data.q1Next.present ? data.q1Next.value : this.q1Next,
      q2Mark: data.q2Mark.present ? data.q2Mark.value : this.q2Mark,
      q2Reflect: data.q2Reflect.present ? data.q2Reflect.value : this.q2Reflect,
      q2Next: data.q2Next.present ? data.q2Next.value : this.q2Next,
      q3Mark: data.q3Mark.present ? data.q3Mark.value : this.q3Mark,
      q3Reflect: data.q3Reflect.present ? data.q3Reflect.value : this.q3Reflect,
      q3Next: data.q3Next.present ? data.q3Next.value : this.q3Next,
      freeNote: data.freeNote.present ? data.freeNote.value : this.freeNote,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeedbackEntry(')
          ..write('id: $id, ')
          ..write('scope: $scope, ')
          ..write('periodKey: $periodKey, ')
          ..write('goalText: $goalText, ')
          ..write('result: $result, ')
          ..write('achieved: $achieved, ')
          ..write('successPrinciple: $successPrinciple, ')
          ..write('failCause: $failCause, ')
          ..write('fixAction: $fixAction, ')
          ..write('q1Mark: $q1Mark, ')
          ..write('q1Reflect: $q1Reflect, ')
          ..write('q1Next: $q1Next, ')
          ..write('q2Mark: $q2Mark, ')
          ..write('q2Reflect: $q2Reflect, ')
          ..write('q2Next: $q2Next, ')
          ..write('q3Mark: $q3Mark, ')
          ..write('q3Reflect: $q3Reflect, ')
          ..write('q3Next: $q3Next, ')
          ..write('freeNote: $freeNote')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    scope,
    periodKey,
    goalText,
    result,
    achieved,
    successPrinciple,
    failCause,
    fixAction,
    q1Mark,
    q1Reflect,
    q1Next,
    q2Mark,
    q2Reflect,
    q2Next,
    q3Mark,
    q3Reflect,
    q3Next,
    freeNote,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeedbackEntry &&
          other.id == this.id &&
          other.scope == this.scope &&
          other.periodKey == this.periodKey &&
          other.goalText == this.goalText &&
          other.result == this.result &&
          other.achieved == this.achieved &&
          other.successPrinciple == this.successPrinciple &&
          other.failCause == this.failCause &&
          other.fixAction == this.fixAction &&
          other.q1Mark == this.q1Mark &&
          other.q1Reflect == this.q1Reflect &&
          other.q1Next == this.q1Next &&
          other.q2Mark == this.q2Mark &&
          other.q2Reflect == this.q2Reflect &&
          other.q2Next == this.q2Next &&
          other.q3Mark == this.q3Mark &&
          other.q3Reflect == this.q3Reflect &&
          other.q3Next == this.q3Next &&
          other.freeNote == this.freeNote);
}

class FeedbacksCompanion extends UpdateCompanion<FeedbackEntry> {
  final Value<int> id;
  final Value<String> scope;
  final Value<int> periodKey;
  final Value<String?> goalText;
  final Value<String?> result;
  final Value<bool?> achieved;
  final Value<String?> successPrinciple;
  final Value<String?> failCause;
  final Value<String?> fixAction;
  final Value<String?> q1Mark;
  final Value<String?> q1Reflect;
  final Value<String?> q1Next;
  final Value<String?> q2Mark;
  final Value<String?> q2Reflect;
  final Value<String?> q2Next;
  final Value<String?> q3Mark;
  final Value<String?> q3Reflect;
  final Value<String?> q3Next;
  final Value<String?> freeNote;
  const FeedbacksCompanion({
    this.id = const Value.absent(),
    this.scope = const Value.absent(),
    this.periodKey = const Value.absent(),
    this.goalText = const Value.absent(),
    this.result = const Value.absent(),
    this.achieved = const Value.absent(),
    this.successPrinciple = const Value.absent(),
    this.failCause = const Value.absent(),
    this.fixAction = const Value.absent(),
    this.q1Mark = const Value.absent(),
    this.q1Reflect = const Value.absent(),
    this.q1Next = const Value.absent(),
    this.q2Mark = const Value.absent(),
    this.q2Reflect = const Value.absent(),
    this.q2Next = const Value.absent(),
    this.q3Mark = const Value.absent(),
    this.q3Reflect = const Value.absent(),
    this.q3Next = const Value.absent(),
    this.freeNote = const Value.absent(),
  });
  FeedbacksCompanion.insert({
    this.id = const Value.absent(),
    required String scope,
    required int periodKey,
    this.goalText = const Value.absent(),
    this.result = const Value.absent(),
    this.achieved = const Value.absent(),
    this.successPrinciple = const Value.absent(),
    this.failCause = const Value.absent(),
    this.fixAction = const Value.absent(),
    this.q1Mark = const Value.absent(),
    this.q1Reflect = const Value.absent(),
    this.q1Next = const Value.absent(),
    this.q2Mark = const Value.absent(),
    this.q2Reflect = const Value.absent(),
    this.q2Next = const Value.absent(),
    this.q3Mark = const Value.absent(),
    this.q3Reflect = const Value.absent(),
    this.q3Next = const Value.absent(),
    this.freeNote = const Value.absent(),
  }) : scope = Value(scope),
       periodKey = Value(periodKey);
  static Insertable<FeedbackEntry> custom({
    Expression<int>? id,
    Expression<String>? scope,
    Expression<int>? periodKey,
    Expression<String>? goalText,
    Expression<String>? result,
    Expression<bool>? achieved,
    Expression<String>? successPrinciple,
    Expression<String>? failCause,
    Expression<String>? fixAction,
    Expression<String>? q1Mark,
    Expression<String>? q1Reflect,
    Expression<String>? q1Next,
    Expression<String>? q2Mark,
    Expression<String>? q2Reflect,
    Expression<String>? q2Next,
    Expression<String>? q3Mark,
    Expression<String>? q3Reflect,
    Expression<String>? q3Next,
    Expression<String>? freeNote,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scope != null) 'scope': scope,
      if (periodKey != null) 'period_key': periodKey,
      if (goalText != null) 'goal_text': goalText,
      if (result != null) 'result': result,
      if (achieved != null) 'achieved': achieved,
      if (successPrinciple != null) 'success_principle': successPrinciple,
      if (failCause != null) 'fail_cause': failCause,
      if (fixAction != null) 'fix_action': fixAction,
      if (q1Mark != null) 'q1_mark': q1Mark,
      if (q1Reflect != null) 'q1_reflect': q1Reflect,
      if (q1Next != null) 'q1_next': q1Next,
      if (q2Mark != null) 'q2_mark': q2Mark,
      if (q2Reflect != null) 'q2_reflect': q2Reflect,
      if (q2Next != null) 'q2_next': q2Next,
      if (q3Mark != null) 'q3_mark': q3Mark,
      if (q3Reflect != null) 'q3_reflect': q3Reflect,
      if (q3Next != null) 'q3_next': q3Next,
      if (freeNote != null) 'free_note': freeNote,
    });
  }

  FeedbacksCompanion copyWith({
    Value<int>? id,
    Value<String>? scope,
    Value<int>? periodKey,
    Value<String?>? goalText,
    Value<String?>? result,
    Value<bool?>? achieved,
    Value<String?>? successPrinciple,
    Value<String?>? failCause,
    Value<String?>? fixAction,
    Value<String?>? q1Mark,
    Value<String?>? q1Reflect,
    Value<String?>? q1Next,
    Value<String?>? q2Mark,
    Value<String?>? q2Reflect,
    Value<String?>? q2Next,
    Value<String?>? q3Mark,
    Value<String?>? q3Reflect,
    Value<String?>? q3Next,
    Value<String?>? freeNote,
  }) {
    return FeedbacksCompanion(
      id: id ?? this.id,
      scope: scope ?? this.scope,
      periodKey: periodKey ?? this.periodKey,
      goalText: goalText ?? this.goalText,
      result: result ?? this.result,
      achieved: achieved ?? this.achieved,
      successPrinciple: successPrinciple ?? this.successPrinciple,
      failCause: failCause ?? this.failCause,
      fixAction: fixAction ?? this.fixAction,
      q1Mark: q1Mark ?? this.q1Mark,
      q1Reflect: q1Reflect ?? this.q1Reflect,
      q1Next: q1Next ?? this.q1Next,
      q2Mark: q2Mark ?? this.q2Mark,
      q2Reflect: q2Reflect ?? this.q2Reflect,
      q2Next: q2Next ?? this.q2Next,
      q3Mark: q3Mark ?? this.q3Mark,
      q3Reflect: q3Reflect ?? this.q3Reflect,
      q3Next: q3Next ?? this.q3Next,
      freeNote: freeNote ?? this.freeNote,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    if (periodKey.present) {
      map['period_key'] = Variable<int>(periodKey.value);
    }
    if (goalText.present) {
      map['goal_text'] = Variable<String>(goalText.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (achieved.present) {
      map['achieved'] = Variable<bool>(achieved.value);
    }
    if (successPrinciple.present) {
      map['success_principle'] = Variable<String>(successPrinciple.value);
    }
    if (failCause.present) {
      map['fail_cause'] = Variable<String>(failCause.value);
    }
    if (fixAction.present) {
      map['fix_action'] = Variable<String>(fixAction.value);
    }
    if (q1Mark.present) {
      map['q1_mark'] = Variable<String>(q1Mark.value);
    }
    if (q1Reflect.present) {
      map['q1_reflect'] = Variable<String>(q1Reflect.value);
    }
    if (q1Next.present) {
      map['q1_next'] = Variable<String>(q1Next.value);
    }
    if (q2Mark.present) {
      map['q2_mark'] = Variable<String>(q2Mark.value);
    }
    if (q2Reflect.present) {
      map['q2_reflect'] = Variable<String>(q2Reflect.value);
    }
    if (q2Next.present) {
      map['q2_next'] = Variable<String>(q2Next.value);
    }
    if (q3Mark.present) {
      map['q3_mark'] = Variable<String>(q3Mark.value);
    }
    if (q3Reflect.present) {
      map['q3_reflect'] = Variable<String>(q3Reflect.value);
    }
    if (q3Next.present) {
      map['q3_next'] = Variable<String>(q3Next.value);
    }
    if (freeNote.present) {
      map['free_note'] = Variable<String>(freeNote.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeedbacksCompanion(')
          ..write('id: $id, ')
          ..write('scope: $scope, ')
          ..write('periodKey: $periodKey, ')
          ..write('goalText: $goalText, ')
          ..write('result: $result, ')
          ..write('achieved: $achieved, ')
          ..write('successPrinciple: $successPrinciple, ')
          ..write('failCause: $failCause, ')
          ..write('fixAction: $fixAction, ')
          ..write('q1Mark: $q1Mark, ')
          ..write('q1Reflect: $q1Reflect, ')
          ..write('q1Next: $q1Next, ')
          ..write('q2Mark: $q2Mark, ')
          ..write('q2Reflect: $q2Reflect, ')
          ..write('q2Next: $q2Next, ')
          ..write('q3Mark: $q3Mark, ')
          ..write('q3Reflect: $q3Reflect, ')
          ..write('q3Next: $q3Next, ')
          ..write('freeNote: $freeNote')
          ..write(')'))
        .toString();
  }
}

class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, Reminder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    check: () => type.isIn(const [
      'write_daily',
      'write_weekly',
      'plan_week',
      'goal_month',
      'feedback_month',
      'time_plan',
      'checkin',
      'block',
      'challenge',
      'todo',
      'custom',
      'event',
      'morning',
    ]),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<String> page = GeneratedColumn<String>(
    'page',
    aliasedName,
    false,
    check: () => page.isIn(const [
      'today',
      'weekly',
      'daily_fb',
      'tracker',
      'weekly_fb',
      'focus_board',
      'monthly_focus',
      'calendar',
      'challenges',
      'monthly_fb',
    ]),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<int> targetId = GeneratedColumn<int>(
    'target_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ruleMeta = const VerificationMeta('rule');
  @override
  late final GeneratedColumn<String> rule = GeneratedColumn<String>(
    'rule',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    page,
    targetId,
    rule,
    enabled,
    message,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reminder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    }
    if (data.containsKey('rule')) {
      context.handle(
        _ruleMeta,
        rule.isAcceptableOrUnknown(data['rule']!, _ruleMeta),
      );
    } else if (isInserting) {
      context.missing(_ruleMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Reminder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reminder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}page'],
      )!,
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_id'],
      ),
      rule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      ),
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }
}

class Reminder extends DataClass implements Insertable<Reminder> {
  final int id;
  final String type;
  final String page;
  final int? targetId;
  final String rule;
  final bool enabled;
  final String? message;
  const Reminder({
    required this.id,
    required this.type,
    required this.page,
    this.targetId,
    required this.rule,
    required this.enabled,
    this.message,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['type'] = Variable<String>(type);
    map['page'] = Variable<String>(page);
    if (!nullToAbsent || targetId != null) {
      map['target_id'] = Variable<int>(targetId);
    }
    map['rule'] = Variable<String>(rule);
    map['enabled'] = Variable<bool>(enabled);
    if (!nullToAbsent || message != null) {
      map['message'] = Variable<String>(message);
    }
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      id: Value(id),
      type: Value(type),
      page: Value(page),
      targetId: targetId == null && nullToAbsent
          ? const Value.absent()
          : Value(targetId),
      rule: Value(rule),
      enabled: Value(enabled),
      message: message == null && nullToAbsent
          ? const Value.absent()
          : Value(message),
    );
  }

  factory Reminder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reminder(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      page: serializer.fromJson<String>(json['page']),
      targetId: serializer.fromJson<int?>(json['targetId']),
      rule: serializer.fromJson<String>(json['rule']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      message: serializer.fromJson<String?>(json['message']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(type),
      'page': serializer.toJson<String>(page),
      'targetId': serializer.toJson<int?>(targetId),
      'rule': serializer.toJson<String>(rule),
      'enabled': serializer.toJson<bool>(enabled),
      'message': serializer.toJson<String?>(message),
    };
  }

  Reminder copyWith({
    int? id,
    String? type,
    String? page,
    Value<int?> targetId = const Value.absent(),
    String? rule,
    bool? enabled,
    Value<String?> message = const Value.absent(),
  }) => Reminder(
    id: id ?? this.id,
    type: type ?? this.type,
    page: page ?? this.page,
    targetId: targetId.present ? targetId.value : this.targetId,
    rule: rule ?? this.rule,
    enabled: enabled ?? this.enabled,
    message: message.present ? message.value : this.message,
  );
  Reminder copyWithCompanion(RemindersCompanion data) {
    return Reminder(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      page: data.page.present ? data.page.value : this.page,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      rule: data.rule.present ? data.rule.value : this.rule,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      message: data.message.present ? data.message.value : this.message,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reminder(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('page: $page, ')
          ..write('targetId: $targetId, ')
          ..write('rule: $rule, ')
          ..write('enabled: $enabled, ')
          ..write('message: $message')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, type, page, targetId, rule, enabled, message);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reminder &&
          other.id == this.id &&
          other.type == this.type &&
          other.page == this.page &&
          other.targetId == this.targetId &&
          other.rule == this.rule &&
          other.enabled == this.enabled &&
          other.message == this.message);
}

class RemindersCompanion extends UpdateCompanion<Reminder> {
  final Value<int> id;
  final Value<String> type;
  final Value<String> page;
  final Value<int?> targetId;
  final Value<String> rule;
  final Value<bool> enabled;
  final Value<String?> message;
  const RemindersCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.page = const Value.absent(),
    this.targetId = const Value.absent(),
    this.rule = const Value.absent(),
    this.enabled = const Value.absent(),
    this.message = const Value.absent(),
  });
  RemindersCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    required String page,
    this.targetId = const Value.absent(),
    required String rule,
    this.enabled = const Value.absent(),
    this.message = const Value.absent(),
  }) : type = Value(type),
       page = Value(page),
       rule = Value(rule);
  static Insertable<Reminder> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? page,
    Expression<int>? targetId,
    Expression<String>? rule,
    Expression<bool>? enabled,
    Expression<String>? message,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (page != null) 'page': page,
      if (targetId != null) 'target_id': targetId,
      if (rule != null) 'rule': rule,
      if (enabled != null) 'enabled': enabled,
      if (message != null) 'message': message,
    });
  }

  RemindersCompanion copyWith({
    Value<int>? id,
    Value<String>? type,
    Value<String>? page,
    Value<int?>? targetId,
    Value<String>? rule,
    Value<bool>? enabled,
    Value<String?>? message,
  }) {
    return RemindersCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      page: page ?? this.page,
      targetId: targetId ?? this.targetId,
      rule: rule ?? this.rule,
      enabled: enabled ?? this.enabled,
      message: message ?? this.message,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (page.present) {
      map['page'] = Variable<String>(page.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<int>(targetId.value);
    }
    if (rule.present) {
      map['rule'] = Variable<String>(rule.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('page: $page, ')
          ..write('targetId: $targetId, ')
          ..write('rule: $rule, ')
          ..write('enabled: $enabled, ')
          ..write('message: $message')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $RecurrencesTable recurrences = $RecurrencesTable(this);
  late final $TimeBlocksTable timeBlocks = $TimeBlocksTable(this);
  late final $RunningTimersTable runningTimers = $RunningTimersTable(this);
  late final $MonthsTable months = $MonthsTable(this);
  late final $FocusBoardItemsTable focusBoardItems = $FocusBoardItemsTable(
    this,
  );
  late final $MonthlyGoalsTable monthlyGoals = $MonthlyGoalsTable(this);
  late final $ActionItemsTable actionItems = $ActionItemsTable(this);
  late final $WeekPlanTextsTable weekPlanTexts = $WeekPlanTextsTable(this);
  late final $ChallengesTable challenges = $ChallengesTable(this);
  late final $ChallengeChecksTable challengeChecks = $ChallengeChecksTable(
    this,
  );
  late final $CalendarNotesTable calendarNotes = $CalendarNotesTable(this);
  late final $WeeksTable weeks = $WeeksTable(this);
  late final $TimeTrackerReviewsTable timeTrackerReviews =
      $TimeTrackerReviewsTable(this);
  late final $TodoItemsTable todoItems = $TodoItemsTable(this);
  late final $DailyFeedbacksTable dailyFeedbacks = $DailyFeedbacksTable(this);
  late final $FeedbacksTable feedbacks = $FeedbacksTable(this);
  late final $RemindersTable reminders = $RemindersTable(this);
  late final Index idxTimeBlocksStart = Index(
    'idx_time_blocks_start',
    'CREATE INDEX idx_time_blocks_start ON time_blocks (start_at)',
  );
  late final Index idxTimeBlocksKindStart = Index(
    'idx_time_blocks_kind_start',
    'CREATE INDEX idx_time_blocks_kind_start ON time_blocks (kind, start_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appSettings,
    categories,
    recurrences,
    timeBlocks,
    runningTimers,
    months,
    focusBoardItems,
    monthlyGoals,
    actionItems,
    weekPlanTexts,
    challenges,
    challengeChecks,
    calendarNotes,
    weeks,
    timeTrackerReviews,
    todoItems,
    dailyFeedbacks,
    feedbacks,
    reminders,
    idxTimeBlocksStart,
    idxTimeBlocksKindStart,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'time_blocks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('time_blocks', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recurrences',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('time_blocks', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'time_blocks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('running_timer', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'focus_board_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('monthly_goals', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'challenges',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('challenge_checks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'todo_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('todo_items', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<int> dayStartHour,
      Value<int> weekStart,
      Value<int> gridMinutes,
      Value<bool> autoConfirmPlan,
      Value<String> lastEntryKind,
      Value<String> background,
      Value<int> longTimerMinutes,
      Value<bool> onboarded,
      Value<int?> autoConfirmedThrough,
      Value<int?> todoPromptedDate,
      Value<bool> notificationsOn,
      Value<int?> dndStartMinute,
      Value<int?> dndEndMinute,
      Value<bool> remindersSeeded,
      Value<String> themeMode,
      Value<bool> appLock,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<int> dayStartHour,
      Value<int> weekStart,
      Value<int> gridMinutes,
      Value<bool> autoConfirmPlan,
      Value<String> lastEntryKind,
      Value<String> background,
      Value<int> longTimerMinutes,
      Value<bool> onboarded,
      Value<int?> autoConfirmedThrough,
      Value<int?> todoPromptedDate,
      Value<bool> notificationsOn,
      Value<int?> dndStartMinute,
      Value<int?> dndEndMinute,
      Value<bool> remindersSeeded,
      Value<String> themeMode,
      Value<bool> appLock,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayStartHour => $composableBuilder(
    column: $table.dayStartHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gridMinutes => $composableBuilder(
    column: $table.gridMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoConfirmPlan => $composableBuilder(
    column: $table.autoConfirmPlan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastEntryKind => $composableBuilder(
    column: $table.lastEntryKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get background => $composableBuilder(
    column: $table.background,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get longTimerMinutes => $composableBuilder(
    column: $table.longTimerMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboarded => $composableBuilder(
    column: $table.onboarded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get autoConfirmedThrough => $composableBuilder(
    column: $table.autoConfirmedThrough,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get todoPromptedDate => $composableBuilder(
    column: $table.todoPromptedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationsOn => $composableBuilder(
    column: $table.notificationsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dndStartMinute => $composableBuilder(
    column: $table.dndStartMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dndEndMinute => $composableBuilder(
    column: $table.dndEndMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get remindersSeeded => $composableBuilder(
    column: $table.remindersSeeded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get appLock => $composableBuilder(
    column: $table.appLock,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayStartHour => $composableBuilder(
    column: $table.dayStartHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gridMinutes => $composableBuilder(
    column: $table.gridMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoConfirmPlan => $composableBuilder(
    column: $table.autoConfirmPlan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastEntryKind => $composableBuilder(
    column: $table.lastEntryKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get background => $composableBuilder(
    column: $table.background,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get longTimerMinutes => $composableBuilder(
    column: $table.longTimerMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboarded => $composableBuilder(
    column: $table.onboarded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get autoConfirmedThrough => $composableBuilder(
    column: $table.autoConfirmedThrough,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get todoPromptedDate => $composableBuilder(
    column: $table.todoPromptedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationsOn => $composableBuilder(
    column: $table.notificationsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dndStartMinute => $composableBuilder(
    column: $table.dndStartMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dndEndMinute => $composableBuilder(
    column: $table.dndEndMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get remindersSeeded => $composableBuilder(
    column: $table.remindersSeeded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get appLock => $composableBuilder(
    column: $table.appLock,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dayStartHour => $composableBuilder(
    column: $table.dayStartHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weekStart =>
      $composableBuilder(column: $table.weekStart, builder: (column) => column);

  GeneratedColumn<int> get gridMinutes => $composableBuilder(
    column: $table.gridMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoConfirmPlan => $composableBuilder(
    column: $table.autoConfirmPlan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastEntryKind => $composableBuilder(
    column: $table.lastEntryKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get background => $composableBuilder(
    column: $table.background,
    builder: (column) => column,
  );

  GeneratedColumn<int> get longTimerMinutes => $composableBuilder(
    column: $table.longTimerMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get onboarded =>
      $composableBuilder(column: $table.onboarded, builder: (column) => column);

  GeneratedColumn<int> get autoConfirmedThrough => $composableBuilder(
    column: $table.autoConfirmedThrough,
    builder: (column) => column,
  );

  GeneratedColumn<int> get todoPromptedDate => $composableBuilder(
    column: $table.todoPromptedDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationsOn => $composableBuilder(
    column: $table.notificationsOn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dndStartMinute => $composableBuilder(
    column: $table.dndStartMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dndEndMinute => $composableBuilder(
    column: $table.dndEndMinute,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get remindersSeeded => $composableBuilder(
    column: $table.remindersSeeded,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<bool> get appLock =>
      $composableBuilder(column: $table.appLock, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> dayStartHour = const Value.absent(),
                Value<int> weekStart = const Value.absent(),
                Value<int> gridMinutes = const Value.absent(),
                Value<bool> autoConfirmPlan = const Value.absent(),
                Value<String> lastEntryKind = const Value.absent(),
                Value<String> background = const Value.absent(),
                Value<int> longTimerMinutes = const Value.absent(),
                Value<bool> onboarded = const Value.absent(),
                Value<int?> autoConfirmedThrough = const Value.absent(),
                Value<int?> todoPromptedDate = const Value.absent(),
                Value<bool> notificationsOn = const Value.absent(),
                Value<int?> dndStartMinute = const Value.absent(),
                Value<int?> dndEndMinute = const Value.absent(),
                Value<bool> remindersSeeded = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<bool> appLock = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                dayStartHour: dayStartHour,
                weekStart: weekStart,
                gridMinutes: gridMinutes,
                autoConfirmPlan: autoConfirmPlan,
                lastEntryKind: lastEntryKind,
                background: background,
                longTimerMinutes: longTimerMinutes,
                onboarded: onboarded,
                autoConfirmedThrough: autoConfirmedThrough,
                todoPromptedDate: todoPromptedDate,
                notificationsOn: notificationsOn,
                dndStartMinute: dndStartMinute,
                dndEndMinute: dndEndMinute,
                remindersSeeded: remindersSeeded,
                themeMode: themeMode,
                appLock: appLock,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> dayStartHour = const Value.absent(),
                Value<int> weekStart = const Value.absent(),
                Value<int> gridMinutes = const Value.absent(),
                Value<bool> autoConfirmPlan = const Value.absent(),
                Value<String> lastEntryKind = const Value.absent(),
                Value<String> background = const Value.absent(),
                Value<int> longTimerMinutes = const Value.absent(),
                Value<bool> onboarded = const Value.absent(),
                Value<int?> autoConfirmedThrough = const Value.absent(),
                Value<int?> todoPromptedDate = const Value.absent(),
                Value<bool> notificationsOn = const Value.absent(),
                Value<int?> dndStartMinute = const Value.absent(),
                Value<int?> dndEndMinute = const Value.absent(),
                Value<bool> remindersSeeded = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<bool> appLock = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                dayStartHour: dayStartHour,
                weekStart: weekStart,
                gridMinutes: gridMinutes,
                autoConfirmPlan: autoConfirmPlan,
                lastEntryKind: lastEntryKind,
                background: background,
                longTimerMinutes: longTimerMinutes,
                onboarded: onboarded,
                autoConfirmedThrough: autoConfirmedThrough,
                todoPromptedDate: todoPromptedDate,
                notificationsOn: notificationsOn,
                dndStartMinute: dndStartMinute,
                dndEndMinute: dndEndMinute,
                remindersSeeded: remindersSeeded,
                themeMode: themeMode,
                appLock: appLock,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  Value<int> id,
  required String name,
  required String type,
  required int color,
  Value<String?> icon,
  Value<bool> isFavorite,
  Value<int> sortOrder,
  Value<bool> archived,
  required int createdAt,
  Value<String?> defaultAlarm,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> type,
  Value<int> color,
  Value<String?> icon,
  Value<bool> isFavorite,
  Value<int> sortOrder,
  Value<bool> archived,
  Value<int> createdAt,
  Value<String?> defaultAlarm,
});

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, CategoryEntry> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RecurrencesTable, List<Recurrence>>
  _recurrencesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recurrences,
    aliasName: 'categories__id__recurrences__category_id',
  );

  $$RecurrencesTableProcessedTableManager get recurrencesRefs {
    final manager = $$RecurrencesTableTableManager(
      $_db,
      $_db.recurrences,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recurrencesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TimeBlocksTable, List<TimeBlock>>
  _timeBlocksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.timeBlocks,
    aliasName: 'categories__id__time_blocks__category_id',
  );

  $$TimeBlocksTableProcessedTableManager get timeBlocksRefs {
    final manager = $$TimeBlocksTableTableManager(
      $_db,
      $_db.timeBlocks,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_timeBlocksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RunningTimersTable, List<RunningTimer>>
  _runningTimersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.runningTimers,
    aliasName: 'categories__id__running_timer__category_id',
  );

  $$RunningTimersTableProcessedTableManager get runningTimersRefs {
    final manager = $$RunningTimersTableTableManager(
      $_db,
      $_db.runningTimers,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_runningTimersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultAlarm => $composableBuilder(
    column: $table.defaultAlarm,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> recurrencesRefs(
    Expression<bool> Function($$RecurrencesTableFilterComposer f) f,
  ) {
    final $$RecurrencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrences,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurrencesTableFilterComposer(
            $db: $db,
            $table: $db.recurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> timeBlocksRefs(
    Expression<bool> Function($$TimeBlocksTableFilterComposer f) f,
  ) {
    final $$TimeBlocksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timeBlocks,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeBlocksTableFilterComposer(
            $db: $db,
            $table: $db.timeBlocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> runningTimersRefs(
    Expression<bool> Function($$RunningTimersTableFilterComposer f) f,
  ) {
    final $$RunningTimersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.runningTimers,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RunningTimersTableFilterComposer(
            $db: $db,
            $table: $db.runningTimers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultAlarm => $composableBuilder(
    column: $table.defaultAlarm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get defaultAlarm => $composableBuilder(
    column: $table.defaultAlarm,
    builder: (column) => column,
  );

  Expression<T> recurrencesRefs<T extends Object>(
    Expression<T> Function($$RecurrencesTableAnnotationComposer a) f,
  ) {
    final $$RecurrencesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrences,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurrencesTableAnnotationComposer(
            $db: $db,
            $table: $db.recurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> timeBlocksRefs<T extends Object>(
    Expression<T> Function($$TimeBlocksTableAnnotationComposer a) f,
  ) {
    final $$TimeBlocksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timeBlocks,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeBlocksTableAnnotationComposer(
            $db: $db,
            $table: $db.timeBlocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> runningTimersRefs<T extends Object>(
    Expression<T> Function($$RunningTimersTableAnnotationComposer a) f,
  ) {
    final $$RunningTimersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.runningTimers,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RunningTimersTableAnnotationComposer(
            $db: $db,
            $table: $db.runningTimers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          CategoryEntry,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (CategoryEntry, $$CategoriesTableReferences),
          CategoryEntry,
          PrefetchHooks Function({
            bool recurrencesRefs,
            bool timeBlocksRefs,
            bool runningTimersRefs,
          })
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> defaultAlarm = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                type: type,
                color: color,
                icon: icon,
                isFavorite: isFavorite,
                sortOrder: sortOrder,
                archived: archived,
                createdAt: createdAt,
                defaultAlarm: defaultAlarm,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String type,
                required int color,
                Value<String?> icon = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                required int createdAt,
                Value<String?> defaultAlarm = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                type: type,
                color: color,
                icon: icon,
                isFavorite: isFavorite,
                sortOrder: sortOrder,
                archived: archived,
                createdAt: createdAt,
                defaultAlarm: defaultAlarm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, CategoryEntry>(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                recurrencesRefs = false,
                timeBlocksRefs = false,
                runningTimersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (recurrencesRefs) db.recurrences,
                    if (timeBlocksRefs) db.timeBlocks,
                    if (runningTimersRefs) db.runningTimers,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (recurrencesRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryEntry,
                          $CategoriesTable,
                          Recurrence,
                          $RecurrencesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._recurrencesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).recurrencesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                      if (timeBlocksRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryEntry,
                          $CategoriesTable,
                          TimeBlock,
                          $TimeBlocksTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._timeBlocksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).timeBlocksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                      if (runningTimersRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryEntry,
                          $CategoriesTable,
                          RunningTimer,
                          $RunningTimersTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._runningTimersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).runningTimersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      CategoryEntry,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (CategoryEntry, $$CategoriesTableReferences),
      CategoryEntry,
      PrefetchHooks Function({
        bool recurrencesRefs,
        bool timeBlocksRefs,
        bool runningTimersRefs,
      })
    >;
typedef $$RecurrencesTableCreateCompanionBuilder =
    RecurrencesCompanion Function({
      Value<int> id,
      required String rule,
      Value<int> weekdayMask,
      required int startMinute,
      required int durationMinutes,
      required int categoryId,
      Value<String?> title,
      Value<int?> untilDateKey,
      Value<int> startDateKey,
      Value<int?> generatedUntil,
      Value<String?> note,
    });
typedef $$RecurrencesTableUpdateCompanionBuilder =
    RecurrencesCompanion Function({
      Value<int> id,
      Value<String> rule,
      Value<int> weekdayMask,
      Value<int> startMinute,
      Value<int> durationMinutes,
      Value<int> categoryId,
      Value<String?> title,
      Value<int?> untilDateKey,
      Value<int> startDateKey,
      Value<int?> generatedUntil,
      Value<String?> note,
    });

final class $$RecurrencesTableReferences
    extends BaseReferences<_$AppDatabase, $RecurrencesTable, Recurrence> {
  $$RecurrencesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('recurrences__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TimeBlocksTable, List<TimeBlock>>
  _timeBlocksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.timeBlocks,
    aliasName: 'recurrences__id__time_blocks__recurrence_id',
  );

  $$TimeBlocksTableProcessedTableManager get timeBlocksRefs {
    final manager = $$TimeBlocksTableTableManager(
      $_db,
      $_db.timeBlocks,
    ).filter((f) => f.recurrenceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_timeBlocksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RecurrencesTableFilterComposer
    extends Composer<_$AppDatabase, $RecurrencesTable> {
  $$RecurrencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rule => $composableBuilder(
    column: $table.rule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdayMask => $composableBuilder(
    column: $table.weekdayMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get untilDateKey => $composableBuilder(
    column: $table.untilDateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startDateKey => $composableBuilder(
    column: $table.startDateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get generatedUntil => $composableBuilder(
    column: $table.generatedUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> timeBlocksRefs(
    Expression<bool> Function($$TimeBlocksTableFilterComposer f) f,
  ) {
    final $$TimeBlocksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timeBlocks,
      getReferencedColumn: (t) => t.recurrenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeBlocksTableFilterComposer(
            $db: $db,
            $table: $db.timeBlocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecurrencesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecurrencesTable> {
  $$RecurrencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rule => $composableBuilder(
    column: $table.rule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdayMask => $composableBuilder(
    column: $table.weekdayMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get untilDateKey => $composableBuilder(
    column: $table.untilDateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startDateKey => $composableBuilder(
    column: $table.startDateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get generatedUntil => $composableBuilder(
    column: $table.generatedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecurrencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecurrencesTable> {
  $$RecurrencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get rule =>
      $composableBuilder(column: $table.rule, builder: (column) => column);

  GeneratedColumn<int> get weekdayMask => $composableBuilder(
    column: $table.weekdayMask,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get untilDateKey => $composableBuilder(
    column: $table.untilDateKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startDateKey => $composableBuilder(
    column: $table.startDateKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get generatedUntil => $composableBuilder(
    column: $table.generatedUntil,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> timeBlocksRefs<T extends Object>(
    Expression<T> Function($$TimeBlocksTableAnnotationComposer a) f,
  ) {
    final $$TimeBlocksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timeBlocks,
      getReferencedColumn: (t) => t.recurrenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeBlocksTableAnnotationComposer(
            $db: $db,
            $table: $db.timeBlocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecurrencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecurrencesTable,
          Recurrence,
          $$RecurrencesTableFilterComposer,
          $$RecurrencesTableOrderingComposer,
          $$RecurrencesTableAnnotationComposer,
          $$RecurrencesTableCreateCompanionBuilder,
          $$RecurrencesTableUpdateCompanionBuilder,
          (Recurrence, $$RecurrencesTableReferences),
          Recurrence,
          PrefetchHooks Function({bool categoryId, bool timeBlocksRefs})
        > {
  $$RecurrencesTableTableManager(_$AppDatabase db, $RecurrencesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecurrencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecurrencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecurrencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> rule = const Value.absent(),
                Value<int> weekdayMask = const Value.absent(),
                Value<int> startMinute = const Value.absent(),
                Value<int> durationMinutes = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<int?> untilDateKey = const Value.absent(),
                Value<int> startDateKey = const Value.absent(),
                Value<int?> generatedUntil = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => RecurrencesCompanion(
                id: id,
                rule: rule,
                weekdayMask: weekdayMask,
                startMinute: startMinute,
                durationMinutes: durationMinutes,
                categoryId: categoryId,
                title: title,
                untilDateKey: untilDateKey,
                startDateKey: startDateKey,
                generatedUntil: generatedUntil,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String rule,
                Value<int> weekdayMask = const Value.absent(),
                required int startMinute,
                required int durationMinutes,
                required int categoryId,
                Value<String?> title = const Value.absent(),
                Value<int?> untilDateKey = const Value.absent(),
                Value<int> startDateKey = const Value.absent(),
                Value<int?> generatedUntil = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => RecurrencesCompanion.insert(
                id: id,
                rule: rule,
                weekdayMask: weekdayMask,
                startMinute: startMinute,
                durationMinutes: durationMinutes,
                categoryId: categoryId,
                title: title,
                untilDateKey: untilDateKey,
                startDateKey: startDateKey,
                generatedUntil: generatedUntil,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecurrencesTable, Recurrence>(table),
                  $$RecurrencesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({categoryId = false, timeBlocksRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (timeBlocksRefs) db.timeBlocks],
                  addJoins:
                      <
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
                          dynamic
                        >
                      >(state) {
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$RecurrencesTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$RecurrencesTableReferences
                                ._categoryIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (timeBlocksRefs)
                        await $_getPrefetchedDataByColumns<
                          Recurrence,
                          $RecurrencesTable,
                          TimeBlock,
                          $TimeBlocksTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecurrencesTableReferences
                              ._timeBlocksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecurrencesTableReferences(
                                db,
                                table,
                                p0,
                              ).timeBlocksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'recurrence_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RecurrencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecurrencesTable,
      Recurrence,
      $$RecurrencesTableFilterComposer,
      $$RecurrencesTableOrderingComposer,
      $$RecurrencesTableAnnotationComposer,
      $$RecurrencesTableCreateCompanionBuilder,
      $$RecurrencesTableUpdateCompanionBuilder,
      (Recurrence, $$RecurrencesTableReferences),
      Recurrence,
      PrefetchHooks Function({bool categoryId, bool timeBlocksRefs})
    >;
typedef $$TimeBlocksTableCreateCompanionBuilder = TimeBlocksCompanion Function({
  Value<int> id,
  required String kind,
  required int categoryId,
  Value<String?> title,
  required int startAt,
  required int endAt,
  Value<String?> note,
  Value<String?> tags,
  Value<String?> planStatus,
  Value<int?> planBlockId,
  Value<int?> recurrenceId,
  required int createdAt,
  required int updatedAt,
});
typedef $$TimeBlocksTableUpdateCompanionBuilder = TimeBlocksCompanion Function({
  Value<int> id,
  Value<String> kind,
  Value<int> categoryId,
  Value<String?> title,
  Value<int> startAt,
  Value<int> endAt,
  Value<String?> note,
  Value<String?> tags,
  Value<String?> planStatus,
  Value<int?> planBlockId,
  Value<int?> recurrenceId,
  Value<int> createdAt,
  Value<int> updatedAt,
});

final class $$TimeBlocksTableReferences
    extends BaseReferences<_$AppDatabase, $TimeBlocksTable, TimeBlock> {
  $$TimeBlocksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('time_blocks__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TimeBlocksTable _planBlockIdTable(_$AppDatabase db) =>
      db.timeBlocks.createAlias('time_blocks__plan_block_id__time_blocks__id');

  $$TimeBlocksTableProcessedTableManager? get planBlockId {
    final $_column = $_itemColumn<int>('plan_block_id');
    if ($_column == null) return null;
    final manager = $$TimeBlocksTableTableManager(
      $_db,
      $_db.timeBlocks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planBlockIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RecurrencesTable _recurrenceIdTable(_$AppDatabase db) =>
      db.recurrences.createAlias('time_blocks__recurrence_id__recurrences__id');

  $$RecurrencesTableProcessedTableManager? get recurrenceId {
    final $_column = $_itemColumn<int>('recurrence_id');
    if ($_column == null) return null;
    final manager = $$RecurrencesTableTableManager(
      $_db,
      $_db.recurrences,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recurrenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RunningTimersTable, List<RunningTimer>>
  _runningTimersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.runningTimers,
    aliasName: 'time_blocks__id__running_timer__plan_block_id',
  );

  $$RunningTimersTableProcessedTableManager get runningTimersRefs {
    final manager = $$RunningTimersTableTableManager(
      $_db,
      $_db.runningTimers,
    ).filter((f) => f.planBlockId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_runningTimersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TimeBlocksTableFilterComposer
    extends Composer<_$AppDatabase, $TimeBlocksTable> {
  $$TimeBlocksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planStatus => $composableBuilder(
    column: $table.planStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TimeBlocksTableFilterComposer get planBlockId {
    final $$TimeBlocksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planBlockId,
      referencedTable: $db.timeBlocks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeBlocksTableFilterComposer(
            $db: $db,
            $table: $db.timeBlocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecurrencesTableFilterComposer get recurrenceId {
    final $$RecurrencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recurrenceId,
      referencedTable: $db.recurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurrencesTableFilterComposer(
            $db: $db,
            $table: $db.recurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> runningTimersRefs(
    Expression<bool> Function($$RunningTimersTableFilterComposer f) f,
  ) {
    final $$RunningTimersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.runningTimers,
      getReferencedColumn: (t) => t.planBlockId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RunningTimersTableFilterComposer(
            $db: $db,
            $table: $db.runningTimers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TimeBlocksTableOrderingComposer
    extends Composer<_$AppDatabase, $TimeBlocksTable> {
  $$TimeBlocksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planStatus => $composableBuilder(
    column: $table.planStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TimeBlocksTableOrderingComposer get planBlockId {
    final $$TimeBlocksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planBlockId,
      referencedTable: $db.timeBlocks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeBlocksTableOrderingComposer(
            $db: $db,
            $table: $db.timeBlocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecurrencesTableOrderingComposer get recurrenceId {
    final $$RecurrencesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recurrenceId,
      referencedTable: $db.recurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurrencesTableOrderingComposer(
            $db: $db,
            $table: $db.recurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimeBlocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TimeBlocksTable> {
  $$TimeBlocksTableAnnotationComposer({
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

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get startAt =>
      $composableBuilder(column: $table.startAt, builder: (column) => column);

  GeneratedColumn<int> get endAt =>
      $composableBuilder(column: $table.endAt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get planStatus => $composableBuilder(
    column: $table.planStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TimeBlocksTableAnnotationComposer get planBlockId {
    final $$TimeBlocksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planBlockId,
      referencedTable: $db.timeBlocks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeBlocksTableAnnotationComposer(
            $db: $db,
            $table: $db.timeBlocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecurrencesTableAnnotationComposer get recurrenceId {
    final $$RecurrencesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recurrenceId,
      referencedTable: $db.recurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurrencesTableAnnotationComposer(
            $db: $db,
            $table: $db.recurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> runningTimersRefs<T extends Object>(
    Expression<T> Function($$RunningTimersTableAnnotationComposer a) f,
  ) {
    final $$RunningTimersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.runningTimers,
      getReferencedColumn: (t) => t.planBlockId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RunningTimersTableAnnotationComposer(
            $db: $db,
            $table: $db.runningTimers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TimeBlocksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TimeBlocksTable,
          TimeBlock,
          $$TimeBlocksTableFilterComposer,
          $$TimeBlocksTableOrderingComposer,
          $$TimeBlocksTableAnnotationComposer,
          $$TimeBlocksTableCreateCompanionBuilder,
          $$TimeBlocksTableUpdateCompanionBuilder,
          (TimeBlock, $$TimeBlocksTableReferences),
          TimeBlock,
          PrefetchHooks Function({
            bool categoryId,
            bool planBlockId,
            bool recurrenceId,
            bool runningTimersRefs,
          })
        > {
  $$TimeBlocksTableTableManager(_$AppDatabase db, $TimeBlocksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TimeBlocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TimeBlocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TimeBlocksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<int> startAt = const Value.absent(),
                Value<int> endAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> tags = const Value.absent(),
                Value<String?> planStatus = const Value.absent(),
                Value<int?> planBlockId = const Value.absent(),
                Value<int?> recurrenceId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => TimeBlocksCompanion(
                id: id,
                kind: kind,
                categoryId: categoryId,
                title: title,
                startAt: startAt,
                endAt: endAt,
                note: note,
                tags: tags,
                planStatus: planStatus,
                planBlockId: planBlockId,
                recurrenceId: recurrenceId,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                required int categoryId,
                Value<String?> title = const Value.absent(),
                required int startAt,
                required int endAt,
                Value<String?> note = const Value.absent(),
                Value<String?> tags = const Value.absent(),
                Value<String?> planStatus = const Value.absent(),
                Value<int?> planBlockId = const Value.absent(),
                Value<int?> recurrenceId = const Value.absent(),
                required int createdAt,
                required int updatedAt,
              }) => TimeBlocksCompanion.insert(
                id: id,
                kind: kind,
                categoryId: categoryId,
                title: title,
                startAt: startAt,
                endAt: endAt,
                note: note,
                tags: tags,
                planStatus: planStatus,
                planBlockId: planBlockId,
                recurrenceId: recurrenceId,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TimeBlocksTable, TimeBlock>(table),
                  $$TimeBlocksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryId = false,
                planBlockId = false,
                recurrenceId = false,
                runningTimersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (runningTimersRefs) db.runningTimers,
                  ],
                  addJoins:
                      <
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
                          dynamic
                        >
                      >(state) {
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$TimeBlocksTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$TimeBlocksTableReferences
                                ._categoryIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (planBlockId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planBlockId,
                            referencedTable: $$TimeBlocksTableReferences
                                ._planBlockIdTable(db),
                            referencedColumn: $$TimeBlocksTableReferences
                                ._planBlockIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (recurrenceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.recurrenceId,
                            referencedTable: $$TimeBlocksTableReferences
                                ._recurrenceIdTable(db),
                            referencedColumn: $$TimeBlocksTableReferences
                                ._recurrenceIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (runningTimersRefs)
                        await $_getPrefetchedDataByColumns<
                          TimeBlock,
                          $TimeBlocksTable,
                          RunningTimer,
                          $RunningTimersTable
                        >(
                          currentTable: table,
                          referencedTable: $$TimeBlocksTableReferences
                              ._runningTimersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TimeBlocksTableReferences(
                                db,
                                table,
                                p0,
                              ).runningTimersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_block_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TimeBlocksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TimeBlocksTable,
      TimeBlock,
      $$TimeBlocksTableFilterComposer,
      $$TimeBlocksTableOrderingComposer,
      $$TimeBlocksTableAnnotationComposer,
      $$TimeBlocksTableCreateCompanionBuilder,
      $$TimeBlocksTableUpdateCompanionBuilder,
      (TimeBlock, $$TimeBlocksTableReferences),
      TimeBlock,
      PrefetchHooks Function({
        bool categoryId,
        bool planBlockId,
        bool recurrenceId,
        bool runningTimersRefs,
      })
    >;
typedef $$RunningTimersTableCreateCompanionBuilder =
    RunningTimersCompanion Function({
      Value<int> id,
      required int categoryId,
      Value<String?> title,
      required int startedAt,
      Value<int?> planBlockId,
    });
typedef $$RunningTimersTableUpdateCompanionBuilder =
    RunningTimersCompanion Function({
      Value<int> id,
      Value<int> categoryId,
      Value<String?> title,
      Value<int> startedAt,
      Value<int?> planBlockId,
    });

final class $$RunningTimersTableReferences
    extends BaseReferences<_$AppDatabase, $RunningTimersTable, RunningTimer> {
  $$RunningTimersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('running_timer__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TimeBlocksTable _planBlockIdTable(_$AppDatabase db) => db.timeBlocks
      .createAlias('running_timer__plan_block_id__time_blocks__id');

  $$TimeBlocksTableProcessedTableManager? get planBlockId {
    final $_column = $_itemColumn<int>('plan_block_id');
    if ($_column == null) return null;
    final manager = $$TimeBlocksTableTableManager(
      $_db,
      $_db.timeBlocks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planBlockIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RunningTimersTableFilterComposer
    extends Composer<_$AppDatabase, $RunningTimersTable> {
  $$RunningTimersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TimeBlocksTableFilterComposer get planBlockId {
    final $$TimeBlocksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planBlockId,
      referencedTable: $db.timeBlocks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeBlocksTableFilterComposer(
            $db: $db,
            $table: $db.timeBlocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RunningTimersTableOrderingComposer
    extends Composer<_$AppDatabase, $RunningTimersTable> {
  $$RunningTimersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TimeBlocksTableOrderingComposer get planBlockId {
    final $$TimeBlocksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planBlockId,
      referencedTable: $db.timeBlocks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeBlocksTableOrderingComposer(
            $db: $db,
            $table: $db.timeBlocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RunningTimersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RunningTimersTable> {
  $$RunningTimersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TimeBlocksTableAnnotationComposer get planBlockId {
    final $$TimeBlocksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planBlockId,
      referencedTable: $db.timeBlocks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeBlocksTableAnnotationComposer(
            $db: $db,
            $table: $db.timeBlocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RunningTimersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RunningTimersTable,
          RunningTimer,
          $$RunningTimersTableFilterComposer,
          $$RunningTimersTableOrderingComposer,
          $$RunningTimersTableAnnotationComposer,
          $$RunningTimersTableCreateCompanionBuilder,
          $$RunningTimersTableUpdateCompanionBuilder,
          (RunningTimer, $$RunningTimersTableReferences),
          RunningTimer,
          PrefetchHooks Function({bool categoryId, bool planBlockId})
        > {
  $$RunningTimersTableTableManager(_$AppDatabase db, $RunningTimersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RunningTimersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RunningTimersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RunningTimersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int?> planBlockId = const Value.absent(),
              }) => RunningTimersCompanion(
                id: id,
                categoryId: categoryId,
                title: title,
                startedAt: startedAt,
                planBlockId: planBlockId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int categoryId,
                Value<String?> title = const Value.absent(),
                required int startedAt,
                Value<int?> planBlockId = const Value.absent(),
              }) => RunningTimersCompanion.insert(
                id: id,
                categoryId: categoryId,
                title: title,
                startedAt: startedAt,
                planBlockId: planBlockId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RunningTimersTable, RunningTimer>(table),
                  $$RunningTimersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false, planBlockId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable: $$RunningTimersTableReferences
                            ._categoryIdTable(db),
                        referencedColumn: $$RunningTimersTableReferences
                            ._categoryIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (planBlockId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.planBlockId,
                        referencedTable: $$RunningTimersTableReferences
                            ._planBlockIdTable(db),
                        referencedColumn: $$RunningTimersTableReferences
                            ._planBlockIdTable(db)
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
        ),
      );
}

typedef $$RunningTimersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RunningTimersTable,
      RunningTimer,
      $$RunningTimersTableFilterComposer,
      $$RunningTimersTableOrderingComposer,
      $$RunningTimersTableAnnotationComposer,
      $$RunningTimersTableCreateCompanionBuilder,
      $$RunningTimersTableUpdateCompanionBuilder,
      (RunningTimer, $$RunningTimersTableReferences),
      RunningTimer,
      PrefetchHooks Function({bool categoryId, bool planBlockId})
    >;
typedef $$MonthsTableCreateCompanionBuilder = MonthsCompanion Function({
  Value<int> monthKey,
  Value<String?> timeSlots,
  Value<String?> timeSlotCustom,
  Value<String?> place,
  Value<int?> planStartMinute,
  Value<int?> planEndMinute,
  Value<int?> dailyMinutes,
  Value<int?> weeklyMinutes,
  Value<String?> smartText,
  Value<String?> smartParentGoal,
  Value<bool> smartS,
  Value<bool> smartM,
  Value<bool> smartA,
  Value<bool> smartR,
  Value<bool> smartT,
});
typedef $$MonthsTableUpdateCompanionBuilder = MonthsCompanion Function({
  Value<int> monthKey,
  Value<String?> timeSlots,
  Value<String?> timeSlotCustom,
  Value<String?> place,
  Value<int?> planStartMinute,
  Value<int?> planEndMinute,
  Value<int?> dailyMinutes,
  Value<int?> weeklyMinutes,
  Value<String?> smartText,
  Value<String?> smartParentGoal,
  Value<bool> smartS,
  Value<bool> smartM,
  Value<bool> smartA,
  Value<bool> smartR,
  Value<bool> smartT,
});

class $$MonthsTableFilterComposer
    extends Composer<_$AppDatabase, $MonthsTable> {
  $$MonthsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeSlots => $composableBuilder(
    column: $table.timeSlots,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeSlotCustom => $composableBuilder(
    column: $table.timeSlotCustom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get planStartMinute => $composableBuilder(
    column: $table.planStartMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get planEndMinute => $composableBuilder(
    column: $table.planEndMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyMinutes => $composableBuilder(
    column: $table.dailyMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weeklyMinutes => $composableBuilder(
    column: $table.weeklyMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smartText => $composableBuilder(
    column: $table.smartText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smartParentGoal => $composableBuilder(
    column: $table.smartParentGoal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get smartS => $composableBuilder(
    column: $table.smartS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get smartM => $composableBuilder(
    column: $table.smartM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get smartA => $composableBuilder(
    column: $table.smartA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get smartR => $composableBuilder(
    column: $table.smartR,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get smartT => $composableBuilder(
    column: $table.smartT,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MonthsTableOrderingComposer
    extends Composer<_$AppDatabase, $MonthsTable> {
  $$MonthsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeSlots => $composableBuilder(
    column: $table.timeSlots,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeSlotCustom => $composableBuilder(
    column: $table.timeSlotCustom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get planStartMinute => $composableBuilder(
    column: $table.planStartMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get planEndMinute => $composableBuilder(
    column: $table.planEndMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyMinutes => $composableBuilder(
    column: $table.dailyMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weeklyMinutes => $composableBuilder(
    column: $table.weeklyMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smartText => $composableBuilder(
    column: $table.smartText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smartParentGoal => $composableBuilder(
    column: $table.smartParentGoal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get smartS => $composableBuilder(
    column: $table.smartS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get smartM => $composableBuilder(
    column: $table.smartM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get smartA => $composableBuilder(
    column: $table.smartA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get smartR => $composableBuilder(
    column: $table.smartR,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get smartT => $composableBuilder(
    column: $table.smartT,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MonthsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MonthsTable> {
  $$MonthsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get monthKey =>
      $composableBuilder(column: $table.monthKey, builder: (column) => column);

  GeneratedColumn<String> get timeSlots =>
      $composableBuilder(column: $table.timeSlots, builder: (column) => column);

  GeneratedColumn<String> get timeSlotCustom => $composableBuilder(
    column: $table.timeSlotCustom,
    builder: (column) => column,
  );

  GeneratedColumn<String> get place =>
      $composableBuilder(column: $table.place, builder: (column) => column);

  GeneratedColumn<int> get planStartMinute => $composableBuilder(
    column: $table.planStartMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get planEndMinute => $composableBuilder(
    column: $table.planEndMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyMinutes => $composableBuilder(
    column: $table.dailyMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weeklyMinutes => $composableBuilder(
    column: $table.weeklyMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get smartText =>
      $composableBuilder(column: $table.smartText, builder: (column) => column);

  GeneratedColumn<String> get smartParentGoal => $composableBuilder(
    column: $table.smartParentGoal,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get smartS =>
      $composableBuilder(column: $table.smartS, builder: (column) => column);

  GeneratedColumn<bool> get smartM =>
      $composableBuilder(column: $table.smartM, builder: (column) => column);

  GeneratedColumn<bool> get smartA =>
      $composableBuilder(column: $table.smartA, builder: (column) => column);

  GeneratedColumn<bool> get smartR =>
      $composableBuilder(column: $table.smartR, builder: (column) => column);

  GeneratedColumn<bool> get smartT =>
      $composableBuilder(column: $table.smartT, builder: (column) => column);
}

class $$MonthsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MonthsTable,
          Month,
          $$MonthsTableFilterComposer,
          $$MonthsTableOrderingComposer,
          $$MonthsTableAnnotationComposer,
          $$MonthsTableCreateCompanionBuilder,
          $$MonthsTableUpdateCompanionBuilder,
          (Month, BaseReferences<_$AppDatabase, $MonthsTable, Month>),
          Month,
          PrefetchHooks Function()
        > {
  $$MonthsTableTableManager(_$AppDatabase db, $MonthsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MonthsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MonthsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> monthKey = const Value.absent(),
                Value<String?> timeSlots = const Value.absent(),
                Value<String?> timeSlotCustom = const Value.absent(),
                Value<String?> place = const Value.absent(),
                Value<int?> planStartMinute = const Value.absent(),
                Value<int?> planEndMinute = const Value.absent(),
                Value<int?> dailyMinutes = const Value.absent(),
                Value<int?> weeklyMinutes = const Value.absent(),
                Value<String?> smartText = const Value.absent(),
                Value<String?> smartParentGoal = const Value.absent(),
                Value<bool> smartS = const Value.absent(),
                Value<bool> smartM = const Value.absent(),
                Value<bool> smartA = const Value.absent(),
                Value<bool> smartR = const Value.absent(),
                Value<bool> smartT = const Value.absent(),
              }) => MonthsCompanion(
                monthKey: monthKey,
                timeSlots: timeSlots,
                timeSlotCustom: timeSlotCustom,
                place: place,
                planStartMinute: planStartMinute,
                planEndMinute: planEndMinute,
                dailyMinutes: dailyMinutes,
                weeklyMinutes: weeklyMinutes,
                smartText: smartText,
                smartParentGoal: smartParentGoal,
                smartS: smartS,
                smartM: smartM,
                smartA: smartA,
                smartR: smartR,
                smartT: smartT,
              ),
          createCompanionCallback:
              ({
                Value<int> monthKey = const Value.absent(),
                Value<String?> timeSlots = const Value.absent(),
                Value<String?> timeSlotCustom = const Value.absent(),
                Value<String?> place = const Value.absent(),
                Value<int?> planStartMinute = const Value.absent(),
                Value<int?> planEndMinute = const Value.absent(),
                Value<int?> dailyMinutes = const Value.absent(),
                Value<int?> weeklyMinutes = const Value.absent(),
                Value<String?> smartText = const Value.absent(),
                Value<String?> smartParentGoal = const Value.absent(),
                Value<bool> smartS = const Value.absent(),
                Value<bool> smartM = const Value.absent(),
                Value<bool> smartA = const Value.absent(),
                Value<bool> smartR = const Value.absent(),
                Value<bool> smartT = const Value.absent(),
              }) => MonthsCompanion.insert(
                monthKey: monthKey,
                timeSlots: timeSlots,
                timeSlotCustom: timeSlotCustom,
                place: place,
                planStartMinute: planStartMinute,
                planEndMinute: planEndMinute,
                dailyMinutes: dailyMinutes,
                weeklyMinutes: weeklyMinutes,
                smartText: smartText,
                smartParentGoal: smartParentGoal,
                smartS: smartS,
                smartM: smartM,
                smartA: smartA,
                smartR: smartR,
                smartT: smartT,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MonthsTable, Month>(table),
                  BaseReferences<_$AppDatabase, $MonthsTable, Month>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MonthsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MonthsTable,
      Month,
      $$MonthsTableFilterComposer,
      $$MonthsTableOrderingComposer,
      $$MonthsTableAnnotationComposer,
      $$MonthsTableCreateCompanionBuilder,
      $$MonthsTableUpdateCompanionBuilder,
      (Month, BaseReferences<_$AppDatabase, $MonthsTable, Month>),
      Month,
      PrefetchHooks Function()
    >;
typedef $$FocusBoardItemsTableCreateCompanionBuilder =
    FocusBoardItemsCompanion Function({
      Value<int> id,
      required int monthKey,
      required String body,
      Value<String?> quadrant,
      Value<int> sortOrder,
    });
typedef $$FocusBoardItemsTableUpdateCompanionBuilder =
    FocusBoardItemsCompanion Function({
      Value<int> id,
      Value<int> monthKey,
      Value<String> body,
      Value<String?> quadrant,
      Value<int> sortOrder,
    });

final class $$FocusBoardItemsTableReferences
    extends
        BaseReferences<_$AppDatabase, $FocusBoardItemsTable, FocusBoardItem> {
  $$FocusBoardItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$MonthlyGoalsTable, List<MonthlyGoal>>
  _monthlyGoalsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.monthlyGoals,
    aliasName: 'focus_board_items__id__monthly_goals__source_item_id',
  );

  $$MonthlyGoalsTableProcessedTableManager get monthlyGoalsRefs {
    final manager = $$MonthlyGoalsTableTableManager(
      $_db,
      $_db.monthlyGoals,
    ).filter((f) => f.sourceItemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_monthlyGoalsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FocusBoardItemsTableFilterComposer
    extends Composer<_$AppDatabase, $FocusBoardItemsTable> {
  $$FocusBoardItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quadrant => $composableBuilder(
    column: $table.quadrant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> monthlyGoalsRefs(
    Expression<bool> Function($$MonthlyGoalsTableFilterComposer f) f,
  ) {
    final $$MonthlyGoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.monthlyGoals,
      getReferencedColumn: (t) => t.sourceItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyGoalsTableFilterComposer(
            $db: $db,
            $table: $db.monthlyGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FocusBoardItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $FocusBoardItemsTable> {
  $$FocusBoardItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quadrant => $composableBuilder(
    column: $table.quadrant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FocusBoardItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FocusBoardItemsTable> {
  $$FocusBoardItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get monthKey =>
      $composableBuilder(column: $table.monthKey, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get quadrant =>
      $composableBuilder(column: $table.quadrant, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> monthlyGoalsRefs<T extends Object>(
    Expression<T> Function($$MonthlyGoalsTableAnnotationComposer a) f,
  ) {
    final $$MonthlyGoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.monthlyGoals,
      getReferencedColumn: (t) => t.sourceItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyGoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.monthlyGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FocusBoardItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FocusBoardItemsTable,
          FocusBoardItem,
          $$FocusBoardItemsTableFilterComposer,
          $$FocusBoardItemsTableOrderingComposer,
          $$FocusBoardItemsTableAnnotationComposer,
          $$FocusBoardItemsTableCreateCompanionBuilder,
          $$FocusBoardItemsTableUpdateCompanionBuilder,
          (FocusBoardItem, $$FocusBoardItemsTableReferences),
          FocusBoardItem,
          PrefetchHooks Function({bool monthlyGoalsRefs})
        > {
  $$FocusBoardItemsTableTableManager(
    _$AppDatabase db,
    $FocusBoardItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FocusBoardItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FocusBoardItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FocusBoardItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> monthKey = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> quadrant = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => FocusBoardItemsCompanion(
                id: id,
                monthKey: monthKey,
                body: body,
                quadrant: quadrant,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int monthKey,
                required String body,
                Value<String?> quadrant = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => FocusBoardItemsCompanion.insert(
                id: id,
                monthKey: monthKey,
                body: body,
                quadrant: quadrant,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FocusBoardItemsTable, FocusBoardItem>(table),
                  $$FocusBoardItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({monthlyGoalsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (monthlyGoalsRefs) db.monthlyGoals],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (monthlyGoalsRefs)
                    await $_getPrefetchedDataByColumns<
                      FocusBoardItem,
                      $FocusBoardItemsTable,
                      MonthlyGoal,
                      $MonthlyGoalsTable
                    >(
                      currentTable: table,
                      referencedTable: $$FocusBoardItemsTableReferences
                          ._monthlyGoalsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$FocusBoardItemsTableReferences(
                            db,
                            table,
                            p0,
                          ).monthlyGoalsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'source_item_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$FocusBoardItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FocusBoardItemsTable,
      FocusBoardItem,
      $$FocusBoardItemsTableFilterComposer,
      $$FocusBoardItemsTableOrderingComposer,
      $$FocusBoardItemsTableAnnotationComposer,
      $$FocusBoardItemsTableCreateCompanionBuilder,
      $$FocusBoardItemsTableUpdateCompanionBuilder,
      (FocusBoardItem, $$FocusBoardItemsTableReferences),
      FocusBoardItem,
      PrefetchHooks Function({bool monthlyGoalsRefs})
    >;
typedef $$MonthlyGoalsTableCreateCompanionBuilder =
    MonthlyGoalsCompanion Function({
      Value<int> id,
      required int monthKey,
      required String body,
      required int rank,
      Value<bool> isFocus,
      Value<int?> sourceItemId,
      Value<double?> targetValue,
      Value<String?> unit,
      Value<double?> resultValue,
      Value<int?> deadlineDateKey,
    });
typedef $$MonthlyGoalsTableUpdateCompanionBuilder =
    MonthlyGoalsCompanion Function({
      Value<int> id,
      Value<int> monthKey,
      Value<String> body,
      Value<int> rank,
      Value<bool> isFocus,
      Value<int?> sourceItemId,
      Value<double?> targetValue,
      Value<String?> unit,
      Value<double?> resultValue,
      Value<int?> deadlineDateKey,
    });

final class $$MonthlyGoalsTableReferences
    extends BaseReferences<_$AppDatabase, $MonthlyGoalsTable, MonthlyGoal> {
  $$MonthlyGoalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FocusBoardItemsTable _sourceItemIdTable(_$AppDatabase db) => db
      .focusBoardItems
      .createAlias('monthly_goals__source_item_id__focus_board_items__id');

  $$FocusBoardItemsTableProcessedTableManager? get sourceItemId {
    final $_column = $_itemColumn<int>('source_item_id');
    if ($_column == null) return null;
    final manager = $$FocusBoardItemsTableTableManager(
      $_db,
      $_db.focusBoardItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MonthlyGoalsTableFilterComposer
    extends Composer<_$AppDatabase, $MonthlyGoalsTable> {
  $$MonthlyGoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFocus => $composableBuilder(
    column: $table.isFocus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get resultValue => $composableBuilder(
    column: $table.resultValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deadlineDateKey => $composableBuilder(
    column: $table.deadlineDateKey,
    builder: (column) => ColumnFilters(column),
  );

  $$FocusBoardItemsTableFilterComposer get sourceItemId {
    final $$FocusBoardItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceItemId,
      referencedTable: $db.focusBoardItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusBoardItemsTableFilterComposer(
            $db: $db,
            $table: $db.focusBoardItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MonthlyGoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $MonthlyGoalsTable> {
  $$MonthlyGoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFocus => $composableBuilder(
    column: $table.isFocus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get resultValue => $composableBuilder(
    column: $table.resultValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deadlineDateKey => $composableBuilder(
    column: $table.deadlineDateKey,
    builder: (column) => ColumnOrderings(column),
  );

  $$FocusBoardItemsTableOrderingComposer get sourceItemId {
    final $$FocusBoardItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceItemId,
      referencedTable: $db.focusBoardItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusBoardItemsTableOrderingComposer(
            $db: $db,
            $table: $db.focusBoardItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MonthlyGoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MonthlyGoalsTable> {
  $$MonthlyGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get monthKey =>
      $composableBuilder(column: $table.monthKey, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => column);

  GeneratedColumn<bool> get isFocus =>
      $composableBuilder(column: $table.isFocus, builder: (column) => column);

  GeneratedColumn<double> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<double> get resultValue => $composableBuilder(
    column: $table.resultValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deadlineDateKey => $composableBuilder(
    column: $table.deadlineDateKey,
    builder: (column) => column,
  );

  $$FocusBoardItemsTableAnnotationComposer get sourceItemId {
    final $$FocusBoardItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceItemId,
      referencedTable: $db.focusBoardItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusBoardItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.focusBoardItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MonthlyGoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MonthlyGoalsTable,
          MonthlyGoal,
          $$MonthlyGoalsTableFilterComposer,
          $$MonthlyGoalsTableOrderingComposer,
          $$MonthlyGoalsTableAnnotationComposer,
          $$MonthlyGoalsTableCreateCompanionBuilder,
          $$MonthlyGoalsTableUpdateCompanionBuilder,
          (MonthlyGoal, $$MonthlyGoalsTableReferences),
          MonthlyGoal,
          PrefetchHooks Function({bool sourceItemId})
        > {
  $$MonthlyGoalsTableTableManager(_$AppDatabase db, $MonthlyGoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthlyGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MonthlyGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MonthlyGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> monthKey = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> rank = const Value.absent(),
                Value<bool> isFocus = const Value.absent(),
                Value<int?> sourceItemId = const Value.absent(),
                Value<double?> targetValue = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<double?> resultValue = const Value.absent(),
                Value<int?> deadlineDateKey = const Value.absent(),
              }) => MonthlyGoalsCompanion(
                id: id,
                monthKey: monthKey,
                body: body,
                rank: rank,
                isFocus: isFocus,
                sourceItemId: sourceItemId,
                targetValue: targetValue,
                unit: unit,
                resultValue: resultValue,
                deadlineDateKey: deadlineDateKey,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int monthKey,
                required String body,
                required int rank,
                Value<bool> isFocus = const Value.absent(),
                Value<int?> sourceItemId = const Value.absent(),
                Value<double?> targetValue = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<double?> resultValue = const Value.absent(),
                Value<int?> deadlineDateKey = const Value.absent(),
              }) => MonthlyGoalsCompanion.insert(
                id: id,
                monthKey: monthKey,
                body: body,
                rank: rank,
                isFocus: isFocus,
                sourceItemId: sourceItemId,
                targetValue: targetValue,
                unit: unit,
                resultValue: resultValue,
                deadlineDateKey: deadlineDateKey,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MonthlyGoalsTable, MonthlyGoal>(table),
                  $$MonthlyGoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sourceItemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (sourceItemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sourceItemId,
                        referencedTable: $$MonthlyGoalsTableReferences
                            ._sourceItemIdTable(db),
                        referencedColumn: $$MonthlyGoalsTableReferences
                            ._sourceItemIdTable(db)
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
        ),
      );
}

typedef $$MonthlyGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MonthlyGoalsTable,
      MonthlyGoal,
      $$MonthlyGoalsTableFilterComposer,
      $$MonthlyGoalsTableOrderingComposer,
      $$MonthlyGoalsTableAnnotationComposer,
      $$MonthlyGoalsTableCreateCompanionBuilder,
      $$MonthlyGoalsTableUpdateCompanionBuilder,
      (MonthlyGoal, $$MonthlyGoalsTableReferences),
      MonthlyGoal,
      PrefetchHooks Function({bool sourceItemId})
    >;
typedef $$ActionItemsTableCreateCompanionBuilder =
    ActionItemsCompanion Function({
      Value<int> id,
      required int monthKey,
      required String kind,
      required String body,
      Value<int?> estMinutes,
      Value<int> sortOrder,
    });
typedef $$ActionItemsTableUpdateCompanionBuilder =
    ActionItemsCompanion Function({
      Value<int> id,
      Value<int> monthKey,
      Value<String> kind,
      Value<String> body,
      Value<int?> estMinutes,
      Value<int> sortOrder,
    });

class $$ActionItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ActionItemsTable> {
  $$ActionItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estMinutes => $composableBuilder(
    column: $table.estMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActionItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ActionItemsTable> {
  $$ActionItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estMinutes => $composableBuilder(
    column: $table.estMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActionItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActionItemsTable> {
  $$ActionItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get monthKey =>
      $composableBuilder(column: $table.monthKey, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get estMinutes => $composableBuilder(
    column: $table.estMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$ActionItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActionItemsTable,
          ActionItem,
          $$ActionItemsTableFilterComposer,
          $$ActionItemsTableOrderingComposer,
          $$ActionItemsTableAnnotationComposer,
          $$ActionItemsTableCreateCompanionBuilder,
          $$ActionItemsTableUpdateCompanionBuilder,
          (
            ActionItem,
            BaseReferences<_$AppDatabase, $ActionItemsTable, ActionItem>,
          ),
          ActionItem,
          PrefetchHooks Function()
        > {
  $$ActionItemsTableTableManager(_$AppDatabase db, $ActionItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActionItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActionItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActionItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> monthKey = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int?> estMinutes = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => ActionItemsCompanion(
                id: id,
                monthKey: monthKey,
                kind: kind,
                body: body,
                estMinutes: estMinutes,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int monthKey,
                required String kind,
                required String body,
                Value<int?> estMinutes = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => ActionItemsCompanion.insert(
                id: id,
                monthKey: monthKey,
                kind: kind,
                body: body,
                estMinutes: estMinutes,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActionItemsTable, ActionItem>(table),
                  BaseReferences<_$AppDatabase, $ActionItemsTable, ActionItem>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActionItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActionItemsTable,
      ActionItem,
      $$ActionItemsTableFilterComposer,
      $$ActionItemsTableOrderingComposer,
      $$ActionItemsTableAnnotationComposer,
      $$ActionItemsTableCreateCompanionBuilder,
      $$ActionItemsTableUpdateCompanionBuilder,
      (
        ActionItem,
        BaseReferences<_$AppDatabase, $ActionItemsTable, ActionItem>,
      ),
      ActionItem,
      PrefetchHooks Function()
    >;
typedef $$WeekPlanTextsTableCreateCompanionBuilder =
    WeekPlanTextsCompanion Function({
      required int monthKey,
      required int weekIndex,
      required String body,
      Value<int> rowid,
    });
typedef $$WeekPlanTextsTableUpdateCompanionBuilder =
    WeekPlanTextsCompanion Function({
      Value<int> monthKey,
      Value<int> weekIndex,
      Value<String> body,
      Value<int> rowid,
    });

class $$WeekPlanTextsTableFilterComposer
    extends Composer<_$AppDatabase, $WeekPlanTextsTable> {
  $$WeekPlanTextsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekIndex => $composableBuilder(
    column: $table.weekIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeekPlanTextsTableOrderingComposer
    extends Composer<_$AppDatabase, $WeekPlanTextsTable> {
  $$WeekPlanTextsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekIndex => $composableBuilder(
    column: $table.weekIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeekPlanTextsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeekPlanTextsTable> {
  $$WeekPlanTextsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get monthKey =>
      $composableBuilder(column: $table.monthKey, builder: (column) => column);

  GeneratedColumn<int> get weekIndex =>
      $composableBuilder(column: $table.weekIndex, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);
}

class $$WeekPlanTextsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeekPlanTextsTable,
          WeekPlanText,
          $$WeekPlanTextsTableFilterComposer,
          $$WeekPlanTextsTableOrderingComposer,
          $$WeekPlanTextsTableAnnotationComposer,
          $$WeekPlanTextsTableCreateCompanionBuilder,
          $$WeekPlanTextsTableUpdateCompanionBuilder,
          (
            WeekPlanText,
            BaseReferences<_$AppDatabase, $WeekPlanTextsTable, WeekPlanText>,
          ),
          WeekPlanText,
          PrefetchHooks Function()
        > {
  $$WeekPlanTextsTableTableManager(_$AppDatabase db, $WeekPlanTextsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeekPlanTextsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeekPlanTextsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeekPlanTextsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> monthKey = const Value.absent(),
                Value<int> weekIndex = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeekPlanTextsCompanion(
                monthKey: monthKey,
                weekIndex: weekIndex,
                body: body,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int monthKey,
                required int weekIndex,
                required String body,
                Value<int> rowid = const Value.absent(),
              }) => WeekPlanTextsCompanion.insert(
                monthKey: monthKey,
                weekIndex: weekIndex,
                body: body,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeekPlanTextsTable, WeekPlanText>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WeekPlanTextsTable,
                    WeekPlanText
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeekPlanTextsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeekPlanTextsTable,
      WeekPlanText,
      $$WeekPlanTextsTableFilterComposer,
      $$WeekPlanTextsTableOrderingComposer,
      $$WeekPlanTextsTableAnnotationComposer,
      $$WeekPlanTextsTableCreateCompanionBuilder,
      $$WeekPlanTextsTableUpdateCompanionBuilder,
      (
        WeekPlanText,
        BaseReferences<_$AppDatabase, $WeekPlanTextsTable, WeekPlanText>,
      ),
      WeekPlanText,
      PrefetchHooks Function()
    >;
typedef $$ChallengesTableCreateCompanionBuilder = ChallengesCompanion Function({
  Value<int> id,
  required int monthKey,
  required String title,
  Value<int> sortOrder,
});
typedef $$ChallengesTableUpdateCompanionBuilder = ChallengesCompanion Function({
  Value<int> id,
  Value<int> monthKey,
  Value<String> title,
  Value<int> sortOrder,
});

final class $$ChallengesTableReferences
    extends BaseReferences<_$AppDatabase, $ChallengesTable, Challenge> {
  $$ChallengesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ChallengeChecksTable, List<ChallengeCheck>>
  _challengeChecksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.challengeChecks,
    aliasName: 'challenges__id__challenge_checks__challenge_id',
  );

  $$ChallengeChecksTableProcessedTableManager get challengeChecksRefs {
    final manager = $$ChallengeChecksTableTableManager(
      $_db,
      $_db.challengeChecks,
    ).filter((f) => f.challengeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _challengeChecksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ChallengesTableFilterComposer
    extends Composer<_$AppDatabase, $ChallengesTable> {
  $$ChallengesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> challengeChecksRefs(
    Expression<bool> Function($$ChallengeChecksTableFilterComposer f) f,
  ) {
    final $$ChallengeChecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.challengeChecks,
      getReferencedColumn: (t) => t.challengeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallengeChecksTableFilterComposer(
            $db: $db,
            $table: $db.challengeChecks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChallengesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChallengesTable> {
  $$ChallengesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChallengesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChallengesTable> {
  $$ChallengesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get monthKey =>
      $composableBuilder(column: $table.monthKey, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> challengeChecksRefs<T extends Object>(
    Expression<T> Function($$ChallengeChecksTableAnnotationComposer a) f,
  ) {
    final $$ChallengeChecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.challengeChecks,
      getReferencedColumn: (t) => t.challengeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallengeChecksTableAnnotationComposer(
            $db: $db,
            $table: $db.challengeChecks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChallengesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChallengesTable,
          Challenge,
          $$ChallengesTableFilterComposer,
          $$ChallengesTableOrderingComposer,
          $$ChallengesTableAnnotationComposer,
          $$ChallengesTableCreateCompanionBuilder,
          $$ChallengesTableUpdateCompanionBuilder,
          (Challenge, $$ChallengesTableReferences),
          Challenge,
          PrefetchHooks Function({bool challengeChecksRefs})
        > {
  $$ChallengesTableTableManager(_$AppDatabase db, $ChallengesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChallengesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChallengesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChallengesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> monthKey = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => ChallengesCompanion(
                id: id,
                monthKey: monthKey,
                title: title,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int monthKey,
                required String title,
                Value<int> sortOrder = const Value.absent(),
              }) => ChallengesCompanion.insert(
                id: id,
                monthKey: monthKey,
                title: title,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChallengesTable, Challenge>(table),
                  $$ChallengesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({challengeChecksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (challengeChecksRefs) db.challengeChecks,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (challengeChecksRefs)
                    await $_getPrefetchedDataByColumns<
                      Challenge,
                      $ChallengesTable,
                      ChallengeCheck,
                      $ChallengeChecksTable
                    >(
                      currentTable: table,
                      referencedTable: $$ChallengesTableReferences
                          ._challengeChecksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ChallengesTableReferences(
                            db,
                            table,
                            p0,
                          ).challengeChecksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'challenge_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ChallengesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChallengesTable,
      Challenge,
      $$ChallengesTableFilterComposer,
      $$ChallengesTableOrderingComposer,
      $$ChallengesTableAnnotationComposer,
      $$ChallengesTableCreateCompanionBuilder,
      $$ChallengesTableUpdateCompanionBuilder,
      (Challenge, $$ChallengesTableReferences),
      Challenge,
      PrefetchHooks Function({bool challengeChecksRefs})
    >;
typedef $$ChallengeChecksTableCreateCompanionBuilder =
    ChallengeChecksCompanion Function({
      required int challengeId,
      required int dateKey,
      Value<int> rowid,
    });
typedef $$ChallengeChecksTableUpdateCompanionBuilder =
    ChallengeChecksCompanion Function({
      Value<int> challengeId,
      Value<int> dateKey,
      Value<int> rowid,
    });

final class $$ChallengeChecksTableReferences
    extends
        BaseReferences<_$AppDatabase, $ChallengeChecksTable, ChallengeCheck> {
  $$ChallengeChecksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChallengesTable _challengeIdTable(_$AppDatabase db) => db.challenges
      .createAlias('challenge_checks__challenge_id__challenges__id');

  $$ChallengesTableProcessedTableManager get challengeId {
    final $_column = $_itemColumn<int>('challenge_id')!;

    final manager = $$ChallengesTableTableManager(
      $_db,
      $_db.challenges,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_challengeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChallengeChecksTableFilterComposer
    extends Composer<_$AppDatabase, $ChallengeChecksTable> {
  $$ChallengeChecksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  $$ChallengesTableFilterComposer get challengeId {
    final $$ChallengesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challengeId,
      referencedTable: $db.challenges,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallengesTableFilterComposer(
            $db: $db,
            $table: $db.challenges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChallengeChecksTableOrderingComposer
    extends Composer<_$AppDatabase, $ChallengeChecksTable> {
  $$ChallengeChecksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChallengesTableOrderingComposer get challengeId {
    final $$ChallengesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challengeId,
      referencedTable: $db.challenges,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallengesTableOrderingComposer(
            $db: $db,
            $table: $db.challenges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChallengeChecksTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChallengeChecksTable> {
  $$ChallengeChecksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  $$ChallengesTableAnnotationComposer get challengeId {
    final $$ChallengesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challengeId,
      referencedTable: $db.challenges,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallengesTableAnnotationComposer(
            $db: $db,
            $table: $db.challenges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChallengeChecksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChallengeChecksTable,
          ChallengeCheck,
          $$ChallengeChecksTableFilterComposer,
          $$ChallengeChecksTableOrderingComposer,
          $$ChallengeChecksTableAnnotationComposer,
          $$ChallengeChecksTableCreateCompanionBuilder,
          $$ChallengeChecksTableUpdateCompanionBuilder,
          (ChallengeCheck, $$ChallengeChecksTableReferences),
          ChallengeCheck,
          PrefetchHooks Function({bool challengeId})
        > {
  $$ChallengeChecksTableTableManager(
    _$AppDatabase db,
    $ChallengeChecksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChallengeChecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChallengeChecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChallengeChecksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> challengeId = const Value.absent(),
                Value<int> dateKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChallengeChecksCompanion(
                challengeId: challengeId,
                dateKey: dateKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int challengeId,
                required int dateKey,
                Value<int> rowid = const Value.absent(),
              }) => ChallengeChecksCompanion.insert(
                challengeId: challengeId,
                dateKey: dateKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChallengeChecksTable, ChallengeCheck>(table),
                  $$ChallengeChecksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({challengeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (challengeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.challengeId,
                        referencedTable: $$ChallengeChecksTableReferences
                            ._challengeIdTable(db),
                        referencedColumn: $$ChallengeChecksTableReferences
                            ._challengeIdTable(db)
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
        ),
      );
}

typedef $$ChallengeChecksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChallengeChecksTable,
      ChallengeCheck,
      $$ChallengeChecksTableFilterComposer,
      $$ChallengeChecksTableOrderingComposer,
      $$ChallengeChecksTableAnnotationComposer,
      $$ChallengeChecksTableCreateCompanionBuilder,
      $$ChallengeChecksTableUpdateCompanionBuilder,
      (ChallengeCheck, $$ChallengeChecksTableReferences),
      ChallengeCheck,
      PrefetchHooks Function({bool challengeId})
    >;
typedef $$CalendarNotesTableCreateCompanionBuilder =
    CalendarNotesCompanion Function({
      Value<int> id,
      required int dateKey,
      required String kind,
      required String body,
      Value<int?> startAt,
      Value<int?> endAt,
    });
typedef $$CalendarNotesTableUpdateCompanionBuilder =
    CalendarNotesCompanion Function({
      Value<int> id,
      Value<int> dateKey,
      Value<String> kind,
      Value<String> body,
      Value<int?> startAt,
      Value<int?> endAt,
    });

class $$CalendarNotesTableFilterComposer
    extends Composer<_$AppDatabase, $CalendarNotesTable> {
  $$CalendarNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CalendarNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $CalendarNotesTable> {
  $$CalendarNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CalendarNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CalendarNotesTable> {
  $$CalendarNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get startAt =>
      $composableBuilder(column: $table.startAt, builder: (column) => column);

  GeneratedColumn<int> get endAt =>
      $composableBuilder(column: $table.endAt, builder: (column) => column);
}

class $$CalendarNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CalendarNotesTable,
          CalendarNote,
          $$CalendarNotesTableFilterComposer,
          $$CalendarNotesTableOrderingComposer,
          $$CalendarNotesTableAnnotationComposer,
          $$CalendarNotesTableCreateCompanionBuilder,
          $$CalendarNotesTableUpdateCompanionBuilder,
          (
            CalendarNote,
            BaseReferences<_$AppDatabase, $CalendarNotesTable, CalendarNote>,
          ),
          CalendarNote,
          PrefetchHooks Function()
        > {
  $$CalendarNotesTableTableManager(_$AppDatabase db, $CalendarNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalendarNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CalendarNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CalendarNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> dateKey = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int?> startAt = const Value.absent(),
                Value<int?> endAt = const Value.absent(),
              }) => CalendarNotesCompanion(
                id: id,
                dateKey: dateKey,
                kind: kind,
                body: body,
                startAt: startAt,
                endAt: endAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int dateKey,
                required String kind,
                required String body,
                Value<int?> startAt = const Value.absent(),
                Value<int?> endAt = const Value.absent(),
              }) => CalendarNotesCompanion.insert(
                id: id,
                dateKey: dateKey,
                kind: kind,
                body: body,
                startAt: startAt,
                endAt: endAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CalendarNotesTable, CalendarNote>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CalendarNotesTable,
                    CalendarNote
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CalendarNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CalendarNotesTable,
      CalendarNote,
      $$CalendarNotesTableFilterComposer,
      $$CalendarNotesTableOrderingComposer,
      $$CalendarNotesTableAnnotationComposer,
      $$CalendarNotesTableCreateCompanionBuilder,
      $$CalendarNotesTableUpdateCompanionBuilder,
      (
        CalendarNote,
        BaseReferences<_$AppDatabase, $CalendarNotesTable, CalendarNote>,
      ),
      CalendarNote,
      PrefetchHooks Function()
    >;
typedef $$WeeksTableCreateCompanionBuilder = WeeksCompanion Function({
  Value<int> weekKey,
  required int monthKey,
  required int weekIndex,
  Value<String?> weeklyFocus,
  Value<double?> targetValue,
  Value<String?> unit,
  Value<double?> resultValue,
  Value<String?> memo,
  Value<String?> freeMemo,
  Value<int?> targetFocusMinutes,
  Value<int?> wasteLimitMinutes,
});
typedef $$WeeksTableUpdateCompanionBuilder = WeeksCompanion Function({
  Value<int> weekKey,
  Value<int> monthKey,
  Value<int> weekIndex,
  Value<String?> weeklyFocus,
  Value<double?> targetValue,
  Value<String?> unit,
  Value<double?> resultValue,
  Value<String?> memo,
  Value<String?> freeMemo,
  Value<int?> targetFocusMinutes,
  Value<int?> wasteLimitMinutes,
});

class $$WeeksTableFilterComposer extends Composer<_$AppDatabase, $WeeksTable> {
  $$WeeksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get weekKey => $composableBuilder(
    column: $table.weekKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekIndex => $composableBuilder(
    column: $table.weekIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weeklyFocus => $composableBuilder(
    column: $table.weeklyFocus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get resultValue => $composableBuilder(
    column: $table.resultValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memo => $composableBuilder(
    column: $table.memo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get freeMemo => $composableBuilder(
    column: $table.freeMemo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetFocusMinutes => $composableBuilder(
    column: $table.targetFocusMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wasteLimitMinutes => $composableBuilder(
    column: $table.wasteLimitMinutes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeeksTableOrderingComposer
    extends Composer<_$AppDatabase, $WeeksTable> {
  $$WeeksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get weekKey => $composableBuilder(
    column: $table.weekKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekIndex => $composableBuilder(
    column: $table.weekIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weeklyFocus => $composableBuilder(
    column: $table.weeklyFocus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get resultValue => $composableBuilder(
    column: $table.resultValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memo => $composableBuilder(
    column: $table.memo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get freeMemo => $composableBuilder(
    column: $table.freeMemo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetFocusMinutes => $composableBuilder(
    column: $table.targetFocusMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wasteLimitMinutes => $composableBuilder(
    column: $table.wasteLimitMinutes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeeksTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeeksTable> {
  $$WeeksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get weekKey =>
      $composableBuilder(column: $table.weekKey, builder: (column) => column);

  GeneratedColumn<int> get monthKey =>
      $composableBuilder(column: $table.monthKey, builder: (column) => column);

  GeneratedColumn<int> get weekIndex =>
      $composableBuilder(column: $table.weekIndex, builder: (column) => column);

  GeneratedColumn<String> get weeklyFocus => $composableBuilder(
    column: $table.weeklyFocus,
    builder: (column) => column,
  );

  GeneratedColumn<double> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<double> get resultValue => $composableBuilder(
    column: $table.resultValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get memo =>
      $composableBuilder(column: $table.memo, builder: (column) => column);

  GeneratedColumn<String> get freeMemo =>
      $composableBuilder(column: $table.freeMemo, builder: (column) => column);

  GeneratedColumn<int> get targetFocusMinutes => $composableBuilder(
    column: $table.targetFocusMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wasteLimitMinutes => $composableBuilder(
    column: $table.wasteLimitMinutes,
    builder: (column) => column,
  );
}

class $$WeeksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeeksTable,
          Week,
          $$WeeksTableFilterComposer,
          $$WeeksTableOrderingComposer,
          $$WeeksTableAnnotationComposer,
          $$WeeksTableCreateCompanionBuilder,
          $$WeeksTableUpdateCompanionBuilder,
          (Week, BaseReferences<_$AppDatabase, $WeeksTable, Week>),
          Week,
          PrefetchHooks Function()
        > {
  $$WeeksTableTableManager(_$AppDatabase db, $WeeksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeeksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeeksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeeksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> weekKey = const Value.absent(),
                Value<int> monthKey = const Value.absent(),
                Value<int> weekIndex = const Value.absent(),
                Value<String?> weeklyFocus = const Value.absent(),
                Value<double?> targetValue = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<double?> resultValue = const Value.absent(),
                Value<String?> memo = const Value.absent(),
                Value<String?> freeMemo = const Value.absent(),
                Value<int?> targetFocusMinutes = const Value.absent(),
                Value<int?> wasteLimitMinutes = const Value.absent(),
              }) => WeeksCompanion(
                weekKey: weekKey,
                monthKey: monthKey,
                weekIndex: weekIndex,
                weeklyFocus: weeklyFocus,
                targetValue: targetValue,
                unit: unit,
                resultValue: resultValue,
                memo: memo,
                freeMemo: freeMemo,
                targetFocusMinutes: targetFocusMinutes,
                wasteLimitMinutes: wasteLimitMinutes,
              ),
          createCompanionCallback:
              ({
                Value<int> weekKey = const Value.absent(),
                required int monthKey,
                required int weekIndex,
                Value<String?> weeklyFocus = const Value.absent(),
                Value<double?> targetValue = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<double?> resultValue = const Value.absent(),
                Value<String?> memo = const Value.absent(),
                Value<String?> freeMemo = const Value.absent(),
                Value<int?> targetFocusMinutes = const Value.absent(),
                Value<int?> wasteLimitMinutes = const Value.absent(),
              }) => WeeksCompanion.insert(
                weekKey: weekKey,
                monthKey: monthKey,
                weekIndex: weekIndex,
                weeklyFocus: weeklyFocus,
                targetValue: targetValue,
                unit: unit,
                resultValue: resultValue,
                memo: memo,
                freeMemo: freeMemo,
                targetFocusMinutes: targetFocusMinutes,
                wasteLimitMinutes: wasteLimitMinutes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeeksTable, Week>(table),
                  BaseReferences<_$AppDatabase, $WeeksTable, Week>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeeksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeeksTable,
      Week,
      $$WeeksTableFilterComposer,
      $$WeeksTableOrderingComposer,
      $$WeeksTableAnnotationComposer,
      $$WeeksTableCreateCompanionBuilder,
      $$WeeksTableUpdateCompanionBuilder,
      (Week, BaseReferences<_$AppDatabase, $WeeksTable, Week>),
      Week,
      PrefetchHooks Function()
    >;
typedef $$TimeTrackerReviewsTableCreateCompanionBuilder =
    TimeTrackerReviewsCompanion Function({
      Value<int> weekKey,
      Value<String?> focusNote,
      Value<String?> wasteReason,
      Value<String?> env,
      Value<String?> peakHour,
      Value<String?> person,
      Value<String?> medium,
      Value<String?> emotion,
      Value<String?> fixEnv,
      Value<String?> fixTime,
      Value<String?> fixPerson,
      Value<String?> fixRemove,
      Value<String?> fixEmotion,
      Value<String?> nextWeekApply,
    });
typedef $$TimeTrackerReviewsTableUpdateCompanionBuilder =
    TimeTrackerReviewsCompanion Function({
      Value<int> weekKey,
      Value<String?> focusNote,
      Value<String?> wasteReason,
      Value<String?> env,
      Value<String?> peakHour,
      Value<String?> person,
      Value<String?> medium,
      Value<String?> emotion,
      Value<String?> fixEnv,
      Value<String?> fixTime,
      Value<String?> fixPerson,
      Value<String?> fixRemove,
      Value<String?> fixEmotion,
      Value<String?> nextWeekApply,
    });

class $$TimeTrackerReviewsTableFilterComposer
    extends Composer<_$AppDatabase, $TimeTrackerReviewsTable> {
  $$TimeTrackerReviewsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get weekKey => $composableBuilder(
    column: $table.weekKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get focusNote => $composableBuilder(
    column: $table.focusNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wasteReason => $composableBuilder(
    column: $table.wasteReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get env => $composableBuilder(
    column: $table.env,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get peakHour => $composableBuilder(
    column: $table.peakHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get person => $composableBuilder(
    column: $table.person,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get medium => $composableBuilder(
    column: $table.medium,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emotion => $composableBuilder(
    column: $table.emotion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fixEnv => $composableBuilder(
    column: $table.fixEnv,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fixTime => $composableBuilder(
    column: $table.fixTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fixPerson => $composableBuilder(
    column: $table.fixPerson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fixRemove => $composableBuilder(
    column: $table.fixRemove,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fixEmotion => $composableBuilder(
    column: $table.fixEmotion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextWeekApply => $composableBuilder(
    column: $table.nextWeekApply,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TimeTrackerReviewsTableOrderingComposer
    extends Composer<_$AppDatabase, $TimeTrackerReviewsTable> {
  $$TimeTrackerReviewsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get weekKey => $composableBuilder(
    column: $table.weekKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get focusNote => $composableBuilder(
    column: $table.focusNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wasteReason => $composableBuilder(
    column: $table.wasteReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get env => $composableBuilder(
    column: $table.env,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get peakHour => $composableBuilder(
    column: $table.peakHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get person => $composableBuilder(
    column: $table.person,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get medium => $composableBuilder(
    column: $table.medium,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emotion => $composableBuilder(
    column: $table.emotion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fixEnv => $composableBuilder(
    column: $table.fixEnv,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fixTime => $composableBuilder(
    column: $table.fixTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fixPerson => $composableBuilder(
    column: $table.fixPerson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fixRemove => $composableBuilder(
    column: $table.fixRemove,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fixEmotion => $composableBuilder(
    column: $table.fixEmotion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextWeekApply => $composableBuilder(
    column: $table.nextWeekApply,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TimeTrackerReviewsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TimeTrackerReviewsTable> {
  $$TimeTrackerReviewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get weekKey =>
      $composableBuilder(column: $table.weekKey, builder: (column) => column);

  GeneratedColumn<String> get focusNote =>
      $composableBuilder(column: $table.focusNote, builder: (column) => column);

  GeneratedColumn<String> get wasteReason => $composableBuilder(
    column: $table.wasteReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get env =>
      $composableBuilder(column: $table.env, builder: (column) => column);

  GeneratedColumn<String> get peakHour =>
      $composableBuilder(column: $table.peakHour, builder: (column) => column);

  GeneratedColumn<String> get person =>
      $composableBuilder(column: $table.person, builder: (column) => column);

  GeneratedColumn<String> get medium =>
      $composableBuilder(column: $table.medium, builder: (column) => column);

  GeneratedColumn<String> get emotion =>
      $composableBuilder(column: $table.emotion, builder: (column) => column);

  GeneratedColumn<String> get fixEnv =>
      $composableBuilder(column: $table.fixEnv, builder: (column) => column);

  GeneratedColumn<String> get fixTime =>
      $composableBuilder(column: $table.fixTime, builder: (column) => column);

  GeneratedColumn<String> get fixPerson =>
      $composableBuilder(column: $table.fixPerson, builder: (column) => column);

  GeneratedColumn<String> get fixRemove =>
      $composableBuilder(column: $table.fixRemove, builder: (column) => column);

  GeneratedColumn<String> get fixEmotion => $composableBuilder(
    column: $table.fixEmotion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nextWeekApply => $composableBuilder(
    column: $table.nextWeekApply,
    builder: (column) => column,
  );
}

class $$TimeTrackerReviewsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TimeTrackerReviewsTable,
          TimeTrackerReview,
          $$TimeTrackerReviewsTableFilterComposer,
          $$TimeTrackerReviewsTableOrderingComposer,
          $$TimeTrackerReviewsTableAnnotationComposer,
          $$TimeTrackerReviewsTableCreateCompanionBuilder,
          $$TimeTrackerReviewsTableUpdateCompanionBuilder,
          (
            TimeTrackerReview,
            BaseReferences<
              _$AppDatabase,
              $TimeTrackerReviewsTable,
              TimeTrackerReview
            >,
          ),
          TimeTrackerReview,
          PrefetchHooks Function()
        > {
  $$TimeTrackerReviewsTableTableManager(
    _$AppDatabase db,
    $TimeTrackerReviewsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TimeTrackerReviewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TimeTrackerReviewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TimeTrackerReviewsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> weekKey = const Value.absent(),
                Value<String?> focusNote = const Value.absent(),
                Value<String?> wasteReason = const Value.absent(),
                Value<String?> env = const Value.absent(),
                Value<String?> peakHour = const Value.absent(),
                Value<String?> person = const Value.absent(),
                Value<String?> medium = const Value.absent(),
                Value<String?> emotion = const Value.absent(),
                Value<String?> fixEnv = const Value.absent(),
                Value<String?> fixTime = const Value.absent(),
                Value<String?> fixPerson = const Value.absent(),
                Value<String?> fixRemove = const Value.absent(),
                Value<String?> fixEmotion = const Value.absent(),
                Value<String?> nextWeekApply = const Value.absent(),
              }) => TimeTrackerReviewsCompanion(
                weekKey: weekKey,
                focusNote: focusNote,
                wasteReason: wasteReason,
                env: env,
                peakHour: peakHour,
                person: person,
                medium: medium,
                emotion: emotion,
                fixEnv: fixEnv,
                fixTime: fixTime,
                fixPerson: fixPerson,
                fixRemove: fixRemove,
                fixEmotion: fixEmotion,
                nextWeekApply: nextWeekApply,
              ),
          createCompanionCallback:
              ({
                Value<int> weekKey = const Value.absent(),
                Value<String?> focusNote = const Value.absent(),
                Value<String?> wasteReason = const Value.absent(),
                Value<String?> env = const Value.absent(),
                Value<String?> peakHour = const Value.absent(),
                Value<String?> person = const Value.absent(),
                Value<String?> medium = const Value.absent(),
                Value<String?> emotion = const Value.absent(),
                Value<String?> fixEnv = const Value.absent(),
                Value<String?> fixTime = const Value.absent(),
                Value<String?> fixPerson = const Value.absent(),
                Value<String?> fixRemove = const Value.absent(),
                Value<String?> fixEmotion = const Value.absent(),
                Value<String?> nextWeekApply = const Value.absent(),
              }) => TimeTrackerReviewsCompanion.insert(
                weekKey: weekKey,
                focusNote: focusNote,
                wasteReason: wasteReason,
                env: env,
                peakHour: peakHour,
                person: person,
                medium: medium,
                emotion: emotion,
                fixEnv: fixEnv,
                fixTime: fixTime,
                fixPerson: fixPerson,
                fixRemove: fixRemove,
                fixEmotion: fixEmotion,
                nextWeekApply: nextWeekApply,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TimeTrackerReviewsTable, TimeTrackerReview>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $TimeTrackerReviewsTable,
                    TimeTrackerReview
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TimeTrackerReviewsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TimeTrackerReviewsTable,
      TimeTrackerReview,
      $$TimeTrackerReviewsTableFilterComposer,
      $$TimeTrackerReviewsTableOrderingComposer,
      $$TimeTrackerReviewsTableAnnotationComposer,
      $$TimeTrackerReviewsTableCreateCompanionBuilder,
      $$TimeTrackerReviewsTableUpdateCompanionBuilder,
      (
        TimeTrackerReview,
        BaseReferences<
          _$AppDatabase,
          $TimeTrackerReviewsTable,
          TimeTrackerReview
        >,
      ),
      TimeTrackerReview,
      PrefetchHooks Function()
    >;
typedef $$TodoItemsTableCreateCompanionBuilder = TodoItemsCompanion Function({
  Value<int> id,
  required int dateKey,
  required String body,
  Value<bool> done,
  Value<int> sortOrder,
  Value<int?> carriedFromId,
  Value<int?> remindAt,
});
typedef $$TodoItemsTableUpdateCompanionBuilder = TodoItemsCompanion Function({
  Value<int> id,
  Value<int> dateKey,
  Value<String> body,
  Value<bool> done,
  Value<int> sortOrder,
  Value<int?> carriedFromId,
  Value<int?> remindAt,
});

final class $$TodoItemsTableReferences
    extends BaseReferences<_$AppDatabase, $TodoItemsTable, TodoItem> {
  $$TodoItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TodoItemsTable _carriedFromIdTable(_$AppDatabase db) =>
      db.todoItems.createAlias('todo_items__carried_from_id__todo_items__id');

  $$TodoItemsTableProcessedTableManager? get carriedFromId {
    final $_column = $_itemColumn<int>('carried_from_id');
    if ($_column == null) return null;
    final manager = $$TodoItemsTableTableManager(
      $_db,
      $_db.todoItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_carriedFromIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TodoItemsTableFilterComposer
    extends Composer<_$AppDatabase, $TodoItemsTable> {
  $$TodoItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remindAt => $composableBuilder(
    column: $table.remindAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TodoItemsTableFilterComposer get carriedFromId {
    final $$TodoItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.carriedFromId,
      referencedTable: $db.todoItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TodoItemsTableFilterComposer(
            $db: $db,
            $table: $db.todoItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TodoItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $TodoItemsTable> {
  $$TodoItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remindAt => $composableBuilder(
    column: $table.remindAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TodoItemsTableOrderingComposer get carriedFromId {
    final $$TodoItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.carriedFromId,
      referencedTable: $db.todoItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TodoItemsTableOrderingComposer(
            $db: $db,
            $table: $db.todoItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TodoItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TodoItemsTable> {
  $$TodoItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get remindAt =>
      $composableBuilder(column: $table.remindAt, builder: (column) => column);

  $$TodoItemsTableAnnotationComposer get carriedFromId {
    final $$TodoItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.carriedFromId,
      referencedTable: $db.todoItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TodoItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.todoItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TodoItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TodoItemsTable,
          TodoItem,
          $$TodoItemsTableFilterComposer,
          $$TodoItemsTableOrderingComposer,
          $$TodoItemsTableAnnotationComposer,
          $$TodoItemsTableCreateCompanionBuilder,
          $$TodoItemsTableUpdateCompanionBuilder,
          (TodoItem, $$TodoItemsTableReferences),
          TodoItem,
          PrefetchHooks Function({bool carriedFromId})
        > {
  $$TodoItemsTableTableManager(_$AppDatabase db, $TodoItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TodoItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TodoItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TodoItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> dateKey = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int?> carriedFromId = const Value.absent(),
                Value<int?> remindAt = const Value.absent(),
              }) => TodoItemsCompanion(
                id: id,
                dateKey: dateKey,
                body: body,
                done: done,
                sortOrder: sortOrder,
                carriedFromId: carriedFromId,
                remindAt: remindAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int dateKey,
                required String body,
                Value<bool> done = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int?> carriedFromId = const Value.absent(),
                Value<int?> remindAt = const Value.absent(),
              }) => TodoItemsCompanion.insert(
                id: id,
                dateKey: dateKey,
                body: body,
                done: done,
                sortOrder: sortOrder,
                carriedFromId: carriedFromId,
                remindAt: remindAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TodoItemsTable, TodoItem>(table),
                  $$TodoItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({carriedFromId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (carriedFromId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.carriedFromId,
                        referencedTable: $$TodoItemsTableReferences
                            ._carriedFromIdTable(db),
                        referencedColumn: $$TodoItemsTableReferences
                            ._carriedFromIdTable(db)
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
        ),
      );
}

typedef $$TodoItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TodoItemsTable,
      TodoItem,
      $$TodoItemsTableFilterComposer,
      $$TodoItemsTableOrderingComposer,
      $$TodoItemsTableAnnotationComposer,
      $$TodoItemsTableCreateCompanionBuilder,
      $$TodoItemsTableUpdateCompanionBuilder,
      (TodoItem, $$TodoItemsTableReferences),
      TodoItem,
      PrefetchHooks Function({bool carriedFromId})
    >;
typedef $$DailyFeedbacksTableCreateCompanionBuilder =
    DailyFeedbacksCompanion Function({
      Value<int> dateKey,
      Value<String?> observed,
      Value<String?> apply,
      Value<String?> gratitude,
    });
typedef $$DailyFeedbacksTableUpdateCompanionBuilder =
    DailyFeedbacksCompanion Function({
      Value<int> dateKey,
      Value<String?> observed,
      Value<String?> apply,
      Value<String?> gratitude,
    });

class $$DailyFeedbacksTableFilterComposer
    extends Composer<_$AppDatabase, $DailyFeedbacksTable> {
  $$DailyFeedbacksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observed => $composableBuilder(
    column: $table.observed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apply => $composableBuilder(
    column: $table.apply,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gratitude => $composableBuilder(
    column: $table.gratitude,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyFeedbacksTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyFeedbacksTable> {
  $$DailyFeedbacksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observed => $composableBuilder(
    column: $table.observed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apply => $composableBuilder(
    column: $table.apply,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gratitude => $composableBuilder(
    column: $table.gratitude,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyFeedbacksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyFeedbacksTable> {
  $$DailyFeedbacksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<String> get observed =>
      $composableBuilder(column: $table.observed, builder: (column) => column);

  GeneratedColumn<String> get apply =>
      $composableBuilder(column: $table.apply, builder: (column) => column);

  GeneratedColumn<String> get gratitude =>
      $composableBuilder(column: $table.gratitude, builder: (column) => column);
}

class $$DailyFeedbacksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyFeedbacksTable,
          DailyFeedback,
          $$DailyFeedbacksTableFilterComposer,
          $$DailyFeedbacksTableOrderingComposer,
          $$DailyFeedbacksTableAnnotationComposer,
          $$DailyFeedbacksTableCreateCompanionBuilder,
          $$DailyFeedbacksTableUpdateCompanionBuilder,
          (
            DailyFeedback,
            BaseReferences<_$AppDatabase, $DailyFeedbacksTable, DailyFeedback>,
          ),
          DailyFeedback,
          PrefetchHooks Function()
        > {
  $$DailyFeedbacksTableTableManager(
    _$AppDatabase db,
    $DailyFeedbacksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyFeedbacksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyFeedbacksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyFeedbacksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> dateKey = const Value.absent(),
                Value<String?> observed = const Value.absent(),
                Value<String?> apply = const Value.absent(),
                Value<String?> gratitude = const Value.absent(),
              }) => DailyFeedbacksCompanion(
                dateKey: dateKey,
                observed: observed,
                apply: apply,
                gratitude: gratitude,
              ),
          createCompanionCallback:
              ({
                Value<int> dateKey = const Value.absent(),
                Value<String?> observed = const Value.absent(),
                Value<String?> apply = const Value.absent(),
                Value<String?> gratitude = const Value.absent(),
              }) => DailyFeedbacksCompanion.insert(
                dateKey: dateKey,
                observed: observed,
                apply: apply,
                gratitude: gratitude,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyFeedbacksTable, DailyFeedback>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyFeedbacksTable,
                    DailyFeedback
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyFeedbacksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyFeedbacksTable,
      DailyFeedback,
      $$DailyFeedbacksTableFilterComposer,
      $$DailyFeedbacksTableOrderingComposer,
      $$DailyFeedbacksTableAnnotationComposer,
      $$DailyFeedbacksTableCreateCompanionBuilder,
      $$DailyFeedbacksTableUpdateCompanionBuilder,
      (
        DailyFeedback,
        BaseReferences<_$AppDatabase, $DailyFeedbacksTable, DailyFeedback>,
      ),
      DailyFeedback,
      PrefetchHooks Function()
    >;
typedef $$FeedbacksTableCreateCompanionBuilder = FeedbacksCompanion Function({
  Value<int> id,
  required String scope,
  required int periodKey,
  Value<String?> goalText,
  Value<String?> result,
  Value<bool?> achieved,
  Value<String?> successPrinciple,
  Value<String?> failCause,
  Value<String?> fixAction,
  Value<String?> q1Mark,
  Value<String?> q1Reflect,
  Value<String?> q1Next,
  Value<String?> q2Mark,
  Value<String?> q2Reflect,
  Value<String?> q2Next,
  Value<String?> q3Mark,
  Value<String?> q3Reflect,
  Value<String?> q3Next,
  Value<String?> freeNote,
});
typedef $$FeedbacksTableUpdateCompanionBuilder = FeedbacksCompanion Function({
  Value<int> id,
  Value<String> scope,
  Value<int> periodKey,
  Value<String?> goalText,
  Value<String?> result,
  Value<bool?> achieved,
  Value<String?> successPrinciple,
  Value<String?> failCause,
  Value<String?> fixAction,
  Value<String?> q1Mark,
  Value<String?> q1Reflect,
  Value<String?> q1Next,
  Value<String?> q2Mark,
  Value<String?> q2Reflect,
  Value<String?> q2Next,
  Value<String?> q3Mark,
  Value<String?> q3Reflect,
  Value<String?> q3Next,
  Value<String?> freeNote,
});

class $$FeedbacksTableFilterComposer
    extends Composer<_$AppDatabase, $FeedbacksTable> {
  $$FeedbacksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodKey => $composableBuilder(
    column: $table.periodKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goalText => $composableBuilder(
    column: $table.goalText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get achieved => $composableBuilder(
    column: $table.achieved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get successPrinciple => $composableBuilder(
    column: $table.successPrinciple,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get failCause => $composableBuilder(
    column: $table.failCause,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fixAction => $composableBuilder(
    column: $table.fixAction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get q1Mark => $composableBuilder(
    column: $table.q1Mark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get q1Reflect => $composableBuilder(
    column: $table.q1Reflect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get q1Next => $composableBuilder(
    column: $table.q1Next,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get q2Mark => $composableBuilder(
    column: $table.q2Mark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get q2Reflect => $composableBuilder(
    column: $table.q2Reflect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get q2Next => $composableBuilder(
    column: $table.q2Next,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get q3Mark => $composableBuilder(
    column: $table.q3Mark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get q3Reflect => $composableBuilder(
    column: $table.q3Reflect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get q3Next => $composableBuilder(
    column: $table.q3Next,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get freeNote => $composableBuilder(
    column: $table.freeNote,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FeedbacksTableOrderingComposer
    extends Composer<_$AppDatabase, $FeedbacksTable> {
  $$FeedbacksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodKey => $composableBuilder(
    column: $table.periodKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goalText => $composableBuilder(
    column: $table.goalText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get achieved => $composableBuilder(
    column: $table.achieved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get successPrinciple => $composableBuilder(
    column: $table.successPrinciple,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get failCause => $composableBuilder(
    column: $table.failCause,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fixAction => $composableBuilder(
    column: $table.fixAction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get q1Mark => $composableBuilder(
    column: $table.q1Mark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get q1Reflect => $composableBuilder(
    column: $table.q1Reflect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get q1Next => $composableBuilder(
    column: $table.q1Next,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get q2Mark => $composableBuilder(
    column: $table.q2Mark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get q2Reflect => $composableBuilder(
    column: $table.q2Reflect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get q2Next => $composableBuilder(
    column: $table.q2Next,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get q3Mark => $composableBuilder(
    column: $table.q3Mark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get q3Reflect => $composableBuilder(
    column: $table.q3Reflect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get q3Next => $composableBuilder(
    column: $table.q3Next,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get freeNote => $composableBuilder(
    column: $table.freeNote,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FeedbacksTableAnnotationComposer
    extends Composer<_$AppDatabase, $FeedbacksTable> {
  $$FeedbacksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  GeneratedColumn<int> get periodKey =>
      $composableBuilder(column: $table.periodKey, builder: (column) => column);

  GeneratedColumn<String> get goalText =>
      $composableBuilder(column: $table.goalText, builder: (column) => column);

  GeneratedColumn<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumn<bool> get achieved =>
      $composableBuilder(column: $table.achieved, builder: (column) => column);

  GeneratedColumn<String> get successPrinciple => $composableBuilder(
    column: $table.successPrinciple,
    builder: (column) => column,
  );

  GeneratedColumn<String> get failCause =>
      $composableBuilder(column: $table.failCause, builder: (column) => column);

  GeneratedColumn<String> get fixAction =>
      $composableBuilder(column: $table.fixAction, builder: (column) => column);

  GeneratedColumn<String> get q1Mark =>
      $composableBuilder(column: $table.q1Mark, builder: (column) => column);

  GeneratedColumn<String> get q1Reflect =>
      $composableBuilder(column: $table.q1Reflect, builder: (column) => column);

  GeneratedColumn<String> get q1Next =>
      $composableBuilder(column: $table.q1Next, builder: (column) => column);

  GeneratedColumn<String> get q2Mark =>
      $composableBuilder(column: $table.q2Mark, builder: (column) => column);

  GeneratedColumn<String> get q2Reflect =>
      $composableBuilder(column: $table.q2Reflect, builder: (column) => column);

  GeneratedColumn<String> get q2Next =>
      $composableBuilder(column: $table.q2Next, builder: (column) => column);

  GeneratedColumn<String> get q3Mark =>
      $composableBuilder(column: $table.q3Mark, builder: (column) => column);

  GeneratedColumn<String> get q3Reflect =>
      $composableBuilder(column: $table.q3Reflect, builder: (column) => column);

  GeneratedColumn<String> get q3Next =>
      $composableBuilder(column: $table.q3Next, builder: (column) => column);

  GeneratedColumn<String> get freeNote =>
      $composableBuilder(column: $table.freeNote, builder: (column) => column);
}

class $$FeedbacksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FeedbacksTable,
          FeedbackEntry,
          $$FeedbacksTableFilterComposer,
          $$FeedbacksTableOrderingComposer,
          $$FeedbacksTableAnnotationComposer,
          $$FeedbacksTableCreateCompanionBuilder,
          $$FeedbacksTableUpdateCompanionBuilder,
          (
            FeedbackEntry,
            BaseReferences<_$AppDatabase, $FeedbacksTable, FeedbackEntry>,
          ),
          FeedbackEntry,
          PrefetchHooks Function()
        > {
  $$FeedbacksTableTableManager(_$AppDatabase db, $FeedbacksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeedbacksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeedbacksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeedbacksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> scope = const Value.absent(),
                Value<int> periodKey = const Value.absent(),
                Value<String?> goalText = const Value.absent(),
                Value<String?> result = const Value.absent(),
                Value<bool?> achieved = const Value.absent(),
                Value<String?> successPrinciple = const Value.absent(),
                Value<String?> failCause = const Value.absent(),
                Value<String?> fixAction = const Value.absent(),
                Value<String?> q1Mark = const Value.absent(),
                Value<String?> q1Reflect = const Value.absent(),
                Value<String?> q1Next = const Value.absent(),
                Value<String?> q2Mark = const Value.absent(),
                Value<String?> q2Reflect = const Value.absent(),
                Value<String?> q2Next = const Value.absent(),
                Value<String?> q3Mark = const Value.absent(),
                Value<String?> q3Reflect = const Value.absent(),
                Value<String?> q3Next = const Value.absent(),
                Value<String?> freeNote = const Value.absent(),
              }) => FeedbacksCompanion(
                id: id,
                scope: scope,
                periodKey: periodKey,
                goalText: goalText,
                result: result,
                achieved: achieved,
                successPrinciple: successPrinciple,
                failCause: failCause,
                fixAction: fixAction,
                q1Mark: q1Mark,
                q1Reflect: q1Reflect,
                q1Next: q1Next,
                q2Mark: q2Mark,
                q2Reflect: q2Reflect,
                q2Next: q2Next,
                q3Mark: q3Mark,
                q3Reflect: q3Reflect,
                q3Next: q3Next,
                freeNote: freeNote,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String scope,
                required int periodKey,
                Value<String?> goalText = const Value.absent(),
                Value<String?> result = const Value.absent(),
                Value<bool?> achieved = const Value.absent(),
                Value<String?> successPrinciple = const Value.absent(),
                Value<String?> failCause = const Value.absent(),
                Value<String?> fixAction = const Value.absent(),
                Value<String?> q1Mark = const Value.absent(),
                Value<String?> q1Reflect = const Value.absent(),
                Value<String?> q1Next = const Value.absent(),
                Value<String?> q2Mark = const Value.absent(),
                Value<String?> q2Reflect = const Value.absent(),
                Value<String?> q2Next = const Value.absent(),
                Value<String?> q3Mark = const Value.absent(),
                Value<String?> q3Reflect = const Value.absent(),
                Value<String?> q3Next = const Value.absent(),
                Value<String?> freeNote = const Value.absent(),
              }) => FeedbacksCompanion.insert(
                id: id,
                scope: scope,
                periodKey: periodKey,
                goalText: goalText,
                result: result,
                achieved: achieved,
                successPrinciple: successPrinciple,
                failCause: failCause,
                fixAction: fixAction,
                q1Mark: q1Mark,
                q1Reflect: q1Reflect,
                q1Next: q1Next,
                q2Mark: q2Mark,
                q2Reflect: q2Reflect,
                q2Next: q2Next,
                q3Mark: q3Mark,
                q3Reflect: q3Reflect,
                q3Next: q3Next,
                freeNote: freeNote,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FeedbacksTable, FeedbackEntry>(table),
                  BaseReferences<_$AppDatabase, $FeedbacksTable, FeedbackEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FeedbacksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FeedbacksTable,
      FeedbackEntry,
      $$FeedbacksTableFilterComposer,
      $$FeedbacksTableOrderingComposer,
      $$FeedbacksTableAnnotationComposer,
      $$FeedbacksTableCreateCompanionBuilder,
      $$FeedbacksTableUpdateCompanionBuilder,
      (
        FeedbackEntry,
        BaseReferences<_$AppDatabase, $FeedbacksTable, FeedbackEntry>,
      ),
      FeedbackEntry,
      PrefetchHooks Function()
    >;
typedef $$RemindersTableCreateCompanionBuilder = RemindersCompanion Function({
  Value<int> id,
  required String type,
  required String page,
  Value<int?> targetId,
  required String rule,
  Value<bool> enabled,
  Value<String?> message,
});
typedef $$RemindersTableUpdateCompanionBuilder = RemindersCompanion Function({
  Value<int> id,
  Value<String> type,
  Value<String> page,
  Value<int?> targetId,
  Value<String> rule,
  Value<bool> enabled,
  Value<String?> message,
});

class $$RemindersTableFilterComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rule => $composableBuilder(
    column: $table.rule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rule => $composableBuilder(
    column: $table.rule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<int> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  GeneratedColumn<String> get rule =>
      $composableBuilder(column: $table.rule, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);
}

class $$RemindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RemindersTable,
          Reminder,
          $$RemindersTableFilterComposer,
          $$RemindersTableOrderingComposer,
          $$RemindersTableAnnotationComposer,
          $$RemindersTableCreateCompanionBuilder,
          $$RemindersTableUpdateCompanionBuilder,
          (Reminder, BaseReferences<_$AppDatabase, $RemindersTable, Reminder>),
          Reminder,
          PrefetchHooks Function()
        > {
  $$RemindersTableTableManager(_$AppDatabase db, $RemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> page = const Value.absent(),
                Value<int?> targetId = const Value.absent(),
                Value<String> rule = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String?> message = const Value.absent(),
              }) => RemindersCompanion(
                id: id,
                type: type,
                page: page,
                targetId: targetId,
                rule: rule,
                enabled: enabled,
                message: message,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String type,
                required String page,
                Value<int?> targetId = const Value.absent(),
                required String rule,
                Value<bool> enabled = const Value.absent(),
                Value<String?> message = const Value.absent(),
              }) => RemindersCompanion.insert(
                id: id,
                type: type,
                page: page,
                targetId: targetId,
                rule: rule,
                enabled: enabled,
                message: message,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemindersTable, Reminder>(table),
                  BaseReferences<_$AppDatabase, $RemindersTable, Reminder>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RemindersTable,
      Reminder,
      $$RemindersTableFilterComposer,
      $$RemindersTableOrderingComposer,
      $$RemindersTableAnnotationComposer,
      $$RemindersTableCreateCompanionBuilder,
      $$RemindersTableUpdateCompanionBuilder,
      (Reminder, BaseReferences<_$AppDatabase, $RemindersTable, Reminder>),
      Reminder,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$RecurrencesTableTableManager get recurrences =>
      $$RecurrencesTableTableManager(_db, _db.recurrences);
  $$TimeBlocksTableTableManager get timeBlocks =>
      $$TimeBlocksTableTableManager(_db, _db.timeBlocks);
  $$RunningTimersTableTableManager get runningTimers =>
      $$RunningTimersTableTableManager(_db, _db.runningTimers);
  $$MonthsTableTableManager get months =>
      $$MonthsTableTableManager(_db, _db.months);
  $$FocusBoardItemsTableTableManager get focusBoardItems =>
      $$FocusBoardItemsTableTableManager(_db, _db.focusBoardItems);
  $$MonthlyGoalsTableTableManager get monthlyGoals =>
      $$MonthlyGoalsTableTableManager(_db, _db.monthlyGoals);
  $$ActionItemsTableTableManager get actionItems =>
      $$ActionItemsTableTableManager(_db, _db.actionItems);
  $$WeekPlanTextsTableTableManager get weekPlanTexts =>
      $$WeekPlanTextsTableTableManager(_db, _db.weekPlanTexts);
  $$ChallengesTableTableManager get challenges =>
      $$ChallengesTableTableManager(_db, _db.challenges);
  $$ChallengeChecksTableTableManager get challengeChecks =>
      $$ChallengeChecksTableTableManager(_db, _db.challengeChecks);
  $$CalendarNotesTableTableManager get calendarNotes =>
      $$CalendarNotesTableTableManager(_db, _db.calendarNotes);
  $$WeeksTableTableManager get weeks =>
      $$WeeksTableTableManager(_db, _db.weeks);
  $$TimeTrackerReviewsTableTableManager get timeTrackerReviews =>
      $$TimeTrackerReviewsTableTableManager(_db, _db.timeTrackerReviews);
  $$TodoItemsTableTableManager get todoItems =>
      $$TodoItemsTableTableManager(_db, _db.todoItems);
  $$DailyFeedbacksTableTableManager get dailyFeedbacks =>
      $$DailyFeedbacksTableTableManager(_db, _db.dailyFeedbacks);
  $$FeedbacksTableTableManager get feedbacks =>
      $$FeedbacksTableTableManager(_db, _db.feedbacks);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
}
