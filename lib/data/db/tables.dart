// Drift 스키마 v1. 기준: docs/design/02-data-model.md
//
// 표기: 시각 = UTC epoch ms(int), dateKey = yyyymmdd, monthKey = yyyymm,
// weekKey = 그 주 시작일의 dateKey.
//
// 컬럼 CHECK 제약은 Drift 문서 방식대로 자기 자신을 참조한다(예: kind.isIn(...)).
// 이는 실행 시 재귀 호출이 아니라 Drift 코드 생성 대상이므로 recursive_getters 린트를 끈다.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

// ───────────────────────── 1. 공통·설정 ─────────────────────────

@DataClassName('AppSetting')
class AppSettings extends Table {
  @override
  String get tableName => 'settings';

  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get dayStartHour => integer().withDefault(const Constant(4)).check(dayStartHour.isBetweenValues(0, 23))();
  IntColumn get weekStart => integer().withDefault(const Constant(7)).check(weekStart.isBetweenValues(1, 7))();
  IntColumn get gridMinutes => integer().withDefault(const Constant(60)).check(gridMinutes.isIn(const [10, 30, 60]))();
  BoolColumn get autoConfirmPlan => boolean().withDefault(const Constant(true))();
  TextColumn get lastEntryKind => text().withDefault(const Constant('plan')).check(lastEntryKind.isIn(const ['plan', 'actual']))();
  TextColumn get background => text().withDefault(const Constant('plain')).check(background.isIn(const ['plain', 'dot', 'line']))();
  IntColumn get longTimerMinutes => integer().withDefault(const Constant(180))();
  BoolColumn get onboarded => boolean().withDefault(const Constant(false))();

  // v2 (04-m1-weekly 3절)
  IntColumn get autoConfirmedThrough => integer().nullable()();
  IntColumn get todoPromptedDate => integer().nullable()();

  // v3 (06-m3 3절)
  BoolColumn get notificationsOn => boolean().withDefault(const Constant(true))();
  IntColumn get dndStartMinute => integer().nullable()();
  IntColumn get dndEndMinute => integer().nullable()();
  BoolColumn get remindersSeeded => boolean().withDefault(const Constant(false))();

  // v4 (설계 12 다크 모드)
  TextColumn get themeMode => text().withDefault(const Constant('system')).check(themeMode.isIn(const ['system', 'light', 'dark']))();

  // v5 (설계 18 앱 잠금)
  BoolColumn get appLock => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (id = 1)'];
}

// Flutter의 Category 애너테이션과 이름이 겹치지 않게 한다 (02-data-model 8절).
@DataClassName('CategoryEntry')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 20)();
  TextColumn get type => text().check(type.isIn(const ['focus', 'waste', 'neutral']))();
  IntColumn get color => integer()();
  TextColumn get icon => text().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();

  /// v3: 카테고리 기본 일정 알림 JSON (06-m3 3절).
  TextColumn get defaultAlarm => text().nullable()();

  // withLength는 Dart 쪽 검증뿐이라 SQL에도 같은 제약을 둔다.
  @override
  List<String> get customConstraints => ['CHECK (length(name) BETWEEN 1 AND 20)'];
}

// ───────────────────────── 2. 시간 기록 ─────────────────────────

@DataClassName('Recurrence')
class Recurrences extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get rule => text().check(rule.isIn(const ['daily', 'weekdays', 'weekly']))();
  IntColumn get weekdayMask => integer().withDefault(const Constant(0))();
  IntColumn get startMinute => integer()();
  IntColumn get durationMinutes => integer().check(durationMinutes.isBiggerThanValue(0))();
  IntColumn get categoryId => integer().references(Categories, #id)();
  TextColumn get title => text().nullable()();
  IntColumn get untilDateKey => integer().nullable()();

  // v2 (04-m1-weekly 3절)
  IntColumn get startDateKey => integer().withDefault(const Constant(0))();
  IntColumn get generatedUntil => integer().nullable()();
  TextColumn get note => text().nullable()();
}

