import 'package:equatable/equatable.dart';
import 'package:practae/shared/domain/models/schedule_config.dart';

class DisplayTimeModel with EquatableMixin {
  final DateTime startDateTime;
  final ScheduleConfig schedule;
  final DateTime? endDate;

  const DisplayTimeModel({
    required this.startDateTime,
    this.schedule = const ScheduleConfig(),
    this.endDate,
  });

  /// Convenience getter for RRule string (backward compatibility)
  String get recurrenceRule => schedule.toRRule();

  /// Convenience getter for display text
  String get viewSummary => schedule.toDisplayText();

  DisplayTimeModel copyWith({
    DateTime? startDateTime,
    ScheduleConfig? schedule,
    DateTime? endDate,
  }) {
    return DisplayTimeModel(
      startDateTime: startDateTime ?? this.startDateTime,
      schedule: schedule ?? this.schedule,
      endDate: endDate ?? this.endDate,
    );
  }

  @override
  List<Object?> get props => [startDateTime, schedule, endDate];
}
