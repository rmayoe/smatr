import 'package:hive/hive.dart';
import 'package:practae/shared/domain/entities/local/schedule_config_local_entity.dart';
import 'package:practae/shared/domain/models/display_time_model.dart';
import 'package:practae/shared/domain/models/schedule_config.dart';

part 'display_time_local_entity.g.dart';

@HiveType(typeId: 23)
class DisplayTimeLocalEntity {
  @HiveField(0)
  final DateTime startDateTime;

  @HiveField(5)
  final ScheduleConfigLocalEntity schedule;

  @HiveField(2)
  final DateTime? endDate;

  DisplayTimeLocalEntity({required this.startDateTime, required this.schedule, this.endDate});

  factory DisplayTimeLocalEntity.fromModel(DisplayTimeModel model) {
    return DisplayTimeLocalEntity(
      startDateTime: model.startDateTime,
      schedule: ScheduleConfigLocalEntity.fromModel(model.schedule),
      endDate: model.endDate,
    );
  }

  DisplayTimeModel toModel() {
    return DisplayTimeModel(
      startDateTime: startDateTime,
      schedule: schedule.toModel(),
      endDate: endDate,
    );
  }
}
