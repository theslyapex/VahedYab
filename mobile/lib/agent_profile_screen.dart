import 'package:flutter/material.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

const _agentGreen = Color(0xFF244B35);
const _agentLime = Color(0xFFB6DF62);
const _agentBg = Color(0xFFF6F8F4);
const _agentLine = Color(0xFFE7ECE5);
SupabaseClient get _agentDb => Supabase.instance.client;

String _agentDigits(String value) {
  const western = '0123456789', persian = '۰۱۲۳۴۵۶۷۸۹';
  return value.split('').map((c) { final i = western.indexOf(c); return i < 0 ? c : persian[i]; }).join();
}

String _agentDate(dynamic value) {
  if (value == null) return 'نامشخص';
  try {
    final d = DateTime.parse(value.toString()).toUtc().add(const Duration(hours: 3, minutes: 30));
    final j = Jalali.fromDateTime(d);
    return _agentDigits('${j.year}/${j.month.toString().padLeft(2, '0')}/${j.day.toString().padLeft(2, '0')}');
  } catch (_) { return 'نامشخص'; }
}

String _agentMoney(dynamic value) {
  final n = num.tryParse(value?.toString() ?? '');
  if (n == null || n == 0) return 'توافقی';
  return '${_agentDigits(n.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '،'))} تومان';
}

String _agentListingType(dynamic value) => switch (value?.toString()) {
  'sale' => 'فروش', 'rent' => 'اجاره', 'mortgage' => 'رهن کامل',
  'mortgage_rent' => 'رهن و اجاره', 'exchange' => 'تهاتر', _ => 'معامله ملکی'
};

String? _agentAvatarUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  return _agentDb.storage.from('user-avatars').getPublicUrl(path);
}

String? _agentListingImage(Map<String, dynamic> item) {
  final media = item['vahedyab_listing_media'];
  if (media is! List || media.isEmpty) return null;
  final sorted = [...media]..sort((a, b) => (b['is_cover'] == true ? 1 : 0).compareTo(a['is_cover'] == true ? 1 : 0));
  final path = sorted.first['storage_path']?.toString();
  if (path == null || path.isEmpty) return null;
  return _agentDb.storage.from('vahedyab-property-media').getPublicUrl(path);
}

class AgentsDirectoryScreen extends StatefulWidget {
  const AgentsDirectoryScreen({required this.onOpenListing, super.key});
  final ValueChanged<String> onOpenListing;
  @override State<AgentsDirectoryScreen> createState() => _AgentsDirectoryScreenState();
}

