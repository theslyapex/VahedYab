alter table public.vahedyab_listings
  add column if not exists viewing_days smallint[] not null default '{}';

alter table public.vahedyab_listings
  drop constraint if exists vahedyab_listings_viewing_days_valid;

alter table public.vahedyab_listings
  add constraint vahedyab_listings_viewing_days_valid
  check (
    cardinality(viewing_days) <= 7
    and viewing_days <@ array[1,2,3,4,5,6,7]::smallint[]
  );

create or replace function public.vahedyab_validate_inquiry_viewing_day()
returns trigger
language plpgsql
set search_path = public
as $$
declare
  allowed_days smallint[];
begin
  if new.request_type = 'visit' then
    if new.preferred_date is null then
      raise exception 'برای درخواست بازدید، تاریخ الزامی است.' using errcode = '23514';
    end if;

    select coalesce(viewing_days, '{}'::smallint[])
      into allowed_days
      from public.vahedyab_listings
      where id = new.listing_id and status = 'published';

    if not found or cardinality(allowed_days) = 0 then
      raise exception 'برای این آگهی روز بازدیدی ثبت نشده است.' using errcode = '23514';
    end if;

    if not (extract(isodow from new.preferred_date)::smallint = any(allowed_days)) then
      raise exception 'روز انتخاب‌شده در برنامه بازدید این آگهی نیست.' using errcode = '23514';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists vahedyab_validate_inquiry_viewing_day on public.vahedyab_inquiries;
create trigger vahedyab_validate_inquiry_viewing_day
before insert or update of listing_id, request_type, preferred_date
on public.vahedyab_inquiries
for each row execute function public.vahedyab_validate_inquiry_viewing_day();
