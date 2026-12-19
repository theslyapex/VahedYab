create table if not exists public.vahedyab_push_outbox (
  id uuid primary key default gen_random_uuid(),
  notification_id uuid not null unique references public.account_notifications(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'pending' check (status in ('pending','sent','failed')),
  attempts integer not null default 0 check (attempts >= 0),
  last_error text not null default '',
  created_at timestamptz not null default now(),
  processed_at timestamptz
);

create index if not exists vahedyab_push_outbox_pending_idx
  on public.vahedyab_push_outbox(created_at)
  where status = 'pending';

alter table public.vahedyab_push_outbox enable row level security;
revoke all on public.vahedyab_push_outbox from anon, authenticated;
grant all on public.vahedyab_push_outbox to service_role;

create or replace function public.queue_vahedyab_push_notification()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if coalesce(new.source, '') like 'baladi_%' then
    return new;
  end if;
  insert into public.vahedyab_push_outbox(notification_id, user_id)
  values (new.id, new.user_id)
  on conflict (notification_id) do nothing;
  return new;
end;
$$;
revoke all on function public.queue_vahedyab_push_notification() from public, anon, authenticated;

drop trigger if exists vahedyab_enqueue_push on public.account_notifications;
create trigger vahedyab_enqueue_push
after insert on public.account_notifications
for each row
execute function public.queue_vahedyab_push_notification();

select vault.create_secret(
  gen_random_uuid()::text,
  'vahedyab_push_dispatch_token',
  'Internal authentication token for the VahedYab push dispatcher',
  null
)
where not exists (
  select 1 from vault.secrets where name = 'vahedyab_push_dispatch_token'
);

create or replace function public.validate_vahedyab_push_dispatch_token(p_token text)
returns boolean
language plpgsql
security definer
set search_path = public, vault, pg_temp
as $$
declare
  v_secret text;
begin
  select decrypted_secret into v_secret
  from vault.decrypted_secrets
  where name = 'vahedyab_push_dispatch_token'
  limit 1;
  return p_token is not null and v_secret is not null and p_token = v_secret;
end;
$$;
revoke all on function public.validate_vahedyab_push_dispatch_token(text) from public, anon, authenticated;
grant execute on function public.validate_vahedyab_push_dispatch_token(text) to service_role;

select cron.schedule(
  'vahedyab-push-dispatch',
  '* * * * *',
  $job$
    select net.http_post(
      url := 'https://srfldjfrzmtnlabusssq.supabase.co/functions/v1/vahedyab-push-dispatch',
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'x-vahedyab-push-token',
        (select decrypted_secret from vault.decrypted_secrets where name = 'vahedyab_push_dispatch_token' limit 1)
      ),
      body := '{}'::jsonb,
      timeout_milliseconds := 10000
    );
  $job$
);
