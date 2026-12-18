create or replace function public.vahedyab_track_listing_event(
  p_listing_id uuid,
  p_event_type text,
  p_session_id uuid
)
returns void
language plpgsql
security definer
set search_path to ''
as $function$
declare
  listing_owner uuid;
  listing_status text;
begin
  if p_event_type not in ('impression','view') or p_session_id is null then
    return;
  end if;

  select owner_id,status into listing_owner,listing_status
  from public.vahedyab_listings
  where id=p_listing_id;

  if listing_owner is null or listing_status <> 'published' then
    return;
  end if;

  -- Count every published detail-page visit, including the owner's visits,
  -- repeat visits and refreshes.
  if p_event_type='view' then
    update public.vahedyab_listings
    set total_view_count = total_view_count + 1
    where id=p_listing_id;
  end if;

  -- Keep owner activity excluded from audience and impression analytics.
  if auth.uid() is not null and auth.uid()=listing_owner then
    return;
  end if;

  -- Unique audience metric remains deduplicated per session and Tehran date.
  insert into public.vahedyab_listing_analytics(listing_id,event_type,session_id)
  values(p_listing_id,p_event_type,p_session_id)
  on conflict (listing_id,event_type,session_id,event_date) do nothing;

  if found and p_event_type='view' then
    update public.vahedyab_listings
    set view_count=view_count+1
    where id=p_listing_id;
  end if;
end;
$function$;

grant execute on function public.vahedyab_track_listing_event(uuid,text,uuid) to anon, authenticated;