import 'dart:async';
import 'package:image_picker/image_picker.dart';
import 'error_messages.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_screen.dart';
import 'create_listing_screen.dart';
import 'search_screen.dart';
import 'push_notification_service.dart';

const cGreen = Color(0xFF244B35);
const cLime = Color(0xFFB6DF62);
const cBg = Color(0xFFF6F8F4);
const cLine = Color(0xFFE7ECE5);
const cBucket = 'vahedyab-property-media';

String vyPropertyTypeLabel(dynamic value) {
  switch (value?.toString()) {
    case 'apartment': return 'آپارتمان';
    case 'house': return 'خانه';
    case 'villa': return 'ویلا';
    case 'land': return 'زمین';
    case 'shop': return 'مغازه';
    case 'office': return 'ملک اداری';
    case 'industrial': return 'ملک صنعتی';
    case 'warehouse': return 'انبار';
    case 'other': return 'سایر املاک';
    default: return 'ملک';
  }
}

String vyTransactionTypeLabel(dynamic value) {
  switch (value?.toString()) {
    case 'sale': return 'فروش';
    case 'rent': return 'اجاره';
    case 'mortgage': return 'رهن کامل';
    case 'mortgage_rent': return 'رهن و اجاره';
    case 'exchange': return 'تهاتر';
    default: return 'معامله ملکی';
  }
}
SupabaseClient get db => Supabase.instance.client;

class VahedYabShell extends StatefulWidget {
  const VahedYabShell({super.key});
  @override State<VahedYabShell> createState() => _VahedYabShellState();
}
class _VahedYabShellState extends State<VahedYabShell> {
  int index = 0;
  StreamSubscription<AuthState>? _pushAuthSubscription;
  @override void initState() {
    super.initState();
    if (VyPushNotifications.isConfigured) {
      _pushAuthSubscription = db.auth.onAuthStateChange.listen((state) {
        if (state.event == AuthChangeEvent.signedIn || state.event == AuthChangeEvent.tokenRefreshed) {
          VyPushNotifications.syncForCurrentUser().catchError((_) {});
        }
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => VyPushNotifications.syncForCurrentUser().catchError((_) {}));
    }
  }
  @override void dispose() {
    _pushAuthSubscription?.cancel();
    super.dispose();
  }
  bool _exitDialogOpen = false;

  Future<void> _confirmExit() async {
    if (!mounted || _exitDialogOpen) return;
    _exitDialogOpen = true;
    try {
      final shouldExit = await showDialog<bool>(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 26),
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: cLine),
              boxShadow: [BoxShadow(color: cGreen.withValues(alpha: .13), blurRadius: 35, offset: const Offset(0, 15))],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76, height: 76,
                  decoration: BoxDecoration(
                    color: cLime.withValues(alpha: .25),
                    shape: BoxShape.circle,
                    border: Border.all(color: cLime.withValues(alpha: .65), width: 1.5),
                  ),
                  child: const Icon(Icons.home_work_rounded, color: cGreen, size: 37),
                ),
                const SizedBox(height: 17),
                const Text('قصد خروج از واحد‌یاب رو داری؟',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: cGreen)),
                const SizedBox(height: 9),
                const Text(
                  'هنوز می‌تونی ملک‌های تازه رو ببینی و فرصت‌های خوب رو از دست ندی. دوست داری همین حالا خارج بشی؟',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, height: 1.9, color: Colors.black54)),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    icon: const Icon(Icons.favorite_rounded, size: 19),
                    label: const Text('نه، می‌خوام بیشتر بگردم'),
                    style: FilledButton.styleFrom(
                      backgroundColor: cGreen, foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                ),
                const SizedBox(height: 9),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.black54,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('بله، خروج از برنامه', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      if (shouldExit == true && mounted) {
        await SystemNavigator.pop();
      }
    } finally {
      _exitDialogOpen = false;
    }
  }

  @override Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop) _confirmExit();
    },
    child: Scaffold(
      body: SafeArea(child: IndexedStack(index: index, children: const [
        HomeScreen(), SearchScreen(), CreateListingScreen(), FavoritesScreen(), AccountScreen()
      ])),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (v) => setState(() => index = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'خانه'),
          NavigationDestination(icon: Icon(Icons.search), label: 'جست‌وجو'),
          NavigationDestination(icon: Icon(Icons.add_box_outlined), selectedIcon: Icon(Icons.add_box), label: 'ثبت آگهی'),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'علاقه‌مندی‌ها'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حساب من'),
        ],
      ),
    ),
  );
}

class VyLogo extends StatelessWidget {
  const VyLogo({this.small = false, super.key});
  final bool small;
  @override Widget build(BuildContext context) => Image.network(
    'https://vahedyab.alishams.ir/images/vahedyab-logo.png',
    width: small ? 54 : 150, height: small ? 54 : 62, fit: BoxFit.contain,
    errorBuilder: (_, __, ___) => Text('واحد‌یاب', style: TextStyle(color: cGreen, fontWeight: FontWeight.w900, fontSize: small ? 18 : 24)),
  );
}

String vyLocation(Map<String,dynamic> x) => [x['neighborhood'],x['city']].where((v)=>v!=null && v.toString().isNotEmpty).join('، ');
String vyMoney(dynamic v) => v == null || v == 0 ? 'توافقی' : v.toString() + ' تومان';
String? vyImage(Map<String,dynamic> x) {
  final list=x['vahedyab_listing_media'];
  if(list is! List || list.isEmpty) return null;
  final sorted=[...list]..sort((a,b)=>(b['is_cover']==true?1:0).compareTo(a['is_cover']==true?1:0));
  final path=sorted.first['storage_path']?.toString();
  return path==null || path.isEmpty ? null : db.storage.from(cBucket).getPublicUrl(path);
}
void vyToast(BuildContext c,String s)=>ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(s)));
void vyLogin(BuildContext c)=>Navigator.push(c,MaterialPageRoute(builder:(_)=>AuthScreen(onAuthenticated:()=>Navigator.pop(c))));

class VyPage extends StatelessWidget {
  const VyPage({required this.title,required this.child,this.actions=const [],super.key});
  final String title; final Widget child; final List<Widget> actions;
  @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:Text(title,style:const TextStyle(fontWeight:FontWeight.w900)),actions:actions),body:child);
}

class HomeScreen extends StatefulWidget { const HomeScreen({super.key}); @override State<HomeScreen> createState()=>_HomeScreenState(); }
class _HomeScreenState extends State<HomeScreen>{
  late Future<List<Map<String,dynamic>>> future;
  @override void initState(){super.initState();future=load();}
  Future<List<Map<String,dynamic>>> load() async {
    final r=await db.from('vahedyab_listings').select('id,title,city,neighborhood,property_type,transaction_type,price_total,deposit_amount,rent_amount,area_sqm,bedrooms,status,published_at,vahedyab_listing_media(storage_path,is_cover,sort_order)').eq('status','published').order('published_at',ascending:false).limit(30);
    return List<Map<String,dynamic>>.from(r);
  }
  Future<void> refresh() async {final f=load();setState(()=>future=f);await f;}
  @override Widget build(BuildContext c)=>RefreshIndicator(onRefresh:refresh,child:CustomScrollView(physics:const AlwaysScrollableScrollPhysics(),slivers:[
    SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.fromLTRB(18,12,18,20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[const VyLogo(small:true),const SizedBox(width:10),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('واحد‌یاب',style:TextStyle(color:cGreen,fontWeight:FontWeight.w900,fontSize:20)),Text('خانه‌ای برای هر تصمیم',style:TextStyle(color:Colors.black54,fontSize:11))])),const VyNotificationBell()]),
      const SizedBox(height:20),const Text('ملک بعدی‌ات را پیدا کن',style:TextStyle(fontSize:25,fontWeight:FontWeight.w900)),
      const SizedBox(height:5),const Text('جست‌وجوی خرید، فروش، رهن، اجاره و تهاتر',style:TextStyle(color:Colors.black54,fontSize:12)),
      const SizedBox(height:17),
      InkWell(onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const SearchScreen())),child:Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(17),border:Border.all(color:cLine)),child:const Row(children:[Icon(Icons.search,color:cGreen),SizedBox(width:10),Expanded(child:Text('شهر، محله یا نوع ملک را جست‌وجو کن',style:TextStyle(color:Colors.black45,fontSize:12))),Icon(Icons.tune,color:cGreen)]))),
      const SizedBox(height:14),Row(children:[
        Expanded(child:OutlinedButton.icon(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const SearchScreen())),icon:const Icon(Icons.search),label:const Text('جست‌وجوی ملک'))),
        const SizedBox(width:9),Expanded(child:OutlinedButton.icon(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const CreateListingScreen())),icon:const Icon(Icons.add_home_work_outlined),label:const Text('ثبت آگهی'))),
      ]),
      const SizedBox(height:23),const Text('تازه‌ترین آگهی‌ها',style:TextStyle(fontSize:19,fontWeight:FontWeight.w900)),const SizedBox(height:4),const Text('آگهی‌های منتشرشده در واحد‌یاب',style:TextStyle(fontSize:11,color:Colors.black54)),
    ]))),
    SliverToBoxAdapter(child:FutureBuilder<List<Map<String,dynamic>>>(future:future,builder:(c,s){
      if(s.connectionState==ConnectionState.waiting)return const Padding(padding:EdgeInsets.all(50),child:Center(child:CircularProgressIndicator()));
      if(s.hasError)return Padding(padding:const EdgeInsets.all(24),child:Column(children:[const Icon(Icons.cloud_off_outlined),const SizedBox(height:8),Text(vyFriendlyError(s.error!,action:'دریافت آگهی‌ها'),textAlign:TextAlign.center),TextButton(onPressed:refresh,child:const Text('تلاش دوباره'))]));
      final rows=s.data??[];
      if(rows.isEmpty)return const Padding(padding:EdgeInsets.all(40),child:Center(child:Text('هنوز آگهی منتشرشده‌ای وجود ندارد.')));
      return ListView.separated(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),padding:const EdgeInsets.fromLTRB(18,0,18,30),itemCount:rows.length,separatorBuilder:(_,__)=>const SizedBox(height:12),itemBuilder:(_,i)=>VyListingCard(row:rows[i]));
    })),
  ]));
}

class VyListingCard extends StatelessWidget {
  const VyListingCard({required this.row,super.key}); final Map<String,dynamic> row;
  @override Widget build(BuildContext c){
    final image=vyImage(row);
    final facts=[if(row['area_sqm']!=null)row['area_sqm'].toString()+' متر',if(row['bedrooms']!=null)row['bedrooms'].toString()+' خواب'].join(' · ');
    return InkWell(borderRadius:BorderRadius.circular(19),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>ListingDetailScreen(id:row['id'].toString()))),child:Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(19),border:Border.all(color:cLine)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      ClipRRect(borderRadius:BorderRadius.circular(14),child:SizedBox(height:175,width:double.infinity,child:image==null?const ColoredBox(color:Color(0xFFEAF0E5),child:Center(child:Icon(Icons.home_work_outlined,size:42,color:cGreen))):Image.network(image,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const ColoredBox(color:Color(0xFFEAF0E5),child:Center(child:Icon(Icons.home_work_outlined,color:cGreen)))))),
      const SizedBox(height:10),Text(row['title']?.toString()??'آگهی ملک',maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:15)),
      if(vyLocation(row).isNotEmpty)Padding(padding:const EdgeInsets.only(top:5),child:Text(vyLocation(row),style:const TextStyle(color:Colors.black54,fontSize:11))),
      if(facts.isNotEmpty)Padding(padding:const EdgeInsets.only(top:6),child:Text(facts,style:const TextStyle(color:cGreen,fontSize:11))),
      Row(children:[Expanded(child:Text(vyMoney(row['price_total']??row['deposit_amount']??row['rent_amount']),style:const TextStyle(color:cGreen,fontWeight:FontWeight.w900))),VyFavoriteButton(id:row['id'].toString())]),
    ])));
  }
}

class VyFavoriteButton extends StatefulWidget {const VyFavoriteButton({required this.id,this.showLabel=false,super.key});final String id;final bool showLabel;@override State<VyFavoriteButton> createState()=>_VyFavoriteButtonState();}
class _VyFavoriteButtonState extends State<VyFavoriteButton>{
  bool saved=false;bool busy=false;
  @override void initState(){super.initState();check();}
  Future<void> check() async {final u=db.auth.currentUser;if(u==null)return;try{final r=await db.from('vahedyab_favorites').select('listing_id').eq('user_id',u.id).eq('listing_id',widget.id).maybeSingle();if(mounted)setState(()=>saved=r!=null);}catch(_){}}
  Future<void> toggle() async {final u=db.auth.currentUser;if(u==null){vyLogin(context);return;}if(busy)return;final nextSaved=!saved;setState(()=>busy=true);try{if(nextSaved){await db.from('vahedyab_favorites').upsert({'user_id':u.id,'listing_id':widget.id},onConflict:'user_id,listing_id',ignoreDuplicates:true);}else{await db.from('vahedyab_favorites').delete().eq('user_id',u.id).eq('listing_id',widget.id);}if(mounted){setState(()=>saved=nextSaved);vyToast(context,nextSaved?'به علاقه‌مندی‌ها اضافه شد.':'از علاقه‌مندی‌ها حذف شد.');}}catch(e){if(mounted)vyToast(context,vyFriendlyError(e,action:'ذخیره علاقه‌مندی'));}finally{if(mounted)setState(()=>busy=false);}}
  @override Widget build(BuildContext c)=>widget.showLabel?OutlinedButton.icon(onPressed:busy?null:toggle,style:OutlinedButton.styleFrom(foregroundColor:saved?Colors.red:cGreen,side:BorderSide(color:saved?Colors.red.withValues(alpha:.35):cLine),padding:const EdgeInsets.symmetric(vertical:14),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14))),icon:busy?const SizedBox(width:17,height:17,child:CircularProgressIndicator(strokeWidth:2)):Icon(saved?Icons.favorite:Icons.favorite_border),label:Text(saved?'ذخیره‌شده':'افزودن به علاقه‌مندی',style:const TextStyle(fontWeight:FontWeight.w800,fontSize:11))):IconButton(onPressed:busy?null:toggle,icon:Icon(saved?Icons.favorite:Icons.favorite_border,color:saved?Colors.red:cGreen));}

class FavoritesScreen extends StatefulWidget {const FavoritesScreen({super.key});@override State<FavoritesScreen> createState()=>_FavoritesScreenState();}
class _FavoritesScreenState extends State<FavoritesScreen>{
  late Future<List<Map<String,dynamic>>> future;
  @override void initState(){super.initState();future=load();}
  Future<List<Map<String,dynamic>>> load() async {final u=db.auth.currentUser;if(u==null)return[];final f=await db.from('vahedyab_favorites').select('listing_id').eq('user_id',u.id);final ids=List<Map<String,dynamic>>.from(f).map((x)=>x['listing_id'].toString()).toList();if(ids.isEmpty)return[];final r=await db.from('vahedyab_listings').select('id,title,city,neighborhood,property_type,transaction_type,price_total,deposit_amount,rent_amount,area_sqm,bedrooms,status,published_at,vahedyab_listing_media(storage_path,is_cover,sort_order)').inFilter('id',ids).eq('status','published');return List<Map<String,dynamic>>.from(r);}
  void _openAuth({bool signup=false}){Navigator.push(context,MaterialPageRoute(builder:(_)=>AuthScreen(initialSignup:signup,onAuthenticated:(){if(mounted)setState(()=>future=load());Navigator.pop(context);} )));}
  @override Widget build(BuildContext c)=>VyPage(title:'علاقه‌مندی‌ها',child:db.auth.currentUser==null?_FavoritesGuestView(onLogin:()=>_openAuth(),onSignup:()=>_openAuth(signup:true)):FutureBuilder<List<Map<String,dynamic>>>(future:future,builder:(c,s){if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());if(s.hasError)return Center(child:Text(vyFriendlyError(s.error!,action:'دریافت علاقه‌مندی‌ها')));final rows=s.data??[];if(rows.isEmpty)return const Center(child:Text('هنوز آگهی ذخیره‌شده‌ای نداری.'));return ListView.separated(padding:const EdgeInsets.all(15),itemCount:rows.length,separatorBuilder:(_,__)=>const SizedBox(height:10),itemBuilder:(_,i)=>VyListingCard(row:rows[i]));}));
}

class _FavoritesGuestView extends StatelessWidget{
  const _FavoritesGuestView({required this.onLogin,required this.onSignup});
  final VoidCallback onLogin,onSignup;
  @override Widget build(BuildContext context)=>LayoutBuilder(builder:(context,constraints){
    return SingleChildScrollView(physics:const AlwaysScrollableScrollPhysics(),padding:const EdgeInsets.fromLTRB(20,22,20,30),child:ConstrainedBox(
      constraints:BoxConstraints(minHeight:constraints.maxHeight-52),
      child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
        Container(width:112,height:112,decoration:BoxDecoration(
          shape:BoxShape.circle,
          gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFEAF3DF),Color(0xFFD8E9C5)]),
          boxShadow:[BoxShadow(color:cGreen.withValues(alpha:.10),blurRadius:28,offset:const Offset(0,10))],
          border:Border.all(color:Colors.white,width:5),
        ),child:Stack(alignment:Alignment.center,children:[
          const Icon(Icons.favorite_rounded,color:cGreen,size:49),
          Positioned(right:13,top:13,child:Container(width:25,height:25,decoration:const BoxDecoration(color:cLime,shape:BoxShape.circle),child:const Icon(Icons.add_rounded,color:cGreen,size:17))),
        ])),
        const SizedBox(height:23),
        const Text('خانه‌های موردعلاقه‌ات،\nهمیشه در دسترس',textAlign:TextAlign.center,style:TextStyle(fontSize:23,height:1.55,fontWeight:FontWeight.w900,color:cGreen)),
        const SizedBox(height:10),
        const Text('با ورود به حساب واحد‌یاب، ملک‌هایی را که پسندیده‌ای ذخیره کن و هر زمان خواستی دوباره به آن‌ها سر بزن.',textAlign:TextAlign.center,style:TextStyle(fontSize:12,height:2,color:Colors.black54)),
        const SizedBox(height:24),
        Container(width:double.infinity,padding:const EdgeInsets.all(16),decoration:BoxDecoration(
          color:Colors.white,borderRadius:BorderRadius.circular(20),border:Border.all(color:cLine),
        ),child:Column(children:[
          _FavoritesBenefit(icon:Icons.bookmark_added_rounded,title:'ذخیره ملک‌های منتخب',subtitle:'آگهی‌های جذاب را برای بررسی بعدی نگه دار.'),
          const SizedBox(height:15),
          _FavoritesBenefit(icon:Icons.devices_rounded,title:'دسترسی با حساب کاربری',subtitle:'فهرست علاقه‌مندی‌ها را با ورود به حسابت ببین.'),
          const SizedBox(height:15),
          _FavoritesBenefit(icon:Icons.manage_search_rounded,title:'تصمیم‌گیری راحت‌تر',subtitle:'گزینه‌هایت را کنار هم داشته باش و مقایسه کن.'),
        ])),
        const SizedBox(height:22),
        SizedBox(width:double.infinity,height:53,child:FilledButton.icon(
          onPressed:onLogin,icon:const Icon(Icons.login_rounded,size:20),
          label:const Text('ورود به حساب کاربری',style:TextStyle(fontSize:14,fontWeight:FontWeight.w900)),
          style:FilledButton.styleFrom(backgroundColor:cGreen,foregroundColor:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),elevation:0),
        )),
        const SizedBox(height:10),
        SizedBox(width:double.infinity,height:50,child:OutlinedButton.icon(
          onPressed:onSignup,icon:const Icon(Icons.person_add_alt_1_rounded,size:19),
          label:const Text('ساخت حساب جدید',style:TextStyle(fontSize:13,fontWeight:FontWeight.w800)),
          style:OutlinedButton.styleFrom(foregroundColor:cGreen,side:const BorderSide(color:Color(0xFFD5E1D1)),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16))),
        )),
        const SizedBox(height:15),
        const Row(mainAxisAlignment:MainAxisAlignment.center,children:[
          Icon(Icons.lock_outline_rounded,size:14,color:Colors.black38),
          SizedBox(width:6),
          Text('فهرست علاقه‌مندی‌ها فقط برای خودت قابل دسترسی است.',style:TextStyle(fontSize:10,color:Colors.black45)),
        ]),
      ]),
    ));
  });
}
class _FavoritesBenefit extends StatelessWidget{
  const _FavoritesBenefit({required this.icon,required this.title,required this.subtitle});
  final IconData icon;final String title,subtitle;
  @override Widget build(BuildContext context)=>Row(children:[
    Container(width:42,height:42,decoration:BoxDecoration(color:cLime.withValues(alpha:.23),borderRadius:BorderRadius.circular(13)),child:Icon(icon,color:cGreen,size:21)),
    const SizedBox(width:12),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(title,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w900,color:Color(0xFF26342A))),
      const SizedBox(height:3),
      Text(subtitle,style:const TextStyle(fontSize:10,height:1.6,color:Colors.black54)),
    ])),
  ]);
}

class ListingDetailScreen extends StatefulWidget {
  const ListingDetailScreen({required this.id,super.key});
  final String id;
  @override State<ListingDetailScreen> createState()=>_ListingDetailScreenState();
}
class _ListingDetailScreenState extends State<ListingDetailScreen>{
  late Future<Map<String,dynamic>> future;
  final PageController galleryController=PageController();
  int galleryIndex=0;
  @override void initState(){super.initState();future=load();}
  @override void dispose(){galleryController.dispose();super.dispose();}
  Future<Map<String,dynamic>> load() async {
    final r=await db.from('vahedyab_listings').select('*,vahedyab_listing_media(storage_path,media_type,is_cover,sort_order)').eq('id',widget.id).eq('status','published').single();
    return Map<String,dynamic>.from(r);
  }
  Widget _sectionTitle(String title,String subtitle,IconData icon)=>Padding(
    padding:const EdgeInsets.only(bottom:13),
    child:Row(children:[
      Container(width:40,height:40,decoration:BoxDecoration(color:cLime.withValues(alpha:.28),borderRadius:BorderRadius.circular(13)),child:Icon(icon,color:cGreen)),
      const SizedBox(width:10),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w900,color:cGreen)),
        Text(subtitle,style:const TextStyle(fontSize:10,color:Colors.black54))
      ]))
    ])
  );
  Widget _panel(Widget child)=>Container(width:double.infinity,padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(20),border:Border.all(color:cLine),boxShadow:[BoxShadow(color:cGreen.withValues(alpha:.035),blurRadius:18,offset:const Offset(0,6))]),child:child);
  @override Widget build(BuildContext c)=>VyPage(title:'جزئیات آگهی',child:FutureBuilder<Map<String,dynamic>>(future:future,builder:(c,s){
    if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
    if(s.hasError)return Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.cloud_off_outlined,size:42,color:cGreen),const SizedBox(height:12),Text(vyFriendlyError(s.error!,action:'دریافت آگهی'),textAlign:TextAlign.center),TextButton(onPressed:()=>setState(()=>future=load()),child:const Text('تلاش دوباره'))])));
    final x=s.data!;
    final media=(x['vahedyab_listing_media'] as List? ??[]).cast<Map<String,dynamic>>()..sort((a,b)=>(b['is_cover']==true?1:0).compareTo(a['is_cover']==true?1:0));
    final urls=media.map((m)=>db.storage.from(cBucket).getPublicUrl(m['storage_path'].toString())).toList();
    final latitude=double.tryParse(x['latitude']?.toString()??'');
    final longitude=double.tryParse(x['longitude']?.toString()??'');
    final mapPoint=latitude!=null&&longitude!=null&&latitude.isFinite&&longitude.isFinite&&latitude>=24&&latitude<=40&&longitude>=44&&longitude<=64?LatLng(latitude,longitude):null;
    final facts=<MapEntry<IconData,String>>[
      if(x['area_sqm']!=null)MapEntry(Icons.square_foot,'${x['area_sqm']} متر'),
      if(x['bedrooms']!=null)MapEntry(Icons.bedroom_parent_outlined,'${x['bedrooms']} خواب'),
      if(x['building_year']!=null)MapEntry(Icons.calendar_month_outlined,'ساخت ${x['building_year']}'),
      if(x['floor_number']!=null)MapEntry(Icons.stairs_outlined,'طبقه ${x['floor_number']}'),
      if(x['property_type']!=null)MapEntry(Icons.home_work_outlined,vyPropertyTypeLabel(x['property_type'])),
    ];
    final price=vyMoney(x['price_total']??x['deposit_amount']??x['rent_amount']);
    final transaction=x['transaction_type']?.toString()??'';
    return Column(children:[
      Expanded(child:ListView(padding:const EdgeInsets.only(bottom:22),children:[
        Stack(children:[
          SizedBox(height:300,width:double.infinity,child:urls.isNotEmpty?PageView.builder(controller:galleryController,itemCount:urls.length,onPageChanged:(v)=>setState(()=>galleryIndex=v),itemBuilder:(_,i)=>Image.network(urls[i],fit:BoxFit.cover,errorBuilder:(_,__,___)=>const ColoredBox(color:Color(0xFFEAF0E5),child:Center(child:Icon(Icons.broken_image_outlined,size:46,color:cGreen))))):const ColoredBox(color:Color(0xFFEAF0E5),child:Center(child:Icon(Icons.home_work_outlined,size:60,color:cGreen)))),
          Positioned(top:14,right:14,child:DecoratedBox(decoration:BoxDecoration(color:Colors.black.withValues(alpha:.38),shape:BoxShape.circle),child:IconButton(onPressed:()=>Navigator.maybePop(c),icon:const Icon(Icons.arrow_forward,color:Colors.white)))),
          Positioned(top:14,left:14,child:DecoratedBox(decoration:BoxDecoration(color:Colors.white.withValues(alpha:.95),shape:BoxShape.circle),child:VyFavoriteButton(id:widget.id))),
          if(urls.length>1)Positioned(bottom:14,left:14,child:Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:7),decoration:BoxDecoration(color:Colors.black.withValues(alpha:.58),borderRadius:BorderRadius.circular(30)),child:Text('${galleryIndex+1} / ${urls.length}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800,fontSize:11)))),
          if(transaction.isNotEmpty)Positioned(bottom:14,right:14,child:Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:7),decoration:BoxDecoration(color:cLime,borderRadius:BorderRadius.circular(30)),child:Text(vyTransactionTypeLabel(transaction),style:const TextStyle(color:cGreen,fontWeight:FontWeight.w900,fontSize:11))))
        ]),
        Padding(padding:const EdgeInsets.fromLTRB(16,18,16,10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[const Icon(Icons.location_on_outlined,color:cGreen,size:17),const SizedBox(width:4),Expanded(child:Text(vyLocation(x).isEmpty?'موقعیت ثبت نشده':vyLocation(x),style:const TextStyle(color:Colors.black54,fontSize:12))),if(x['created_at']!=null)Text(x['created_at'].toString().substring(0,10),style:const TextStyle(color:Colors.black38,fontSize:10))]),
          const SizedBox(height:9),
          Text(x['title']?.toString()??'آگهی ملک',style:const TextStyle(fontSize:23,fontWeight:FontWeight.w900,height:1.35)),
          const SizedBox(height:13),
          Container(width:double.infinity,padding:const EdgeInsets.all(16),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF244B35),Color(0xFF376B49)],begin:Alignment.topRight,end:Alignment.bottomLeft),borderRadius:BorderRadius.circular(19)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Text('قیمت اعلام‌شده',style:TextStyle(color:Colors.white70,fontSize:11)),
            const SizedBox(height:5),Text(price,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:21)),
            if(x['price_per_sqm']!=null)Text('هر متر: ${vyMoney(x['price_per_sqm'])}',style:const TextStyle(color:Colors.white70,fontSize:11))
          ])),
          if(facts.isNotEmpty)Padding(padding:const EdgeInsets.only(top:15),child:GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,childAspectRatio:3.1,crossAxisSpacing:9,mainAxisSpacing:9,children:facts.map((f)=>Container(padding:const EdgeInsets.symmetric(horizontal:10),decoration:BoxDecoration(color:const Color(0xFFF0F4ED),borderRadius:BorderRadius.circular(13)),child:Row(children:[Icon(f.key,color:cGreen,size:18),const SizedBox(width:7),Expanded(child:Text(f.value,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800),maxLines:1,overflow:TextOverflow.ellipsis))]))).toList())),
          const SizedBox(height:20),
          _panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            _sectionTitle('درباره این ملک','شرح و جزئیات ثبت‌شده',Icons.description_outlined),
            Text(x['description']?.toString().trim().isNotEmpty==true?x['description'].toString():'برای این آگهی توضیحی ثبت نشده است.',style:const TextStyle(height:1.95,fontSize:13,color:Color(0xFF424B43)))
          ])),
          const SizedBox(height:13),
          _panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            _sectionTitle('امکانات و ویژگی‌ها','امکانات اعلام‌شده برای ملک',Icons.fact_check_outlined),
            if(((x['features'] as List?)??[]).isEmpty)const Text('امکاناتی ثبت نشده است.',style:TextStyle(color:Colors.black54,fontSize:12))
            else Wrap(spacing:8,runSpacing:8,children:((x['features'] as List?)??[]).map((v)=>Container(padding:const EdgeInsets.symmetric(horizontal:11,vertical:8),decoration:BoxDecoration(color:const Color(0xFFF1F5EF),borderRadius:BorderRadius.circular(12)),child:Row(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.check_circle_outline,color:cGreen,size:15),const SizedBox(width:5),Text(v.toString(),style:const TextStyle(fontSize:11,fontWeight:FontWeight.w700))]))).toList())
          ])),
          if(mapPoint!=null)Padding(padding:const EdgeInsets.only(top:13),child:_panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            _sectionTitle('موقعیت ملک روی نقشه','موقعیت ثبت‌شده آگهی',Icons.map_outlined),
            ClipRRect(borderRadius:BorderRadius.circular(15),child:SizedBox(height:235,child:FlutterMap(options:MapOptions(initialCenter:mapPoint,initialZoom:15,minZoom:4,maxZoom:19),children:[
              TileLayer(urlTemplate:'https://tile.openstreetmap.org/{z}/{x}/{y}.png',userAgentPackageName:'ir.alishams.vahedyab'),
              MarkerLayer(markers:[Marker(point:mapPoint,width:54,height:62,child:const Icon(Icons.location_on_rounded,color:cGreen,size:48))]),
              RichAttributionWidget(attributions:[TextSourceAttribution('© OpenStreetMap contributors',onTap:()=>vyToast(c,'نقشه با داده‌های OpenStreetMap نمایش داده می‌شود.'))])
            ]))),
            const SizedBox(height:8),const Text('برای بررسی محدوده، نقشه را جابه‌جا یا بزرگ‌نمایی کن.',style:TextStyle(fontSize:10,color:Colors.black54))
          ]))),
          const SizedBox(height:13),
          _panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            _sectionTitle('درخواست اطلاعات و بازدید','ارتباط با آگهی‌گذار',Icons.support_agent_outlined),
            const Text('برای دریافت اطلاعات بیشتر یا هماهنگی بازدید، درخواست خود را ثبت کن.',style:TextStyle(fontSize:12,color:Colors.black54,height:1.7)),
            const SizedBox(height:12),_VyInquiry(listingId:widget.id,ownerId:x['owner_id'].toString())
          ]))
        ]))
      ])),
      Container(padding:const EdgeInsets.fromLTRB(14,10,14,12),decoration:BoxDecoration(color:Colors.white,border:Border(top:BorderSide(color:cLine)),boxShadow:[BoxShadow(color:Colors.black.withValues(alpha:.05),blurRadius:15,offset:const Offset(0,-4))]),child:Row(children:[
        SizedBox(width:52,height:52,child:VyFavoriteButton(id:widget.id)),
        const SizedBox(width:10),
        Expanded(flex:2,child:FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:cGreen,foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(vertical:15),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14))),onPressed:()=>ScrollToInquiry.open(c,widget.id,x['owner_id'].toString()),icon:const Icon(Icons.calendar_month_outlined),label:const Text('درخواست بازدید',style:TextStyle(fontWeight:FontWeight.w900))))
      ]))
    ]);
  }));
}

