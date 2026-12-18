alter table public.vahedyab_listings
  add column if not exists total_view_count bigint not null default 0;

create or replace function public.vahedyab_guard_listing_payment_state()
returns trigger
language plpgsql
security definer
set search_path = 'pg_catalog', 'public', 'auth'
as $function$
declare
  v_admin boolean := false;
begin
  if auth.role()='service_role' then return new; end if;
  select exists(select 1 from public.vahedyab_admins a where a.user_id=auth.uid()) into v_admin;
  if v_admin then return new; end if;

  if tg_op='UPDATE'
    and (
      new.view_count is distinct from old.view_count
      or new.total_view_count is distinct from old.total_view_count
    ) then
    return new;
  end if;

  if tg_op='INSERT' then
    if new.status<>'draft'
      or new.payment_status<>'free'
      or new.payment_transaction_id is not null
      or new.paid_at is not null
      or new.payment_reference is not null then
      raise exception 'Listing must be created as a free draft.';
    end if;
    return new;
  end if;

  if new.payment_status is distinct from old.payment_status
    or new.payment_transaction_id is distinct from old.payment_transaction_id
    or new.paid_at is distinct from old.paid_at
    or new.payment_reference is distinct from old.payment_reference then
    raise exception 'Listing payment fields are managed by the system.';
  end if;

  if current_setting('vahedyab.resubmission',true)='true'
    and old.status='rejected' and new.status='pending_review' then return new; end if;
  if old.status='paused' and new.status='pending_review'
    and old.payment_status in ('free','paid','unpaid','pending') then return new; end if;
  if old.status='draft' and new.status='pending_review'
    and old.payment_status='free' then return new; end if;
  if new.status not in ('draft','rejected','paused') then
    raise exception 'Listing status transition is not allowed.';
  end if;
  return new;
end;
$function$;

create or replace function public.vahedyab_track_listing_event(
  p_listing_id uuid, p_event_type text, p_session_id uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $function$
declare listing_owner uuid; listing_status text;
begin
  if p_event_type not in ('impression','view') or p_session_id is null then return; end if;
  select owner_id,status into listing_owner,listing_status
  from public.vahedyab_listings where id=p_listing_id;
  if listing_owner is null or listing_status <> 'published' then return; end if;
  if auth.uid() is not null and auth.uid()=listing_owner then return; end if;

  if p_event_type='view' then
    update public.vahedyab_listings
    set total_view_count=total_view_count+1 where id=p_listing_id;
  end if;

  insert into public.vahedyab_listing_analytics(listing_id,event_type,session_id)
  values(p_listing_id,p_event_type,p_session_id)
  on conflict (listing_id,event_type,session_id,event_date) do nothing;

  if found and p_event_type='view' then
    update public.vahedyab_listings set view_count=view_count+1 where id=p_listing_id;
  end if;
end;
$function$;

revoke all on function public.vahedyab_track_listing_event(uuid,text,uuid) from public;
grant execute on function public.vahedyab_track_listing_event(uuid,text,uuid) to anon, authenticated;
