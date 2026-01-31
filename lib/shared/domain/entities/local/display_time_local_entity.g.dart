// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'display_time_local_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DisplayTimeLocalEntityAdapter
    extends TypeAdapter<DisplayTimeLocalEntity> {
  @override
  final int typeId = 23;

  @override
  DisplayTimeLocalEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DisplayTimeLocalEntity(
      startDateTime: fields[0] as DateTime,
      schedule: fields[5] as ScheduleConfigLocalEntity,
      endDate: fields[2] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, DisplayTimeLocalEntity obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.startDateTime)
      ..writeByte(5)
      ..write(obj.schedule)
      ..writeByte(2)
      ..write(obj.endDate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DisplayTimeLocalEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