class ScrollToInquiry {
  static Future<void> open(BuildContext c,String id,String owner) async {
    final u=db.auth.currentUser;
    if(u==null){vyLogin(c);return;}
    if(u.id==owner){vyToast(c,'این آگهی متعلق به حساب خودت است.');return;}
    Map<String,dynamic>? profile;
    try{profile=await db.from('vahedyab_profiles').select('display_name,phone').eq('user_id',u.id).maybeSingle();}catch(_){}
    final name=TextEditingController(text:profile?['display_name']?.toString()??'');
    final phone=TextEditingController(text:profile?['phone']?.toString()??'');
    final message=TextEditingController();
    String requestType='contact',preferredTime='فرقی ندارد';
    DateTime? preferredDate;
    bool sending=false;
    final result=await showModalBottomSheet<bool>(
      context:c,isScrollControlled:true,useSafeArea:true,backgroundColor:Colors.transparent,
      builder:(ctx)=>StatefulBuilder(builder:(ctx,setModal)=>Padding(
        padding:EdgeInsets.only(bottom:MediaQuery.of(ctx).viewInsets.bottom),
        child:Container(
          constraints:BoxConstraints(maxHeight:MediaQuery.of(ctx).size.height*.92),
          decoration:const BoxDecoration(color:Color(0xFFF8FAF6),borderRadius:BorderRadius.vertical(top:Radius.circular(27))),
          child:Column(mainAxisSize:MainAxisSize.min,children:[
            Padding(padding:const EdgeInsets.fromLTRB(18,12,18,8),child:Column(children:[
              Container(width:42,height:4,decoration:BoxDecoration(color:const Color(0xFFD5DED2),borderRadius:BorderRadius.circular(5))),
              const SizedBox(height:17),
              Row(children:[
                Container(width:48,height:48,decoration:BoxDecoration(color:cLime.withValues(alpha:.32),borderRadius:BorderRadius.circular(16)),child:const Icon(Icons.support_agent_rounded,color:cGreen,size:27)),
                const SizedBox(width:12),
                const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Text('ارتباط با آگهی‌گذار',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:cGreen)),
                  SizedBox(height:3),Text('درخواستت را ثبت کن تا برای هماهنگی با تو تماس بگیرند.',style:TextStyle(fontSize:11,color:Colors.black54))
                ])),
                IconButton(onPressed:()=>Navigator.pop(ctx,false),icon:const Icon(Icons.close))
              ])
            ])),
            const Divider(height:1,color:cLine),
            Flexible(child:SingleChildScrollView(padding:const EdgeInsets.fromLTRB(18,16,18,18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              const Text('چه درخواستی داری؟',style:TextStyle(fontWeight:FontWeight.w900,fontSize:13)),
              const SizedBox(height:10),
              Row(children:[
                for(final option in [('contact','درخواست تماس',Icons.call_outlined),('visit','بازدید ملک',Icons.calendar_month_outlined),('information','اطلاعات بیشتر',Icons.info_outline_rounded)])
                  Expanded(child:Padding(padding:const EdgeInsets.only(left:6),child:InkWell(
                    onTap:()=>setModal(()=>requestType=option.$1),
                    borderRadius:BorderRadius.circular(14),
                    child:AnimatedContainer(duration:const Duration(milliseconds:160),padding:const EdgeInsets.symmetric(vertical:13,horizontal:5),decoration:BoxDecoration(color:requestType==option.$1?cGreen:Colors.white,borderRadius:BorderRadius.circular(14),border:Border.all(color:requestType==option.$1?cGreen:cLine)),
                      child:Column(children:[Icon(option.$3,color:requestType==option.$1?Colors.white:cGreen,size:21),const SizedBox(height:6),Text(option.$2,textAlign:TextAlign.center,style:TextStyle(fontSize:10,fontWeight:FontWeight.w800,color:requestType==option.$1?Colors.white:cGreen))])
                    )
                  )))
              ]),
              const SizedBox(height:19),
              const Text('اطلاعات تماس',style:TextStyle(fontWeight:FontWeight.w900,fontSize:13)),
              const SizedBox(height:9),
              TextField(controller:name,textDirection:TextDirection.rtl,decoration:InputDecoration(labelText:'نام و نام خانوادگی',prefixIcon:const Icon(Icons.person_outline),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:const BorderSide(color:cLine)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:const BorderSide(color:cLine)))),
              const SizedBox(height:10),
              TextField(controller:phone,keyboardType:TextInputType.phone,textDirection:TextDirection.ltr,decoration:InputDecoration(labelText:'شماره موبایل برای تماس',prefixIcon:const Icon(Icons.phone_android_outlined),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:const BorderSide(color:cLine)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:const BorderSide(color:cLine)))),
              const SizedBox(height:18),
              const Text('زمان مناسب هماهنگی',style:TextStyle(fontWeight:FontWeight.w900,fontSize:13)),
              const SizedBox(height:9),
              Wrap(spacing:7,runSpacing:7,children:[
                for(final t in ['فرقی ندارد','صبح','ظهر','عصر','شب'])
                  ChoiceChip(label:Text(t),selected:preferredTime==t,onSelected:(_)=>setModal(()=>preferredTime=t),selectedColor:cLime,backgroundColor:Colors.white,side:const BorderSide(color:cLine),labelStyle:TextStyle(fontSize:11,color:cGreen,fontWeight:preferredTime==t?FontWeight.w900:FontWeight.w600))
              ]),
              if(requestType=='visit')Padding(padding:const EdgeInsets.only(top:12),child:OutlinedButton.icon(
                onPressed:()async{final picked=await showDatePicker(context:ctx,initialDate:DateTime.now().add(const Duration(days:1)),firstDate:DateTime.now(),lastDate:DateTime.now().add(const Duration(days:90)),helpText:'تاریخ پیشنهادی بازدید');if(picked!=null)setModal(()=>preferredDate=picked);},
                icon:const Icon(Icons.event_available_outlined),label:Text(preferredDate==null?'انتخاب تاریخ پیشنهادی بازدید':'تاریخ: ${preferredDate!.year}/${preferredDate!.month}/${preferredDate!.day}'),
              )),
              const SizedBox(height:18),
              const Text('پیام شما (اختیاری)',style:TextStyle(fontWeight:FontWeight.w900,fontSize:13)),
              const SizedBox(height:8),
              TextField(controller:message,maxLines:3,minLines:2,maxLength:500,decoration:InputDecoration(hintText:'مثلاً برای بازدید حضوری این ملک در اولین فرصت هماهنگ کنید...',filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:const BorderSide(color:cLine)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:const BorderSide(color:cLine)))),
              Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:cLime.withValues(alpha:.18),borderRadius:BorderRadius.circular(13)),child:const Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.lock_outline_rounded,color:cGreen,size:18),SizedBox(width:8),Expanded(child:Text('اطلاعات تماس فقط برای پیگیری همین درخواست در اختیار آگهی‌گذار قرار می‌گیرد.',style:TextStyle(fontSize:10,height:1.7,color:cGreen,fontWeight:FontWeight.w600)))]))
            ]))),
            Container(padding:const EdgeInsets.fromLTRB(18,11,18,16),decoration:const BoxDecoration(color:Colors.white,border:Border(top:BorderSide(color:cLine))),child:SizedBox(width:double.infinity,height:51,child:FilledButton.icon(
              onPressed:sending?null:()async{
                final cleanPhone=phone.text.replaceAll(RegExp(r'[^0-9+]'),'');
                if(name.text.trim().length<3){vyToast(c,'نام و نام خانوادگی را کامل وارد کن.');return;}
                if(cleanPhone.replaceAll(RegExp(r'[^0-9]'),'').length<10){vyToast(c,'شماره موبایل معتبر وارد کن.');return;}
                if(requestType=='visit'&&preferredDate==null){vyToast(c,'تاریخ پیشنهادی بازدید را انتخاب کن.');return;}
                setModal(()=>sending=true);
                try{
                  final typeLabel=requestType=='visit'?'بازدید ملک':requestType=='information'?'دریافت اطلاعات':'درخواست تماس';
                  final body=message.text.trim().isEmpty?'درخواست: '+typeLabel:message.text.trim();
                  await db.from('vahedyab_inquiries').insert({
                    'listing_id':id,'sender_id':u.id,'recipient_id':owner,'sender_name':name.text.trim(),'sender_phone':cleanPhone,'message':body,
                    'request_type':requestType,'preferred_date':preferredDate?.toIso8601String().substring(0,10),'preferred_time':preferredTime
                  });
                  if(ctx.mounted)Navigator.pop(ctx,true);
                }catch(e){if(ctx.mounted){setModal(()=>sending=false);vyToast(c,vyFriendlyError(e,action:'ثبت درخواست'));}}
              },
              icon:sending?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white)):const Icon(Icons.send_rounded),
              label:Text(sending?'در حال ثبت درخواست...':'ثبت و ارسال درخواست',style:const TextStyle(fontWeight:FontWeight.w900,fontSize:13))
            )))
          ])
        )
      ))
    );
    name.dispose();phone.dispose();message.dispose();
    if(result==true&&c.mounted)vyToast(c,'درخواستت با موفقیت برای آگهی‌گذار ارسال شد.');
  }
}

class _VyInquiry extends StatelessWidget {
  const _VyInquiry({required this.listingId,required this.ownerId});
  final String listingId,ownerId;
  @override Widget build(BuildContext c)=>SizedBox(width:double.infinity,child:FilledButton.icon(
    style:FilledButton.styleFrom(backgroundColor:cGreen,foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(vertical:15),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14))),
    onPressed:()=>ScrollToInquiry.open(c,listingId,ownerId),
    icon:const Icon(Icons.support_agent_rounded),label:const Text('ثبت درخواست تماس یا بازدید',style:TextStyle(fontWeight:FontWeight.w900))
  ));
}

class _AccountAction extends StatelessWidget {
  const _AccountAction({required this.icon,required this.title,required this.subtitle,required this.onTap});
  final IconData icon; final String title,subtitle; final VoidCallback onTap;
  @override Widget build(BuildContext context)=>Card(
    margin:const EdgeInsets.only(bottom:8),
    child:ListTile(
      leading:CircleAvatar(backgroundColor:cGreen.withValues(alpha:.10),child:Icon(icon,color:cGreen)),
      title:Text(title,style:const TextStyle(fontWeight:FontWeight.w800)),
      subtitle:Text(subtitle),
      trailing:const Icon(Icons.chevron_left),
      onTap:onTap,
    ),
  );
}

class AccountScreen extends StatefulWidget {const AccountScreen({super.key});@override State<AccountScreen> createState()=>_AccountScreenState();}
class _AccountScreenState extends State<AccountScreen>{
  bool loading=true,admin=false;Map<String,dynamic>? profile;
  @override void initState(){super.initState();load();}
  Future<void> load()async{final u=db.auth.currentUser;if(u!=null){try{profile=await db.from('vahedyab_profiles').select('*').eq('user_id',u.id).maybeSingle();final a=await db.from('vahedyab_admins').select('user_id').eq('user_id',u.id).maybeSingle();admin=a!=null;}catch(_){}}if(mounted)setState(()=>loading=false);}
  Future<void> auth({bool signup=false})async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>AuthScreen(initialSignup:signup,onAuthenticated:()=>Navigator.pop(context))));if(mounted){setState(()=>loading=true);await load();}}
  @override Widget build(BuildContext c){final u=db.auth.currentUser;if(loading)return const Center(child:CircularProgressIndicator());if(u==null)return VyPage(title:'حساب کاربری',child:ListView(padding:const EdgeInsets.all(20),children:[const VyLogo(),const SizedBox(height:18),const Text('مدیریت حساب و آگهی‌ها',style:TextStyle(fontWeight:FontWeight.w900,fontSize:22)),const SizedBox(height:8),const Text('برای ثبت آگهی و پیگیری درخواست‌ها وارد حساب شو. مشاهده آگهی‌های عمومی آزاد است.'),const SizedBox(height:18),FilledButton(onPressed:()=>auth(),child:const Text('ورود به حساب')),OutlinedButton(onPressed:()=>auth(signup:true),child:const Text('ساخت حساب')),const SizedBox(height:16),const _SettingsLinks()]));
  return VyPage(title:'حساب کاربری',actions:[IconButton(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const SettingsScreen())),icon:const Icon(Icons.settings_outlined))],child:RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(17),children:[
    const VyLogo(),const SizedBox(height:14),Card(child:ListTile(isThreeLine:false,leading:const CircleAvatar(child:Icon(Icons.person)),title:Text(profile?['display_name']?.toString().trim().isNotEmpty==true?profile!['display_name'].toString():(u.email??'حساب کاربری'),style:const TextStyle(fontWeight:FontWeight.w900)),subtitle:profile?['display_name']?.toString().trim().isNotEmpty==true?Text(u.email??''):null,trailing:profile?['verification_status']=='verified'?const Icon(Icons.verified_rounded,color:cGreen,size:25):null)),
    const SizedBox(height:18),
    _AccountAction(icon:Icons.real_estate_agent,title:'آگهی‌های من',subtitle:'مشاهده و مدیریت آگهی‌های ثبت‌شده',onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const MyListingsScreen()))),
    _AccountAction(icon:Icons.mark_email_unread_outlined,title:'درخواست‌های دریافتی',subtitle:'مدیریت درخواست تماس و بازدید متقاضیان',onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const InquiryInboxScreen()))),
    _AccountAction(icon:Icons.favorite_border,title:'علاقه‌مندی‌ها',subtitle:'آگهی‌های ذخیره‌شده',onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const FavoritesScreen()))),
    _AccountAction(icon:Icons.person_outline,title:'ویرایش اطلاعات حساب',subtitle:'اطلاعات فردی، حرفه‌ای، محدوده فعالیت و تصویر پروفایل',onTap:()async{await Navigator.push(c,MaterialPageRoute(builder:(_)=>const ProfileEditScreen()));if(mounted){setState(()=>loading=true);await load();}}),
     if(profile?['verification_status']!='verified')_AccountAction(icon:Icons.verified_user_outlined,title:'درخواست تأیید حساب حرفه‌ای',subtitle:'ارسال مشخصات مشاور یا آژانس برای بررسی مدیران',onTap:()async{await Navigator.push(c,MaterialPageRoute(builder:(_)=>const VerificationRequestScreen()));if(mounted){setState(()=>loading=true);await load();}}),
    if(admin)_AccountAction(icon:Icons.admin_panel_settings,title:'پنل مدیریت واحد‌یاب',subtitle:'مدیریت آگهی‌ها، گزارش‌ها و کاربران',onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const AdminDashboardScreen()))),
    _AccountAction(icon:Icons.settings,title:'تنظیمات و راهنما',subtitle:'قوانین، پرسش‌های متداول و پشتیبانی',onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const SettingsScreen()))),
    const SizedBox(height:14),OutlinedButton.icon(onPressed:()async{try{await VyPushNotifications.unregisterCurrentDevice();}catch(_){}await db.auth.signOut();if(mounted)setState(()=>profile=null);},icon:const Icon(Icons.logout),label:const Text('خروج از حساب')),
  ])));
  }
}

class InquiryInboxScreen extends StatefulWidget {
  const InquiryInboxScreen({super.key});
  @override State<InquiryInboxScreen> createState()=>_InquiryInboxScreenState();
}
class _InquiryInboxScreenState extends State<InquiryInboxScreen>{
  bool loading=true,busy=false;
  String filter='all',message='';
  List<Map<String,dynamic>> rows=[];
  @override void initState(){super.initState();load();}
  Future<void> load()async{
    if(mounted)setState(()=>loading=true);
    try{
      final r=await db.from('vahedyab_inquiries').select('id,listing_id,sender_name,sender_phone,message,request_type,preferred_date,preferred_time,status,created_at,vahedyab_listings(title,city,neighborhood)').eq('recipient_id',db.auth.currentUser!.id).order('created_at',ascending:false);
      rows=List<Map<String,dynamic>>.from(r);message='';
    }catch(e){message=vyFriendlyError(e,action:'دریافت درخواست‌ها');}
    if(mounted)setState(()=>loading=false);
  }
  Future<void> changeStatus(Map<String,dynamic> item,String status)async{
    if(busy)return;setState(()=>busy=true);
    try{
      await db.from('vahedyab_inquiries').update({'status':status}).eq('id',item['id']).eq('recipient_id',db.auth.currentUser!.id);
      rows=rows.map((r)=>r['id']==item['id']?{...r,'status':status}:r).toList();
      message='وضعیت درخواست به‌روزرسانی شد.';
    }catch(e){message=vyFriendlyError(e,action:'تغییر وضعیت');}
    if(mounted)setState(()=>busy=false);
  }
  String typeLabel(String? type)=>switch(type){'visit'=>'درخواست بازدید','information'=>'دریافت اطلاعات',_=>'درخواست تماس'};
  String statusLabel(String? status)=>switch(status){'new'=>'جدید','read'=>'مشاهده‌شده','contacted'=>'تماس گرفته‌شده','closed'=>'بسته‌شده',_=>status??'نامشخص'};
  Color statusColor(String? status)=>status=='new'?const Color(0xFFB36B13):status=='closed'?Colors.grey:cGreen;
  @override Widget build(BuildContext c){
    final visible=filter=='all'?rows:rows.where((r)=>r['status']==filter).toList();
    final unread=rows.where((r)=>r['status']=='new').length;
    return VyPage(title:'درخواست‌های دریافتی',actions:[IconButton(onPressed:busy?null:load,icon:const Icon(Icons.refresh))],child:loading?const Center(child:CircularProgressIndicator()):Column(children:[
      Container(margin:const EdgeInsets.fromLTRB(14,14,14,8),padding:const EdgeInsets.all(16),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF244B35),Color(0xFF376B49)]),borderRadius:BorderRadius.circular(19)),child:Row(children:[
        const CircleAvatar(backgroundColor:Color(0x44FFFFFF),child:Icon(Icons.mark_email_unread_outlined,color:Colors.white)),
        const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('مرکز ارتباط با متقاضیان',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:15)),Text('${rows.length} درخواست ثبت‌شده',style:const TextStyle(color:Colors.white70,fontSize:11))])),
        Column(children:[Text(unread.toString(),style:const TextStyle(color:cLime,fontWeight:FontWeight.w900,fontSize:24)),const Text('جدید',style:TextStyle(color:Colors.white70,fontSize:10))])
      ])),
      SingleChildScrollView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:12,vertical:7),child:Row(children:[
        for(final e in {'all':'همه','new':'جدید','read':'مشاهده‌شده','contacted':'تماس‌گرفته','closed':'بسته‌شده'}.entries)
          Padding(padding:const EdgeInsets.only(left:6),child:ChoiceChip(label:Text(e.value),selected:filter==e.key,onSelected:(_)=>setState(()=>filter=e.key)))
      ])),
      if(message.isNotEmpty)Padding(padding:const EdgeInsets.all(8),child:Text(message,style:const TextStyle(color:cGreen,fontSize:11))),
      Expanded(child:visible.isEmpty?Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.inbox_outlined,size:50,color:cGreen),const SizedBox(height:10),Text(rows.isEmpty?'هنوز درخواستی برای آگهی‌هایت ثبت نشده است.':'در این وضعیت درخواستی وجود ندارد.',style:const TextStyle(color:Colors.black54))])):ListView.builder(padding:const EdgeInsets.fromLTRB(13,5,13,18),itemCount:visible.length,itemBuilder:(c,i){
        final x=visible[i],listing=Map<String,dynamic>.from(x['vahedyab_listings']??{});
        final status=x['status']?.toString()??'new';
        final date=DateTime.tryParse(x['created_at']?.toString()??'')?.toLocal();
        final dateText=date==null?'': '${date.year}/${date.month.toString().padLeft(2,'0')}/${date.day.toString().padLeft(2,'0')}  ${date.hour.toString().padLeft(2,'0')}:${date.minute.toString().padLeft(2,'0')}';
        return Container(margin:const EdgeInsets.only(bottom:11),padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(19),border:Border.all(color:cLine),boxShadow:[BoxShadow(color:cGreen.withValues(alpha:.035),blurRadius:15,offset:const Offset(0,5))]),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[Expanded(child:Text(x['sender_name']?.toString()??'متقاضی',style:const TextStyle(fontWeight:FontWeight.w900,fontSize:15))),Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:5),decoration:BoxDecoration(color:statusColor(status).withValues(alpha:.10),borderRadius:BorderRadius.circular(20)),child:Text(statusLabel(status),style:TextStyle(color:statusColor(status),fontWeight:FontWeight.w800,fontSize:10)))]),
          const SizedBox(height:8),
          Text(typeLabel(x['request_type']?.toString()),style:const TextStyle(color:cGreen,fontWeight:FontWeight.w800,fontSize:12)),
          const SizedBox(height:5),
          Row(children:[const Icon(Icons.home_work_outlined,size:15,color:Colors.black45),const SizedBox(width:5),Expanded(child:Text(listing['title']?.toString()??'آگهی ملک',style:const TextStyle(fontSize:11,color:Colors.black54),maxLines:2,overflow:TextOverflow.ellipsis))]),
          if(x['sender_phone']!=null)Padding(padding:const EdgeInsets.only(top:10),child:Container(padding:const EdgeInsets.all(11),decoration:BoxDecoration(color:const Color(0xFFF1F5EF),borderRadius:BorderRadius.circular(12)),child:Row(children:[const Icon(Icons.phone_android,color:cGreen,size:18),const SizedBox(width:8),Expanded(child:SelectableText(x['sender_phone'].toString(),textDirection:TextDirection.ltr,style:const TextStyle(fontWeight:FontWeight.w900))),IconButton(visualDensity:VisualDensity.compact,onPressed:()=>Clipboard.setData(ClipboardData(text:x['sender_phone'].toString())),icon:const Icon(Icons.copy_rounded,size:18,color:cGreen),tooltip:'کپی شماره')]))),
          if(x['preferred_date']!=null||x['preferred_time']!=null)Padding(padding:const EdgeInsets.only(top:9),child:Row(children:[const Icon(Icons.event_available_outlined,size:16,color:cGreen),const SizedBox(width:6),Expanded(child:Text([if(x['preferred_date']!=null)'تاریخ پیشنهادی: ${x['preferred_date']}',if(x['preferred_time']!=null)'زمان: ${x['preferred_time']}'].join('، '),style:const TextStyle(fontSize:11,color:Colors.black54)))])),
          if((x['message']?.toString()??'').isNotEmpty)Padding(padding:const EdgeInsets.only(top:10),child:Container(width:double.infinity,padding:const EdgeInsets.all(11),decoration:BoxDecoration(color:cBg,borderRadius:BorderRadius.circular(12)),child:Text(x['message'].toString(),style:const TextStyle(fontSize:12,height:1.8)))),
          const SizedBox(height:9),Row(children:[Expanded(child:Text(dateText,style:const TextStyle(fontSize:10,color:Colors.black45))),PopupMenuButton<String>(enabled:!busy,onSelected:(v)=>changeStatus(x,v),itemBuilder:(_)=>const [PopupMenuItem(value:'new',child:Text('علامت‌گذاری به‌عنوان جدید')),PopupMenuItem(value:'read',child:Text('مشاهده‌شده')),PopupMenuItem(value:'contacted',child:Text('تماس گرفته شد')),PopupMenuItem(value:'closed',child:Text('بستن درخواست'))],child:Container(padding:const EdgeInsets.symmetric(horizontal:11,vertical:8),decoration:BoxDecoration(border:Border.all(color:cLine),borderRadius:BorderRadius.circular(11)),child:const Row(children:[Icon(Icons.tune,size:15,color:cGreen),SizedBox(width:5),Text('مدیریت وضعیت',style:TextStyle(fontSize:10,fontWeight:FontWeight.w800,color:cGreen))])))])
        ]));
      }))
    ]));
  }
}

class MyListingsScreen extends StatefulWidget{const MyListingsScreen({super.key});@override State<MyListingsScreen> createState()=>_MyListingsScreenState();}
class _MyListingsScreenState extends State<MyListingsScreen>{
  bool loading=true,busy=false;String filter='all',message='';
  List<Map<String,dynamic>> rows=[];
  Map<String,List<Map<String,dynamic>>> analyticsByListing={};
  Map<String,int> favoriteCounts={};
  static const labels={'draft':'پیش‌نویس','pending_review':'در انتظار بررسی','published':'منتشرشده','rejected':'ردشده','paused':'متوقف‌شده','expired':'منقضی‌شده','archived':'بایگانی'};
  @override void initState(){super.initState();load();}
  Future<void> load()async{
    if(mounted)setState(()=>loading=true);
    try{final r=await db.from('vahedyab_listings').select('id,title,status,rejection_reason,description,contact_name,contact_phone,city,neighborhood,area_sqm,price_total,deposit_amount,rent_amount,view_count,total_view_count,created_at,vahedyab_listing_media(storage_path,is_cover)').eq('owner_id',db.auth.currentUser!.id).order('created_at',ascending:false);rows=List<Map<String,dynamic>>.from(r);
      final ids=rows.map((x)=>x['id'].toString()).toList();analyticsByListing={};favoriteCounts={};
      if(ids.isNotEmpty){
        final results=await Future.wait<dynamic>(<Future<dynamic>>[db.from('vahedyab_listing_analytics').select('listing_id,event_type,event_date').inFilter('listing_id',ids).order('event_date',ascending:true),db.rpc('vahedyab_get_listing_favorite_counts',params:{'p_listing_ids':ids})]);
        for(final e in (results[0] as List)){final event=Map<String,dynamic>.from(e);final id=event['listing_id'].toString();(analyticsByListing[id]??=[]).add(event);}
        for(final item in (results[1] as List)){final row=Map<String,dynamic>.from(item);favoriteCounts[row['listing_id'].toString()]=(row['favorite_count'] as num?)?.toInt()??0;}
      }
    }
    catch(e){message=vyFriendlyError(e,action:'دریافت آگهی‌ها');}
    if(mounted)setState(()=>loading=false);
  }
  Future<void> changeStatus(Map<String,dynamic> x,String status)async{
    if(busy)return;setState(()=>busy=true);
    try{await db.from('vahedyab_listings').update({'status':status,'updated_at':DateTime.now().toUtc().toIso8601String()}).eq('id',x['id']).eq('owner_id',db.auth.currentUser!.id);message=status=='paused'?'آگهی متوقف شد.':'آگهی برای بررسی مجدد ارسال شد.';await load();}
    catch(e){message=vyFriendlyError(e,action:'تغییر وضعیت');}
    if(mounted)setState(()=>busy=false);
  }
  Future<void> submitDraft(Map<String,dynamic> x)async{
    if(busy)return;setState(()=>busy=true);
    try{await db.from('vahedyab_listings').update({'status':'pending_review','payment_status':'free','updated_at':DateTime.now().toUtc().toIso8601String()}).eq('id',x['id']).eq('owner_id',db.auth.currentUser!.id).eq('status','draft');message='آگهی برای بررسی مدیران ارسال شد.';await load();}
    catch(e){message=vyFriendlyError(e,action:'ارسال آگهی');}
    if(mounted)setState(()=>busy=false);
  }
  Future<void> deleteListing(Map<String,dynamic> x)async{
    if(busy)return;
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('حذف آگهی'),content:Text('آگهی «'+(x['title']??'').toString()+'» و فایل‌های مرتبط حذف شوند؟ این عملیات برگشت‌پذیر نیست.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),style:FilledButton.styleFrom(backgroundColor:Colors.red),child:const Text('حذف آگهی'))]));
    if(ok!=true)return;setState(()=>busy=true);
    try{final media=List<Map<String,dynamic>>.from((x['vahedyab_listing_media'] as List?)?.cast<Map<String,dynamic>>()??[]);final paths=media.map((m)=>m['storage_path'].toString()).where((p)=>p.isNotEmpty).toList();if(paths.isNotEmpty)await db.storage.from(cBucket).remove(paths);await db.from('vahedyab_listings').delete().eq('id',x['id']).eq('owner_id',db.auth.currentUser!.id);message='آگهی حذف شد.';await load();}
    catch(e){message=vyFriendlyError(e,action:'حذف آگهی');}
    if(mounted)setState(()=>busy=false);
  }
  Future<void> editRejected(Map<String,dynamic> x)async{
    final title=TextEditingController(text:x['title']?.toString()??'');
    final desc=TextEditingController(text:x['description']?.toString()??'');
    final area=TextEditingController(text:x['area_sqm']?.toString()??'');
    final price=TextEditingController(text:x['price_total']?.toString()??'');
    final deposit=TextEditingController(text:x['deposit_amount']?.toString()??'');
    final rent=TextEditingController(text:x['rent_amount']?.toString()??'');
    final name=TextEditingController(text:x['contact_name']?.toString()??'');
    final phone=TextEditingController(text:x['contact_phone']?.toString()??'');
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('اصلاح آگهی ردشده'),content:SizedBox(width:420,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
      TextField(controller:title,decoration:const InputDecoration(labelText:'عنوان آگهی')),TextField(controller:desc,maxLines:3,decoration:const InputDecoration(labelText:'توضیحات')),
      TextField(controller:area,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'متراژ')),TextField(controller:price,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'قیمت کل (تومان)')),
      TextField(controller:deposit,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'مبلغ رهن (تومان)')),TextField(controller:rent,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'اجاره ماهانه (تومان)')),
      TextField(controller:name,decoration:const InputDecoration(labelText:'نام آگهی‌دهنده')),TextField(controller:phone,onChanged:(_)=>setState((){}),keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'شماره تماس')),
    ]))),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('ذخیره اصلاحات'))]));
    if(ok==true){
      if(title.text.trim().length<8||name.text.trim().length<3||phone.text.trim().length<10){message='عنوان، نام و شماره تماس معتبر را وارد کن.';if(mounted)setState((){});}
      else{setState(()=>busy=true);try{
        num? n(String v)=>num.tryParse(v.trim().replaceAll(',',''));
        await db.from('vahedyab_listings').update({'title':title.text.trim(),'description':desc.text.trim(),'area_sqm':n(area.text),'price_total':n(price.text),'deposit_amount':n(deposit.text),'rent_amount':n(rent.text),'contact_name':name.text.trim(),'contact_phone':phone.text.trim(),'updated_at':DateTime.now().toUtc().toIso8601String()}).eq('id',x['id']).eq('owner_id',db.auth.currentUser!.id).eq('status','rejected');
        await db.rpc('vahedyab_resubmit_paid_listing',params:{'p_listing_id':x['id']});message='اصلاحات ذخیره و برای بررسی مجدد ارسال شد.';await load();
      }catch(e){message=vyFriendlyError(e,action:'ذخیره آگهی');}if(mounted)setState(()=>busy=false);}
    }
    title.dispose();desc.dispose();area.dispose();price.dispose();deposit.dispose();rent.dispose();name.dispose();phone.dispose();
  }
  @override Widget build(BuildContext c){
    final visible=filter=='all'?rows:rows.where((x)=>x['status']==filter).toList();
    return VyPage(title:'آگهی‌های من',actions:[IconButton(onPressed:busy?null:load,icon:const Icon(Icons.refresh))],child:loading?const Center(child:CircularProgressIndicator()):Column(children:[
      SingleChildScrollView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.fromLTRB(12,12,12,4),child:Row(children:[for(final e in {'all':'همه','published':'منتشرشده','pending_review':'در انتظار بررسی','rejected':'ردشده','draft':'پیش‌نویس','paused':'متوقف‌شده'}.entries)Padding(padding:const EdgeInsets.only(left:6),child:ChoiceChip(label:Text(e.value),selected:filter==e.key,onSelected:(_)=>setState(()=>filter=e.key)))])),
      if(message.isNotEmpty)Padding(padding:const EdgeInsets.all(10),child:Text(message,style:const TextStyle(color:cGreen,fontSize:12))),
      Expanded(child:visible.isEmpty?Center(child:Text(rows.isEmpty?'هنوز آگهی‌ای ثبت نکرده‌ای.':'در این دسته آگهی‌ای وجود ندارد.')):ListView.builder(padding:const EdgeInsets.all(12),itemCount:visible.length,itemBuilder:(c,i){
        final x=visible[i];final status=x['status']?.toString()??'';final media=(x['vahedyab_listing_media'] as List?)??[];final cover=media.cast<Map>().where((m)=>m['is_cover']==true).firstOrNull??(media.isNotEmpty?media.first as Map:{});final path=cover['storage_path']?.toString();final image=path==null?null:db.storage.from(cBucket).getPublicUrl(path);
        return Card(margin:const EdgeInsets.only(bottom:12),clipBehavior:Clip.antiAlias,child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[if(image!=null)ClipRRect(borderRadius:BorderRadius.circular(10),child:Image.network(image,width:94,height:82,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const SizedBox(width:94,height:82,child:Icon(Icons.home_work_outlined))))else const SizedBox(width:94,height:82,child:Icon(Icons.home_work_outlined,size:38)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(x['title']?.toString()??'آگهی ملک',maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w900)),const SizedBox(height:6),Text((x['city']??'').toString()+'، '+(x['neighborhood']??'').toString(),style:const TextStyle(fontSize:11,color:Colors.black54)),const SizedBox(height:5),Text(labels[status]??status,style:const TextStyle(color:cGreen,fontWeight:FontWeight.w800,fontSize:12))]))]),
          if(status=='rejected'&&x['rejection_reason']!=null)Container(width:double.infinity,margin:const EdgeInsets.only(top:10),padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:Colors.red.withValues(alpha:.07),borderRadius:BorderRadius.circular(10)),child:Text('علت رد: '+x['rejection_reason'].toString(),style:const TextStyle(color:Colors.red,fontSize:12))),
          if(status=='published')Padding(padding:const EdgeInsets.only(top:13),child:_VyListingAnalytics(listing:x,events:analyticsByListing[x['id'].toString()]??const [],favoriteCount:favoriteCounts[x['id'].toString()]??0)),
          Padding(padding:const EdgeInsets.only(top:8),child:Wrap(spacing:6,runSpacing:5,children:[if(x['area_sqm']!=null)Chip(label:Text(x['area_sqm'].toString()+' متر'))])),
          const Divider(height:18),Wrap(spacing:7,runSpacing:7,children:[
            OutlinedButton.icon(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>ListingDetailScreen(id:x['id'].toString()))),icon:const Icon(Icons.visibility_outlined),label:const Text('جزئیات')),
            if(status=='published')OutlinedButton.icon(onPressed:busy?null:()=>changeStatus(x,'paused'),icon:const Icon(Icons.pause_circle_outline),label:const Text('توقف انتشار')),
            if(status=='paused')FilledButton.tonalIcon(onPressed:busy?null:()=>changeStatus(x,'pending_review'),icon:const Icon(Icons.refresh),label:const Text('ارسال مجدد')),
            if(status=='draft')FilledButton.tonalIcon(onPressed:busy?null:()=>submitDraft(x),icon:const Icon(Icons.send),label:const Text('ارسال برای بررسی')),
            if(status=='rejected')OutlinedButton.icon(onPressed:busy?null:()=>editRejected(x),icon:const Icon(Icons.edit_outlined),label:const Text('اصلاح آگهی')),
            OutlinedButton.icon(onPressed:busy?null:()=>deleteListing(x),style:OutlinedButton.styleFrom(foregroundColor:Colors.red),icon:const Icon(Icons.delete_outline),label:const Text('حذف')),
          ]),
        ])));
      })),
    ]));
  }
}


