String vyFriendlyError(Object error, {String action = 'انجام عملیات'}) {
  final raw = error.toString().toLowerCase();

  // Never expose technical exception text, URLs, SQL, or server responses to users.
  if (raw.contains('socketexception') ||
      raw.contains('clientexception') ||
      raw.contains('connection closed') ||
      raw.contains('connection aborted') ||
      raw.contains('connection reset') ||
      raw.contains('connection refused') ||
      raw.contains('failed host lookup') ||
      raw.contains('no address associated') ||
      raw.contains('network is unreachable') ||
      raw.contains('software caused connection abort') ||
      raw.contains('handshakeexception') ||
      raw.contains('certificate_verify_failed') ||
      raw.contains('connection terminated')) {
    return 'اتصال اینترنت برقرار نیست یا ارتباط با سرور قطع شده است. اینترنت را بررسی کن و دوباره تلاش کن.';
  }

  if (raw.contains('timeoutexception') ||
      raw.contains('timed out') ||
      raw.contains('timeout') ||
      raw.contains('deadline exceeded')) {
    return 'پاسخی از سرور دریافت نشد. اتصال اینترنت را بررسی کن و چند لحظه دیگر دوباره تلاش کن.';
  }

  if (raw.contains('401') ||
      raw.contains('jwt') ||
      raw.contains('unauthorized') ||
      raw.contains('not authenticated') ||
      raw.contains('session_not_found') ||
      raw.contains('invalid token')) {
    return 'نشست کاربری شما منقضی شده است. دوباره وارد حساب کاربری شو.';
  }

  if (raw.contains('403') ||
      raw.contains('permission denied') ||
      raw.contains('row-level security') ||
      raw.contains('42501')) {
    return 'اجازه انجام این عملیات برای حساب شما وجود ندارد.';
  }

  if (raw.contains('روز انتخاب') || raw.contains('روز بازدیدی ثبت نشده')) {
    return 'روز انتخاب‌شده با برنامه بازدید این آگهی مطابقت ندارد. تاریخ دیگری انتخاب کن.';
  }

  if (raw.contains('23514') || raw.contains('check constraint')) {
    return 'پروفایل شما کامل نیست. ابتدا نام و نام خانوادگی، شماره همراه و نوع حساب را در بخش ویرایش اطلاعات حساب تکمیل کن.';
  }

  if (raw.contains('23505') || raw.contains('duplicate key')) {
    return 'این مورد قبلاً ثبت شده است.';
  }

  if (raw.contains('23503') || raw.contains('foreign key')) {
    return 'اطلاعات مرتبط پیدا نشد یا دیگر در دسترس نیست. صفحه را تازه‌سازی کن.';
  }

  if (raw.contains('23502') || raw.contains('not-null constraint')) {
    return 'بعضی اطلاعات ضروری وارد نشده‌اند. موارد خواسته‌شده را بررسی کن.';
  }

  if (raw.contains('invalid input syntax') ||
      raw.contains('22p02') ||
      raw.contains('malformed')) {
    return 'قالب بعضی از اطلاعات واردشده معتبر نیست. اطلاعات را بررسی کن.';
  }

  if (raw.contains('storage') ||
      raw.contains('upload') ||
      raw.contains('bucket')) {
    return 'بارگذاری تصویر یا فایل انجام نشد. حجم و نوع فایل و اتصال اینترنت را بررسی کن.';
  }

  if (raw.contains('too many requests') || raw.contains('429')) {
    return 'تعداد درخواست‌ها بیش از حد مجاز است. کمی صبر کن و دوباره تلاش کن.';
  }

  if (raw.contains('500') ||
      raw.contains('502') ||
      raw.contains('503') ||
      raw.contains('504') ||
      raw.contains('internal server error') ||
      raw.contains('bad gateway') ||
      raw.contains('service unavailable')) {
    return 'سرور موقتاً در دسترس نیست. چند دقیقه دیگر دوباره تلاش کن.';
  }

  if (raw.contains('format') || raw.contains('json') || raw.contains('typeerror')) {
    return 'دریافت اطلاعات با مشکل روبه‌رو شد. صفحه را دوباره بارگذاری کن.';
  }

  return '$action با مشکل روبه‌رو شد. لطفاً دوباره تلاش کن. اگر مشکل ادامه داشت، با پشتیبانی تماس بگیر.';
}
