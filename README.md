# Matcha & Strawberry

A cozy Flutter planner with time-blocked tasks, gentle wellness check-ins, daily habits, and an AI scheduling companion. The app uses Supabase for accounts and persistence, Gemini through a Supabase Edge Function for schedule proposals, and local notifications for task reminders.

## Features

- Daily planner, task inbox, and scheduled time blocks
- Mood and energy check-ins, hydration tracking, and daily habits
- AI-generated schedule proposals that you review before applying
- Speech-to-text requests and text-to-speech companion replies
- Local notifications for scheduled tasks
- Offline preview mode when Supabase is not configured

## Run locally

Install Flutter and the Android development tools, then run:

```bash
flutter pub get
cp env.example.json env.json
```

Edit `env.json` with your Supabase project URL and anon/publishable key, then launch:

```bash
flutter run --dart-define-from-file=env.json
```

Without `env.json`, the app opens in offline preview mode. Preview data is stored in memory and is lost when the app restarts.

## Supabase setup

Follow the [Supabase setup guide](supabase/README.md) to create the database, run migrations, and deploy the `plan-schedule` Edge Function. Keep the Gemini API key in Supabase secrets; never put it in the Flutter app or `env.json`.

## Test and analyze

```bash
flutter analyze
flutter test
```

## Build Android

Release builds require the upload keystore and local `android/key.properties` configured for signing. Keep the keystore and passwords private; both `android/key.properties` and local environment files are git-ignored.

Build a signed APK for direct installation or sharing:

```bash
flutter build apk --release --dart-define-from-file=env.json
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

Build an Android App Bundle for Google Play:

```bash
flutter build appbundle --release --dart-define-from-file=env.json
```

The app bundle is written to `build/app/outputs/bundle/release/app-release.aab`. For Google Play, upload the AAB; for direct Android installation, share the APK.

The launcher icon source image is [`assets/app_icon.png`](assets/app_icon.png).
