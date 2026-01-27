import 'package:equatable/equatable.dart';
import 'package:practae/shared/domain/enums/practae_progress.dart';
import 'package:practae/shared/domain/models/content_data.dart';

class PractaeModel with EquatableMixin {
  final String id;
  final String planTitle; // LearnPlan's title
  final String title; // Specific practae/article title
  final String toLearn;
  final ContentData content;
  final Duration duration;
  final DateTime date;
  final PractaeProgress progress;

  /// Reference to the LearnPlan that generated this practae
  final String? learnPlanId;

  /// Which roadmap item this practae covers
  final String? roadmapId;

  const PractaeModel({
    required this.id,
    required this.planTitle,
    required this.title,
    required this.toLearn,
    required this.content,
    required this.duration,
    required this.date,
    required this.progress,
    this.learnPlanId,
    this.roadmapId,
  });

  PractaeModel copyWith({
    String? id,
    String? planTitle,
    String? title,
    String? toLearn,
    ContentData? content,
    Duration? duration,
    DateTime? date,
    PractaeProgress? progress,
    String? learnPlanId,
    String? roadmapId,
  }) {
    return PractaeModel(
      id: id ?? this.id,
      planTitle: planTitle ?? this.planTitle,
      title: title ?? this.title,
      toLearn: toLearn ?? this.toLearn,
      content: content ?? this.content,
      duration: duration ?? this.duration,
      date: date ?? this.date,
      progress: progress ?? this.progress,
      learnPlanId: learnPlanId ?? this.learnPlanId,
      roadmapId: roadmapId ?? this.roadmapId,
    );
  }

  @override
  List<Object?> get props => [
    id,
    planTitle,
    title,
    toLearn,
    content,
    duration,
    date,
    progress,
    learnPlanId,
    roadmapId,
  ];
}