class _VyListingAnalytics extends StatelessWidget{
  const _VyListingAnalytics({required this.listing,required this.events,required this.favoriteCount});
  final Map<String,dynamic> listing;final List<Map<String,dynamic>> events;final int favoriteCount;
  String _day(DateTime d)=>'${d.year.toString().padLeft(4,'0')}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
  @override Widget build(BuildContext context){
    final now=DateTime.now().toUtc().add(const Duration(hours:3,minutes:30));
    final days=List.generate(7,(i)=>DateTime(now.year,now.month,now.day).subtract(Duration(days:6-i)));
    final views=days.map((d)=>events.where((e)=>e['event_type']=='view'&&e['event_date'].toString().startsWith(_day(d))).length).toList();
    final impressions=days.map((d)=>events.where((e)=>e['event_type']=='impression'&&e['event_date'].toString().startsWith(_day(d))).length).toList();
    final maxValue=[...views,...impressions,1].reduce((a,b)=>a>b?a:b);
    final total=(listing['total_view_count'] as num?)?.toInt()??0;
    final unique=(listing['view_count'] as num?)?.toInt()??0;
    final searchImpressions=events.where((e)=>e['event_type']=='impression').length;
    Widget metric(IconData icon,String value,String label,{bool highlight=false})=>Expanded(child:Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:12),decoration:BoxDecoration(color:highlight?cLime.withValues(alpha:.19):const Color(0xFFF5F7F2),borderRadius:BorderRadius.circular(14),border:Border.all(color:highlight?cLime.withValues(alpha:.55):cLine)),child:Column(children:[Icon(icon,size:17,color:cGreen),const SizedBox(height:6),Text(value,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:17,color:cGreen)),const SizedBox(height:3),Text(label,textAlign:TextAlign.center,style:const TextStyle(fontSize:9,color:Colors.black54))])));
    return Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFF8FBF4),Color(0xFFEFF5E8)],begin:Alignment.topRight,end:Alignment.bottomLeft),borderRadius:BorderRadius.circular(19),border:Border.all(color:const Color(0xFFDCE8D2))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Container(width:34,height:34,decoration:BoxDecoration(color:cGreen,borderRadius:BorderRadius.circular(11)),child:const Icon(Icons.insights_rounded,color:cLime,size:19)),const SizedBox(width:9),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('عملکرد و آمار آگهی',style:TextStyle(fontWeight:FontWeight.w900,fontSize:13,color:cGreen)),Text('نمای کلی تعامل کاربران با این آگهی',style:TextStyle(fontSize:10,color:Colors.black54))])),const Icon(Icons.auto_graph_rounded,color:cGreen,size:19)]),
      const SizedBox(height:12),Row(children:[metric(Icons.visibility_outlined,unique.toString(),'بازدیدکننده یکتا',highlight:true),const SizedBox(width:8),metric(Icons.favorite_border,favoriteCount.toString(),'علاقه‌مندی')]),const SizedBox(height:7),Row(children:[metric(Icons.search_rounded,searchImpressions.toString(),'نمایش در جست‌وجو'),const SizedBox(width:8),metric(Icons.remove_red_eye_outlined,total.toString(),'مجموع بازدید')]),
      const SizedBox(height:15),const Text('روند ۷ روز اخیر',style:TextStyle(fontWeight:FontWeight.w800,fontSize:11,color:cGreen)),const SizedBox(height:9),
      SizedBox(
        height: 105,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(7, (i) {
            final h1 = views[i] == 0 ? 3.0 : (views[i] / maxValue * 62).clamp(5.0, 62.0).toDouble();
            final h2 = impressions[i] == 0 ? 3.0 : (impressions[i] / maxValue * 62).clamp(5.0, 62.0).toDouble();
            return Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(child: Container(width: 9, height: h1, decoration: BoxDecoration(color: cGreen, borderRadius: const BorderRadius.vertical(top: Radius.circular(5))))),
                        const SizedBox(width: 3),
                        Flexible(child: Container(width: 9, height: h2, decoration: BoxDecoration(color: cLime, borderRadius: const BorderRadius.vertical(top: Radius.circular(5))))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(days[i].day.toString(), style: const TextStyle(fontSize: 9, color: Colors.black54)),
                ],
              ),
            );
          }),
        ),
      ),
      const SizedBox(height:8),Wrap(spacing:13,children:[Row(mainAxisSize:MainAxisSize.min,children:[Container(width:8,height:8,decoration:const BoxDecoration(color:cGreen,shape:BoxShape.circle)),const SizedBox(width:5),const Text('بازدید یکتا',style:TextStyle(fontSize:9,color:Colors.black54))]),Row(mainAxisSize:MainAxisSize.min,children:[Container(width:8,height:8,decoration:const BoxDecoration(color:cLime,shape:BoxShape.circle)),const SizedBox(width:5),const Text('نمایش در فهرست',style:TextStyle(fontSize:9,color:Colors.black54))])]),
      const SizedBox(height:7),const Text('آمار روزانه بر اساس زمان ایران محاسبه می‌شود.',style:TextStyle(fontSize:9,color:Colors.black45))
    ]));
  }
}

class _VyGeoPickerTile extends StatelessWidget{
  const _VyGeoPickerTile({required this.title,required this.value,required this.hint,required this.icon,required this.onTap,this.enabled=true});
  final String title,value,hint;
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;
  @override Widget build(BuildContext context)=>Material(
    color:enabled?const Color(0xFFF9FBF7):const Color(0xFFF1F3EF),
    borderRadius:BorderRadius.circular(14),
    child:InkWell(onTap:enabled?onTap:null,borderRadius:BorderRadius.circular(14),child:Container(
      padding:const EdgeInsets.symmetric(horizontal:13,vertical:13),
      decoration:BoxDecoration(borderRadius:BorderRadius.circular(14),border:Border.all(color:cLine)),
      child:Row(children:[
        Icon(icon,color:enabled?cGreen:Colors.black26,size:20),const SizedBox(width:11),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(title,style:const TextStyle(fontSize:10,color:Colors.black54)),
          const SizedBox(height:4),Text(value.isEmpty?hint:value,style:TextStyle(fontSize:13,fontWeight:FontWeight.w800,color:value.isEmpty?Colors.black38:cGreen))
        ])),
        Icon(Icons.expand_more_rounded,color:enabled?cGreen:Colors.black26)
      ])
    ))
  );
}

class ProfileEditScreen extends StatefulWidget{const ProfileEditScreen({super.key});@override State<ProfileEditScreen> createState()=>_ProfileEditScreenState();}
class _ProfileEditScreenState extends State<ProfileEditScreen>{
  final name=TextEditingController(),phone=TextEditingController(),bio=TextEditingController(),agency=TextEditingController(),license=TextEditingController(),website=TextEditingController();
  bool loading=true,saving=false,publicProfile=false;
  String accountType='individual',avatarUrl='',verificationStatus='unverified';
  int? provinceId,countyId,cityId;
  List<Map<String,dynamic>> provinces=[],counties=[],cities=[];
  String? profileError;
  @override void initState(){super.initState();load();}
  @override void dispose(){for(final x in [name,phone,bio,agency,license,website]){x.dispose();}super.dispose();}
  Future<void> load()async{
    try{
      final uid=db.auth.currentUser!.id;
      final results=await Future.wait([
        db.from('vahedyab_profiles').select('*').eq('user_id',uid).maybeSingle(),
        db.from('vahedyab_geo_provinces').select('id,name').order('name'),
      ]);
      final p=results[0] as Map<String,dynamic>?;
      provinces=List<Map<String,dynamic>>.from(results[1] as List);
      if(p!=null){
        name.text=(p['display_name']??'').toString();
        phone.text=(p['phone']??'').toString();
        bio.text=(p['bio']??'').toString();
        agency.text=(p['agency_name']??'').toString();
        license.text=(p['license_number']??'').toString();
        website.text=(p['website']??'').toString();
        accountType=(p['account_type']??'individual').toString();
        publicProfile=p['public_profile_enabled']==true;
        verificationStatus=(p['verification_status']??'unverified').toString();
        provinceId=(p['province_id'] as num?)?.toInt();
        countyId=(p['county_id'] as num?)?.toInt();
        cityId=(p['city_id'] as num?)?.toInt();
        final path=(p['avatar_path']??'').toString();
        if(path.isNotEmpty)avatarUrl=db.storage.from('user-avatars').getPublicUrl(path);
      }
      if(provinceId!=null){
        final rows=await db.from('vahedyab_geo_counties').select('id,name').eq('province_id',provinceId!).order('name');
        counties=List<Map<String,dynamic>>.from(rows);
      }
      if(countyId!=null){
        final rows=await db.from('vahedyab_geo_cities').select('id,name').eq('province_id',provinceId!).eq('county_id',countyId!).order('name');
        cities=List<Map<String,dynamic>>.from(rows);
      }
    }catch(e){profileError=vyFriendlyError(e,action:'دریافت اطلاعات حساب');}
    if(mounted)setState(()=>loading=false);
  }
  Future<void> chooseProvince(int? value)async{
    setState((){provinceId=value;countyId=null;cityId=null;counties=[];cities=[];});
    if(value==null)return;
    try{final rows=await db.from('vahedyab_geo_counties').select('id,name').eq('province_id',value).order('name');if(mounted)setState(()=>counties=List<Map<String,dynamic>>.from(rows));}
    catch(e){if(mounted)vyToast(context,vyFriendlyError(e,action:'دریافت شهرستان‌ها'));}
  }
  Future<void> chooseCounty(int? value)async{
    setState((){countyId=value;cityId=null;cities=[];});
    if(value==null||provinceId==null)return;
    try{final rows=await db.from('vahedyab_geo_cities').select('id,name').eq('province_id',provinceId!).eq('county_id',value).order('name');if(mounted)setState(()=>cities=List<Map<String,dynamic>>.from(rows));}
    catch(e){if(mounted)vyToast(context,vyFriendlyError(e,action:'دریافت شهرها'));}
  }
  Future<int?> pickGeoItem(String title,List<Map<String,dynamic>> rows,int? selected)async{
    final search=TextEditingController();
    final result=await showModalBottomSheet<int>(
      context:context,isScrollControlled:true,useSafeArea:true,backgroundColor:Colors.transparent,
      builder:(ctx)=>StatefulBuilder(builder:(ctx,setSheet){
        final q=search.text.trim().toLowerCase();
        final filtered=rows.where((x)=>x['name'].toString().toLowerCase().contains(q)).toList();
        return Container(
          height:MediaQuery.of(ctx).size.height*.78,
          decoration:const BoxDecoration(color:Color(0xFFF8FAF6),borderRadius:BorderRadius.vertical(top:Radius.circular(24))),
          child:Column(children:[
            Padding(padding:const EdgeInsets.fromLTRB(18,14,18,12),child:Column(children:[
              Container(width:42,height:4,decoration:BoxDecoration(color:const Color(0xFFD5DED2),borderRadius:BorderRadius.circular(8))),
              const SizedBox(height:14),
              Row(children:[Expanded(child:Text('انتخاب $title',style:const TextStyle(fontWeight:FontWeight.w900,fontSize:17,color:cGreen))),IconButton(onPressed:()=>Navigator.pop(ctx),icon:const Icon(Icons.close))]),
              TextField(controller:search,onChanged:(_)=>setSheet((){}),decoration:InputDecoration(hintText:'جست‌وجو در $title...',prefixIcon:const Icon(Icons.search),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:const BorderSide(color:cLine)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:const BorderSide(color:cLine)))),
            ])),
            const Divider(height:1,color:cLine),
            Expanded(child:filtered.isEmpty?const Center(child:Text('موردی با این عبارت پیدا نشد.')):ListView.separated(
              itemCount:filtered.length,separatorBuilder:(_,__)=>const Divider(height:1,indent:18,endIndent:18,color:cLine),
              itemBuilder:(ctx,i){final item=filtered[i];final id=(item['id'] as num).toInt();return ListTile(title:Text(item['name'].toString(),style:const TextStyle(fontWeight:FontWeight.w700)),trailing:id==selected?const Icon(Icons.check_circle,color:cGreen):const Icon(Icons.chevron_left,color:Colors.black38),onTap:()=>Navigator.pop(ctx,id));}
            ))
          ])
        );
      })
    );
    search.dispose();
    return result;
  }
  Future<void> pickAvatar()async{
    try{
      final image=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:88,maxWidth:1400,maxHeight:1400);
      if(image==null)return;
      final bytes=await image.readAsBytes();
      final uid=db.auth.currentUser!.id;
      final path='$uid/profile.jpg';
      await db.storage.from('user-avatars').uploadBinary(path,bytes,fileOptions:const FileOptions(upsert:true,contentType:'image/jpeg'));
      await db.from('vahedyab_profiles').update({'avatar_path':path,'updated_at':DateTime.now().toIso8601String()}).eq('user_id',uid);
      final url=db.storage.from('user-avatars').getPublicUrl(path);
      if(mounted)setState(()=>avatarUrl='$url?t=${DateTime.now().millisecondsSinceEpoch}');
      if(mounted)vyToast(context,'تصویر پروفایل به‌روزرسانی شد.');
    }catch(e){if(mounted)vyToast(context,vyFriendlyError(e,action:'بارگذاری تصویر پروفایل'));}
  }
  Future<void> removeAvatar()async{
    try{
      final uid=db.auth.currentUser!.id;
      await db.storage.from('user-avatars').remove(['$uid/profile.jpg']);
      await db.from('vahedyab_profiles').update({'avatar_path':null,'updated_at':DateTime.now().toIso8601String()}).eq('user_id',uid);
      if(mounted)setState(()=>avatarUrl='');
      if(mounted)vyToast(context,'تصویر پروفایل حذف شد.');
    }catch(e){if(mounted)vyToast(context,vyFriendlyError(e,action:'حذف تصویر پروفایل'));}
  }
  int get completion{
    final checks=[name.text.trim().length>=3,phone.text.trim().length>=10,provinceId!=null,countyId!=null,cityId!=null,bio.text.trim().isNotEmpty,accountType!='agency'||agency.text.trim().isNotEmpty,avatarUrl.isNotEmpty];
    return ((checks.where((x)=>x).length/checks.length)*100).round();
  }
  String labelFor(List<Map<String,dynamic>> rows,int? id){
    for(final row in rows){if((row['id'] as num).toInt()==id)return row['name'].toString();}
    return '';
  }
  Future<void> save()async{
    final uid=db.auth.currentUser?.id;if(uid==null)return;
    final normalized=phone.text.replaceAll(RegExp(r'[^0-9۰-۹٠-٩]'),'').replaceAllMapped(RegExp(r'[۰-۹]'),(m)=>'۰۱۲۳۴۵۶۷۸۹'.indexOf(m[0]!).toString()).replaceAllMapped(RegExp(r'[٠-٩]'),(m)=>'٠١٢٣٤٥٦٧٨٩'.indexOf(m[0]!).toString());
    if(name.text.trim().length<3||normalized.length<10){vyToast(context,'نام و شماره تماس معتبر را وارد کن.');return;}
    if(accountType=='agency'&&agency.text.trim().isEmpty){vyToast(context,'برای حساب آژانس، نام آژانس الزامی است.');return;}
    if((provinceId==null)!=(countyId==null)||(countyId==null)!=(cityId==null)){vyToast(context,'محدوده فعالیت را کامل انتخاب کن یا همه فیلدهای آن را خالی بگذار.');return;}
    setState(()=>saving=true);
    try{
      final payload={'user_id':uid,'display_name':name.text.trim(),'phone':normalized,'bio':bio.text.trim(),'agency_name':agency.text.trim().isEmpty?null:agency.text.trim(),'license_number':license.text.trim().isEmpty?null:license.text.trim(),'website':website.text.trim().isEmpty?null:website.text.trim(),'province_id':provinceId,'province_name':provinceId==null?null:labelFor(provinces,provinceId),'county_id':countyId,'county_name':countyId==null?null:labelFor(counties,countyId),'city_id':cityId,'city':cityId==null?null:labelFor(cities,cityId),'account_type':accountType,'public_profile_enabled':publicProfile,'updated_at':DateTime.now().toIso8601String()};
      await db.from('vahedyab_profiles').upsert(payload,onConflict:'user_id');
      if(mounted){vyToast(context,'اطلاعات حساب با موفقیت ذخیره شد.');Navigator.pop(context,true);}
    }catch(e){if(mounted)vyToast(context,vyFriendlyError(e,action:'ذخیره اطلاعات حساب'));}
    if(mounted)setState(()=>saving=false);
  }
  Widget section(String title,String subtitle,IconData icon,List<Widget> children)=>Container(margin:const EdgeInsets.only(bottom:14),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(20),border:Border.all(color:cLine),boxShadow:[BoxShadow(color:Colors.black.withValues(alpha:.025),blurRadius:14,offset:const Offset(0,5))]),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[Container(width:38,height:38,decoration:BoxDecoration(color:cGreen.withValues(alpha:.08),borderRadius:BorderRadius.circular(12)),child:Icon(icon,color:cGreen,size:20)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w900,color:cGreen)),Text(subtitle,style:const TextStyle(fontSize:11,color:Colors.black54))]))]),
    const SizedBox(height:15),...children
  ]));
  Widget gap()=>const SizedBox(height:12);
  @override Widget build(BuildContext c){
    final user=db.auth.currentUser;
    final isVerified=verificationStatus=='verified';
    return VyPage(title:'ویرایش اطلاعات حساب',child:loading?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.fromLTRB(15,14,15,28),children:[
      if(profileError!=null)Container(padding:const EdgeInsets.all(13),margin:const EdgeInsets.only(bottom:12),decoration:BoxDecoration(color:Colors.red.withValues(alpha:.07),borderRadius:BorderRadius.circular(14)),child:Text(profileError!,style:const TextStyle(color:Colors.red))),
      Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF173B2B),Color(0xFF39704B)],begin:Alignment.topRight,end:Alignment.bottomLeft),borderRadius:BorderRadius.circular(23)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[
          Stack(children:[CircleAvatar(radius:38,backgroundColor:Colors.white,backgroundImage:avatarUrl.isNotEmpty?NetworkImage(avatarUrl):null,child:avatarUrl.isEmpty?const Icon(Icons.person_rounded,size:38,color:cGreen):null),Positioned(bottom:0,right:0,child:Material(color:cLime,borderRadius:BorderRadius.circular(20),child:InkWell(onTap:pickAvatar,borderRadius:BorderRadius.circular(20),child:const Padding(padding:EdgeInsets.all(7),child:Icon(Icons.camera_alt_rounded,size:17,color:cGreen))))) ]),
          const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Text('پروفایل کاربری من',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:18)),
            const SizedBox(height:5),Text(name.text.trim().isEmpty?'اطلاعاتت را تکمیل کن':name.text,style:const TextStyle(color:Colors.white70,fontSize:12)),
            const SizedBox(height:8),Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:5),decoration:BoxDecoration(color:Colors.white.withValues(alpha:.13),borderRadius:BorderRadius.circular(20)),child:Row(mainAxisSize:MainAxisSize.min,children:[Icon(isVerified?Icons.verified_rounded:Icons.shield_outlined,color:cLime,size:15),const SizedBox(width:5),Text(isVerified?'حساب تأییدشده':verificationStatus=='rejected'?'نیازمند اصلاح':verificationStatus=='pending'?'در انتظار تأیید':'حساب تأییدنشده',style:const TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.w800))]))
          ])),
          if(avatarUrl.isNotEmpty)IconButton(onPressed:removeAvatar,tooltip:'حذف تصویر',icon:const Icon(Icons.delete_outline,color:Colors.white70))
        ]),
        const SizedBox(height:18),Row(children:[const Expanded(child:Text('میزان تکمیل پروفایل',style:TextStyle(color:Colors.white70,fontSize:11))),Text('${_vyFa(completion.toString())}٪',style:const TextStyle(color:cLime,fontWeight:FontWeight.w900))]),
        const SizedBox(height:8),ClipRRect(borderRadius:BorderRadius.circular(10),child:LinearProgressIndicator(value:completion/100,minHeight:7,backgroundColor:Colors.white24,color:cLime)),
      ])),
      const SizedBox(height:15),
      section('اطلاعات فردی','مشخصات اصلی و راه ارتباطی حساب',Icons.person_outline,[
        TextField(controller:name,onChanged:(_)=>setState((){}),textCapitalization:TextCapitalization.words,decoration:const InputDecoration(labelText:'نام و نام خانوادگی',prefixIcon:Icon(Icons.person_outline))),
        gap(),TextField(controller:phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'شماره تماس',prefixIcon:Icon(Icons.phone_outlined),helperText:'شماره برای ارتباط درباره آگهی‌ها استفاده می‌شود.')),
        gap(),InputDecorator(decoration:const InputDecoration(labelText:'ایمیل حساب',prefixIcon:Icon(Icons.email_outlined)),child:Text(user?.email??'ایمیل ثبت نشده',style:const TextStyle(fontSize:13))),
        gap(),DropdownButtonFormField<String>(value:accountType,decoration:const InputDecoration(labelText:'نوع حساب کاربری',prefixIcon:Icon(Icons.badge_outlined)),items:const[DropdownMenuItem(value:'individual',child:Text('کاربر عادی، خریدار یا مستأجر')),DropdownMenuItem(value:'agent',child:Text('مشاور املاک')),DropdownMenuItem(value:'agency',child:Text('آژانس املاک'))],onChanged:isVerified?null:(v)=>setState(()=>accountType=v??'individual'),disabledHint:Text(accountType=='agency'?'آژانس املاک تأییدشده':'مشاور املاک تأییدشده')),
        if(isVerified)const Padding(padding:EdgeInsets.only(top:7),child:Text('نوع حساب تأییدشده فقط از طریق بررسی مدیران قابل تغییر است.',style:TextStyle(color:cGreen,fontSize:10)))
      ]),
      section('اطلاعات حرفه‌ای','برای مشاوران و آژانس‌های املاک',Icons.business_outlined,[
        TextField(controller:agency,decoration:InputDecoration(labelText:'نام آژانس یا دفتر املاک',prefixIcon:const Icon(Icons.apartment_outlined),helperText:accountType=='agency'?'برای حساب آژانس الزامی است':'در صورت همکاری با آژانس وارد کن.')),
        gap(),TextField(controller:license,decoration:const InputDecoration(labelText:'شماره پروانه کسب / مجوز',prefixIcon:Icon(Icons.verified_user_outlined))),
        gap(),TextField(controller:website,keyboardType:TextInputType.url,decoration:const InputDecoration(labelText:'وب‌سایت یا نشانی صفحه کاری',prefixIcon:Icon(Icons.language_outlined)))
      ]),
      section('محدوده فعالیت','استان، شهرستان و شهر محل فعالیت را با جست‌وجو انتخاب کن',Icons.location_on_outlined,[
        _VyGeoPickerTile(title:'استان',value:labelFor(provinces,provinceId),hint:'انتخاب استان',icon:Icons.map_outlined,onTap:()async{final v=await pickGeoItem('استان',provinces,provinceId);if(v!=null)await chooseProvince(v);}),
        gap(),_VyGeoPickerTile(title:'شهرستان',value:labelFor(counties,countyId),hint:provinceId==null?'ابتدا استان را انتخاب کن':'انتخاب شهرستان',icon:Icons.location_city_outlined,enabled:provinceId!=null,onTap:()async{final v=await pickGeoItem('شهرستان',counties,countyId);if(v!=null)await chooseCounty(v);}),
        gap(),_VyGeoPickerTile(title:'شهر',value:labelFor(cities,cityId),hint:countyId==null?'ابتدا شهرستان را انتخاب کن':'انتخاب شهر',icon:Icons.place_outlined,enabled:countyId!=null,onTap:()async{final v=await pickGeoItem('شهر',cities,cityId);if(v!=null)setState(()=>cityId=v);})
      ]),
      section('معرفی و نمایش عمومی','اطلاعاتی که در صفحه حرفه‌ای تو نمایش داده می‌شود',Icons.public_outlined,[
        TextField(controller:bio,onChanged:(_)=>setState((){}),maxLines:4,maxLength:700,decoration:const InputDecoration(labelText:'معرفی کوتاه',alignLabelWithHint:true,hintText:'زمینه فعالیت، سابقه کاری، تخصص و محدوده خدماتت را معرفی کن.')),
        SwitchListTile(contentPadding:EdgeInsets.zero,value:publicProfile,onChanged:(v)=>setState(()=>publicProfile=v),title:const Text('فعال‌سازی صفحه عمومی'),subtitle:const Text('نام، معرفی، وب‌سایت و آگهی‌های منتشرشده نمایش داده می‌شوند. شماره تماس و شماره پروانه عمومی نمی‌شوند.'),activeColor:cGreen)
      ]),
      FilledButton.icon(onPressed:saving?null:save,icon:saving?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white)):const Icon(Icons.save_outlined),label:Text(saving?'در حال ذخیره...':'ذخیره تغییرات پروفایل'),style:FilledButton.styleFrom(minimumSize:const Size.fromHeight(54),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(15)))),
      const SizedBox(height:8),TextButton(onPressed:()=>Navigator.pop(c),child:const Text('بازگشت بدون ذخیره'))
    ]));
  }
}

