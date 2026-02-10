import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/di.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/features/agent/services/draft_agent_service.dart';
import 'package:practae/features/chat/logic/plan_chat_cubit.dart';
import 'package:practae/features/chat/logic/roadmap_cubit.dart';
import 'package:practae/features/chat/models/chat_message_model.dart';
import 'package:practae/features/chat/screens/personalization_screen.dart';
import 'package:practae/features/chat/screens/plan_creation_loading_screen.dart';
import 'package:practae/features/chat/screens/roadmap_screen.dart';
import 'package:practae/features/chat/widgets/roadmap_preview_card.dart';
import 'package:practae/shared/ai/services/agent_chat_service.dart';
import 'package:practae/shared/domain/models/personalize_data_model.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/constants.dart';
import 'package:practae/widgets/loading_indicator.dart';

part '../widgets/ai_message.dart';
part '../widgets/chat_input_area.dart';
part '../widgets/empty_state.dart';
part '../widgets/message_bubble.dart';
part '../widgets/personalize_card.dart';
part '../widgets/plan_preview.dart';
part '../widgets/user_message.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PlanChatCubit(AgentChatService())..initialize(),
      child: const _ChatScreenContent(),
    );
  }
}

class _ChatScreenContent extends StatefulWidget {
  const _ChatScreenContent();

  @override
  State<_ChatScreenContent> createState() => _ChatScreenContentState();
}

class _ChatScreenContentState extends State<_ChatScreenContent> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    context.read<PlanChatCubit>().sendMessage(text);
    _messageController.clear();

    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PlanChatCubit, PlanChatState>(
      listenWhen: (previous, current) => previous.isCreatingPlan != current.isCreatingPlan,
      listener: (context, state) {
        if (state.isCreatingPlan && state.createdPlanId == null) {
          // Navigate to loading screen
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<PlanChatCubit>(),
                child: const PlanCreationLoadingScreen(),
              ),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Column(
            children: [
              const _CustomAppBar(),
              Expanded(
                child: BlocBuilder<PlanChatCubit, PlanChatState>(
                  builder: (context, state) {
                    if (state.status == CubitStatus.loading) {
                      return const Center(child: LoadingIndicator());
                    }

                    if (state.status == CubitStatus.error) {
                      return const Center(
                        child: Text(
                          'Failed to initialize chat',
                          style: TextStyle(color: AppColors.darkGray7),
                        ),
                      );
                    }

                    if (state.messages.isEmpty) {
                      return const _EmptyState();
                    }

                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 16),
                      itemCount: state.messages.length,
                      itemBuilder: (context, index) {
                        return _MessageBubble(message: state.messages[index]);
                      },
                    );
                  },
                ),
              ),
              _ChatInputArea(controller: _messageController, onSend: _sendMessage),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomAppBar extends StatelessWidget {
  const _CustomAppBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: Icon(Icons.arrow_back_ios_new, size: 16, color: AppColors.text),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Row(
              children: [
                Text(
                  'Practae AI',
                  style: AppFonts.bodyMedium(color: AppColors.text, fontWeight: semiBold),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.onlineGreen,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Icon(Icons.add, size: 18, color: AppColors.text03),
          ),
        ],
      ),
    );
  }
}
