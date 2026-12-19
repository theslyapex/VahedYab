import 'error_messages.dart';
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

const _green = Color(0xFF244B35);
const _lime = Color(0xFFB6DF62);
const _redirect = 'ir.alishams.vahedyab://auth-callback';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.onAuthenticated, this.initialSignup = false});
  final VoidCallback onAuthenticated;
  final bool initialSignup;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _agency = TextEditingController();
  late bool _signup = widget.initialSignup;
  bool _busy = false;
  bool _obscure = true;
  bool _accepted = false;
  bool _awaitingConfirmation = false;
  String _accountType = 'individual';
  String? _message;
  bool _isError = false;

  SupabaseClient get _client => Supabase.instance.client;

  static final Uri _termsUri = Uri.parse('https://vahedyab.alishams.ir/terms');

  Future<void> _openTerms() async {
    try {
      final opened = await launchUrl(_termsUri, mode: LaunchMode.inAppBrowserView);
      if (!opened && mounted) {
        final externalOpened = await launchUrl(_termsUri, mode: LaunchMode.externalApplication);
        if (!externalOpened && mounted) {
          _messageToUser('باز کردن شرایط و قوانین ممکن نشد. دوباره تلاش کن.', error: true);
        }
      }
    } catch (_) {
      if (mounted) _messageToUser('باز کردن شرایط و قوانین ممکن نشد. اتصال اینترنت را بررسی کن.', error: true);
    }
  }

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

  String _digits(String value) {
    const fa = '۰۱۲۳۴۵۶۷۸۹';
    const ar = '٠١٢٣٤٥٦٧٨٩';
    return value.split('').map((c) {
      final f = fa.indexOf(c);
      if (f >= 0) return f.toString();
      final a = ar.indexOf(c);
      if (a >= 0) return a.toString();
      return c;
    }).join();
  }

  void _messageToUser(String value, {bool error = false}) {
    if (!mounted) return;
    setState(() {
      _message = value;
      _isError = error;
    });
  }

  String _authError(String value) {
    final text = value.toLowerCase();
    if (text.contains('invalid login credentials')) return 'ایمیل یا رمز عبور صحیح نیست.';
    if (text.contains('user already registered')) return 'این ایمیل قبلاً ثبت‌نام کرده است.';
    if (text.contains('email not confirmed')) return 'ابتدا ایمیل حساب را تأیید کن.';
    if (text.contains('rate limit')) return 'تعداد درخواست‌ها زیاد است. کمی بعد دوباره تلاش کن.';
    return vyFriendlyError(value, action: 'ورود یا ثبت‌نام');
  }

  Future<void> _saveProfile(User user) async {
    final data = user.userMetadata ?? const <String, dynamic>{};
    await _client.from('vahedyab_profiles').upsert({
      'user_id': user.id,
      'display_name': data['display_name']?.toString() ?? '',
      'phone': data['phone']?.toString(),
      'account_type': data['account_type']?.toString() ?? 'individual',
      'agency_name': data['agency_name']?.toString(),
    });
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_signup && !_accepted) {
      _messageToUser('برای ثبت‌نام باید شرایط و قوانین را بپذیری.', error: true);
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      if (_signup) {
        final metadata = <String, dynamic>{
          'display_name': _name.text.trim(),
          'phone': _digits(_phone.text.trim()),
          'account_type': _accountType,
          'agency_name': _accountType == 'agency' ? _agency.text.trim() : null,
          'terms_accepted': true,
          'terms_version': 'current',
        };
        final result = await _client.auth.signUp(
          email: _email.text.trim(),
          password: _password.text,
          emailRedirectTo: _redirect,
          data: metadata,
        );
        if (result.user == null) {
          throw const AuthException('حساب کاربری ایجاد نشد.');
        }
        if (result.session != null) {
          await _saveProfile(result.user!);
          widget.onAuthenticated();
        } else {
          setState(() => _awaitingConfirmation = true);
          _messageToUser('حساب ایجاد شد. ایمیل تأیید را بررسی کن و سپس وارد شو.');
        }
      } else {
        final result = await _client.auth.signInWithPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        if (result.user != null) await _saveProfile(result.user!);
        widget.onAuthenticated();
      }
    } on AuthException catch (e) {
      _messageToUser(_authError(e.message), error: true);
    } on PostgrestException catch (e) {
      _messageToUser(vyFriendlyError(e,action:'ذخیره اطلاعات حساب'), error: true);
    } catch (_) {
      _messageToUser('ارتباط با سرویس واحد‌یاب برقرار نشد. اتصال اینترنت را بررسی کن.', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _email.text.trim();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      _messageToUser('ابتدا ایمیل معتبر حساب را وارد کن.', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await _client.auth.resetPasswordForEmail(email, redirectTo: _redirect);
      _messageToUser('لینک بازیابی رمز عبور ارسال شد. صندوق ورودی و هرزنامه را بررسی کن.');
    } on AuthException catch (e) {
      _messageToUser(_authError(e.message), error: true);
    } catch (_) {
      _messageToUser('ارسال لینک بازیابی انجام نشد. دوباره تلاش کن.', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resendConfirmation() async {
    final email = _email.text.trim();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      _messageToUser('ایمیل ثبت‌نام را وارد کن.', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await _client.auth.resend(
        type: OtpType.signup,
        email: email,
        emailRedirectTo: _redirect,
      );
      _messageToUser('ایمیل تأیید دوباره ارسال شد.');
    } on AuthException catch (e) {
      _messageToUser(_authError(e.message), error: true);
    } catch (_) {
      _messageToUser('ارسال ایمیل تأیید انجام نشد. کمی بعد تلاش کن.', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  InputDecoration _field(String label, {String? hint, Widget? suffix}) => InputDecoration(
    labelText: label,
    hintText: hint,
    suffixIcon: suffix,
    filled: true,
    fillColor: const Color(0xFFFAFCF8),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: Color(0xFFE5EBE2)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: _green, width: 1.4),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('حساب کاربری واحد‌یاب')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: Image.network(
                  'https://vahedyab.alishams.ir/images/vahedyab-logo.png',
                  width: 172,
                  height: 82,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Text(
                    'واحد‌یاب',
                    style: TextStyle(color: _green, fontSize: 25, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(_signup ? 'ساخت حساب کاربری' : 'خوش برگشتی',
                  style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text(_signup ? 'با همان حساب وب‌سایت ثبت‌نام کن.' : 'با حساب وب‌سایت واحد‌یاب وارد شو.'),
              const SizedBox(height: 18),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('ورود'), icon: Icon(Icons.login)),
                  ButtonSegment(value: true, label: Text('ثبت‌نام'), icon: Icon(Icons.person_add_alt_1)),
                ],
                selected: {_signup},
                onSelectionChanged: _busy ? null : (v) => setState(() {
                  _signup = v.first;
                  _message = null;
                }),
              ),
              const SizedBox(height: 18),
              Form(
                key: _form,
                child: Column(
                  children: [
                    if (_signup) ...[
                      TextFormField(
                        controller: _name,
                        decoration: _field('نام و نام خانوادگی'),
                        validator: (v) => v == null || v.trim().length < 2 ? 'نام کامل را وارد کن.' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        decoration: _field('شماره تلفن همراه'),
                        validator: (v) => _digits(v ?? '').replaceAll(RegExp(r'[^0-9]'), '').length < 10
                            ? 'شماره تماس معتبر وارد کن.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text('نوع حساب کاربری', style: Theme.of(context).textTheme.labelLarge),
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          _role('individual', 'خریدار یا مستأجر'),
                          _role('agent', 'مشاور املاک'),
                          _role('agency', 'آژانس املاک'),
                        ],
                      ),
                      if (_accountType == 'agency')
                        TextFormField(
                          controller: _agency,
                          decoration: _field('نام آژانس املاک'),
                          validator: (v) => v == null || v.trim().length < 2 ? 'نام آژانس را وارد کن.' : null,
                        ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _accepted,
                        onChanged: _busy ? null : (v) => setState(() => _accepted = v ?? false),
                        title: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text('شرایط و قوانین '),
                            InkWell(
                              onTap: _openTerms,
                              borderRadius: BorderRadius.circular(5),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 3, horizontal: 2),
                                child: Text(
                                  'واحد‌یاب',
                                  style: TextStyle(
                                    color: _green,
                                    fontWeight: FontWeight.w900,
                                    decoration: TextDecoration.underline,
                                    decorationColor: _green,
                                  ),
                                ),
                              ),
                            ),
                            const Text(' را می‌پذیرم.'),
                          ],
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                    ],
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      decoration: _field('ایمیل', hint: 'name@example.com'),
                      validator: (v) => v == null || !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim())
                          ? 'ایمیل معتبر وارد کن.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      obscureText: _obscure,
                      decoration: _field(
                        'رمز عبور',
                        suffix: IconButton(
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                        ),
                      ),
                      validator: (v) => v == null || v.length < 8 ? 'رمز عبور باید حداقل ۸ کاراکتر باشد.' : null,
                    ),
                    if (_signup) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _confirm,
                        obscureText: true,
                        decoration: _field('تکرار رمز عبور'),
                        validator: (v) => v != _password.text ? 'رمزها یکسان نیستند.' : null,
                      ),
                    ],
                    if (_message != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _isError ? const Color(0xFFFFF0ED) : const Color(0xFFF0F6E8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(_message!, style: TextStyle(color: _isError ? Colors.red.shade800 : _green)),
                      ),
                    ],
                    if (!_signup)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: _busy ? null : _resetPassword,
                          child: const Text('فراموشی رمز عبور؟'),
                        ),
                      ),
                    if (_awaitingConfirmation)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: _busy ? null : _resendConfirmation,
                          child: const Text('ارسال مجدد ایمیل تأیید'),
                        ),
                      ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                        onPressed: _busy ? null : _submit,
                        style: FilledButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.white),
                        child: _busy
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Text(_signup ? 'ایجاد حساب کاربری' : 'ورود به حساب'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _role(String value, String label) => ChoiceChip(
    label: Text(label),
    selected: _accountType == value,
    onSelected: _busy ? null : (_) => setState(() => _accountType = value),
    selectedColor: _lime.withValues(alpha: .35),
  );
}
