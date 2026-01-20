part of 'plan_chat_cubit.dart';

class PlanChatState with EquatableMixin {
  final List<ChatMessageModel> messages;
  final CubitStatus status;
  final String? createdPlanId;
  final UIFunctionType? activeUIFunction;

  const PlanChatState({
    this.messages = const [],
    this.status = CubitStatus.initial,
    this.createdPlanId,
    this.activeUIFunction,
  });

  PlanChatState copyWith({
    List<ChatMessageModel>? messages,
    CubitStatus? status,
    String? createdPlanId,
    UIFunctionType? activeUIFunction,
    bool clearActiveUIFunction = false,
  }) {
    return PlanChatState(
      messages: messages ?? this.messages,
      status: status ?? this.status,
      createdPlanId: createdPlanId ?? this.createdPlanId,
      activeUIFunction: clearActiveUIFunction ? null : (activeUIFunction ?? this.activeUIFunction),
    );
  }

  @override
  List<Object?> get props => [messages, status, createdPlanId, activeUIFunction];
}
