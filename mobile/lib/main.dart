import 'error_messages.dart';
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_screen.dart';
import 'app_shell.dart';
import 'push_notification_service.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
const green = Color(0xFF244B35);
const lime = Color(0xFFB6DF62);
const background = Color(0xFFF6F8F4);
final GlobalKey<NavigatorState> vyNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final configured = supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  if (configured) {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(authFlowType: AuthFlowType.pkce),
    );
  }
  if (configured && VyPushNotifications.isConfigured) {
    try {
      await VyPushNotifications.initialize(onNotificationTap: (_) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final navigator = vyNavigatorKey.currentState;
          if (navigator != null) {
            navigator.push(MaterialPageRoute(builder: (_) => const NotificationsScreen()));
          }
        });
      });
    } catch (_) {
      // Push is optional; the core app must remain usable if Firebase is unavailable.
    }
  }
  runApp(VahedYabApp(backendConfigured: configured));
}

class VahedYabApp extends StatelessWidget {
  const VahedYabApp({super.key, required this.backendConfigured});
  final bool backendConfigured;

  @override
  Widget build(BuildContext context) {
    final base = ThemeData.light();
    final textTheme = base.textTheme.apply(fontFamily: 'Estedad');
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: vyNavigatorKey,
      title: 'واحد‌یاب',
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR'), Locale('en', 'US')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Estedad',
        textTheme: textTheme,
        primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Estedad'),
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(seedColor: green, primary: green, secondary: lime),
        appBarTheme: const AppBarTheme(centerTitle: false, backgroundColor: background),
        inputDecorationTheme: InputDecorationTheme(
          labelStyle: textTheme.bodyMedium,
          hintStyle: textTheme.bodyMedium?.copyWith(color: Colors.black45),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: lime.withValues(alpha: .28),
          labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ),
      ),
      home: backendConfigured ? const SessionGate() : const SetupPage(),
    );
  }
}

class SessionGate extends StatelessWidget {
  const SessionGate({super.key});
  @override
  Widget build(BuildContext context) => const VahedYabShell();
}

class PasswordResetScreen extends StatefulWidget {
  const PasswordResetScreen({super.key});
  @override
  State<PasswordResetScreen> createState() => _PasswordResetScreenState();
}

class _PasswordResetScreenState extends State<PasswordResetScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  String? _message;
  bool _isError = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _savePassword() async {
    if (_password.text.length < 8 || _password.text != _confirm.text) {
      setState(() {
        _message = _password.text.length < 8
            ? 'رمز عبور باید حداقل ۸ کاراکتر باشد.'
            : 'رمز عبور و تکرار آن یکسان نیستند.';
        _isError = true;
      });
      return;
    }
    setState(() { _busy = true; _message = null; });
    try {
      await Supabase.instance.client.auth.updateUser(UserAttributes(password: _password.text));
      await Supabase.instance.client.auth.signOut();
      if (mounted) setState(() { _message = 'رمز عبور با موفقیت تغییر کرد. اکنون با رمز جدید وارد شو.'; _isError = false; });
    } on AuthException catch (error) {
      if (mounted) setState(() { _message = vyFriendlyError(error,action:'تغییر رمز عبور'); _isError = true; });
    } catch (_) {
      if (mounted) setState(() { _message = 'تغییر رمز عبور انجام نشد. دوباره تلاش کن.'; _isError = true; });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('بازیابی رمز عبور')),
    body: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(24), children: [
        const BrandMark(), const SizedBox(height: 22),
        const Text('انتخاب رمز عبور جدید', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        const Text('رمز جدید را وارد و برای تأیید دوباره تکرار کن.'),
        const SizedBox(height: 22),
        TextField(controller: _password, obscureText: _obscure, decoration: InputDecoration(
          labelText: 'رمز عبور جدید',
          suffixIcon: IconButton(onPressed: () => setState(() => _obscure = !_obscure), icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined)),
        )),
        const SizedBox(height: 12),
        TextField(controller: _confirm, obscureText: true, decoration: const InputDecoration(labelText: 'تکرار رمز عبور جدید')),
        if (_message != null) ...[
          const SizedBox(height: 14),
          Text(_message!, style: TextStyle(color: _isError ? Colors.red.shade700 : green)),
        ],
        const SizedBox(height: 18),
        FilledButton(onPressed: _busy ? null : _savePassword, child: _busy ? const CircularProgressIndicator() : const Text('ذخیره رمز عبور جدید')),
      ]),
    )),
  );
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: 44, height: 44,
    decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(14)),
    child: const Icon(Icons.home_work_rounded, color: lime, size: 25),
  );
}

