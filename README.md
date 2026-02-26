# Task Manager App

A production-ready Flutter task management application showcasing clean architecture, modern UI design, and robust state management.

## Key Features

* **Authentication**: Simulated JWT-based login and registration using custom Dio interceptors.
* **Task Management**: Create, read, update, and delete tasks. Includes pull-to-refresh for the task list.
* **Modern UI**: Material 3 design, custom premium typography using Google Fonts, and smooth micro-animations on list elements using `flutter_animate`.
* **Dark Mode**: Fully supported natively across the entire app.
* **State Management**: Scalable and robust state management using `flutter_riverpod` and GoRouter for declarative routing.
* **Local Storage**: Secure storage integration for JWT tokens via `flutter_secure_storage`.

## Architecture & Choices

* **Feature-first Clean Architecture**: The project is split into `/core` (theme, routing, network) and feature folders (`/auth`, `/tasks`). Each feature contains its own Domain, Data Repository, and Presentation layers.
* **Riverpod Generator**: Used for strict, typed, and boilerplate-free state injection.
* **Dio Mock Interceptor**: Instead of relying on a flaky free public API, the app uses a custom Dio Interceptor to trap network requests (`/login`, `/tasks`, etc.) and simulate realistic network latency and JSON responses. This effectively showcases HTTP client proficiency while keeping the project 100% reliable for demonstration.
* **GoRouter & Route Guards**: Secured navigation. Users are redirected seamlessly based on their synchronous and asynchronous authentication state.

## Setup Instructions

1. **Clone** the repository.
2. Run `flutter pub get`.
3. If modifying generated files, run:
   ```bash
   dart run build_runner build -d
   ```
4. Run the application:
   ```bash
   flutter run
   ```

## Note on Testing
Unit tests are implemented under the `test/` directory. Note that if your project path contains a single quote (`'`), `flutter test` may fail due to a known Flutter CLI path interpolation bug.

## Deployment
The release APK is generated and available in `build/app/outputs/flutter-apk/app-release.apk`.
