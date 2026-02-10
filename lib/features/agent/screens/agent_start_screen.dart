import 'dart:math';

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

const List<_SuggestionItem> _allTopics = [
  // Finance & Business
  _SuggestionItem(emoji: '💰', text: 'Finance & Investing'),
  _SuggestionItem(emoji: '📈', text: 'Stock Market Analysis'),
  _SuggestionItem(emoji: '🏦', text: 'Banking & Fintech'),
  _SuggestionItem(emoji: '💳', text: 'Personal Finance'),
  _SuggestionItem(emoji: '🪙', text: 'Cryptocurrency'),
  _SuggestionItem(emoji: '📊', text: 'Trading Strategies'),
  _SuggestionItem(emoji: '💵', text: 'Passive Income'),
  _SuggestionItem(emoji: '🏠', text: 'Real Estate Investing'),
  _SuggestionItem(emoji: '📉', text: 'Economic Trends'),
  _SuggestionItem(emoji: '💼', text: 'Business Strategy'),
  _SuggestionItem(emoji: '🚀', text: 'Startups & Founders'),
  _SuggestionItem(emoji: '🤝', text: 'Venture Capital'),
  _SuggestionItem(emoji: '📋', text: 'Business Planning'),
  _SuggestionItem(emoji: '💡', text: 'Entrepreneurship'),
  _SuggestionItem(emoji: '🏢', text: 'Corporate Leadership'),
  // Tech & Programming
  _SuggestionItem(emoji: '💻', text: 'Tech & Programming'),
  _SuggestionItem(emoji: '🤖', text: 'Artificial Intelligence'),
  _SuggestionItem(emoji: '🧠', text: 'Machine Learning'),
  _SuggestionItem(emoji: '📱', text: 'Mobile Development'),
  _SuggestionItem(emoji: '🌐', text: 'Web Development'),
  _SuggestionItem(emoji: '☁️', text: 'Cloud Computing'),
  _SuggestionItem(emoji: '🔐', text: 'Cybersecurity'),
  _SuggestionItem(emoji: '⛓️', text: 'Blockchain Technology'),
  _SuggestionItem(emoji: '🎮', text: 'Game Development'),
  _SuggestionItem(emoji: '🐍', text: 'Python Programming'),
  _SuggestionItem(emoji: '⚛️', text: 'React & Frontend'),
  _SuggestionItem(emoji: '🦀', text: 'Rust Programming'),
  _SuggestionItem(emoji: '📦', text: 'DevOps & CI/CD'),
  _SuggestionItem(emoji: '🗄️', text: 'Databases & SQL'),
  _SuggestionItem(emoji: '🔧', text: 'Software Architecture'),
  _SuggestionItem(emoji: '🧪', text: 'Testing & QA'),
  _SuggestionItem(emoji: '📡', text: 'APIs & Integrations'),
  _SuggestionItem(emoji: '🖥️', text: 'Operating Systems'),
  _SuggestionItem(emoji: '🔌', text: 'IoT & Embedded'),
  _SuggestionItem(emoji: '🎯', text: 'Flutter & Dart'),
  // Health & Fitness
  _SuggestionItem(emoji: '🏋️', text: 'Health & Fitness'),
  _SuggestionItem(emoji: '🥗', text: 'Nutrition & Diet'),
  _SuggestionItem(emoji: '🧘', text: 'Yoga & Meditation'),
  _SuggestionItem(emoji: '🏃', text: 'Running & Cardio'),
  _SuggestionItem(emoji: '💪', text: 'Strength Training'),
  _SuggestionItem(emoji: '🩺', text: 'Medical Health'),
  _SuggestionItem(emoji: '😴', text: 'Sleep & Recovery'),
  _SuggestionItem(emoji: '🧬', text: 'Biohacking'),
  _SuggestionItem(emoji: '🥤', text: 'Supplements & Vitamins'),
  _SuggestionItem(emoji: '🏊', text: 'Swimming & Aquatics'),
  _SuggestionItem(emoji: '🚴', text: 'Cycling & Biking'),
  _SuggestionItem(emoji: '⚽', text: 'Sports & Athletics'),
  _SuggestionItem(emoji: '🥊', text: 'Combat Sports'),
  _SuggestionItem(emoji: '🧗', text: 'Climbing & Outdoors'),
  _SuggestionItem(emoji: '🎿', text: 'Winter Sports'),
  // Mental Health & Self-Improvement
  _SuggestionItem(emoji: '🧠', text: 'Mental Health'),
  _SuggestionItem(emoji: '📚', text: 'Self-Improvement'),
  _SuggestionItem(emoji: '🎯', text: 'Goal Setting'),
  _SuggestionItem(emoji: '⏰', text: 'Productivity Hacks'),
  _SuggestionItem(emoji: '🌅', text: 'Morning Routines'),
  _SuggestionItem(emoji: '📝', text: 'Journaling'),
  _SuggestionItem(emoji: '🎧', text: 'Podcasts & Audiobooks'),
  _SuggestionItem(emoji: '📖', text: 'Book Reviews'),
  _SuggestionItem(emoji: '💭', text: 'Stoic Philosophy'),
  _SuggestionItem(emoji: '🌿', text: 'Mindfulness'),
  _SuggestionItem(emoji: '✨', text: 'Manifestation'),
  _SuggestionItem(emoji: '🔥', text: 'Motivation & Discipline'),
  _SuggestionItem(emoji: '🧩', text: 'Problem Solving'),
  _SuggestionItem(emoji: '🎭', text: 'Emotional Intelligence'),
  // Creative Arts
  _SuggestionItem(emoji: '🎨', text: 'Art & Design'),
  _SuggestionItem(emoji: '📸', text: 'Photography'),
  _SuggestionItem(emoji: '🎬', text: 'Filmmaking'),
  _SuggestionItem(emoji: '🎵', text: 'Music Production'),
  _SuggestionItem(emoji: '✍️', text: 'Creative Writing'),
  _SuggestionItem(emoji: '🖌️', text: 'Digital Art'),
  _SuggestionItem(emoji: '🎭', text: 'Theater & Acting'),
  _SuggestionItem(emoji: '📐', text: 'Graphic Design'),
  _SuggestionItem(emoji: '🏛️', text: 'Architecture'),
  _SuggestionItem(emoji: '👗', text: 'Fashion Design'),
  _SuggestionItem(emoji: '💄', text: 'Beauty & Makeup'),
  _SuggestionItem(emoji: '🎹', text: 'Piano & Instruments'),
  _SuggestionItem(emoji: '🎤', text: 'Singing & Vocals'),
  _SuggestionItem(emoji: '💃', text: 'Dance & Choreography'),
  _SuggestionItem(emoji: '🖼️', text: 'NFT Art'),
  // Science & Education
  _SuggestionItem(emoji: '🔬', text: 'Science & Research'),
  _SuggestionItem(emoji: '🚀', text: 'Space & Astronomy'),
  _SuggestionItem(emoji: '⚗️', text: 'Chemistry'),
  _SuggestionItem(emoji: '🧬', text: 'Biology & Genetics'),
  _SuggestionItem(emoji: '⚛️', text: 'Physics'),
  _SuggestionItem(emoji: '🔢', text: 'Mathematics'),
  _SuggestionItem(emoji: '🌍', text: 'Environmental Science'),
  _SuggestionItem(emoji: '🦠', text: 'Microbiology'),
  _SuggestionItem(emoji: '🧪', text: 'Biotechnology'),
  _SuggestionItem(emoji: '📊', text: 'Data Science'),
  _SuggestionItem(emoji: '🎓', text: 'Online Learning'),
  _SuggestionItem(emoji: '📚', text: 'Study Tips'),
  _SuggestionItem(emoji: '🏫', text: 'Education Reform'),
  _SuggestionItem(emoji: '🌐', text: 'Language Learning'),
  // Lifestyle & Culture
  _SuggestionItem(emoji: '✈️', text: 'Travel & Adventure'),
  _SuggestionItem(emoji: '🍳', text: 'Cooking & Recipes'),
  _SuggestionItem(emoji: '🍷', text: 'Wine & Spirits'),
  _SuggestionItem(emoji: '☕', text: 'Coffee Culture'),
  _SuggestionItem(emoji: '🏡', text: 'Home Decor'),
  _SuggestionItem(emoji: '🌱', text: 'Gardening'),
  _SuggestionItem(emoji: '🐕', text: 'Pet Care'),
  _SuggestionItem(emoji: '👶', text: 'Parenting'),
  _SuggestionItem(emoji: '💒', text: 'Relationships'),
  _SuggestionItem(emoji: '🎉', text: 'Events & Parties'),
  _SuggestionItem(emoji: '🛍️', text: 'Shopping & Deals'),
  _SuggestionItem(emoji: '♻️', text: 'Sustainable Living'),
  _SuggestionItem(emoji: '🚐', text: 'Van Life'),
  _SuggestionItem(emoji: '🏕️', text: 'Camping & Hiking'),
  _SuggestionItem(emoji: '🎪', text: 'Entertainment News'),
  // Gaming & Pop Culture
  _SuggestionItem(emoji: '🎮', text: 'Video Games'),
  _SuggestionItem(emoji: '🕹️', text: 'Retro Gaming'),
  _SuggestionItem(emoji: '🎲', text: 'Board Games'),
  _SuggestionItem(emoji: '🃏', text: 'Card Games'),
  _SuggestionItem(emoji: '🎰', text: 'Casino Games'),
  _SuggestionItem(emoji: '📺', text: 'TV Shows & Series'),
  _SuggestionItem(emoji: '🎥', text: 'Movie Reviews'),
  _SuggestionItem(emoji: '🦸', text: 'Comics & Superheroes'),
  _SuggestionItem(emoji: '🎯', text: 'Esports'),
  _SuggestionItem(emoji: '📖', text: 'Anime & Manga'),
  _SuggestionItem(emoji: '🧙', text: 'Fantasy & Sci-Fi'),
  _SuggestionItem(emoji: '🎭', text: 'Celebrity News'),
  _SuggestionItem(emoji: '🎪', text: 'Memes & Humor'),
  _SuggestionItem(emoji: '🏆', text: 'Gaming Competition'),
  // Social Media & Marketing
  _SuggestionItem(emoji: '📲', text: 'Social Media Tips'),
  _SuggestionItem(emoji: '📣', text: 'Digital Marketing'),
  _SuggestionItem(emoji: '🎯', text: 'Content Strategy'),
  _SuggestionItem(emoji: '📧', text: 'Email Marketing'),
  _SuggestionItem(emoji: '🔍', text: 'SEO & SEM'),
  _SuggestionItem(emoji: '📹', text: 'YouTube Growth'),
  _SuggestionItem(emoji: '📸', text: 'Instagram Strategy'),
  _SuggestionItem(emoji: '🐦', text: 'Twitter/X Growth'),
  _SuggestionItem(emoji: '🎵', text: 'TikTok Trends'),
  _SuggestionItem(emoji: '💼', text: 'LinkedIn Tips'),
  _SuggestionItem(emoji: '🎙️', text: 'Podcasting'),
  _SuggestionItem(emoji: '📝', text: 'Blogging'),
  _SuggestionItem(emoji: '🤳', text: 'Influencer Marketing'),
  _SuggestionItem(emoji: '📊', text: 'Analytics & Metrics'),
  // Politics & News
  _SuggestionItem(emoji: '🗳️', text: 'Politics'),
  _SuggestionItem(emoji: '📰', text: 'Current Events'),
  _SuggestionItem(emoji: '🌍', text: 'World News'),
  _SuggestionItem(emoji: '⚖️', text: 'Law & Justice'),
  _SuggestionItem(emoji: '🏛️', text: 'Government Policy'),
  _SuggestionItem(emoji: '🗣️', text: 'Public Speaking'),
  _SuggestionItem(emoji: '📜', text: 'History'),
  _SuggestionItem(emoji: '🕊️', text: 'Social Issues'),
  _SuggestionItem(emoji: '🌐', text: 'Geopolitics'),
  _SuggestionItem(emoji: '💹', text: 'Economics'),
  // Spirituality & Philosophy
  _SuggestionItem(emoji: '🙏', text: 'Spirituality'),
  _SuggestionItem(emoji: '☯️', text: 'Eastern Philosophy'),
  _SuggestionItem(emoji: '✝️', text: 'Christianity'),
  _SuggestionItem(emoji: '☪️', text: 'Islam'),
  _SuggestionItem(emoji: '🕉️', text: 'Hinduism'),
  _SuggestionItem(emoji: '✡️', text: 'Judaism'),
  _SuggestionItem(emoji: '☸️', text: 'Buddhism'),
  _SuggestionItem(emoji: '🔮', text: 'Astrology'),
  _SuggestionItem(emoji: '🌙', text: 'Tarot & Mysticism'),
  _SuggestionItem(emoji: '📿', text: 'Meditation Practices'),
  // Career & Professional
  _SuggestionItem(emoji: '💼', text: 'Career Development'),
  _SuggestionItem(emoji: '📝', text: 'Resume & Job Search'),
  _SuggestionItem(emoji: '🤝', text: 'Networking'),
  _SuggestionItem(emoji: '💬', text: 'Interview Tips'),
  _SuggestionItem(emoji: '🏠', text: 'Remote Work'),
  _SuggestionItem(emoji: '👔', text: 'Professional Attire'),
  _SuggestionItem(emoji: '🎤', text: 'Public Speaking'),
  _SuggestionItem(emoji: '📈', text: 'Career Growth'),
  _SuggestionItem(emoji: '🧑‍💼', text: 'Management Skills'),
  _SuggestionItem(emoji: '🤖', text: 'AI in Workplace'),
  // Miscellaneous
  _SuggestionItem(emoji: '🚗', text: 'Cars & Automobiles'),
  _SuggestionItem(emoji: '🏍️', text: 'Motorcycles'),
  _SuggestionItem(emoji: '✈️', text: 'Aviation'),
  _SuggestionItem(emoji: '🚂', text: 'Trains & Railways'),
  _SuggestionItem(emoji: '⛵', text: 'Sailing & Boating'),
  _SuggestionItem(emoji: '🔧', text: 'DIY Projects'),
  _SuggestionItem(emoji: '🛠️', text: 'Woodworking'),
  _SuggestionItem(emoji: '🧵', text: 'Sewing & Crafts'),
  _SuggestionItem(emoji: '🎸', text: 'Guitars & Music Gear'),
  _SuggestionItem(emoji: '📻', text: 'Ham Radio'),
  _SuggestionItem(emoji: '🔭', text: 'Stargazing'),
  _SuggestionItem(emoji: '🦅', text: 'Bird Watching'),
  _SuggestionItem(emoji: '🎣', text: 'Fishing'),
  _SuggestionItem(emoji: '🏹', text: 'Archery'),
  _SuggestionItem(emoji: '⛳', text: 'Golf'),
  _SuggestionItem(emoji: '🎳', text: 'Bowling'),
  _SuggestionItem(emoji: '🎾', text: 'Tennis'),
  _SuggestionItem(emoji: '🏀', text: 'Basketball'),
  _SuggestionItem(emoji: '⚾', text: 'Baseball'),
  _SuggestionItem(emoji: '🏈', text: 'Football'),
  _SuggestionItem(emoji: '🏒', text: 'Hockey'),
  _SuggestionItem(emoji: '🎱', text: 'Pool & Billiards'),
  _SuggestionItem(emoji: '♟️', text: 'Chess'),
  _SuggestionItem(emoji: '🧩', text: 'Puzzles'),
  _SuggestionItem(emoji: '🎯', text: 'Darts'),
];

class AgentStartScreen extends StatefulWidget {
  const AgentStartScreen({super.key});

  @override
  State<AgentStartScreen> createState() => _AgentStartScreenState();
}

class _AgentStartScreenState extends State<AgentStartScreen> {
  final TextEditingController _textController = TextEditingController();
  final List<String> _userResponses = [];
  late List<_SuggestionItem> _displayedSuggestions;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _shuffleSuggestions();
  }

  void _shuffleSuggestions() {
    final shuffled = List<_SuggestionItem>.from(_allTopics)..shuffle(_random);
    _displayedSuggestions = shuffled.take(3).toList();
  }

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
          return const AgentCreationLoadingState(message: 'Loading personalization...');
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
                        AgentCreationQuestionBox(text: 'What topic should your agent focus on?'),
                        const SizedBox(height: 24),
                        ..._userResponses.map((response) => _UserResponsePill(text: response)),
                        const Spacer(),
                        if (_userResponses.isEmpty) ...[
                          Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _shuffleSuggestions();
                                });
                              },
                              child: Text(
                                'More ideas',
                                style: AppFonts.bodySmall(color: AppColors.text200),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          ..._displayedSuggestions.map(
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
