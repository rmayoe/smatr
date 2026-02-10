// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'suggested_topic_local_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SuggestedTopicLocalEntityAdapter
    extends TypeAdapter<SuggestedTopicLocalEntity> {
  @override
  final int typeId = 34;

  @override
  SuggestedTopicLocalEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SuggestedTopicLocalEntity(
      id: fields[0] as String,
      topic: fields[1] as String,
      questions: (fields[2] as List).cast<SuggestedQuestionLocalEntity>(),
    );
  }

  @override
  void write(BinaryWriter writer, SuggestedTopicLocalEntity obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.topic)
      ..writeByte(2)
      ..write(obj.questions);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SuggestedTopicLocalEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
