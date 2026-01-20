import 'package:equatable/equatable.dart';

class ChatMessageModel with EquatableMixin {
  final String id;
  final String text;
  final bool isUser;
  final List<String>? options;
  final bool showPreview;

  const ChatMessageModel({
    required this.id,
    required this.text,
    required this.isUser,
    this.options,
    this.showPreview = false,
  });

  ChatMessageModel copyWith({
    String? id,
    String? text,
    bool? isUser,
    List<String>? options,
    bool? showPreview,
  }) {
    return ChatMessageModel(
      id: id ?? this.id,
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      options: options ?? this.options,
      showPreview: showPreview ?? this.showPreview,
    );
  }

  @override
  List<Object?> get props => [id, text, isUser, options, showPreview];
}
