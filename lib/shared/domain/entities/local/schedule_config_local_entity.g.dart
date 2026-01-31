// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_config_local_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ScheduleConfigLocalEntityAdapter
    extends TypeAdapter<ScheduleConfigLocalEntity> {
  @override
  final int typeId = 26;

  @override
  ScheduleConfigLocalEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ScheduleConfigLocalEntity(
      typeIndex: fields[0] as int,
      selectedDayIndices: (fields[1] as List).cast<int>(),
      timeHour: fields[2] as int?,
      timeMinute: fields[3] as int?,
      customRRule: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ScheduleConfigLocalEntity obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.typeIndex)
      ..writeByte(1)
      ..write(obj.selectedDayIndices)
      ..writeByte(2)
      ..write(obj.timeHour)
      ..writeByte(3)
      ..write(obj.timeMinute)
      ..writeByte(4)
      ..write(obj.customRRule);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScheduleConfigLocalEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
