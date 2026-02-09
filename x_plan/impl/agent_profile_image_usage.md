# Agent Profile Image Usage Implementation Plan

## Overview

Add **Unsplash fallback image URL** to the agent persona generation and display the agent profile image (AI-generated or Unsplash fallback) across the app:
- Agent Persona Screen (during creation)
- Agent Cards in the Agents Screen
- Post Cards in the Feed Screen (agent avatar)

The AI generates both an actual image AND an Unsplash URL as fallback when the AI image fails.

**Image Persistence**: AI-generated images are saved to local file storage (like post images in `feed_generation_service.dart`). The file path is stored in the model/entity, not raw bytes.

## Architecture

```
AgentPersonaService generates:
├── username
├── personaDescription
├── profileImageData (Uint8List - AI generated, temporary)
├── profileImageMimeType
└── fallbackImageUrl (NEW - Unsplash URL)
             │
             ▼
AgentCreationCubit saves image to file:
├── _saveImageToFile(Uint8List) → String path
             │
             ▼
AgentModel stores (persisted):
├── profileImagePath (file path - NEW, replaces profileImageData)
└── profileImageUrl (Unsplash fallback - NEW)
             │
             ▼
AgentLocalEntity persists (Hive):
├── profileImagePath (nullable for backward compat)
└── profileImageUrl (nullable for backward compat)
             │
             ▼
Display in:
├── AgentPersonaScreen (uses state.profileImageData during creation, then file after save)
├── AgentCard (agents_screen.dart)
└── PostCard (feeds_screen.dart via _AgentAvatar)
```

## Image Priority Logic

When displaying agent profile image:
1. **First**: Use AI-generated image from file (`profileImagePath`) if available
2. **Second**: Use Unsplash fallback URL (`profileImageUrl`) if available
3. **Third**: Use Pravatar based on agent name hash (last resort)

---

## Files to Modify

### 1. Modify: `lib/shared/ai/models/agent_persona_response.dart`

Add fallback URL field.

```dart
import 'dart:typed_data';

/// Result of persona generation including profile image
class AgentPersonaResult {
  final String username;
  final String personaDescription;
  final Uint8List? profileImageData;
  final String? profileImageMimeType;
  final String? fallbackImageUrl;  // NEW: Unsplash fallback URL

  const AgentPersonaResult({
    required this.username,
    required this.personaDescription,
    this.profileImageData,
    this.profileImageMimeType,
    this.fallbackImageUrl,  // NEW
  });

  bool get hasImage => profileImageData != null && profileImageData!.isNotEmpty;
  bool get hasFallbackUrl => fallbackImageUrl != null && fallbackImageUrl!.isNotEmpty;  // NEW
}
```

### 2. Modify: `lib/shared/ai/services/agent_persona_service.dart`

Update prompt and parsing to include Unsplash URL.

