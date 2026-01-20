import 'package:equatable/equatable.dart';
import 'package:practae/shared/domain/enums/practae_progress.dart';
import 'package:practae/shared/domain/models/content_data.dart';

class PractaeModel with EquatableMixin {
  final String id;
  final String title;
  final String toLearn;
  final ContentData content;
  final Duration duration;
  final DateTime date;
  final PractaeProgress progress;

  /// Reference to the LearnPlan that generated this practae
  final String? learnPlanId;

  const PractaeModel({
    required this.id,
    required this.title,
    required this.toLearn,
    required this.content,
    required this.duration,
    required this.date,
    required this.progress,
    this.learnPlanId,
  });

  PractaeModel copyWith({
    String? id,
    String? title,
    String? toLearn,
    ContentData? content,
    Duration? duration,
    DateTime? date,
    PractaeProgress? progress,
    String? learnPlanId,
  }) {
    return PractaeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      toLearn: toLearn ?? this.toLearn,
      content: content ?? this.content,
      duration: duration ?? this.duration,
      date: date ?? this.date,
      progress: progress ?? this.progress,
      learnPlanId: learnPlanId ?? this.learnPlanId,
    );
  }

  @override
  List<Object?> get props => [id, title, toLearn, content, duration, date, progress, learnPlanId];
}
