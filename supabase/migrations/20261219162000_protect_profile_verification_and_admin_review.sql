create or replace function public.vahedyab_protect_profile_verification_fields()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if auth.uid() is not null
     and not exists (
       select 1 from public.vahedyab_admins a
       where a.user_id = auth.uid()
     ) then
    new.verification_status := old.verification_status;
    new.verified_at := old.verified_at;
  end if;
  return new;
end;
$$;

drop trigger if exists vahedyab_protect_profile_verification_fields
  on public.vahedyab_profiles;

create trigger vahedyab_protect_profile_verification_fields
before update of verification_status, verified_at
on public.vahedyab_profiles
for each row
execute function public.vahedyab_protect_profile_verification_fields();

drop policy if exists vahedyab_profiles_admin_update
  on public.vahedyab_profiles;

create policy vahedyab_profiles_admin_update
on public.vahedyab_profiles
for update
to authenticated
using (
  exists (
    select 1 from public.vahedyab_admins a
    where a.user_id = auth.uid()
  )
)
with check (
  exists (
    select 1 from public.vahedyab_admins a
    where a.user_id = auth.uid()
  )
);

drop policy if exists vahedyab_profiles_public_read
  on public.vahedyab_profiles;

create policy vahedyab_profiles_public_read
on public.vahedyab_profiles
for select
to anon, authenticated
using (
  public_profile_enabled = true
  and account_type in ('agent', 'agency')
  and verification_status = 'verified'
);