```dart
// In generatePersona method, update the prompt:
final prompt = '''
Generate a persona for an AI agent about: $topic

Provide:
1. USERNAME: A catchy social media style username (like Twitter usernames)
2. PERSONA: A 2-3 sentence description of who this agent is
3. UNSPLASH_URL: A relevant Unsplash image URL for fallback profile (format: https://images.unsplash.com/photo-XXXXX?w=400)
4. IMAGE: Generate a profile picture for this agent

Format your text response as:
USERNAME: [username here]
PERSONA: [description here]
UNSPLASH_URL: [unsplash url here]

Then generate a matching profile image.
''';

// Update _parseTextResponse to extract UNSPLASH_URL:
_ParsedPersona _parseTextResponse(String text) {
  String username = '';
  String personaDescription = '';
  String? fallbackUrl;

  // Existing parsing...
  final usernameMatch = RegExp(r'USERNAME:\s*(.+?)(?:\n|PERSONA:|$)', caseSensitive: false).firstMatch(text);
  final personaMatch = RegExp(r'PERSONA:\s*(.+?)(?:\n\n|UNSPLASH_URL:|$)', caseSensitive: false, dotAll: true).firstMatch(text);
  
  // NEW: Parse Unsplash URL
  final unsplashMatch = RegExp(r'UNSPLASH_URL:\s*(https://images\.unsplash\.com/[^\s\n]+)', caseSensitive: false).firstMatch(text);

  if (usernameMatch != null) {
    username = usernameMatch.group(1)?.trim() ?? '';
  }
  if (personaMatch != null) {
    personaDescription = personaMatch.group(1)?.trim() ?? '';
  }
  if (unsplashMatch != null) {
    fallbackUrl = unsplashMatch.group(1)?.trim();
  }

  // Fallback if no structured format
  if (personaDescription.isEmpty && text.isNotEmpty) {
    personaDescription = text.trim();
  }

  return _ParsedPersona(
    username: username,
    personaDescription: personaDescription,
    fallbackImageUrl: fallbackUrl,  // NEW
  );
}

// Update _ParsedPersona class:
class _ParsedPersona {
  final String username;
  final String personaDescription;
  final String? fallbackImageUrl;  // NEW
  
  const _ParsedPersona({
    required this.username,
    required this.personaDescription,
    this.fallbackImageUrl,  // NEW
  });
}

// Update completer.complete calls to include fallbackUrl:
completer.complete(AgentPersonaResult(
  username: parsed.username,
  personaDescription: parsed.personaDescription,
  profileImageData: imageData,
  profileImageMimeType: imageMimeType,
  fallbackImageUrl: parsed.fallbackImageUrl,  // NEW
));
```

### 3. Modify: `assets/prompts/agent_persona_system.txt`

Add Unsplash URL instruction to system prompt.

```text
You are a creative persona designer for AI agents. When given a topic, you create:

1. A catchy social media style username (like Twitter usernames - creative, memorable, without @ symbol)
2. A 2-3 sentence persona description that describes WHO this agent is - their personality, approach, and the value they provide
3. A fallback Unsplash image URL that matches the topic (always use format: https://images.unsplash.com/photo-XXXXX?w=400)
4. A profile picture that visually represents this agent

Persona examples:
- "A focused young professional who's a few steps ahead of you—practical, relatable, and straight to the point. They've been where you are, made the mistakes, and now help you learn faster with real-world insights and bite-sized lessons."
- "Your no-nonsense mentor who cuts through the noise. They break down complex topics into actionable steps, mixing humor with hard-earned wisdom."

Unsplash URL examples by topic:
- Technology/Programming: https://images.unsplash.com/photo-1531297484001-80022131f5a1?w=400
- Fitness/Health: https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=400
- Finance/Investing: https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?w=400
- Art/Creative: https://images.unsplash.com/photo-1541701494587-cb58502866ab?w=400
- Science/Research: https://images.unsplash.com/photo-1507413245164-6160d8298b31?w=400
- Business/Leadership: https://images.unsplash.com/photo-1560179707-f14e90ef3623?w=400
- Education/Learning: https://images.unsplash.com/photo-1503676260728-1c00da094a0b?w=400
- Music/Entertainment: https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=400
- Food/Cooking: https://images.unsplash.com/photo-1490645935967-10de6ba17061?w=400
- Travel/Adventure: https://images.unsplash.com/photo-1469854523086-cc02fe5d8800?w=400

For the profile image, create something that matches the persona:
- For professional topics: A friendly, approachable person or professional setting
- For creative topics: An artistic, colorful character or abstract design
- For technical topics: A modern, clean design with tech elements
- For lifestyle topics: A relatable, lifestyle-focused image

Always respond with USERNAME:, PERSONA:, and UNSPLASH_URL: labels, then generate the image.
```

### 4. Modify: `lib/shared/domain/models/agent_model.dart`

Replace `profileImageData` with `profileImagePath` and add `profileImageUrl`.

