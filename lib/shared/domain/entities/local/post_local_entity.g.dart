// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_local_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PostLocalEntityAdapter extends TypeAdapter<PostLocalEntity> {
  @override
  final int typeId = 31;

  @override
  PostLocalEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PostLocalEntity(
      id: fields[0] as String,
      title: fields[1] as String,
      contents: (fields[2] as List).cast<PostContentLocalEntity>(),
      date: fields[3] as DateTime,
      agentId: fields[4] as String,
      agentTitle: fields[5] as String,
      agentName: fields[8] == null ? 'Untitled' : fields[8] as String,
      viewed: fields[6] as bool,
      impressions: fields[7] as int,
      score: fields[9] == null ? 0.5 : fields[9] as double,
      imagePath: fields[10] as String?,
      searchResultUrl: fields[11] as String?,
      searchResultTitle: fields[12] as String?,
      likeCount: fields[13] as int?,
      isLikedByUser: fields[14] as bool?,
      commentCount: fields[15] as int?,
      isBookmarkedByUser: fields[16] as bool?,
      discoverMoreQuestions: (fields[17] as List?)?.cast<String>(),
      question: fields[18] as String?,
      questionId: fields[19] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PostLocalEntity obj) {
    writer
      ..writeByte(20)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.contents)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.agentId)
      ..writeByte(5)
      ..write(obj.agentTitle)
      ..writeByte(6)
      ..write(obj.viewed)
      ..writeByte(7)
      ..write(obj.impressions)
      ..writeByte(8)
      ..write(obj.agentName)
      ..writeByte(9)
      ..write(obj.score)
      ..writeByte(10)
      ..write(obj.imagePath)
      ..writeByte(11)
      ..write(obj.searchResultUrl)
      ..writeByte(12)
      ..write(obj.searchResultTitle)
      ..writeByte(13)
      ..write(obj.likeCount)
      ..writeByte(14)
      ..write(obj.isLikedByUser)
      ..writeByte(15)
      ..write(obj.commentCount)
      ..writeByte(16)
      ..write(obj.isBookmarkedByUser)
      ..writeByte(17)
      ..write(obj.discoverMoreQuestions)
      ..writeByte(18)
      ..write(obj.question)
      ..writeByte(19)
      ..write(obj.questionId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostLocalEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