class VerificationRequestScreen extends StatefulWidget{const VerificationRequestScreen({super.key});@override State<VerificationRequestScreen> createState()=>_VerificationRequestScreenState();}
class _VerificationRequestScreenState extends State<VerificationRequestScreen>{
  final fullName=TextEditingController(),agency=TextEditingController(),license=TextEditingController(),phone=TextEditingController(),description=TextEditingController();
  String type='agent';bool loading=true,saving=false;Map<String,dynamic>? request;
  @override void initState(){super.initState();load();}
  Future<void> load()async{
    try{
      final uid=db.auth.currentUser!.id;
      final rows=await db.from('vahedyab_verification_requests').select('*').eq('user_id',uid).order('created_at',ascending:false).limit(1);
      if(rows.isNotEmpty)request=Map<String,dynamic>.from(rows.first);
      final p=await db.from('vahedyab_profiles').select('*').eq('user_id',uid).maybeSingle();
      fullName.text=(p?['display_name']??'').toString();phone.text=(p?['phone']??'').toString();
      agency.text=(p?['agency_name']??'').toString();license.text=(p?['license_number']??'').toString();
      type=p?['account_type']=='agency'?'agency':'agent';
      if(request?['status']=='rejected'){
        type=(request?['account_type']??type).toString();
        fullName.text=(request?['full_name']??fullName.text).toString();
        phone.text=(request?['contact_phone']??phone.text).toString();
        agency.text=(request?['agency_name']??agency.text).toString();
        license.text=(request?['license_number']??license.text).toString();
        description.text=(request?['description']??'').toString();
      }
    }catch(e){if(mounted)vyToast(context,vyFriendlyError(e,action:'دریافت وضعیت تأیید حساب'));}
    if(mounted)setState(()=>loading=false);
  }
  @override void dispose(){for(final x in [fullName,agency,license,phone,description]){x.dispose();}super.dispose();}
  String statusLabel(String s)=>{'pending':'در انتظار بررسی','reviewing':'در حال بررسی مدیر','approved':'تأیید شده','rejected':'رد شده، نیازمند اصلاح'}[s]??s;
  bool get canSubmit=>request==null||request!['status']=='rejected';
  Future<void> submit()async{
    final cleanPhone=phone.text.replaceAll(RegExp(r'[^0-9۰-۹٠-٩]'),'').replaceAllMapped(RegExp(r'[۰-۹]'),(m)=>'۰۱۲۳۴۵۶۷۸۹'.indexOf(m[0]!).toString()).replaceAllMapped(RegExp(r'[٠-٩]'),(m)=>'٠١٢٣٤٥٦٧٨٩'.indexOf(m[0]!).toString());
    if(fullName.text.trim().length<3||cleanPhone.length<10||(type=='agency'&&agency.text.trim().isEmpty)){
      vyToast(context,'نام، شماره تماس معتبر و اطلاعات الزامی نوع درخواست را کامل کن.');return;
    }
    if(type=='agency'&&license.text.trim().isEmpty){vyToast(context,'برای درخواست تأیید آژانس، شماره پروانه یا مجوز را وارد کن.');return;}
    setState(()=>saving=true);
    try{
      final uid=db.auth.currentUser!.id;
      await db.from('vahedyab_profiles').update({'account_type':type,'agency_name':agency.text.trim().isEmpty?null:agency.text.trim(),'license_number':license.text.trim().isEmpty?null:license.text.trim(),'verification_status':'pending','updated_at':DateTime.now().toIso8601String()}).eq('user_id',uid);
      final row=await db.from('vahedyab_verification_requests').insert({
        'user_id':uid,'account_type':type,'full_name':fullName.text.trim(),
        'agency_name':agency.text.trim().isEmpty?null:agency.text.trim(),
        'license_number':license.text.trim().isEmpty?null:license.text.trim(),
        'contact_phone':cleanPhone,'description':description.text.trim().isEmpty?null:description.text.trim(),'status':'pending'
      }).select().single();
      if(mounted){setState(()=>request=Map<String,dynamic>.from(row));vyToast(context,'درخواست برای بررسی مدیران ارسال شد.');}
    }catch(e){if(mounted)vyToast(context,vyFriendlyError(e,action:'ارسال درخواست تأیید'));}
    if(mounted)setState(()=>saving=false);
  }
  Widget field(TextEditingController controller,String label,IconData icon,{TextInputType? keyboardType,int maxLines=1,String? hint})=>TextField(controller:controller,keyboardType:keyboardType,maxLines:maxLines,decoration:InputDecoration(labelText:label,hintText:hint,prefixIcon:Icon(icon),alignLabelWithHint:maxLines>1));
  @override Widget build(BuildContext c)=>VyPage(title:'درخواست تأیید حساب',child:loading?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(16),children:[
    Container(padding:const EdgeInsets.all(19),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF173B2B),Color(0xFF39704B)],begin:Alignment.topRight,end:Alignment.bottomLeft),borderRadius:BorderRadius.circular(23)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Icon(Icons.verified_user_rounded,color:cLime,size:32),const SizedBox(height:11),
      const Text('دریافت نشان تأیید واحد‌یاب',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:19)),
      const SizedBox(height:7),const Text('مشخصات حرفه‌ای خود یا آژانس را ثبت کن. درخواست به پنل مدیریت ارسال می‌شود و پس از بررسی، نتیجه در همین صفحه و اعلان‌های حساب نمایش داده خواهد شد.',style:TextStyle(color:Colors.white70,height:1.9,fontSize:12))
    ])),
    const SizedBox(height:14),
    if(request!=null)Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(19),border:Border.all(color:cLine)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[const Icon(Icons.fact_check_outlined,color:cGreen),const SizedBox(width:8),const Expanded(child:Text('آخرین درخواست ثبت‌شده',style:TextStyle(fontWeight:FontWeight.w900))),Chip(label:Text(statusLabel((request!['status']??'').toString())))]),
      const SizedBox(height:9),Text('نوع درخواست: ${request!['account_type']=='agency'?'آژانس املاک':'مشاور املاک'}'),
      Text('نام متقاضی: ${request!['full_name']??'—'}'),
      if((request!['agency_name']??'').toString().isNotEmpty)Text('نام آژانس: ${request!['agency_name']}'),
      if((request!['license_number']??'').toString().isNotEmpty)Text('شماره پروانه: ${request!['license_number']}'),
      if((request!['contact_phone']??'').toString().isNotEmpty)Text('شماره تماس: ${request!['contact_phone']}'),
      if((request!['description']??'').toString().isNotEmpty)Padding(padding:const EdgeInsets.only(top:6),child:Text('توضیحات ثبت‌شده: ${request!['description']}',style:const TextStyle(height:1.8))),
      if((request!['admin_note']??'').toString().trim().isNotEmpty)Container(margin:const EdgeInsets.only(top:12),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:const Color(0xFFFFF5E7),borderRadius:BorderRadius.circular(12),border:Border.all(color:const Color(0xFFF1D8A9))),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.info_outline,color:Color(0xFF9A6417)),const SizedBox(width:8),Expanded(child:Text('توضیح مدیر: ${request!['admin_note']}',style:const TextStyle(height:1.8,color:Color(0xFF79551D))))])),
      if(request!['status']=='approved')const Padding(padding:EdgeInsets.only(top:12),child:Text('حساب حرفه‌ای شما تأیید شده است.',style:TextStyle(color:cGreen,fontWeight:FontWeight.w800))),
      if(request!['status']=='pending'||request!['status']=='reviewing')const Padding(padding:EdgeInsets.only(top:10),child:Text('درخواست شما در صف بررسی مدیران قرار دارد. تا مشخص‌شدن نتیجه، نیازی به ثبت درخواست دیگری نیست.',style:TextStyle(color:cGreen,fontSize:11,height:1.7))),
      if(request!['status']=='rejected')const Padding(padding:EdgeInsets.only(top:10),child:Text('درخواست قبلی رد شده است. توضیح مدیر را بخوان، اطلاعات را اصلاح کن و درخواست تازه‌ای بفرست.',style:TextStyle(color:Color(0xFF9A6417),fontSize:11,height:1.7,fontWeight:FontWeight.w700)))
    ])),
    if(canSubmit)...[
      const SizedBox(height:14),
      Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(19),border:Border.all(color:cLine)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(request?['status']=='rejected'?'اصلاح اطلاعات و ارسال مجدد':'مشخصات درخواست',style:const TextStyle(fontWeight:FontWeight.w900,fontSize:16,color:cGreen)),
        const SizedBox(height:5),const Text('اطلاعات باید با مدارک و مجوزهای معتبر مطابقت داشته باشند.',style:TextStyle(color:Colors.black54,fontSize:11,height:1.7)),
        const SizedBox(height:14),
        DropdownButtonFormField<String>(value:type,decoration:const InputDecoration(labelText:'نوع درخواست',prefixIcon:Icon(Icons.badge_outlined)),items:const[DropdownMenuItem(value:'agent',child:Text('تأیید مشاور املاک')),DropdownMenuItem(value:'agency',child:Text('تأیید آژانس املاک'))],onChanged:(v)=>setState(()=>type=v??'agent')),
        const SizedBox(height:12),field(fullName,'نام و نام خانوادگی مسئول درخواست',Icons.person_outline),
        if(type=='agency')...[
          const SizedBox(height:12),field(agency,'نام آژانس املاک',Icons.business_outlined),
        ],
        const SizedBox(height:12),field(license,'شماره پروانه کسب / مجوز',Icons.badge_outlined,hint:'شماره درج‌شده روی مجوز معتبر'),
        const SizedBox(height:12),field(phone,'شماره تماس جهت بررسی',Icons.phone_outlined,keyboardType:TextInputType.phone),
        const SizedBox(height:12),field(description,'توضیحات تکمیلی',Icons.notes_outlined,maxLines:4,hint:'نشانی دفتر، محدوده فعالیت، سوابق یا توضیحات لازم را بنویس.'),
        const SizedBox(height:16),SizedBox(width:double.infinity,height:52,child:FilledButton.icon(onPressed:saving?null:submit,icon:saving?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white)):const Icon(Icons.send_rounded),label:Text(saving?'در حال ارسال...':request?['status']=='rejected'?'ارسال مجدد برای بررسی':'ارسال درخواست برای مدیران'),style:FilledButton.styleFrom(backgroundColor:cGreen,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14)))))
      ]))
    ],
    const SizedBox(height:18),const Text('فرآیند بررسی',style:TextStyle(fontWeight:FontWeight.w900,fontSize:14,color:cGreen)),
    const SizedBox(height:9),for(final step in [('۱','ثبت اطلاعات حرفه‌ای'),('۲','بررسی توسط مدیران واحد‌یاب'),('۳','اعلام نتیجه و فعال‌شدن نشان تأیید')])Padding(padding:const EdgeInsets.only(bottom:8),child:Row(children:[CircleAvatar(radius:14,backgroundColor:cLime.withValues(alpha:.25),child:Text(step.$1,style:const TextStyle(color:cGreen,fontWeight:FontWeight.w900,fontSize:11))),const SizedBox(width:9),Expanded(child:Text(step.$2,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w700)))]))
  ]));
}

class AdminDashboardScreen extends StatefulWidget{const AdminDashboardScreen({super.key});@override State<AdminDashboardScreen> createState()=>_AdminDashboardScreenState();}
class _AdminDashboardScreenState extends State<AdminDashboardScreen>{
  bool loading=true;String tab='listings';List<Map<String,dynamic>> listings=[],reports=[],users=[],verifications=[];
  @override void initState(){super.initState();load();}
  Future<void> load()async{try{final r=await Future.wait([db.from('vahedyab_listings').select('id,title,status,city,created_at,view_count,is_featured').order('created_at',ascending:false).limit(250),db.from('vahedyab_reports').select('id,reason,details,status,created_at').order('created_at',ascending:false).limit(150),db.from('vahedyab_profiles').select('user_id,display_name,phone,account_type,verification_status').order('created_at',ascending:false).limit(250),db.from('vahedyab_verification_requests').select('*').order('created_at',ascending:false).limit(150)]);listings=List<Map<String,dynamic>>.from(r[0]);reports=List<Map<String,dynamic>>.from(r[1]);users=List<Map<String,dynamic>>.from(r[2]);verifications=List<Map<String,dynamic>>.from(r[3]);}catch(e){if(mounted)vyToast(context,vyFriendlyError(e,action:'دریافت اطلاعات پنل مدیریت'));}if(mounted)setState(()=>loading=false);}
  Future<void> reviewVerification(Map<String,dynamic>x,String status)async{
    final noteController=TextEditingController(text:(x['admin_note']??'').toString());
    if(status=='rejected'){
      final accepted=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('دلیل رد درخواست'),content:TextField(controller:noteController,maxLines:4,decoration:const InputDecoration(hintText:'مدارک یا اطلاعات موردنیاز برای اصلاح را بنویس...')),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('ثبت دلیل و رد'))]));
      if(accepted!=true){noteController.dispose();return;}
      if(noteController.text.trim().length<5){noteController.dispose();vyToast(context,'برای رد درخواست، توضیح حداقل ۵ نویسه‌ای لازم است.');return;}
    }
    try{
      final uid=db.auth.currentUser!.id;
      await db.from('vahedyab_verification_requests').update({'status':status,'admin_note':noteController.text.trim().isEmpty?null:noteController.text.trim(),'reviewed_by':uid,'reviewed_at':status=='reviewing'?null:DateTime.now().toIso8601String(),'updated_at':DateTime.now().toIso8601String()}).eq('id',x['id']);
      if(status=='approved'){
        await db.from('vahedyab_profiles').update({'verification_status':'verified','verified_at':DateTime.now().toIso8601String(),'account_type':x['account_type'],'agency_name':x['agency_name'],'license_number':x['license_number']}).eq('user_id',x['user_id']);
      }else if(status=='rejected'){
        await db.from('vahedyab_profiles').update({'verification_status':'rejected','verified_at':null}).eq('user_id',x['user_id']);
      }
      await load();
      if(mounted)vyToast(context,status=='approved'?'حساب حرفه‌ای تأیید شد.':status=='rejected'?'درخواست با ذکر دلیل رد شد.':'درخواست وارد مرحله بررسی شد.');
    }catch(e){if(mounted)vyToast(context,vyFriendlyError(e,action:'بررسی درخواست تأیید'));}
    noteController.dispose();
  }
  Future<void> moderate(Map<String,dynamic>x,String status)async{try{await db.from('vahedyab_listings').update({'status':status,'reviewed_at':DateTime.now().toIso8601String(),'updated_at':DateTime.now().toIso8601String()}).eq('id',x['id']);await load();}catch(e){if(mounted)vyToast(context,vyFriendlyError(e,action:'به‌روزرسانی آگهی'));}}
  @override Widget build(BuildContext c)=>VyPage(title:'مرکز کنترل واحد‌یاب',actions:[IconButton(onPressed:(){setState(()=>loading=true);load();},icon:const Icon(Icons.refresh))],child:loading?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(15),children:[
    const Text('مدیریت و نظارت سامانه',style:TextStyle(fontSize:21,fontWeight:FontWeight.w900)),
    Wrap(spacing:8,children:[Chip(label:Text('آگهی‌ها: '+listings.length.toString())),Chip(label:Text('کاربران: '+users.length.toString())),Chip(label:Text('گزارش‌ها: '+reports.length.toString()))]),
    Wrap(spacing:6,children:[for(final e in {'listings':'آگهی‌ها','reports':'گزارش‌ها','users':'کاربران','verification':'درخواست‌های تأیید'}.entries)ChoiceChip(label:Text(e.value),selected:tab==e.key,onSelected:(_)=>setState(()=>tab=e.key))]),
    if(tab=='listings')...listings.map((x)=>Card(child:ListTile(title:Text(x['title']??''),subtitle:Text((x['city']??'').toString()+' · '+(x['status']??'').toString()),trailing:PopupMenuButton<String>(onSelected:(v)=>moderate(x,v),itemBuilder:(_)=>const[PopupMenuItem(value:'published',child:Text('انتشار')),PopupMenuItem(value:'paused',child:Text('توقف انتشار')),PopupMenuItem(value:'rejected',child:Text('رد آگهی'))])))),
    if(tab=='reports')...reports.map((x)=>ListTile(title:Text(x['reason']??'گزارش'),subtitle:Text(x['details']??''))),
    if(tab=='users')...users.map((x)=>ListTile(title:Text(x['display_name']??'کاربر'),subtitle:Text((x['phone']??'').toString()+' · '+(x['account_type']??'').toString()))),
    if(tab=='verification')...verifications.map((x)=>Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Expanded(child:Text((x['full_name']??'').toString(),style:const TextStyle(fontWeight:FontWeight.w900))),Chip(label:Text({'pending':'در انتظار بررسی','reviewing':'در حال بررسی','approved':'تأییدشده','rejected':'ردشده'}[(x['status']??'').toString()]??(x['status']??'').toString()))]),
      Text((x['account_type']=='agency'?'آژانس املاک':'مشاور املاک')+' · '+(x['agency_name']??'بدون نام آژانس').toString()),
      Text('تماس: '+(x['contact_phone']??'—').toString()+' · پروانه: '+(x['license_number']??'ثبت نشده').toString()),
      if((x['description']??'').toString().trim().isNotEmpty)Text('توضیحات: '+x['description'].toString()),
      if((x['admin_note']??'').toString().trim().isNotEmpty)Text('یادداشت مدیر: '+x['admin_note'].toString(),style:const TextStyle(color:Colors.deepOrange)),
      Wrap(spacing:8,children:[
        if(x['status']=='pending')OutlinedButton(onPressed:()=>reviewVerification(x,'reviewing'),child:const Text('شروع بررسی')),
        if(x['status']!='approved')FilledButton(onPressed:()=>reviewVerification(x,'approved'),child:const Text('تأیید حساب')),
        if(x['status']!='rejected')TextButton(onPressed:()=>reviewVerification(x,'rejected'),child:const Text('رد با ذکر دلیل')),
      ])
    ])))),

  ]));
}

class VyNotificationBell extends StatelessWidget {
  const VyNotificationBell({super.key});
  @override
  Widget build(BuildContext context) {
    final user=db.auth.currentUser;
    if(user==null) return IconButton(onPressed:()=>vyLogin(context),icon:const Icon(Icons.notifications_none,color:cGreen));
    return StreamBuilder<List<Map<String,dynamic>>>(
      stream:db.from('account_notifications').stream(primaryKey:['id']).eq('user_id',user.id),
      builder:(context,snapshot){
        final rows=(snapshot.data??[]).where((x)=>!((x['source']?.toString()??'').startsWith('baladi_'))).toList();
        final unread=rows.where((x)=>x['read_at']==null).length;
        return IconButton(
          tooltip:'اعلان‌ها',
          onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const NotificationsScreen())),
          icon:Stack(clipBehavior:Clip.none,children:[
            const Icon(Icons.notifications_none_rounded,color:cGreen,size:27),
            if(unread>0) Positioned(right:-7,top:-5,child:Container(
              constraints:const BoxConstraints(minWidth:17,minHeight:17),
              padding:const EdgeInsets.symmetric(horizontal:4,vertical:1),
              decoration:BoxDecoration(color:const Color(0xFFE34D59),borderRadius:BorderRadius.circular(20),border:Border.all(color:cBg,width:1.5)),
              child:Text(unread>99?'۹۹+':_vyFa(unread.toString()),style:const TextStyle(color:Colors.white,fontSize:9,fontWeight:FontWeight.w900),textAlign:TextAlign.center),
            )),
          ]),
        );
      },
    );
  }
}

String _vyFa(String value)=>value.replaceAllMapped(RegExp(r'[0-9]'),(m)=>'۰۱۲۳۴۵۶۷۸۹'[int.parse(m[0]!)]);
String _vyNotificationDate(dynamic value){
  final date=DateTime.tryParse(value?.toString()??'')?.toLocal();
  if(date==null)return '';
  final diff=DateTime.now().difference(date);
  if(diff.inSeconds<60)return 'همین الان';
  if(diff.inMinutes<60)return '${_vyFa(diff.inMinutes.toString())} دقیقه پیش';
  if(diff.inHours<24)return '${_vyFa(diff.inHours.toString())} ساعت پیش';
  final j=Jalali.fromDateTime(date);
  final day='${_vyFa(j.year.toString())}/${_vyFa(j.month.toString().padLeft(2,'0'))}/${_vyFa(j.day.toString().padLeft(2,'0'))}';
  return '$day، ${_vyFa(date.hour.toString().padLeft(2,'0'))}:${_vyFa(date.minute.toString().padLeft(2,'0'))}';
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override State<NotificationsScreen> createState()=>_NotificationsScreenState();
}
class _NotificationsScreenState extends State<NotificationsScreen>{
  String filter='همه';
  bool markingAll=false;
  String category(Map<String,dynamic> row){
    final source=row['source']?.toString()??'';
    if(source.contains('listing')||source.startsWith('vahedyab'))return 'آگهی‌ها';
    if(source=='security')return 'امنیت';
    if(source.contains('message')||source.contains('support'))return 'پیام‌ها';
    return 'حساب';
  }
  IconData iconFor(Map<String,dynamic> row){
    if(row['source']=='account_verification')return Icons.verified_user_outlined;
    switch(category(row)){
      case 'آگهی‌ها':return Icons.home_work_outlined;
      case 'امنیت':return Icons.shield_outlined;
      case 'پیام‌ها':return Icons.mark_chat_unread_outlined;
      default:return Icons.notifications_active_outlined;
    }
  }
  Color colorFor(Map<String,dynamic> row){
    if(row['source']=='account_verification')return const Color(0xFF2F8054);
    switch(category(row)){
      case 'آگهی‌ها':return const Color(0xFF477B59);
      case 'امنیت':return const Color(0xFFB87924);
      case 'پیام‌ها':return const Color(0xFF5476B8);
      default:return cGreen;
    }
  }
  Future<void> markRead(Map<String,dynamic> row)async{
    if(row['read_at']!=null)return;
    try{await db.from('account_notifications').update({'read_at':DateTime.now().toUtc().toIso8601String()}).eq('id',row['id']).eq('user_id',db.auth.currentUser!.id);}
    catch(e){if(mounted)vyToast(context,vyFriendlyError(e,action:'علامت‌گذاری اعلان'));}
  }
  Future<void> markAllRead()async{
    final user=db.auth.currentUser;if(user==null||markingAll)return;
    setState(()=>markingAll=true);
    try{
      await db.from('account_notifications').update({'read_at':DateTime.now().toUtc().toIso8601String()}).eq('user_id',user.id).not('source','like','baladi_%').isFilter('read_at',null);
      if(mounted)vyToast(context,'همه اعلان‌ها خوانده شدند.');
    }catch(e){if(mounted)vyToast(context,vyFriendlyError(e,action:'خواندن همه اعلان‌ها'));}
    finally{if(mounted)setState(()=>markingAll=false);}
  }
  Future<void> openNotification(Map<String,dynamic> row)async{
    await markRead(row);
    if(!mounted)return;
    final source=row['source']?.toString()??'';
    final id=row['source_id']?.toString()??'';
    if((source.contains('listing')||source.startsWith('vahedyab'))&&RegExp(r'^[0-9a-fA-F-]{36}
    final user=db.auth.currentUser;
    if(user==null)return VyPage(title:'اعلان‌ها',child:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
      const Icon(Icons.notifications_off_outlined,size:54,color:cGreen),
      const SizedBox(height:12),const Text('برای مشاهده اعلان‌های خود وارد حساب شو.'),
      const SizedBox(height:12),FilledButton(onPressed:()=>vyLogin(context),child:const Text('ورود به حساب')),
    ])));
    final stream=db.from('account_notifications').stream(primaryKey:['id']).eq('user_id',user.id).order('created_at',ascending:false);
    return VyPage(title:'مرکز اعلان‌ها',actions:[
      IconButton(tooltip:'خواندن همه',onPressed:markingAll?null:markAllRead,icon:markingAll?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.done_all_rounded,color:cGreen)),
    ],child:StreamBuilder<List<Map<String,dynamic>>>(
      stream:stream,
      builder:(context,snapshot){
        if(snapshot.hasError)return Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
          const Icon(Icons.cloud_off_outlined,size:42,color:cGreen),const SizedBox(height:10),
          Text(vyFriendlyError(snapshot.error!,action:'دریافت اعلان‌ها'),textAlign:TextAlign.center),
          TextButton(onPressed:()=>setState((){}),child:const Text('تلاش دوباره')),
        ])));
        if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());
        final all=(snapshot.data??[]).where((x)=>!((x['source']?.toString()??'').startsWith('baladi_'))).toList();
        final unread=all.where((x)=>x['read_at']==null).length;
        final visible=all.where((x){
          if(filter=='خوانده‌نشده')return x['read_at']==null;
          if(filter=='آگهی‌ها'||filter=='امنیت'||filter=='پیام‌ها')return category(x)==filter;
          return true;
        }).toList();
        return Column(children:[
          Container(
            margin:const EdgeInsets.fromLTRB(16,10,16,12),padding:const EdgeInsets.all(16),
            decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF183D2D),Color(0xFF326448)],begin:Alignment.topRight,end:Alignment.bottomLeft),borderRadius:BorderRadius.circular(20)),
            child:Row(children:[
              Container(width:48,height:48,decoration:BoxDecoration(color:Colors.white.withValues(alpha:.13),borderRadius:BorderRadius.circular(15)),child:const Icon(Icons.notifications_active_outlined,color:Colors.white,size:26)),
              const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                const Text('همیشه در جریان باش',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:15)),
                const SizedBox(height:4),Text('${_vyFa(all.length.toString())} اعلان ثبت‌شده',style:TextStyle(color:Colors.white.withValues(alpha:.75),fontSize:11)),
              ])),
              Column(crossAxisAlignment:CrossAxisAlignment.end,children:[
                Text(_vyFa(unread.toString()),style:const TextStyle(color:Color(0xFFD7F5A2),fontWeight:FontWeight.w900,fontSize:24)),
                Text('خوانده‌نشده',style:TextStyle(color:Colors.white.withValues(alpha:.8),fontSize:10)),
              ]),
            ]),
          ),
          SizedBox(height:43,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:14),children:[
            for(final item in ['همه','خوانده‌نشده','آگهی‌ها','پیام‌ها','امنیت','حساب'])
              Padding(padding:const EdgeInsets.symmetric(horizontal:4),child:ChoiceChip(label:Text(item),selected:filter==item,onSelected:(_)=>setState(()=>filter=item),selectedColor:const Color(0xFFE6F2D7),labelStyle:TextStyle(color:filter==item?cGreen:Colors.black54,fontWeight:FontWeight.w700,fontSize:11),side:BorderSide(color:filter==item?cLime:cLine))),
          ])),
          const SizedBox(height:8),
          Expanded(child:visible.isEmpty?Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
            Icon(filter=='خوانده‌نشده'?Icons.mark_email_read_outlined:Icons.notifications_none_rounded,size:54,color:Colors.black26),
            const SizedBox(height:12),Text(filter=='خوانده‌نشده'?'اعلان خوانده‌نشده‌ای نداری.':'هنوز اعلانی در این بخش ثبت نشده.',style:const TextStyle(color:Colors.black54)),
          ])):RefreshIndicator(onRefresh:()async{setState((){});await Future<void>.delayed(const Duration(milliseconds:350));},child:ListView.separated(
            physics:const AlwaysScrollableScrollPhysics(),padding:const EdgeInsets.fromLTRB(14,4,14,24),
            itemCount:visible.length,separatorBuilder:(_,__)=>const SizedBox(height:9),
            itemBuilder:(context,index){
              final row=visible[index];final isUnread=row['read_at']==null;final color=colorFor(row);
              return Material(color:Colors.transparent,child:InkWell(borderRadius:BorderRadius.circular(17),onTap:()=>openNotification(row),child:Container(
                padding:const EdgeInsets.all(13),
                decoration:BoxDecoration(color:isUnread?const Color(0xFFF0F6E9):Colors.white,borderRadius:BorderRadius.circular(17),border:Border.all(color:isUnread?const Color(0xFFD8E8C9):cLine)),
                child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Container(width:43,height:43,decoration:BoxDecoration(color:color.withValues(alpha:.11),borderRadius:BorderRadius.circular(14)),child:Icon(iconFor(row),color:color,size:22)),
                  const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                    Row(children:[Expanded(child:Text(row['title']?.toString()??'اعلان واحد‌یاب',style:TextStyle(fontWeight:isUnread?FontWeight.w900:FontWeight.w700,fontSize:13,color:const Color(0xFF202820)))),if(isUnread)Container(width:8,height:8,decoration:const BoxDecoration(color:Color(0xFFE34D59),shape:BoxShape.circle))]),
                    const SizedBox(height:5),Text(row['body']?.toString()??'',style:const TextStyle(color:Colors.black54,fontSize:11,height:1.7)),
                    const SizedBox(height:8),Row(children:[
                      Text(category(row),style:TextStyle(color:color,fontSize:10,fontWeight:FontWeight.w700)),
                      const SizedBox(width:8),const Icon(Icons.circle,size:3,color:Colors.black26),const SizedBox(width:8),
                      Text(_vyNotificationDate(row['created_at']),style:const TextStyle(color:Colors.black38,fontSize:10)),
                    ]),
                  ])),
                  if(isUnread)const Padding(padding:EdgeInsets.only(top:3),child:Icon(Icons.circle_notifications_outlined,size:17,color:cGreen)),
                ]),
              )));
            },
          ))),
        ]);
      },
    ));
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => VyPage(
    title: 'راهنما و اطلاعات',
    child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF173B2B), Color(0xFF326449)], begin: Alignment.topRight, end: Alignment.bottomLeft),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const VyLogo(),
            const SizedBox(height: 12),
            const Text('همراه مطمئن تو در مسیر انتخاب ملک', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 7),
            Text('راهنمای استفاده، قوانین و راه‌های ارتباط با واحد‌یاب؛ همه در یک‌جا.', style: TextStyle(color: Colors.white.withValues(alpha:.78), height:1.8, fontSize:12)),
          ]),
        ),
        const SizedBox(height: 18),
        const VyPushSettingsTile(),
        const SizedBox(height: 12),
        const _GuideSectionLabel(title:'آشنایی با واحد‌یاب',subtitle:'با پلتفرم و مسیر استفاده از آن آشنا شو.'),
        _GuideTile(icon:Icons.apartment_rounded,title:'درباره ما',subtitle:'نگاه، هدف و امکانات واحد‌یاب',color:const Color(0xFF2F8054),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VyAboutPage()))),
        const SizedBox(height:9),
        const _GuideSectionLabel(title:'راهنما و قوانین',subtitle:'پاسخ پرسش‌ها و حقوق و مسئولیت کاربران.'),
        _GuideTile(icon:Icons.menu_book_rounded,title:'شرایط و قوانین',subtitle:'ضوابط حساب کاربری، آگهی‌ها و استفاده از خدمات',color:const Color(0xFF5779A6),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VyTermsPage()))),
        const SizedBox(height:9),
        _GuideTile(icon:Icons.quiz_rounded,title:'سؤالات متداول',subtitle:'پاسخ سریع به پرسش‌های پرتکرار کاربران',color:const Color(0xFF9A7838),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VyFaqPage()))),
        const SizedBox(height:9),
        const _GuideSectionLabel(title:'ارتباط و حریم خصوصی',subtitle:'برای پیگیری و حفظ امنیت اطلاعات.'),
        _GuideTile(icon:Icons.support_agent_rounded,title:'مرکز تماس و پشتیبانی',subtitle:'راه‌های پیگیری و ارسال درخواست پشتیبانی',color:const Color(0xFF397E87),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VySupportPage()))),
        const SizedBox(height:9),
        _GuideTile(icon:Icons.shield_moon_rounded,title:'حریم خصوصی',subtitle:'نحوه استفاده و حفاظت از اطلاعات کاربران',color:const Color(0xFF7864A0),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VyPrivacyPage()))),
        const SizedBox(height:18),
        Center(child:Text('واحد‌یاب · خانه‌ای برای هر تصمیم',style:TextStyle(color:Colors.black38,fontSize:10,fontWeight:FontWeight.w600))),
      ],
    ),
  );
}