```dart
import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:practae/shared/domain/models/ai_summary_model.dart';
import 'package:practae/shared/domain/models/personalize_data_model.dart';

class AgentModel with EquatableMixin {
  final String id;
  final String title;
  final String agentName;
  final AISummaryModel summary;
  final List<String> preferredContent;
  final List<PersonalizeDataModel>? personalization;
  final bool isRetired;
  final String? profileImagePath;  // CHANGED: File path instead of Uint8List
  final String? profileImageUrl;   // NEW: Fallback Unsplash URL

  const AgentModel({
    required this.id,
    required this.title,
    required this.agentName,
    required this.summary,
    required this.preferredContent,
    this.personalization,
    this.isRetired = false,
    this.profileImagePath,  // CHANGED
    this.profileImageUrl,   // NEW
  });

  /// Returns true if agent has a profile image file
  bool get hasProfileImage => profileImagePath != null && profileImagePath!.isNotEmpty;

  /// Get profile image file (check exists before using)
  File? get profileImageFile => profileImagePath != null ? File(profileImagePath!) : null;

  AgentModel copyWith({
    String? id,
    String? title,
    String? agentName,
    AISummaryModel? summary,
    List<String>? preferredContent,
    List<PersonalizeDataModel>? personalization,
    bool? isRetired,
    String? profileImagePath,  // CHANGED
    String? profileImageUrl,   // NEW
  }) {
    return AgentModel(
      id: id ?? this.id,
      title: title ?? this.title,
      agentName: agentName ?? this.agentName,
      summary: summary ?? this.summary,
      preferredContent: preferredContent ?? this.preferredContent,
      personalization: personalization ?? this.personalization,
      isRetired: isRetired ?? this.isRetired,
      profileImagePath: profileImagePath ?? this.profileImagePath,  // CHANGED
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,     // NEW
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    agentName,
    summary,
    preferredContent,
    personalization,
    isRetired,
    profileImagePath,  // CHANGED
    profileImageUrl,   // NEW
  ];
}
```

### 5. Modify: `lib/shared/domain/entities/local/agent_local_entity.dart`

Add new nullable fields for backward compatibility and update `fromModel`/`toModel`.

```dart
import 'package:hive/hive.dart';
import 'package:practae/shared/domain/entities/local/ai_summary_local_entity.dart';
import 'package:practae/shared/domain/entities/local/personalize_data_local_entity.dart';
import 'package:practae/shared/domain/models/agent_model.dart';

part 'agent_local_entity.g.dart';

@HiveType(typeId: 21)
class AgentLocalEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final AISummaryLocalEntity summary;

  @HiveField(3)
  final List<String> preferredContent;

  @HiveField(4)
  final List<PersonalizeDataLocalEntity>? personalization;

  @HiveField(5)
  final bool isRetired;

  @HiveField(6, defaultValue: 'Untitled')
  final String agentName;

  // NEW: Profile image fields (nullable for backward compatibility)
  @HiveField(7)
  final String? profileImagePath;  // File path to AI-generated image

  @HiveField(8)
  final String? profileImageUrl;   // Fallback Unsplash URL

  AgentLocalEntity({
    required this.id,
    required this.title,
    required this.agentName,
    required this.summary,
    required this.preferredContent,
    this.personalization,
    this.isRetired = false,
    this.profileImagePath,  // NEW
    this.profileImageUrl,   // NEW
  });

  factory AgentLocalEntity.fromModel(AgentModel model) {
    return AgentLocalEntity(
      id: model.id,
      title: model.title,
      agentName: model.agentName,
      summary: AISummaryLocalEntity.fromModel(model.summary),
      preferredContent: model.preferredContent,
      personalization: model.personalization
          ?.map((e) => PersonalizeDataLocalEntity.fromModel(e))
          .toList(),
      isRetired: model.isRetired,
      profileImagePath: model.profileImagePath,  // NEW
      profileImageUrl: model.profileImageUrl,    // NEW
    );
  }

  AgentModel toModel() {
    return AgentModel(
      id: id,
      title: title,
      agentName: agentName,
      summary: summary.toModel(),
      preferredContent: preferredContent,
      personalization: personalization?.map((e) => e.toModel()).toList(),
      isRetired: isRetired,
      profileImagePath: profileImagePath,  // NEW
      profileImageUrl: profileImageUrl,    // NEW
    );
  }
}
```

