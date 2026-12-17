-- Allow the expanded positive and difficult-feeling check-in options.
alter table public.wellness_checkins
  drop constraint if exists wellness_checkins_mood_tag_check;

alter table public.wellness_checkins
  add constraint wellness_checkins_mood_tag_check
  check (mood_tag in (
    'cozy', 'calm', 'sleepy', 'anxious', 'energized',
    'happy', 'grateful', 'excited', 'hopeful', 'proud', 'content',
    'sad', 'stressed', 'overwhelmed', 'frustrated', 'lonely', 'disappointed'
  ));
