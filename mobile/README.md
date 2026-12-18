# واحد‌یاب موبایل

اپلیکیشن رسمی اندروید واحد‌یاب، در کنار وب‌سایت موجود و با همان Supabase project.

## معماری
- Flutter برای رابط کاربری بومی اندروید
- شناسه بسته اندروید: `ir.alishams.vahedyab`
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

## ساخت خودکار اندروید
GitHub Actions در مسیر `.github/workflows/mobile-android.yml` پروژه Android را تولید، تحلیل و APK آزمایشی را می‌سازد. برای اتصال امن به بک‌اند، دو GitHub Actions Secrets زیر را در تنظیمات مخزن تعریف کنید:
- `VAHEDYAB_SUPABASE_URL`
- `VAHEDYAB_SUPABASE_ANON_KEY`

کلید service_role یا secret key هرگز نباید در اپلیکیشن قرار بگیرد. فقط کلید publishable/anon قابل استفاده در کلاینت است؛ امنیت داده‌ها با RLS فعلی حفظ می‌شود.

## Android App Links
دامنه: `vahedyab.alishams.ir`

الگوی لینک آگهی: `https://vahedyab.alishams.ir/listings/<UUID>`

فایل تأیید دامنه `/.well-known/assetlinks.json` پس از ایجاد کلید امضای انتشار و استخراج SHA-256 certificate fingerprint تکمیل می‌شود. تا آن زمان fingerprint ساختگی منتشر نمی‌شود.

## وضعیت
ساخت APK آزمایشی در GitHub Actions با موفقیت انجام شده است. پس از ثبت GitHub Actions Secrets اتصال Supabase، اجرای تازه برای تأیید تزریق تنظیمات بک‌اند انجام می‌شود. این APK آزمایشی هنوز نسخه انتشار امضاشده نیست و عملکرد آن باید روی دستگاه اندرویدی بررسی شود. قابلیت‌ها مرحله‌به‌مرحله روی جداول موجود پیاده می‌شوند و هیچ تغییر دیتابیسی بدون نیاز واقعی انجام نخواهد شد.
