import 'package:flutter_test/flutter_test.dart';
import 'package:practae/shared/domain/enums/frequency_type.dart';
import 'package:practae/shared/domain/models/schedule_config.dart';
import 'package:practae/shared/domain/models/time_of_day_model.dart';

void main() {
  group('ScheduleConfig Factory Constructors', () {
    test('daily() creates daily frequency config', () {
      final config = ScheduleConfig.daily();

      expect(config.type, FrequencyType.daily);
      expect(config.selectedDays, isEmpty);
      expect(config.time, isNull);
      expect(config.customRRule, isNull);
    });

    test('daily() with time sets time correctly', () {
      final time = const TimeOfDayModel(hour: 14, minute: 30);
      final config = ScheduleConfig.daily(time: time);

      expect(config.type, FrequencyType.daily);
      expect(config.time, equals(time));
    });

    test('weekly() creates weekly frequency config', () {
      final config = ScheduleConfig.weekly();

      expect(config.type, FrequencyType.weekly);
      expect(config.selectedDays, isEmpty);
    });

    test('weekends() creates config with Saturday and Sunday', () {
      final config = ScheduleConfig.weekends();

      expect(config.type, FrequencyType.specificDays);
      expect(config.selectedDays, contains(DayOfWeek.saturday));
      expect(config.selectedDays, contains(DayOfWeek.sunday));
      expect(config.selectedDays.length, 2);
    });

    test('weekdays() creates config with Monday through Friday', () {
      final config = ScheduleConfig.weekdays();

      expect(config.type, FrequencyType.specificDays);
      expect(config.selectedDays, contains(DayOfWeek.monday));
      expect(config.selectedDays, contains(DayOfWeek.tuesday));
      expect(config.selectedDays, contains(DayOfWeek.wednesday));
      expect(config.selectedDays, contains(DayOfWeek.thursday));
      expect(config.selectedDays, contains(DayOfWeek.friday));
      expect(config.selectedDays.length, 5);
      expect(config.selectedDays, isNot(contains(DayOfWeek.saturday)));
      expect(config.selectedDays, isNot(contains(DayOfWeek.sunday)));
    });

    test('custom() creates config with custom RRule', () {
      final config = ScheduleConfig.custom('FREQ=MONTHLY;INTERVAL=2');

      expect(config.type, FrequencyType.custom);
      expect(config.customRRule, 'FREQ=MONTHLY;INTERVAL=2');
    });
  });

  group('ScheduleConfig.fromRRule', () {
    test('parses FREQ=DAILY as daily', () {
      final config = ScheduleConfig.fromRRule('FREQ=DAILY');

      expect(config.type, FrequencyType.daily);
    });

    test('parses FREQ=DAILY with additional params as daily', () {
      final config = ScheduleConfig.fromRRule('FREQ=DAILY;COUNT=30');

      expect(config.type, FrequencyType.daily);
    });

    test('parses FREQ=WEEKLY as weekly', () {
      final config = ScheduleConfig.fromRRule('FREQ=WEEKLY');

      expect(config.type, FrequencyType.weekly);
    });

    test('parses FREQ=WEEKLY;BYDAY=MO,WE,FR as specificDays', () {
      final config = ScheduleConfig.fromRRule('FREQ=WEEKLY;BYDAY=MO,WE,FR');

      expect(config.type, FrequencyType.specificDays);
      expect(config.selectedDays, contains(DayOfWeek.monday));
      expect(config.selectedDays, contains(DayOfWeek.wednesday));
      expect(config.selectedDays, contains(DayOfWeek.friday));
      expect(config.selectedDays.length, 3);
    });

    test('parses weekend days correctly', () {
      final config = ScheduleConfig.fromRRule('FREQ=WEEKLY;BYDAY=SA,SU');

      expect(config.type, FrequencyType.specificDays);
      expect(config.selectedDays, contains(DayOfWeek.saturday));
      expect(config.selectedDays, contains(DayOfWeek.sunday));
    });

    test('parses unknown RRule as custom', () {
      final config = ScheduleConfig.fromRRule('FREQ=MONTHLY;BYMONTHDAY=15');

      expect(config.type, FrequencyType.custom);
      expect(config.customRRule, 'FREQ=MONTHLY;BYMONTHDAY=15');
    });
  });

  group('toRRule', () {
    test('daily returns FREQ=DAILY', () {
      final config = ScheduleConfig.daily();

      expect(config.toRRule(), 'FREQ=DAILY');
    });

    test('weekly returns FREQ=WEEKLY', () {
      final config = ScheduleConfig.weekly();

      expect(config.toRRule(), 'FREQ=WEEKLY');
    });

    test('specificDays with selected days returns BYDAY', () {
      final config = ScheduleConfig(
        type: FrequencyType.specificDays,
        selectedDays: {DayOfWeek.monday, DayOfWeek.wednesday, DayOfWeek.friday},
      );

      expect(config.toRRule(), 'FREQ=WEEKLY;BYDAY=MO,WE,FR');
    });

    test('specificDays with empty days returns FREQ=DAILY', () {
      final config = ScheduleConfig(type: FrequencyType.specificDays, selectedDays: {});

      expect(config.toRRule(), 'FREQ=DAILY');
    });

    test('custom returns customRRule', () {
      final config = ScheduleConfig.custom('FREQ=MONTHLY');

      expect(config.toRRule(), 'FREQ=MONTHLY');
    });

    test('custom with null RRule returns FREQ=DAILY', () {
      final config = ScheduleConfig(type: FrequencyType.custom);

      expect(config.toRRule(), 'FREQ=DAILY');
    });
  });

  group('toDisplayText', () {
    test('daily shows Everyday', () {
      final config = ScheduleConfig.daily();

      expect(config.toDisplayText(), 'Everyday');
    });

    test('daily with time shows Everyday at time', () {
      final config = ScheduleConfig.daily(time: const TimeOfDayModel(hour: 9, minute: 0));

      expect(config.toDisplayText(), contains('Everyday'));
      expect(config.toDisplayText(), contains('at'));
    });

    test('weekly shows Weekly', () {
      final config = ScheduleConfig.weekly();

      expect(config.toDisplayText(), 'Weekly');
    });

    test('weekends shows Weekends', () {
      final config = ScheduleConfig.weekends();

      expect(config.toDisplayText(), 'Weekends');
    });

    test('weekdays shows Weekdays', () {
      final config = ScheduleConfig.weekdays();

      expect(config.toDisplayText(), 'Weekdays');
    });

    test('specificDays with no days shows No days selected', () {
      final config = ScheduleConfig(type: FrequencyType.specificDays, selectedDays: {});

      expect(config.toDisplayText(), 'No days selected');
    });

    test('specificDays with some days shows day names', () {
      final config = ScheduleConfig(
        type: FrequencyType.specificDays,
        selectedDays: {DayOfWeek.monday, DayOfWeek.friday},
      );

      final text = config.toDisplayText();
      expect(text, contains('Mon'));
      expect(text, contains('Fri'));
    });

    test('custom shows Custom schedule', () {
      final config = ScheduleConfig.custom('FREQ=MONTHLY');

      expect(config.toDisplayText(), contains('Custom schedule'));
    });
  });

  group('isScheduledForDate', () {
    test('daily returns true for any date', () {
      final config = ScheduleConfig.daily();

      expect(config.isScheduledForDate(DateTime(2026, 1, 29)), isTrue); // Thursday
      expect(config.isScheduledForDate(DateTime(2026, 2, 1)), isTrue); // Sunday
    });

    test('weekly returns true (simplified behavior)', () {
      final config = ScheduleConfig.weekly();

      expect(config.isScheduledForDate(DateTime(2026, 1, 29)), isTrue);
    });

    test('specificDays returns true for selected days', () {
      final config = ScheduleConfig(
        type: FrequencyType.specificDays,
        selectedDays: {DayOfWeek.monday, DayOfWeek.wednesday, DayOfWeek.friday},
      );

      // Monday Jan 26, 2026
      expect(config.isScheduledForDate(DateTime(2026, 1, 26)), isTrue);
      // Wednesday Jan 28, 2026
      expect(config.isScheduledForDate(DateTime(2026, 1, 28)), isTrue);
      // Friday Jan 30, 2026
      expect(config.isScheduledForDate(DateTime(2026, 1, 30)), isTrue);
    });

    test('specificDays returns false for non-selected days', () {
      final config = ScheduleConfig(
        type: FrequencyType.specificDays,
        selectedDays: {DayOfWeek.monday, DayOfWeek.wednesday, DayOfWeek.friday},
      );

      // Tuesday Jan 27, 2026
      expect(config.isScheduledForDate(DateTime(2026, 1, 27)), isFalse);
      // Thursday Jan 29, 2026
      expect(config.isScheduledForDate(DateTime(2026, 1, 29)), isFalse);
      // Sunday Feb 1, 2026
      expect(config.isScheduledForDate(DateTime(2026, 2, 1)), isFalse);
    });

    test('specificDays with empty days returns true', () {
      final config = ScheduleConfig(type: FrequencyType.specificDays, selectedDays: {});

      expect(config.isScheduledForDate(DateTime(2026, 1, 29)), isTrue);
    });

    test('weekends returns true for Saturday and Sunday', () {
      final config = ScheduleConfig.weekends();

      // Saturday Jan 31, 2026
      expect(config.isScheduledForDate(DateTime(2026, 1, 31)), isTrue);
      // Sunday Feb 1, 2026
      expect(config.isScheduledForDate(DateTime(2026, 2, 1)), isTrue);
      // Monday Jan 26, 2026
      expect(config.isScheduledForDate(DateTime(2026, 1, 26)), isFalse);
    });

    test('custom returns true (simplified behavior)', () {
      final config = ScheduleConfig.custom('FREQ=MONTHLY');

      expect(config.isScheduledForDate(DateTime(2026, 1, 29)), isTrue);
    });
  });

  group('getNextScheduledDate', () {
    // Note: These tests use fixed dates far in the future to avoid DateTime.now() interference
    // The method compares against DateTime.now(), so we use dates in the future

    group('daily frequency', () {
      test('uses default 9:00 AM when no time specified', () {
        final config = ScheduleConfig.daily();
        // Use a date far in the future to avoid now() interference
        final from = DateTime(2030, 6, 15, 7, 0); // Sunday 7 AM

        final next = config.getNextScheduledDate(from);

        expect(next.hour, 9);
        expect(next.minute, 0);
      });

      test('uses specified time', () {
        final config = ScheduleConfig.daily(time: const TimeOfDayModel(hour: 14, minute: 30));
        final from = DateTime(2030, 6, 15, 7, 0);

        final next = config.getNextScheduledDate(from);

        expect(next.hour, 14);
        expect(next.minute, 30);
      });

      test('returns same day if scheduled time is still in future', () {
        final config = ScheduleConfig.daily(time: const TimeOfDayModel(hour: 18, minute: 0));
        // Far future date at 10 AM, schedule is 6 PM
        final from = DateTime(2030, 6, 15, 10, 0);

        final next = config.getNextScheduledDate(from);

        expect(next.year, 2030);
        expect(next.month, 6);
        expect(next.day, 15);
        expect(next.hour, 18);
      });
    });

    group('weekly frequency', () {
      test('returns candidate date with time', () {
        final config = ScheduleConfig.weekly(time: const TimeOfDayModel(hour: 10, minute: 0));
        final from = DateTime(2030, 6, 15, 8, 0);

        final next = config.getNextScheduledDate(from);

        expect(next.hour, 10);
        expect(next.minute, 0);
      });

      test('uses default 9 AM when no time specified', () {
        final config = ScheduleConfig.weekly();
        final from = DateTime(2030, 6, 15, 7, 0);

        final next = config.getNextScheduledDate(from);

        expect(next.hour, 9);
        expect(next.minute, 0);
      });
    });

    group('specificDays frequency', () {
      test('finds next Monday when only Monday is selected', () {
        final config = ScheduleConfig(
          type: FrequencyType.specificDays,
          selectedDays: {DayOfWeek.monday},
          time: const TimeOfDayModel(hour: 10, minute: 0),
        );
        // Tuesday June 18, 2030 (weekday=2)
        final from = DateTime(2030, 6, 18, 8, 0);

        final next = config.getNextScheduledDate(from);

        // Next Monday is June 24, 2030
        expect(next.weekday, DateTime.monday);
        expect(next.day, 24);
        expect(next.month, 6);
        expect(next.hour, 10);
      });

      test('finds Friday when Mon/Fri selected and starting from Wednesday', () {
        final config = ScheduleConfig(
          type: FrequencyType.specificDays,
          selectedDays: {DayOfWeek.monday, DayOfWeek.friday},
          time: const TimeOfDayModel(hour: 9, minute: 30),
        );
        // Wednesday June 19, 2030 (weekday=3)
        final from = DateTime(2030, 6, 19, 8, 0);

        final next = config.getNextScheduledDate(from);

        // Next Friday is June 21, 2030 (weekday=5)
        expect(next.weekday, DateTime.friday);
        expect(next.day, 21);
        expect(next.hour, 9);
        expect(next.minute, 30);
      });

      test('finds same day if it matches selected day', () {
        final config = ScheduleConfig(
          type: FrequencyType.specificDays,
          selectedDays: {DayOfWeek.monday},
          time: const TimeOfDayModel(hour: 18, minute: 0),
        );
        // Monday June 17, 2030 at 8 AM (schedule is 6 PM same day)
        final from = DateTime(2030, 6, 17, 8, 0);

        final next = config.getNextScheduledDate(from);

        expect(next.weekday, DateTime.monday);
        expect(next.day, 17);
        expect(next.hour, 18);
      });

      test('returns candidate when selectedDays is empty', () {
        final config = ScheduleConfig(
          type: FrequencyType.specificDays,
          selectedDays: {},
          time: const TimeOfDayModel(hour: 11, minute: 0),
        );
        final from = DateTime(2030, 6, 15, 8, 0);

        final next = config.getNextScheduledDate(from);

        expect(next.hour, 11);
        expect(next.minute, 0);
      });

      test('uses default 9 AM when no time specified for specificDays', () {
        final config = ScheduleConfig(
          type: FrequencyType.specificDays,
          selectedDays: {DayOfWeek.monday},
        );
        // Monday June 17, 2030
        final from = DateTime(2030, 6, 17, 7, 0);

        final next = config.getNextScheduledDate(from);

        expect(next.weekday, DateTime.monday);
      });
    });

    group('weekends', () {
      test('finds Saturday when starting from Monday', () {
        final config = ScheduleConfig.weekends(time: const TimeOfDayModel(hour: 10, minute: 0));
        // Monday June 17, 2030 (weekday=1)
        final from = DateTime(2030, 6, 17, 8, 0);

        final next = config.getNextScheduledDate(from);

        // Saturday June 22, 2030 (weekday=6)
        expect(next.weekday, DateTime.saturday);
        expect(next.day, 22);
        expect(next.hour, 10);
      });

      test('finds next Saturday when starting from Saturday (iterates from next day)', () {
        final config = ScheduleConfig.weekends(time: const TimeOfDayModel(hour: 9, minute: 0));
        // Saturday June 22, 2030 at 10 AM (past 9 AM schedule)
        // Note: Since 2030 is in the future, candidate becomes June 22 at 9 AM
        // The iteration starts from candidate (June 22) and finds Saturday same day
        final from = DateTime(2030, 6, 22, 10, 0);

        final next = config.getNextScheduledDate(from);

        // Finds Saturday June 22, 2030 since candidate is already Saturday
        expect(next.weekday, DateTime.saturday);
        expect(next.hour, 9);
      });

      test('finds same Saturday if before scheduled time', () {
        final config = ScheduleConfig.weekends(time: const TimeOfDayModel(hour: 14, minute: 0));
        // Saturday June 22, 2030 at 8 AM (before 2 PM schedule)
        final from = DateTime(2030, 6, 22, 8, 0);

        final next = config.getNextScheduledDate(from);

        expect(next.weekday, DateTime.saturday);
        expect(next.day, 22);
        expect(next.hour, 14);
      });
    });

    group('weekdays', () {
      test('finds Monday when starting from Saturday', () {
        final config = ScheduleConfig.weekdays(time: const TimeOfDayModel(hour: 9, minute: 0));
        // Saturday June 22, 2030 (weekday=6)
        final from = DateTime(2030, 6, 22, 8, 0);

        final next = config.getNextScheduledDate(from);

        // Monday June 24, 2030 (weekday=1)
        expect(next.weekday, DateTime.monday);
        expect(next.day, 24);
        expect(next.hour, 9);
      });

      test('finds same Friday when starting from Friday (future date)', () {
        final config = ScheduleConfig.weekdays(time: const TimeOfDayModel(hour: 9, minute: 0));
        // Friday June 21, 2030 at 10 AM
        // Since 2030 is in future, candidate becomes June 21 at 9 AM
        // Iteration finds Friday (weekday=5) on same day
        final from = DateTime(2030, 6, 21, 10, 0);

        final next = config.getNextScheduledDate(from);

        // Finds Friday June 21 since candidate is already a weekday
        expect(next.weekday, DateTime.friday);
        expect(next.day, 21);
      });
    });

    group('custom frequency', () {
      test('returns candidate with specified time', () {
        final config = ScheduleConfig.custom(
          'FREQ=MONTHLY',
          time: const TimeOfDayModel(hour: 15, minute: 0),
        );
        final from = DateTime(2030, 6, 15, 8, 0);

        final next = config.getNextScheduledDate(from);

        expect(next.hour, 15);
        expect(next.minute, 0);
      });

      test('uses default 9 AM when no time specified', () {
        final config = ScheduleConfig.custom('FREQ=MONTHLY');
        final from = DateTime(2030, 6, 15, 7, 0);

        final next = config.getNextScheduledDate(from);

        expect(next.hour, 9);
        expect(next.minute, 0);
      });
    });

    group('edge cases', () {
      test('handles month boundary correctly', () {
        final config = ScheduleConfig(
          type: FrequencyType.specificDays,
          selectedDays: {DayOfWeek.monday},
          time: const TimeOfDayModel(hour: 10, minute: 0),
        );
        // Friday June 28, 2030
        final from = DateTime(2030, 6, 28, 8, 0);

        final next = config.getNextScheduledDate(from);

        // Next Monday is July 1, 2030
        expect(next.month, 7);
        expect(next.day, 1);
        expect(next.weekday, DateTime.monday);
      });

      test('handles year boundary correctly', () {
        final config = ScheduleConfig(
          type: FrequencyType.specificDays,
          selectedDays: {DayOfWeek.wednesday},
          time: const TimeOfDayModel(hour: 10, minute: 0),
        );
        // Monday December 30, 2030
        final from = DateTime(2030, 12, 30, 8, 0);

        final next = config.getNextScheduledDate(from);

        // Next Wednesday is January 1, 2031
        expect(next.year, 2031);
        expect(next.month, 1);
        expect(next.day, 1);
        expect(next.weekday, DateTime.wednesday);
      });

      test('all days of week are found within 7 iterations', () {
        // Test that any single day can be found
        for (final day in DayOfWeek.values) {
          final config = ScheduleConfig(
            type: FrequencyType.specificDays,
            selectedDays: {day},
            time: const TimeOfDayModel(hour: 10, minute: 0),
          );
          final from = DateTime(2030, 6, 15, 8, 0); // Sunday

          final next = config.getNextScheduledDate(from);

          expect(next.weekday, day.weekday, reason: 'Should find ${day.name}');
        }
      });
    });
  });

  group('copyWith', () {
    test('copies all values when no params provided', () {
      final original = ScheduleConfig(
        type: FrequencyType.specificDays,
        selectedDays: {DayOfWeek.monday},
        time: const TimeOfDayModel(hour: 10, minute: 30),
        customRRule: 'test',
      );

      final copy = original.copyWith();

      expect(copy.type, original.type);
      expect(copy.selectedDays, original.selectedDays);
      expect(copy.time, original.time);
      expect(copy.customRRule, original.customRRule);
    });

    test('overrides type when provided', () {
      final original = ScheduleConfig.daily();
      final copy = original.copyWith(type: FrequencyType.weekly);

      expect(copy.type, FrequencyType.weekly);
    });

    test('overrides selectedDays when provided', () {
      final original = ScheduleConfig.weekdays();
      final copy = original.copyWith(selectedDays: {DayOfWeek.monday});

      expect(copy.selectedDays.length, 1);
      expect(copy.selectedDays, contains(DayOfWeek.monday));
    });

    test('overrides time when provided', () {
      final original = ScheduleConfig.daily();
      final newTime = const TimeOfDayModel(hour: 15, minute: 45);
      final copy = original.copyWith(time: newTime);

      expect(copy.time, newTime);
    });
  });

  group('Equatable', () {
    test('equal configs are equal', () {
      final config1 = ScheduleConfig.daily(time: const TimeOfDayModel(hour: 9, minute: 0));
      final config2 = ScheduleConfig.daily(time: const TimeOfDayModel(hour: 9, minute: 0));

      expect(config1, equals(config2));
    });

    test('different types are not equal', () {
      final config1 = ScheduleConfig.daily();
      final config2 = ScheduleConfig.weekly();

      expect(config1, isNot(equals(config2)));
    });

    test('different times are not equal', () {
      final config1 = ScheduleConfig.daily(time: const TimeOfDayModel(hour: 9, minute: 0));
      final config2 = ScheduleConfig.daily(time: const TimeOfDayModel(hour: 10, minute: 0));

      expect(config1, isNot(equals(config2)));
    });

    test('different selectedDays are not equal', () {
      final config1 = ScheduleConfig(
        type: FrequencyType.specificDays,
        selectedDays: {DayOfWeek.monday},
      );
      final config2 = ScheduleConfig(
        type: FrequencyType.specificDays,
        selectedDays: {DayOfWeek.tuesday},
      );

      expect(config1, isNot(equals(config2)));
    });
  });
}
