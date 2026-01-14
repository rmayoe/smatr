// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'roadmap_local_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RoadmapLocalEntityAdapter extends TypeAdapter<RoadmapLocalEntity> {
  @override
  final int typeId = 25;

  @override
  RoadmapLocalEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RoadmapLocalEntity(
      id: fields[0] as String,
      title: fields[1] as String,
      desc: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, RoadmapLocalEntity obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.desc);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoadmapLocalEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
