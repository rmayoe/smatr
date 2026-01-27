// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'learn_plan_local_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LearnPlanLocalEntityAdapter extends TypeAdapter<LearnPlanLocalEntity> {
  @override
  final int typeId = 20;

  @override
  LearnPlanLocalEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LearnPlanLocalEntity(
      id: fields[0] as String,
      title: fields[1] as String,
      chats: (fields[2] as List).cast<ChatHistoryLocalEntity>(),
      summary: fields[3] as AISummaryLocalEntity,
      displayTime: fields[4] as DisplayTimeLocalEntity,
      viewSummary: fields[5] as String,
      roadmap: (fields[6] as List).cast<SectionRoadmapLocalEntity>(),
      streakCount: fields[7] as int,
      completedRoadmapIds:
          fields[8] == null ? [] : (fields[8] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, LearnPlanLocalEntity obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.chats)
      ..writeByte(3)
      ..write(obj.summary)
      ..writeByte(4)
      ..write(obj.displayTime)
      ..writeByte(5)
      ..write(obj.viewSummary)
      ..writeByte(6)
      ..write(obj.roadmap)
      ..writeByte(7)
      ..write(obj.streakCount)
      ..writeByte(8)
      ..write(obj.completedRoadmapIds);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LearnPlanLocalEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
