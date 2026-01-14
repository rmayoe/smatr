// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'section_local_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SectionLocalEntityAdapter extends TypeAdapter<SectionLocalEntity> {
  @override
  final int typeId = 12;

  @override
  SectionLocalEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SectionLocalEntity(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      content: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, SectionLocalEntity obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.content);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SectionLocalEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
