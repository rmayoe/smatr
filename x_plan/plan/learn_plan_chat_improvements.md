# Learn Plan Chat Improvements

## Overview
Enhance the create learn plan chatting feature to provide a more intelligent, conversational, and user-friendly experience. The AI should be more adaptive, handle vague inputs gracefully, answer user questions, and create more personalized learning experiences.

---

## Improvement Areas

### 1. Vague Skill Clarification
**Current**: AI immediately proceeds with plan creation when user types a skill.
**Improved**: AI detects vague/broad skills and asks clarifying questions before proceeding.

**Examples of vague skills**:
- "coding" → "What type of coding? Web development, mobile apps, data science, game dev?"
- "fitness" → "What aspect of fitness? Strength training, cardio, flexibility, sports-specific?"
- "music" → "What area? Instrument (which?), music theory, production, singing?"

### 2. Wow Moment Observations (Engagement Hook)
**New Feature**: Before showing the personalization card, share an intriguing observation or fact that sparks curiosity and makes the user excited about the journey ahead. This is NOT a question - it's a statement that triggers desire to learn.

**Types of wow moments**:
- **Success stories**: "People who learned [skill] often report [impressive outcome]..."
- **Surprising facts**: "Here's something cool - [interesting fact about the skill]..."
- **Quick wins**: "Within the first week, you'll be able to [achievable milestone]..."
- **Industry insights**: "Top [professionals] swear by [technique/approach]..."

**Examples**:
- Learning guitar: "Here's something exciting - with just 4 chords, you'll be able to play over 100 popular songs. Let's make that happen! 🎸"
- Learning Python: "Fun fact: Python powers Instagram, Spotify, and Netflix. You're about to learn the language behind apps used by billions."
- Learning stocks: "Warren Buffett bought his first stock at 11 and turned $114 into $400 billion. Let's start your investment journey!"
- Learning public speaking: "TED speakers practice for 200+ hours per talk. The good news? I'll help you build confidence in just 15 minutes a day."
- Learning fitness: "Studies show that people with a structured plan are 42% more likely to stick with their fitness goals. You're already ahead!"

**Flow**: Wow moment observation → Immediately followed by personalization card (same response)

### 3. Enthusiasm Matching (Tone Adaptation)
**New Feature**: AI detects user's emotional tone and mirrors it appropriately.

**Detection signals**:
- **Excited**: Multiple exclamation marks (!!), emojis (🔥💪🚀), caps, enthusiastic words ("can't wait", "so excited", "finally")
- **Hesitant**: Hedging language ("maybe", "I guess", "not sure if"), ellipses (...), questions about difficulty
- **Neutral**: Standard sentences, no strong signals

**Response adaptation**:
| User Tone | AI Response Style |
|-----------|-------------------|
| Excited | "Let's gooo! 🔥 This is going to be amazing!", Match energy, use emojis |
| Hesitant | "No pressure - we'll take this at your pace.", Reassuring, break down complexity |
| Neutral | Professional but warm, balanced tone |

**Examples**:
- User: "I want to learn guitar!!! 🎸🎸" → AI: "Yes! You're about to unlock a lifelong skill! 🎸 Let's make you a guitarist!"
- User: "I guess I should learn coding... not sure where to start" → AI: "That's completely okay - everyone starts somewhere. I'll guide you step by step, no overwhelm."

### 4. Conversational Q&A Before Personalization
**Current**: AI follows a rigid flow and doesn't answer questions.
**Improved**: If user sends a question or seeks advice, AI answers first, then gently guides back to plan creation.

**Detection patterns**:
- Questions: "?", "how do I", "what is", "should I", "can you explain"
- Advice seeking: "I'm not sure about", "which is better", "recommend"

### 4. Flexible Entry Point
**Current**: User must enter a skill/title first.
**Improved**: User can seek advice first, and AI will answer, then offer to create a plan.

**Example flow**:
```
User: "I want to get better at public speaking but I'm terrified of it"
AI: "That's completely normal! Studies show public speaking is the #1 fear for most people. 
     The good news is it's a skill that can be learned with practice. Would you like me 
     to create a personalized plan to help you overcome this fear and become a confident speaker?"
```

### 6. Schedule Collection (Single Question)
**Current**: Multiple questions about frequency, days, time.
**Improved**: One open-ended question, AI prefills any missing details with sensible defaults.

**Single question approach**:
```
"When works best for you to learn? (e.g., 'mornings', 'weekends', 'daily at 6pm')"
```

