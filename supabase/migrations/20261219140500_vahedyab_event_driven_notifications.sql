-- Event-driven notifications for VahedYab listing and account activity.
-- The account_notifications insert trigger queues every VahedYab notification
-- for Firebase delivery. Unique event keys prevent duplicate notifications.

create or replace function public.vahedyab_notify_inquiry_received()
returns trigger language plpgsql security definer set search_path = ''
as $function$
declare v_title text; v_owner uuid;
begin
  if new.recipient_id is null or new.sender_id = new.recipient_id then return new; end if;
  select l.title,l.owner_id into v_title,v_owner from public.vahedyab_listings l where l.id=new.listing_id;
  if v_owner is null or v_owner<>new.recipient_id then return new; end if;
  perform public.push_account_notification(
    new.recipient_id,'vahedyab_inquiries',new.listing_id::text,'inquiry_received_'||new.id::text,
    case when new.request_type='visit' then 'درخواست بازدید جدید' else 'درخواست تماس جدید' end,
    coalesce(nullif(new.sender_name,''),'یک کاربر')||
      case when new.request_type='visit' then ' برای آگهی «'||coalesce(v_title,'ملک شما')||'» درخواست بازدید ثبت کرده است.'
      else ' برای آگهی «'||coalesce(v_title,'ملک شما')||'» درخواست تماس فرستاده است.' end
  );
  return new;
end; $function$;
revoke all on function public.vahedyab_notify_inquiry_received() from public,anon,authenticated;
drop trigger if exists vahedyab_inquiry_received_notification on public.vahedyab_inquiries;
create trigger vahedyab_inquiry_received_notification after insert on public.vahedyab_inquiries
for each row execute function public.vahedyab_notify_inquiry_received();


create or replace function public.vahedyab_notify_inquiry_status()
returns trigger language plpgsql security definer set search_path = ''
as $function$
declare v_title text; v_status_title text; v_status_body text;
begin
  if new.status is not distinct from old.status or new.sender_id is null then return new; end if;
  if new.status not in ('read','answered','closed') then return new; end if;
  select l.title into v_title from public.vahedyab_listings l where l.id=new.listing_id;
  v_status_title:=case new.status when 'read' then 'درخواست شما دیده شد' when 'answered' then 'به درخواست شما پاسخ داده شد' else 'درخواست شما بسته شد' end;
  v_status_body:=case new.status when 'read' then 'آگهی‌دهنده درخواست شما برای «'||coalesce(v_title,'ملک')||'» را مشاهده کرده است.'
    when 'answered' then 'درخواست شما برای آگهی «'||coalesce(v_title,'ملک')||'» توسط آگهی‌دهنده پاسخ داده شد.'
    else 'پیگیری درخواست شما برای آگهی «'||coalesce(v_title,'ملک')||'» به پایان رسیده است.' end;
  perform public.push_account_notification(new.sender_id,'vahedyab_inquiries',new.listing_id::text,
    'inquiry_status_'||new.id::text||'_'||new.status,v_status_title,v_status_body);
  return new;
end; $function$;
revoke all on function public.vahedyab_notify_inquiry_status() from public,anon,authenticated;
drop trigger if exists vahedyab_inquiry_status_notification on public.vahedyab_inquiries;
create trigger vahedyab_inquiry_status_notification after update of status on public.vahedyab_inquiries
for each row execute function public.vahedyab_notify_inquiry_status();


create or replace function public.vahedyab_notify_listing_status()
returns trigger language plpgsql security definer set search_path = ''
as $function$
begin
  if new.status is not distinct from old.status then return new; end if;
  if new.status='pending_review' then
    perform public.push_account_notification(new.owner_id,'vahedyab_listings',new.id::text,'listing_submitted',
      'آگهی شما برای بررسی ارسال شد','آگهی «'||coalesce(new.title,'ملک شما')||'» دریافت شد و در صف بررسی کارشناسان قرار گرفت.');
  elsif new.status='published' then
    perform public.push_account_notification(new.owner_id,'vahedyab_listings',new.id::text,'listing_published',
      'آگهی شما منتشر شد','آگهی «'||coalesce(new.title,'ملک شما')||'» با موفقیت تأیید و در واحد‌یاب منتشر شد.');
  elsif new.status='rejected' then
    perform public.push_account_notification(new.owner_id,'vahedyab_listings',new.id::text,
      'listing_rejected_'||coalesce(new.reviewed_at::text,now()::text),'آگهی نیاز به اصلاح دارد',
      'آگهی «'||coalesce(new.title,'ملک شما')||'» تأیید نشد.'||
      case when coalesce(new.rejection_reason,'')<>'' then ' دلیل: '||new.rejection_reason else ' لطفاً جزئیات آگهی را بررسی و اصلاح کنید.' end);
  elsif new.status='paused' then
    perform public.push_account_notification(new.owner_id,'vahedyab_listings',new.id::text,
      'listing_paused_'||coalesce(new.updated_at::text,now()::text),'انتشار آگهی متوقف شد',
      'انتشار آگهی «'||coalesce(new.title,'ملک شما')||'» متوقف شده است.');
  elsif new.status='expired' then
    perform public.push_account_notification(new.owner_id,'vahedyab_listings',new.id::text,'listing_expired',
      'مهلت انتشار آگهی به پایان رسید','مهلت انتشار آگهی «'||coalesce(new.title,'ملک شما')||'» به پایان رسیده است.');
  end if;
  return new;