class SetupPage extends StatelessWidget {
  const SetupPage({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Padding(
    padding: EdgeInsets.all(28),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      BrandMark(), SizedBox(height: 18),
      Text('واحد‌یاب', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
      SizedBox(height: 8),
      Text('تنظیمات اتصال به سرویس اصلی هنوز پیکربندی نشده است.', textAlign: TextAlign.center),
    ]),
  )));
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}
class _AppShellState extends State<AppShell> {
  int selected = 0;
  late final pages = [const HomePage(), const CreateListingPage(), AccountPage(onChanged: () => setState(() {}))];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: IndexedStack(index: selected, children: pages)),
    bottomNavigationBar: NavigationBar(
      selectedIndex: selected,
      onDestinationSelected: (value) => setState(() => selected = value),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'خانه'),
        NavigationDestination(icon: Icon(Icons.add_home_work_outlined), selectedIcon: Icon(Icons.add_home_work_rounded), label: 'ثبت آگهی'),
        NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'حساب کاربری'),
      ],
    ),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  late Future<List<Map<String, dynamic>>> future;
  @override
  void initState() { super.initState(); future = loadListings(); }

  Future<List<Map<String, dynamic>>> loadListings() async {
    final rows = await Supabase.instance.client.from('vahedyab_listings')
      .select('id,title,city,neighborhood,property_type,transaction_type,transaction_types,price_total,deposit_amount,rent_amount,area_sqm,bedrooms,status,published_at')
      .eq('status', 'published').order('published_at', ascending: false).limit(12);
    return List<Map<String, dynamic>>.from(rows);
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () async { final next = loadListings(); setState(() => future = next); await next; },
    child: CustomScrollView(physics: const AlwaysScrollableScrollPhysics(), slivers: [
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const BrandMark(), const SizedBox(width: 11), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('واحد‌یاب', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: green)),
            Text('خانه‌ای برای هر تصمیم', style: TextStyle(fontSize: 11, color: Colors.black54)),
          ])), IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded))]),
          const SizedBox(height: 25),
          const Text('ملک بعدی‌ات را پیدا کن', style: TextStyle(fontSize: 25, height: 1.5, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          const Text('جست‌وجوی خرید، فروش، رهن، اجاره و تهاتر', style: TextStyle(color: Colors.black54, fontSize: 12)),
          const SizedBox(height: 18),
          Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE8EEE8))), child: const Row(children: [Icon(Icons.search, color: green), SizedBox(width: 10), Expanded(child: Text('شهر، محله یا نوع ملک را جست‌وجو کن', style: TextStyle(fontSize: 12, color: Colors.black45))), Icon(Icons.tune, color: green)])),
          const SizedBox(height: 25),
          const Text('تازه‌ترین آگهی‌ها', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('آگهی‌های منتشرشده در واحد‌یاب', style: TextStyle(fontSize: 11, color: Colors.black54)),
        ]),
      )),
      FutureBuilder<List<Map<String, dynamic>>>(future: future, builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
        if (snapshot.hasError) return const SliverFillRemaining(child: Center(child: Padding(padding: EdgeInsets.all(24), child: Text('دریافت آگهی‌ها با خطا روبه‌رو شد. برای تلاش دوباره صفحه را به پایین بکش.', textAlign: TextAlign.center))));
        final rows = snapshot.data ?? [];
        if (rows.isEmpty) return const SliverFillRemaining(child: Center(child: Text('هنوز آگهی منتشرشده‌ای وجود ندارد.')));
        return SliverPadding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 28), sliver: SliverList.separated(
          itemCount: rows.length, separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) => ListingCard(row: rows[i]),
        ));
      }),
    ]),
  );
}

