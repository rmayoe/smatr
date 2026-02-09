import 'package:equatable/equatable.dart';
import 'package:practae/shared/domain/enums/practae_progress.dart';
import 'package:practae/shared/domain/models/content_data.dart';

class PractaeModel with EquatableMixin {
  final String id;
  final String agentTitle; // Agent's title
  final String title; // Specific practae/article title
  final String toLearn;
  final ContentData content;
  final Duration duration;
  final DateTime date;
  final PractaeProgress progress;

  /// Reference to the Agent that generated this practae
  final String? agentId;

  const PractaeModel({
    required this.id,
    required this.agentTitle,
    required this.title,
    required this.toLearn,
    required this.content,
    required this.duration,
    required this.date,
    required this.progress,
    this.agentId,
  });

  PractaeModel copyWith({
    String? id,
    String? agentTitle,
    String? title,
    String? toLearn,
    ContentData? content,
    Duration? duration,
    DateTime? date,
    PractaeProgress? progress,
    String? agentId,
  }) {
    return PractaeModel(
      id: id ?? this.id,
      agentTitle: agentTitle ?? this.agentTitle,
      title: title ?? this.title,
      toLearn: toLearn ?? this.toLearn,
      content: content ?? this.content,
      duration: duration ?? this.duration,
      date: date ?? this.date,
      progress: progress ?? this.progress,
      agentId: agentId ?? this.agentId,
    );
  }

  @override
  List<Object?> get props => [
    id,
    agentTitle,
    title,
    toLearn,
    content,
    duration,
    date,
    progress,
    agentId,
  ];
}