**Smart prefilling**:
| User Says | AI Interprets |
|-----------|---------------|
| "mornings" | Daily at 8:00 AM |
| "evenings" | Daily at 7:00 PM |
| "weekends" | Saturday & Sunday at 10:00 AM |
| "after work" | Weekdays at 6:00 PM |
| "daily" | Every day at 9:00 AM |
| "twice a week" | Tuesday & Thursday at 7:00 PM |
| "whenever" | Daily at 9:00 AM (default) |

**AI response after vague input**:
```
User: "evenings work for me"
AI: "Perfect! I'll schedule your daily lessons for 7 PM. You can always adjust this later."
→ Proceeds without asking more schedule questions
```

**No follow-up needed** - just confirm what was assumed and move on.

### 6. Better Personalization Questions
**Current**: Generic questions with limited options.
**Improved**: More thoughtful, topic-specific questions that feel natural.

**Question improvements**:
- Questions should feel conversational, not like a survey
- Include "why" questions to understand motivation
- Add practical constraint questions (time, resources, budget)

### 7. Better Personalization Questions
**Current**: Generic questions with limited options.
**Improved**: More thoughtful, topic-specific questions that feel natural.

**Question improvements**:
- Questions should feel conversational, not like a survey
- Include "why" questions to understand motivation
- Add practical constraint questions (time, resources, budget)

**New Required Questions**:

**A. Prior Knowledge Scan**:
```
"Have you tried learning [skill] before?"
Options: 
- "First time!"
- "Tried but didn't stick"
- "Some experience, want to level up"
- "Took a course/class before"
```
If user selects "Tried but didn't stick", follow-up:
```
"What got in the way last time?"
Options:
- "Lost motivation"
- "Too complicated"
- "No time"
- "Got bored"
- "Life happened"
```

**B. Accountability Preference**:
```
"How would you like me to keep you on track?"
Options:
- "Gentle encouragement 🌱"
- "Balanced nudges ⚖️"
- "Tough love - push me hard 💪"
- "Just track progress, no pressure"
```

### 8. Multi-Select Personalization Options
**Current**: Single selection only per question.
**Improved**: Allow selecting multiple options where applicable.

**Example**:
```
"What interests you most about web development?"
☑ Building interactive UIs
☐ Backend & databases  
☑ Creating mobile-responsive sites
☐ E-commerce features
```

### 8. Skip Auto-fills Personalization
**Current**: Skip button just skips the step.
**Improved**: When user skips, auto-fill with sensible defaults based on common learner profiles.

**Default profile**:
- Skill level: "Beginner"
- Learning style: "Mixed (reading + practice)"
- Available time: "Moderate (30-60 min/day)"
- Goal: "Personal growth"

### 9. Default 150-Day Plan Duration
**Current**: Duration not specified or short default.
**Improved**: If user doesn't specify duration, default to 150 days and span roadmap accordingly.

**Implementation**:
- Mention in confirmation: "This is a 150-day journey..."
- Roadmap sections distributed across ~5 months
- Can be adjusted if user requests different duration

### 10. Attention-Grabbing Content Titles
**Current**: Content titles same as roadmap unit titles.
**Improved**: Generate engaging, curiosity-inducing titles for content.

**Examples**:
- Roadmap: "Understanding Variables" → Content: "The Building Blocks That Make Code Come Alive"
- Roadmap: "Basic Chords" → Content: "Your First 4 Chords: The Keys to 100+ Songs"
- Roadmap: "Investment Basics" → Content: "Why Your Money Should Work While You Sleep"

---

## Files to Modify

### 1. `assets/prompts/plan_chat_system.txt`
Update system prompt with new conversation rules.

### 2. `lib/features/chat/logic/personalization_cubit.dart`
Add multi-select support.

### 3. `lib/features/chat/logic/personalization_state.dart`
Update state for multi-select.

### 4. `lib/features/chat/screens/personalization_screen.dart`
Update UI for multi-select options.

### 5. `lib/features/chat/logic/plan_chat_cubit.dart`
Handle skip with auto-fill logic.

### 6. `lib/shared/domain/models/personalize_data_model.dart`
Support multiple selected answers.

---

## Pseudo Code

### 1. System Prompt Updates (`plan_chat_system.txt`)

