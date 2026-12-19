import 'error_messages.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'app_shell.dart';
import 'widgets/vy_searchable_select.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final query = TextEditingController();
  final city = TextEditingController();
  final neighborhood = TextEditingController();
  final minPrice = TextEditingController();
  final maxPrice = TextEditingController();
  final minRent = TextEditingController();
  final maxRent = TextEditingController();
  final minArea = TextEditingController();
  final maxArea = TextEditingController();
  final minYear = TextEditingController();
  final maxYear = TextEditingController();
  final minBedrooms = TextEditingController();

  String property = 'all';
  Set<String> transactions = {};
  Set<String> features = {};
  int? provinceId;
  int? countyId;
  int? cityId;
  String sort = 'newest';
  LatLng? mapCenter;
  double radiusKm = 5;
  late Future<List<Map<String, dynamic>>> future;
  late Future<List<Map<String, dynamic>>> provincesFuture;
  late Future<List<Map<String, dynamic>>> countiesFuture;
  late Future<List<Map<String, dynamic>>> citiesFuture;

  static const transactionOptions = <String, String>{
    'sale': 'فروش',
    'rent': 'رهن و اجاره',
    'mortgage': 'رهن کامل',
    'mortgage_rent': 'رهن و اجاره قابل تبدیل',
    'exchange': 'تهاتر',
  };

  static const propertyOptions = <String, String>{
    'apartment': 'آپارتمان',
    'house_villa': 'خانه و ویلا',
    'land': 'زمین',
    'shop': 'مغازه',
    'office': 'اداری',
    'warehouse': 'انبار',
    'industrial': 'صنعتی',
    'garden': 'باغ و باغچه',
  };

  static const landFeatures = <String>[
    'سند شش‌دانگ','دیوارکشی‌شده','بر خیابان اصلی','چهاربر','آب چاه','حق‌آبه',
    'باغچه','درختان مثمر','قابلیت ساخت','کاربری مسکونی','کاربری تجاری','کاربری کشاورزی',
  ];

  static const featureGroups = <String, List<String>>{
    'امکانات داخل ملک': [
      'آسانسور', 'پارکینگ', 'انباری', 'بالکن', 'تراس',
      'پکیج', 'شوفاژ', 'کولر گازی', 'گرمایش از کف', 'کابینت MDF',
      'کمد دیواری', 'نورگیر', 'بازسازی‌شده', 'مبله',
      'پنجره دوجداره', 'آشپزخانه اُپن',
    ],
    'امکانات ساختمان': [
      'لابی', 'لابی‌من', 'نگهبانی ۲۴ ساعته', 'دوربین مداربسته',
      'درب ضدسرقت', 'آیفون تصویری', 'ژنراتور برق',
      'سیستم اعلام حریق', 'آسانسور باربر', 'سالن اجتماعات', 'سرایداری',
    ],
    'رفاهی و تفریحی': [
      'استخر', 'سونا', 'جکوزی', 'سالن ورزشی', 'روف‌گاردن',
      'فضای سبز', 'زمین بازی کودکان', 'باربیکیو', 'زمین ورزشی',
    ],
    'تأسیسات و انرژی': [
      'آب مستقل', 'برق مستقل', 'گاز شهری', 'موتورخانه',
      'پنل خورشیدی', 'مخزن ذخیره آب', 'سیستم تصفیه آب',
      'اینترنت فیبر نوری',
    ],
    'امنیت و دسترسی': [
      'نگهبانی', 'دوربین امنیتی', 'ورودی کنترل‌شده',
      'دسترسی آسان به حمل‌ونقل عمومی', 'دسترسی به مراکز خرید',
      'دسترسی به مدرسه', 'دسترسی به درمانگاه',
    ],
  };

  @override
  void initState() {
    super.initState();
    provincesFuture = loadProvinces();
    countiesFuture = loadCounties();
    citiesFuture = loadCities();
    future = search();
  }

  @override
  void dispose() {
    query.dispose();
    city.dispose();
    neighborhood.dispose();
    minPrice.dispose();
    maxPrice.dispose();
    minRent.dispose();
    maxRent.dispose();
    minArea.dispose();
    maxArea.dispose();
    minYear.dispose();
    maxYear.dispose();
    minBedrooms.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> loadProvinces() async {
    final rows = await db.from('vahedyab_geo_provinces').select('id,name').order('name');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> loadCounties() async {
    final rows = await db.from('vahedyab_geo_counties').select('id,province_id,name').order('name');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> loadCities() async {
    final rows = await db.from('vahedyab_geo_cities').select('id,county_id,name').order('name');
    return List<Map<String, dynamic>>.from(rows);
  }

  int? number(TextEditingController controller) {
    final value = controller.text.trim()
        .replaceAll(',', '')
        .replaceAll('٬', '')
        .replaceAll('٫', '.')
        .replaceAllMapped(RegExp(r'[۰-۹]'), (match) =>
            '۰۱۲۳۴۵۶۷۸۹'.indexOf(match.group(0)!).toString())
        .replaceAllMapped(RegExp(r'[٠-٩]'), (match) =>
            '٠١٢٣٤٥٦٧٨٩'.indexOf(match.group(0)!).toString());
    return value.isEmpty ? null : int.tryParse(value);
  }

  int get activeFilterCount {
    var count = 0;
    if (property != 'all') count++;
    count += transactions.length;
    if (provinceId != null) count++;
    if (countyId != null) count++;
    if (cityId != null) count++;
    if (minPrice.text.isNotEmpty || maxPrice.text.isNotEmpty || minRent.text.isNotEmpty || maxRent.text.isNotEmpty) count++;
    if (minArea.text.isNotEmpty || maxArea.text.isNotEmpty) count++;
    if (minYear.text.isNotEmpty || maxYear.text.isNotEmpty) count++;
    if (minBedrooms.text.isNotEmpty) count++;
    count += features.length;
    if (mapCenter != null) count++;
    return count;
  }

  Future<List<Map<String, dynamic>>> search() async {
    var q = db.from('vahedyab_listings').select(
      'id,title,province,city,district,neighborhood,province_id,county_id,city_id,'
      'latitude,longitude,property_type,transaction_type,transaction_types,'
      'price_total,deposit_amount,rent_amount,area_sqm,bedrooms,building_year,'
      'features,status,published_at,'
      'vahedyab_listing_media(storage_path,is_cover,sort_order)',
    ).eq('status', 'published');

    final text = query.text.trim();
    if (text.isNotEmpty) {
      q = q.ilike('title', '%$text%');
    }
    final cityText = city.text.trim();
    if (cityText.isNotEmpty) {
      final safe = cityText.replaceAll(',', ' ').replaceAll('%', '').replaceAll('_', ' ');
      q = q.or('city.ilike.%$safe%,district.ilike.%$safe%,neighborhood.ilike.%$safe%');
    }
    final neighborhoodText = neighborhood.text.trim();
    if (neighborhoodText.isNotEmpty) {
      q = q.ilike('neighborhood', '%$neighborhoodText%');
    }
    final propertyTypes = switch (property) {
      'house_villa' => ['house', 'villa'],
      'industrial' => ['industrial', 'warehouse'],
      'garden' => ['other'],
      'all' => <String>[],
      _ => [property],
    };
    if (propertyTypes.length == 1) {
      q = q.eq('property_type', propertyTypes.first);
    } else if (propertyTypes.length > 1) {
      q = q.inFilter('property_type', propertyTypes);
    }
    if (transactions.isNotEmpty) {
      q = q.overlaps('transaction_types', transactions.toList());
    }
    if (provinceId != null) q = q.eq('province_id', provinceId!);
    if (countyId != null) q = q.eq('county_id', countyId!);
    if (cityId != null) q = q.eq('city_id', cityId!);

    final isRental = transactions.any((type) => ['rent', 'mortgage_rent', 'mortgage'].contains(type));
    final lowPrice = number(minPrice);
    final highPrice = number(maxPrice);
    final lowRent = number(minRent);
    final highRent = number(maxRent);
    if (lowPrice != null) q = q.gte(isRental ? 'deposit_amount' : 'price_total', lowPrice * 1000000);
    if (highPrice != null) q = q.lte(isRental ? 'deposit_amount' : 'price_total', highPrice * 1000000);
    if (isRental && lowRent != null) q = q.gte('rent_amount', lowRent * 1000000);
    if (isRental && highRent != null) q = q.lte('rent_amount', highRent * 1000000);

    final lowArea = number(minArea);
    final highArea = number(maxArea);
    if (lowArea != null) q = q.gte('area_sqm', lowArea);
    if (highArea != null) q = q.lte('area_sqm', highArea);

    final lowYear = number(minYear);
    final highYear = number(maxYear);
    if (lowYear != null) q = q.gte('building_year', lowYear);
    if (highYear != null) q = q.lte('building_year', highYear);

    final bedrooms = number(minBedrooms);
    if (bedrooms != null) q = q.gte('bedrooms', bedrooms);
    final selectedFeatures = Set<String>.from(features);
    if (property == 'land') {
      selectedFeatures.addAll(landFeatures.where(features.contains));
    }
    List<String>? matchingIds;
    if (selectedFeatures.isNotEmpty) {
      final matches = await db.rpc(
        'vahedyab_listings_with_features',
        params: {'selected_features': selectedFeatures.toList()},
      );
      matchingIds = List<Map<String, dynamic>>.from(matches)
          .map((row) => row['id'].toString()).toList();
      if (matchingIds.isEmpty) return [];
    }
    if (mapCenter != null) {
      final nearby = await db.rpc(
        'vahedyab_listings_within_radius',
        params: {
          'center_lat': mapCenter!.latitude,
          'center_lng': mapCenter!.longitude,
          'radius_meters': radiusKm * 1000,
        },
      );
      final radiusIds = List<Map<String, dynamic>>.from(nearby)
          .map((row) => row['id'].toString()).toList();
      if (radiusIds.isEmpty) return [];
      if (matchingIds != null) {
        final allowed = radiusIds.toSet();
        matchingIds = matchingIds.where(allowed.contains).toList();
        if (matchingIds.isEmpty) return [];
      } else {
        matchingIds = radiusIds;
      }
    }
    if (matchingIds != null) q = q.inFilter('id', matchingIds);
    final result = sort == 'price_asc'
        ? await q.order('price_total', ascending: true, nullsFirst: false).limit(1000)
        : sort == 'price_desc'
            ? await q.order('price_total', ascending: false, nullsFirst: false).limit(1000)
            : sort == 'area_desc'
                ? await q.order('area_sqm', ascending: false, nullsFirst: false).limit(1000)
                : await q.order('published_at', ascending: false).limit(1000);
    final rows = List<Map<String, dynamic>>.from(result);
    if (sort == 'nearest' && mapCenter != null) {
      rows.sort((a, b) {
        final aLat = (a['latitude'] as num?)?.toDouble();
        final aLng = (a['longitude'] as num?)?.toDouble();
        final bLat = (b['latitude'] as num?)?.toDouble();
        final bLng = (b['longitude'] as num?)?.toDouble();
        if (aLat == null || aLng == null) return 1;
        if (bLat == null || bLng == null) return -1;
        return distanceKm(mapCenter!, LatLng(aLat, aLng))
            .compareTo(distanceKm(mapCenter!, LatLng(bLat, bLng)));
      });
    }
    return rows;
  }

  double distanceKm(LatLng a, LatLng b) {
    const earthRadius = 6371.0;
    final dLat = (b.latitude - a.latitude) * math.pi / 180;
    final dLng = (b.longitude - a.longitude) * math.pi / 180;
    final lat1 = a.latitude * math.pi / 180;
    final lat2 = b.latitude * math.pi / 180;
    final h = math.pow(math.sin(dLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(dLng / 2), 2);
    return 2 * earthRadius * math.asin(math.sqrt(h));
  }

  void clearAllFilters() {
    setState(() {
      property = 'all';
      transactions.clear();
      features.clear();
      provinceId = null;
      countyId = null;
      cityId = null;
      minPrice.clear();
      maxPrice.clear();
      minRent.clear();
      maxRent.clear();
      minArea.clear();
      maxArea.clear();
      minYear.clear();
      maxYear.clear();
      minBedrooms.clear();
      mapCenter = null;
      radiusKm = 5;
      sort = 'newest';
      city.clear();
      neighborhood.clear();
      query.clear();
      future = search();
    });
  }

  void applySearch() => setState(() => future = search());

  Future<void> openFilters() async {
    var nextProperty = property;
    var nextTransactions = Set<String>.from(transactions);
    var nextFeatures = Set<String>.from(features);
    var nextProvince = provinceId;
    var nextCounty = countyId;
    var nextCity = cityId;

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cBg,
      builder: (context) => StatefulBuilder(
        builder: (context, modalSetState) => SafeArea(
          child: SizedBox(
            height: MediaQuery.of(context).size.height * .91,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text('فیلترهای پیشرفته', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                      ),
                      IconButton(
                        onPressed: () => modalSetState(() {
                          nextProperty = 'all';
                          nextTransactions.clear();
                          nextFeatures.clear();
                          nextProvince = null;
                          nextCounty = null;
                          nextCity = null;
                          minPrice.clear();
                          maxPrice.clear();
                          minRent.clear();
                          maxRent.clear();
                          minArea.clear();
                          maxArea.clear();
                          minYear.clear();
                          maxYear.clear();
                          minBedrooms.clear();
                        }),
                        icon: const Icon(Icons.restart_alt),
                        tooltip: 'پاک کردن فیلترها',
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: FutureBuilder<List<List<Map<String, dynamic>>>>(
                    future: Future.wait([provincesFuture, countiesFuture, citiesFuture]),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        if (snapshot.hasError) return Center(child: Text(vyFriendlyError(snapshot.error!,action:'دریافت محدوده‌ها')));
                        return const Center(child: CircularProgressIndicator());
                      }
                      final provinces = snapshot.data![0];
                      final allCounties = snapshot.data![1];
                      final allCities = snapshot.data![2];
                      final counties = allCounties.where((x) => nextProvince == null || x['province_id'] == nextProvince).toList();
                      final cities = allCities.where((x) => nextCounty == null || x['county_id'] == nextCounty).toList();
                      if (nextCounty != null && !counties.any((x) => x['id'] == nextCounty)) { nextCounty = null; nextCity = null; }
                      if (nextCity != null && !cities.any((x) => x['id'] == nextCity)) nextCity = null;

                      return ListView(
                        padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                        children: [
                          _sectionTitle('نوع معامله'),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: transactionOptions.entries.map((entry) {
                              final selected = nextTransactions.contains(entry.key);
                              return FilterChip(
                                label: Text(entry.value),
                                selected: selected,
                                onSelected: (value) => modalSetState(() {
                                  if (value) {
                                    nextTransactions.add(entry.key);
                                  } else {
                                    nextTransactions.remove(entry.key);
                                  }
                                }),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 18),
                          _sectionTitle('نوع ملک'),
                          VySearchableSelect<String>(
                            label: 'نوع ملک',
                            value: nextProperty,
                            icon: Icons.home_work_outlined,
                            options: [
                              const VySelectOption('all', 'همه انواع ملک'),
                              ...propertyOptions.entries.map((e) => VySelectOption(e.key, e.value)),
                            ],
                            onChanged: (value) => modalSetState(() => nextProperty = value ?? 'all'),
                          ),
                          const SizedBox(height: 18),
                          _sectionTitle('محدوده جغرافیایی'),
                          VySearchableSelect<int>(
                            label: 'استان',
                            icon: Icons.map_outlined,
                            value: nextProvince,
                            options: [
                              const VySelectOption<int>(null, 'همه استان‌ها'),
                              ...provinces.map((x) => VySelectOption<int>((x['id'] as num).toInt(), x['name'].toString())),
                            ],
                            onChanged: (value) => modalSetState(() {
                              nextProvince = value;
                              nextCounty = null;
                              nextCity = null;
                            }),
                          ),
                          const SizedBox(height: 10),
                          VySearchableSelect<int>(
                            label: 'شهرستان',
                            icon: Icons.location_city_outlined,
                            value: nextCounty,
                            enabled: nextProvince != null,
                            options: [
                              const VySelectOption<int>(null, 'همه شهرستان‌ها'),
                              ...counties.map((x) => VySelectOption<int>((x['id'] as num).toInt(), x['name'].toString())),
                            ],
                            onChanged: (value) => modalSetState(() {
                              nextCounty = value;
                              nextCity = null;
                            }),
                          ),
                          const SizedBox(height: 10),
                          VySearchableSelect<int>(
                            label: 'شهر',
                            icon: Icons.location_on_outlined,
                            value: nextCity,
                            enabled: nextCounty != null,
                            options: [
                              const VySelectOption<int>(null, 'همه شهرها'),
                              ...cities.where((x) => nextCounty == null || x['county_id'] == nextCounty)
                                  .map((x) => VySelectOption<int>((x['id'] as num).toInt(), x['name'].toString())),
                            ],
                            onChanged: (value) => modalSetState(() => nextCity = value),
                          ),
                          const SizedBox(height: 18),
                          _sectionTitle('قیمت و متراژ'),
                          Row(
                            children: [
                              Expanded(child: _numberField(minPrice, 'حداقل قیمت / ودیعه (میلیون تومان)')),
                              const SizedBox(width: 10),
                              Expanded(child: _numberField(maxPrice, 'حداکثر قیمت / ودیعه (میلیون تومان)')),
                            ],
                          ),
                          if (nextTransactions.any((type) => ['rent', 'mortgage_rent', 'mortgage'].contains(type))) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(child: _numberField(minRent, 'حداقل اجاره ماهانه (میلیون تومان)')),
                                const SizedBox(width: 10),
                                Expanded(child: _numberField(maxRent, 'حداکثر اجاره ماهانه (میلیون تومان)')),
                              ],
                            ),
                          ],
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(child: _numberField(minArea, 'حداقل متراژ')),
                              const SizedBox(width: 10),
                              Expanded(child: _numberField(maxArea, 'حداکثر متراژ')),
                            ],
                          ),
                          const SizedBox(height: 18),
                          _sectionTitle('مشخصات ساختمان'),
                          Row(
                            children: [
                              Expanded(child: _numberField(minYear, 'از سال ساخت')),
                              const SizedBox(width: 10),
                              Expanded(child: _numberField(maxYear, 'تا سال ساخت')),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _numberField(minBedrooms, 'حداقل تعداد اتاق خواب'),
                          const SizedBox(height: 18),
                          if (nextProperty == 'land') ...[
                            _sectionTitle('ویژگی‌های اختصاصی زمین'),
                            Wrap(
                              spacing: 7,
                              runSpacing: 4,
                              children: landFeatures.map((feature) => FilterChip(
                                label: Text(feature),
                                selected: nextFeatures.contains(feature),
                                onSelected: (value) => modalSetState(() {
                                  if (value) { nextFeatures.add(feature); } else { nextFeatures.remove(feature); }
                                }),
                              )).toList(),
                            ),
                            const SizedBox(height: 16),
                          ],
                          _sectionTitle('امکانات و ویژگی‌ها'),
                          ...featureGroups.entries.map((group) => ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            title: Text(group.key, style: const TextStyle(fontWeight: FontWeight.w800)),
                            subtitle: Text('${group.value.where(nextFeatures.contains).length} مورد انتخاب شده'),
                            children: [
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Wrap(
                                  spacing: 7,
                                  runSpacing: 4,
                                  children: group.value.map((feature) => FilterChip(
                                    label: Text(feature),
                                    selected: nextFeatures.contains(feature),
                                    onSelected: (value) => modalSetState(() {
                                      if (value) {
                                        nextFeatures.add(feature);
                                      } else {
                                        nextFeatures.remove(feature);
                                      }
                                    }),
                                  )).toList(),
                                ),
                              ),
                            ],
                          )),
                        ],
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        property = nextProperty;
                        transactions = nextTransactions;
                        features = nextFeatures;
                        provinceId = nextProvince;
                        countyId = nextCounty;
                        cityId = nextCity;
                        Navigator.pop(context, true);
                      },
                      child: const Text('اعمال فیلترها'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (result == true) applySearch();
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: cGreen)),
  );

  Widget _numberField(TextEditingController controller, String label) => TextField(
    controller: controller,
    keyboardType: TextInputType.number,
    decoration: InputDecoration(labelText: label, isDense: true),
  );

  Future<void> openMapPicker() async {
    var selected = mapCenter;
    var selectedRadius = radiusKm;
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cBg,
      builder: (context) => StatefulBuilder(
        builder: (context, modalSetState) => SafeArea(
          child: SizedBox(
            height: MediaQuery.of(context).size.height * .88,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Expanded(child: Text('جست‌وجو در محدوده نقشه', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900))),
                      IconButton(
                        onPressed: () => modalSetState(() => selected = null),
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'حذف محدوده',
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: selected ?? const LatLng(32.0, 53.0),
                        initialZoom: selected == null ? 5 : 12,
                        onTap: (tapPosition, point) => modalSetState(() => selected = point),
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'ir.alishams.vahedyab',
                        ),
                        if (selected != null)
                          CircleLayer(circles: [
                            CircleMarker(
                              point: selected!,
                              radius: selectedRadius * 1000,
                              useRadiusInMeter: true,
                              color: cLime.withOpacity(.22),
                              borderColor: cGreen,
                              borderStrokeWidth: 2,
                            ),
                          ]),
                        if (selected != null)
                          MarkerLayer(markers: [
                            Marker(
                              point: selected!,
                              width: 42,
                              height: 42,
                              child: const Icon(Icons.location_on, color: cGreen, size: 38),
                            ),
                          ]),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(selected == null ? 'برای تعیین مرکز جست‌وجو روی نقشه بزن.' : 'شعاع جست‌وجو: ${selectedRadius.round()} کیلومتر'),
                      Slider(
                        value: selectedRadius,
                        min: 1,
                        max: 50,
                        divisions: 49,
                        label: '${selectedRadius.round()} کیلومتر',
                        onChanged: (value) => modalSetState(() => selectedRadius = value),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: selected == null ? null : () => Navigator.pop(context, {
                            'center': selected,
                            'radius': selectedRadius,
                          }),
                          child: const Text('اعمال محدوده روی نقشه'),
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

    if (result != null) {
      setState(() {
        mapCenter = result['center'] as LatLng;
        radiusKm = result['radius'] as double;
        future = search();
      });
    }
  }

  void clearMap() {
    setState(() {
      mapCenter = null;
      future = search();
    });
  }

  @override
  Widget build(BuildContext context) => VyPage(
    title: 'جست‌وجوی املاک',
    actions: [
      IconButton(onPressed: openFilters, icon: const Icon(Icons.tune), tooltip: 'فیلترهای پیشرفته'),
    ],
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Column(
            children: [
              TextField(
                controller: query,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => applySearch(),
                decoration: InputDecoration(
                  hintText: 'عنوان آگهی را جست‌وجو کن',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(onPressed: applySearch, icon: const Icon(Icons.arrow_forward)),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: city,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => applySearch(),
                      decoration: const InputDecoration(
                        hintText: 'شهر یا منطقه',
                        prefixIcon: Icon(Icons.location_city_outlined),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: neighborhood,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => applySearch(),
                      decoration: const InputDecoration(
                        hintText: 'محله',
                        prefixIcon: Icon(Icons.place_outlined),
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: openFilters,
                      icon: const Icon(Icons.filter_list),
                      label: Text(activeFilterCount == 0 ? 'فیلترهای پیشرفته' : 'فیلترها ($activeFilterCount)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: openMapPicker,
                      icon: const Icon(Icons.map_outlined),
                      label: Text(mapCenter == null ? 'محدوده روی نقشه' : 'شعاع ${radiusKm.round()} کیلومتر'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              VySearchableSelect<String>(
                label: 'مرتب‌سازی نتایج',
                icon: Icons.sort_rounded,
                value: sort,
                options: [
                  const VySelectOption('newest', 'جدیدترین'),
                  const VySelectOption('price_asc', 'ارزان‌ترین'),
                  const VySelectOption('price_desc', 'گران‌ترین'),
                  const VySelectOption('area_desc', 'بیشترین متراژ'),
                  if (mapCenter != null) const VySelectOption('nearest', 'نزدیک‌ترین'),
                ],
                onChanged: (value) {
                  if (value != null) setState(() { sort = value; future = search(); });
                },
              ),
              if (activeFilterCount > 0 || query.text.isNotEmpty || city.text.isNotEmpty || neighborhood.text.isNotEmpty)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: clearAllFilters,
                    icon: const Icon(Icons.filter_alt_off, size: 17),
                    label: const Text('پاک کردن همه فیلترها'),
                  ),
                ),
              if (mapCenter != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: clearMap,
                    icon: const Icon(Icons.close, size: 17),
                    label: const Text('حذف محدوده نقشه'),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  activeFilterCount == 0 ? 'آگهی‌های منتشرشده' : '$activeFilterCount فیلتر فعال',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                ),
              ),
              Text('مرتب‌سازی: ${{'newest': 'جدیدترین', 'price_asc': 'ارزان‌ترین', 'price_desc': 'گران‌ترین', 'area_desc': 'بیشترین متراژ', 'nearest': 'نزدیک‌ترین'}[sort]}',
                  style: const TextStyle(fontSize: 11, color: cGreen)),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(vyFriendlyError(snapshot.error!,action:'جست‌وجوی ملک'), textAlign: TextAlign.center),
                ));
              }
              final rows = snapshot.data ?? [];
              if (rows.isEmpty) {
                return const Center(child: Text('آگهی مطابق جست‌وجو پیدا نشد.'));
              }
              return ListView.separated(
                padding: const EdgeInsets.all(14),
                itemCount: rows.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, index) => VyListingCard(row: rows[index]),
              );
            },
          ),
        ),
      ],
    ),
  );
}