class _GuideSectionLabel extends StatelessWidget {
  const _GuideSectionLabel({required this.title,required this.subtitle});
  final String title,subtitle;
  @override Widget build(BuildContext c)=>Padding(padding:const EdgeInsets.fromLTRB(3,10,3,11),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w900,color:cGreen)),
    const SizedBox(height:3),Text(subtitle,style:const TextStyle(fontSize:10,color:Colors.black45)),
  ]));
}
class _GuideTile extends StatelessWidget {
  const _GuideTile({required this.icon,required this.title,required this.subtitle,required this.color,required this.onTap});
  final IconData icon;final String title,subtitle;final Color color;final VoidCallback onTap;
  @override Widget build(BuildContext c)=>Material(color:Colors.white,borderRadius:BorderRadius.circular(18),child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(18),child:Container(
    padding:const EdgeInsets.symmetric(horizontal:14,vertical:14),
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),border:Border.all(color:cLine)),
    child:Row(children:[
      Container(width:46,height:46,decoration:BoxDecoration(color:color.withValues(alpha:.10),borderRadius:BorderRadius.circular(15)),child:Icon(icon,color:color,size:23)),
      const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:13,color:Color(0xFF202820))),
        const SizedBox(height:4),Text(subtitle,style:const TextStyle(fontSize:10,color:Colors.black54)),
      ])),const Icon(Icons.arrow_back_ios_new_rounded,size:14,color:Colors.black38),
    ]),
  )));
}
class _VyInfoPage extends StatelessWidget {
  const _VyInfoPage({required this.title,required this.kicker,required this.icon,required this.child});
  final String title,kicker;final IconData icon;final Widget child;
  @override Widget build(BuildContext c)=>VyPage(
    title:title,
    child:ListView(
      padding:const EdgeInsets.fromLTRB(16,12,16,30),
      children:[
        Container(
          padding:const EdgeInsets.all(20),
          decoration:BoxDecoration(
            gradient:const LinearGradient(colors:[Color(0xFF173B2B),Color(0xFF326449)],begin:Alignment.topRight,end:Alignment.bottomLeft),
            borderRadius:BorderRadius.circular(23),
          ),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Container(width:52,height:52,decoration:BoxDecoration(color:Colors.white.withValues(alpha:.13),borderRadius:BorderRadius.circular(16)),child:Icon(icon,color:cLime,size:27)),
            const SizedBox(height:14),
            Text(kicker,style:TextStyle(color:cLime,fontSize:10,fontWeight:FontWeight.w800)),
            const SizedBox(height:5),
            Text(title,style:const TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.w900)),
            const SizedBox(height:7),
            Text('اطلاعات رسمی و راهنمای استفاده از خدمات واحد‌یاب',style:TextStyle(color:Colors.white.withValues(alpha:.75),fontSize:11,height:1.8)),
          ]),
        ),
        const SizedBox(height:16),
        child,
      ],
    ),
  );
}
class _VyInfoCard extends StatelessWidget {
  const _VyInfoCard({required this.title,required this.body, this.icon=Icons.check_circle_outline_rounded});
  final String title,body;final IconData icon;
  @override Widget build(BuildContext c)=>Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(17),border:Border.all(color:cLine)),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Icon(icon,color:cGreen,size:20),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(title,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:13,color:cGreen)),
      const SizedBox(height:6),Text(body,style:const TextStyle(fontSize:11,height:1.9,color:Colors.black87)),
    ])),
  ]));
}
class VyAboutPage extends StatelessWidget {
  const VyAboutPage({super.key});
  @override Widget build(BuildContext c)=>_VyInfoPage(title:'درباره واحد‌یاب',kicker:'پیدا کردن ملک، با نگاه روشن‌تر',icon:Icons.apartment_rounded,child:Column(children:[
    const _VyInfoCard(title:'واحد‌یاب چیست؟',body:'واحد‌یاب بستری برای جست‌وجو و معرفی فرصت‌های ملکی در ایران است؛ فضایی برای دیدن گزینه‌ها، بررسی جزئیات و نزدیک‌تر شدن به تصمیمی آگاهانه.'),
    const _VyInfoCard(title:'شفافیت در اطلاعات',body:'جزئیات مهم ملک به شکلی منظم نمایش داده می‌شود تا بررسی و مقایسه گزینه‌ها ساده‌تر باشد.',icon:Icons.visibility_outlined),
    const _VyInfoCard(title:'جست‌وجوی هدفمند',body:'امکان محدودکردن نتایج بر اساس موقعیت، نوع ملک، شرایط معامله، بودجه و ویژگی‌های موردنیاز.',icon:Icons.travel_explore_rounded),
    const _VyInfoCard(title:'ارتباط مؤثر',body:'واحد‌یاب مسیر آشنایی متقاضیان، مالکان و فعالان حوزه املاک را ساده‌تر می‌کند.',icon:Icons.handshake_outlined),
    const _VyInfoCard(title:'توجه به اعتماد',body:'فرآیند بررسی و مدیریت آگهی‌ها برای ایجاد تجربه‌ای منظم‌تر طراحی شده است. نمایش آگهی به‌تنهایی تضمین مالکیت یا اصالت مدارک نیست.',icon:Icons.verified_user_outlined),
    const _VyInfoCard(title:'از جست‌وجو تا انتخاب',body:'نیازت را مشخص کن، گزینه‌ها را بررسی کن، با آگهی‌دهنده ارتباط بگیر و پیش از هر تصمیم مالی یا حقوقی، مدارک و شرایط را مستقلاً بررسی کن.',icon:Icons.route_rounded),
  ]));
}
class VyTermsPage extends StatelessWidget {
  const VyTermsPage({super.key});
  @override Widget build(BuildContext c)=>_VyInfoPage(title:'شرایط و قوانین',kicker:'شفافیت، اعتماد و مسئولیت‌پذیری',icon:Icons.gavel_rounded,child:Column(children:[
    const _VyInfoCard(title:'۱. پذیرش و دامنه قوانین',body:'ایجاد حساب، ثبت آگهی، ارسال درخواست تماس یا استفاده از امکانات واحد‌یاب به معنای پذیرش شرایط استفاده است. این ضوابط برای بازدیدکنندگان، کاربران عادی، آگهی‌دهندگان، مشاوران و آژانس‌ها لازم‌الرعایه است.'),
    const _VyInfoCard(title:'۲. حساب کاربری و اطلاعات',body:'اطلاعات هویتی و راه‌های ارتباطی باید صحیح و به‌روز باشند. هر کاربر مسئول حفظ محرمانگی رمز عبور و فعالیت‌های حساب خود است. ایجاد حساب جعلی یا استفاده از هویت دیگران مجاز نیست.'),
    const _VyInfoCard(title:'۳. ثبت و انتشار آگهی',body:'ثبت‌کننده باید مالک، نماینده قانونی مالک یا دارای اختیار معتبر برای معرفی ملک باشد. عنوان، قیمت، موقعیت، تصاویر و وضعیت معامله باید واقعی و به‌روز باشند. آگهی تکراری، گمراه‌کننده یا فاقد اختیار معرفی مجاز نیست.'),
    const _VyInfoCard(title:'۴. صحت اطلاعات و مسئولیت کاربران',body:'مسئولیت صحت اطلاعات آگهی، مدارک، قیمت و ادعاها بر عهده منتشرکننده است. کاربران باید پیش از تصمیم مالی یا حقوقی، اطلاعات ملک و هویت طرف مقابل را مستقلاً بررسی کنند. نمایش آگهی به معنای تأیید مالکیت یا اصالت اسناد نیست.'),
    const _VyInfoCard(title:'۵. ارتباط و مذاکره',body:'در تماس‌ها و مذاکرات، ادب، احترام و صداقت را رعایت کنید. ارسال پیام مزاحم، تهدید، توهین یا انتشار اطلاعات دیگران بدون رضایت آن‌ها ممنوع است.'),
    const _VyInfoCard(title:'۶. هزینه‌ها و پرداخت‌ها',body:'اگر خدمتی هزینه داشته باشد، مبلغ و شرایط آن باید پیش از پرداخت روشن باشد. پرداخت فقط از مسیرهای رسمی اعلام‌شده برای همان خدمت انجام شود. برای تضمین معامله یا آزادسازی ملک به حساب اشخاص ناشناس وجه واریز نکنید.'),
    const _VyInfoCard(title:'۷. حریم خصوصی و امنیت',body:'اطلاعات ورود و رمز عبور خود را محرمانه نگه دارید. اطلاعات شخصی دیگران را بدون مجوز جمع‌آوری یا منتشر نکنید. پردازش اطلاعات کاربران باید متناسب با ارائه خدمت و الزامات امنیتی باشد.'),
    const _VyInfoCard(title:'۸. رفتارهای غیرمجاز',body:'جعل هویت، ارائه اطلاعات خلاف واقع، دسترسی غیرمجاز، ارسال بدافزار و هرزنامه، نقض حقوق اشخاص و استفاده غیرقانونی از خدمات ممنوع است.'),
    const _VyInfoCard(title:'۹. حدود خدمات واحد‌یاب',body:'واحد‌یاب بستری برای معرفی و جست‌وجوی فرصت‌های ملکی و تسهیل ارتباط کاربران است. بازدید، مذاکره، بررسی اسناد، پرداخت و انعقاد قرارداد بر عهده طرفین معامله است.'),
    const _VyInfoCard(title:'۱۰. تغییر قوانین و ارتباط',body:'با توسعه خدمات یا تغییر الزامات فنی و قانونی، شرایط ممکن است بازبینی شود. نسخه به‌روز از طریق وب‌سایت واحد‌یاب در دسترس خواهد بود.'),
  ]));
}
class VyFaqPage extends StatefulWidget {const VyFaqPage({super.key});@override State<VyFaqPage> createState()=>_VyFaqPageState();}
class _VyFaqPageState extends State<VyFaqPage>{
  String query='';String category='همه';
  static const items=[
    ('شروع','واحد‌یاب چیست؟','واحد‌یاب بستری برای جست‌وجو و معرفی فرصت‌های ملکی در ایران است. کاربران می‌توانند آگهی‌های خرید، فروش، رهن و اجاره را بررسی و با آگهی‌دهنده ارتباط برقرار کنند.'),
    ('شروع','برای دیدن آگهی‌ها باید حساب بسازم؟','برای مشاهده و جست‌وجوی عمومی معمولاً نیازی به ورود نیست؛ اما ثبت آگهی، علاقه‌مندی‌ها و ارسال درخواست تماس به حساب کاربری نیاز دارند.'),
    ('جست‌وجو','چطور ملک موردنظرم را پیدا کنم؟','در صفحه جست‌وجو، استان، شهر، نوع معامله، نوع ملک، بازه قیمت و متراژ را متناسب با نیازت تنظیم کن.'),
    ('جست‌وجو','چرا جست‌وجو نتیجه‌ای نشان نمی‌دهد؟','ممکن است در محدوده انتخابی آگهی فعالی وجود نداشته باشد یا فیلترها بیش از حد محدودکننده باشند. محدوده و بازه قیمت را گسترش بده.'),
    ('آگهی','چه کسانی می‌توانند آگهی ثبت کنند؟','مالک، نماینده قانونی مالک یا شخصی که اختیار معتبر برای معرفی ملک دارد می‌تواند آگهی ثبت کند.'),
    ('آگهی','بعد از ارسال آگهی چه اتفاقی می‌افتد؟','آگهی ممکن است برای بررسی اطلاعات و رعایت ضوابط در صف بررسی قرار بگیرد. وضعیت آن را از حساب کاربری پیگیری کن.'),
    ('آگهی','چرا آگهی من در جست‌وجو دیده نمی‌شود؟','ممکن است هنوز بررسی یا منتشر نشده باشد، وضعیت آن تغییر کرده باشد یا با فیلترهای انتخابی مطابقت نداشته باشد.'),
    ('حساب','اگر رمز عبورم را فراموش کنم چه کنم؟','از گزینه بازیابی رمز در صفحه ورود استفاده کن و دستورالعمل ارسال‌شده به راه ارتباطی ثبت‌شده را دنبال کن.'),
    ('حساب','چطور اطلاعات پروفایلم را تغییر دهم؟','وارد حساب شو و بخش اطلاعات حساب یا پروفایل را بررسی کن. فقط اطلاعات صحیح و متعلق به خودت را ثبت کن.'),
    ('مشاوران','نشان تأیید مشاور به چه معناست؟','این نشان بیانگر بررسی مورد مشخص‌شده توسط سامانه است و جایگزین استعلام رسمی مجوز یا بررسی هویت در زمان معامله نیست.'),
    ('امنیت','آیا آگهی‌ها از نظر مالکیت کاملاً تأیید شده‌اند؟','خیر. نمایش آگهی به معنی تأیید مالکیت یا اصالت اسناد نیست. مدارک و هویت طرف مقابل را پیش از پرداخت یا توافق مستقلاً بررسی کن.'),
    ('امنیت','قبل از پرداخت بیعانه چه کنم؟','هویت و اختیار طرف مقابل، اسناد و وضعیت حقوقی ملک و شرایط قرارداد را بررسی کن. بدون قرارداد روشن وجهی واریز نکن.'),
  ];
  @override Widget build(BuildContext c){
    final filtered=items.where((x)=>(category=='همه'||x.$1==category)&&(query.isEmpty||x.$2.contains(query)||x.$3.contains(query))).toList();
    return _VyInfoPage(title:'سؤالات متداول',kicker:'پاسخ پرسش‌های پرتکرار',icon:Icons.quiz_rounded,child:Column(children:[
      TextField(onChanged:(v)=>setState(()=>query=v),decoration:InputDecoration(hintText:'جست‌وجو در پرسش‌ها...',prefixIcon:const Icon(Icons.search,color:cGreen),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:cLine)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:cLine)))),
      const SizedBox(height:11),
      SizedBox(
        height:40,
        child:ListView(
          scrollDirection:Axis.horizontal,
          children:[
            for(final x in ['همه','شروع','جست‌وجو','آگهی','حساب','مشاوران','امنیت'])
              Padding(
                padding:const EdgeInsetsDirectional.only(end:7),
                child:ChoiceChip(
                  label:Text(x),
                  selected:category==x,
                  onSelected:(_)=>setState(()=>category=x),
                  selectedColor:const Color(0xFFE7F1DA),
                  labelStyle:TextStyle(fontSize:10,color:category==x?cGreen:Colors.black54,fontWeight:FontWeight.w700),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height:12),
      for(final x in filtered)_VyFaqItem(question:x.$2,answer:x.$3),
      if(filtered.isEmpty)const Padding(padding:EdgeInsets.all(24),child:Text('پرسشی با این عبارت پیدا نشد.',style:TextStyle(color:Colors.black54))),
    ]));
  }
}
class _VyFaqItem extends StatefulWidget {const _VyFaqItem({required this.question,required this.answer});final String question,answer;@override State<_VyFaqItem> createState()=>_VyFaqItemState();}
class _VyFaqItemState extends State<_VyFaqItem>{
  bool expanded=false;
  @override Widget build(BuildContext c)=>Container(margin:const EdgeInsets.only(bottom:8),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(15),border:Border.all(color:cLine)),child:Theme(data:Theme.of(c).copyWith(dividerColor:Colors.transparent),child:ExpansionTile(
    onExpansionChanged:(v)=>setState(()=>expanded=v),tilePadding:const EdgeInsets.symmetric(horizontal:14,vertical:2),childrenPadding:const EdgeInsets.fromLTRB(14,0,14,15),
    title:Text(widget.question,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800,height:1.7,color:Color(0xFF26342A))),
    trailing:Icon(expanded?Icons.remove_circle_outline:Icons.add_circle_outline,color:cGreen,size:20),
    children:[Align(alignment:Alignment.centerRight,child:Text(widget.answer,style:const TextStyle(fontSize:11,height:1.9,color:Colors.black87)))],
  )));
}
class VySupportPage extends StatelessWidget {
  const VySupportPage({super.key});
  static const _supportUrl = 'https://alishams.ir/contact-center.html';
  Future<void> _openSupport(BuildContext context) async {
    final opened = await launchUrl(Uri.parse(_supportUrl), mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) vyToast(context, 'باز کردن مرکز پشتیبانی ممکن نشد. دوباره تلاش کن.');
  }
  @override Widget build(BuildContext c)=>_VyInfoPage(title:'مرکز تماس و پشتیبانی',kicker:'پشتیبانی رسمی واحد‌یاب',icon:Icons.support_agent_rounded,child:Column(children:[
    Container(width:double.infinity,padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:const Color(0xFFEFF5E9),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFDCE9D2))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Row(children:[Icon(Icons.forum_rounded,color:cGreen,size:23),SizedBox(width:9),Expanded(child:Text('ارتباط مستقیم با مرکز پشتیبانی',style:TextStyle(color:cGreen,fontWeight:FontWeight.w900,fontSize:14)))]),
      const SizedBox(height:8),
      const Text('برای ثبت درخواست، ادامه گفت‌وگو و پیگیری پاسخ‌ها، وارد مرکز پشتیبانی رسمی علی شمس شو. مکاتباتت را در همان صفحه دنبال کن.',style:TextStyle(fontSize:11,height:1.9,color:Colors.black87)),
      const SizedBox(height:14),
      SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>_openSupport(c),icon:const Icon(Icons.open_in_new_rounded,size:18),label:const Text('ورود به مرکز پشتیبانی'),style:FilledButton.styleFrom(backgroundColor:cGreen,foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(vertical:13),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(13))))),
    ])),
    const SizedBox(height:12),
    const _VyInfoCard(title:'پیش از ارسال درخواست',body:'موضوع درخواست را روشن انتخاب کن و شرح مشکل را مرحله‌به‌مرحله بنویس. اگر مشکل به آگهی مربوط است، شناسه یا عنوان آگهی را هم ذکر کن.',icon:Icons.lightbulb_outline_rounded),
    const _VyInfoCard(title:'پیگیری مکاتبه',body:'در مرکز پشتیبانی می‌توانی گفت‌وگوی ثبت‌شده را باز کنی و پاسخ‌ها را در همان مکاتبه دنبال کنی. اگر درخواست را بدون حساب ثبت کرده‌ای، اطلاعات پیگیری نمایش‌داده‌شده هنگام ثبت را نگه دار.',icon:Icons.history_rounded),
    const _VyInfoCard(title:'امنیت اطلاعات',body:'رمز عبور، کد یک‌بارمصرف، اطلاعات کامل کارت بانکی یا مدارک غیرمرتبط را در پیام پشتیبانی ارسال نکن. فقط اطلاعات لازم برای بررسی درخواست را ارائه بده.',icon:Icons.shield_outlined),
  ]));
}
class VyPrivacyPage extends StatelessWidget {
  const VyPrivacyPage({super.key});
  @override Widget build(BuildContext c)=>_VyInfoPage(title:'حریم خصوصی',kicker:'سیاست حفاظت از اطلاعات کاربران',icon:Icons.shield_moon_rounded,child:Column(children:[
    const _VyInfoCard(title:'۱. دامنه این سیاست',body:'این سیاست درباره اطلاعاتی است که هنگام بازدید و استفاده از وب‌سایت و برنامه واحد‌یاب، ایجاد حساب، جست‌وجو، ثبت آگهی، ذخیره ملک‌ها و استفاده از امکانات ارتباطی در اختیار سامانه قرار می‌گیرد.'),
    const _VyInfoCard(title:'۲. اطلاعات حساب و پروفایل',body:'اطلاعاتی که برای ایجاد و مدیریت حساب ارائه می‌کنی، مانند شناسه حساب، اطلاعات تماس و مشخصات پروفایل، برای شناسایی حساب، ورود، مدیریت دسترسی و ارائه خدمات حساب کاربری پردازش می‌شود. اطلاعات ورود و رمز عبور نباید در آگهی یا محتوای عمومی منتشر شوند.'),
    const _VyInfoCard(title:'۳. اطلاعات آگهی و فایل‌های بارگذاری‌شده',body:'عنوان و توضیحات آگهی، نوع معامله و ملک، شهر و محله، متراژ، تعداد اتاق، قیمت و شرایط مالی، وضعیت انتشار و تصاویر یا فایل‌هایی که بارگذاری می‌کنی، برای ثبت، بررسی، مدیریت و نمایش آگهی استفاده می‌شوند. مسئولیت مجازبودن انتشار محتوا و صحت اطلاعات ثبت‌شده بر عهده ارسال‌کننده است.'),
    const _VyInfoCard(title:'۴. علاقه‌مندی‌ها و درخواست‌های ارتباطی',body:'فهرست ملک‌های ذخیره‌شده و درخواست‌هایی که برای تماس، بازدید یا پیگیری آگهی ثبت می‌کنی، برای نمایش سوابق و تسهیل ارتباط مرتبط با همان آگهی نگهداری و پردازش می‌شوند. این اطلاعات فقط در محدوده لازم برای ارائه قابلیت مربوط استفاده می‌شوند.'),
    const _VyInfoCard(title:'۵. اعلان‌ها و اطلاعات دستگاه',body:'برای نمایش اعلان‌های درون‌برنامه‌ای، وضعیت خوانده‌شدن اعلان‌ها و رویدادهای مرتبط با حساب یا آگهی پردازش می‌شود. اگر اعلان گوشی را فعال کنی، شناسه فنی لازم برای ثبت دستگاه و ارسال اعلان نیز ممکن است از طریق زیرساخت اعلان دریافت یا پردازش شود. می‌توانی مجوز اعلان را از تنظیمات دستگاه غیرفعال کنی.'),
    const _VyInfoCard(title:'۶. اطلاعات فنی و امنیتی',body:'اطلاعات فنی موردنیاز برای عملکرد برنامه، درخواست‌های ثبت‌شده، زمان و نتیجه عملیات، و گزارش‌های خطا ممکن است برای عیب‌یابی، جلوگیری از دسترسی غیرمجاز، حفظ پایداری و ارتقای امنیت پردازش شوند. این اطلاعات نباید برای هدفی نامرتبط با ارائه و حفاظت از خدمات استفاده شوند.'),
    const _VyInfoCard(title:'۷. اطلاعاتی که عمومی می‌شوند',body:'اطلاعاتی از آگهی که برای معرفی ملک لازم است، مانند عنوان، توضیحات، موقعیت تقریبی اعلام‌شده، ویژگی‌ها، قیمت و تصاویر انتخاب‌شده، ممکن است برای بازدیدکنندگان نمایش داده شود. پیش از انتشار، متن و تصاویر را بررسی کن و اطلاعات حساس خود یا اشخاص دیگر را در محتوای عمومی قرار نده.'),
    const _VyInfoCard(title:'۸. زیرساخت‌ها و پردازش‌گران خدمات',body:'واحد‌یاب برای میزبانی داده‌ها، پایگاه داده و احراز هویت از زیرساخت Supabase و برای ارسال اعلان گوشی از زیرساخت Firebase استفاده می‌کند. اطلاعات فقط در حد نیاز فنی و عملیاتی این خدمات پردازش می‌شود. ارائه‌دهندگان زیرساخت ممکن است داده‌ها را مطابق شرایط و سیاست‌های خود و تنظیمات سرویس نگهداری یا پردازش کنند.'),
    const _VyInfoCard(title:'۹. دسترسی، اصلاح و درخواست حذف',body:'اطلاعات حساب و آگهی را تا حدی که امکانات سامانه اجازه می‌دهد از بخش‌های مربوط مدیریت و اصلاح کن. برای درخواست بررسی، اصلاح یا حذف اطلاعات شخصی، از مرکز پشتیبانی رسمی استفاده کن. ممکن است برای جلوگیری از افشای اطلاعات به شخص غیرمجاز، احراز هویت درخواست‌کننده لازم باشد. برخی سوابق ممکن است در صورت وجود الزام قانونی یا ضرورت رسیدگی به اختلاف، تا پایان آن ضرورت نگهداری شوند.'),
    const _VyInfoCard(title:'۱۰. حفاظت از اطلاعات',body:'برای کاهش خطر دسترسی غیرمجاز، از سازوکارهای احراز هویت، کنترل دسترسی و ارتباطات امن زیرساخت استفاده می‌شود. با این حال، هیچ روش انتقال یا نگهداری اطلاعات در اینترنت مصونیت مطلق ندارد. رمز عبور و کدهای ورود را محرمانه نگه دار و در صورت مشاهده فعالیت مشکوک، موضوع را سریعاً گزارش کن.'),
    const _VyInfoCard(title:'۱۱. اطلاعات اشخاص ثالث',body:'اگر اطلاعات تماس، تصویر، نشانی یا مدرک شخص دیگری را در آگهی یا درخواست بارگذاری می‌کنی، باید مجوز و مبنای قانونی لازم برای ارائه و انتشار آن را داشته باشی. اطلاعات دیگران را بیش از نیاز و بدون مجوز منتشر نکن.'),
    const _VyInfoCard(title:'۱۲. تغییرات سیاست و راه ارتباطی',body:'با اضافه‌شدن قابلیت‌ها، تغییر زیرساخت یا تغییر الزامات قانونی، این سیاست ممکن است اصلاح شود. نسخه جاری از داخل برنامه و از طریق وب‌سایت واحد‌یاب در دسترس خواهد بود. برای پرسش یا درخواست مرتبط با حریم خصوصی از مرکز پشتیبانی استفاده کن.'),
    const _VyInfoCard(title:'یادآوری مهم',body:'این متن بر اساس قابلیت‌ها و زیرساخت‌های شناخته‌شده واحد‌یاب تنظیم شده است. جزئیات مدت نگهداری داده‌ها و رویه‌های داخلی حذف یا پاسخ‌گویی باید مطابق تنظیمات عملیاتی واقعی سامانه اجرا و در صورت تغییر به‌روزرسانی شود.',icon:Icons.info_outline_rounded),
  ]));
}

class VyPushSettingsTile extends StatefulWidget {
  const VyPushSettingsTile({super.key});
  @override State<VyPushSettingsTile> createState()=>_VyPushSettingsTileState();
}
class _VyPushSettingsTileState extends State<VyPushSettingsTile> {
  bool enabled=false;
  bool loading=true;
  @override void initState(){super.initState();_load();}
  Future<void> _load() async {
    if(VyPushNotifications.isConfigured && db.auth.currentUser!=null){
      try{enabled=await VyPushNotifications.notificationsEnabled();}catch(_){}
    }
    if(mounted)setState(()=>loading=false);
  }
  Future<void> _change(bool value) async {
    if(loading)return;
    setState(()=>loading=true);
    try{
      if(value){
        if(db.auth.currentUser==null){if(mounted)vyLogin(context);return;}
        final granted=await VyPushNotifications.requestPermissionAndRegister();
        if(!granted && mounted)vyToast(context,'مجوز اعلان‌ها فعال نشد. تنظیمات اعلان برنامه را در گوشی بررسی کن.');
        enabled=granted;
      }else{
        await VyPushNotifications.unregisterCurrentDevice();
        enabled=false;
      }
    }catch(e){if(mounted)vyToast(context,vyFriendlyError(e,action:'تنظیم اعلان‌ها'));}
    finally{if(mounted)setState(()=>loading=false);}
  }
  @override Widget build(BuildContext context){
    final configured=VyPushNotifications.isConfigured;
    return Card(
      child:SwitchListTile(
        secondary:Icon(Icons.notifications_active_outlined,color:configured?cGreen:Colors.black38),
        title:const Text('اعلان‌های گوشی',style:TextStyle(fontWeight:FontWeight.w800)),
        subtitle:Text(!configured?'زیرساخت Firebase هنوز برای نسخه اندروید پیکربندی نشده است.':db.auth.currentUser==null?'برای فعال‌سازی ابتدا وارد حساب شو.':enabled?'اعلان‌های واحد‌یاب روی این دستگاه فعال است.':'دریافت اعلان‌ها روی این دستگاه غیرفعال است.'),
        value:enabled,
        onChanged:!configured||loading?null:_change,
      ),
    );
  }
}

class _SettingTile extends StatelessWidget{const _SettingTile({required this.icon,required this.title,required this.body});final IconData icon;final String title,body;@override Widget build(BuildContext c)=>Card(child:ListTile(leading:Icon(icon,color:cGreen),title:Text(title),trailing:const Icon(Icons.chevron_left),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>VyPage(title:title,child:SingleChildScrollView(padding:const EdgeInsets.all(20),child:Text(body,style:const TextStyle(height:2))))))));}

class _SettingsLinks extends StatelessWidget{const _SettingsLinks();@override Widget build(BuildContext c)=>_GuideTile(icon:Icons.settings_rounded,title:'تنظیمات و راهنما',subtitle:'راهنمای استفاده، سؤالات متداول، قوانین و پشتیبانی',color:cGreen,onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const SettingsScreen())));}
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => VyPage(
    title: 'راهنما و اطلاعات',
    child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF173B2B), Color(0xFF326449)], begin: Alignment.topRight, end: Alignment.bottomLeft),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const VyLogo(),
            const SizedBox(height: 12),
            const Text('همراه مطمئن تو در مسیر انتخاب ملک', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 7),
            Text('راهنمای استفاده، قوانین و راه‌های ارتباط با واحد‌یاب؛ همه در یک‌جا.', style: TextStyle(color: Colors.white.withValues(alpha:.78), height:1.8, fontSize:12)),
          ]),
        ),
        const SizedBox(height: 18),
        const VyPushSettingsTile(),
        const SizedBox(height: 12),
        const _GuideSectionLabel(title:'آشنایی با واحد‌یاب',subtitle:'با پلتفرم و مسیر استفاده از آن آشنا شو.'),
        _GuideTile(icon:Icons.apartment_rounded,title:'درباره ما',subtitle:'نگاه، هدف و امکانات واحد‌یاب',color:const Color(0xFF2F8054),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VyAboutPage()))),
        const SizedBox(height:9),
        const _GuideSectionLabel(title:'راهنما و قوانین',subtitle:'پاسخ پرسش‌ها و حقوق و مسئولیت کاربران.'),
        _GuideTile(icon:Icons.menu_book_rounded,title:'شرایط و قوانین',subtitle:'ضوابط حساب کاربری، آگهی‌ها و استفاده از خدمات',color:const Color(0xFF5779A6),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VyTermsPage()))),
        const SizedBox(height:9),
        _GuideTile(icon:Icons.quiz_rounded,title:'سؤالات متداول',subtitle:'پاسخ سریع به پرسش‌های پرتکرار کاربران',color:const Color(0xFF9A7838),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VyFaqPage()))),
        const SizedBox(height:9),
        const _GuideSectionLabel(title:'ارتباط و حریم خصوصی',subtitle:'برای پیگیری و حفظ امنیت اطلاعات.'),
        _GuideTile(icon:Icons.support_agent_rounded,title:'مرکز تماس و پشتیبانی',subtitle:'راه‌های پیگیری و ارسال درخواست پشتیبانی',color:const Color(0xFF397E87),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VySupportPage()))),
        const SizedBox(height:9),
        _GuideTile(icon:Icons.shield_moon_rounded,title:'حریم خصوصی',subtitle:'نحوه استفاده و حفاظت از اطلاعات کاربران',color:const Color(0xFF7864A0),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VyPrivacyPage()))),
        const SizedBox(height:18),
        Center(child:Text('واحد‌یاب · خانه‌ای برای هر تصمیم',style:TextStyle(color:Colors.black38,fontSize:10,fontWeight:FontWeight.w600))),
      ],
    ),
  );
}