```txt
// Add to conversation flow section:

SMART CONVERSATION RULES:

1. VAGUE SKILL DETECTION:
   - If skill is too broad (coding, fitness, music, art, business), ask:
     "[Skill] covers many areas! To create the perfect plan, what specific aspect interests you most?"
   - Provide 3-4 specific options relevant to that broad category
   - Only proceed with title after clarification

2. WOW MOMENT OBSERVATIONS (use frequently, builds excitement):
   - After setting the title, share an exciting observation/fact about the skill
   - NOT a question - a statement that triggers desire to learn
   - Types: success stories, surprising facts, quick wins, industry insights
   - Example: "Here's something exciting - [impressive fact]. Let's make that happen!"
   - IMMEDIATELY follow with show_personalize_ui in the SAME response
   - This creates: Title set → Wow moment text → Personalization card

3. ENTHUSIASM MATCHING (tone adaptation):
   - Detect user's emotional tone from their messages
   - Excited (!, emojis, caps) → Match energy, use emojis, be hyped
   - Hesitant ("maybe", "not sure", "...") → Be reassuring, break down complexity
   - Neutral → Professional but warm
   - Mirror their communication style naturally

4. QUESTION/ADVICE HANDLING:
   - If user message contains "?", "how", "what", "should", "can you explain", "recommend":
     - Answer their question helpfully first
     - Then transition: "I'd love to help you master this! Want me to create a personalized plan?"
   - Don't force the flow - be conversational

4. FLEXIBLE ENTRY:
   - User doesn't need to start with a skill
   - If they share concerns/goals, acknowledge and then offer to help
   - Example: User says "I struggle with..." → Empathize → Offer plan

5. SCHEDULE COLLECTION (single question, smart prefill):
   - Ask ONE question: "When works best for you to learn?"
   - Accept vague answers and prefill the rest:
     - "mornings" → Daily at 8 AM
     - "evenings" → Daily at 7 PM
     - "weekends" → Sat & Sun at 10 AM
     - "after work" → Weekdays at 6 PM
     - "whenever" / no preference → Daily at 9 AM
   - Confirm what you assumed: "Perfect! I'll set you up for daily at 7 PM."
   - DO NOT ask follow-up schedule questions - just proceed

6. DEFAULT 150-DAY PLAN:
   - Unless user specifies duration, assume 150-day learning journey
   - Distribute roadmap sections appropriately (~30 days per major section)
   - Mention: "I've designed this as a 150-day journey..."

7. ENGAGING CONTENT TITLES:
   - When creating roadmap, make unit titles descriptive but concise
   - When content is generated later, titles should be:
     - Curiosity-inducing
     - Benefit-focused
     - Not just repeating the roadmap title

PERSONALIZATION IMPROVEMENTS:
- Generate questions that feel conversational
- Include at least one "why/motivation" question
- Include practical constraints (time, resources)
- Mark questions as single-select or multi-select
- MUST include: Prior Knowledge Scan question ("Have you tried learning this before?")
- MUST include: Accountability Preference question ("How would you like me to keep you on track?")
- If user tried before and failed, ask follow-up about what got in the way
- If user skips, use these defaults: {...}
```

### 2. PersonalizeDataModel Update (`personalize_data_model.dart`)

```dart
class PersonalizeDataModel with EquatableMixin {
  final String question;
  final List<String> options;
  final List<String> selectedAnswers; // Changed from single String
  final bool isMultiSelect; // New field
  
  const PersonalizeDataModel({
    required this.question,
    required this.options,
    this.selectedAnswers = const [], // Default empty
    this.isMultiSelect = false,
  });
  
  // Update copyWith...
  // Update props...
  
  // Helper for backward compatibility
  String? get selectedAnswer => selectedAnswers.isNotEmpty ? selectedAnswers.first : null;
}
```

### 3. PersonalizationState Update (`personalization_state.dart`)

```dart
class PersonalizationState with EquatableMixin {
  final List<Map<String, dynamic>> questions;
  final int currentQuestionIndex;
  final Map<int, List<String>> selectedAnswers; // Changed to List<String>
  
  // ...existing code...
  
  List<String> get currentSelectedAnswers => 
    selectedAnswers[currentQuestionIndex] ?? [];
  
  bool get isCurrentMultiSelect => 
    (questions[currentQuestionIndex]['multiSelect'] as bool?) ?? false;
}
```

### 4. PersonalizationCubit Update (`personalization_cubit.dart`)