class _AgentsDirectoryScreenState extends State<AgentsDirectoryScreen> {
  late Future<List<Map<String, dynamic>>> future;
  String query = '';
  String type = 'all';
  @override void initState() { super.initState(); future = load(); }
  Future<List<Map<String, dynamic>>> load() async {
    final rows = await _agentDb.from('vahedyab_profiles')
      .select('user_id,display_name,avatar_path,account_type,agency_name,bio,city,province_name,verification_status')
      .eq('public_profile_enabled', true).eq('verification_status', 'verified')
      .inFilter('account_type', ['agent', 'agency']).order('verified_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }
  @override Widget build(BuildContext context) => Scaffold(
    backgroundColor: _agentBg,
    appBar: AppBar(title: const Text('مشاوران و آژانس‌ها', style: TextStyle(fontWeight: FontWeight.w900))),
    body: FutureBuilder<List<Map<String, dynamic>>>(future: future, builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
      if (snapshot.hasError) return _AgentMessage(icon: Icons.cloud_off_outlined, title: 'دریافت متخصصان ممکن نشد', subtitle: 'اتصال را بررسی کن و دوباره تلاش کن.', onRetry: () => setState(() => future = load()));
      final all = snapshot.data ?? [];
      final normalized = query.trim().toLowerCase();
      final rows = all.where((p) {
        final matchesType = type == 'all' || p['account_type'] == type;
        final haystack = [p['display_name'], p['agency_name'], p['city'], p['province_name']].whereType<String>().join(' ').toLowerCase();
        return matchesType && (normalized.isEmpty || haystack.contains(normalized));
      }).toList();
      return RefreshIndicator(
        onRefresh: () async { final f = load(); setState(() => future = f); await f; },
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 28), children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF173A28), Color(0xFF326344)], begin: Alignment.topRight, end: Alignment.bottomLeft),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: _agentGreen.withValues(alpha: .17), blurRadius: 24, offset: const Offset(0, 10))],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 44, height: 44, padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(15)), child: Image.network('https://img.icons8.com/office30/1200/real-estate.jpg', fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Icon(Icons.apartment_rounded, color: _agentLime, size: 25))),
                const Spacer(),
                const Icon(Icons.verified_rounded, color: _agentLime, size: 20),
                const SizedBox(width: 5),
                const Text('شبکه متخصصان تأییدشده', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 18),
              const Text('متخصص درست را پیدا کن', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              const Text('پروفایل حرفه‌ای، محدوده فعالیت و فایل‌های هر مشاور و آژانس را یک‌جا ببین.', style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.9)),
              const SizedBox(height: 16),
              Row(children: [
                _AgentHeroMetric(value: _agentDigits(all.length.toString()), label: 'پروفایل فعال'),
                const SizedBox(width: 10),
                const _AgentHeroMetric(value: '۳۱', label: 'استان کشور'),
              ]),
            ]),
          ),
          const SizedBox(height: 16),
          TextField(
            onChanged: (v) => setState(() => query = v),
            decoration: InputDecoration(
              hintText: 'نام مشاور، آژانس یا شهر',
              prefixIcon: const Icon(Icons.search_rounded, color: _agentGreen),
              filled: true, fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: _agentLine)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: _agentLine)),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 8, children: [
            _AgentFilterChip(label: 'همه', selected: type == 'all', onTap: () => setState(() => type = 'all')),
            _AgentFilterChip(label: 'مشاوران', selected: type == 'agent', onTap: () => setState(() => type = 'agent')),
            _AgentFilterChip(label: 'آژانس‌ها', selected: type == 'agency', onTap: () => setState(() => type = 'agency')),
          ]),
          const SizedBox(height: 18),
          Row(children: [
            const Expanded(child: Text('متخصصان املاک', style: TextStyle(color: _agentGreen, fontSize: 17, fontWeight: FontWeight.w900))),
            Text('${_agentDigits(rows.length.toString())} پروفایل', style: const TextStyle(color: Colors.black45, fontSize: 11)),
          ]),
          const SizedBox(height: 10),
          if (rows.isEmpty) const _AgentMessage(icon: Icons.person_search_outlined, title: 'موردی پیدا نشد', subtitle: 'عبارت جست‌وجو یا نوع فعالیت را تغییر بده.')
          else ...rows.map((p) => Padding(
            padding: const EdgeInsets.only(bottom: 11),
            child: _AgentDirectoryCard(profile: p, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AgentProfileScreen(userId: p['user_id'].toString(), onOpenListing: widget.onOpenListing)))),
          )),
          const SizedBox(height: 12),
          const Text('نشان تأیید واحد‌یاب جایگزین استعلام مجوز رسمی یا بررسی مستقل مدارک پیش از معامله نیست.', style: TextStyle(color: Colors.black45, fontSize: 10, height: 1.8)),
        ]),
      );
    }),
  );
}

class AgentProfileScreen extends StatefulWidget {
  const AgentProfileScreen({required this.userId, required this.onOpenListing, super.key});
  final String userId;
  final ValueChanged<String> onOpenListing;
  @override State<AgentProfileScreen> createState() => _AgentProfileScreenState();
}

