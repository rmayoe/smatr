import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/di.dart';
import 'package:practae/features/plan/services/draft_plan_service.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/domain/enums/frequency_type.dart';
import 'package:practae/shared/domain/models/display_time_model.dart';
import 'package:practae/shared/domain/models/schedule_config.dart';
import 'package:practae/shared/domain/models/time_of_day_model.dart';

/// Updates the learning plan schedule with frequency, days, and time.
/// This is a DATA function - returns data to AI (isClientSide: false).
class UpdateScheduleFunction extends BaseFunctionCall {
  UpdateScheduleFunction() : super('update_schedule', isClientSide: false);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Update the learning plan schedule with frequency, specific days, and time of day',
      parameters: {
        'frequency': Schema.enumString(
          description: 'How often the user wants to learn',
          enumValues: ['daily', 'weekly', 'specific_days', 'custom'],
        ),
        'days': Schema.array(
          description:
              'Days of the week (only for weekly/specific_days): monday, tuesday, wednesday, thursday, friday, saturday, sunday',
          items: Schema.string(),
          nullable: true,
        ),
        'hour': Schema.integer(
          description: 'Hour of day (0-23) when user wants to learn',
          nullable: true,
        ),
        'minute': Schema.integer(
          description: 'Minute of hour (0-59) when user wants to learn',
          nullable: true,
        ),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    final draftService = gi<DraftPlanService>();
    final draft = draftService.draft;

    if (draft == null) {
      return {'success': false, 'error': 'No draft plan found'};
    }

    final frequencyStr = args['frequency'] as String;
    final daysRaw = args['days'] as List<dynamic>?;
    final hour = args['hour'] as int?;
    final minute = args['minute'] as int?;

    // Parse frequency
    final frequency = _parseFrequency(frequencyStr);

    // Parse days
    final days = <DayOfWeek>{};
    if (daysRaw != null) {
      for (final day in daysRaw) {
        final dayOfWeek = DayOfWeek.fromName(day.toString().toLowerCase());
        if (dayOfWeek != null) {
          days.add(dayOfWeek);
        }
      }
    }

    // Parse time
    TimeOfDayModel? time;
    if (hour != null) {
      time = TimeOfDayModel(hour: hour, minute: minute ?? 0);
    }

    // Build schedule config
    final schedule = ScheduleConfig(type: frequency, selectedDays: days, time: time);

    final updatedDraft = draft.copyWith(
      displayTime: DisplayTimeModel(startDateTime: DateTime.now(), schedule: schedule),
      viewSummary: schedule.toDisplayText(),
    );

    draftService.updateDraft(updatedDraft);

    return {'success': true, 'schedule': schedule.toDisplayText(), 'rrule': schedule.toRRule()};
  }

  FrequencyType _parseFrequency(String frequency) {
    switch (frequency.toLowerCase()) {
      case 'daily':
        return FrequencyType.daily;
      case 'weekly':
        return FrequencyType.weekly;
      case 'specific_days':
        return FrequencyType.specificDays;
      case 'custom':
        return FrequencyType.custom;
      default:
        return FrequencyType.daily;
    }
  }
}
