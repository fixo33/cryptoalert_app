# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

TradeVigil is a Flutter cryptocurrency alert application that allows users to create, manage, and receive notifications for crypto price alerts. The app supports multiple notification methods (email, push, social platforms) and includes subscription-based premium features.

**App Name:** TradeVigil (package name: `tradevigil`)
**Current Version:** 1.0.7+15

## Development Commands

### Core Commands
- **Run app in debug mode:** `flutter run`
- **Build for release (Android):** `flutter build apk --release`
- **Build for release (iOS):** `flutter build ios --release`
- **Run tests:** `flutter test`
- **Analyze code:** `flutter analyze`
- **Get dependencies:** `flutter pub get`
- **Clean build:** `flutter clean && flutter pub get`

### Asset and Icon Management
- **Generate launcher icons:** `flutter pub run flutter_launcher_icons:main`
- **Generate native splash:** `flutter pub run flutter_native_splash:create`

### Platform-Specific Development
- **Run on specific device:** `flutter run -d <device_id>`
- **List available devices:** `flutter devices`

## Architecture Overview

### Clean Architecture Implementation
The project follows Clean Architecture principles with clear separation of concerns:

```
lib/
├── core/                    # Shared infrastructure
│   ├── di/                  # Dependency injection (GetIt)
│   ├── network/             # Dio HTTP client, error handling
│   ├── routes/              # App routing configuration
│   ├── service/             # Core services (Firebase, Ads, Subscriptions)
│   ├── theme/               # App theming and styles
│   ├── utils/               # Utilities and helpers
│   └── widgets/             # Reusable UI components
├── features/                # Feature-based modules
│   ├── auth/                # Authentication (login/signup)
│   ├── alerts/              # Alert management
│   ├── alert_history/       # Alert history tracking
│   ├── settings/            # User settings and notifications
│   ├── subscriptions/       # Premium subscription handling
│   ├── plans/               # Subscription plan management
│   └── [other features]/
├── shared/                  # Shared domain entities and utilities
└── data/                    # Shared data models
```

### Key Architectural Components

#### Dependency Injection
- Uses **GetIt** (`lib/core/di/injector.dart`) as service locator
- Each feature has its own injection file (e.g., `auth_injections.dart`)
- All dependencies registered in `setupDependencies()` function

#### State Management
- **Flutter BLoC** for state management
- Each feature typically has its own BLoC with events, states, and business logic
- BLoCs are registered in `MultiBlocProvider` in `main.dart`

#### Network Layer
- **Dio** HTTP client with custom interceptors
- Token-based authentication with automatic refresh
- Centralized error handling in `lib/core/network/error/`
- API endpoints defined in feature-specific data sources

#### Navigation
- Custom `NavigatorService` for programmatic navigation
- Route definitions in `lib/core/routes/app_routes.dart`
- Modal bottom sheets for settings and menu

## Key Features and Integrations

### Firebase Integration
- Push notifications via FCM
- User authentication support
- Token registration for device targeting

### Google Services
- Google Sign-In authentication
- Google Mobile Ads integration
- Native splash screen support

### In-App Purchases
- Subscription management using `in_app_purchase`
- Platform-specific handling (Android/iOS)
- Purchase restoration functionality

### Notifications
- Local notifications (`flutter_local_notifications`)
- Multiple notification channels (email, push, webhooks, social)
- Test notification functionality

## Environment Configuration

### Environment Files
- Environment configurations are in `lib/environments/`
- Template file: `lib/environments/environment.template.dart`
- Actual environment files are gitignored for security

### Sensitive Files
- `google-services.json` is gitignored
- Firebase configuration must be added manually for development

## Development Workflow

### Adding New Features
1. Create feature directory in `lib/features/`
2. Follow Clean Architecture: `data/`, `domain/`, `presentation/`
3. Create injection file for dependencies
4. Register in main injector (`lib/core/di/injector.dart`)
5. Add BLoC providers to `main.dart` if needed

### State Management Pattern
- Events trigger business logic in BLoC
- States represent different UI states (loading, success, error)
- Use `BlocBuilder` and `BlocListener` for UI updates

### API Integration
- Create abstract API interface in `data/data_sources/`
- Implement concrete API class
- Create repository implementation
- Define use cases in `domain/usecases/`

## Testing Strategy

### Test Structure
- Unit tests for business logic (use cases, BLoCs)
- Widget tests for UI components
- Integration tests for critical user flows
- Use `mockito` for mocking dependencies

### Coverage
- Test coverage reporting via `test_cov_console` package
- Aim for high coverage on business logic and critical paths

## UI/UX Implementation

### Theme System
- Custom theme in `lib/core/theme/app_theme.dart`
- Dark/light theme support with system preference detection
- Futuristic design with cyan accent colors and gradients

### Responsive Design
- Uses `flutter_screenutil` for responsive layouts
- Custom widgets in `lib/core/widgets/` for consistency
- Bottom navigation with floating action button design

### Key UI Components
- `FuturisticBackground`: App-wide background gradient
- `MainScaffold`: Standard scaffold wrapper
- Custom form fields, buttons, and dialogs
- Shimmer loading effects for better UX

## Performance Considerations

### Optimization Features
- Cached network images
- Pull-to-refresh functionality
- Pagination for large data sets
- Lazy loading of dependencies
- Ad management with controlled display frequency

### Memory Management
- Proper disposal of BLoCs and controllers
- Image caching with size limits
- Background app state handling for subscription refresh