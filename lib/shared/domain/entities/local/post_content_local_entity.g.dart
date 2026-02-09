// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_content_local_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PostContentLocalEntityAdapter
    extends TypeAdapter<PostContentLocalEntity> {
  @override
  final int typeId = 30;

  @override
  PostContentLocalEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PostContentLocalEntity(
      text: fields[0] as String,
      index: fields[1] as int,
    );
  }

  @override
  void write(BinaryWriter writer, PostContentLocalEntity obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.text)
      ..writeByte(1)
      ..write(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostContentLocalEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
