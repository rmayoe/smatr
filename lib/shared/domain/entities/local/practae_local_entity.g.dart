// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'practae_local_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PractaeLocalEntityAdapter extends TypeAdapter<PractaeLocalEntity> {
  @override
  final int typeId = 10;

  @override
  PractaeLocalEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PractaeLocalEntity(
      id: fields[0] as String,
      planTitle: fields[1] as String,
      title: fields[2] as String,
      toLearn: fields[3] as String,
      content: fields[4] as ContentLocalEntity,
      durationMinutes: fields[5] as int,
      date: fields[6] as DateTime,
      progressIndex: fields[7] as int,
      learnPlanId: fields[8] as String?,
      roadmapId: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PractaeLocalEntity obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.planTitle)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.toLearn)
      ..writeByte(4)
      ..write(obj.content)
      ..writeByte(5)
      ..write(obj.durationMinutes)
      ..writeByte(6)
      ..write(obj.date)
      ..writeByte(7)
      ..write(obj.progressIndex)
      ..writeByte(8)
      ..write(obj.learnPlanId)
      ..writeByte(9)
      ..write(obj.roadmapId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PractaeLocalEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
