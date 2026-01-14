// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'section_roadmap_local_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SectionRoadmapLocalEntityAdapter
    extends TypeAdapter<SectionRoadmapLocalEntity> {
  @override
  final int typeId = 24;

  @override
  SectionRoadmapLocalEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SectionRoadmapLocalEntity(
      id: fields[0] as String,
      title: fields[1] as String,
      desc: fields[2] as String,
      roadmaps: (fields[3] as List).cast<RoadmapLocalEntity>(),
    );
  }

  @override
  void write(BinaryWriter writer, SectionRoadmapLocalEntity obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.desc)
      ..writeByte(3)
      ..write(obj.roadmaps);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SectionRoadmapLocalEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