end; $function$;
revoke all on function public.vahedyab_notify_listing_status() from public,anon,authenticated;
drop trigger if exists vahedyab_listing_status_notification on public.vahedyab_listings;
create trigger vahedyab_listing_status_notification after update of status on public.vahedyab_listings
for each row execute function public.vahedyab_notify_listing_status();


create or replace function public.vahedyab_notify_listing_analytics_milestone()
returns trigger language plpgsql security definer set search_path = ''
as $function$
declare
  v_owner uuid; v_title text; v_count bigint;
  v_milestones bigint[]:=array[1,5,10,25,50,100,250,500,1000,2500,5000];
  v_event text; v_message text;
begin
  if new.event_type not in ('impression','view') then return new; end if;
  select l.owner_id,l.title into v_owner,v_title from public.vahedyab_listings l
    where l.id=new.listing_id and l.status='published';
  if v_owner is null then return new; end if;
  select count(*) into v_count from public.vahedyab_listing_analytics a
    where a.listing_id=new.listing_id and a.event_type=new.event_type;
  if not (v_count=any(v_milestones)) then return new; end if;

  if new.event_type='impression' then
    v_event:='listing_impression_milestone_'||v_count::text;
    v_message:='آگهی «'||coalesce(v_title,'ملک شما')||'» در نتایج جست‌وجوی کاربران '||v_count::text||' بار نمایش داده شده است.';
    perform public.push_account_notification(v_owner,'vahedyab_listings',new.listing_id::text,v_event,
      'آگهی شما در جست‌وجو دیده شد',v_message);
  else
    v_event:='listing_view_milestone_'||v_count::text;
    v_message:='آگهی «'||coalesce(v_title,'ملک شما')||'» به '||v_count::text||' بازدید یکتای ثبت‌شده رسیده است.';
    perform public.push_account_notification(v_owner,'vahedyab_listings',new.listing_id::text,v_event,
      'بازدید آگهی شما افزایش یافت',v_message);
  end if;
  return new;
end; $function$;
revoke all on function public.vahedyab_notify_listing_analytics_milestone() from public,anon,authenticated;
drop trigger if exists vahedyab_listing_analytics_milestone_notification on public.vahedyab_listing_analytics;
create trigger vahedyab_listing_analytics_milestone_notification after insert on public.vahedyab_listing_analytics
for each row execute function public.vahedyab_notify_listing_analytics_milestone();


create or replace function public.vahedyab_notify_account_verification()
returns trigger language plpgsql security definer set search_path = ''
as $function$
begin
  if new.verification_status is distinct from old.verification_status and new.verification_status='verified' then
    perform public.push_account_notification(new.user_id,'account_verification',new.user_id::text,'account_verified',
      'حساب کاربری شما تأیید شد','هویت و اطلاعات حساب شما با موفقیت تأیید شد. نشان حساب تأییدشده برای شما فعال شد.');
  elsif new.verification_status is distinct from old.verification_status and new.verification_status='rejected' then
    perform public.push_account_notification(new.user_id,'account_verification',new.user_id::text,
      'account_verification_rejected_'||coalesce(new.updated_at::text,now()::text),
      'تأیید حساب نیاز به اصلاح دارد','وضعیت بررسی حساب شما به‌روزرسانی شد. لطفاً اطلاعات ثبت‌شده را بررسی کنید.');
  end if;
  return new;
end; $function$;
revoke all on function public.vahedyab_notify_account_verification() from public,anon,authenticated;
drop trigger if exists vahedyab_account_verification_notification on public.vahedyab_profiles;
create trigger vahedyab_account_verification_notification after update of verification_status on public.vahedyab_profiles
for each row execute function public.vahedyab_notify_account_verification();


create or replace function public.vahedyab_notify_verification_request_rejected()
returns trigger language plpgsql security definer set search_path = ''
as $function$
begin
  if new.status is distinct from old.status and new.status='rejected' then
    perform public.push_account_notification(new.user_id,'account_verification',new.id::text,
      'verification_request_rejected_'||new.id::text,'درخواست تأیید حساب نیاز به اصلاح دارد',
      case when coalesce(new.admin_note,'')<>'' then 'توضیح کارشناس: '||new.admin_note
      else 'درخواست تأیید حساب شما تأیید نشد. لطفاً اطلاعات ثبت‌شده را بررسی کنید.' end);
  end if;
  return new;
end; $function$;
revoke all on function public.vahedyab_notify_verification_request_rejected() from public,anon,authenticated;
drop trigger if exists vahedyab_verification_request_rejected_notification on public.vahedyab_verification_requests;
create trigger vahedyab_verification_request_rejected_notification after update of status on public.vahedyab_verification_requests
for each row execute function public.vahedyab_notify_verification_request_rejected();
