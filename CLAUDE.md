# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

KockKock is a Flutter web application using Riverpod for state management and Firebase for backend services (auth, Firestore, storage, etc.).

## Common Commands

```bash
# Run on web (Chrome)
flutter run -d chrome

# Run all tests
flutter test

# Run a single test file
flutter test test/path/to/test_file_test.dart

# Production build
flutter build web

# Static analysis (linting)
flutter analyze

# Format code
dart format .

# Code generation (Riverpod, Freezed, JSON serializable, etc.)
dart run build_runner build --delete-conflicting-outputs

# Watch mode for code generation
dart run build_runner watch --delete-conflicting-outputs

# Firebase CLI setup
flutterfire configure
```

## Architecture

### Folder Structure (feature-first)

```
lib/
  core/           # Shared utilities, constants, theme, routing
  features/       # Feature modules (each with its own models, providers, screens, widgets)
  services/       # Firebase and other service wrappers
  main.dart       # App entry point with Firebase init and ProviderScope
```

### State Management — Riverpod

- Use `@riverpod` annotations with code generation (`riverpod_generator`)
- Providers live inside their feature folder (e.g., `features/auth/providers/`)
- Use `AsyncNotifier` / `Notifier` for stateful logic, plain `@riverpod` functions for derived/computed state
- Always wrap the app root in `ProviderScope`

### Firebase

- Initialize Firebase in `main.dart` before `runApp()`
- Wrap Firebase calls in a service layer under `lib/services/` (e.g., `auth_service.dart`, `firestore_service.dart`)
- Access services through Riverpod providers, not directly from widgets
