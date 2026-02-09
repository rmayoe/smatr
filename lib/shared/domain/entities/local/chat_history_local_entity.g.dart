// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_history_local_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ChatHistoryLocalEntityAdapter
    extends TypeAdapter<ChatHistoryLocalEntity> {
  @override
  final int typeId = 27;

  @override
  ChatHistoryLocalEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ChatHistoryLocalEntity(
      id: fields[0] as String,
      chatTypeIndex: fields[1] as int,
      message: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ChatHistoryLocalEntity obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.chatTypeIndex)
      ..writeByte(2)
      ..write(obj.message);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatHistoryLocalEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
