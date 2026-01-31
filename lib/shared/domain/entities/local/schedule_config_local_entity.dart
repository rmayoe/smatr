import 'package:hive/hive.dart';
import 'package:practae/shared/domain/enums/frequency_type.dart';
import 'package:practae/shared/domain/models/schedule_config.dart';
import 'package:practae/shared/domain/models/time_of_day_model.dart';

part 'schedule_config_local_entity.g.dart';

@HiveType(typeId: 26)
class ScheduleConfigLocalEntity {
  @HiveField(0)
  final int typeIndex;

  @HiveField(1)
  final List<int> selectedDayIndices;

  @HiveField(2)
  final int? timeHour;

  @HiveField(3)
  final int? timeMinute;

  @HiveField(4)
  final String? customRRule;

  ScheduleConfigLocalEntity({
    required this.typeIndex,
    this.selectedDayIndices = const [],
    this.timeHour,
    this.timeMinute,
    this.customRRule,
  });

  factory ScheduleConfigLocalEntity.fromModel(ScheduleConfig model) {
    return ScheduleConfigLocalEntity(
      typeIndex: model.type.index,
      selectedDayIndices: model.selectedDays.map((d) => d.index).toList(),
      timeHour: model.time?.hour,
      timeMinute: model.time?.minute,
      customRRule: model.customRRule,
    );
  }

  ScheduleConfig toModel() {
    return ScheduleConfig(
      type: FrequencyType.values[typeIndex],
      selectedDays: selectedDayIndices.map((i) => DayOfWeek.values[i]).toSet(),
      time: timeHour != null
          ? TimeOfDayModel(hour: timeHour!, minute: timeMinute ?? 0)
          : null,
      customRRule: customRRule,
    );
  }
}
