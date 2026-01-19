# Sunrise CRM Flutter App - Claude Code Context

## Project Overview
A comprehensive CRM mobile application for Sunrise Properties real estate company built with Flutter using Clean Architecture and BLoC pattern.

## Tech Stack
- **Framework**: Flutter 3.x
- **State Management**: flutter_bloc (BLoC pattern)
- **Architecture**: Clean Architecture (data, domain, presentation layers)
- **Dependency Injection**: GetIt
- **Navigation**: GoRouter
- **Local Storage**: SharedPreferences, flutter_secure_storage
- **API Client**: Dio with interceptors

## Project Structure
```
lib/
├── core/                    # Core utilities, theme, constants
│   ├── constants/           # API constants, app strings
│   ├── network/             # API client, interceptors
│   ├── theme/               # App theme (Poppins font)
│   └── utils/               # Helpers, formatters
├── features/                # Feature modules (Clean Architecture)
│   ├── auth/                # Authentication (login, biometric)
│   ├── dashboard/           # Main dashboard
│   ├── leads/               # Lead management
│   ├── activities/          # Activity logging (calls, visits)
│   ├── followups/           # Follow-up management
│   ├── attendance/          # Check-in/out with GPS
│   ├── leaves/              # Leave management
│   ├── reports/             # Analytics & reports
│   ├── notifications/       # Push & in-app notifications
│   ├── users/               # User management
│   ├── finance/             # Salary & expenses
│   ├── cold_calling/        # Cold calling data
│   ├── societies/           # Society management
│   └── settings/            # App settings
├── services/                # App services
│   ├── biometric_service.dart
│   ├── image_picker_service.dart
│   ├── local_notification_service.dart
│   └── onesignal_service.dart
└── injection_container.dart # DI setup
```

## Backend API
- **Production**: https://sunrisepro.in/app/api
- **Local Dev**: http://localhost/sunriseprowesite/app/api
- **Config**: `lib/core/constants/api_constants.dart`

## Key Files
- `lib/main.dart` - App entry point
- `lib/injection_container.dart` - Dependency injection setup
- `lib/core/theme/app_theme.dart` - Theme configuration (Poppins font)
- `lib/core/network/api_client.dart` - Dio HTTP client
- `lib/core/constants/api_constants.dart` - API endpoints

## Features Implemented
1. Authentication (email/password + biometric)
2. Dashboard with stats
3. Lead management (CRUD, pipeline, assignment)
4. Activity logging (calls, WhatsApp, SMS, site visits with photos)
5. Follow-up scheduling
6. Attendance (GPS check-in/out)
7. Leave management
8. Reports & analytics
9. Push notifications (OneSignal - Android)
10. In-app notifications with bell icon
11. User management
12. Cold calling data
13. Society management
14. Finance (salary, expenses)

## Build Commands
```bash
# Debug APK
flutter build apk --debug

# Release APK (smaller, optimized)
flutter build apk --release --split-per-abi

# Install on connected device
adb install -r build/app/outputs/flutter-apk/app-debug.apk

# Run tests
flutter test
```

## Test Credentials
- **Phone**: 6262727206
- **Password**: 9996408126
- **User**: Saurabh (ADMIN role)

## Recent Changes (Jan 2026)
- Added NotificationBell widget to dashboard
- Implemented BiometricService for fingerprint login
- Added ImagePickerService for site visit photos
- Configured GoogleFonts.poppins() for typography
- Fixed local notification scheduling
- Enabled core library desugaring for Android

## Known Issues
- 11 failing tests (need biometricService mock updates)
- Debug APK is ~175MB (release APK will be ~30-50MB)

## Related Projects
- **PHP Backend**: C:\xampp\htdocs\sunriseprowesite\app\api
- **Web App**: C:\Users\syada\OneDrive\Desktop\sunriseprowesite\app
