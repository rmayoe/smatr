// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_local_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ContentLocalEntityAdapter extends TypeAdapter<ContentLocalEntity> {
  @override
  final int typeId = 11;

  @override
  ContentLocalEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ContentLocalEntity(
      id: fields[0] as String,
      viewTypeIndex: fields[1] as int,
      sections: (fields[2] as List).cast<SectionLocalEntity>(),
    );
  }

  @override
  void write(BinaryWriter writer, ContentLocalEntity obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.viewTypeIndex)
      ..writeByte(2)
      ..write(obj.sections);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContentLocalEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
