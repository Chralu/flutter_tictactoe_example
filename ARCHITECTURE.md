# TicTacToe Project Architecture

This document outlines the architecture and coding guidelines for the project, following Clean Architecture principles and the BLoC pattern.

## Project Overview
- **Architecture**: Clean Architecture with BLoC Pattern
- **Objective**: Build a scalable, maintainable, and testable Flutter application.

## Project Structure

```
lib/
├── main_development.dart   # Development entry point
├── main_staging.dart       # Staging entry point
├── main_production.dart    # Production entry point
├── bootstrap.dart          # Technical bootstrap (libs init)
├── l10n/                   # Localizations
└── core/                   # Shared utilities and base classes
    ├── domain/             # Domain layer
    ├── infrastructure/     # Infrastructure layer
    ├── presentation/       # Presentation layer / UI
    ├── utils/              # Base language utilities
    └── core.dart           # Core entry point
└── feature_name/           # Feature-based modules
    ├── cubit/              # Business logic layer
    ├── domain/             # Domain layer
    ├── infrastructure/     # Infrastructure layer
    ├── presentation/       # Presentation layer / UI
    └── feature_name.dart   # Feature entry point
```

## BLoC Pattern Directives
### State Management
- Use `flutter_bloc` for state management (and business logic when not shared between features).
- Prefer **Cubits** over Blocs whenever possible for simplicity.

### UI Integration
- Use `BlocProvider` or `MultiBlocProvider` to provide Cubit/BLoC instances.
- Use `BuildContext` extensions (`context.select` and `context.read`) for accessing Cubit/BLoC instances.
- Use `BlocConsumer` when needing to react to BLoC state changes without rebuilding the Widget.

## Dependency Management
- Use `GetIt` for dependency management.