@DataClassName('TimeBlock')
@TableIndex(name: 'idx_time_blocks_start', columns: {#startAt})
@TableIndex(name: 'idx_time_blocks_kind_start', columns: {#kind, #startAt})
class TimeBlocks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text().check(kind.isIn(const ['plan', 'actual']))();
  IntColumn get categoryId => integer().references(Categories, #id)();
  TextColumn get title => text().nullable()();
  IntColumn get startAt => integer()();
  IntColumn get endAt => integer()();
  TextColumn get note => text().nullable()();
  TextColumn get tags => text().nullable()();
  TextColumn get planStatus => text().nullable().check(planStatus.isIn(const ['pending', 'done', 'skipped', 'auto']))();
  IntColumn get planBlockId => integer().nullable().references(TimeBlocks, #id, onDelete: KeyAction.setNull)();
  IntColumn get recurrenceId => integer().nullable().references(Recurrences, #id, onDelete: KeyAction.setNull)();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  List<String> get customConstraints => [
        'CHECK (end_at > start_at)',
        "CHECK (kind = 'plan' OR plan_status IS NULL)",
      ];
}

@DataClassName('RunningTimer')
class RunningTimers extends Table {
  @override
  String get tableName => 'running_timer';

  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get categoryId => integer().references(Categories, #id)();
  TextColumn get title => text().nullable()();
  IntColumn get startedAt => integer()();
  IntColumn get planBlockId => integer().nullable().references(TimeBlocks, #id, onDelete: KeyAction.setNull)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (id = 1)'];
}

// ───────────────────────── 3. 월간 ─────────────────────────

@DataClassName('Month')
class Months extends Table {
  IntColumn get monthKey => integer()();
  TextColumn get timeSlots => text().nullable()();
  TextColumn get timeSlotCustom => text().nullable()();
  TextColumn get place => text().nullable()();
  IntColumn get planStartMinute => integer().nullable()();
  IntColumn get planEndMinute => integer().nullable()();
  IntColumn get dailyMinutes => integer().nullable()();
  IntColumn get weeklyMinutes => integer().nullable()();
  TextColumn get smartText => text().nullable()();
  TextColumn get smartParentGoal => text().nullable()();
  BoolColumn get smartS => boolean().withDefault(const Constant(false))();
  BoolColumn get smartM => boolean().withDefault(const Constant(false))();
  BoolColumn get smartA => boolean().withDefault(const Constant(false))();
  BoolColumn get smartR => boolean().withDefault(const Constant(false))();
  BoolColumn get smartT => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {monthKey};
}

@DataClassName('FocusBoardItem')
class FocusBoardItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get monthKey => integer()();
  TextColumn get body => text().named('text')();
  TextColumn get quadrant => text().nullable().check(quadrant.isIn(const ['ui', 'in', 'un', 'nn']))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

@DataClassName('MonthlyGoal')
class MonthlyGoals extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get monthKey => integer()();
  TextColumn get body => text().named('text')();
  IntColumn get rank => integer().check(rank.isBetweenValues(1, 5))();
  BoolColumn get isFocus => boolean().withDefault(const Constant(false))();
  IntColumn get sourceItemId => integer().nullable().references(FocusBoardItems, #id, onDelete: KeyAction.setNull)();
  RealColumn get targetValue => real().nullable()();
  TextColumn get unit => text().nullable()();
  RealColumn get resultValue => real().nullable()();
  IntColumn get deadlineDateKey => integer().nullable()();
}

@DataClassName('ActionItem')
class ActionItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get monthKey => integer()();
  TextColumn get kind => text().check(kind.isIn(const ['todo', 'obstacle']))();
  TextColumn get body => text().named('text')();
  IntColumn get estMinutes => integer().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

@DataClassName('WeekPlanText')
class WeekPlanTexts extends Table {
  IntColumn get monthKey => integer()();
  IntColumn get weekIndex => integer().check(weekIndex.isBetweenValues(1, 5))();
  TextColumn get body => text().named('text')();

  @override
  Set<Column> get primaryKey => {monthKey, weekIndex};
}

@DataClassName('Challenge')
class Challenges extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get monthKey => integer()();
  TextColumn get title => text().withLength(min: 1, max: 40)();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  List<String> get customConstraints => ['CHECK (length(title) BETWEEN 1 AND 40)'];
}

@DataClassName('ChallengeCheck')
class ChallengeChecks extends Table {
  IntColumn get challengeId => integer().references(Challenges, #id, onDelete: KeyAction.cascade)();
  IntColumn get dateKey => integer()();

  @override
  Set<Column> get primaryKey => {challengeId, dateKey};
}

@DataClassName('CalendarNote')
class CalendarNotes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get dateKey => integer()();
  TextColumn get kind => text().check(kind.isIn(const ['memo', 'event']))();
  TextColumn get body => text().named('text')();
  IntColumn get startAt => integer().nullable()();
  IntColumn get endAt => integer().nullable()();
}

// ───────────────────────── 4. 주간·일간 ─────────────────────────

@DataClassName('Week')
class Weeks extends Table {
  IntColumn get weekKey => integer()();
  IntColumn get monthKey => integer()();
  IntColumn get weekIndex => integer().check(weekIndex.isBetweenValues(1, 5))();
  TextColumn get weeklyFocus => text().nullable()();
  RealColumn get targetValue => real().nullable()();
  TextColumn get unit => text().nullable()();
  RealColumn get resultValue => real().nullable()();
  TextColumn get memo => text().nullable()();
  TextColumn get freeMemo => text().nullable()();
  IntColumn get targetFocusMinutes => integer().nullable()();
  IntColumn get wasteLimitMinutes => integer().nullable()();

  @override
  Set<Column> get primaryKey => {weekKey};
}

@DataClassName('TimeTrackerReview')
class TimeTrackerReviews extends Table {
  // FK 없음: weeks 행이 없어도 회고를 저장할 수 있다 (02-data-model 7절).
  IntColumn get weekKey => integer()();
  TextColumn get focusNote => text().nullable()();
  TextColumn get wasteReason => text().nullable()();
  TextColumn get env => text().nullable()();
  TextColumn get peakHour => text().nullable()();
  TextColumn get person => text().nullable()();
  TextColumn get medium => text().nullable()();
  TextColumn get emotion => text().nullable()();
  TextColumn get fixEnv => text().nullable()();
  TextColumn get fixTime => text().nullable()();
  TextColumn get fixPerson => text().nullable()();
  TextColumn get fixRemove => text().nullable()();
  TextColumn get fixEmotion => text().nullable()();
  TextColumn get nextWeekApply => text().nullable()();

  @override
  Set<Column> get primaryKey => {weekKey};
}

@DataClassName('TodoItem')
class TodoItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get dateKey => integer()();
  TextColumn get body => text().named('text')();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get carriedFromId => integer().nullable().references(TodoItems, #id, onDelete: KeyAction.setNull)();
  IntColumn get remindAt => integer().nullable()();
}

@DataClassName('DailyFeedback')
class DailyFeedbacks extends Table {
  IntColumn get dateKey => integer()();
  TextColumn get observed => text().nullable()();
  TextColumn get apply => text().nullable()();
  TextColumn get gratitude => text().nullable()();

  @override
  Set<Column> get primaryKey => {dateKey};
}

// Flutter의 Feedback 클래스와 이름이 겹치지 않게 한다 (02-data-model 8절).
@DataClassName('FeedbackEntry')
class Feedbacks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get scope => text().check(scope.isIn(const ['week', 'month']))();
  IntColumn get periodKey => integer()();
  TextColumn get goalText => text().nullable()();
  TextColumn get result => text().nullable()();
  BoolColumn get achieved => boolean().nullable()();
  TextColumn get successPrinciple => text().nullable()();
  TextColumn get failCause => text().nullable()();
  TextColumn get fixAction => text().nullable()();
  TextColumn get q1Mark => text().nullable().check(q1Mark.isIn(const ['O', 'T', 'X']))();
  TextColumn get q1Reflect => text().nullable()();
  TextColumn get q1Next => text().nullable()();
  TextColumn get q2Mark => text().nullable().check(q2Mark.isIn(const ['O', 'T', 'X']))();
  TextColumn get q2Reflect => text().nullable()();
  TextColumn get q2Next => text().nullable()();
  TextColumn get q3Mark => text().nullable().check(q3Mark.isIn(const ['O', 'T', 'X']))();
  TextColumn get q3Reflect => text().nullable()();
  TextColumn get q3Next => text().nullable()();
  TextColumn get freeNote => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {scope, periodKey},
      ];
}

// ───────────────────────── 5. 알림 ─────────────────────────

@DataClassName('Reminder')
class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text().check(type.isIn(const [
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
      ]))();
  TextColumn get page => text().check(page.isIn(const [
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
      ]))();
  IntColumn get targetId => integer().nullable()();
  TextColumn get rule => text()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  TextColumn get message => text().nullable()();
}