class _AgentProfileScreenState extends State<AgentProfileScreen> {
  late Future<Map<String, dynamic>> future;
  @override void initState() { super.initState(); future = load(); }
  Future<Map<String, dynamic>> load() async {
    final profile = await _agentDb.from('vahedyab_profiles')
      .select('user_id,display_name,avatar_path,account_type,created_at,bio,agency_name,website,verification_status,verified_at,public_profile_enabled,city,province_name,county_name')
      .eq('user_id', widget.userId).eq('public_profile_enabled', true).eq('verification_status', 'verified')
      .inFilter('account_type', ['agent', 'agency']).maybeSingle();
    if (profile == null) throw Exception('این پروفایل عمومی در دسترس نیست.');
    final listingsFuture = _agentDb.from('vahedyab_listings')
      .select('id,title,transaction_type,city,neighborhood,area_sqm,bedrooms,price_total,deposit_amount,rent_amount,vahedyab_listing_media(storage_path,is_cover)')
      .eq('owner_id', widget.userId).eq('status', 'published').order('published_at', ascending: false);
    final isAgency = profile['account_type'] == 'agency';
    final agencyName = (profile['agency_name'] ?? '').toString().trim();
    final Future<List<Map<String, dynamic>>> teamFuture = isAgency && agencyName.isNotEmpty
      ? _agentDb.from('vahedyab_profiles').select('user_id,display_name,avatar_path,city,province_name,verification_status')
          .eq('agency_name', agencyName).eq('account_type', 'agent').eq('public_profile_enabled', true).eq('verification_status', 'verified')
          .order('verified_at', ascending: false).then((r) => List<Map<String, dynamic>>.from(r))
      : Future.value(<Map<String, dynamic>>[]);
    final Future<Map<String, dynamic>?> agencyFuture = !isAgency && agencyName.isNotEmpty
      ? _agentDb.from('vahedyab_profiles').select('user_id,display_name,avatar_path,city,province_name,verification_status')
          .eq('agency_name', agencyName).eq('account_type', 'agency').eq('public_profile_enabled', true).eq('verification_status', 'verified')
          .maybeSingle()
      : Future.value(null);
    final results = await Future.wait<dynamic>([listingsFuture, teamFuture, agencyFuture]);
    return {
      'profile': Map<String, dynamic>.from(profile),
      'listings': List<Map<String, dynamic>>.from(results[0] as List),
      'team': results[1] as List<Map<String, dynamic>>,
      'agency': results[2] as Map<String, dynamic>?,
    };
  }

