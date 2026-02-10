# Practae

An AI-powered personalized learning app built with Flutter. Practae creates intelligent learning agents that adapt to your goals, preferences, and learning style, delivering bite-sized educational content through a social media-inspired feed.

## Features

- **AI Learning Agents**: Create personalized learning agents for any skill or subject
- **Adaptive Content**: AI-generated content tailored to your level, goals, and preferred learning style
- **Social Feed**: Consume learning content in a familiar, scrollable feed format
- **Interactive Chat**: Ask questions and have conversations with your learning agents
- **Multi-Platform**: Runs on iOS, Android, macOS, Linux, Windows, and Web
- **Offline Support**: Local storage with Hive for offline access
- **Authentication**: Sign in with Google or Apple

## Tech Stack

- **Framework**: Flutter (Dart SDK ^3.9.2)
- **State Management**: flutter_bloc
- **Navigation**: go_router
- **Dependency Injection**: get_it + injectable
- **Local Storage**: Hive
- **Backend**: Firebase (Auth, Firebase AI)
- **AI**: Google Gemini (via Firebase AI)

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.9.2 or higher)
- [Dart SDK](https://dart.dev/get-dart) (comes with Flutter)
- [Firebase CLI](https://firebase.google.com/docs/cli) (for Firebase setup)
- Xcode (for iOS/macOS development)
- Android Studio (for Android development)

## Getting Started

### 1. Clone the Repository

```bash
git clone <repository-url>
cd practae
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Generate Code

This project uses code generation for dependency injection and Hive adapters:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 4. Firebase Setup

The project uses Firebase for authentication and AI features. You'll need to:

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com)
2. Enable Authentication (Google Sign-In, Apple Sign-In)
3. Enable Firebase AI (Gemini)
4. Download and configure platform-specific files:
   - `ios/Runner/GoogleService-Info.plist` for iOS
   - `android/app/google-services.json` for Android
   - Update `lib/firebase_options.dart` using FlutterFire CLI:
   
   ```bash
   flutterfire configure
   ```

### 5. Run the App

```bash
# Run on default device
flutter run

# Run on specific platform
flutter run -d ios
flutter run -d android
flutter run -d macos
flutter run -d chrome  # web
```

## Project Structure

```
lib/
├── main.dart              # App entry point
├── di.dart                # Dependency injection setup
├── firebase_options.dart  # Firebase configuration
├── app/                   # App-level configuration
├── components/            # Reusable UI components
├── constants/             # App constants
├── enums/                 # Enumerations
├── features/              # Feature modules
│   ├── agent/             # Learning agent management
│   ├── auth/              # Authentication
│   ├── chat/              # Chat with agents
│   ├── home/              # Home feed
│   ├── onboarding/        # User onboarding
│   └── practae/           # Practae content
├── routing/               # Navigation configuration
├── shared/                # Shared services and utilities
├── utils/                 # Utility functions
└── widgets/               # Common widgets

assets/
├── fonts/                 # Custom fonts (Poppins, Inter)
├── icons/                 # App icons
├── images/                # Image assets
└── prompts/               # AI system prompts
```

## Development

### Running Tests

```bash
flutter test
```

### Code Generation (watch mode)

```bash
dart run build_runner watch --delete-conflicting-outputs
```

### Linting

```bash
flutter analyze
```

## License

This project is proprietary. All rights reserved.
