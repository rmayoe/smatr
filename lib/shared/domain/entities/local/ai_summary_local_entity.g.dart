// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_summary_local_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AISummaryLocalEntityAdapter extends TypeAdapter<AISummaryLocalEntity> {
  @override
  final int typeId = 22;

  @override
  AISummaryLocalEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AISummaryLocalEntity(
      summary: fields[0] as String,
      important: fields[1] as String,
    );
  }

  @override
  void write(BinaryWriter writer, AISummaryLocalEntity obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.summary)
      ..writeByte(1)
      ..write(obj.important);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AISummaryLocalEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
