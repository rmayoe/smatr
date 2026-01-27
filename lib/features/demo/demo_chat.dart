import 'package:flutter/material.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/constants.dart';

enum AiCardType { none, personalize, roadmap, options }

class ChatMessage {
  final String text;
  final bool isUser;
  final List<String>? options;
  final AiCardType cardType;
  final bool showSkip;

  const ChatMessage({
    required this.text,
    required this.isUser,
    this.options,
    this.cardType = AiCardType.none,
    this.showSkip = false,
  });
}

class DemoChat extends StatefulWidget {
  const DemoChat({super.key});

  @override
  State<DemoChat> createState() => _DemoChatState();
}

class _DemoChatState extends State<DemoChat> {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [
    const ChatMessage(text: 'How are you?', isUser: true),
    const ChatMessage(
      text: 'Do you need a roadmap for this, or random content daily',
      isUser: false,
      cardType: AiCardType.options,
      options: ['Definitely', 'Just give me useful content'],
    ),
    const ChatMessage(
      text: 'Select below to create a more personalised content for you',
      isUser: false,
      cardType: AiCardType.personalize,
      showSkip: true,
    ),
    const ChatMessage(
      text: 'Here is a roadmap that accurately help you learn about stocks',
      isUser: false,
      cardType: AiCardType.roadmap,
      showSkip: true,
    ),
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text: _messageController.text, isUser: true));
      _messageController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const _ChatHeader(),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];
                  if (message.isUser) {
                    return _UserMessage(text: message.text);
                  }
                  return _AiMessage(message: message);
                },
              ),
            ),
            _ChatInput(controller: _messageController, onSend: _sendMessage),
          ],
        ),
      ),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader();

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

class _UserMessage extends StatelessWidget {
  const _UserMessage({required this.text});

  final String text;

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
          text,
          style: AppFonts.bodyMedium(fontWeight: medium).copyWith(letterSpacing: 0.1),
        ),
      ),
    );
  }
}

class _AiMessage extends StatelessWidget {
  const _AiMessage({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: AppFonts.bodyMedium(
                fontWeight: medium,
                color: AppColors.text04,
              ).copyWith(height: 1.5, letterSpacing: 0.1),
            ),
            if (message.cardType != AiCardType.none) ...[
              const SizedBox(height: 16),
              FractionallySizedBox(
                widthFactor: 0.86,
                alignment: Alignment.centerLeft,
                child: Builder(
                  builder: (context) {
                    switch (message.cardType) {
                      case AiCardType.personalize:
                        return const _PersonalizeCard();
                      case AiCardType.options:
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ...message.options!.map(
                              (option) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _OptionButton(text: option),
                              ),
                            ),
                            Text(
                              'or type below',
                              style: AppFonts.bodySmall(color: AppColors.text02),
                            ),
                          ],
                        );
                      case AiCardType.roadmap:
                        return const _RoadmapCard();
                      case AiCardType.none:
                        return const SizedBox.shrink();
                    }
                  },
                ),
              ),
            ],
            if (message.showSkip) ...[
              const SizedBox(height: 12),
              Text('skip', style: AppFonts.bodySmall(color: AppColors.text02)),
            ],
          ],
        ),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Text(
        text,
        style: AppFonts.bodyMedium(color: AppColors.text, fontWeight: medium),
      ),
    );
  }
}

class _MinimizeCard extends StatelessWidget {
  const _MinimizeCard({
    required this.title,
    required this.child,
    required this.actionText,
    this.onTap,
  });

  final String title;
  final Widget child;
  final String actionText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppFonts.bodySmall(color: AppColors.text02)),
            const SizedBox(height: 16),
            child,
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(actionText, style: AppFonts.bodySmall(color: AppColors.text01)),
                  const SizedBox(width: 8),
                  Icon(Icons.open_in_new, size: 16, color: AppColors.text01),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonalizeCard extends StatelessWidget {
  const _PersonalizeCard();

  @override
  Widget build(BuildContext context) {
    return _MinimizeCard(
      title: 'Personalize',
      actionText: 'open',
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.circle, size: 24, color: Colors.grey),
              const SizedBox(width: 8),
              Icon(Icons.change_history, size: 24, color: Colors.grey),
              const SizedBox(width: 8),
              Icon(Icons.square, size: 24, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'What Section do you Find Intresting',
            style: AppFonts.bodySmall(color: AppColors.text02),
          ),
        ],
      ),
    );
  }
}

class _RoadmapCard extends StatelessWidget {
  const _RoadmapCard();

  @override
  Widget build(BuildContext context) {
    return _MinimizeCard(
      title: 'Roadmap',
      actionText: 'edit',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _RoadmapNumber(number: '1'),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• What Section do you Find Intresting',
                      style: AppFonts.bodySmall(color: AppColors.text02),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '• What Section do you Find Intresting',
                      style: AppFonts.bodySmall(color: AppColors.text02),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoadmapNumber extends StatelessWidget {
  const _RoadmapNumber({required this.number});

  final String number;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(
        number,
        style: AppFonts.bodyMedium(color: AppColors.text, fontWeight: semiBold),
      ),
    );
  }
}

class _ChatInput extends StatelessWidget {
  const _ChatInput({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Icon(Icons.more_horiz, size: 18, color: AppColors.text03),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: InputDecoration(
                        hintText: 'Type a message',
                        hintStyle: AppFonts.bodySmall(color: AppColors.text02),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.all(8),
                      ),
                      style: AppFonts.bodySmall(color: AppColors.text),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: onSend,
                    child: Container(
                      width: 25,
                      height: 25,
                      decoration: BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                      child: Icon(Icons.arrow_upward, size: 14, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