class _GuideSectionLabel extends StatelessWidget {
  const _GuideSectionLabel({required this.title,required this.subtitle});
  final String title,subtitle;
  @override Widget build(BuildContext c)=>Padding(padding:const EdgeInsets.fromLTRB(3,10,3,11),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w900,color:cGreen)),
    const SizedBox(height:3),Text(subtitle,style:const TextStyle(fontSize:10,color:Colors.black45)),
  ]));
}
class _GuideTile extends StatelessWidget {
  const _GuideTile({required this.icon,required this.title,required this.subtitle,required this.color,required this.onTap});
  final IconData icon;final String title,subtitle;final Color color;final VoidCallback onTap;
  @override Widget build(BuildContext c)=>Material(color:Colors.white,borderRadius:BorderRadius.circular(18),child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(18),child:Container(
    padding:const EdgeInsets.symmetric(horizontal:14,vertical:14),
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),border:Border.all(color:cLine)),
    child:Row(children:[
      Container(width:46,height:46,decoration:BoxDecoration(color:color.withValues(alpha:.10),borderRadius:BorderRadius.circular(15)),child:Icon(icon,color:color,size:23)),
      const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:13,color:Color(0xFF202820))),
        const SizedBox(height:4),Text(subtitle,style:const TextStyle(fontSize:10,color:Colors.black54)),
      ])),const Icon(Icons.arrow_back_ios_new_rounded,size:14,color:Colors.black38),
    ]),
  )));
}
class _VyInfoPage extends StatelessWidget {
  const _VyInfoPage({required this.title,required this.kicker,required this.icon,required this.child});
  final String title,kicker;final IconData icon;final Widget child;
  @override Widget build(BuildContext c)=>VyPage(title:title,child:ListView(padding:const EdgeInsets.fromLTRB(16,12,16,30),children:[
    Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF173B2B),Color(0xFF326449)],begin:Alignment.topRight,end:Alignment.bottomLeft),borderRadius:BorderRadius.circular(23)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Container(width:52,height:52,decoration:BoxDecoration(color:Colors.white.withValues(alpha:.13),borderRadius:BorderRadius.circular(16)),child:Icon(icon,color:cLime,size:27)),
      const SizedBox(height:14),Text(kicker,style:TextStyle(color:cLime,fontSize:10,fontWeight:FontWeight.w800)),
      const SizedBox(height:5),Text(title,style:const TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.w900)),
      const SizedBox(height:7),Text('اطلاعات رسمی و راهنمای استفاده از خدمات واحد‌یاب',style:TextStyle(color:Colors.white.withValues(alpha:.75),fontSize:11,height:1.8)),
    ]),
    const SizedBox(height:16),child,
  ]));
}
class _VyInfoCard extends StatelessWidget {
  const _VyInfoCard({required this.title,required this.body, this.icon=Icons.check_circle_outline_rounded});
  final String title,body;final IconData icon;
  @override Widget build(BuildContext c)=>Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(17),border:Border.all(color:cLine)),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Icon(icon,color:cGreen,size:20),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(title,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:13,color:cGreen)),
      const SizedBox(height:6),Text(body,style:const TextStyle(fontSize:11,height:1.9,color:Colors.black87)),
    ])),
  ]));
}
class VyAboutPage extends StatelessWidget {
  const VyAboutPage({super.key});
  @override Widget build(BuildContext c)=>_VyInfoPage(title:'درباره واحد‌یاب',kicker:'پیدا کردن ملک، با نگاه روشن‌تر',icon:Icons.apartment_rounded,child:Column(children:[
    const _VyInfoCard(title:'واحد‌یاب چیست؟',body:'واحد‌یاب بستری برای جست‌وجو و معرفی فرصت‌های ملکی در ایران است؛ فضایی برای دیدن گزینه‌ها، بررسی جزئیات و نزدیک‌تر شدن به تصمیمی آگاهانه.'),
    const _VyInfoCard(title:'شفافیت در اطلاعات',body:'جزئیات مهم ملک به شکلی منظم نمایش داده می‌شود تا بررسی و مقایسه گزینه‌ها ساده‌تر باشد.',icon:Icons.visibility_outlined),
    const _VyInfoCard(title:'جست‌وجوی هدفمند',body:'امکان محدودکردن نتایج بر اساس موقعیت، نوع ملک، شرایط معامله، بودجه و ویژگی‌های موردنیاز.',icon:Icons.travel_explore_rounded),
    const _VyInfoCard(title:'ارتباط مؤثر',body:'واحد‌یاب مسیر آشنایی متقاضیان، مالکان و فعالان حوزه املاک را ساده‌تر می‌کند.',icon:Icons.handshake_outlined),
    const _VyInfoCard(title:'توجه به اعتماد',body:'فرآیند بررسی و مدیریت آگهی‌ها برای ایجاد تجربه‌ای منظم‌تر طراحی شده است. نمایش آگهی به‌تنهایی تضمین مالکیت یا اصالت مدارک نیست.',icon:Icons.verified_user_outlined),
    const _VyInfoCard(title:'از جست‌وجو تا انتخاب',body:'نیازت را مشخص کن، گزینه‌ها را بررسی کن، با آگهی‌دهنده ارتباط بگیر و پیش از هر تصمیم مالی یا حقوقی، مدارک و شرایط را مستقلاً بررسی کن.',icon:Icons.route_rounded),
  ]));
}
class VyTermsPage extends StatelessWidget {
  const VyTermsPage({super.key});
  @override Widget build(BuildContext c)=>_VyInfoPage(title:'شرایط و قوانین',kicker:'شفافیت، اعتماد و مسئولیت‌پذیری',icon:Icons.gavel_rounded,child:Column(children:[
    const _VyInfoCard(title:'۱. پذیرش و دامنه قوانین',body:'ایجاد حساب، ثبت آگهی، ارسال درخواست تماس یا استفاده از امکانات واحد‌یاب به معنای پذیرش شرایط استفاده است. این ضوابط برای بازدیدکنندگان، کاربران عادی، آگهی‌دهندگان، مشاوران و آژانس‌ها لازم‌الرعایه است.'),
    const _VyInfoCard(title:'۲. حساب کاربری و اطلاعات',body:'اطلاعات هویتی و راه‌های ارتباطی باید صحیح و به‌روز باشند. هر کاربر مسئول حفظ محرمانگی رمز عبور و فعالیت‌های حساب خود است. ایجاد حساب جعلی یا استفاده از هویت دیگران مجاز نیست.'),
    const _VyInfoCard(title:'۳. ثبت و انتشار آگهی',body:'ثبت‌کننده باید مالک، نماینده قانونی مالک یا دارای اختیار معتبر برای معرفی ملک باشد. عنوان، قیمت، موقعیت، تصاویر و وضعیت معامله باید واقعی و به‌روز باشند. آگهی تکراری، گمراه‌کننده یا فاقد اختیار معرفی مجاز نیست.'),
    const _VyInfoCard(title:'۴. صحت اطلاعات و مسئولیت کاربران',body:'مسئولیت صحت اطلاعات آگهی، مدارک، قیمت و ادعاها بر عهده منتشرکننده است. کاربران باید پیش از تصمیم مالی یا حقوقی، اطلاعات ملک و هویت طرف مقابل را مستقلاً بررسی کنند. نمایش آگهی به معنای تأیید مالکیت یا اصالت اسناد نیست.'),
    const _VyInfoCard(title:'۵. ارتباط و مذاکره',body:'در تماس‌ها و مذاکرات، ادب، احترام و صداقت را رعایت کنید. ارسال پیام مزاحم، تهدید، توهین یا انتشار اطلاعات دیگران بدون رضایت آن‌ها ممنوع است.'),
    const _VyInfoCard(title:'۶. هزینه‌ها و پرداخت‌ها',body:'اگر خدمتی هزینه داشته باشد، مبلغ و شرایط آن باید پیش از پرداخت روشن باشد. پرداخت فقط از مسیرهای رسمی اعلام‌شده برای همان خدمت انجام شود. برای تضمین معامله یا آزادسازی ملک به حساب اشخاص ناشناس وجه واریز نکنید.'),
    const _VyInfoCard(title:'۷. حریم خصوصی و امنیت',body:'اطلاعات ورود و رمز عبور خود را محرمانه نگه دارید. اطلاعات شخصی دیگران را بدون مجوز جمع‌آوری یا منتشر نکنید. پردازش اطلاعات کاربران باید متناسب با ارائه خدمت و الزامات امنیتی باشد.'),
    const _VyInfoCard(title:'۸. رفتارهای غیرمجاز',body:'جعل هویت، ارائه اطلاعات خلاف واقع، دسترسی غیرمجاز، ارسال بدافزار و هرزنامه، نقض حقوق اشخاص و استفاده غیرقانونی از خدمات ممنوع است.'),
    const _VyInfoCard(title:'۹. حدود خدمات واحد‌یاب',body:'واحد‌یاب بستری برای معرفی و جست‌وجوی فرصت‌های ملکی و تسهیل ارتباط کاربران است. بازدید، مذاکره، بررسی اسناد، پرداخت و انعقاد قرارداد بر عهده طرفین معامله است.'),
    const _VyInfoCard(title:'۱۰. تغییر قوانین و ارتباط',body:'با توسعه خدمات یا تغییر الزامات فنی و قانونی، شرایط ممکن است بازبینی شود. نسخه به‌روز از طریق وب‌سایت واحد‌یاب در دسترس خواهد بود.'),
  ]));
}
class VyFaqPage extends StatefulWidget {const VyFaqPage({super.key});@override State<VyFaqPage> createState()=>_VyFaqPageState();}
class _VyFaqPageState extends State<VyFaqPage>{
  String query='';String category='همه';
  static const items=[
    ('شروع','واحد‌یاب چیست؟','واحد‌یاب بستری برای جست‌وجو و معرفی فرصت‌های ملکی در ایران است. کاربران می‌توانند آگهی‌های خرید، فروش، رهن و اجاره را بررسی و با آگهی‌دهنده ارتباط برقرار کنند.'),
    ('شروع','برای دیدن آگهی‌ها باید حساب بسازم؟','برای مشاهده و جست‌وجوی عمومی معمولاً نیازی به ورود نیست؛ اما ثبت آگهی، علاقه‌مندی‌ها و ارسال درخواست تماس به حساب کاربری نیاز دارند.'),
    ('جست‌وجو','چطور ملک موردنظرم را پیدا کنم؟','در صفحه جست‌وجو، استان، شهر، نوع معامله، نوع ملک، بازه قیمت و متراژ را متناسب با نیازت تنظیم کن.'),
    ('جست‌وجو','چرا جست‌وجو نتیجه‌ای نشان نمی‌دهد؟','ممکن است در محدوده انتخابی آگهی فعالی وجود نداشته باشد یا فیلترها بیش از حد محدودکننده باشند. محدوده و بازه قیمت را گسترش بده.'),
    ('آگهی','چه کسانی می‌توانند آگهی ثبت کنند؟','مالک، نماینده قانونی مالک یا شخصی که اختیار معتبر برای معرفی ملک دارد می‌تواند آگهی ثبت کند.'),
    ('آگهی','بعد از ارسال آگهی چه اتفاقی می‌افتد؟','آگهی ممکن است برای بررسی اطلاعات و رعایت ضوابط در صف بررسی قرار بگیرد. وضعیت آن را از حساب کاربری پیگیری کن.'),
    ('آگهی','چرا آگهی من در جست‌وجو دیده نمی‌شود؟','ممکن است هنوز بررسی یا منتشر نشده باشد، وضعیت آن تغییر کرده باشد یا با فیلترهای انتخابی مطابقت نداشته باشد.'),
    ('حساب','اگر رمز عبورم را فراموش کنم چه کنم؟','از گزینه بازیابی رمز در صفحه ورود استفاده کن و دستورالعمل ارسال‌شده به راه ارتباطی ثبت‌شده را دنبال کن.'),
    ('حساب','چطور اطلاعات پروفایلم را تغییر دهم؟','وارد حساب شو و بخش اطلاعات حساب یا پروفایل را بررسی کن. فقط اطلاعات صحیح و متعلق به خودت را ثبت کن.'),
    ('مشاوران','نشان تأیید مشاور به چه معناست؟','این نشان بیانگر بررسی مورد مشخص‌شده توسط سامانه است و جایگزین استعلام رسمی مجوز یا بررسی هویت در زمان معامله نیست.'),
    ('امنیت','آیا آگهی‌ها از نظر مالکیت کاملاً تأیید شده‌اند؟','خیر. نمایش آگهی به معنی تأیید مالکیت یا اصالت اسناد نیست. مدارک و هویت طرف مقابل را پیش از پرداخت یا توافق مستقلاً بررسی کن.'),
    ('امنیت','قبل از پرداخت بیعانه چه کنم؟','هویت و اختیار طرف مقابل، اسناد و وضعیت حقوقی ملک و شرایط قرارداد را بررسی کن. بدون قرارداد روشن وجهی واریز نکن.'),
  ];
  @override Widget build(BuildContext c){
    final filtered=items.where((x)=>(category=='همه'||x.$1==category)&&(query.isEmpty||x.$2.contains(query)||x.$3.contains(query))).toList();
    return _VyInfoPage(title:'سؤالات متداول',kicker:'پاسخ پرسش‌های پرتکرار',icon:Icons.quiz_rounded,child:Column(children:[
      TextField(onChanged:(v)=>setState(()=>query=v),decoration:InputDecoration(hintText:'جست‌وجو در پرسش‌ها...',prefixIcon:const Icon(Icons.search,color:cGreen),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:cLine)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:cLine)))),
      const SizedBox(height:11),
      SizedBox(height:40,child:ListView(scrollDirection:Axis.horizontal,children:[for(final x in ['همه','شروع','جست‌وجو','آگهی','حساب','مشاوران','امنیت'])Padding(padding:const EdgeInsetsDirectional.only(end:7),child:ChoiceChip(label:Text(x),selected:category==x,onSelected:(_)=>setState(()=>category=x),selectedColor:const Color(0xFFE7F1DA),labelStyle:TextStyle(fontSize:10,color:category==x?cGreen:Colors.black54,fontWeight:FontWeight.w700))))])),
      const SizedBox(height:12),
      for(final x in filtered)_VyFaqItem(question:x.$2,answer:x.$3),
      if(filtered.isEmpty)const Padding(padding:EdgeInsets.all(24),child:Text('پرسشی با این عبارت پیدا نشد.',style:TextStyle(color:Colors.black54))),
    ]));
  }
}
class _VyFaqItem extends StatefulWidget {const _VyFaqItem({required this.question,required this.answer});final String question,answer;@override State<_VyFaqItem> createState()=>_VyFaqItemState();}
class _VyFaqItemState extends State<_VyFaqItem>{
  bool expanded=false;
  @override Widget build(BuildContext c)=>Container(margin:const EdgeInsets.only(bottom:8),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(15),border:Border.all(color:cLine)),child:Theme(data:Theme.of(c).copyWith(dividerColor:Colors.transparent),child:ExpansionTile(
    onExpansionChanged:(v)=>setState(()=>expanded=v),tilePadding:const EdgeInsets.symmetric(horizontal:14,vertical:2),childrenPadding:const EdgeInsets.fromLTRB(14,0,14,15),
    title:Text(widget.question,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800,height:1.7,color:Color(0xFF26342A))),
    trailing:Icon(expanded?Icons.remove_circle_outline:Icons.add_circle_outline,color:cGreen,size:20),
    children:[Align(alignment:Alignment.centerRight,child:Text(widget.answer,style:const TextStyle(fontSize:11,height:1.9,color:Colors.black87)))],
  )));
}
class VySupportPage extends StatelessWidget {
  const VySupportPage({super.key});
  static const _supportUrl = 'https://alishams.ir/contact-center.html';
  Future<void> _openSupport(BuildContext context) async {
    final opened = await launchUrl(Uri.parse(_supportUrl), mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) vyToast(context, 'باز کردن مرکز پشتیبانی ممکن نشد. دوباره تلاش کن.');
  }
  @override Widget build(BuildContext c)=>_VyInfoPage(title:'مرکز تماس و پشتیبانی',kicker:'پشتیبانی رسمی واحد‌یاب',icon:Icons.support_agent_rounded,child:Column(children:[
    Container(width:double.infinity,padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:const Color(0xFFEFF5E9),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFDCE9D2))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Row(children:[Icon(Icons.forum_rounded,color:cGreen,size:23),SizedBox(width:9),Expanded(child:Text('ارتباط مستقیم با مرکز پشتیبانی',style:TextStyle(color:cGreen,fontWeight:FontWeight.w900,fontSize:14)))]),
      const SizedBox(height:8),
      const Text('برای ثبت درخواست، ادامه گفت‌وگو و پیگیری پاسخ‌ها، وارد مرکز پشتیبانی رسمی علی شمس شو. مکاتباتت را در همان صفحه دنبال کن.',style:TextStyle(fontSize:11,height:1.9,color:Colors.black87)),
      const SizedBox(height:14),
      SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>_openSupport(c),icon:const Icon(Icons.open_in_new_rounded,size:18),label:const Text('ورود به مرکز پشتیبانی'),style:FilledButton.styleFrom(backgroundColor:cGreen,foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(vertical:13),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(13))))),
    ])),
    const SizedBox(height:12),
    const _VyInfoCard(title:'پیش از ارسال درخواست',body:'موضوع درخواست را روشن انتخاب کن و شرح مشکل را مرحله‌به‌مرحله بنویس. اگر مشکل به آگهی مربوط است، شناسه یا عنوان آگهی را هم ذکر کن.',icon:Icons.lightbulb_outline_rounded),
    const _VyInfoCard(title:'پیگیری مکاتبه',body:'در مرکز پشتیبانی می‌توانی گفت‌وگوی ثبت‌شده را باز کنی و پاسخ‌ها را در همان مکاتبه دنبال کنی. اگر درخواست را بدون حساب ثبت کرده‌ای، اطلاعات پیگیری نمایش‌داده‌شده هنگام ثبت را نگه دار.',icon:Icons.history_rounded),
    const _VyInfoCard(title:'امنیت اطلاعات',body:'رمز عبور، کد یک‌بارمصرف، اطلاعات کامل کارت بانکی یا مدارک غیرمرتبط را در پیام پشتیبانی ارسال نکن. فقط اطلاعات لازم برای بررسی درخواست را ارائه بده.',icon:Icons.shield_outlined),
  ]));
}
class VyPrivacyPage extends StatelessWidget {
  const VyPrivacyPage({super.key});
  @override Widget build(BuildContext c)=>_VyInfoPage(title:'حریم خصوصی',kicker:'سیاست حفاظت از اطلاعات کاربران',icon:Icons.shield_moon_rounded,child:Column(children:[
    const _VyInfoCard(title:'۱. دامنه این سیاست',body:'این سیاست درباره اطلاعاتی است که هنگام بازدید و استفاده از وب‌سایت و برنامه واحد‌یاب، ایجاد حساب، جست‌وجو، ثبت آگهی، ذخیره ملک‌ها و استفاده از امکانات ارتباطی در اختیار سامانه قرار می‌گیرد.'),
    const _VyInfoCard(title:'۲. اطلاعات حساب و پروفایل',body:'اطلاعاتی که برای ایجاد و مدیریت حساب ارائه می‌کنی، مانند شناسه حساب، اطلاعات تماس و مشخصات پروفایل، برای شناسایی حساب، ورود، مدیریت دسترسی و ارائه خدمات حساب کاربری پردازش می‌شود. اطلاعات ورود و رمز عبور نباید در آگهی یا محتوای عمومی منتشر شوند.'),
    const _VyInfoCard(title:'۳. اطلاعات آگهی و فایل‌های بارگذاری‌شده',body:'عنوان و توضیحات آگهی، نوع معامله و ملک، شهر و محله، متراژ، تعداد اتاق، قیمت و شرایط مالی، وضعیت انتشار و تصاویر یا فایل‌هایی که بارگذاری می‌کنی، برای ثبت، بررسی، مدیریت و نمایش آگهی استفاده می‌شوند. مسئولیت مجازبودن انتشار محتوا و صحت اطلاعات ثبت‌شده بر عهده ارسال‌کننده است.'),
    const _VyInfoCard(title:'۴. علاقه‌مندی‌ها و درخواست‌های ارتباطی',body:'فهرست ملک‌های ذخیره‌شده و درخواست‌هایی که برای تماس، بازدید یا پیگیری آگهی ثبت می‌کنی، برای نمایش سوابق و تسهیل ارتباط مرتبط با همان آگهی نگهداری و پردازش می‌شوند. این اطلاعات فقط در محدوده لازم برای ارائه قابلیت مربوط استفاده می‌شوند.'),
    const _VyInfoCard(title:'۵. اعلان‌ها و اطلاعات دستگاه',body:'برای نمایش اعلان‌های درون‌برنامه‌ای، وضعیت خوانده‌شدن اعلان‌ها و رویدادهای مرتبط با حساب یا آگهی پردازش می‌شود. اگر اعلان گوشی را فعال کنی، شناسه فنی لازم برای ثبت دستگاه و ارسال اعلان نیز ممکن است از طریق زیرساخت اعلان دریافت یا پردازش شود. می‌توانی مجوز اعلان را از تنظیمات دستگاه غیرفعال کنی.'),
    const _VyInfoCard(title:'۶. اطلاعات فنی و امنیتی',body:'اطلاعات فنی موردنیاز برای عملکرد برنامه، درخواست‌های ثبت‌شده، زمان و نتیجه عملیات، و گزارش‌های خطا ممکن است برای عیب‌یابی، جلوگیری از دسترسی غیرمجاز، حفظ پایداری و ارتقای امنیت پردازش شوند. این اطلاعات نباید برای هدفی نامرتبط با ارائه و حفاظت از خدمات استفاده شوند.'),
    const _VyInfoCard(title:'۷. اطلاعاتی که عمومی می‌شوند',body:'اطلاعاتی از آگهی که برای معرفی ملک لازم است، مانند عنوان، توضیحات، موقعیت تقریبی اعلام‌شده، ویژگی‌ها، قیمت و تصاویر انتخاب‌شده، ممکن است برای بازدیدکنندگان نمایش داده شود. پیش از انتشار، متن و تصاویر را بررسی کن و اطلاعات حساس خود یا اشخاص دیگر را در محتوای عمومی قرار نده.'),
    const _VyInfoCard(title:'۸. زیرساخت‌ها و پردازش‌گران خدمات',body:'واحد‌یاب برای میزبانی داده‌ها، پایگاه داده و احراز هویت از زیرساخت Supabase و برای ارسال اعلان گوشی از زیرساخت Firebase استفاده می‌کند. اطلاعات فقط در حد نیاز فنی و عملیاتی این خدمات پردازش می‌شود. ارائه‌دهندگان زیرساخت ممکن است داده‌ها را مطابق شرایط و سیاست‌های خود و تنظیمات سرویس نگهداری یا پردازش کنند.'),
    const _VyInfoCard(title:'۹. دسترسی، اصلاح و درخواست حذف',body:'اطلاعات حساب و آگهی را تا حدی که امکانات سامانه اجازه می‌دهد از بخش‌های مربوط مدیریت و اصلاح کن. برای درخواست بررسی، اصلاح یا حذف اطلاعات شخصی، از مرکز پشتیبانی رسمی استفاده کن. ممکن است برای جلوگیری از افشای اطلاعات به شخص غیرمجاز، احراز هویت درخواست‌کننده لازم باشد. برخی سوابق ممکن است در صورت وجود الزام قانونی یا ضرورت رسیدگی به اختلاف، تا پایان آن ضرورت نگهداری شوند.'),
    const _VyInfoCard(title:'۱۰. حفاظت از اطلاعات',body:'برای کاهش خطر دسترسی غیرمجاز، از سازوکارهای احراز هویت، کنترل دسترسی و ارتباطات امن زیرساخت استفاده می‌شود. با این حال، هیچ روش انتقال یا نگهداری اطلاعات در اینترنت مصونیت مطلق ندارد. رمز عبور و کدهای ورود را محرمانه نگه دار و در صورت مشاهده فعالیت مشکوک، موضوع را سریعاً گزارش کن.'),
    const _VyInfoCard(title:'۱۱. اطلاعات اشخاص ثالث',body:'اگر اطلاعات تماس، تصویر، نشانی یا مدرک شخص دیگری را در آگهی یا درخواست بارگذاری می‌کنی، باید مجوز و مبنای قانونی لازم برای ارائه و انتشار آن را داشته باشی. اطلاعات دیگران را بیش از نیاز و بدون مجوز منتشر نکن.'),
    const _VyInfoCard(title:'۱۲. تغییرات سیاست و راه ارتباطی',body:'با اضافه‌شدن قابلیت‌ها، تغییر زیرساخت یا تغییر الزامات قانونی، این سیاست ممکن است اصلاح شود. نسخه جاری از داخل برنامه و از طریق وب‌سایت واحد‌یاب در دسترس خواهد بود. برای پرسش یا درخواست مرتبط با حریم خصوصی از مرکز پشتیبانی استفاده کن.'),
    const _VyInfoCard(title:'یادآوری مهم',body:'این متن بر اساس قابلیت‌ها و زیرساخت‌های شناخته‌شده واحد‌یاب تنظیم شده است. جزئیات مدت نگهداری داده‌ها و رویه‌های داخلی حذف یا پاسخ‌گویی باید مطابق تنظیمات عملیاتی واقعی سامانه اجرا و در صورت تغییر به‌روزرسانی شود.',icon:Icons.info_outline_rounded),
  ]));
}

class VyPushSettingsTile extends StatefulWidget {
  const VyPushSettingsTile({super.key});
  @override State<VyPushSettingsTile> createState()=>_VyPushSettingsTileState();
}
class _VyPushSettingsTileState extends State<VyPushSettingsTile> {
  bool enabled=false;
  bool loading=true;
  @override void initState(){super.initState();_load();}
  Future<void> _load() async {
    if(VyPushNotifications.isConfigured && db.auth.currentUser!=null){
      try{enabled=await VyPushNotifications.notificationsEnabled();}catch(_){}
    }
    if(mounted)setState(()=>loading=false);
  }
  Future<void> _change(bool value) async {
    if(loading)return;
    setState(()=>loading=true);
    try{
      if(value){
        if(db.auth.currentUser==null){if(mounted)vyLogin(context);return;}
        final granted=await VyPushNotifications.requestPermissionAndRegister();
        if(!granted && mounted)vyToast(context,'مجوز اعلان‌ها فعال نشد. تنظیمات اعلان برنامه را در گوشی بررسی کن.');
        enabled=granted;
      }else{
        await VyPushNotifications.unregisterCurrentDevice();
        enabled=false;
      }
    }catch(e){if(mounted)vyToast(context,vyFriendlyError(e,action:'تنظیم اعلان‌ها'));}
    finally{if(mounted)setState(()=>loading=false);}
  }
  @override Widget build(BuildContext context){
    final configured=VyPushNotifications.isConfigured;
    return Card(
      child:SwitchListTile(
        secondary:Icon(Icons.notifications_active_outlined,color:configured?cGreen:Colors.black38),
        title:const Text('اعلان‌های گوشی',style:TextStyle(fontWeight:FontWeight.w800)),
        subtitle:Text(!configured?'زیرساخت Firebase هنوز برای نسخه اندروید پیکربندی نشده است.':db.auth.currentUser==null?'برای فعال‌سازی ابتدا وارد حساب شو.':enabled?'اعلان‌های واحد‌یاب روی این دستگاه فعال است.':'دریافت اعلان‌ها روی این دستگاه غیرفعال است.'),
        value:enabled,
        onChanged:!configured||loading?null:_change,
      ),
    );
  }
}

class _SettingTile extends StatelessWidget{const _SettingTile({required this.icon,required this.title,required this.body});final IconData icon;final String title,body;@override Widget build(BuildContext c)=>Card(child:ListTile(leading:Icon(icon,color:cGreen),title:Text(title),trailing:const Icon(Icons.chevron_left),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>VyPage(title:title,child:SingleChildScrollView(padding:const EdgeInsets.all(20),child:Text(body,style:const TextStyle(height:2))))))));}

class _SettingsLinks extends StatelessWidget{const _SettingsLinks();@override Widget build(BuildContext c)=>_SettingTile(icon:Icons.settings,title:'تنظیمات و راهنما',body:'قوانین، سؤالات متداول و پشتیبانی واحد‌یاب.');}
).hasMatch(id)){
      Navigator.push(context,MaterialPageRoute(builder:(_)=>ListingDetailScreen(id:id)));
    }else if(source=='account_verification'){
      Navigator.push(context,MaterialPageRoute(builder:(_)=>const AccountScreen()));
    }
  }
  @override Widget build(BuildContext context){
    final user=db.auth.currentUser;
    if(user==null)return VyPage(title:'اعلان‌ها',child:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
      const Icon(Icons.notifications_off_outlined,size:54,color:cGreen),
      const SizedBox(height:12),const Text('برای مشاهده اعلان‌های خود وارد حساب شو.'),
      const SizedBox(height:12),FilledButton(onPressed:()=>vyLogin(context),child:const Text('ورود به حساب')),
    ])));
    final stream=db.from('account_notifications').stream(primaryKey:['id']).eq('user_id',user.id).order('created_at',ascending:false);
    return VyPage(title:'مرکز اعلان‌ها',actions:[
      IconButton(tooltip:'خواندن همه',onPressed:markingAll?null:markAllRead,icon:markingAll?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.done_all_rounded,color:cGreen)),
    ],child:StreamBuilder<List<Map<String,dynamic>>>(
      stream:stream,
      builder:(context,snapshot){
        if(snapshot.hasError)return Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
          const Icon(Icons.cloud_off_outlined,size:42,color:cGreen),const SizedBox(height:10),
          Text(vyFriendlyError(snapshot.error!,action:'دریافت اعلان‌ها'),textAlign:TextAlign.center),
          TextButton(onPressed:()=>setState((){}),child:const Text('تلاش دوباره')),
        ])));
        if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());
        final all=(snapshot.data??[]).where((x)=>!((x['source']?.toString()??'').startsWith('baladi_'))).toList();
        final unread=all.where((x)=>x['read_at']==null).length;
        final visible=all.where((x){
          if(filter=='خوانده‌نشده')return x['read_at']==null;
          if(filter=='آگهی‌ها'||filter=='امنیت'||filter=='پیام‌ها')return category(x)==filter;
          return true;
        }).toList();
        return Column(children:[
          Container(
            margin:const EdgeInsets.fromLTRB(16,10,16,12),padding:const EdgeInsets.all(16),
            decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF183D2D),Color(0xFF326448)],begin:Alignment.topRight,end:Alignment.bottomLeft),borderRadius:BorderRadius.circular(20)),
            child:Row(children:[
              Container(width:48,height:48,decoration:BoxDecoration(color:Colors.white.withValues(alpha:.13),borderRadius:BorderRadius.circular(15)),child:const Icon(Icons.notifications_active_outlined,color:Colors.white,size:26)),
              const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                const Text('همیشه در جریان باش',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:15)),
                const SizedBox(height:4),Text('${_vyFa(all.length.toString())} اعلان ثبت‌شده',style:TextStyle(color:Colors.white.withValues(alpha:.75),fontSize:11)),
              ])),
              Column(crossAxisAlignment:CrossAxisAlignment.end,children:[
                Text(_vyFa(unread.toString()),style:const TextStyle(color:Color(0xFFD7F5A2),fontWeight:FontWeight.w900,fontSize:24)),
                Text('خوانده‌نشده',style:TextStyle(color:Colors.white.withValues(alpha:.8),fontSize:10)),
              ]),
            ]),
          ),
          SizedBox(height:43,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:14),children:[
            for(final item in ['همه','خوانده‌نشده','آگهی‌ها','پیام‌ها','امنیت','حساب'])
              Padding(padding:const EdgeInsets.symmetric(horizontal:4),child:ChoiceChip(label:Text(item),selected:filter==item,onSelected:(_)=>setState(()=>filter=item),selectedColor:const Color(0xFFE6F2D7),labelStyle:TextStyle(color:filter==item?cGreen:Colors.black54,fontWeight:FontWeight.w700,fontSize:11),side:BorderSide(color:filter==item?cLime:cLine))),
          ])),
          const SizedBox(height:8),
          Expanded(child:visible.isEmpty?Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
            Icon(filter=='خوانده‌نشده'?Icons.mark_email_read_outlined:Icons.notifications_none_rounded,size:54,color:Colors.black26),
            const SizedBox(height:12),Text(filter=='خوانده‌نشده'?'اعلان خوانده‌نشده‌ای نداری.':'هنوز اعلانی در این بخش ثبت نشده.',style:const TextStyle(color:Colors.black54)),
          ])):RefreshIndicator(onRefresh:()async{setState((){});await Future<void>.delayed(const Duration(milliseconds:350));},child:ListView.separated(
            physics:const AlwaysScrollableScrollPhysics(),padding:const EdgeInsets.fromLTRB(14,4,14,24),
            itemCount:visible.length,separatorBuilder:(_,__)=>const SizedBox(height:9),
            itemBuilder:(context,index){
              final row=visible[index];final isUnread=row['read_at']==null;final color=colorFor(row);
              return Material(color:Colors.transparent,child:InkWell(borderRadius:BorderRadius.circular(17),onTap:()=>openNotification(row),child:Container(
                padding:const EdgeInsets.all(13),
                decoration:BoxDecoration(color:isUnread?const Color(0xFFF0F6E9):Colors.white,borderRadius:BorderRadius.circular(17),border:Border.all(color:isUnread?const Color(0xFFD8E8C9):cLine)),
                child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Container(width:43,height:43,decoration:BoxDecoration(color:color.withValues(alpha:.11),borderRadius:BorderRadius.circular(14)),child:Icon(iconFor(row),color:color,size:22)),
                  const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                    Row(children:[Expanded(child:Text(row['title']?.toString()??'اعلان واحد‌یاب',style:TextStyle(fontWeight:isUnread?FontWeight.w900:FontWeight.w700,fontSize:13,color:const Color(0xFF202820)))),if(isUnread)Container(width:8,height:8,decoration:const BoxDecoration(color:Color(0xFFE34D59),shape:BoxShape.circle))]),
                    const SizedBox(height:5),Text(row['body']?.toString()??'',style:const TextStyle(color:Colors.black54,fontSize:11,height:1.7)),
                    const SizedBox(height:8),Row(children:[
                      Text(category(row),style:TextStyle(color:color,fontSize:10,fontWeight:FontWeight.w700)),
                      const SizedBox(width:8),const Icon(Icons.circle,size:3,color:Colors.black26),const SizedBox(width:8),
                      Text(_vyNotificationDate(row['created_at']),style:const TextStyle(color:Colors.black38,fontSize:10)),
                    ]),
                  ])),
                  if(isUnread)const Padding(padding:EdgeInsets.only(top:3),child:Icon(Icons.circle_notifications_outlined,size:17,color:cGreen)),
                ]),
              )));
            },
          ))),
        ]);
      },
    ));
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => VyPage(
    title: 'راهنما و اطلاعات',
    child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF173B2B), Color(0xFF326449)], begin: Alignment.topRight, end: Alignment.bottomLeft),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const VyLogo(),
            const SizedBox(height: 12),
            const Text('همراه مطمئن تو در مسیر انتخاب ملک', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 7),
            Text('راهنمای استفاده، قوانین و راه‌های ارتباط با واحد‌یاب؛ همه در یک‌جا.', style: TextStyle(color: Colors.white.withValues(alpha:.78), height:1.8, fontSize:12)),
          ]),
        ),
        const SizedBox(height: 18),
        const VyPushSettingsTile(),
        const SizedBox(height: 12),
        const _GuideSectionLabel(title:'آشنایی با واحد‌یاب',subtitle:'با پلتفرم و مسیر استفاده از آن آشنا شو.'),
        _GuideTile(icon:Icons.apartment_rounded,title:'درباره ما',subtitle:'نگاه، هدف و امکانات واحد‌یاب',color:const Color(0xFF2F8054),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VyAboutPage()))),
        const SizedBox(height:9),
        const _GuideSectionLabel(title:'راهنما و قوانین',subtitle:'پاسخ پرسش‌ها و حقوق و مسئولیت کاربران.'),
        _GuideTile(icon:Icons.menu_book_rounded,title:'شرایط و قوانین',subtitle:'ضوابط حساب کاربری، آگهی‌ها و استفاده از خدمات',color:const Color(0xFF5779A6),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VyTermsPage()))),
        const SizedBox(height:9),
        _GuideTile(icon:Icons.quiz_rounded,title:'سؤالات متداول',subtitle:'پاسخ سریع به پرسش‌های پرتکرار کاربران',color:const Color(0xFF9A7838),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VyFaqPage()))),
        const SizedBox(height:9),
        const _GuideSectionLabel(title:'ارتباط و حریم خصوصی',subtitle:'برای پیگیری و حفظ امنیت اطلاعات.'),
        _GuideTile(icon:Icons.support_agent_rounded,title:'مرکز تماس و پشتیبانی',subtitle:'راه‌های پیگیری و ارسال درخواست پشتیبانی',color:const Color(0xFF397E87),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VySupportPage()))),
        const SizedBox(height:9),
        _GuideTile(icon:Icons.shield_moon_rounded,title:'حریم خصوصی',subtitle:'نحوه استفاده و حفاظت از اطلاعات کاربران',color:const Color(0xFF7864A0),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VyPrivacyPage()))),
        const SizedBox(height:18),
        Center(child:Text('واحد‌یاب · خانه‌ای برای هر تصمیم',style:TextStyle(color:Colors.black38,fontSize:10,fontWeight:FontWeight.w600))),
      ],
    ),
  );
}

