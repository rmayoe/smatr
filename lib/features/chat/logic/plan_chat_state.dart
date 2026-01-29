part of 'plan_chat_cubit.dart';

class PlanChatState with EquatableMixin {
  final List<ChatMessageModel> messages;
  final CubitStatus status;
  final String? createdPlanId;
  final UIFunctionType? activeUIFunction;
  final bool isCreatingPlan;
  final int? roadmapSectionEdited;

  const PlanChatState({
    this.messages = const [],
    this.status = CubitStatus.initial,
    this.createdPlanId,
    this.activeUIFunction,
    this.isCreatingPlan = false,
    this.roadmapSectionEdited,
  });

  PlanChatState copyWith({
    List<ChatMessageModel>? messages,
    CubitStatus? status,
    String? createdPlanId,
    UIFunctionType? activeUIFunction,
    bool clearActiveUIFunction = false,
    bool? isCreatingPlan,
    int? roadmapSectionEdited,
  }) {
    return PlanChatState(
      messages: messages ?? this.messages,
      status: status ?? this.status,
      createdPlanId: createdPlanId ?? this.createdPlanId,
      activeUIFunction: clearActiveUIFunction ? null : (activeUIFunction ?? this.activeUIFunction),
      isCreatingPlan: isCreatingPlan ?? this.isCreatingPlan,
      roadmapSectionEdited: roadmapSectionEdited,
    );
  }

  @override
  List<Object?> get props => [
    messages,
    status,
    createdPlanId,
    activeUIFunction,
    isCreatingPlan,
    roadmapSectionEdited,
  ];
}