class ListingCard extends StatelessWidget {
  const ListingCard({super.key, required this.row});
  final Map<String, dynamic> row;
  @override
  Widget build(BuildContext context) {
    final place = [row['neighborhood'], row['city']].where((x) => x != null && x.toString().isNotEmpty).join('، ');
    final facts = [if (row['area_sqm'] != null) '${row['area_sqm']} متر', if (row['bedrooms'] != null) '${row['bedrooms']} خواب'].join('  •  ');
    return Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE8EEE8))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(height: 140, decoration: BoxDecoration(color: const Color(0xFFEAF0E5), borderRadius: BorderRadius.circular(13)), child: const Center(child: Icon(Icons.home_work_outlined, size: 42, color: green))),
      const SizedBox(height: 12), Text(row['title']?.toString() ?? 'آگهی ملک', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
      if (place.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 5), child: Text(place, style: const TextStyle(fontSize: 11, color: Colors.black54))),
      if (facts.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 7), child: Text(facts, style: const TextStyle(fontSize: 11, color: green))),
    ]));
  }
}

class AccountPage extends StatefulWidget {
  const AccountPage({super.key, required this.onChanged});
  final VoidCallback onChanged;
  @override
  State<AccountPage> createState() => _AccountPageState();
}
class _AccountPageState extends State<AccountPage> {
  Future<void> _openAuth({bool signup = false}) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => AuthScreen(initialSignup: signup, onAuthenticated: () {
      Navigator.of(context).pop();
    })));
    if (mounted) { setState(() {}); widget.onChanged(); }
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      return ListView(padding: const EdgeInsets.all(20), children: [
        const Text('حساب کاربری', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        const Text('برای ثبت آگهی و مدیریت امکانات حساب، وارد واحد‌یاب شو. برای دیدن آگهی‌های عمومی نیازی به ورود نیست.'),
        const SizedBox(height: 20),
        FilledButton(onPressed: () => _openAuth(), child: const Text('ورود به حساب')),
        const SizedBox(height: 10),
        OutlinedButton(onPressed: () => _openAuth(signup: true), child: const Text('ساخت حساب کاربری')),
      ]);
    }
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('حساب کاربری', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
      const SizedBox(height: 16),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Row(children: [
        const CircleAvatar(backgroundColor: Color(0xFFEAF0E5), child: Icon(Icons.person, color: green)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(user.userMetadata?['display_name']?.toString() ?? 'کاربر واحد‌یاب', style: const TextStyle(fontWeight: FontWeight.w800)),
          Text(user.email ?? '', textDirection: TextDirection.ltr, style: const TextStyle(color: Colors.black54, fontSize: 12)),
        ])),
      ])),
      const SizedBox(height: 18),
      OutlinedButton.icon(onPressed: () async { await Supabase.instance.client.auth.signOut(); if (mounted) setState(() {}); }, icon: const Icon(Icons.logout_rounded), label: const Text('خروج از حساب')),
    ]);
  }
}

class CreateListingPage extends StatelessWidget {
  const CreateListingPage({super.key});
  @override
  Widget build(BuildContext context) {
    final signedIn = Supabase.instance.client.auth.currentUser != null;
    return Center(child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.add_home_work_outlined, size: 52, color: green),
        const SizedBox(height: 12),
        Text(signedIn ? 'ثبت آگهی' : 'برای ثبت آگهی وارد حساب شو', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(signedIn ? 'فرم ثبت آگهی در مرحله بعد تکمیل می‌شود.' : 'مشاهده آگهی‌ها بدون ورود آزاد است.'),
        if (!signedIn) ...[
          const SizedBox(height: 16),
          FilledButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AuthScreen(onAuthenticated: () => Navigator.of(context).pop()))), child: const Text('ورود یا ثبت‌نام')),
        ],
      ]),
    ));
  }
}