class _GuideSectionLabel extends StatelessWidget {
  const _GuideSectionLabel({required this.title,required this.subtitle});
  final String title,subtitle;
  @override Widget build(BuildContext c)=>Padding(padding:const EdgeInsets.fromLTRB(3,10,3,11),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w900,color:cGreen)),
    const SizedBox(height:3),Text(subtitle,style:const TextStyle(fontSize:10,color:Colors.black45)),
  ]));
}
class _GuideTile extends StatelessWidget {
  const _GuideTile({required this.icon,required this.title,required this.subtitle,required this.color,required this.onTap});
  final IconData icon;final String title,subtitle;final Color color;final VoidCallback onTap;
  @override Widget build(BuildContext c)=>Material(color:Colors.white,borderRadius:BorderRadius.circular(18),child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(18),child:Container(
    padding:const EdgeInsets.symmetric(horizontal:14,vertical:14),
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),border:Border.all(color:cLine)),
    child:Row(children:[
      Container(width:46,height:46,decoration:BoxDecoration(color:color.withValues(alpha:.10),borderRadius:BorderRadius.circular(15)),child:Icon(icon,color:color,size:23)),
      const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:13,color:Color(0xFF202820))),
        const SizedBox(height:4),Text(subtitle,style:const TextStyle(fontSize:10,color:Colors.black54)),
      ])),const Icon(Icons.arrow_back_ios_new_rounded,size:14,color:Colors.black38),
    ]),
  )));
}
class _VyInfoPage extends StatelessWidget {
  const _VyInfoPage({required this.title,required this.kicker,required this.icon,required this.child});
  final String title,kicker;final IconData icon;final Widget child;
  @override Widget build(BuildContext c)=>VyPage(
    title:title,
    child:ListView(
      padding:const EdgeInsets.fromLTRB(16,12,16,30),
      children:[
        Container(
          padding:const EdgeInsets.all(20),
          decoration:BoxDecoration(
            gradient:const LinearGradient(colors:[Color(0xFF173B2B),Color(0xFF326449)],begin:Alignment.topRight,end:Alignment.bottomLeft),
            borderRadius:BorderRadius.circular(23),
          ),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Container(width:52,height:52,decoration:BoxDecoration(color:Colors.white.withValues(alpha:.13),borderRadius:BorderRadius.circular(16)),child:Icon(icon,color:cLime,size:27)),
            const SizedBox(height:14),
            Text(kicker,style:TextStyle(color:cLime,fontSize:10,fontWeight:FontWeight.w800)),
            const SizedBox(height:5),
            Text(title,style:const TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.w900)),
            const SizedBox(height:7),
            Text('اطلاعات رسمی و راهنمای استفاده از خدمات واحد‌یاب',style:TextStyle(color:Colors.white.withValues(alpha:.75),fontSize:11,height:1.8)),
          ]),
        ),
        const SizedBox(height:16),
        child,
      ],
    ),
  );
}
class _VyInfoCard extends StatelessWidget {
  const _VyInfoCard({required this.title,required this.body, this.icon=Icons.check_circle_outline_rounded});
  final String title,body;final IconData icon;
  @override Widget build(BuildContext c)=>Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(17),border:Border.all(color:cLine)),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Icon(icon,color:cGreen,size:20),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(title,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:13,color:cGreen)),
      const SizedBox(height:6),Text(body,style:const TextStyle(fontSize:11,height:1.9,color:Colors.black87)),
    ])),
  ]));
}
class VyAboutPage extends StatelessWidget {
  const VyAboutPage({super.key});
  @override Widget build(BuildContext c)=>_VyInfoPage(title:'درباره واحد‌یاب',kicker:'پیدا کردن ملک، با نگاه روشن‌تر',icon:Icons.apartment_rounded,child:Column(children:[
    const _VyInfoCard(title:'واحد‌یاب چیست؟',body:'واحد‌یاب بستری برای جست‌وجو و معرفی فرصت‌های ملکی در ایران است؛ فضایی برای دیدن گزینه‌ها، بررسی جزئیات و نزدیک‌تر شدن به تصمیمی آگاهانه.'),
    const _VyInfoCard(title:'شفافیت در اطلاعات',body:'جزئیات مهم ملک به شکلی منظم نمایش داده می‌شود تا بررسی و مقایسه گزینه‌ها ساده‌تر باشد.',icon:Icons.visibility_outlined),
    const _VyInfoCard(title:'جست‌وجوی هدفمند',body:'امکان محدودکردن نتایج بر اساس موقعیت، نوع ملک، شرایط معامله، بودجه و ویژگی‌های موردنیاز.',icon:Icons.travel_explore_rounded),
    const _VyInfoCard(title:'ارتباط مؤثر',body:'واحد‌یاب مسیر آشنایی متقاضیان، مالکان و فعالان حوزه املاک را ساده‌تر می‌کند.',icon:Icons.handshake_outlined),
    const _VyInfoCard(title:'توجه به اعتماد',body:'فرآیند بررسی و مدیریت آگهی‌ها برای ایجاد تجربه‌ای منظم‌تر طراحی شده است. نمایش آگهی به‌تنهایی تضمین مالکیت یا اصالت مدارک نیست.',icon:Icons.verified_user_outlined),
    const _VyInfoCard(title:'از جست‌وجو تا انتخاب',body:'نیازت را مشخص کن، گزینه‌ها را بررسی کن، با آگهی‌دهنده ارتباط بگیر و پیش از هر تصمیم مالی یا حقوقی، مدارک و شرایط را مستقلاً بررسی کن.',icon:Icons.route_rounded),
  ]));
}
class VyTermsPage extends StatelessWidget {
  const VyTermsPage({super.key});
  @override Widget build(BuildContext c)=>_VyInfoPage(title:'شرایط و قوانین',kicker:'شفافیت، اعتماد و مسئولیت‌پذیری',icon:Icons.gavel_rounded,child:Column(children:[
    const _VyInfoCard(title:'۱. پذیرش و دامنه قوانین',body:'ایجاد حساب، ثبت آگهی، ارسال درخواست تماس یا استفاده از امکانات واحد‌یاب به معنای پذیرش شرایط استفاده است. این ضوابط برای بازدیدکنندگان، کاربران عادی، آگهی‌دهندگان، مشاوران و آژانس‌ها لازم‌الرعایه است.'),
    const _VyInfoCard(title:'۲. حساب کاربری و اطلاعات',body:'اطلاعات هویتی و راه‌های ارتباطی باید صحیح و به‌روز باشند. هر کاربر مسئول حفظ محرمانگی رمز عبور و فعالیت‌های حساب خود است. ایجاد حساب جعلی یا استفاده از هویت دیگران مجاز نیست.'),
    const _VyInfoCard(title:'۳. ثبت و انتشار آگهی',body:'ثبت‌کننده باید مالک، نماینده قانونی مالک یا دارای اختیار معتبر برای معرفی ملک باشد. عنوان، قیمت، موقعیت، تصاویر و وضعیت معامله باید واقعی و به‌روز باشند. آگهی تکراری، گمراه‌کننده یا فاقد اختیار معرفی مجاز نیست.'),
    const _VyInfoCard(title:'۴. صحت اطلاعات و مسئولیت کاربران',body:'مسئولیت صحت اطلاعات آگهی، مدارک، قیمت و ادعاها بر عهده منتشرکننده است. کاربران باید پیش از تصمیم مالی یا حقوقی، اطلاعات ملک و هویت طرف مقابل را مستقلاً بررسی کنند. نمایش آگهی به معنای تأیید مالکیت یا اصالت اسناد نیست.'),
    const _VyInfoCard(title:'۵. ارتباط و مذاکره',body:'در تماس‌ها و مذاکرات، ادب، احترام و صداقت را رعایت کنید. ارسال پیام مزاحم، تهدید، توهین یا انتشار اطلاعات دیگران بدون رضایت آن‌ها ممنوع است.'),
    const _VyInfoCard(title:'۶. هزینه‌ها و پرداخت‌ها',body:'اگر خدمتی هزینه داشته باشد، مبلغ و شرایط آن باید پیش از پرداخت روشن باشد. پرداخت فقط از مسیرهای رسمی اعلام‌شده برای همان خدمت انجام شود. برای تضمین معامله یا آزادسازی ملک به حساب اشخاص ناشناس وجه واریز نکنید.'),
    const _VyInfoCard(title:'۷. حریم خصوصی و امنیت',body:'اطلاعات ورود و رمز عبور خود را محرمانه نگه دارید. اطلاعات شخصی دیگران را بدون مجوز جمع‌آوری یا منتشر نکنید. پردازش اطلاعات کاربران باید متناسب با ارائه خدمت و الزامات امنیتی باشد.'),
    const _VyInfoCard(title:'۸. رفتارهای غیرمجاز',body:'جعل هویت، ارائه اطلاعات خلاف واقع، دسترسی غیرمجاز، ارسال بدافزار و هرزنامه، نقض حقوق اشخاص و استفاده غیرقانونی از خدمات ممنوع است.'),
    const _VyInfoCard(title:'۹. حدود خدمات واحد‌یاب',body:'واحد‌یاب بستری برای معرفی و جست‌وجوی فرصت‌های ملکی و تسهیل ارتباط کاربران است. بازدید، مذاکره، بررسی اسناد، پرداخت و انعقاد قرارداد بر عهده طرفین معامله است.'),
    const _VyInfoCard(title:'۱۰. تغییر قوانین و ارتباط',body:'با توسعه خدمات یا تغییر الزامات فنی و قانونی، شرایط ممکن است بازبینی شود. نسخه به‌روز از طریق وب‌سایت واحد‌یاب در دسترس خواهد بود.'),
  ]));
}
class VyFaqPage extends StatefulWidget {const VyFaqPage({super.key});@override State<VyFaqPage> createState()=>_VyFaqPageState();}
class _VyFaqPageState extends State<VyFaqPage>{
  String query='';String category='همه';
  static const items=[
    ('شروع','واحد‌یاب چیست؟','واحد‌یاب بستری برای جست‌وجو و معرفی فرصت‌های ملکی در ایران است. کاربران می‌توانند آگهی‌های خرید، فروش، رهن و اجاره را بررسی و با آگهی‌دهنده ارتباط برقرار کنند.'),
    ('شروع','برای دیدن آگهی‌ها باید حساب بسازم؟','برای مشاهده و جست‌وجوی عمومی معمولاً نیازی به ورود نیست؛ اما ثبت آگهی، علاقه‌مندی‌ها و ارسال درخواست تماس به حساب کاربری نیاز دارند.'),
    ('جست‌وجو','چطور ملک موردنظرم را پیدا کنم؟','در صفحه جست‌وجو، استان، شهر، نوع معامله، نوع ملک، بازه قیمت و متراژ را متناسب با نیازت تنظیم کن.'),
    ('جست‌وجو','چرا جست‌وجو نتیجه‌ای نشان نمی‌دهد؟','ممکن است در محدوده انتخابی آگهی فعالی وجود نداشته باشد یا فیلترها بیش از حد محدودکننده باشند. محدوده و بازه قیمت را گسترش بده.'),
    ('آگهی','چه کسانی می‌توانند آگهی ثبت کنند؟','مالک، نماینده قانونی مالک یا شخصی که اختیار معتبر برای معرفی ملک دارد می‌تواند آگهی ثبت کند.'),
    ('آگهی','بعد از ارسال آگهی چه اتفاقی می‌افتد؟','آگهی ممکن است برای بررسی اطلاعات و رعایت ضوابط در صف بررسی قرار بگیرد. وضعیت آن را از حساب کاربری پیگیری کن.'),
    ('آگهی','چرا آگهی من در جست‌وجو دیده نمی‌شود؟','ممکن است هنوز بررسی یا منتشر نشده باشد، وضعیت آن تغییر کرده باشد یا با فیلترهای انتخابی مطابقت نداشته باشد.'),
    ('حساب','اگر رمز عبورم را فراموش کنم چه کنم؟','از گزینه بازیابی رمز در صفحه ورود استفاده کن و دستورالعمل ارسال‌شده به راه ارتباطی ثبت‌شده را دنبال کن.'),
    ('حساب','چطور اطلاعات پروفایلم را تغییر دهم؟','وارد حساب شو و بخش اطلاعات حساب یا پروفایل را بررسی کن. فقط اطلاعات صحیح و متعلق به خودت را ثبت کن.'),
    ('مشاوران','نشان تأیید مشاور به چه معناست؟','این نشان بیانگر بررسی مورد مشخص‌شده توسط سامانه است و جایگزین استعلام رسمی مجوز یا بررسی هویت در زمان معامله نیست.'),
    ('امنیت','آیا آگهی‌ها از نظر مالکیت کاملاً تأیید شده‌اند؟','خیر. نمایش آگهی به معنی تأیید مالکیت یا اصالت اسناد نیست. مدارک و هویت طرف مقابل را پیش از پرداخت یا توافق مستقلاً بررسی کن.'),
    ('امنیت','قبل از پرداخت بیعانه چه کنم؟','هویت و اختیار طرف مقابل، اسناد و وضعیت حقوقی ملک و شرایط قرارداد را بررسی کن. بدون قرارداد روشن وجهی واریز نکن.'),
  ];
  @override Widget build(BuildContext c){
    final filtered=items.where((x)=>(category=='همه'||x.$1==category)&&(query.isEmpty||x.$2.contains(query)||x.$3.contains(query))).toList();
    return _VyInfoPage(title:'سؤالات متداول',kicker:'پاسخ پرسش‌های پرتکرار',icon:Icons.quiz_rounded,child:Column(children:[
      TextField(onChanged:(v)=>setState(()=>query=v),decoration:InputDecoration(hintText:'جست‌وجو در پرسش‌ها...',prefixIcon:const Icon(Icons.search,color:cGreen),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:cLine)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:cLine)))),
      const SizedBox(height:11),
      SizedBox(
        height:40,
        child:ListView(
          scrollDirection:Axis.horizontal,
          children:[
            for(final x in ['همه','شروع','جست‌وجو','آگهی','حساب','مشاوران','امنیت'])
              Padding(
                padding:const EdgeInsetsDirectional.only(end:7),
                child:ChoiceChip(
                  label:Text(x),
                  selected:category==x,
                  onSelected:(_)=>setState(()=>category=x),
                  selectedColor:const Color(0xFFE7F1DA),
                  labelStyle:TextStyle(fontSize:10,color:category==x?cGreen:Colors.black54,fontWeight:FontWeight.w700),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height:12),
      for(final x in filtered)_VyFaqItem(question:x.$2,answer:x.$3),
      if(filtered.isEmpty)const Padding(padding:EdgeInsets.all(24),child:Text('پرسشی با این عبارت پیدا نشد.',style:TextStyle(color:Colors.black54))),
    ]));
  }
}
class _VyFaqItem extends StatefulWidget {const _VyFaqItem({required this.question,required this.answer});final String question,answer;@override State<_VyFaqItem> createState()=>_VyFaqItemState();}
class _VyFaqItemState extends State<_VyFaqItem>{
  bool expanded=false;
  @override Widget build(BuildContext c)=>Container(margin:const EdgeInsets.only(bottom:8),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(15),border:Border.all(color:cLine)),child:Theme(data:Theme.of(c).copyWith(dividerColor:Colors.transparent),child:ExpansionTile(
    onExpansionChanged:(v)=>setState(()=>expanded=v),tilePadding:const EdgeInsets.symmetric(horizontal:14,vertical:2),childrenPadding:const EdgeInsets.fromLTRB(14,0,14,15),
    title:Text(widget.question,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800,height:1.7,color:Color(0xFF26342A))),
    trailing:Icon(expanded?Icons.remove_circle_outline:Icons.add_circle_outline,color:cGreen,size:20),
    children:[Align(alignment:Alignment.centerRight,child:Text(widget.answer,style:const TextStyle(fontSize:11,height:1.9,color:Colors.black87)))],
  )));
}
class VySupportPage extends StatelessWidget {
  const VySupportPage({super.key});
  static const _supportUrl = 'https://alishams.ir/contact-center.html';
  Future<void> _openSupport(BuildContext context) async {
    final opened = await launchUrl(Uri.parse(_supportUrl), mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) vyToast(context, 'باز کردن مرکز پشتیبانی ممکن نشد. دوباره تلاش کن.');
  }
  @override Widget build(BuildContext c)=>_VyInfoPage(title:'مرکز تماس و پشتیبانی',kicker:'پشتیبانی رسمی واحد‌یاب',icon:Icons.support_agent_rounded,child:Column(children:[
    Container(width:double.infinity,padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:const Color(0xFFEFF5E9),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFDCE9D2))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Row(children:[Icon(Icons.forum_rounded,color:cGreen,size:23),SizedBox(width:9),Expanded(child:Text('ارتباط مستقیم با مرکز پشتیبانی',style:TextStyle(color:cGreen,fontWeight:FontWeight.w900,fontSize:14)))]),
      const SizedBox(height:8),
      const Text('برای ثبت درخواست، ادامه گفت‌وگو و پیگیری پاسخ‌ها، وارد مرکز پشتیبانی رسمی علی شمس شو. مکاتباتت را در همان صفحه دنبال کن.',style:TextStyle(fontSize:11,height:1.9,color:Colors.black87)),
      const SizedBox(height:14),
      SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>_openSupport(c),icon:const Icon(Icons.open_in_new_rounded,size:18),label:const Text('ورود به مرکز پشتیبانی'),style:FilledButton.styleFrom(backgroundColor:cGreen,foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(vertical:13),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(13))))),
    ])),
    const SizedBox(height:12),
    const _VyInfoCard(title:'پیش از ارسال درخواست',body:'موضوع درخواست را روشن انتخاب کن و شرح مشکل را مرحله‌به‌مرحله بنویس. اگر مشکل به آگهی مربوط است، شناسه یا عنوان آگهی را هم ذکر کن.',icon:Icons.lightbulb_outline_rounded),
    const _VyInfoCard(title:'پیگیری مکاتبه',body:'در مرکز پشتیبانی می‌توانی گفت‌وگوی ثبت‌شده را باز کنی و پاسخ‌ها را در همان مکاتبه دنبال کنی. اگر درخواست را بدون حساب ثبت کرده‌ای، اطلاعات پیگیری نمایش‌داده‌شده هنگام ثبت را نگه دار.',icon:Icons.history_rounded),
    const _VyInfoCard(title:'امنیت اطلاعات',body:'رمز عبور، کد یک‌بارمصرف، اطلاعات کامل کارت بانکی یا مدارک غیرمرتبط را در پیام پشتیبانی ارسال نکن. فقط اطلاعات لازم برای بررسی درخواست را ارائه بده.',icon:Icons.shield_outlined),
  ]));
}
class VyPrivacyPage extends StatelessWidget {
  const VyPrivacyPage({super.key});
  @override Widget build(BuildContext c)=>_VyInfoPage(title:'حریم خصوصی',kicker:'سیاست حفاظت از اطلاعات کاربران',icon:Icons.shield_moon_rounded,child:Column(children:[
    const _VyInfoCard(title:'۱. دامنه این سیاست',body:'این سیاست درباره اطلاعاتی است که هنگام بازدید و استفاده از وب‌سایت و برنامه واحد‌یاب، ایجاد حساب، جست‌وجو، ثبت آگهی، ذخیره ملک‌ها و استفاده از امکانات ارتباطی در اختیار سامانه قرار می‌گیرد.'),
    const _VyInfoCard(title:'۲. اطلاعات حساب و پروفایل',body:'اطلاعاتی که برای ایجاد و مدیریت حساب ارائه می‌کنی، مانند شناسه حساب، اطلاعات تماس و مشخصات پروفایل، برای شناسایی حساب، ورود، مدیریت دسترسی و ارائه خدمات حساب کاربری پردازش می‌شود. اطلاعات ورود و رمز عبور نباید در آگهی یا محتوای عمومی منتشر شوند.'),
    const _VyInfoCard(title:'۳. اطلاعات آگهی و فایل‌های بارگذاری‌شده',body:'عنوان و توضیحات آگهی، نوع معامله و ملک، شهر و محله، متراژ، تعداد اتاق، قیمت و شرایط مالی، وضعیت انتشار و تصاویر یا فایل‌هایی که بارگذاری می‌کنی، برای ثبت، بررسی، مدیریت و نمایش آگهی استفاده می‌شوند. مسئولیت مجازبودن انتشار محتوا و صحت اطلاعات ثبت‌شده بر عهده ارسال‌کننده است.'),
    const _VyInfoCard(title:'۴. علاقه‌مندی‌ها و درخواست‌های ارتباطی',body:'فهرست ملک‌های ذخیره‌شده و درخواست‌هایی که برای تماس، بازدید یا پیگیری آگهی ثبت می‌کنی، برای نمایش سوابق و تسهیل ارتباط مرتبط با همان آگهی نگهداری و پردازش می‌شوند. این اطلاعات فقط در محدوده لازم برای ارائه قابلیت مربوط استفاده می‌شوند.'),
    const _VyInfoCard(title:'۵. اعلان‌ها و اطلاعات دستگاه',body:'برای نمایش اعلان‌های درون‌برنامه‌ای، وضعیت خوانده‌شدن اعلان‌ها و رویدادهای مرتبط با حساب یا آگهی پردازش می‌شود. اگر اعلان گوشی را فعال کنی، شناسه فنی لازم برای ثبت دستگاه و ارسال اعلان نیز ممکن است از طریق زیرساخت اعلان دریافت یا پردازش شود. می‌توانی مجوز اعلان را از تنظیمات دستگاه غیرفعال کنی.'),
    const _VyInfoCard(title:'۶. اطلاعات فنی و امنیتی',body:'اطلاعات فنی موردنیاز برای عملکرد برنامه، درخواست‌های ثبت‌شده، زمان و نتیجه عملیات، و گزارش‌های خطا ممکن است برای عیب‌یابی، جلوگیری از دسترسی غیرمجاز، حفظ پایداری و ارتقای امنیت پردازش شوند. این اطلاعات نباید برای هدفی نامرتبط با ارائه و حفاظت از خدمات استفاده شوند.'),
    const _VyInfoCard(title:'۷. اطلاعاتی که عمومی می‌شوند',body:'اطلاعاتی از آگهی که برای معرفی ملک لازم است، مانند عنوان، توضیحات، موقعیت تقریبی اعلام‌شده، ویژگی‌ها، قیمت و تصاویر انتخاب‌شده، ممکن است برای بازدیدکنندگان نمایش داده شود. پیش از انتشار، متن و تصاویر را بررسی کن و اطلاعات حساس خود یا اشخاص دیگر را در محتوای عمومی قرار نده.'),
    const _VyInfoCard(title:'۸. زیرساخت‌ها و پردازش‌گران خدمات',body:'واحد‌یاب برای میزبانی داده‌ها، پایگاه داده و احراز هویت از زیرساخت Supabase و برای ارسال اعلان گوشی از زیرساخت Firebase استفاده می‌کند. اطلاعات فقط در حد نیاز فنی و عملیاتی این خدمات پردازش می‌شود. ارائه‌دهندگان زیرساخت ممکن است داده‌ها را مطابق شرایط و سیاست‌های خود و تنظیمات سرویس نگهداری یا پردازش کنند.'),
    const _VyInfoCard(title:'۹. دسترسی، اصلاح و درخواست حذف',body:'اطلاعات حساب و آگهی را تا حدی که امکانات سامانه اجازه می‌دهد از بخش‌های مربوط مدیریت و اصلاح کن. برای درخواست بررسی، اصلاح یا حذف اطلاعات شخصی، از مرکز پشتیبانی رسمی استفاده کن. ممکن است برای جلوگیری از افشای اطلاعات به شخص غیرمجاز، احراز هویت درخواست‌کننده لازم باشد. برخی سوابق ممکن است در صورت وجود الزام قانونی یا ضرورت رسیدگی به اختلاف، تا پایان آن ضرورت نگهداری شوند.'),
    const _VyInfoCard(title:'۱۰. حفاظت از اطلاعات',body:'برای کاهش خطر دسترسی غیرمجاز، از سازوکارهای احراز هویت، کنترل دسترسی و ارتباطات امن زیرساخت استفاده می‌شود. با این حال، هیچ روش انتقال یا نگهداری اطلاعات در اینترنت مصونیت مطلق ندارد. رمز عبور و کدهای ورود را محرمانه نگه دار و در صورت مشاهده فعالیت مشکوک، موضوع را سریعاً گزارش کن.'),
    const _VyInfoCard(title:'۱۱. اطلاعات اشخاص ثالث',body:'اگر اطلاعات تماس، تصویر، نشانی یا مدرک شخص دیگری را در آگهی یا درخواست بارگذاری می‌کنی، باید مجوز و مبنای قانونی لازم برای ارائه و انتشار آن را داشته باشی. اطلاعات دیگران را بیش از نیاز و بدون مجوز منتشر نکن.'),
    const _VyInfoCard(title:'۱۲. تغییرات سیاست و راه ارتباطی',body:'با اضافه‌شدن قابلیت‌ها، تغییر زیرساخت یا تغییر الزامات قانونی، این سیاست ممکن است اصلاح شود. نسخه جاری از داخل برنامه و از طریق وب‌سایت واحد‌یاب در دسترس خواهد بود. برای پرسش یا درخواست مرتبط با حریم خصوصی از مرکز پشتیبانی استفاده کن.'),
    const _VyInfoCard(title:'یادآوری مهم',body:'این متن بر اساس قابلیت‌ها و زیرساخت‌های شناخته‌شده واحد‌یاب تنظیم شده است. جزئیات مدت نگهداری داده‌ها و رویه‌های داخلی حذف یا پاسخ‌گویی باید مطابق تنظیمات عملیاتی واقعی سامانه اجرا و در صورت تغییر به‌روزرسانی شود.',icon:Icons.info_outline_rounded),
  ]));
}

class VyPushSettingsTile extends StatefulWidget {
  const VyPushSettingsTile({super.key});
  @override State<VyPushSettingsTile> createState()=>_VyPushSettingsTileState();
}
class _VyPushSettingsTileState extends State<VyPushSettingsTile> {
  bool enabled=false;
  bool loading=true;
  @override void initState(){super.initState();_load();}
  Future<void> _load() async {
    if(VyPushNotifications.isConfigured && db.auth.currentUser!=null){
      try{enabled=await VyPushNotifications.notificationsEnabled();}catch(_){}
    }
    if(mounted)setState(()=>loading=false);
  }
  Future<void> _change(bool value) async {
    if(loading)return;
    setState(()=>loading=true);
    try{
      if(value){
        if(db.auth.currentUser==null){if(mounted)vyLogin(context);return;}
        final granted=await VyPushNotifications.requestPermissionAndRegister();
        if(!granted && mounted)vyToast(context,'مجوز اعلان‌ها فعال نشد. تنظیمات اعلان برنامه را در گوشی بررسی کن.');
        enabled=granted;
      }else{
        await VyPushNotifications.unregisterCurrentDevice();
        enabled=false;
      }
    }catch(e){if(mounted)vyToast(context,vyFriendlyError(e,action:'تنظیم اعلان‌ها'));}
    finally{if(mounted)setState(()=>loading=false);}
  }
  @override Widget build(BuildContext context){
    final configured=VyPushNotifications.isConfigured;
    return Card(
      child:SwitchListTile(
        secondary:Icon(Icons.notifications_active_outlined,color:configured?cGreen:Colors.black38),
        title:const Text('اعلان‌های گوشی',style:TextStyle(fontWeight:FontWeight.w800)),
        subtitle:Text(!configured?'زیرساخت Firebase هنوز برای نسخه اندروید پیکربندی نشده است.':db.auth.currentUser==null?'برای فعال‌سازی ابتدا وارد حساب شو.':enabled?'اعلان‌های واحد‌یاب روی این دستگاه فعال است.':'دریافت اعلان‌ها روی این دستگاه غیرفعال است.'),
        value:enabled,
        onChanged:!configured||loading?null:_change,
      ),
    );
  }
}

class _SettingTile extends StatelessWidget{const _SettingTile({required this.icon,required this.title,required this.body});final IconData icon;final String title,body;@override Widget build(BuildContext c)=>Card(child:ListTile(leading:Icon(icon,color:cGreen),title:Text(title),trailing:const Icon(Icons.chevron_left),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>VyPage(title:title,child:SingleChildScrollView(padding:const EdgeInsets.all(20),child:Text(body,style:const TextStyle(height:2))))))));}

class _SettingsLinks extends StatelessWidget{const _SettingsLinks();@override Widget build(BuildContext c)=>_SettingTile(icon:Icons.settings,title:'تنظیمات و راهنما',body:'قوانین، سؤالات متداول و پشتیبانی واحد‌یاب.');}
).hasMatch(id)){
      Navigator.push(context,MaterialPageRoute(builder:(_)=>ListingDetailScreen(id:id)));
    }else if(source=='account_verification'){
      Navigator.push(context,MaterialPageRoute(builder:(_)=>const AccountScreen()));
    }
  }
  @override Widget build(BuildContext context){
    final user=db.auth.currentUser;
    if(user==null)return VyPage(title:'اعلان‌ها',child:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
      const Icon(Icons.notifications_off_outlined,size:54,color:cGreen),
      const SizedBox(height:12),const Text('برای مشاهده اعلان‌های خود وارد حساب شو.'),
      const SizedBox(height:12),FilledButton(onPressed:()=>vyLogin(context),child:const Text('ورود به حساب')),
    ])));
    final stream=db.from('account_notifications').stream(primaryKey:['id']).eq('user_id',user.id).order('created_at',ascending:false);
    return VyPage(title:'مرکز اعلان‌ها',actions:[
      IconButton(tooltip:'خواندن همه',onPressed:markingAll?null:markAllRead,icon:markingAll?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.done_all_rounded,color:cGreen)),
    ],child:StreamBuilder<List<Map<String,dynamic>>>(
      stream:stream,
      builder:(context,snapshot){
        if(snapshot.hasError)return Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
          const Icon(Icons.cloud_off_outlined,size:42,color:cGreen),const SizedBox(height:10),
          Text(vyFriendlyError(snapshot.error!,action:'دریافت اعلان‌ها'),textAlign:TextAlign.center),
          TextButton(onPressed:()=>setState((){}),child:const Text('تلاش دوباره')),
        ])));
        if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());
        final all=(snapshot.data??[]).where((x)=>!((x['source']?.toString()??'').startsWith('baladi_'))).toList();
        final unread=all.where((x)=>x['read_at']==null).length;
        final visible=all.where((x){
          if(filter=='خوانده‌نشده')return x['read_at']==null;
          if(filter=='آگهی‌ها'||filter=='امنیت'||filter=='پیام‌ها')return category(x)==filter;
          return true;
        }).toList();
        return Column(children:[
          Container(
            margin:const EdgeInsets.fromLTRB(16,10,16,12),padding:const EdgeInsets.all(16),
            decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF183D2D),Color(0xFF326448)],begin:Alignment.topRight,end:Alignment.bottomLeft),borderRadius:BorderRadius.circular(20)),
            child:Row(children:[
              Container(width:48,height:48,decoration:BoxDecoration(color:Colors.white.withValues(alpha:.13),borderRadius:BorderRadius.circular(15)),child:const Icon(Icons.notifications_active_outlined,color:Colors.white,size:26)),
              const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                const Text('همیشه در جریان باش',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:15)),
                const SizedBox(height:4),Text('${_vyFa(all.length.toString())} اعلان ثبت‌شده',style:TextStyle(color:Colors.white.withValues(alpha:.75),fontSize:11)),
              ])),
              Column(crossAxisAlignment:CrossAxisAlignment.end,children:[
                Text(_vyFa(unread.toString()),style:const TextStyle(color:Color(0xFFD7F5A2),fontWeight:FontWeight.w900,fontSize:24)),
                Text('خوانده‌نشده',style:TextStyle(color:Colors.white.withValues(alpha:.8),fontSize:10)),
              ]),
            ]),
          ),
          SizedBox(height:43,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:14),children:[
            for(final item in ['همه','خوانده‌نشده','آگهی‌ها','پیام‌ها','امنیت','حساب'])
              Padding(padding:const EdgeInsets.symmetric(horizontal:4),child:ChoiceChip(label:Text(item),selected:filter==item,onSelected:(_)=>setState(()=>filter=item),selectedColor:const Color(0xFFE6F2D7),labelStyle:TextStyle(color:filter==item?cGreen:Colors.black54,fontWeight:FontWeight.w700,fontSize:11),side:BorderSide(color:filter==item?cLime:cLine))),
          ])),
          const SizedBox(height:8),
          Expanded(child:visible.isEmpty?Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
            Icon(filter=='خوانده‌نشده'?Icons.mark_email_read_outlined:Icons.notifications_none_rounded,size:54,color:Colors.black26),
            const SizedBox(height:12),Text(filter=='خوانده‌نشده'?'اعلان خوانده‌نشده‌ای نداری.':'هنوز اعلانی در این بخش ثبت نشده.',style:const TextStyle(color:Colors.black54)),
          ])):RefreshIndicator(onRefresh:()async{setState((){});await Future<void>.delayed(const Duration(milliseconds:350));},child:ListView.separated(
            physics:const AlwaysScrollableScrollPhysics(),padding:const EdgeInsets.fromLTRB(14,4,14,24),
            itemCount:visible.length,separatorBuilder:(_,__)=>const SizedBox(height:9),
            itemBuilder:(context,index){
              final row=visible[index];final isUnread=row['read_at']==null;final color=colorFor(row);
              return Material(color:Colors.transparent,child:InkWell(borderRadius:BorderRadius.circular(17),onTap:()=>openNotification(row),child:Container(
                padding:const EdgeInsets.all(13),
                decoration:BoxDecoration(color:isUnread?const Color(0xFFF0F6E9):Colors.white,borderRadius:BorderRadius.circular(17),border:Border.all(color:isUnread?const Color(0xFFD8E8C9):cLine)),
                child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Container(width:43,height:43,decoration:BoxDecoration(color:color.withValues(alpha:.11),borderRadius:BorderRadius.circular(14)),child:Icon(iconFor(row),color:color,size:22)),
                  const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                    Row(children:[Expanded(child:Text(row['title']?.toString()??'اعلان واحد‌یاب',style:TextStyle(fontWeight:isUnread?FontWeight.w900:FontWeight.w700,fontSize:13,color:const Color(0xFF202820)))),if(isUnread)Container(width:8,height:8,decoration:const BoxDecoration(color:Color(0xFFE34D59),shape:BoxShape.circle))]),
                    const SizedBox(height:5),Text(row['body']?.toString()??'',style:const TextStyle(color:Colors.black54,fontSize:11,height:1.7)),
                    const SizedBox(height:8),Row(children:[
                      Text(category(row),style:TextStyle(color:color,fontSize:10,fontWeight:FontWeight.w700)),
                      const SizedBox(width:8),const Icon(Icons.circle,size:3,color:Colors.black26),const SizedBox(width:8),
                      Text(_vyNotificationDate(row['created_at']),style:const TextStyle(color:Colors.black38,fontSize:10)),
                    ]),
                  ])),
                  if(isUnread)const Padding(padding:EdgeInsets.only(top:3),child:Icon(Icons.circle_notifications_outlined,size:17,color:cGreen)),
                ]),
              )));
            },
          ))),
        ]);
      },
    ));
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => VyPage(
    title: 'راهنما و اطلاعات',
    child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF173B2B), Color(0xFF326449)], begin: Alignment.topRight, end: Alignment.bottomLeft),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const VyLogo(),
            const SizedBox(height: 12),
            const Text('همراه مطمئن تو در مسیر انتخاب ملک', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 7),
            Text('راهنمای استفاده، قوانین و راه‌های ارتباط با واحد‌یاب؛ همه در یک‌جا.', style: TextStyle(color: Colors.white.withValues(alpha:.78), height:1.8, fontSize:12)),
          ]),
        ),
        const SizedBox(height: 18),
        const VyPushSettingsTile(),
        const SizedBox(height: 12),
        const _GuideSectionLabel(title:'آشنایی با واحد‌یاب',subtitle:'با پلتفرم و مسیر استفاده از آن آشنا شو.'),
        _GuideTile(icon:Icons.apartment_rounded,title:'درباره ما',subtitle:'نگاه، هدف و امکانات واحد‌یاب',color:const Color(0xFF2F8054),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VyAboutPage()))),
        const SizedBox(height:9),
        const _GuideSectionLabel(title:'راهنما و قوانین',subtitle:'پاسخ پرسش‌ها و حقوق و مسئولیت کاربران.'),
        _GuideTile(icon:Icons.menu_book_rounded,title:'شرایط و قوانین',subtitle:'ضوابط حساب کاربری، آگهی‌ها و استفاده از خدمات',color:const Color(0xFF5779A6),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VyTermsPage()))),
        const SizedBox(height:9),
        _GuideTile(icon:Icons.quiz_rounded,title:'سؤالات متداول',subtitle:'پاسخ سریع به پرسش‌های پرتکرار کاربران',color:const Color(0xFF9A7838),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VyFaqPage()))),
        const SizedBox(height:9),
        const _GuideSectionLabel(title:'ارتباط و حریم خصوصی',subtitle:'برای پیگیری و حفظ امنیت اطلاعات.'),
        _GuideTile(icon:Icons.support_agent_rounded,title:'مرکز تماس و پشتیبانی',subtitle:'راه‌های پیگیری و ارسال درخواست پشتیبانی',color:const Color(0xFF397E87),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VySupportPage()))),
        const SizedBox(height:9),
        _GuideTile(icon:Icons.shield_moon_rounded,title:'حریم خصوصی',subtitle:'نحوه استفاده و حفاظت از اطلاعات کاربران',color:const Color(0xFF7864A0),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VyPrivacyPage()))),
        const SizedBox(height:18),
        Center(child:Text('واحد‌یاب · خانه‌ای برای هر تصمیم',style:TextStyle(color:Colors.black38,fontSize:10,fontWeight:FontWeight.w600))),
      ],
    ),
  );
}