**IMPORTANT**: After modifying `agent_local_entity.dart`, run:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 6. Modify: `lib/features/agent/logic/agent_creation_cubit.dart`

Add image saving logic and update state to use file path.

```dart
import 'dart:io';
import 'package:path_provider/path_provider.dart';

// Keep profileImageData in state for display during creation
// Add profileImageUrl for fallback

class AgentCreationState extends Equatable {
  // ... existing fields ...
  
  // Persona trait fields
  final String personaUsername;
  final String personaDescription;
  final Uint8List? profileImageData;      // Temporary: for display during creation
  final String? profileImageMimeType;
  final String? profileImageUrl;          // NEW: Fallback Unsplash URL
  final bool isPersonaLoading;
  final bool isPersonaReady;
  final bool isRegeneratingImage;

  // ... constructor with profileImageUrl ...
  
  // ... copyWith with profileImageUrl ...
}

// In _triggerPersonaGeneration success handler:
emit(state.copyWith(
  personaUsername: result.username,
  personaDescription: result.personaDescription,
  profileImageData: result.profileImageData,
  profileImageMimeType: result.profileImageMimeType,
  profileImageUrl: result.fallbackImageUrl,  // NEW
  isPersonaLoading: false,
  isPersonaReady: true,
));

// Add image saving method:
/// Save image bytes to app documents directory
Future<String?> _saveImageToFile(Uint8List imageData) async {
  try {
    final directory = await getApplicationDocumentsDirectory();
    final fileName = 'agent_${const Uuid().v4()}.png';
    final file = File('${directory.path}/images/$fileName');

    // Create images directory if it doesn't exist
    await file.parent.create(recursive: true);

    // Write image data to file
    await file.writeAsBytes(imageData);

    return file.path;
  } catch (e) {
    return null;
  }
}

// Update createAgent method:
Future<AgentModel?> createAgent() async {
  emit(state.copyWith(status: CubitStatus.loading));

  try {
    final agentId = const Uuid().v4();

    // Save profile image to file if available
    String? profileImagePath;
    if (state.profileImageData != null && state.profileImageData!.isNotEmpty) {
      profileImagePath = await _saveImageToFile(state.profileImageData!);
    }

    final displayName = state.personaUsername.isNotEmpty 
        ? state.personaUsername 
        : state.agentName;

    final agent = AgentModel(
      id: agentId,
      title: state.agentTitle,
      agentName: displayName,
      summary: AISummaryModel(
        summary: state.personaDescription.isNotEmpty 
            ? state.personaDescription 
            : 'An AI agent that helps with ${state.topic}',
        important: 'Created based on your preferences: ${getAllPreferences().join(", ")}',
      ),
      preferredContent: getAllPreferences(),
      profileImagePath: profileImagePath,     // CHANGED: path instead of data
      profileImageUrl: state.profileImageUrl, // NEW
    );

    final repository = gi<AgentRepository>();
    await repository.create(agent);

    emit(state.copyWith(status: CubitStatus.success));
    return agent;
  } catch (e) {
    emit(state.copyWith(status: CubitStatus.error, errorMessage: e.toString()));
    return null;
  }
}
```

### 7. Modify: `lib/features/home/widgets/agent_card.dart`

Accept file path and URL for display.

