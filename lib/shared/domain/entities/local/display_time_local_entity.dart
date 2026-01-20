import 'package:hive/hive.dart';
import 'package:practae/shared/domain/models/display_time_model.dart';
import 'package:practae/shared/domain/models/schedule_config.dart';

part 'display_time_local_entity.g.dart';

@HiveType(typeId: 23)
class DisplayTimeLocalEntity {
  @HiveField(0)
  final DateTime startDateTime;

  @HiveField(1)
  final String? recurrenceRule;

  @HiveField(2)
  final DateTime? endDate;

  DisplayTimeLocalEntity({required this.startDateTime, this.recurrenceRule, this.endDate});

  factory DisplayTimeLocalEntity.fromModel(DisplayTimeModel model) {
    return DisplayTimeLocalEntity(
      startDateTime: model.startDateTime,
      recurrenceRule: model.recurrenceRule,
      endDate: model.endDate,
    );
  }

  DisplayTimeModel toModel() {
    return DisplayTimeModel(
      startDateTime: startDateTime,
      schedule: recurrenceRule != null
          ? ScheduleConfig.fromRRule(recurrenceRule!)
          : const ScheduleConfig(),
      endDate: endDate,
    );
  }
}
