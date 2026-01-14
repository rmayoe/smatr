import 'package:equatable/equatable.dart';
import 'package:practae/shared/domain/enums/chat_type.dart';

class ChatHistoryModel with EquatableMixin {
  final String id;
  final ChatType chatType;
  final String message;

  const ChatHistoryModel({
    required this.id,
    required this.chatType,
    required this.message,
  });

  ChatHistoryModel copyWith({
    String? id,
    ChatType? chatType,
    String? message,
  }) {
    return ChatHistoryModel(
      id: id ?? this.id,
      chatType: chatType ?? this.chatType,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [id, chatType, message];
}
