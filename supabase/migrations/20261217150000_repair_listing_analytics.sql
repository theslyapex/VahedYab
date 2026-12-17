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

  -- The analytics RPC is the only expected writer of view_count.
  if tg_op='UPDATE' and new.view_count is distinct from old.view_count then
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
    and old.status='rejected' and new.status='pending_review' then
    return new;
  end if;

  if old.status='paused' and new.status='pending_review'
    and old.payment_status in ('free','paid','unpaid','pending') then
    return new;
  end if;

  if old.status='draft' and new.status='pending_review'
    and old.payment_status='free' then
    return new;
  end if;

  if new.status not in ('draft','rejected','paused') then
    raise exception 'Listing status transition is not allowed.';
  end if;
  return new;
end;
$function$;

create or replace function public.vahedyab_get_listing_favorite_counts(p_listing_ids uuid[])
returns table(listing_id uuid, favorite_count bigint)
language sql
stable
security definer
set search_path = ''
as $function$
  select l.id, count(f.listing_id)::bigint
  from public.vahedyab_listings l
  left join public.vahedyab_favorites f on f.listing_id = l.id
  where l.owner_id = auth.uid()
    and l.id = any(coalesce(p_listing_ids, '{}'::uuid[]))
  group by l.id;
$function$;

revoke all on function public.vahedyab_get_listing_favorite_counts(uuid[]) from public;
revoke all on function public.vahedyab_get_listing_favorite_counts(uuid[]) from anon;
grant execute on function public.vahedyab_get_listing_favorite_counts(uuid[]) to authenticated;
