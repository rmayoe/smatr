import 'package:equatable/equatable.dart';

class ChatMessageModel with EquatableMixin {
  final String id;
  final String text;
  final bool isUser;
  final List<String>? options;
  final bool showPreview;
  final bool showPersonalizeCard;
  final bool showRoadmapPreview;
  final List<Map<String, dynamic>>? personalizeQuestions;

  const ChatMessageModel({
    required this.id,
    required this.text,
    required this.isUser,
    this.options,
    this.showPreview = false,
    this.showPersonalizeCard = false,
    this.showRoadmapPreview = false,
    this.personalizeQuestions,
  });

  ChatMessageModel copyWith({
    String? id,
    String? text,
    bool? isUser,
    List<String>? options,
    bool? showPreview,
    bool? showPersonalizeCard,
    bool? showRoadmapPreview,
    List<Map<String, dynamic>>? personalizeQuestions,
  }) {
    return ChatMessageModel(
      id: id ?? this.id,
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      options: options ?? this.options,
      showPreview: showPreview ?? this.showPreview,
      showPersonalizeCard: showPersonalizeCard ?? this.showPersonalizeCard,
      showRoadmapPreview: showRoadmapPreview ?? this.showRoadmapPreview,
      personalizeQuestions: personalizeQuestions ?? this.personalizeQuestions,
    );
  }

  @override
  List<Object?> get props => [
    id,
    text,
    isUser,
    options,
    showPreview,
    showPersonalizeCard,
    showRoadmapPreview,
    personalizeQuestions,
  ];
}
