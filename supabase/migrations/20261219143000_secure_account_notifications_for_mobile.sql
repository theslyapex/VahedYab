-- Secure the shared account notification inbox for authenticated users.
-- The mobile client may only read and update notifications belonging to its own account.
drop policy if exists account_notifications_select_own on public.account_notifications;
create policy account_notifications_select_own
  on public.account_notifications
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists account_notifications_update_own on public.account_notifications;
create policy account_notifications_update_own
  on public.account_notifications
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

grant select, update on public.account_notifications to authenticated;

alter publication supabase_realtime add table public.account_notifications;
