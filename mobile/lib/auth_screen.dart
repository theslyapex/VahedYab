// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _green = Color(0xFF244B35);
const _lime = Color(0xFFB6DF62);
const _authRedirectUri = 'ir.alishams.vahedyab://auth-callback';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.onAuthenticated});
  final VoidCallback onAuthenticated;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _agency = TextEditingController();
  bool _signup = false;
  bool _busy = false;
  bool _acceptedTerms = false;
  bool _obscure = true;
  String _accountType = 'individual';
  String? _message;
  bool _messageIsError = false;
  bool _awaitingEmailConfirmation = false;

  SupabaseClient get _client => Supabase.instance.client;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    _name.dispose();
    _phone.dispose();
    _agency.dispose();
    super.dispose();
  }

  String _normalizePhone(String value) {
    const fa = '۰۱۲۳۴۵۶۷۸۹';
    const ar = '٠١٢٣٤٥٦٧٨٩';
    return value.trim().split('').map((c) {
      final fi = fa.indexOf(c);
      if (fi >= 0) return '$fi';
      final ai = ar.indexOf(c);
      if (ai >= 0) return '$ai';
      return c;
    }).join();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_signup && !_acceptedTerms) {
      setState(() { _message = 'برای ایجاد حساب، پذیرش شرایط و قوانین واحد‌یاب الزامی است.'; _messageIsError = true; });
      return;
    }
    setState(() { _busy = true; _message = null; });
    try {
      if (_signup) {
        final phone = _normalizePhone(_phone.text);
        final metadata = <String, dynamic>{
          'display_name': _name.text.trim(),
          'phone': phone,
          'account_type': _accountType,
          'agency_name': _accountType == 'agency' ? _agency.text.trim() : null,
          'terms_accepted': true,
          'terms_version': 'current',
        };
        final response = await _client.auth.signUp(
          email: _email.text.trim(),
          password: _password.text,
          emailRedirectTo: _authRedirectUri,
          data: metadata,
        );
        final user = response.user;
        if (user == null) {
          throw const AuthException('حساب کاربری ایجاد نشد. دوباره تلاش کن.');
        }
        // With email confirmation enabled, Supabase returns no session yet.
        // Create the profile only after the user has an authenticated session.
        if (response.session != null) {
          await _client.from('vahedyab_profiles').upsert({
            'user_id': user.id,
            'display_name': _name.text.trim(),
            'phone': phone,
            'account_type': _accountType,
            'agency_name': _accountType == 'agency' ? _agency.text.trim() : null,
          });
        }
        if (mounted) {
          setState(() {
            _message = response.session == null
                ? 'حساب ایجاد شد. برای فعال‌سازی، ایمیل تأیید را بررسی کن؛ سپس با همین حساب وارد شو.'
                : 'ثبت‌نام انجام شد و وارد حساب شدی.';
            _messageIsError = false;
            _awaitingEmailConfirmation = response.session == null;
          });
          if (response.session != null) widget.onAuthenticated();
        }
      } else {
        final response = await _client.auth.signInWithPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        final user = response.user;
        if (user != null) {
          final metadata = user.userMetadata ?? const <String, dynamic>{};
          await _client.from('vahedyab_profiles').upsert({
            'user_id': user.id,
            'display_name': metadata['display_name']?.toString() ?? '',
            'phone': metadata['phone']?.toString(),
            'account_type': metadata['account_type']?.toString() ?? 'individual',
            'agency_name': metadata['agency_name']?.toString(),
          });
        }
        if (mounted) widget.onAuthenticated();
      }
    } on AuthException catch (error) {
      if (mounted) setState(() { _message = _friendlyAuthError(error.message); _messageIsError = true; });
    } on PostgrestException catch (error) {
      if (mounted) setState(() { _message = 'حساب ایجاد شد، اما ذخیره پروفایل کامل نشد: ${error.message}'; _messageIsError = true; });
    } catch (error) {
      if (mounted) setState(() { _message = 'ارتباط با سرویس واحد‌یاب برقرار نشد. اتصال اینترنت را بررسی کن.'; _messageIsError = true; });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }


  Future<void> _sendPasswordReset() async {
    final email = _email.text.trim();
    if (!RegExp(r'^[^\\s@]+@[^\\s@]+\\.[^\\s@]+
    final lower = message.toLowerCase();
    if (lower.contains('invalid login credentials')) return 'ایمیل یا رمز عبور صحیح نیست.';
    if (lower.contains('user already registered')) return 'این ایمیل قبلاً ثبت‌نام کرده است. وارد حساب شو.';
    if (lower.contains('email not confirmed')) return 'ابتدا ایمیل حساب را تأیید کن.';
    if (lower.contains('password should be')) return 'رمز عبور باید حداقل ۸ کاراکتر باشد.';
    if (lower.contains('rate limit')) return 'تعداد درخواست‌ها زیاد است. کمی بعد دوباره تلاش کن.';
    return message;
  }

  InputDecoration _decoration(String label, {String? hint, Widget? suffix}) => InputDecoration(
    labelText: label,
    hintText: hint,
    suffixIcon: suffix,
    filled: true,
    fillColor: const Color(0xFFFAFCF8),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Color(0xFFE5EBE2))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Color(0xFFE5EBE2))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: _green, width: 1.4)),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('حساب کاربری واحد‌یاب', style: TextStyle(fontWeight: FontWeight.w800))),
    body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 28), children: [
        const SizedBox(height: 8),
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(color: _green, borderRadius: BorderRadius.circular(21)),
          child: const Icon(Icons.home_work_rounded, color: _lime, size: 34),
        ),
        const SizedBox(height: 20),
        Text(_signup ? 'ساخت حساب کاربری' : 'خوش برگشتی', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        Text(_signup ? 'با همان حساب وب‌سایت در واحد‌یاب ثبت‌نام کن.' : 'با حساب وب‌سایت واحد‌یاب وارد شو.', style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 20),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('ورود'), icon: Icon(Icons.login_rounded)),
            ButtonSegment(value: true, label: Text('ثبت‌نام'), icon: Icon(Icons.person_add_alt_1_rounded)),
          ],
          selected: {_signup},
          onSelectionChanged: _busy ? null : (values) => setState(() { _signup = values.first; _message = null; }),
        ),
        const SizedBox(height: 18),
        Form(key: _formKey, child: Column(children: [
          if (_signup) ...[
            TextFormField(controller: _name, decoration: _decoration('نام و نام خانوادگی'), textInputAction: TextInputAction.next, validator: (v) => (v == null || v.trim().length < 2) ? 'نام کامل را وارد کن.' : null),
            const SizedBox(height: 12),
            TextFormField(controller: _phone, keyboardType: TextInputType.phone, decoration: _decoration('شماره تلفن همراه', hint: 'مثلاً ۰۹۱۲۱۲۳۴۵۶۷'), textInputAction: TextInputAction.next, validator: (v) => _normalizePhone(v ?? '').replaceAll(RegExp(r'[^0-9]'), '').length < 10 ? 'شماره تماس معتبر وارد کن.' : null),
            const SizedBox(height: 14),
            Align(alignment: Alignment.centerRight, child: Text('نوع حساب کاربری', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800))),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              _roleChip('individual', 'خریدار یا مستأجر'),
              _roleChip('agent', 'مشاور املاک'),
              _roleChip('agency', 'آژانس املاک'),
            ]),
            if (_accountType == 'agency') ...[
              const SizedBox(height: 12),
              TextFormField(controller: _agency, decoration: _decoration('نام آژانس املاک'), validator: (v) => _accountType == 'agency' && (v == null || v.trim().length < 2) ? 'نام آژانس را وارد کن.' : null),
            ],
            const SizedBox(height: 12),
          ],
          TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, textDirection: TextDirection.ltr, decoration: _decoration('ایمیل', hint: 'name@example.com'), validator: (v) => v == null || !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim()) ? 'ایمیل معتبر وارد کن.' : null),
          const SizedBox(height: 12),
          TextFormField(controller: _password, obscureText: _obscure, decoration: _decoration('رمز عبور', hint: 'حداقل ۸ کاراکتر', suffix: IconButton(icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setState(() => _obscure = !_obscure))), validator: (v) => v == null || v.length < 8 ? 'رمز عبور باید حداقل ۸ کاراکتر باشد.' : null),
          if (_signup) ...[
            const SizedBox(height: 12),
            TextFormField(controller: _confirm, obscureText: true, decoration: _decoration('تکرار رمز عبور'), validator: (v) => v != _password.text ? 'رمز عبور و تکرار آن یکسان نیستند.' : null),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _acceptedTerms,
              onChanged: _busy ? null : (v) => setState(() => _acceptedTerms = v ?? false),
              title: const Text('شرایط و قوانین واحد‌یاب را می‌پذیرم.', style: TextStyle(fontSize: 12)),
            ),
          ],
          if (_message != null) ...[
            const SizedBox(height: 8),
            Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: _messageIsError ? const Color(0xFFFFF0ED) : const Color(0xFFF0F6E8), borderRadius: BorderRadius.circular(12)), child: Text(_message!, style: TextStyle(color: _messageIsError ? const Color(0xFF9D3F32) : _green, fontSize: 12, height: 1.8))),
          ],
          if (!_signup) Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: _busy ? null : _sendPasswordReset, child: const Text('فراموشی رمز عبور؟'))),
          if (_awaitingEmailConfirmation) Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: _busy ? null : _resendConfirmation, child: const Text('ارسال مجدد ایمیل تأیید'))),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, height: 50, child: FilledButton(
            onPressed: _busy ? null : _submit,
            style: FilledButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
            child: _busy ? const SizedBox(width: 21, height: 21, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(_signup ? 'ایجاد حساب کاربری' : 'ورود به حساب', style: const TextStyle(fontWeight: FontWeight.w800)),
          )),
        ])),
      ]),
    ))),
  );

  Widget _roleChip(String value, String label) => ChoiceChip(
    label: Text(label),
    selected: _accountType == value,
    onSelected: _busy ? null : (_) => setState(() => _accountType = value),
    selectedColor: _lime.withValues(alpha: .35),
    side: BorderSide(color: _accountType == value ? _green : const Color(0xFFE5EBE2)),
  );
}
).hasMatch(email)) {
      setState(() { _message = 'ابتدا ایمیل حساب کاربری را وارد کن.'; _messageIsError = true; });
      return;
    }
    setState(() { _busy = true; _message = null; });
    try {
      await _client.auth.resetPasswordForEmail(email, redirectTo: _authRedirectUri);
      if (mounted) setState(() { _message = 'لینک بازیابی رمز عبور برای ایمیل واردشده ارسال شد. صندوق ورودی و پوشه هرزنامه را بررسی کن.'; _messageIsError = false; });
    } on AuthException catch (error) {
      if (mounted) setState(() { _message = _friendlyAuthError(error.message); _messageIsError = true; });
    } catch (_) {
      if (mounted) setState(() { _message = 'ارسال لینک بازیابی انجام نشد. اتصال اینترنت را بررسی کن.'; _messageIsError = true; });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resendConfirmation() async {
    final email = _email.text.trim();
    if (!RegExp(r'^[^\\s@]+@[^\\s@]+\\.[^\\s@]+
    final lower = message.toLowerCase();
    if (lower.contains('invalid login credentials')) return 'ایمیل یا رمز عبور صحیح نیست.';
    if (lower.contains('user already registered')) return 'این ایمیل قبلاً ثبت‌نام کرده است. وارد حساب شو.';
    if (lower.contains('email not confirmed')) return 'ابتدا ایمیل حساب را تأیید کن.';
    if (lower.contains('password should be')) return 'رمز عبور باید حداقل ۸ کاراکتر باشد.';
    if (lower.contains('rate limit')) return 'تعداد درخواست‌ها زیاد است. کمی بعد دوباره تلاش کن.';
    return message;
  }

  InputDecoration _decoration(String label, {String? hint, Widget? suffix}) => InputDecoration(
    labelText: label,
    hintText: hint,
    suffixIcon: suffix,
    filled: true,
    fillColor: const Color(0xFFFAFCF8),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Color(0xFFE5EBE2))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Color(0xFFE5EBE2))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: _green, width: 1.4)),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('حساب کاربری واحد‌یاب', style: TextStyle(fontWeight: FontWeight.w800))),
    body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 28), children: [
        const SizedBox(height: 8),
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(color: _green, borderRadius: BorderRadius.circular(21)),
          child: const Icon(Icons.home_work_rounded, color: _lime, size: 34),
        ),
        const SizedBox(height: 20),
        Text(_signup ? 'ساخت حساب کاربری' : 'خوش برگشتی', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        Text(_signup ? 'با همان حساب وب‌سایت در واحد‌یاب ثبت‌نام کن.' : 'با حساب وب‌سایت واحد‌یاب وارد شو.', style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 20),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('ورود'), icon: Icon(Icons.login_rounded)),
            ButtonSegment(value: true, label: Text('ثبت‌نام'), icon: Icon(Icons.person_add_alt_1_rounded)),
          ],
          selected: {_signup},
          onSelectionChanged: _busy ? null : (values) => setState(() { _signup = values.first; _message = null; }),
        ),
        const SizedBox(height: 18),
        Form(key: _formKey, child: Column(children: [
          if (_signup) ...[
            TextFormField(controller: _name, decoration: _decoration('نام و نام خانوادگی'), textInputAction: TextInputAction.next, validator: (v) => (v == null || v.trim().length < 2) ? 'نام کامل را وارد کن.' : null),
            const SizedBox(height: 12),
            TextFormField(controller: _phone, keyboardType: TextInputType.phone, decoration: _decoration('شماره تلفن همراه', hint: 'مثلاً ۰۹۱۲۱۲۳۴۵۶۷'), textInputAction: TextInputAction.next, validator: (v) => _normalizePhone(v ?? '').replaceAll(RegExp(r'[^0-9]'), '').length < 10 ? 'شماره تماس معتبر وارد کن.' : null),
            const SizedBox(height: 14),
            Align(alignment: Alignment.centerRight, child: Text('نوع حساب کاربری', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800))),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              _roleChip('individual', 'خریدار یا مستأجر'),
              _roleChip('agent', 'مشاور املاک'),
              _roleChip('agency', 'آژانس املاک'),
            ]),
            if (_accountType == 'agency') ...[
              const SizedBox(height: 12),
              TextFormField(controller: _agency, decoration: _decoration('نام آژانس املاک'), validator: (v) => _accountType == 'agency' && (v == null || v.trim().length < 2) ? 'نام آژانس را وارد کن.' : null),
            ],
            const SizedBox(height: 12),
          ],
          TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, textDirection: TextDirection.ltr, decoration: _decoration('ایمیل', hint: 'name@example.com'), validator: (v) => v == null || !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim()) ? 'ایمیل معتبر وارد کن.' : null),
          const SizedBox(height: 12),
          TextFormField(controller: _password, obscureText: _obscure, decoration: _decoration('رمز عبور', hint: 'حداقل ۸ کاراکتر', suffix: IconButton(icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setState(() => _obscure = !_obscure))), validator: (v) => v == null || v.length < 8 ? 'رمز عبور باید حداقل ۸ کاراکتر باشد.' : null),
          if (_signup) ...[
            const SizedBox(height: 12),
            TextFormField(controller: _confirm, obscureText: true, decoration: _decoration('تکرار رمز عبور'), validator: (v) => v != _password.text ? 'رمز عبور و تکرار آن یکسان نیستند.' : null),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _acceptedTerms,
              onChanged: _busy ? null : (v) => setState(() => _acceptedTerms = v ?? false),
              title: const Text('شرایط و قوانین واحد‌یاب را می‌پذیرم.', style: TextStyle(fontSize: 12)),
            ),
          ],
          if (_message != null) ...[
            const SizedBox(height: 8),
            Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: _messageIsError ? const Color(0xFFFFF0ED) : const Color(0xFFF0F6E8), borderRadius: BorderRadius.circular(12)), child: Text(_message!, style: TextStyle(color: _messageIsError ? const Color(0xFF9D3F32) : _green, fontSize: 12, height: 1.8))),
          ],
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, height: 50, child: FilledButton(
            onPressed: _busy ? null : _submit,
            style: FilledButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
            child: _busy ? const SizedBox(width: 21, height: 21, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(_signup ? 'ایجاد حساب کاربری' : 'ورود به حساب', style: const TextStyle(fontWeight: FontWeight.w800)),
          )),
        ])),
      ]),
    ))),
  );

  Widget _roleChip(String value, String label) => ChoiceChip(
    label: Text(label),
    selected: _accountType == value,
    onSelected: _busy ? null : (_) => setState(() => _accountType = value),
    selectedColor: _lime.withValues(alpha: .35),
    side: BorderSide(color: _accountType == value ? _green : const Color(0xFFE5EBE2)),
  );
}
).hasMatch(email)) {
      setState(() { _message = 'ایمیل حساب را وارد کن.'; _messageIsError = true; });
      return;
    }
    setState(() { _busy = true; _message = null; });
    try {
      await _client.auth.resend(
        type: OtpType.signup,
        email: email,
        emailRedirectTo: _authRedirectUri,
      );
      if (mounted) setState(() { _message = 'لینک تأیید ایمیل دوباره ارسال شد.'; _messageIsError = false; });
    } on AuthException catch (error) {
      if (mounted) setState(() { _message = _friendlyAuthError(error.message); _messageIsError = true; });
    } catch (_) {
      if (mounted) setState(() { _message = 'ارسال مجدد ایمیل انجام نشد. کمی بعد دوباره تلاش کن.'; _messageIsError = true; });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _friendlyAuthError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('invalid login credentials')) return 'ایمیل یا رمز عبور صحیح نیست.';
    if (lower.contains('user already registered')) return 'این ایمیل قبلاً ثبت‌نام کرده است. وارد حساب شو.';
    if (lower.contains('email not confirmed')) return 'ابتدا ایمیل حساب را تأیید کن.';
    if (lower.contains('password should be')) return 'رمز عبور باید حداقل ۸ کاراکتر باشد.';
    if (lower.contains('rate limit')) return 'تعداد درخواست‌ها زیاد است. کمی بعد دوباره تلاش کن.';
    return message;
  }

  InputDecoration _decoration(String label, {String? hint, Widget? suffix}) => InputDecoration(
    labelText: label,
    hintText: hint,
    suffixIcon: suffix,
    filled: true,
    fillColor: const Color(0xFFFAFCF8),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Color(0xFFE5EBE2))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Color(0xFFE5EBE2))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: _green, width: 1.4)),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('حساب کاربری واحد‌یاب', style: TextStyle(fontWeight: FontWeight.w800))),
    body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 28), children: [
        const SizedBox(height: 8),
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(color: _green, borderRadius: BorderRadius.circular(21)),
          child: const Icon(Icons.home_work_rounded, color: _lime, size: 34),
        ),
        const SizedBox(height: 20),
        Text(_signup ? 'ساخت حساب کاربری' : 'خوش برگشتی', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        Text(_signup ? 'با همان حساب وب‌سایت در واحد‌یاب ثبت‌نام کن.' : 'با حساب وب‌سایت واحد‌یاب وارد شو.', style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 20),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('ورود'), icon: Icon(Icons.login_rounded)),
            ButtonSegment(value: true, label: Text('ثبت‌نام'), icon: Icon(Icons.person_add_alt_1_rounded)),
          ],
          selected: {_signup},
          onSelectionChanged: _busy ? null : (values) => setState(() { _signup = values.first; _message = null; }),
        ),
        const SizedBox(height: 18),
        Form(key: _formKey, child: Column(children: [
          if (_signup) ...[
            TextFormField(controller: _name, decoration: _decoration('نام و نام خانوادگی'), textInputAction: TextInputAction.next, validator: (v) => (v == null || v.trim().length < 2) ? 'نام کامل را وارد کن.' : null),
            const SizedBox(height: 12),
            TextFormField(controller: _phone, keyboardType: TextInputType.phone, decoration: _decoration('شماره تلفن همراه', hint: 'مثلاً ۰۹۱۲۱۲۳۴۵۶۷'), textInputAction: TextInputAction.next, validator: (v) => _normalizePhone(v ?? '').replaceAll(RegExp(r'[^0-9]'), '').length < 10 ? 'شماره تماس معتبر وارد کن.' : null),
            const SizedBox(height: 14),
            Align(alignment: Alignment.centerRight, child: Text('نوع حساب کاربری', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800))),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              _roleChip('individual', 'خریدار یا مستأجر'),
              _roleChip('agent', 'مشاور املاک'),
              _roleChip('agency', 'آژانس املاک'),
            ]),
            if (_accountType == 'agency') ...[
              const SizedBox(height: 12),
              TextFormField(controller: _agency, decoration: _decoration('نام آژانس املاک'), validator: (v) => _accountType == 'agency' && (v == null || v.trim().length < 2) ? 'نام آژانس را وارد کن.' : null),
            ],
            const SizedBox(height: 12),
          ],
          TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, textDirection: TextDirection.ltr, decoration: _decoration('ایمیل', hint: 'name@example.com'), validator: (v) => v == null || !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim()) ? 'ایمیل معتبر وارد کن.' : null),
          const SizedBox(height: 12),
          TextFormField(controller: _password, obscureText: _obscure, decoration: _decoration('رمز عبور', hint: 'حداقل ۸ کاراکتر', suffix: IconButton(icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setState(() => _obscure = !_obscure))), validator: (v) => v == null || v.length < 8 ? 'رمز عبور باید حداقل ۸ کاراکتر باشد.' : null),
          if (_signup) ...[
            const SizedBox(height: 12),
            TextFormField(controller: _confirm, obscureText: true, decoration: _decoration('تکرار رمز عبور'), validator: (v) => v != _password.text ? 'رمز عبور و تکرار آن یکسان نیستند.' : null),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _acceptedTerms,
              onChanged: _busy ? null : (v) => setState(() => _acceptedTerms = v ?? false),
              title: const Text('شرایط و قوانین واحد‌یاب را می‌پذیرم.', style: TextStyle(fontSize: 12)),
            ),
          ],
          if (_message != null) ...[
            const SizedBox(height: 8),
            Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: _messageIsError ? const Color(0xFFFFF0ED) : const Color(0xFFF0F6E8), borderRadius: BorderRadius.circular(12)), child: Text(_message!, style: TextStyle(color: _messageIsError ? const Color(0xFF9D3F32) : _green, fontSize: 12, height: 1.8))),
          ],
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, height: 50, child: FilledButton(
            onPressed: _busy ? null : _submit,
            style: FilledButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
            child: _busy ? const SizedBox(width: 21, height: 21, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(_signup ? 'ایجاد حساب کاربری' : 'ورود به حساب', style: const TextStyle(fontWeight: FontWeight.w800)),
          )),
        ])),
      ]),
    ))),
  );

  Widget _roleChip(String value, String label) => ChoiceChip(
    label: Text(label),
    selected: _accountType == value,
    onSelected: _busy ? null : (_) => setState(() => _accountType = value),
    selectedColor: _lime.withValues(alpha: .35),
    side: BorderSide(color: _accountType == value ? _green : const Color(0xFFE5EBE2)),
  );
}
