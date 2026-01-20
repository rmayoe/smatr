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
      title: fields[1] as String,
      toLearn: fields[2] as String,
      content: fields[3] as ContentLocalEntity,
      durationMinutes: fields[4] as int,
      date: fields[5] as DateTime,
      progressIndex: fields[6] as int,
      learnPlanId: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PractaeLocalEntity obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.toLearn)
      ..writeByte(3)
      ..write(obj.content)
      ..writeByte(4)
      ..write(obj.durationMinutes)
      ..writeByte(5)
      ..write(obj.date)
      ..writeByte(6)
      ..write(obj.progressIndex)
      ..writeByte(7)
      ..write(obj.learnPlanId);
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