  @override Widget build(BuildContext context) => Scaffold(
    backgroundColor: _agentBg,
    appBar: AppBar(title: const Text('پروفایل حرفه‌ای', style: TextStyle(fontWeight: FontWeight.w900))),
    body: FutureBuilder<Map<String, dynamic>>(future: future, builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
      if (snapshot.hasError || !snapshot.hasData) return _AgentMessage(
        icon: Icons.person_off_outlined, title: 'پروفایل در دسترس نیست',
        subtitle: 'این حساب پروفایل عمومی تأییدشده‌ای برای نمایش ندارد.',
        onRetry: () => setState(() => future = load()),
      );
      final data = snapshot.data!;
      final p = data['profile'] as Map<String, dynamic>;
      final listings = data['listings'] as List<Map<String, dynamic>>;
      final team = data['team'] as List<Map<String, dynamic>>;
      final agency = data['agency'] as Map<String, dynamic>?;
      final isAgency = p['account_type'] == 'agency';
      final name = (isAgency ? p['agency_name'] : p['display_name'])?.toString().trim().isNotEmpty == true
        ? (isAgency ? p['agency_name'] : p['display_name']).toString()
        : (isAgency ? 'آژانس املاک' : 'مشاور املاک');
      final location = [p['city'], p['county_name'], p['province_name']].where((v) => v != null && v.toString().trim().isNotEmpty).join('، ');
      final avatar = _agentAvatarUrl(p['avatar_path']?.toString());
      final website = p['website']?.toString().trim() ?? '';
      return RefreshIndicator(
        onRefresh: () async { final f = load(); setState(() => future = f); await f; },
        child: ListView(padding: const EdgeInsets.fromLTRB(15, 12, 15, 30), children: [
          Container(
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF163A27), Color(0xFF315F40), Color(0xFF47794C)], begin: Alignment.topRight, end: Alignment.bottomLeft),
              borderRadius: BorderRadius.circular(26),
              boxShadow: [BoxShadow(color: _agentGreen.withValues(alpha: .18), blurRadius: 25, offset: const Offset(0, 12))],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 76, height: 76, padding: const EdgeInsets.all(3), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _agentLime, width: 2)),
                  child: ClipOval(child: avatar == null ? Container(color: Colors.white.withValues(alpha: .13), child: Icon(isAgency ? Icons.apartment_rounded : Icons.real_estate_agent_rounded, color: _agentLime, size: 37)) : Image.network(avatar, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: Colors.white12, child: Icon(isAgency ? Icons.apartment_rounded : Icons.real_estate_agent_rounded, color: _agentLime, size: 35))))),
                const SizedBox(width: 13),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(isAgency ? 'مجموعه فعال املاک' : 'متخصص معاملات ملکی', style: const TextStyle(color: _agentLime, fontSize: 10, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 5),
                  Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.verified_rounded, color: _agentLime, size: 15),
                    const SizedBox(width: 4),
                    const Flexible(child: Text('هویت حرفه‌ای تأییدشده', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w700))),
                  ]),
                ])),
              ]),
              const SizedBox(height: 15),
              if (location.isNotEmpty) Row(children: [const Icon(Icons.location_on_outlined, color: Colors.white70, size: 16), const SizedBox(width: 6), Expanded(child: Text(location, style: const TextStyle(color: Colors.white, fontSize: 11)))]),
              if (!isAgency && (p['agency_name']?.toString().isNotEmpty ?? false)) Padding(
                padding: const EdgeInsets.only(top: 9),
                child: Row(children: [
                  const Icon(Icons.business_outlined, color: Colors.white70, size: 16), const SizedBox(width: 6),
                  Expanded(child: Text(p['agency_name'].toString(), style: const TextStyle(color: Colors.white, fontSize: 11))),
                  if (agency != null) TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AgentProfileScreen(userId: agency['user_id'].toString(), onOpenListing: widget.onOpenListing))), child: const Text('صفحه آژانس', style: TextStyle(color: _agentLime, fontSize: 10, fontWeight: FontWeight.w900))),
                ]),
              ),
              const SizedBox(height: 16),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _AgentTrustPill(icon: Icons.shield_outlined, label: 'عضو تأییدشده'),
                _AgentTrustPill(icon: Icons.calendar_month_outlined, label: 'عضویت از ${_agentDate(p['created_at'])}'),
                _AgentTrustPill(icon: Icons.home_work_outlined, label: '${_agentDigits(listings.length.toString())} آگهی فعال'),
              ]),
              if (website.isNotEmpty) Align(alignment: Alignment.centerLeft, child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextButton.icon(
                  onPressed: () async { final uri = Uri.tryParse(website); if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) await launchUrl(uri, mode: LaunchMode.externalApplication); },
                  icon: const Icon(Icons.language_rounded, color: _agentLime, size: 17),
                  label: const Text('وب‌سایت رسمی', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                ),
              )),
            ]),
          ),
          const SizedBox(height: 13),
          Row(children: [
            Expanded(child: _AgentStatCard(icon: Icons.home_work_outlined, label: 'فایل‌های فعال', value: _agentDigits(listings.length.toString()))),
            const SizedBox(width: 9),
            Expanded(child: _AgentStatCard(icon: Icons.location_on_outlined, label: 'محدوده فعالیت', value: (p['city'] ?? p['province_name'] ?? 'ثبت نشده').toString())),
            const SizedBox(width: 9),
            Expanded(child: _AgentStatCard(icon: Icons.verified_user_outlined, label: 'اعتبار حرفه‌ای', value: 'تأییدشده')),
          ]),
          const SizedBox(height: 18),
          _AgentSectionTitle(kicker: 'آشنایی بیشتر', title: isAgency ? 'درباره این آژانس' : 'درباره این مشاور', icon: Icons.account_box_outlined),
          Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: _agentPanelDecoration(), child: Text(
            (p['bio']?.toString().trim().isNotEmpty ?? false) ? p['bio'].toString() : (isAgency ? 'اطلاعات معرفی این آژانس هنوز تکمیل نشده است.' : 'اطلاعات معرفی این مشاور هنوز تکمیل نشده است.'),
            style: const TextStyle(color: Color(0xFF435047), fontSize: 12, height: 2),
          )),
          if (isAgency && team.isNotEmpty) ...[
            const SizedBox(height: 18),
            _AgentSectionTitle(kicker: 'تیم مجموعه', title: 'مشاوران این آژانس', icon: Icons.groups_2_outlined),
            ...team.map((member) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _AgentDirectoryCard(profile: member, subtitle: 'عضو تیم ${name}', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AgentProfileScreen(userId: member['user_id'].toString(), onOpenListing: widget.onOpenListing)))),
            )),
          ],
          const SizedBox(height: 18),
          _AgentSectionTitle(kicker: 'فرصت‌های ملکی', title: 'آگهی‌های منتشرشده', icon: Icons.apartment_outlined, trailing: '${_agentDigits(listings.length.toString())} فایل'),
          if (listings.isEmpty) Container(padding: const EdgeInsets.all(22), decoration: _agentPanelDecoration(), child: const Center(child: Text('در حال حاضر آگهی فعالی منتشر نشده است.', style: TextStyle(color: Colors.black54, fontSize: 11))))
          else ...listings.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 11),
            child: _AgentListingCard(item: item, onTap: () => widget.onOpenListing(item['id'].toString())),
          )),
          const SizedBox(height: 18),
          _AgentSectionTitle(kicker: 'اطلاعات قابل مشاهده', title: 'مشخصات حرفه‌ای', icon: Icons.fact_check_outlined),
          Container(padding: const EdgeInsets.all(16), decoration: _agentPanelDecoration(), child: Column(children: [
            _AgentInfoRow(label: 'نوع حساب', value: isAgency ? 'آژانس املاک' : 'مشاور املاک'),
            _AgentInfoRow(label: 'وضعیت هویت', value: 'تأییدشده'),
            _AgentInfoRow(label: 'استان فعالیت', value: p['province_name']?.toString() ?? 'ثبت نشده'),
            _AgentInfoRow(label: 'شهرستان', value: p['county_name']?.toString() ?? 'ثبت نشده'),
            _AgentInfoRow(label: 'شهر', value: p['city']?.toString() ?? 'ثبت نشده'),
            _AgentInfoRow(label: 'عضویت در واحد‌یاب', value: _agentDate(p['created_at']), last: true),
            const SizedBox(height: 10),
            const Text('اطلاعات تماس خصوصی و شماره پروانه در این صفحه عمومی نمایش داده نمی‌شود.', style: TextStyle(color: Colors.black45, fontSize: 10, height: 1.8)),
          ])),
          const SizedBox(height: 15),
          const Text('نشان تأیید واحد‌یاب جایگزین استعلام رسمی مجوز یا بررسی مستقل هویت و مدارک پیش از معامله نیست.', style: TextStyle(color: Colors.black45, fontSize: 10, height: 1.8)),
        ]),
      );
    }),
  );
}

