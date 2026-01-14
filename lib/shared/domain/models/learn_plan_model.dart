import 'package:equatable/equatable.dart';
import 'package:practae/shared/domain/models/ai_summary_model.dart';
import 'package:practae/shared/domain/models/chat_history_model.dart';
import 'package:practae/shared/domain/models/display_time_model.dart';
import 'package:practae/shared/domain/models/section_roadmap_model.dart';

class LearnPlanModel with EquatableMixin {
  final String id;
  final String title;
  final List<ChatHistoryModel> chats;
  final AISummaryModel summary;
  final DisplayTimeModel displayTime;
  final String viewSummary;
  final List<SectionRoadmapModel> roadmap;
  final int streakCount;

  const LearnPlanModel({
    required this.id,
    required this.title,
    required this.chats,
    required this.summary,
    required this.displayTime,
    required this.viewSummary,
    required this.roadmap,
    required this.streakCount,
  });

  LearnPlanModel copyWith({
    String? id,
    String? title,
    List<ChatHistoryModel>? chats,
    AISummaryModel? summary,
    DisplayTimeModel? displayTime,
    String? viewSummary,
    List<SectionRoadmapModel>? roadmap,
    int? streakCount,
  }) {
    return LearnPlanModel(
      id: id ?? this.id,
      title: title ?? this.title,
      chats: chats ?? this.chats,
      summary: summary ?? this.summary,
      displayTime: displayTime ?? this.displayTime,
      viewSummary: viewSummary ?? this.viewSummary,
      roadmap: roadmap ?? this.roadmap,
      streakCount: streakCount ?? this.streakCount,
    );
  }

  @override
  List<Object?> get props => [id, title, chats, summary, displayTime, viewSummary, roadmap, streakCount];
}
