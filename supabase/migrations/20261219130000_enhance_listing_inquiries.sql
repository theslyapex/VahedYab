alter table public.vahedyab_inquiries
  add column if not exists request_type text not null default 'contact',
  add column if not exists preferred_date date,
  add column if not exists preferred_time text;

comment on column public.vahedyab_inquiries.request_type is 'contact, visit, or information';
comment on column public.vahedyab_inquiries.preferred_date is 'Preferred date for an in-person property visit';
comment on column public.vahedyab_inquiries.preferred_time is 'Preferred time window for contact or visit';
