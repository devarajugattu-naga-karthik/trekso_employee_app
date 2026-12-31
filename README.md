# trekso_employee_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## API configuration

All backend settings live in `lib/config/api_config.dart`:

| Setting | Value |
|---|---|
| Default base URL | `http://10.0.2.2:8000/api/v1` (Android emulator → host `localhost:8000`) |
| Endpoints | `POST /login` (public); `POST /logout`, `GET /profile` and role dashboards (Sanctum protected) |
| Default headers | `Accept: application/json`, `Content-Type: application/json` |
| Protected header | `Authorization: Bearer <token>` (added automatically by `ApiService`) |

The Laravel backend has no public `/register` route; employee accounts are
created by admins via `POST /api/v1/admin/employees`.

Change the target without editing any screen:

```powershell
# Android emulator -> Laravel on the development machine (default)
flutter run

# Physical Android device on the same Wi-Fi (use the PC's LAN IP)
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/v1

# Deployed test API (HTTPS)
flutter run --dart-define=API_BASE_URL=https://test-api.example.com/api/v1
```

For a physical device, start Laravel with
`php artisan serve --host=0.0.0.0 --port=8000` and allow port 8000 through the
firewall. Android debug builds allow cleartext HTTP for local development
(`android/app/src/debug/AndroidManifest.xml`); release builds should use HTTPS.

Auth tokens are stored securely with `flutter_secure_storage` via
`lib/services/auth_storage_service.dart` (`saveToken`, `getToken`,
`clearToken`, key `access_token`). Tokens are never logged, hardcoded, or
committed to the repository; passwords are never stored after login; logout
always clears the token; and a missing or malformed token is treated as an
unauthenticated state.
