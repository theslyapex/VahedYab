# واحد‌یاب موبایل

اپلیکیشن رسمی اندروید واحد‌یاب، در کنار وب‌سایت موجود و با همان Supabase project.

## معماری
- Flutter برای رابط کاربری بومی اندروید
- Supabase فعلی Alishams با شناسه `srfldjfrzmtnlabusssq`
- جداول اختصاصی `vahedyab_*` و Storage bucket موجود `vahedyab-property-media`
- احراز هویت مشترک با وب‌سایت؛ هیچ حساب یا دیتابیس مستقلی ساخته نمی‌شود.
- Android App Links برای باز کردن لینک‌های `https://vahedyab.alishams.ir/listings/<id>` در اپ.

## اجرای محلی
از پوشه `mobile`:
```bash
flutter pub get
flutter run --dart-define=SUPABASE_URL=https://srfldjfrzmtnlabusssq.supabase.co --dart-define=SUPABASE_ANON_KEY=<PUBLISHABLE_OR_ANON_KEY>
```

کلید service_role یا secret key هرگز نباید در اپلیکیشن قرار بگیرد. فقط کلید publishable/anon قابل استفاده در کلاینت است؛ امنیت داده‌ها با RLS فعلی حفظ می‌شود.

## وضعیت
اسکلت اولیه اپ و اتصال پیکربندی‌شده به Supabase در حال توسعه است. قابلیت‌ها مرحله‌به‌مرحله روی جداول موجود پیاده می‌شوند و هیچ تغییر دیتابیسی بدون نیاز واقعی انجام نخواهد شد.
