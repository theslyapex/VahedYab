create or replace function public.vahedyab_require_complete_profile()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_profile public.vahedyab_profiles%rowtype;
begin
  if tg_table_name = 'vahedyab_listings' then
    v_user_id := new.owner_id;
  else
    v_user_id := new.sender_id;
  end if;

  if v_user_id is null or auth.uid() is distinct from v_user_id then
    raise exception 'برای انجام این عملیات باید وارد حساب خودتان شوید.'
      using errcode = '42501';
  end if;

  select * into v_profile from public.vahedyab_profiles where user_id = v_user_id;

  if not found
     or length(trim(coalesce(v_profile.display_name, ''))) < 3
     or length(regexp_replace(coalesce(v_profile.phone, ''), '[^0-9]', '', 'g')) < 10
     or v_profile.account_type not in ('individual', 'agent', 'agency')
     or (v_profile.account_type = 'agency' and length(trim(coalesce(v_profile.agency_name, ''))) < 2)
  then
    raise exception 'برای ادامه، ابتدا اطلاعات حساب کاربری را کامل کنید: نام و نام خانوادگی، شماره همراه و نوع حساب. برای آژانس، نام آژانس نیز الزامی است.'
      using errcode = '23514';
  end if;

  return new;
end;
$$;

drop trigger if exists vahedyab_require_profile_for_listing on public.vahedyab_listings;
create trigger vahedyab_require_profile_for_listing
before insert on public.vahedyab_listings
for each row execute function public.vahedyab_require_complete_profile();

drop trigger if exists vahedyab_require_profile_for_inquiry on public.vahedyab_inquiries;
create trigger vahedyab_require_profile_for_inquiry
before insert on public.vahedyab_inquiries
for each row execute function public.vahedyab_require_complete_profile();