class _GuideSectionLabel extends StatelessWidget {
  const _GuideSectionLabel({required this.title,required this.subtitle});
  final String title,subtitle;
  @override Widget build(BuildContext c)=>Padding(padding:const EdgeInsets.fromLTRB(3,10,3,11),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w900,color:cGreen)),
    const SizedBox(height:3),Text(subtitle,style:const TextStyle(fontSize:10,color:Colors.black45)),
  ]));
}
class _GuideTile extends StatelessWidget {
  const _GuideTile({required this.icon,required this.title,required this.subtitle,required this.color,required this.onTap});
  final IconData icon;final String title,subtitle;final Color color;final VoidCallback onTap;
  @override Widget build(BuildContext c)=>Material(color:Colors.white,borderRadius:BorderRadius.circular(18),child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(18),child:Container(
    padding:const EdgeInsets.symmetric(horizontal:14,vertical:14),
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),border:Border.all(color:cLine)),
    child:Row(children:[
      Container(width:46,height:46,decoration:BoxDecoration(color:color.withValues(alpha:.10),borderRadius:BorderRadius.circular(15)),child:Icon(icon,color:color,size:23)),
      const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:13,color:Color(0xFF202820))),
        const SizedBox(height:4),Text(subtitle,style:const TextStyle(fontSize:10,color:Colors.black54)),
      ])),const Icon(Icons.arrow_back_ios_new_rounded,size:14,color:Colors.black38),
    ]),
  )));
}
class _VyInfoPage extends StatelessWidget {
  const _VyInfoPage({required this.title,required this.kicker,required this.icon,required this.child});
  final String title,kicker;final IconData icon;final Widget child;
  @override Widget build(BuildContext c)=>VyPage(title:title,child:ListView(padding:const EdgeInsets.fromLTRB(16,12,16,30),children:[
    Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF173B2B),Color(0xFF326449)],begin:Alignment.topRight,end:Alignment.bottomLeft),borderRadius:BorderRadius.circular(23)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Container(width:52,height:52,decoration:BoxDecoration(color:Colors.white.withValues(alpha:.13),borderRadius:BorderRadius.circular(16)),child:Icon(icon,color:cLime,size:27)),
      const SizedBox(height:14),Text(kicker,style:TextStyle(color:cLime,fontSize:10,fontWeight:FontWeight.w800)),
      const SizedBox(height:5),Text(title,style:const TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.w900)),
      const SizedBox(height:7),Text('اطلاعات رسمی و راهنمای استفاده از خدمات واحد‌یاب',style:TextStyle(color:Colors.white.withValues(alpha:.75),fontSize:11,height:1.8)),
    ]),
    const SizedBox(height:16),child,
  ]));
}
class _VyInfoCard extends StatelessWidget {
  const _VyInfoCard({required this.title,required this.body, this.icon=Icons.check_circle_outline_rounded});
  final String title,body;final IconData icon;
  @override Widget build(BuildContext c)=>Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(17),border:Border.all(color:cLine)),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Icon(icon,color:cGreen,size:20),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(title,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:13,color:cGreen)),
      const SizedBox(height:6),Text(body,style:const TextStyle(fontSize:11,height:1.9,color:Colors.black87)),
    ])),
  ]));
}
class VyAboutPage extends StatelessWidget {
  const VyAboutPage({super.key});
  @override Widget build(BuildContext c)=>_VyInfoPage(title:'درباره واحد‌یاب',kicker:'پیدا کردن ملک، با نگاه روشن‌تر',icon:Icons.apartment_rounded,child:Column(children:[
    const _VyInfoCard(title:'واحد‌یاب چیست؟',body:'واحد‌یاب بستری برای جست‌وجو و معرفی فرصت‌های ملکی در ایران است؛ فضایی برای دیدن گزینه‌ها، بررسی جزئیات و نزدیک‌تر شدن به تصمیمی آگاهانه.'),
    const _VyInfoCard(title:'شفافیت در اطلاعات',body:'جزئیات مهم ملک به شکلی منظم نمایش داده می‌شود تا بررسی و مقایسه گزینه‌ها ساده‌تر باشد.',icon:Icons.visibility_outlined),
    const _VyInfoCard(title:'جست‌وجوی هدفمند',body:'امکان محدودکردن نتایج بر اساس موقعیت، نوع ملک، شرایط معامله، بودجه و ویژگی‌های موردنیاز.',icon:Icons.travel_explore_rounded),
    const _VyInfoCard(title:'ارتباط مؤثر',body:'واحد‌یاب مسیر آشنایی متقاضیان، مالکان و فعالان حوزه املاک را ساده‌تر می‌کند.',icon:Icons.handshake_outlined),
    const _VyInfoCard(title:'توجه به اعتماد',body:'فرآیند بررسی و مدیریت آگهی‌ها برای ایجاد تجربه‌ای منظم‌تر طراحی شده است. نمایش آگهی به‌تنهایی تضمین مالکیت یا اصالت مدارک نیست.',icon:Icons.verified_user_outlined),
    const _VyInfoCard(title:'از جست‌وجو تا انتخاب',body:'نیازت را مشخص کن، گزینه‌ها را بررسی کن، با آگهی‌دهنده ارتباط بگیر و پیش از هر تصمیم مالی یا حقوقی، مدارک و شرایط را مستقلاً بررسی کن.',icon:Icons.route_rounded),
  ]));
}
class VyTermsPage extends StatelessWidget {
  const VyTermsPage({super.key});
  @override Widget build(BuildContext c)=>_VyInfoPage(title:'شرایط و قوانین',kicker:'شفافیت، اعتماد و مسئولیت‌پذیری',icon:Icons.gavel_rounded,child:Column(children:[
    const _VyInfoCard(title:'۱. پذیرش و دامنه قوانین',body:'ایجاد حساب، ثبت آگهی، ارسال درخواست تماس یا استفاده از امکانات واحد‌یاب به معنای پذیرش شرایط استفاده است. این ضوابط برای بازدیدکنندگان، کاربران عادی، آگهی‌دهندگان، مشاوران و آژانس‌ها لازم‌الرعایه است.'),
    const _VyInfoCard(title:'۲. حساب کاربری و اطلاعات',body:'اطلاعات هویتی و راه‌های ارتباطی باید صحیح و به‌روز باشند. هر کاربر مسئول حفظ محرمانگی رمز عبور و فعالیت‌های حساب خود است. ایجاد حساب جعلی یا استفاده از هویت دیگران مجاز نیست.'),
    const _VyInfoCard(title:'۳. ثبت و انتشار آگهی',body:'ثبت‌کننده باید مالک، نماینده قانونی مالک یا دارای اختیار معتبر برای معرفی ملک باشد. عنوان، قیمت، موقعیت، تصاویر و وضعیت معامله باید واقعی و به‌روز باشند. آگهی تکراری، گمراه‌کننده یا فاقد اختیار معرفی مجاز نیست.'),
    const _VyInfoCard(title:'۴. صحت اطلاعات و مسئولیت کاربران',body:'مسئولیت صحت اطلاعات آگهی، مدارک، قیمت و ادعاها بر عهده منتشرکننده است. کاربران باید پیش از تصمیم مالی یا حقوقی، اطلاعات ملک و هویت طرف مقابل را مستقلاً بررسی کنند. نمایش آگهی به معنای تأیید مالکیت یا اصالت اسناد نیست.'),
    const _VyInfoCard(title:'۵. ارتباط و مذاکره',body:'در تماس‌ها و مذاکرات، ادب، احترام و صداقت را رعایت کنید. ارسال پیام مزاحم، تهدید، توهین یا انتشار اطلاعات دیگران بدون رضایت آن‌ها ممنوع است.'),
    const _VyInfoCard(title:'۶. هزینه‌ها و پرداخت‌ها',body:'اگر خدمتی هزینه داشته باشد، مبلغ و شرایط آن باید پیش از پرداخت روشن باشد. پرداخت فقط از مسیرهای رسمی اعلام‌شده برای همان خدمت انجام شود. برای تضمین معامله یا آزادسازی ملک به حساب اشخاص ناشناس وجه واریز نکنید.'),
    const _VyInfoCard(title:'۷. حریم خصوصی و امنیت',body:'اطلاعات ورود و رمز عبور خود را محرمانه نگه دارید. اطلاعات شخصی دیگران را بدون مجوز جمع‌آوری یا منتشر نکنید. پردازش اطلاعات کاربران باید متناسب با ارائه خدمت و الزامات امنیتی باشد.'),
    const _VyInfoCard(title:'۸. رفتارهای غیرمجاز',body:'جعل هویت، ارائه اطلاعات خلاف واقع، دسترسی غیرمجاز، ارسال بدافزار و هرزنامه، نقض حقوق اشخاص و استفاده غیرقانونی از خدمات ممنوع است.'),
    const _VyInfoCard(title:'۹. حدود خدمات واحد‌یاب',body:'واحد‌یاب بستری برای معرفی و جست‌وجوی فرصت‌های ملکی و تسهیل ارتباط کاربران است. بازدید، مذاکره، بررسی اسناد، پرداخت و انعقاد قرارداد بر عهده طرفین معامله است.'),
    const _VyInfoCard(title:'۱۰. تغییر قوانین و ارتباط',body:'با توسعه خدمات یا تغییر الزامات فنی و قانونی، شرایط ممکن است بازبینی شود. نسخه به‌روز از طریق وب‌سایت واحد‌یاب در دسترس خواهد بود.'),
  ]));
}
class VyFaqPage extends StatefulWidget {const VyFaqPage({super.key});@override State<VyFaqPage> createState()=>_VyFaqPageState();}
class _VyFaqPageState extends State<VyFaqPage>{
  String query='';String category='همه';
  static const items=[
    ('شروع','واحد‌یاب چیست؟','واحد‌یاب بستری برای جست‌وجو و معرفی فرصت‌های ملکی در ایران است. کاربران می‌توانند آگهی‌های خرید، فروش، رهن و اجاره را بررسی و با آگهی‌دهنده ارتباط برقرار کنند.'),
    ('شروع','برای دیدن آگهی‌ها باید حساب بسازم؟','برای مشاهده و جست‌وجوی عمومی معمولاً نیازی به ورود نیست؛ اما ثبت آگهی، علاقه‌مندی‌ها و ارسال درخواست تماس به حساب کاربری نیاز دارند.'),
    ('جست‌وجو','چطور ملک موردنظرم را پیدا کنم؟','در صفحه جست‌وجو، استان، شهر، نوع معامله، نوع ملک، بازه قیمت و متراژ را متناسب با نیازت تنظیم کن.'),
    ('جست‌وجو','چرا جست‌وجو نتیجه‌ای نشان نمی‌دهد؟','ممکن است در محدوده انتخابی آگهی فعالی وجود نداشته باشد یا فیلترها بیش از حد محدودکننده باشند. محدوده و بازه قیمت را گسترش بده.'),
    ('آگهی','چه کسانی می‌توانند آگهی ثبت کنند؟','مالک، نماینده قانونی مالک یا شخصی که اختیار معتبر برای معرفی ملک دارد می‌تواند آگهی ثبت کند.'),
    ('آگهی','بعد از ارسال آگهی چه اتفاقی می‌افتد؟','آگهی ممکن است برای بررسی اطلاعات و رعایت ضوابط در صف بررسی قرار بگیرد. وضعیت آن را از حساب کاربری پیگیری کن.'),
    ('آگهی','چرا آگهی من در جست‌وجو دیده نمی‌شود؟','ممکن است هنوز بررسی یا منتشر نشده باشد، وضعیت آن تغییر کرده باشد یا با فیلترهای انتخابی مطابقت نداشته باشد.'),
    ('حساب','اگر رمز عبورم را فراموش کنم چه کنم؟','از گزینه بازیابی رمز در صفحه ورود استفاده کن و دستورالعمل ارسال‌شده به راه ارتباطی ثبت‌شده را دنبال کن.'),
    ('حساب','چطور اطلاعات پروفایلم را تغییر دهم؟','وارد حساب شو و بخش اطلاعات حساب یا پروفایل را بررسی کن. فقط اطلاعات صحیح و متعلق به خودت را ثبت کن.'),
    ('مشاوران','نشان تأیید مشاور به چه معناست؟','این نشان بیانگر بررسی مورد مشخص‌شده توسط سامانه است و جایگزین استعلام رسمی مجوز یا بررسی هویت در زمان معامله نیست.'),
    ('امنیت','آیا آگهی‌ها از نظر مالکیت کاملاً تأیید شده‌اند؟','خیر. نمایش آگهی به معنی تأیید مالکیت یا اصالت اسناد نیست. مدارک و هویت طرف مقابل را پیش از پرداخت یا توافق مستقلاً بررسی کن.'),
    ('امنیت','قبل از پرداخت بیعانه چه کنم؟','هویت و اختیار طرف مقابل، اسناد و وضعیت حقوقی ملک و شرایط قرارداد را بررسی کن. بدون قرارداد روشن وجهی واریز نکن.'),
  ];
  @override Widget build(BuildContext c){
    final filtered=items.where((x)=>(category=='همه'||x.$1==category)&&(query.isEmpty||x.$2.contains(query)||x.$3.contains(query))).toList();
    return _VyInfoPage(title:'سؤالات متداول',kicker:'پاسخ پرسش‌های پرتکرار',icon:Icons.quiz_rounded,child:Column(children:[
      TextField(onChanged:(v)=>setState(()=>query=v),decoration:InputDecoration(hintText:'جست‌وجو در پرسش‌ها...',prefixIcon:const Icon(Icons.search,color:cGreen),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:cLine)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:cLine)))),
      const SizedBox(height:11),
      SizedBox(height:40,child:ListView(scrollDirection:Axis.horizontal,children:[for(final x in ['همه','شروع','جست‌وجو','آگهی','حساب','مشاوران','امنیت'])Padding(padding:const EdgeInsetsDirectional.only(end:7),child:ChoiceChip(label:Text(x),selected:category==x,onSelected:(_)=>setState(()=>category=x),selectedColor:const Color(0xFFE7F1DA),labelStyle:TextStyle(fontSize:10,color:category==x?cGreen:Colors.black54,fontWeight:FontWeight.w700))))])),
      const SizedBox(height:12),
      for(final x in filtered)_VyFaqItem(question:x.$2,answer:x.$3),
      if(filtered.isEmpty)const Padding(padding:EdgeInsets.all(24),child:Text('پرسشی با این عبارت پیدا نشد.',style:TextStyle(color:Colors.black54))),
    ]));
  }
}
class _VyFaqItem extends StatefulWidget {const _VyFaqItem({required this.question,required this.answer});final String question,answer;@override State<_VyFaqItem> createState()=>_VyFaqItemState();}
class _VyFaqItemState extends State<_VyFaqItem>{
  bool expanded=false;
  @override Widget build(BuildContext c)=>Container(margin:const EdgeInsets.only(bottom:8),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(15),border:Border.all(color:cLine)),child:Theme(data:Theme.of(c).copyWith(dividerColor:Colors.transparent),child:ExpansionTile(
    onExpansionChanged:(v)=>setState(()=>expanded=v),tilePadding:const EdgeInsets.symmetric(horizontal:14,vertical:2),childrenPadding:const EdgeInsets.fromLTRB(14,0,14,15),
    title:Text(widget.question,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800,height:1.7,color:Color(0xFF26342A))),
    trailing:Icon(expanded?Icons.remove_circle_outline:Icons.add_circle_outline,color:cGreen,size:20),
    children:[Align(alignment:Alignment.centerRight,child:Text(widget.answer,style:const TextStyle(fontSize:11,height:1.9,color:Colors.black87)))],
  )));
}
class VySupportPage extends StatelessWidget {
  const VySupportPage({super.key});
  static const _supportUrl = 'https://alishams.ir/contact-center.html';
  Future<void> _openSupport(BuildContext context) async {
    final opened = await launchUrl(Uri.parse(_supportUrl), mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) vyToast(context, 'باز کردن مرکز پشتیبانی ممکن نشد. دوباره تلاش کن.');
  }
  @override Widget build(BuildContext c)=>_VyInfoPage(title:'مرکز تماس و پشتیبانی',kicker:'پشتیبانی رسمی واحد‌یاب',icon:Icons.support_agent_rounded,child:Column(children:[
    Container(width:double.infinity,padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:const Color(0xFFEFF5E9),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFDCE9D2))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Row(children:[Icon(Icons.forum_rounded,color:cGreen,size:23),SizedBox(width:9),Expanded(child:Text('ارتباط مستقیم با مرکز پشتیبانی',style:TextStyle(color:cGreen,fontWeight:FontWeight.w900,fontSize:14)))]),
      const SizedBox(height:8),
      const Text('برای ثبت درخواست، ادامه گفت‌وگو و پیگیری پاسخ‌ها، وارد مرکز پشتیبانی رسمی علی شمس شو. مکاتباتت را در همان صفحه دنبال کن.',style:TextStyle(fontSize:11,height:1.9,color:Colors.black87)),
      const SizedBox(height:14),
      SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>_openSupport(c),icon:const Icon(Icons.open_in_new_rounded,size:18),label:const Text('ورود به مرکز پشتیبانی'),style:FilledButton.styleFrom(backgroundColor:cGreen,foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(vertical:13),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(13))))),
    ])),
    const SizedBox(height:12),
    const _VyInfoCard(title:'پیش از ارسال درخواست',body:'موضوع درخواست را روشن انتخاب کن و شرح مشکل را مرحله‌به‌مرحله بنویس. اگر مشکل به آگهی مربوط است، شناسه یا عنوان آگهی را هم ذکر کن.',icon:Icons.lightbulb_outline_rounded),
    const _VyInfoCard(title:'پیگیری مکاتبه',body:'در مرکز پشتیبانی می‌توانی گفت‌وگوی ثبت‌شده را باز کنی و پاسخ‌ها را در همان مکاتبه دنبال کنی. اگر درخواست را بدون حساب ثبت کرده‌ای، اطلاعات پیگیری نمایش‌داده‌شده هنگام ثبت را نگه دار.',icon:Icons.history_rounded),
    const _VyInfoCard(title:'امنیت اطلاعات',body:'رمز عبور، کد یک‌بارمصرف، اطلاعات کامل کارت بانکی یا مدارک غیرمرتبط را در پیام پشتیبانی ارسال نکن. فقط اطلاعات لازم برای بررسی درخواست را ارائه بده.',icon:Icons.shield_outlined),
  ]));
}
class VyPrivacyPage extends StatelessWidget {
  const VyPrivacyPage({super.key});
  @override Widget build(BuildContext c)=>_VyInfoPage(title:'حریم خصوصی',kicker:'سیاست حفاظت از اطلاعات کاربران',icon:Icons.shield_moon_rounded,child:Column(children:[
    const _VyInfoCard(title:'۱. دامنه این سیاست',body:'این سیاست درباره اطلاعاتی است که هنگام بازدید و استفاده از وب‌سایت و برنامه واحد‌یاب، ایجاد حساب، جست‌وجو، ثبت آگهی، ذخیره ملک‌ها و استفاده از امکانات ارتباطی در اختیار سامانه قرار می‌گیرد.'),
    const _VyInfoCard(title:'۲. اطلاعات حساب و پروفایل',body:'اطلاعاتی که برای ایجاد و مدیریت حساب ارائه می‌کنی، مانند شناسه حساب، اطلاعات تماس و مشخصات پروفایل، برای شناسایی حساب، ورود، مدیریت دسترسی و ارائه خدمات حساب کاربری پردازش می‌شود. اطلاعات ورود و رمز عبور نباید در آگهی یا محتوای عمومی منتشر شوند.'),
    const _VyInfoCard(title:'۳. اطلاعات آگهی و فایل‌های بارگذاری‌شده',body:'عنوان و توضیحات آگهی، نوع معامله و ملک، شهر و محله، متراژ، تعداد اتاق، قیمت و شرایط مالی، وضعیت انتشار و تصاویر یا فایل‌هایی که بارگذاری می‌کنی، برای ثبت، بررسی، مدیریت و نمایش آگهی استفاده می‌شوند. مسئولیت مجازبودن انتشار محتوا و صحت اطلاعات ثبت‌شده بر عهده ارسال‌کننده است.'),
    const _VyInfoCard(title:'۴. علاقه‌مندی‌ها و درخواست‌های ارتباطی',body:'فهرست ملک‌های ذخیره‌شده و درخواست‌هایی که برای تماس، بازدید یا پیگیری آگهی ثبت می‌کنی، برای نمایش سوابق و تسهیل ارتباط مرتبط با همان آگهی نگهداری و پردازش می‌شوند. این اطلاعات فقط در محدوده لازم برای ارائه قابلیت مربوط استفاده می‌شوند.'),
    const _VyInfoCard(title:'۵. اعلان‌ها و اطلاعات دستگاه',body:'برای نمایش اعلان‌های درون‌برنامه‌ای، وضعیت خوانده‌شدن اعلان‌ها و رویدادهای مرتبط با حساب یا آگهی پردازش می‌شود. اگر اعلان گوشی را فعال کنی، شناسه فنی لازم برای ثبت دستگاه و ارسال اعلان نیز ممکن است از طریق زیرساخت اعلان دریافت یا پردازش شود. می‌توانی مجوز اعلان را از تنظیمات دستگاه غیرفعال کنی.'),
    const _VyInfoCard(title:'۶. اطلاعات فنی و امنیتی',body:'اطلاعات فنی موردنیاز برای عملکرد برنامه، درخواست‌های ثبت‌شده، زمان و نتیجه عملیات، و گزارش‌های خطا ممکن است برای عیب‌یابی، جلوگیری از دسترسی غیرمجاز، حفظ پایداری و ارتقای امنیت پردازش شوند. این اطلاعات نباید برای هدفی نامرتبط با ارائه و حفاظت از خدمات استفاده شوند.'),
    const _VyInfoCard(title:'۷. اطلاعاتی که عمومی می‌شوند',body:'اطلاعاتی از آگهی که برای معرفی ملک لازم است، مانند عنوان، توضیحات، موقعیت تقریبی اعلام‌شده، ویژگی‌ها، قیمت و تصاویر انتخاب‌شده، ممکن است برای بازدیدکنندگان نمایش داده شود. پیش از انتشار، متن و تصاویر را بررسی کن و اطلاعات حساس خود یا اشخاص دیگر را در محتوای عمومی قرار نده.'),
    const _VyInfoCard(title:'۸. زیرساخت‌ها و پردازش‌گران خدمات',body:'واحد‌یاب برای میزبانی داده‌ها، پایگاه داده و احراز هویت از زیرساخت Supabase و برای ارسال اعلان گوشی از زیرساخت Firebase استفاده می‌کند. اطلاعات فقط در حد نیاز فنی و عملیاتی این خدمات پردازش می‌شود. ارائه‌دهندگان زیرساخت ممکن است داده‌ها را مطابق شرایط و سیاست‌های خود و تنظیمات سرویس نگهداری یا پردازش کنند.'),
    const _VyInfoCard(title:'۹. دسترسی، اصلاح و درخواست حذف',body:'اطلاعات حساب و آگهی را تا حدی که امکانات سامانه اجازه می‌دهد از بخش‌های مربوط مدیریت و اصلاح کن. برای درخواست بررسی، اصلاح یا حذف اطلاعات شخصی، از مرکز پشتیبانی رسمی استفاده کن. ممکن است برای جلوگیری از افشای اطلاعات به شخص غیرمجاز، احراز هویت درخواست‌کننده لازم باشد. برخی سوابق ممکن است در صورت وجود الزام قانونی یا ضرورت رسیدگی به اختلاف، تا پایان آن ضرورت نگهداری شوند.'),
    const _VyInfoCard(title:'۱۰. حفاظت از اطلاعات',body:'برای کاهش خطر دسترسی غیرمجاز، از سازوکارهای احراز هویت، کنترل دسترسی و ارتباطات امن زیرساخت استفاده می‌شود. با این حال، هیچ روش انتقال یا نگهداری اطلاعات در اینترنت مصونیت مطلق ندارد. رمز عبور و کدهای ورود را محرمانه نگه دار و در صورت مشاهده فعالیت مشکوک، موضوع را سریعاً گزارش کن.'),
    const _VyInfoCard(title:'۱۱. اطلاعات اشخاص ثالث',body:'اگر اطلاعات تماس، تصویر، نشانی یا مدرک شخص دیگری را در آگهی یا درخواست بارگذاری می‌کنی، باید مجوز و مبنای قانونی لازم برای ارائه و انتشار آن را داشته باشی. اطلاعات دیگران را بیش از نیاز و بدون مجوز منتشر نکن.'),
    const _VyInfoCard(title:'۱۲. تغییرات سیاست و راه ارتباطی',body:'با اضافه‌شدن قابلیت‌ها، تغییر زیرساخت یا تغییر الزامات قانونی، این سیاست ممکن است اصلاح شود. نسخه جاری از داخل برنامه و از طریق وب‌سایت واحد‌یاب در دسترس خواهد بود. برای پرسش یا درخواست مرتبط با حریم خصوصی از مرکز پشتیبانی استفاده کن.'),
    const _VyInfoCard(title:'یادآوری مهم',body:'این متن بر اساس قابلیت‌ها و زیرساخت‌های شناخته‌شده واحد‌یاب تنظیم شده است. جزئیات مدت نگهداری داده‌ها و رویه‌های داخلی حذف یا پاسخ‌گویی باید مطابق تنظیمات عملیاتی واقعی سامانه اجرا و در صورت تغییر به‌روزرسانی شود.',icon:Icons.info_outline_rounded),
  ]));
}

class VyPushSettingsTile extends StatefulWidget {
  const VyPushSettingsTile({super.key});
  @override State<VyPushSettingsTile> createState()=>_VyPushSettingsTileState();
}
class _VyPushSettingsTileState extends State<VyPushSettingsTile> {
  bool enabled=false;
  bool loading=true;
  @override void initState(){super.initState();_load();}
  Future<void> _load() async {
    if(VyPushNotifications.isConfigured && db.auth.currentUser!=null){
      try{enabled=await VyPushNotifications.notificationsEnabled();}catch(_){}
    }
    if(mounted)setState(()=>loading=false);
  }
  Future<void> _change(bool value) async {
    if(loading)return;
    setState(()=>loading=true);
    try{
      if(value){
        if(db.auth.currentUser==null){if(mounted)vyLogin(context);return;}
        final granted=await VyPushNotifications.requestPermissionAndRegister();
        if(!granted && mounted)vyToast(context,'مجوز اعلان‌ها فعال نشد. تنظیمات اعلان برنامه را در گوشی بررسی کن.');
        enabled=granted;
      }else{
        await VyPushNotifications.unregisterCurrentDevice();
        enabled=false;
      }
    }catch(e){if(mounted)vyToast(context,vyFriendlyError(e,action:'تنظیم اعلان‌ها'));}
    finally{if(mounted)setState(()=>loading=false);}
  }
  @override Widget build(BuildContext context){
    final configured=VyPushNotifications.isConfigured;
    return Card(
      child:SwitchListTile(
        secondary:Icon(Icons.notifications_active_outlined,color:configured?cGreen:Colors.black38),
        title:const Text('اعلان‌های گوشی',style:TextStyle(fontWeight:FontWeight.w800)),
        subtitle:Text(!configured?'زیرساخت Firebase هنوز برای نسخه اندروید پیکربندی نشده است.':db.auth.currentUser==null?'برای فعال‌سازی ابتدا وارد حساب شو.':enabled?'اعلان‌های واحد‌یاب روی این دستگاه فعال است.':'دریافت اعلان‌ها روی این دستگاه غیرفعال است.'),
        value:enabled,
        onChanged:!configured||loading?null:_change,
      ),
    );
  }
}

class _SettingTile extends StatelessWidget{const _SettingTile({required this.icon,required this.title,required this.body});final IconData icon;final String title,body;@override Widget build(BuildContext c)=>Card(child:ListTile(leading:Icon(icon,color:cGreen),title:Text(title),trailing:const Icon(Icons.chevron_left),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>VyPage(title:title,child:SingleChildScrollView(padding:const EdgeInsets.all(20),child:Text(body,style:const TextStyle(height:2))))))));}

class _SettingsLinks extends StatelessWidget{const _SettingsLinks();@override Widget build(BuildContext c)=>_SettingTile(icon:Icons.settings,title:'تنظیمات و راهنما',body:'قوانین، سؤالات متداول و پشتیبانی واحد‌یاب.');}
