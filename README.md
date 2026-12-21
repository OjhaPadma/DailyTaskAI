# DailyTaskAI

AI-native productivity app that helps you define goals, break them into actionable tasks, and receive intelligent schedule recommendations.

> Plan smarter. Achieve more. Let AI optimize your day.

[![CI](https://github.com/OjhaPadma/DailyTaskAI/actions/workflows/ci.yml/badge.svg)](https://github.com/OjhaPadma/DailyTaskAI/actions/workflows/ci.yml) ![Flutter](https://img.shields.io/badge/Flutter-Dart-02569B?logo=flutter) ![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)

## Status: in progress

**Built so far**
- Clean Architecture layers (`domain` / `data` / `presentation`) with use cases for every auth action
- Supabase authentication: email and password, Google and Sign in with Apple, with row-level security on user profiles
- Riverpod state (code-generated providers) and GoRouter with an auth-aware redirect
- Navigation shell with task list, add-task and completed screens (placeholders until task storage lands)
- Widget tests for the login and redirect flow, run in GitHub Actions CI

**Next milestones**
- Task creation and editing with local persistence (ObjectBox)
- AI goal breakdown and schedule suggestions through a Supabase Edge Function, so no AI provider keys ship in the app

## Tech stack

| Layer | Choice |
| --- | --- |
| UI | Flutter, Material 3 |
| State | Riverpod (`riverpod_annotation`) |
| Navigation | GoRouter |
| Backend | Supabase (Auth, Postgres with RLS, Edge Functions planned) |
| CI | GitHub Actions: analyze and test |

## Run on Android / iOS

Do **not** commit secrets. The Flutter client only needs the Supabase **project URL** and **anon** key (RLS must be enabled). Never put the `service_role` key in the app.

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs

flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

Optional native Google Sign-In (Web client ID from Google Cloud):

```bash
--dart-define=GOOGLE_SERVER_CLIENT_ID=YOUR_WEB_CLIENT_ID.apps.googleusercontent.com
```

If `GOOGLE_SERVER_CLIENT_ID` is omitted, Google uses the Supabase OAuth browser flow and returns via `io.supabase.dailytaskai://login-callback/`.

### Supabase

1. Create a project and run `supabase/migrations/` (or `supabase db push`).
2. Auth providers: Email, Google, Apple.
3. Redirect URLs: `io.supabase.dailytaskai://login-callback/`

### Android OAuth

- Package / `applicationId`: `com.example.daily_task_ai` (replace before Play Store).
- Debug SHA-1:

```bash
keytool -list -v -alias androiddebugkey \
  -keystore ~/.android/debug.keystore -storepass android -keypass android
```

Add that SHA-1 to the Google Cloud Android OAuth client, then to the Supabase Google provider.

### iOS OAuth

- Bundle ID: `com.example.dailyTaskAi`
- URL scheme `io.supabase.dailytaskai` is in `Info.plist`.
- In Xcode: **Signing & Capabilities → Sign in with Apple** (entitlements file is `ios/Runner/Runner.entitlements`).

## Architecture

Clean Architecture (`domain` / `data` / `presentation`) with Riverpod and GoRouter. Local storage is an in-memory stub until ObjectBox (Milestone 3). AI calls will go through a Supabase Edge Function (Milestone 4) — no provider API keys in the client.

## License

MIT. See [LICENSE](LICENSE).
