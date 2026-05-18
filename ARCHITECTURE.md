# Flutter Project Architecture

This document outlines the architecture and coding guidelines for the Flutter project, following Clean Architecture principles and the BLoC pattern.

## Project Overview
- **Name**: [Your Project Name]
- **Architecture**: Clean Architecture with BLoC Pattern
- **Objective**: Build a scalable, maintainable, and testable Flutter application.

## Project Structure

```
lib/
├── main_development.dart  # Development entry point
├── main_staging.dart      # Staging entry point
├── main_production.dart   # Production entry point
├── bootstrap.dart         # Technical bootstrap (libs init)
├── l10n/                 # Localizations
├── core/                 # Shared utilities and base classes
└── feature_name/         # Feature-based modules
    ├── data/             # Data layer
    ├── domain/           # Domain layer
    ├── presentation/     # Presentation layer (BLoC/Cubit, widgets)
    └── feature_name.dart # Feature entry point
```

## BLoC Pattern Directives

### State Management
- Use `flutter_bloc` for state management.
- Prefer **Cubits** over Blocs whenever possible for simplicity.
- Define Cubit/BLoC classes for each feature.

### UI Integration
- Use `BlocProvider` or `MultiBlocProvider` to provide Cubit/BLoC instances.
- Use `BuildContext` extensions (`context.select` and `context.read`) for accessing Cubit/BLoC instances.
- Use `BlocConsumer` when needing to react to BLoC state changes without rebuilding the Widget.

## Dependency Management
- Use `RepositoryProvider` or `MultiRepositoryProvider` for dependency management.
- Keep dependency management simple and avoid over-engineering.

## Implementation Guidelines
- Follow the **dependency rule**: Inner layers (Domain) should not depend on outer layers (Presentation or Data).
- Keep business logic in the **Domain Layer** and UI logic in the **Presentation Layer**.
- Use **Cubits** for simpler state management and **Blocs** for more complex scenarios.

## Example Workflow
1. **UI Interaction**: User triggers an event (e.g., button click).
2. **Cubit/BLoC Processing**: Cubit/BLoC processes the event and emits a new state.
3. **UI Update**: UI reacts to state changes using `BlocConsumer` without unnecessary rebuilds.

## Additional Notes
- Ensure that each feature is self-contained and follows the same structure.
- Use `bootstrap.dart` for initializing libraries and setting up the app environment.
- Localizations should be managed in the `l10n/` directory.
