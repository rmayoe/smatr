part of '../screens/chat_screen.dart';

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
