import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/di.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/features/chat/logic/plan_chat_cubit.dart';
import 'package:practae/features/chat/models/chat_message_model.dart';
import 'package:practae/features/plan/services/draft_plan_service.dart';
import 'package:practae/shared/ai/services/plan_chat_service.dart';
import 'package:practae/shared/utils/app_colors.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PlanChatCubit(PlanChatService())..initialize(),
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
      listenWhen: (previous, current) => previous.createdPlanId != current.createdPlanId,
      listener: (context, state) {
        if (state.createdPlanId != null) {
          // Plan is already saved by CreatePlanFunction - just show success and navigate
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Learning plan created successfully!'),
              backgroundColor: AppColors.coral,
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          centerTitle: false,
          leading: IconButton(
            icon: const Icon(Icons.menu, color: AppColors.darkGray6),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text(
            'Practae',
            style: TextStyle(color: AppColors.darkGray6, fontWeight: FontWeight.w600, fontSize: 18),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_square, color: AppColors.darkGray6),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.more_horiz, color: AppColors.darkGray6),
              onPressed: () {},
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<PlanChatCubit, PlanChatState>(
                builder: (context, state) {
                  if (state.status == CubitStatus.loading) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.coral));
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
                    padding: const EdgeInsets.all(16),
                    itemCount: state.messages.length,
                    itemBuilder: (context, index) {
                      return _MessageBubble(message: state.messages[index]);
                    },
                  );
                },
              ),
            ),
            _InputArea(controller: _messageController, onSend: _sendMessage),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.darkGray6,
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(Icons.auto_awesome, size: 28, color: AppColors.white),
          ),
          const SizedBox(height: 24),
          const Text(
            'Hey there! 👋',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.darkGray6),
          ),
          const SizedBox(height: 8),
          const Text(
            'What would you like to learn today?',
            style: TextStyle(fontSize: 16, color: AppColors.darkGray7),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessageModel message;

  @override
  Widget build(BuildContext context) {
    if (message.isUser) {
      return _UserMessage(message: message);
    } else {
      return _AIMessage(message: message);
    }
  }
}

class _UserMessage extends StatelessWidget {
  const _UserMessage({required this.message});

  final ChatMessageModel message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.lightGrey9,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            message.text,
            style: const TextStyle(fontSize: 16, color: AppColors.darkGray6, height: 1.5),
          ),
        ),
      ),
    );
  }
}

class _AIMessage extends StatelessWidget {
  const _AIMessage({required this.message});

  final ChatMessageModel message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.darkGray6,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.auto_awesome, size: 16, color: AppColors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      message.text,
                      style: const TextStyle(fontSize: 16, color: AppColors.darkGray6, height: 1.6),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (message.options != null && message.options!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 44, top: 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: message.options!.map((option) {
                  return OutlinedButton(
                    onPressed: () {
                      context.read<PlanChatCubit>().handleOptionSelected(option);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.darkGray6,
                      side: BorderSide(color: AppColors.darkGray7.withValues(alpha: 0.3)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                    child: Text(
                      option,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                  );
                }).toList(),
              ),
            ),
          if (message.showPreview)
            const Padding(padding: EdgeInsets.only(left: 44, top: 12), child: _PlanPreview()),
        ],
      ),
    );
  }
}

class _PlanPreview extends StatelessWidget {
  const _PlanPreview();

  @override
  Widget build(BuildContext context) {
    final draft = gi<DraftPlanService>().draft;

    if (draft == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightGrey9,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.darkGray6,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.description_outlined, color: AppColors.white, size: 16),
              ),
              const SizedBox(width: 10),
              const Text(
                'Plan Preview',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkGray6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            draft.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.darkGray6,
            ),
          ),
          const SizedBox(height: 6),
          Text(draft.viewSummary, style: const TextStyle(fontSize: 14, color: AppColors.darkGray7)),
          if (draft.roadmap.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '${draft.roadmap.length} sections',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.darkGray7,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InputArea extends StatelessWidget {
  const _InputArea({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: const BoxDecoration(color: AppColors.white),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.lightGrey9,
              borderRadius: BorderRadius.circular(20),
            ),
            child: IconButton(
              onPressed: () {},
              icon: const Icon(Icons.add, color: AppColors.darkGray6, size: 22),
              padding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 40, maxHeight: 120),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.lightGrey9,
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextField(
                controller: controller,
                maxLines: null,
                decoration: const InputDecoration(
                  hintText: 'Ask anything',
                  hintStyle: TextStyle(color: AppColors.darkGray7, fontSize: 16),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                ),
                style: const TextStyle(fontSize: 16, color: AppColors.darkGray6),
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => onSend(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.lightGrey9,
              borderRadius: BorderRadius.circular(20),
            ),
            child: IconButton(
              onPressed: () {},
              icon: const Icon(Icons.mic_none, color: AppColors.darkGray6, size: 22),
              padding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.darkGray6,
              borderRadius: BorderRadius.circular(20),
            ),
            child: IconButton(
              onPressed: onSend,
              icon: const Icon(Icons.arrow_upward, color: AppColors.white, size: 22),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}
