-- Matcha & Strawberry — Initial PostgreSQL Schema & Row Level Security
-- Run this script in your Supabase Dashboard -> SQL Editor (or via Supabase CLI).

-- Enable UUID generation helper
create extension if not exists pgcrypto;

-- -----------------------------------------------------------------------------
-- Helper trigger function: automatically keeps `updated_at` current
-- -----------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- -----------------------------------------------------------------------------
-- 1. User Profiles (1:1 with auth.users)
-- -----------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  companion_mascot text not null default 'matcha'
    check (companion_mascot in ('matcha', 'strawberry')),
  preferred_wake_time text not null default '07:30',
  preferred_sleep_time text not null default '23:00',
  energy_chronotype text not null default 'morning'
    check (energy_chronotype in ('morning', 'afternoon', 'night')),
  tts_enabled boolean not null default true,
  onboarding_completed boolean not null default false,
  timezone text not null default 'UTC',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

alter table public.profiles enable row level security;

create policy "Users can view their own profile"
  on public.profiles for select
  using (auth.uid() = id);

create policy "Users can insert their own profile"
  on public.profiles for insert
  with check (auth.uid() = id);

create policy "Users can update their own profile"
  on public.profiles for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Automatically create a starter profile row whenever a user signs up
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'display_name', '')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- -----------------------------------------------------------------------------
-- 2. Tasks (Planner Inbox & Time-Blocked Schedule)
-- -----------------------------------------------------------------------------
create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  notes text,
  category text not null default 'focus'
    check (category in ('focus', 'study', 'self_care', 'errands', 'rest')),
  priority smallint not null default 2 check (priority between 1 and 3),
  energy_required text not null default 'medium'
    check (energy_required in ('low', 'medium', 'high')),
  estimated_minutes integer not null default 30 check (estimated_minutes > 0),
  scheduled_start timestamptz,
  scheduled_end timestamptz,
  due_at timestamptz,
  status text not null default 'inbox'
    check (status in ('inbox', 'scheduled', 'completed', 'skipped')),
  is_ai_suggested boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists tasks_user_schedule_idx
  on public.tasks (user_id, scheduled_start);

create trigger tasks_set_updated_at
  before update on public.tasks
  for each row execute function public.set_updated_at();

alter table public.tasks enable row level security;

create policy "Users manage their own tasks"
  on public.tasks for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- -----------------------------------------------------------------------------
-- 3. Wellness Check-Ins (Mood, Energy, Hydration, Sleep)
-- -----------------------------------------------------------------------------
create table if not exists public.wellness_checkins (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  checkin_date date not null default current_date,
  mood_level smallint not null default 3 check (mood_level between 1 and 5),
  mood_tag text not null default 'cozy'
    check (mood_tag in (
      'cozy', 'calm', 'sleepy', 'anxious', 'energized',
      'happy', 'grateful', 'excited', 'hopeful', 'proud', 'content',
      'sad', 'stressed', 'overwhelmed', 'frustrated', 'lonely', 'disappointed'
    )),
  energy_level smallint not null default 3 check (energy_level between 1 and 5),
  hydration_cups smallint not null default 0 check (hydration_cups >= 0),
  sleep_hours numeric(3, 1),
  journal_note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, checkin_date)
);

create trigger wellness_checkins_set_updated_at
  before update on public.wellness_checkins
  for each row execute function public.set_updated_at();

alter table public.wellness_checkins enable row level security;

create policy "Users manage their own wellness check-ins"
  on public.wellness_checkins for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- -----------------------------------------------------------------------------
-- 4. Cozy Habits & Daily Ritual Logs
-- -----------------------------------------------------------------------------
create table if not exists public.habits (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  icon_key text not null default 'matcha_cup',
  target_time_of_day text not null default 'anytime'
    check (target_time_of_day in ('morning', 'afternoon', 'evening', 'anytime')),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger habits_set_updated_at
  before update on public.habits
  for each row execute function public.set_updated_at();

alter table public.habits enable row level security;

create policy "Users manage their own habits"
  on public.habits for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create table if not exists public.habit_logs (
  id uuid primary key default gen_random_uuid(),
  habit_id uuid not null references public.habits(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  completed_date date not null default current_date,
  created_at timestamptz not null default now(),
  unique (habit_id, completed_date)
);

alter table public.habit_logs enable row level security;

create policy "Users manage their own habit logs"
  on public.habit_logs for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- -----------------------------------------------------------------------------
-- 5. AI Companion Sessions & Messages (Voice/Chat + Schedule Proposals)
-- -----------------------------------------------------------------------------
create table if not exists public.ai_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null default 'Daily Planning',
  created_at timestamptz not null default now()
);

alter table public.ai_sessions enable row level security;

create policy "Users manage their own AI sessions"
  on public.ai_sessions for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create table if not exists public.ai_messages (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.ai_sessions(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  role text not null check (role in ('user', 'assistant')),
  content text not null,
  proposed_schedule jsonb,
  was_applied boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists ai_messages_session_created_idx
  on public.ai_messages (session_id, created_at);

alter table public.ai_messages enable row level security;

create policy "Users manage their own AI messages"
  on public.ai_messages for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
