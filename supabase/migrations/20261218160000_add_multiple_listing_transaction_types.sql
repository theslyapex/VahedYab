alter table public.vahedyab_listings
  add column if not exists transaction_types text[] not null default array['sale']::text[];

-- Preserve existing single-category listings while moving them to the multi-category model.
update public.vahedyab_listings
set transaction_types = array[transaction_type]
where transaction_types is null
   or cardinality(transaction_types) = 0
   or (transaction_types = array['sale']::text[] and transaction_type <> 'sale');
