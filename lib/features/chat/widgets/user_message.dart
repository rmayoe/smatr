part of '../screens/chat_screen.dart';

class _UserMessage extends StatelessWidget {
  const _UserMessage({required this.message});

  final ChatMessageModel message;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
        child: Text(
          message.text,
          style: AppFonts.bodyMedium(fontWeight: medium).copyWith(letterSpacing: 0.1),
        ),
      ),
    );
  }
}
