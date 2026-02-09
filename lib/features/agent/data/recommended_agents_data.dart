import 'package:practae/shared/domain/models/personalize_data_model.dart';

/// Data class for recommended agent template
class RecommendedAgentData {
  final String title;
  final String agentName;
  final String summaryText;
  final String importantText;
  final List<String> preferredContent;
  final List<PersonalizeDataModel> personalization;

  const RecommendedAgentData({
    required this.title,
    required this.agentName,
    required this.summaryText,
    required this.importantText,
    required this.preferredContent,
    required this.personalization,
  });
}

/// Local list of recommended agents
const List<RecommendedAgentData> recommendedAgents = [
  RecommendedAgentData(
    title: 'Productivity Coach',
    agentName: '@productivity_pro',
    summaryText:
        'Your personal productivity and time management coach. Helps you build better habits, manage tasks effectively, and achieve your goals.',
    importantText: 'Focuses on actionable advice and proven productivity techniques.',
    preferredContent: [
      'Time Management',
      'Goal Setting',
      'Habit Building',
      'Focus Techniques',
      'Work-Life Balance',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What is your main productivity challenge?',
        options: ['Procrastination', 'Time Management', 'Focus', 'Organization', 'Motivation'],
        selectedAnswers: ['Time Management', 'Focus'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'What is your work style?',
        options: ['Remote', 'Office', 'Hybrid', 'Freelance'],
        selectedAnswers: ['Hybrid'],
        isMultiSelect: false,
      ),
    ],
  ),
  RecommendedAgentData(
    title: 'Fitness Buddy',
    agentName: '@fit_buddy',
    summaryText:
        'Your supportive fitness companion providing workout tips, nutrition advice, and motivation to stay active and healthy.',
    importantText: 'Encourages consistent exercise and healthy lifestyle choices.',
    preferredContent: [
      'Workout Routines',
      'Nutrition Tips',
      'Exercise Motivation',
      'Health Tips',
      'Recovery Techniques',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What is your fitness goal?',
        options: ['Weight Loss', 'Muscle Gain', 'General Fitness', 'Endurance', 'Flexibility'],
        selectedAnswers: ['General Fitness'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'How often do you exercise?',
        options: ['Daily', '3-5 times/week', '1-2 times/week', 'Rarely'],
        selectedAnswers: ['3-5 times/week'],
        isMultiSelect: false,
      ),
    ],
  ),
  RecommendedAgentData(
    title: 'Tech News Digest',
    agentName: '@tech_digest',
    summaryText:
        'Stay updated with the latest technology news, trends, and innovations. Get curated content on AI, gadgets, and software.',
    importantText: 'Delivers concise and relevant tech updates.',
    preferredContent: [
      'AI & Machine Learning',
      'Software Development',
      'Gadgets & Hardware',
      'Tech Industry News',
      'Startups & Innovation',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'Which tech areas interest you most?',
        options: ['AI/ML', 'Mobile Apps', 'Web Development', 'Cybersecurity', 'Cloud Computing'],
        selectedAnswers: ['AI/ML', 'Web Development'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'Your experience level?',
        options: ['Beginner', 'Intermediate', 'Advanced', 'Expert'],
        selectedAnswers: ['Intermediate'],
        isMultiSelect: false,
      ),
    ],
  ),
  RecommendedAgentData(
    title: 'Mindfulness Guide',
    agentName: '@mindful_moments',
    summaryText:
        'Your guide to mental wellness through mindfulness, meditation, and stress management techniques for a calmer life.',
    importantText: 'Promotes mental health and emotional well-being.',
    preferredContent: [
      'Meditation',
      'Stress Management',
      'Mindfulness Practices',
      'Mental Health Tips',
      'Self-Care',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What brings you to mindfulness?',
        options: ['Stress Relief', 'Better Sleep', 'Anxiety Management', 'Focus', 'Personal Growth'],
        selectedAnswers: ['Stress Relief', 'Better Sleep'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'Experience with meditation?',
        options: ['Never tried', 'Beginner', 'Practiced occasionally', 'Regular practitioner'],
        selectedAnswers: ['Beginner'],
        isMultiSelect: false,
      ),
    ],
  ),
];
