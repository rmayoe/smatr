# Recommended Agents Feature Implementation Plan

## Overview

Add a new "Recommended" tab to the agents screen between "Active" and "Retired" tabs. This tab displays a local list of helpful pre-built agents that users can preview and "follow" (add to their agent list).

## Feature Requirements

1. Add a third tab "Recommended" between Active and Retired
2. Display a curated list of local recommended agents
3. Each recommended agent shows a preview card with:
   - Agent name and description
   - Pre-filled personalization options
   - "Follow" button to add agent to user's list
4. When user clicks "Follow", the agent is created with pre-filled data and added to user's active agents

## Files to Modify/Create

### 1. Modify: `lib/features/home/screens/agents_screen.dart`
- Add 'recommended' to `_filterMode` options
- Add new `_FilterTab` for "Recommended"
- Add conditional rendering for recommended agents list
- Create `_RecommendedAgentCard` widget with "Follow" button

### 2. Create: `lib/features/agent/data/recommended_agents_data.dart`
- Define local list of recommended agents with pre-filled data
- Each agent should have: title, name, summary, preferred content, personalization

### 3. Modify: `lib/features/agent/blocs/agent_bloc.dart`
- Add `createRecommendedAgent(RecommendedAgentData data)` method to create agent from template

---

## Pseudo Code

### 1. `lib/features/agent/data/recommended_agents_data.dart` (CREATE)

```dart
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
    summaryText: 'Your personal productivity and time management coach. Helps you build better habits, manage tasks effectively, and achieve your goals.',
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
    summaryText: 'Your supportive fitness companion providing workout tips, nutrition advice, and motivation to stay active and healthy.',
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
    summaryText: 'Stay updated with the latest technology news, trends, and innovations. Get curated content on AI, gadgets, and software.',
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
    summaryText: 'Your guide to mental wellness through mindfulness, meditation, and stress management techniques for a calmer life.',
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
```

### 2. `lib/features/agent/blocs/agent_bloc.dart` (MODIFY)

Add import and new method:

```dart
// Add import at top
import 'package:practae/features/agent/data/recommended_agents_data.dart';
import 'package:practae/shared/domain/models/ai_summary_model.dart';
import 'package:practae/shared/domain/models/personalize_data_model.dart';
import 'package:uuid/uuid.dart';

// Add method to class AgentBloc
Future<void> createFromRecommended(RecommendedAgentData data) async {
  final agent = AgentModel(
    id: const Uuid().v4(),
    title: data.title,
    agentName: data.agentName,
    summary: AISummaryModel(
      summary: data.summaryText,
      important: data.importantText,
    ),
    preferredContent: data.preferredContent,
    personalization: data.personalization,
    isRetired: false,
  );
  await _repo.create(agent);
  await loadAgents();
}
```

### 3. `lib/features/home/screens/agents_screen.dart` (MODIFY)

#### 3a. Add import
```dart
import 'package:practae/features/agent/data/recommended_agents_data.dart';
```

#### 3b. Update filter tabs section to add "Recommended" tab
```dart
// Filter tabs - add Recommended between Active and Retired
Padding(
  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
  child: Row(
    children: [
      _FilterTab(
        label: 'Active',
        isSelected: _filterMode == 'active',
        onTap: () => setState(() => _filterMode = 'active'),
      ),
      const SizedBox(width: 12),
      _FilterTab(
        label: 'Recommended',
        isSelected: _filterMode == 'recommended',
        onTap: () => setState(() => _filterMode = 'recommended'),
      ),
      const SizedBox(width: 12),
      _FilterTab(
        label: 'Retired',
        isSelected: _filterMode == 'retired',
        onTap: () => setState(() => _filterMode = 'retired'),
      ),
    ],
  ),
),
```

#### 3c. Update Expanded list section to handle 'recommended' mode
```dart
// In the Expanded child, wrap with conditional:
Expanded(
  child: _filterMode == 'recommended'
      ? _RecommendedAgentsList()
      : BlocBuilder<AgentBloc, AgentState>(
          // ... existing BlocBuilder code for active/retired
        ),
),
```

#### 3d. Create `_RecommendedAgentsList` widget
```dart
class _RecommendedAgentsList extends StatelessWidget {
  const _RecommendedAgentsList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AgentBloc, AgentState>(
      builder: (context, state) {
        // Filter out agents that user already follows (by agentName)
        final followedNames = state.agents.map((a) => a.agentName).toSet();
        final available = recommendedAgents
            .where((r) => !followedNames.contains(r.agentName))
            .toList();

        if (available.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.coral.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 48,
                    color: AppColors.coral,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'All caught up!',
                  style: AppFonts.bodyMedium(
                    color: AppColors.text,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  'You\'re following all recommended agents',
                  style: AppFonts.bodySmall(color: AppColors.text01),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          itemCount: available.length,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _RecommendedAgentCard(data: available[index]),
          ),
        );
      },
    );
  }
}
```

#### 3e. Create `_RecommendedAgentCard` widget
```dart
class _RecommendedAgentCard extends StatelessWidget {
  final RecommendedAgentData data;

  const _RecommendedAgentCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row with icon and name
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.coral.withOpacity(0.1),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: AppColors.coral,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.title,
                      style: AppFonts.bodySmall().copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      data.agentName,
                      style: AppFonts.caption(color: AppColors.text01),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Summary text
          Text(
            data.summaryText,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.bodySmall(color: AppColors.text01).copyWith(height: 1.4),
          ),
          const SizedBox(height: 12),
          // Preferred content chips (show first 3)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: data.preferredContent.take(3).map((content) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.lightGrey7,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  content,
                  style: AppFonts.caption(color: AppColors.darkGray6),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          // Follow button
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                context.read<AgentBloc>().createFromRecommended(data);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Following ${data.agentName}'),
                    backgroundColor: AppColors.coral,
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.coral,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text(
                'Follow',
                style: AppFonts.bodySmall(color: AppColors.white).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

---

## Expected Behavior

1. User navigates to Agents screen
2. Three tabs are visible: "Active" | "Recommended" | "Retired"
3. Tapping "Recommended" shows a list of pre-built agent templates
4. Each recommended agent card shows:
   - Agent name and title
   - Description/summary
   - Content tags (first 3)
   - "Follow" button
5. When user taps "Follow":
   - Agent is created with pre-filled personalization data
   - Agent is added to user's active agents
   - A snackbar confirms the action
   - Card is removed from recommended list (since user now follows it)
6. If user already follows all recommended agents, show empty state message

## Edge Cases

- If user already follows a recommended agent (by matching agentName), it should not appear in the recommended list
- Multiple taps on "Follow" should be handled gracefully (agent already created)
- Loading state during agent creation