```dart
class PersonalizationCubit extends Cubit<PersonalizationState> {
  // ...existing...
  
  void toggleOption(String option) {
    final currentAnswers = List<String>.from(
      state.selectedAnswers[state.currentQuestionIndex] ?? []
    );
    
    if (state.isCurrentMultiSelect) {
      // Multi-select: toggle
      if (currentAnswers.contains(option)) {
        currentAnswers.remove(option);
      } else {
        currentAnswers.add(option);
      }
    } else {
      // Single-select: replace
      currentAnswers.clear();
      currentAnswers.add(option);
    }
    
    final newAnswers = Map<int, List<String>>.from(state.selectedAnswers);
    newAnswers[state.currentQuestionIndex] = currentAnswers;
    emit(state.copyWith(selectedAnswers: newAnswers));
  }
  
  List<PersonalizeDataModel> getCompletedAnswers() {
    // ...update to use List<String> for selectedAnswers...
  }
}
```

### 5. PersonalizationScreen Update (`personalization_screen.dart`)

```dart
// In _OptionPill widget:
class _OptionPill extends StatelessWidget {
  // ...
  final bool isMultiSelect; // New
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        // ...existing decoration...
        child: Row(
          children: [
            if (isMultiSelect) ...[
              // Checkbox indicator
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  border: Border.all(color: isSelected ? AppColors.text : Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                  color: isSelected ? AppColors.text : Colors.transparent,
                ),
                child: isSelected 
                  ? Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(option, ...),
            ),
          ],
        ),
      ),
    );
  }
}
```

### 6. Skip Auto-fill in PlanChatCubit (`plan_chat_cubit.dart`)

```dart
void handlePersonalizationSkipped() {
  // Auto-fill with defaults
  final defaults = [
    PersonalizeDataModel(
      question: 'Skill level',
      options: ['Beginner', 'Intermediate', 'Advanced'],
      selectedAnswers: ['Beginner'],
    ),
    PersonalizeDataModel(
      question: 'Learning style',
      options: ['Reading', 'Videos', 'Practice', 'Mixed'],
      selectedAnswers: ['Mixed'],
    ),
    PersonalizeDataModel(
      question: 'Available time',
      options: ['15-30 min/day', '30-60 min/day', '1+ hour/day'],
      selectedAnswers: ['30-60 min/day'],
    ),
    PersonalizeDataModel(
      question: 'Goal',
      options: ['Career', 'Personal growth', 'Hobby', 'Other'],
      selectedAnswers: ['Personal growth'],
    ),
  ];
  
  // Update draft with defaults
  gi<DraftPlanService>().updatePersonalization(defaults);
  
  // Send summary to AI
  sendMessage('Personalization skipped - using default profile: Beginner level, mixed learning style, 30-60 min/day, for personal growth');
}
```

### 7. ShowPersonalizeUIFunction Update

```dart
// In function declaration, add multiSelect field:
Schema.array(
  items: Schema.object(
    properties: {
      'question': Schema.string(...),
      'options': Schema.array(items: Schema.string()),
      'multiSelect': Schema.boolean(
        description: 'Whether multiple options can be selected',
        nullable: true,
      ),
    },
  ),
),
```

---

## Additional Improvement Ideas (For Discussion)

1. **Learning Path Preview**: Before creating plan, show a mini preview of what the journey looks like
2. **Similar Plans Suggestion**: If we detect similar plans the user already has, mention it
3. **Resource Requirement Check**: Ask if they have required tools/software for certain skills
4. **Milestone Celebrations**: Set up milestone markers in the 150-day journey
5. **Adaptive Difficulty**: Based on personalization, suggest difficulty ramp-up pace
6. **Social Element**: Option to share plan or find learning buddies (future)
7. **Smart Reminders**: Based on schedule preferences, suggest reminder settings

---

## Expected Behavior Summary

| Scenario | Current Behavior | Improved Behavior |
|----------|-----------------|-------------------|
| User types "coding" | Creates plan immediately | Asks "What type of coding?" |
| User asks a question | Ignored or breaks flow | Answers, then offers plan |
| User wants advice first | Forced to enter skill | Engages naturally, offers help |
| User skips personalization | Blank personalization | Auto-filled defaults |
| Duration not specified | Short/unspecified | 150-day journey |
| Content titles | Same as roadmap | Engaging, curiosity-inducing |
| Personalization options | Single select only | Multi-select where appropriate |

---

## Implementation Order

1. Update system prompt (biggest impact, easiest change)
2. Update PersonalizeDataModel for multi-select
3. Update PersonalizationState and Cubit
4. Update PersonalizationScreen UI
5. Add skip auto-fill logic
6. Test full flow

---

Review the plan in `x_plan/plan/learn_plan_chat_improvements.md`. Say **'proceed'**, **'start now'**, or **'lezgo'** to begin implementation.
