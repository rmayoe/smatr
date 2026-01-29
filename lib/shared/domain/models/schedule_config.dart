import 'package:equatable/equatable.dart';
import 'package:practae/shared/domain/enums/frequency_type.dart';
import 'package:practae/shared/domain/models/time_of_day_model.dart';

/// Configuration for learning schedule frequency
class ScheduleConfig with EquatableMixin {
  /// Type of frequency (daily, weekly, specificDays, custom)
  final FrequencyType type;

  /// Selected days for specificDays type
  final Set<DayOfWeek> selectedDays;

  /// Time of day to practice
  final TimeOfDayModel? time;

  /// Custom RRule string for custom type
  final String? customRRule;

  const ScheduleConfig({
    this.type = FrequencyType.daily,
    this.selectedDays = const {},
    this.time,
    this.customRRule,
  });

  /// Daily schedule
  factory ScheduleConfig.daily({TimeOfDayModel? time}) =>
      ScheduleConfig(type: FrequencyType.daily, time: time);

  /// Weekly schedule (once a week)
  factory ScheduleConfig.weekly({TimeOfDayModel? time}) =>
      ScheduleConfig(type: FrequencyType.weekly, time: time);

  /// Weekends only (Saturday and Sunday)
  factory ScheduleConfig.weekends({TimeOfDayModel? time}) => ScheduleConfig(
    type: FrequencyType.specificDays,
    selectedDays: const {DayOfWeek.saturday, DayOfWeek.sunday},
    time: time,
  );

  /// Weekdays only (Monday through Friday)
  factory ScheduleConfig.weekdays({TimeOfDayModel? time}) => ScheduleConfig(
    type: FrequencyType.specificDays,
    selectedDays: const {
      DayOfWeek.monday,
      DayOfWeek.tuesday,
      DayOfWeek.wednesday,
      DayOfWeek.thursday,
      DayOfWeek.friday,
    },
    time: time,
  );

  /// Custom schedule with RRule
  factory ScheduleConfig.custom(String rrule, {TimeOfDayModel? time}) =>
      ScheduleConfig(type: FrequencyType.custom, customRRule: rrule, time: time);

  /// Parse from RRule string (for deserialization from local storage)
  factory ScheduleConfig.fromRRule(String rrule) {
    // Handle daily frequency
    if (rrule == 'FREQ=DAILY' || rrule.startsWith('FREQ=DAILY;')) {
      return const ScheduleConfig(type: FrequencyType.daily);
    }

    // Handle weekly frequency without specific days
    if (rrule == 'FREQ=WEEKLY') {
      return const ScheduleConfig(type: FrequencyType.weekly);
    }

    // Handle weekly with specific days (FREQ=WEEKLY;BYDAY=MO,WE,FR)
    if (rrule.startsWith('FREQ=WEEKLY;BYDAY=')) {
      final bydayPart = rrule.split('BYDAY=').last;
      final dayCodes = bydayPart.split(',');
      final days = <DayOfWeek>{};

      for (final code in dayCodes) {
        final day = DayOfWeek.fromRRuleCode(code.trim());
        if (day != null) {
          days.add(day);
        }
      }

      return ScheduleConfig(type: FrequencyType.specificDays, selectedDays: days);
    }

    // Default fallback - treat as custom
    return ScheduleConfig(type: FrequencyType.custom, customRRule: rrule);
  }

  /// Generate iCalendar RRule string
  String toRRule() {
    switch (type) {
      case FrequencyType.daily:
        return 'FREQ=DAILY';

      case FrequencyType.weekly:
        return 'FREQ=WEEKLY';

      case FrequencyType.specificDays:
        if (selectedDays.isEmpty) return 'FREQ=DAILY';
        final days = selectedDays.toList()..sort((a, b) => a.weekday.compareTo(b.weekday));
        final dayCodes = days.map((d) => d.rruleCode).join(',');
        return 'FREQ=WEEKLY;BYDAY=$dayCodes';

      case FrequencyType.custom:
        return customRRule ?? 'FREQ=DAILY';
    }
  }

