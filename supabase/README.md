# Supabase Setup Guide

## 1. Create Your Supabase Project
1. Sign in at [supabase.com](https://supabase.com) and create a new project.
2. Open **SQL Editor** in your Supabase Dashboard.
3. Run [`001_initial_schema.sql`](migrations/001_initial_schema.sql), [`002_apply_ai_schedule_proposal.sql`](migrations/002_apply_ai_schedule_proposal.sql), and [`003_expand_mood_tags.sql`](migrations/003_expand_mood_tags.sql), in the SQL Editor.

## 2. Configure Local Environment Variables
1. Copy `env.example.json` in the project root to `env.json` (git-ignored).
2. Fill in your **Project URL** and **Anon / Publishable Key** from **Project Settings -> API**:

```json
{
  "SUPABASE_URL": "https://your-project-ref.supabase.co",
  "SUPABASE_ANON_KEY": "your-anon-key"
}
```

3. Run the app on Android with:

```bash
flutter run --dart-define-from-file=env.json
```

> **Tip:** If you run `flutter run` without `env.json`, the app will still launch in **Offline Preview Mode** so you can explore the onboarding and UI shell immediately.

## 3. Deploy the AI Scheduling Function

Phase 4 uses a Gemini API key stored in Supabase, never in the Flutter app. Create an API key in Google AI Studio, then install and sign in to the Supabase CLI, link this project, and deploy the function:

```bash
supabase link --project-ref YOUR_PROJECT_REF
supabase secrets set GEMINI_API_KEY=your_gemini_api_key
supabase secrets set GEMINI_MODEL=gemini-3.8-flash
supabase functions deploy plan-schedule
```

Run all SQL migrations in order. `001_initial_schema.sql` creates the persistent tables. `002_apply_ai_schedule_proposal.sql` adds the transactional function that applies an approved proposal. `003_expand_mood_tags.sql` enables the expanded wellness check-in emotions on an existing project.

The planner retries temporary Gemini service and rate-limit errors up to two times, then returns a retry-friendly message. Redeploy `plan-schedule` after changing its implementation for these changes to take effect.

Launch the app with the configured environment file:

```bash
flutter run --dart-define-from-file=env.json
```

The app uses temporary in-memory preview repositories whenever those launch-time credentials are missing. Preview tasks, wellness check-ins, habits, and accounts disappear when the app restarts.
