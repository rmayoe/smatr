import 'package:flutter/material.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/constants.dart';

class DemoStartPersonalisation extends StatefulWidget {
  const DemoStartPersonalisation({super.key});

  @override
  State<DemoStartPersonalisation> createState() => _DemoStartPersonalisationState();
}

class _DemoStartPersonalisationState extends State<DemoStartPersonalisation> {
  final TextEditingController _textController = TextEditingController();
  final List<String> _userResponses = [];
  final List<_SuggestionItem> _suggestions = [
    _SuggestionItem(emoji: '🏦', text: 'Finance'),
    _SuggestionItem(emoji: '🏦', text: 'Finance'),
    _SuggestionItem(emoji: '🏦', text: 'Finance'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _Header(onClose: () => Navigator.of(context).maybePop()),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Icon(Icons.circle, size: 20, color: Colors.grey.shade500),
                        Icon(Icons.change_history_sharp, size: 20, color: Colors.grey.shade500),
                        Icon(Icons.square, size: 18, color: Colors.grey.shade600),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'What do you want to improve on',
                      style: AppFonts.titleMedium(color: AppColors.text, fontWeight: semiBold),
                    ),
                    const SizedBox(height: 24),
                    ..._userResponses.map((response) => _UserResponsePill(text: response)),
                    const Spacer(),
                    if (_userResponses.isEmpty) ...[
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'More ideas',
                          style: AppFonts.bodySmall(color: AppColors.text03, fontWeight: medium),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ..._suggestions.map(
                        (item) => _SuggestionTile(item: item, onTap: () => _onSuggestionTap(item)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            _BottomInput(controller: _textController, onSend: _onSubmit),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.3),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
                    child: child,
                  ),
                );
              },
              child: _userResponses.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(left: 24, right: 24, bottom: 16),
                      child: _NextButton(
                        key: const ValueKey('next_button'),
                        onTap: () {
                          // Handle next action
                        },
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('empty')),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          SizedBox(width: 120, child: _ProgressBar(progress: 0.35)),
          const Spacer(),
          GestureDetector(
            onTap: onClose,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Icon(Icons.close, size: 18, color: AppColors.text03),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 6,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(3),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade400,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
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
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          text,
          style: AppFonts.bodyMedium(color: AppColors.text, fontWeight: medium),
        ),
      ),
    );
  }
}

class _NextButton extends StatelessWidget {
  const _NextButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(color: AppColors.text, borderRadius: BorderRadius.circular(24)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Next',
                style: AppFonts.bodyMedium(color: Colors.white, fontWeight: medium),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward, size: 16, color: Colors.white),
            ],
          ),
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
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Row(
          children: [
            Text(item.emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                item.text,
                style: AppFonts.bodyMedium(color: AppColors.text03, fontWeight: regular),
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Icon(Icons.arrow_upward, size: 14, color: Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomInput extends StatelessWidget {
  const _BottomInput({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: 'Enter your text',
                  hintStyle: AppFonts.bodySmall(color: AppColors.text02),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.all(8),
                ),
                style: AppFonts.bodySmall(color: AppColors.text),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onSend,
              child: Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_upward, size: 18, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