  /// Generate user-friendly display text
  String toDisplayText() {
    final timeText = time != null ? ' at ${time!.toDisplayText()}' : '';

    switch (type) {
      case FrequencyType.daily:
        return 'Everyday$timeText';

      case FrequencyType.weekly:
        return 'Weekly$timeText';

      case FrequencyType.specificDays:
        if (selectedDays.isEmpty) return 'No days selected';
        final daysText = _formatDays();
        return '$daysText$timeText';

      case FrequencyType.custom:
        return 'Custom schedule$timeText';
    }
  }

  String _formatDays() {
    if (_isWeekend) return 'Weekends';
    if (_isWeekdays) return 'Weekdays';

    // Sort days by weekday order
    final sorted = selectedDays.toList()..sort((a, b) => a.weekday.compareTo(b.weekday));
    return sorted.map((d) => d.shortName).join(', ');
  }

  bool get _isWeekend =>
      selectedDays.length == 2 &&
      selectedDays.contains(DayOfWeek.saturday) &&
      selectedDays.contains(DayOfWeek.sunday);

  bool get _isWeekdays =>
      selectedDays.length == 5 &&
      !selectedDays.contains(DayOfWeek.saturday) &&
      !selectedDays.contains(DayOfWeek.sunday);

  /// Create a copy with modified values
  ScheduleConfig copyWith({
    FrequencyType? type,
    Set<DayOfWeek>? selectedDays,
    TimeOfDayModel? time,
    String? customRRule,
  }) {
    return ScheduleConfig(
      type: type ?? this.type,
      selectedDays: selectedDays ?? this.selectedDays,
      time: time ?? this.time,
      customRRule: customRRule ?? this.customRRule,
    );
  }

  @override
  List<Object?> get props => [type, selectedDays, time, customRRule];

  /// Check if a given date is scheduled based on this config
  bool isScheduledForDate(DateTime date) {
    switch (type) {
      case FrequencyType.daily:
        return true;

      case FrequencyType.weekly:
        // Weekly means once a week - check if it's the same weekday as start date
        // For simplicity, treat as "any day is valid" since we don't track start
        return true;

      case FrequencyType.specificDays:
        if (selectedDays.isEmpty) return true;
        final dayOfWeek = DayOfWeek.fromDateTime(date);
        return selectedDays.contains(dayOfWeek);

      case FrequencyType.custom:
        // For custom RRule, default to true (would need full RRule parser)
        return true;
    }
  }

  /// Get the next scheduled date from a given start date
  DateTime getNextScheduledDate(DateTime from) {
    var candidate = DateTime(from.year, from.month, from.day);

    // Apply time if available, otherwise default to 9:00 AM
    final scheduleTime = time ?? const TimeOfDayModel(hour: 9, minute: 0);
    candidate = DateTime(
      candidate.year,
      candidate.month,
      candidate.day,
      scheduleTime.hour,
      scheduleTime.minute,
    );

    // If candidate is in the past or today before now, move to next occurrence
    final now = DateTime.now();
    if (candidate.isBefore(now) || candidate.isAtSameMomentAs(now)) {
      candidate = candidate.add(const Duration(days: 1));
      candidate = DateTime(
        candidate.year,
        candidate.month,
        candidate.day,
        scheduleTime.hour,
        scheduleTime.minute,
      );
    }

    // Find the next valid day based on schedule type
    switch (type) {
      case FrequencyType.daily:
        return candidate;

      case FrequencyType.weekly:
        // Weekly - return next occurrence (could be 7 days out)
        return candidate;

      case FrequencyType.specificDays:
        if (selectedDays.isEmpty) return candidate;

        // Find the next day that matches selected days
        for (var i = 0; i < 7; i++) {
          final checkDate = candidate.add(Duration(days: i));
          final dayOfWeek = DayOfWeek.fromDateTime(checkDate);
          if (selectedDays.contains(dayOfWeek)) {
            if (time != null) {
              return DateTime(
                checkDate.year,
                checkDate.month,
                checkDate.day,
                time!.hour,
                time!.minute,
              );
            }
            return DateTime(checkDate.year, checkDate.month, checkDate.day);
          }
        }
        return candidate; // Fallback

      case FrequencyType.custom:
        // For custom RRule, default to next day
        return candidate;
    }
  }
}