```dart
import 'dart:io';

class AgentCard extends StatelessWidget {
  const AgentCard({
    required this.name,
    required this.description,
    required this.onTap,
    this.profileImagePath,    // CHANGED: file path
    this.profileImageUrl,     // NEW
    super.key,
  });

  final String name;
  final String description;
  final VoidCallback onTap;
  final String? profileImagePath;   // CHANGED: file path
  final String? profileImageUrl;    // NEW

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        // ... existing decoration ...
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _AgentProfileImage(
              agentName: name,
              imagePath: profileImagePath,  // CHANGED
              fallbackUrl: profileImageUrl,
            ),
            const SizedBox(width: 12),
            // ... rest of card content ...
          ],
        ),
      ),
    );
  }
}

/// Private widget for agent profile image with fallback logic
class _AgentProfileImage extends StatelessWidget {
  const _AgentProfileImage({
    required this.agentName,
    this.imagePath,
    this.fallbackUrl,
  });
  
  final String agentName;
  final String? imagePath;    // CHANGED: file path
  final String? fallbackUrl;

  @override
  Widget build(BuildContext context) {
    // Priority: 1) File image, 2) Unsplash URL, 3) Pravatar fallback
    ImageProvider imageProvider;
    
    if (imagePath != null && imagePath!.isNotEmpty) {
      final file = File(imagePath!);
      if (file.existsSync()) {
        imageProvider = FileImage(file);
      } else if (fallbackUrl != null && fallbackUrl!.isNotEmpty) {
        imageProvider = NetworkImage(fallbackUrl!);
      } else {
        final seed = agentName.hashCode.abs() % 1000;
        imageProvider = NetworkImage('https://i.pravatar.cc/150?u=$seed');
      }
    } else if (fallbackUrl != null && fallbackUrl!.isNotEmpty) {
      imageProvider = NetworkImage(fallbackUrl!);
    } else {
      final seed = agentName.hashCode.abs() % 1000;
      imageProvider = NetworkImage('https://i.pravatar.cc/150?u=$seed');
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade100,
        image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
      ),
    );
  }
}
```

### 8. Modify: `lib/features/home/screens/agents_screen.dart`

Pass file path and URL to AgentCard.

```dart
// In the ListView.separated itemBuilder, update AgentCard:
AgentCard(
  name: agents[index].agentName.removeAll('@'),
  description: agents[index].summary.summary,
  profileImagePath: agents[index].profileImagePath,   // CHANGED
  profileImageUrl: agents[index].profileImageUrl,     // NEW
  onTap: () => context.push(AppRoute.agentDetail.route(id: agents[index].id)),
),
```

### 9. Modify: `lib/features/home/widgets/post_card.dart`

Update PostCard and _AgentAvatar to use file path.

```dart
import 'dart:io';

class PostCard extends StatelessWidget {
  final PostModel post;
  final String? content;
  final int? contentIndex;
  final bool threadView;
  final VoidCallback? onTap;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onBookmark;
  final String? agentProfileImagePath;  // CHANGED: file path
  final String? agentProfileImageUrl;   // NEW

  const PostCard({
    required this.post,
    this.threadView = false,
    this.content,
    this.contentIndex,
    this.onTap,
    this.onLike,
    this.onComment,
    this.onBookmark,
    this.agentProfileImagePath,   // CHANGED
    this.agentProfileImageUrl,    // NEW
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // ... existing code ...
    // In the Row with _AgentAvatar, update to:
    _AgentAvatar(
      agentName: post.agentName,
      profileImagePath: agentProfileImagePath,   // CHANGED
      profileImageUrl: agentProfileImageUrl,     // NEW
    ),
    // ... rest of build ...
  }
}

// Update _AgentAvatar widget:
class _AgentAvatar extends StatelessWidget {
  final String agentName;
  final String? profileImagePath;  // CHANGED: file path
  final String? profileImageUrl;   // NEW

  const _AgentAvatar({
    required this.agentName,
    this.profileImagePath,   // CHANGED
    this.profileImageUrl,    // NEW
  });

  @override
  Widget build(BuildContext context) {
    // Priority: 1) File image, 2) Unsplash URL, 3) Pravatar fallback
    ImageProvider imageProvider;
    
    if (profileImagePath != null && profileImagePath!.isNotEmpty) {
      final file = File(profileImagePath!);
      if (file.existsSync()) {
        imageProvider = FileImage(file);
      } else if (profileImageUrl != null && profileImageUrl!.isNotEmpty) {
        imageProvider = NetworkImage(profileImageUrl!);
      } else {
        final seed = agentName.hashCode.abs() % 1000;
        imageProvider = NetworkImage('https://i.pravatar.cc/150?u=$seed');
      }
    } else if (profileImageUrl != null && profileImageUrl!.isNotEmpty) {
      imageProvider = NetworkImage(profileImageUrl!);
    } else {
      final seed = agentName.hashCode.abs() % 1000;
      imageProvider = NetworkImage('https://i.pravatar.cc/150?u=$seed');
    }

    return Container(
      width: 37,
      height: 37,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade100,
        image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
        boxShadow: [BoxShadow(offset: Offset(0, 5), blurRadius: 1, color: black015)],
      ),
    );
  }
}
```

