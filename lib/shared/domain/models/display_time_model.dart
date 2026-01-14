import 'package:equatable/equatable.dart';

class DisplayTimeModel with EquatableMixin {
  final DateTime startDateTime;
  final String? recurrenceRule;
  final DateTime? endDate;

  const DisplayTimeModel({
    required this.startDateTime,
    this.recurrenceRule,
    this.endDate,
  });

  DisplayTimeModel copyWith({
    DateTime? startDateTime,
    String? recurrenceRule,
    DateTime? endDate,
  }) {
    return DisplayTimeModel(
      startDateTime: startDateTime ?? this.startDateTime,
      recurrenceRule: recurrenceRule ?? this.recurrenceRule,
      endDate: endDate ?? this.endDate,
    );
  }

  @override
  List<Object?> get props => [startDateTime, recurrenceRule, endDate];
}
