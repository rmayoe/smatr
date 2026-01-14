import 'package:hive/hive.dart';
import 'package:practae/shared/domain/enums/chat_type.dart';
import 'package:practae/shared/domain/models/chat_history_model.dart';

part 'chat_history_local_entity.g.dart';

@HiveType(typeId: 21)
class ChatHistoryLocalEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int chatTypeIndex;

  @HiveField(2)
  final String message;

  ChatHistoryLocalEntity({
    required this.id,
    required this.chatTypeIndex,
    required this.message,
  });

  factory ChatHistoryLocalEntity.fromModel(ChatHistoryModel model) {
    return ChatHistoryLocalEntity(
      id: model.id,
      chatTypeIndex: model.chatType.index,
      message: model.message,
    );
  }

  ChatHistoryModel toModel() {
    return ChatHistoryModel(
      id: id,
      chatType: ChatType.values[chatTypeIndex],
      message: message,
    );
  }
}