BoxDecoration _agentPanelDecoration() => BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: _agentLine), boxShadow: [BoxShadow(color: _agentGreen.withValues(alpha: .035), blurRadius: 18, offset: const Offset(0, 6))]);

class _AgentDirectoryCard extends StatelessWidget {
  const _AgentDirectoryCard({required this.profile, required this.onTap, this.subtitle});
  final Map<String, dynamic> profile; final VoidCallback onTap; final String? subtitle;
  @override Widget build(BuildContext context) {
    final agency = profile['account_type'] == 'agency';
    final name = (agency ? profile['agency_name'] : profile['display_name'])?.toString().trim().isNotEmpty == true
      ? (agency ? profile['agency_name'] : profile['display_name']).toString() : (agency ? 'آژانس املاک' : 'مشاور املاک');
    final avatar = _agentAvatarUrl(profile['avatar_path']?.toString());
    final location = [profile['city'], profile['province_name']].where((v) => v != null && v.toString().isNotEmpty).join('، ');
    return Material(color: Colors.white, borderRadius: BorderRadius.circular(19), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(19), child: Container(
      padding: const EdgeInsets.all(13), decoration: BoxDecoration(borderRadius: BorderRadius.circular(19), border: Border.all(color: _agentLine)),
      child: Row(children: [
        ClipRRect(borderRadius: BorderRadius.circular(16), child: SizedBox(width: 58, height: 58, child: avatar == null ? Container(color: const Color(0xFFEAF1E5), child: Icon(agency ? Icons.apartment_rounded : Icons.real_estate_agent_rounded, color: _agentGreen, size: 27)) : Image.network(avatar, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: const Color(0xFFEAF1E5), child: Icon(agency ? Icons.apartment_rounded : Icons.real_estate_agent_rounded, color: _agentGreen))))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _agentGreen, fontWeight: FontWeight.w900, fontSize: 13)),
          const SizedBox(height: 4),
          Text(subtitle ?? (agency ? 'آژانس املاک تأییدشده' : (profile['agency_name']?.toString().isNotEmpty == true ? profile['agency_name'].toString() : 'مشاور املاک تأییدشده')), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black54, fontSize: 10)),
          if (location.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 5), child: Row(children: [const Icon(Icons.location_on_outlined, size: 13, color: Colors.black45), const SizedBox(width: 3), Expanded(child: Text(location, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black45, fontSize: 10)))])),
        ])),
        const SizedBox(width: 8),
        const Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.verified_rounded, color: _agentGreen, size: 18), SizedBox(height: 5), Icon(Icons.chevron_left_rounded, color: Colors.black38)]),
      ]),
    )));
  }
}

