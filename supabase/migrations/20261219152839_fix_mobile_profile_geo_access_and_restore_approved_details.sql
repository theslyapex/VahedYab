create policy "vahedyab_geo_provinces_public_read" on public.vahedyab_geo_provinces for select to anon, authenticated using (true);
create policy "vahedyab_geo_counties_public_read" on public.vahedyab_geo_counties for select to anon, authenticated using (true);
create policy "vahedyab_geo_cities_public_read" on public.vahedyab_geo_cities for select to anon, authenticated using (true);

with latest_approved as (
  select distinct on (user_id) user_id, full_name, agency_name, account_type, reviewed_at, updated_at, created_at
  from public.vahedyab_verification_requests
  where status = 'approved'
  order by user_id, created_at desc
)
update public.vahedyab_profiles p
set display_name = case when coalesce(nullif(btrim(p.display_name), ''), '') = '' then v.full_name else p.display_name end,
    agency_name = case when coalesce(nullif(btrim(p.agency_name), ''), '') = '' then v.agency_name else p.agency_name end,
    account_type = v.account_type,
    verification_status = 'verified',
    verified_at = coalesce(p.verified_at, v.reviewed_at, v.updated_at, v.created_at),
    updated_at = now()
from latest_approved v
where p.user_id = v.user_id and p.user_id = '20e3df23-9f5a-4d88-8adc-093f75feb5df';
