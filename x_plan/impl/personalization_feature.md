# Learn Plan Personalization Feature

## Overview

This feature adds a personalization step to the learn plan creation flow. When a user creates a learning plan, the AI asks topic-specific questions to better understand their needs and customize the content accordingly.

---

## User Journey

```
┌─────────────────────────────────────────────────────────────────┐
│                        USER JOURNEY                              │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│   1. User starts chat                                           │
│         ↓                                                       │
│   2. User enters what they want to learn                        │
│         ↓                                                       │
│   3. AI sets title & shows PERSONALIZATION CARD                 │
│         ↓                                                       │
│   4. User taps card → Opens PERSONALIZATION SCREEN              │
│         ↓                                                       │
│   5. User answers questions (or skips)                          │
│         ↓                                                       │
│   6. Returns to chat → AI continues with schedule               │
│         ↓                                                       │
│   7. Plan created with personalized content                     │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## Data Flow

```
┌──────────────┐      ┌──────────────┐      ┌──────────────┐
│              │      │              │      │              │
│   AI (LLM)   │─────▶│   Cubit      │─────▶│   UI         │
│              │      │              │      │              │
└──────────────┘      └──────────────┘      └──────────────┘
       │                     │                     │
       │  Function Call      │  State Update       │  User Sees
       │  (questions)        │  (message)          │  (card)
       ▼                     ▼                     ▼
┌──────────────────────────────────────────────────────────────┐
│                                                               │
│   show_personalize_ui({                                      │
│     prompt: "Let's personalize...",                          │
│     questions: [                                             │
│       { question: "Skill level?", options: [...] },          │
│       { question: "Focus area?", options: [...] }            │
│     ]                                                        │
│   })                                                         │
│                                                               │
└──────────────────────────────────────────────────────────────┘
```

---

## Personalization Screen Flow

```
┌─────────────────────────────────────────────┐
│            PERSONALIZATION SCREEN            │
├─────────────────────────────────────────────┤
│                                              │
│   ← Back         [====----] 2/4              │
│                                              │
│           ○  △  ■  (decorative)             │
│                                              │
│      "What's your skill level?"              │
│                                              │
│   ┌─────────────────────────────┐           │
│   │   Complete beginner         │  ← Option │
│   └─────────────────────────────┘           │
│   ┌─────────────────────────────┐           │
│   │   Some experience      ✓    │  ← Selected│
│   └─────────────────────────────┘           │
│   ┌─────────────────────────────┐           │
│   │   Experienced developer     │           │
│   └─────────────────────────────┘           │
│                                              │
│              [ Next → ]                      │
│                                              │
│   ┌─────────────────────────────────────┐   │
│   │  Type your own answer...      [↑]   │   │
│   └─────────────────────────────────────┘   │
│                                              │
└─────────────────────────────────────────────┘
```

---

## Component Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      CHAT SCREEN                             │
│  ┌─────────────────────────────────────────────────────┐    │
│  │                 PlanChatCubit                        │    │
│  │  - Handles AI responses                              │    │
│  │  - Creates chat messages                             │    │
│  │  - Calls handlePersonalizationComplete()             │    │
│  └─────────────────────────────────────────────────────┘    │
│                           │                                  │
│                           ▼                                  │
│  ┌─────────────────────────────────────────────────────┐    │
│  │                 _PersonalizeCard                     │    │
│  │  - Shows preview card in chat                        │    │
│  │  - Tappable to open screen                           │    │
│  └─────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
                            │
                            │ Navigation
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                 PERSONALIZATION SCREEN                       │
│  ┌─────────────────────────────────────────────────────┐    │
│  │              PersonalizationCubit                    │    │
│  │  - Manages question navigation                       │    │
│  │  - Tracks selected answers                           │    │
│  │  - Returns completed answers                         │    │
│  └─────────────────────────────────────────────────────┘    │
│                           │                                  │
│                           ▼                                  │
│  ┌─────────────────────────────────────────────────────┐    │
│  │                PersonalizationState                  │    │
│  │  - questions: List<Map>                              │    │
│  │  - currentQuestionIndex: int                         │    │
│  │  - selectedAnswers: Map<int, String>                 │    │
│  └─────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
```

---

## Data Storage

```
┌─────────────────────────────────────────────────────────────┐
│                     LearnPlanModel                           │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│   id: String                                                 │
│   title: String                                              │
│   chats: List<ChatHistory>                                   │
│   summary: AISummary                                         │
│   displayTime: DisplayTime                                   │
│   viewSummary: String                                        │
│   roadmap: List<SectionRoadmap>                              │
│   streakCount: int                                           │
│   completedRoadmapIds: List<String>                          │
│                                                              │
│   ┌─────────────────────────────────────────────────────┐   │
│   │  personalization: List<PersonalizeDataModel>   NEW  │   │
│   │                                                      │   │
│   │    ┌─────────────────────────────────────────┐      │   │
│   │    │  PersonalizeDataModel                   │      │   │
│   │    │  - question: String                     │      │   │
│   │    │  - options: List<String>                │      │   │
│   │    │  - selectedAnswer: String?              │      │   │
│   │    └─────────────────────────────────────────┘      │   │
│   └─────────────────────────────────────────────────────┘   │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

---

## AI Integration

The AI generates personalization questions based on the topic:

```
┌─────────────────────────────────────────────────────────────┐
│                     AI QUESTION GENERATION                   │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│   Topic: "Learn Python"                                      │
│                                                              │
│   Generated Questions:                                       │
│                                                              │
│   Q1: "What's your programming experience?"                  │
│       Options: [None, Beginner, Intermediate, Advanced]      │
│                                                              │
│   Q2: "What's your main goal?"                               │
│       Options: [Career, Hobby, Data Science, Automation]     │
│                                                              │
│   Q3: "How much time can you dedicate?"                      │
│       Options: [15 min/day, 30 min, 1 hour, 2+ hours]        │
│                                                              │
│   Q4: "How do you learn best?"                               │
│       Options: [Reading, Videos, Projects, Examples]         │
│                                                              │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                  CONTENT CUSTOMIZATION                       │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│   User Answers → Used to tailor:                             │
│                                                              │
│   • Content difficulty level                                 │
│   • Focus areas within the topic                             │
│   • Learning approach (theory vs practice)                   │
│   • Examples and projects                                    │
│   • Pacing and depth                                         │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

---

## Summary

The personalization feature creates a bridge between the user's goals and the AI-generated content. By collecting structured preferences early in the plan creation flow, the system can deliver more relevant and engaging learning experiences tailored to each user's unique situation.

**Key Benefits:**
- More relevant content based on skill level
- Better focus on user's specific interests
- Adapted learning style (reading, videos, projects)
- Personalized examples and exercises
