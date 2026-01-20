import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Model for time of day with display formatting
class TimeOfDayModel with EquatableMixin {
  /// Hour in 24-hour format (0-23)
  final int hour;

  /// Minute (0-59)
  final int minute;

  const TimeOfDayModel({required this.hour, this.minute = 0});

  /// Create from Flutter's TimeOfDay
  factory TimeOfDayModel.fromTimeOfDay(TimeOfDay time) {
    return TimeOfDayModel(hour: time.hour, minute: time.minute);
  }

  /// Convert to Flutter's TimeOfDay
  TimeOfDay toTimeOfDay() => TimeOfDay(hour: hour, minute: minute);

  /// Morning preset (9:00 AM)
  factory TimeOfDayModel.morning() => const TimeOfDayModel(hour: 9);

  /// Afternoon preset (2:00 PM)
  factory TimeOfDayModel.afternoon() => const TimeOfDayModel(hour: 14);

  /// Evening preset (6:00 PM)
  factory TimeOfDayModel.evening() => const TimeOfDayModel(hour: 18);

  /// Night preset (9:00 PM)
  factory TimeOfDayModel.night() => const TimeOfDayModel(hour: 21);

  /// Format as display text (e.g., "5:00 PM")
  String toDisplayText() {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final displayMinute = minute.toString().padLeft(2, '0');
    return '$displayHour:$displayMinute $period';
  }

  /// Create a copy with modified values
  TimeOfDayModel copyWith({int? hour, int? minute}) {
    return TimeOfDayModel(hour: hour ?? this.hour, minute: minute ?? this.minute);
  }

  @override
  List<Object?> get props => [hour, minute];
}