class _AgentListingCard extends StatelessWidget {
  const _AgentListingCard({required this.item, required this.onTap});
  final Map<String, dynamic> item; final VoidCallback onTap;
  @override Widget build(BuildContext context) {
    final image = _agentListingImage(item);
    final price = item['price_total'] ?? item['deposit_amount'] ?? item['rent_amount'];
    final location = [item['neighborhood'], item['city']].where((v) => v != null && v.toString().isNotEmpty).join('، ');
    final facts = [if (item['area_sqm'] != null) '${_agentDigits(item['area_sqm'].toString())} متر', if (item['bedrooms'] != null) '${_agentDigits(item['bedrooms'].toString())} خواب'].join('  •  ');
    return Material(color: Colors.white, borderRadius: BorderRadius.circular(20), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20), child: Container(
      padding: const EdgeInsets.all(11), decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: _agentLine)),
      child: Row(children: [
        ClipRRect(borderRadius: BorderRadius.circular(15), child: SizedBox(width: 104, height: 112, child: image == null ? Container(color: const Color(0xFFEAF1E5), child: const Icon(Icons.home_work_outlined, color: _agentGreen, size: 34)) : Image.network(image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: const Color(0xFFEAF1E5), child: const Icon(Icons.home_work_outlined, color: _agentGreen, size: 34))))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFEFF6E8), borderRadius: BorderRadius.circular(8)), child: Text(_agentListingType(item['transaction_type']), style: const TextStyle(color: _agentGreen, fontSize: 9, fontWeight: FontWeight.w900))),
          const SizedBox(height: 7),
          Text(item['title']?.toString() ?? 'آگهی ملکی', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, height: 1.5)),
          if (location.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 5), child: Text(location, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black54, fontSize: 10))),
          if (facts.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 5), child: Text(facts, style: const TextStyle(color: Colors.black45, fontSize: 9))),
          const SizedBox(height: 6),
          Text(_agentMoney(price), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _agentGreen, fontWeight: FontWeight.w900, fontSize: 11)),
        ])),
        const Icon(Icons.chevron_left_rounded, color: Colors.black38),
      ]),
    )));
  }
}