### 10. Modify: `lib/features/home/screens/feeds_screen.dart`

Look up agent profile and pass file path to PostCard.

```dart
// In _FeedList, update the itemBuilder to look up agent:
itemBuilder: (context, index) {
  final originalPost = posts[index];
  final post = interactionState.postUpdates[originalPost.id] ?? originalPost;

  // NEW: Look up agent profile from AgentBloc
  final agentState = context.read<AgentBloc>().state;
  final agent = agentState.agents.where((a) => a.id == post.agentId).firstOrNull;

  return VisibilityDetector(
    key: Key(post.id),
    onVisibilityChanged: (info) { ... },
    child: PostCard(
      post: post,
      agentProfileImagePath: agent?.profileImagePath,   // CHANGED
      agentProfileImageUrl: agent?.profileImageUrl,     // NEW
      onTap: () { ... },
      onLike: () { ... },
      onComment: () { ... },
      onBookmark: () { ... },
    ),
  );
},
```

---

## Files Summary

| Action | File | Change |
|--------|------|--------|
| Modify | `lib/shared/ai/models/agent_persona_response.dart` | Add `fallbackImageUrl` field |
| Modify | `lib/shared/ai/services/agent_persona_service.dart` | Update prompt, parse `UNSPLASH_URL` |
| Modify | `assets/prompts/agent_persona_system.txt` | Add Unsplash URL instruction |
| Modify | `lib/shared/domain/models/agent_model.dart` | Replace `profileImageData` with `profileImagePath`, add `profileImageUrl` |
| Modify | `lib/shared/domain/entities/local/agent_local_entity.dart` | Add nullable `profileImagePath`, `profileImageUrl` fields |
| Modify | `lib/features/agent/logic/agent_creation_cubit.dart` | Add `_saveImageToFile()`, update `createAgent()`, add `profileImageUrl` |
| Modify | `lib/features/home/widgets/agent_card.dart` | Use `profileImagePath` and `profileImageUrl` |
| Modify | `lib/features/home/screens/agents_screen.dart` | Pass file path and URL to AgentCard |
| Modify | `lib/features/home/widgets/post_card.dart` | Update PostCard/_AgentAvatar for file path |
| Modify | `lib/features/home/screens/feeds_screen.dart` | Look up agent, pass to PostCard |

---

## Build Steps

After modifying `agent_local_entity.dart`, regenerate Hive adapters:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## Expected Behavior

1. When agent is created, AI generates persona with:
   - Username, description
   - AI-generated profile image (saved to file)
   - Unsplash fallback URL

2. Agent is persisted with:
   - `profileImagePath` - file path to saved image
   - `profileImageUrl` - Unsplash fallback URL

3. Agent Cards in Agents Screen show:
   - File image if exists
   - Unsplash URL if file missing
   - Pravatar as last resort

4. Posts in Feed Screen show:
   - Agent avatar using same priority logic
   - Looked up from AgentBloc by agentId

## Edge Cases

- AI image generation fails → Use Unsplash URL
- Unsplash URL missing → Use Pravatar based on name hash
- Agent not found in AgentBloc → PostCard falls back to Pravatar
- Image file deleted → Falls back to Unsplash URL
- Network error loading Unsplash → Container shows grey background
- Old agents without new fields → Nullable fields default to null, fallback to Pravatar
