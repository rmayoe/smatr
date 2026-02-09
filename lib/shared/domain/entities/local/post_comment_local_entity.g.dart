// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_comment_local_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PostCommentLocalEntityAdapter
    extends TypeAdapter<PostCommentLocalEntity> {
  @override
  final int typeId = 32;

  @override
  PostCommentLocalEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PostCommentLocalEntity(
      id: fields[0] as String,
      postId: fields[1] as String,
      userId: fields[2] as String,
      userName: fields[3] as String,
      text: fields[4] as String,
      createdAt: fields[5] as DateTime,
      isAiResponse: fields[6] as bool?,
      agentProfileImagePath: fields[7] as String?,
      agentProfileImageUrl: fields[8] as String?,
      linkedUserCommentId: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PostCommentLocalEntity obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.postId)
      ..writeByte(2)
      ..write(obj.userId)
      ..writeByte(3)
      ..write(obj.userName)
      ..writeByte(4)
      ..write(obj.text)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.isAiResponse)
      ..writeByte(7)
      ..write(obj.agentProfileImagePath)
      ..writeByte(8)
      ..write(obj.agentProfileImageUrl)
      ..writeByte(9)
      ..write(obj.linkedUserCommentId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostCommentLocalEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
