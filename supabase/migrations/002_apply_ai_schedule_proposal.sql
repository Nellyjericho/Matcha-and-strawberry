-- Applies an approved AI proposal as one database transaction.
-- The caller must own the assistant message and every affected task.
create or replace function public.apply_ai_schedule_proposal(p_message_id uuid)
returns void
language plpgsql
security invoker
set search_path = public
as $$
declare
  proposal jsonb;
  change jsonb;
begin
  select proposed_schedule
    into proposal
    from public.ai_messages
   where id = p_message_id
     and user_id = auth.uid()
     and role = 'assistant'
     and was_applied = false
   for update;

  if proposal is null then
    raise exception 'Proposal not found or has already been applied';
  end if;

  for change in select value from jsonb_array_elements(proposal->'changes')
  loop
    update public.tasks
       set scheduled_start = (change->>'scheduled_start')::timestamptz,
           scheduled_end = (change->>'scheduled_end')::timestamptz,
           status = 'scheduled',
           is_ai_suggested = true
     where id = (change->>'task_id')::uuid
       and user_id = auth.uid();

    if not found then
      raise exception 'A proposed task is no longer available';
    end if;
  end loop;

  update public.ai_messages
     set was_applied = true
   where id = p_message_id;
end;
$$;

revoke all on function public.apply_ai_schedule_proposal(uuid) from public;
grant execute on function public.apply_ai_schedule_proposal(uuid) to authenticated;
