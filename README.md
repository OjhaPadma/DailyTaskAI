# DailyTaskAI

AI-native productivity app that helps you define goals, break them into actionable tasks, and receive intelligent schedule recommendations.

> Plan smarter. Achieve more. Let AI optimize your day.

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
