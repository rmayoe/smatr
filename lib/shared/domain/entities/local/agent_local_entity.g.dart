// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agent_local_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AgentLocalEntityAdapter extends TypeAdapter<AgentLocalEntity> {
  @override
  final int typeId = 21;

  @override
  AgentLocalEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AgentLocalEntity(
      id: fields[0] as String,
      title: fields[1] as String,
      agentName: fields[6] == null ? 'Untitled' : fields[6] as String,
      summary: fields[2] as AISummaryLocalEntity,
      preferredContent: (fields[3] as List).cast<String>(),
      personalization: (fields[4] as List?)?.cast<PersonalizeDataLocalEntity>(),
      isRetired: fields[5] as bool,
      profileImagePath: fields[7] as String?,
      profileImageUrl: fields[8] as String?,
      suggestedTopics: (fields[9] as List?)?.cast<SuggestedTopicLocalEntity>(),
      currentQuestion: fields[10] as SuggestedQuestionLocalEntity?,
      answeredQuestions: (fields[11] as List?)?.cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, AgentLocalEntity obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.summary)
      ..writeByte(3)
      ..write(obj.preferredContent)
      ..writeByte(4)
      ..write(obj.personalization)
      ..writeByte(5)
      ..write(obj.isRetired)
      ..writeByte(6)
      ..write(obj.agentName)
      ..writeByte(7)
      ..write(obj.profileImagePath)
      ..writeByte(8)
      ..write(obj.profileImageUrl)
      ..writeByte(9)
      ..write(obj.suggestedTopics)
      ..writeByte(10)
      ..write(obj.currentQuestion)
      ..writeByte(11)
      ..write(obj.answeredQuestions);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AgentLocalEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