class _AgentSectionTitle extends StatelessWidget {
  const _AgentSectionTitle({required this.kicker, required this.title, required this.icon, this.trailing});
  final String kicker, title; final IconData icon; final String? trailing;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [
    Container(width: 39, height: 39, decoration: BoxDecoration(color: _agentLime.withValues(alpha: .25), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: _agentGreen, size: 21)),
    const SizedBox(width: 10),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(kicker, style: const TextStyle(color: Colors.black45, fontSize: 9, fontWeight: FontWeight.w800)),
      Text(title, style: const TextStyle(color: _agentGreen, fontSize: 15, fontWeight: FontWeight.w900)),
    ])),
    if (trailing != null) Text(trailing!, style: const TextStyle(color: Colors.black45, fontSize: 10)),
  ]));
}

class _AgentStatCard extends StatelessWidget {
  const _AgentStatCard({required this.icon, required this.label, required this.value});
  final IconData icon; final String label, value;
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13), decoration: _agentPanelDecoration(), child: Column(children: [
    Icon(icon, color: _agentGreen, size: 18), const SizedBox(height: 7),
    Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _agentGreen, fontSize: 12, fontWeight: FontWeight.w900)),
    const SizedBox(height: 4), Text(label, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black45, fontSize: 8)),
  ]));
}

class _AgentTrustPill extends StatelessWidget {
  const _AgentTrustPill({required this.icon, required this.label});
  final IconData icon; final String label;
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .1), border: Border.all(color: Colors.white24), borderRadius: BorderRadius.circular(30)), child: Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, color: _agentLime, size: 13), const SizedBox(width: 5), Text(label, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
  ]));
}

class _AgentInfoRow extends StatelessWidget {
  const _AgentInfoRow({required this.label, required this.value, this.last = false});
  final String label, value; final bool last;
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: _agentLine))), child: Row(children: [
    Expanded(child: Text(label, style: const TextStyle(color: Colors.black54, fontSize: 11))),
    Flexible(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(color: _agentGreen, fontSize: 11, fontWeight: FontWeight.w800))),
  ]));
}

class _AgentHeroMetric extends StatelessWidget {
  const _AgentHeroMetric({required this.value, required this.label});
  final String value, label;
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white24)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(value, style: const TextStyle(color: _agentLime, fontSize: 16, fontWeight: FontWeight.w900)),
    Text(label, style: const TextStyle(color: Colors.white70, fontSize: 9)),
  ]));
}

class _AgentFilterChip extends StatelessWidget {
  const _AgentFilterChip({required this.label, required this.selected, required this.onTap});
  final String label; final bool selected; final VoidCallback onTap;
  @override Widget build(BuildContext context) => ChoiceChip(label: Text(label), selected: selected, onSelected: (_) => onTap(), selectedColor: _agentLime.withValues(alpha: .4), backgroundColor: Colors.white, labelStyle: TextStyle(color: selected ? _agentGreen : Colors.black54, fontSize: 11, fontWeight: FontWeight.w800), side: BorderSide(color: selected ? _agentLime : _agentLine));
}

class _AgentMessage extends StatelessWidget {
  const _AgentMessage({required this.icon, required this.title, required this.subtitle, this.onRetry});
  final IconData icon; final String title, subtitle; final VoidCallback? onRetry;
  @override Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, color: _agentGreen, size: 43), const SizedBox(height: 12),
    Text(title, textAlign: TextAlign.center, style: const TextStyle(color: _agentGreen, fontWeight: FontWeight.w900, fontSize: 15)),
    const SizedBox(height: 6), Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54, fontSize: 11, height: 1.8)),
    if (onRetry != null) TextButton(onPressed: onRetry, child: const Text('تلاش دوباره')),
  ])));
}
