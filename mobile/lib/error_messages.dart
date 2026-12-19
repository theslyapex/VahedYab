String vyFriendlyError(Object error, {String action = 'انجام عملیات'}) {
  final raw = error.toString().toLowerCase();

  if (raw.contains('socketexception') ||
      raw.contains('clientexception') ||
      raw.contains('connection closed') ||
      raw.contains('failed host lookup') ||
      raw.contains('network is unreachable') ||
      raw.contains('connection reset') ||
      raw.contains('connection refused') ||
      raw.contains('no address associated')) {
    return 'اتصال به اینترنت برقرار نیست یا ارتباط با سرور قطع شده است. اتصال اینترنت را بررسی کن و دوباره تلاش کن.';
  }
  if (raw.contains('timeoutexception') || raw.contains('timed out') || raw.contains('timeout')) {
    return 'ارتباط با سرور بیش از حد طول کشید. چند لحظه دیگر دوباره تلاش کن.';
  }
  if (raw.contains('401') || raw.contains('jwt') || raw.contains('unauthorized') || raw.contains('not authenticated')) {
    return 'نشست کاربری منقضی شده است. یک‌بار خارج شو و دوباره وارد حساب شو.';
  }
  if (raw.contains('403') || raw.contains('permission denied') || raw.contains('row-level security')) {
    return 'اجازه انجام این کار را نداری. سطح دسترسی حساب را بررسی کن.';
  }
  if (raw.contains('duplicate key') || raw.contains('23505')) {
    return 'این مورد قبلاً ثبت شده است.';
  }
  if (raw.contains('storage') || raw.contains('upload')) {
    return 'بارگذاری فایل انجام نشد. حجم و نوع فایل و اتصال اینترنت را بررسی کن.';
  }
  if (raw.contains('format') || raw.contains('json')) {
    return 'داده دریافتی از سرور قابل پردازش نیست. دوباره تلاش کن.';
  }
  return '$action با مشکل روبه‌رو شد. لطفاً چند لحظه دیگر دوباره تلاش کن.';
}
