import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/features/agent/logic/agent_creation_cubit.dart';
import 'package:practae/features/agent/widgets/agent_creation_widgets.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/app_images.dart';
import 'package:practae/shared/utils/constants.dart';

class AgentStartScreen extends StatefulWidget {
  const AgentStartScreen({super.key});

  @override
  State<AgentStartScreen> createState() => _AgentStartScreenState();
}

class _AgentStartScreenState extends State<AgentStartScreen> {
  final TextEditingController _textController = TextEditingController();
  final List<String> _userResponses = [];
  final List<_SuggestionItem> _suggestions = [
    const _SuggestionItem(emoji: '💰', text: 'Finance & Investing'),
    const _SuggestionItem(emoji: '💻', text: 'Tech & Programming'),
    const _SuggestionItem(emoji: '🏋️', text: 'Health & Fitness'),
  ];

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _onSuggestionTap(_SuggestionItem item) {
    setState(() {
      _userResponses.add(item.text);
    });
  }

  void _onSubmit() {
    if (_textController.text.trim().isEmpty) return;
    setState(() {
      _userResponses.add(_textController.text.trim());
    });
    _textController.clear();
  }

  void _onNext() {
    if (_userResponses.isEmpty) return;
    final topic = _userResponses.join(', ');
    context.read<AgentCreationCubit>().submitTopic(topic);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AgentCreationCubit, AgentCreationState>(
      builder: (context, state) {
        if (state.status == CubitStatus.loading) {
          return const AgentCreationLoadingState(message: 'Creating your agent...');
        }

        return Scaffold(
          backgroundColor: agentCreationBackgroundColor,
          body: SafeArea(
            child: Column(
              children: [
                AgentCreationHeader(
                  progress: 0.25,
                  onClose: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 27),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        SvgPicture.asset(AppImages.squid),
                        const SizedBox(height: 16),
                        AgentCreationQuestionBox(text: 'What should your agent tweet about?'),
                        const SizedBox(height: 24),
                        ..._userResponses.map((response) => _UserResponsePill(text: response)),
                        const Spacer(),
                        if (_userResponses.isEmpty) ...[
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              'Popular topics',
                              style: AppFonts.bodySmall(color: AppColors.text200),
                            ),
                          ),
                          const SizedBox(height: 8),
                          ..._suggestions.map(
                            (item) =>
                                _SuggestionTile(item: item, onTap: () => _onSuggestionTap(item)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                AgentCreationInput(controller: _textController, onSend: _onSubmit),
                AnimatedNextButton(isVisible: _userResponses.isNotEmpty, onTap: _onNext),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _UserResponsePill extends StatelessWidget {
  const _UserResponsePill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(color: black007, borderRadius: BorderRadius.circular(24)),
        child: Text(
          text,
          style: AppFonts.bodyMedium(color: AppColors.text, fontWeight: semiBold),
        ),
      ),
    );
  }
}

class _SuggestionItem {
  const _SuggestionItem({required this.emoji, required this.text});

  final String emoji;
  final String text;
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({required this.item, required this.onTap});

  final _SuggestionItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 6),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Row(
          children: [
            Text(item.emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                item.text,
                style: AppFonts.bodySmall(color: AppColors.text03, fontWeight: semiBold),
              ),
            ),
            SvgPicture.asset(AppImages.arrowUpCircle),
          ],
        ),
      ),
    );
  }
}
