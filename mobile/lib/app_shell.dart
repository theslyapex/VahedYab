import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_screen.dart';
import 'create_listing_screen.dart';

const cGreen = Color(0xFF244B35);
const cLime = Color(0xFFB6DF62);
const cBg = Color(0xFFF6F8F4);
const cLine = Color(0xFFE7ECE5);
const cBucket = 'vahedyab-property-media';
SupabaseClient get db => Supabase.instance.client;

class VahedYabShell extends StatefulWidget {
  const VahedYabShell({super.key});
  @override State<VahedYabShell> createState() => _VahedYabShellState();
}
class _VahedYabShellState extends State<VahedYabShell> {
  int index = 0;
  @override Widget build(BuildContext context) => Scaffold(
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
      Row(children:[const VyLogo(small:true),const SizedBox(width:10),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('واحد‌یاب',style:TextStyle(color:cGreen,fontWeight:FontWeight.w900,fontSize:20)),Text('خانه‌ای برای هر تصمیم',style:TextStyle(color:Colors.black54,fontSize:11))])),IconButton(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const NotificationsScreen())),icon:const Icon(Icons.notifications_none,color:cGreen))]),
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
      if(s.hasError)return Padding(padding:const EdgeInsets.all(24),child:Column(children:[const Icon(Icons.cloud_off_outlined),const SizedBox(height:8),Text('خطا در دریافت آگهی‌ها: '+s.error.toString(),textAlign:TextAlign.center),TextButton(onPressed:refresh,child:const Text('تلاش دوباره'))]));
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

class VyFavoriteButton extends StatefulWidget {const VyFavoriteButton({required this.id,super.key});final String id;@override State<VyFavoriteButton> createState()=>_VyFavoriteButtonState();}
class _VyFavoriteButtonState extends State<VyFavoriteButton>{
  bool saved=false;bool busy=false;
  @override void initState(){super.initState();check();}
  Future<void> check() async {final u=db.auth.currentUser;if(u==null)return;try{final r=await db.from('vahedyab_favorites').select('listing_id').eq('user_id',u.id).eq('listing_id',widget.id).maybeSingle();if(mounted)setState(()=>saved=r!=null);}catch(_){}}
  Future<void> toggle() async {final u=db.auth.currentUser;if(u==null){vyLogin(context);return;}setState(()=>busy=true);try{if(saved){await db.from('vahedyab_favorites').delete().eq('user_id',u.id).eq('listing_id',widget.id);}else{await db.from('vahedyab_favorites').upsert({'user_id':u.id,'listing_id':widget.id},onConflict:'user_id,listing_id',ignoreDuplicates:true);}if(mounted)setState(()=>saved=!saved);}catch(e){if(mounted)vyToast(context,'ذخیره علاقه‌مندی ناموفق بود: '+e.toString());}if(mounted)setState(()=>busy=false);}
  @override Widget build(BuildContext c)=>IconButton(onPressed:busy?null:toggle,icon:Icon(saved?Icons.favorite:Icons.favorite_border,color:saved?Colors.red:cGreen));
}

class SearchScreen extends StatefulWidget {const SearchScreen({super.key});@override State<SearchScreen> createState()=>_SearchScreenState();}
class _SearchScreenState extends State<SearchScreen>{
  final query=TextEditingController();final city=TextEditingController();String property='all';String transaction='all';late Future<List<Map<String,dynamic>>> future;
  @override void initState(){super.initState();future=search();}
  @override void dispose(){query.dispose();city.dispose();super.dispose();}
  Future<List<Map<String,dynamic>>> search() async {
    var q=db.from('vahedyab_listings').select('id,title,city,neighborhood,property_type,transaction_type,price_total,deposit_amount,rent_amount,area_sqm,bedrooms,status,published_at,vahedyab_listing_media(storage_path,is_cover,sort_order)').eq('status','published');
    if(city.text.trim().isNotEmpty)q=q.or('city.ilike.%'+city.text.trim()+'%,neighborhood.ilike.%'+city.text.trim()+'%');
    if(query.text.trim().isNotEmpty)q=q.ilike('title','%'+query.text.trim()+'%');
    if(property!='all')q=q.eq('property_type',property);
    if(transaction!='all')q=q.eq('transaction_type',transaction);
    final r=await q.order('published_at',ascending:false).limit(100);return List<Map<String,dynamic>>.from(r);
  }
  void apply()=>setState(()=>future=search());
  Future<void> filters() async {
    String p=property,t=transaction;
    final result=await showModalBottomSheet<List<String>>(context:context,isScrollControlled:true,builder:(ctx)=>StatefulBuilder(builder:(ctx,set)=>Padding(padding:const EdgeInsets.all(20),child:Column(mainAxisSize:MainAxisSize.min,children:[
      const Text('فیلتر آگهی‌ها',style:TextStyle(fontSize:19,fontWeight:FontWeight.w900)),
      DropdownButtonFormField<String>(value:t,decoration:const InputDecoration(labelText:'نوع معامله'),items:const[DropdownMenuItem(value:'all',child:Text('همه')),DropdownMenuItem(value:'sale',child:Text('فروش')),DropdownMenuItem(value:'rent',child:Text('اجاره')),DropdownMenuItem(value:'mortgage',child:Text('رهن کامل')),DropdownMenuItem(value:'mortgage_rent',child:Text('رهن و اجاره')),DropdownMenuItem(value:'exchange',child:Text('تهاتر'))],onChanged:(v)=>set(()=>t=v??'all')),
      DropdownButtonFormField<String>(value:p,decoration:const InputDecoration(labelText:'نوع ملک'),items:const[DropdownMenuItem(value:'all',child:Text('همه')),DropdownMenuItem(value:'apartment',child:Text('آپارتمان')),DropdownMenuItem(value:'house',child:Text('خانه')),DropdownMenuItem(value:'villa',child:Text('ویلا')),DropdownMenuItem(value:'land',child:Text('زمین')),DropdownMenuItem(value:'shop',child:Text('مغازه')),DropdownMenuItem(value:'office',child:Text('اداری'))],onChanged:(v)=>set(()=>p=v??'all')),
      const SizedBox(height:16),FilledButton(onPressed:()=>Navigator.pop(ctx,[t,p]),child:const SizedBox(width:double.infinity,child:Center(child:Text('اعمال فیلترها')))),
    ]))));
    if(result!=null)setState((){transaction=result[0];property=result[1];future=search();});
  }
  @override Widget build(BuildContext c)=>VyPage(title:'جست‌وجوی املاک',actions:[IconButton(onPressed:filters,icon:const Icon(Icons.tune))],child:Column(children:[
    Padding(padding:const EdgeInsets.all(14),child:Column(children:[
      TextField(controller:query,textInputAction:TextInputAction.search,onSubmitted:(_)=>apply(),decoration:InputDecoration(hintText:'عنوان آگهی را جست‌وجو کن',prefixIcon:const Icon(Icons.search),suffixIcon:IconButton(onPressed:apply,icon:const Icon(Icons.arrow_forward)))),
      const SizedBox(height:8),TextField(controller:city,textInputAction:TextInputAction.search,onSubmitted:(_)=>apply(),decoration:const InputDecoration(hintText:'شهر یا محله',prefixIcon:Icon(Icons.location_on_outlined))),
      Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:filters,icon:const Icon(Icons.filter_list),label:const Text('فیلتر نوع ملک و معامله'))),
    ])),
    Expanded(child:FutureBuilder<List<Map<String,dynamic>>>(future:future,builder:(c,s){
      if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
      if(s.hasError)return Center(child:Text('جست‌وجو ناموفق بود: '+s.error.toString()));
      final rows=s.data??[];if(rows.isEmpty)return const Center(child:Text('آگهی مطابق جست‌وجو پیدا نشد.'));
      return ListView.separated(padding:const EdgeInsets.all(14),itemCount:rows.length,separatorBuilder:(_,__)=>const SizedBox(height:10),itemBuilder:(_,i)=>VyListingCard(row:rows[i]));
    })),
  ]));
}

class FavoritesScreen extends StatefulWidget {const FavoritesScreen({super.key});@override State<FavoritesScreen> createState()=>_FavoritesScreenState();}
class _FavoritesScreenState extends State<FavoritesScreen>{
  late Future<List<Map<String,dynamic>>> future;
  @override void initState(){super.initState();future=load();}
  Future<List<Map<String,dynamic>>> load() async {final u=db.auth.currentUser;if(u==null)return[];final f=await db.from('vahedyab_favorites').select('listing_id').eq('user_id',u.id);final ids=List<Map<String,dynamic>>.from(f).map((x)=>x['listing_id'].toString()).toList();if(ids.isEmpty)return[];final r=await db.from('vahedyab_listings').select('id,title,city,neighborhood,property_type,transaction_type,price_total,deposit_amount,rent_amount,area_sqm,bedrooms,status,published_at,vahedyab_listing_media(storage_path,is_cover,sort_order)').inFilter('id',ids).eq('status','published');return List<Map<String,dynamic>>.from(r);}
  @override Widget build(BuildContext c)=>VyPage(title:'علاقه‌مندی‌ها',child:db.auth.currentUser==null?Center(child:FilledButton(onPressed:()=>vyLogin(c),child:const Text('برای مشاهده علاقه‌مندی‌ها وارد شو'))):FutureBuilder<List<Map<String,dynamic>>>(future:future,builder:(c,s){if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());if(s.hasError)return Center(child:Text('خطا: '+s.error.toString()));final rows=s.data??[];if(rows.isEmpty)return const Center(child:Text('هنوز آگهی ذخیره‌شده‌ای نداری.'));return ListView.separated(padding:const EdgeInsets.all(15),itemCount:rows.length,separatorBuilder:(_,__)=>const SizedBox(height:10),itemBuilder:(_,i)=>VyListingCard(row:rows[i]));}));
}

class ListingDetailScreen extends StatefulWidget {const ListingDetailScreen({required this.id,super.key});final String id;@override State<ListingDetailScreen> createState()=>_ListingDetailScreenState();}
class _ListingDetailScreenState extends State<ListingDetailScreen>{
  late Future<Map<String,dynamic>> future;
  @override void initState(){super.initState();future=load();}
  Future<Map<String,dynamic>> load() async {final r=await db.from('vahedyab_listings').select('*,vahedyab_listing_media(storage_path,media_type,is_cover,sort_order)').eq('id',widget.id).eq('status','published').single();return Map<String,dynamic>.from(r);}
  @override Widget build(BuildContext c)=>VyPage(title:'جزئیات آگهی',child:FutureBuilder<Map<String,dynamic>>(future:future,builder:(c,s){
    if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());if(s.hasError)return Center(child:Text('دریافت آگهی ناموفق بود: '+s.error.toString()));
    final x=s.data!;final media=(x['vahedyab_listing_media'] as List? ??[]).cast<Map<String,dynamic>>()..sort((a,b)=>(b['is_cover']==true?1:0).compareTo(a['is_cover']==true?1:0));
    final urls=media.map((m)=>db.storage.from(cBucket).getPublicUrl(m['storage_path'].toString())).toList();
    return ListView(padding:const EdgeInsets.only(bottom:25),children:[
      if(urls.isNotEmpty)SizedBox(height:260,child:PageView(children:urls.map((u)=>Image.network(u,fit:BoxFit.cover)).toList()))else const SizedBox(height:180,child:ColoredBox(color:Color(0xFFEAF0E5),child:Center(child:Icon(Icons.home_work_outlined,size:48,color:cGreen)))),
      Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(x['title']?.toString()??'آگهی ملک',style:const TextStyle(fontSize:22,fontWeight:FontWeight.w900)),
        const SizedBox(height:7),Text(vyLocation(x),style:const TextStyle(color:Colors.black54)),
        const SizedBox(height:14),Text(vyMoney(x['price_total']??x['deposit_amount']??x['rent_amount']),style:const TextStyle(color:cGreen,fontWeight:FontWeight.w900,fontSize:19)),
        const Divider(height:28),
        Wrap(spacing:8,runSpacing:8,children:[if(x['area_sqm']!=null)Chip(label:Text('متراژ: '+x['area_sqm'].toString())),if(x['bedrooms']!=null)Chip(label:Text('خواب: '+x['bedrooms'].toString())),if(x['building_year']!=null)Chip(label:Text('سال ساخت: '+x['building_year'].toString())),if(x['floor_number']!=null)Chip(label:Text('طبقه: '+x['floor_number'].toString()))]),
        const SizedBox(height:18),const Text('توضیحات ملک',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900)),const SizedBox(height:7),Text(x['description']?.toString().isNotEmpty==true?x['description'].toString():'توضیحی ثبت نشده است.',style:const TextStyle(height:1.9)),
        const SizedBox(height:18),const Text('امکانات',style:TextStyle(fontWeight:FontWeight.w900)),Wrap(spacing:7,children:((x['features'] as List?)??[]).map((v)=>Chip(label:Text(v.toString()))).toList()),
        const SizedBox(height:18),_VyInquiry(listingId:widget.id,ownerId:x['owner_id'].toString()),
        if(x['latitude']!=null&&x['longitude']!=null)Padding(padding:const EdgeInsets.only(top:10),child:OutlinedButton.icon(onPressed:()=>vyToast(c,'مختصات: '+x['latitude'].toString()+'، '+x['longitude'].toString()),icon:const Icon(Icons.location_on_outlined),label:const Text('مختصات ملک'))),
      ]))
    ]);
  }));
}

class _VyInquiry extends StatelessWidget {
  const _VyInquiry({required this.listingId,required this.ownerId});final String listingId,ownerId;
  @override Widget build(BuildContext c)=>FilledButton.icon(onPressed:()async{
    final u=db.auth.currentUser;if(u==null){vyLogin(c);return;}
    final n=TextEditingController(),p=TextEditingController(),m=TextEditingController();
    final ok=await showDialog<bool>(context:c,builder:(ctx)=>AlertDialog(title:const Text('درخواست تماس و بازدید'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:n,decoration:const InputDecoration(labelText:'نام شما')),TextField(controller:p,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'شماره تماس')),TextField(controller:m,maxLines:3,decoration:const InputDecoration(labelText:'پیام'))]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('ارسال'))]));
    if(ok!=true)return;try{await db.from('vahedyab_inquiries').insert({'listing_id':listingId,'sender_id':u.id,'recipient_id':ownerId,'sender_name':n.text.trim(),'sender_phone':p.text.trim(),'message':m.text.trim()});if(c.mounted)vyToast(c,'درخواست تماس ارسال شد.');}catch(e){if(c.mounted)vyToast(c,'ارسال درخواست ناموفق بود: '+e.toString());}
  },icon:const Icon(Icons.call),label:const Text('درخواست تماس و بازدید'));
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
  @override Widget build(BuildContext c){final u=db.auth.currentUser;if(loading)return const Center(child:CircularProgressIndicator());if(u==null)return VyPage(title:'حساب کاربری',child:ListView(padding:const EdgeInsets.all(20),children:[const VyLogo(),const SizedBox(height:18),const Text('مدیریت حساب و آگهی‌ها',style:TextStyle(fontWeight:FontWeight.w900,fontSize:22)),const SizedBox(height:8),const Text('برای ثبت آگهی و پیگیری درخواست‌ها وارد حساب شو. مشاهده آگهی‌های عمومی آزاد است.'),const SizedBox(height:18),FilledButton(onPressed:()=>auth(),child:const Text('ورود به حساب')),OutlinedButton(onPressed:()=>auth(signup:true),child:const Text('ساخت حساب')),const SizedBox(height:16),const _SettingsLinks()]));}
  return VyPage(title:'حساب کاربری',actions:[IconButton(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const SettingsScreen())),icon:const Icon(Icons.settings_outlined))],child:RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(17),children:[
    const VyLogo(),const SizedBox(height:14),Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.person)),title:Text(profile?['display_name']?.toString()??'کاربر واحد‌یاب'),subtitle:Text(u.email??''))),
    _AccountAction(icon:Icons.real_estate_agent,title:'آگهی‌های من',subtitle:'مشاهده و مدیریت آگهی‌های ثبت‌شده',onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const MyListingsScreen()))),
    _AccountAction(icon:Icons.favorite_border,title:'علاقه‌مندی‌ها',subtitle:'آگهی‌های ذخیره‌شده',onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const FavoritesScreen()))),
    _AccountAction(icon:Icons.person_outline,title:'ویرایش اطلاعات حساب',subtitle:'نام و شماره تماس',onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const ProfileEditScreen()))),
    if(admin)_AccountAction(icon:Icons.admin_panel_settings,title:'پنل مدیریت واحد‌یاب',subtitle:'مدیریت آگهی‌ها، گزارش‌ها و کاربران',onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const AdminDashboardScreen()))),
    _AccountAction(icon:Icons.settings,title:'تنظیمات و راهنما',subtitle:'قوانین، پرسش‌های متداول و پشتیبانی',onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const SettingsScreen()))),
    const SizedBox(height:14),OutlinedButton.icon(onPressed:()async{await db.auth.signOut();if(mounted)setState(()=>profile=null);},icon:const Icon(Icons.logout),label:const Text('خروج از حساب')),
  ])));
  }
}

class MyListingsScreen extends StatefulWidget{const MyListingsScreen({super.key});@override State<MyListingsScreen> createState()=>_MyListingsScreenState();}
class _MyListingsScreenState extends State<MyListingsScreen>{
  late Future<List<Map<String,dynamic>>> future;
  @override void initState(){super.initState();future=load();}
  Future<List<Map<String,dynamic>>> load()async{final r=await db.from('vahedyab_listings').select('id,title,status,city,neighborhood,area_sqm,price_total,deposit_amount,rent_amount,created_at').eq('owner_id',db.auth.currentUser!.id).order('created_at',ascending:false);return List<Map<String,dynamic>>.from(r);}
  @override Widget build(BuildContext c)=>VyPage(title:'آگهی‌های من',child:FutureBuilder<List<Map<String,dynamic>>>(future:future,builder:(c,s){if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());if(s.hasError)return Center(child:Text(s.error.toString()));final rows=s.data??[];if(rows.isEmpty)return const Center(child:Text('هنوز آگهی‌ای ثبت نکرده‌ای.'));return ListView(children:rows.map((x)=>ListTile(title:Text(x['title']??''),subtitle:Text((x['city']??'').toString()+' · '+(x['status']??'').toString(),textDirection:TextDirection.rtl),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>ListingDetailScreen(id:x['id'].toString()))))).toList());}));
}

class ProfileEditScreen extends StatefulWidget{const ProfileEditScreen({super.key});@override State<ProfileEditScreen> createState()=>_ProfileEditScreenState();}
class _ProfileEditScreenState extends State<ProfileEditScreen>{
  final name=TextEditingController(),phone=TextEditingController();bool loading=true;
  @override void initState(){super.initState();load();}
  Future<void> load()async{final r=await db.from('vahedyab_profiles').select('display_name,phone').eq('user_id',db.auth.currentUser!.id).maybeSingle();if(r!=null){name.text=r['display_name']??'';phone.text=r['phone']??'';}if(mounted)setState(()=>loading=false);}
  @override void dispose(){name.dispose();phone.dispose();super.dispose();}
  @override Widget build(BuildContext c)=>VyPage(title:'ویرایش اطلاعات حساب',child:loading?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(18),children:[TextField(controller:name,decoration:const InputDecoration(labelText:'نام و نام خانوادگی')),const SizedBox(height:12),TextField(controller:phone,decoration:const InputDecoration(labelText:'شماره تماس'),keyboardType:TextInputType.phone),const SizedBox(height:16),FilledButton(onPressed:()async{try{await db.from('vahedyab_profiles').update({'display_name':name.text.trim(),'phone':phone.text.trim()}).eq('user_id',db.auth.currentUser!.id);if(c.mounted)vyToast(c,'اطلاعات ذخیره شد.');}catch(e){if(c.mounted)vyToast(c,'ذخیره ناموفق بود: '+e.toString());}},child:const Text('ذخیره تغییرات'))]));}
}

class AdminDashboardScreen extends StatefulWidget{const AdminDashboardScreen({super.key});@override State<AdminDashboardScreen> createState()=>_AdminDashboardScreenState();}
class _AdminDashboardScreenState extends State<AdminDashboardScreen>{
  bool loading=true;String tab='listings';List<Map<String,dynamic>> listings=[],reports=[],users=[],verifications=[];
  @override void initState(){super.initState();load();}
  Future<void> load()async{try{final r=await Future.wait([db.from('vahedyab_listings').select('id,title,status,city,created_at,view_count,is_featured').order('created_at',ascending:false).limit(250),db.from('vahedyab_reports').select('id,reason,details,status,created_at').order('created_at',ascending:false).limit(150),db.from('vahedyab_profiles').select('user_id,display_name,phone,account_type,verification_status').order('created_at',ascending:false).limit(250),db.from('vahedyab_verification_requests').select('*').order('created_at',ascending:false).limit(150)]);listings=List<Map<String,dynamic>>.from(r[0]);reports=List<Map<String,dynamic>>.from(r[1]);users=List<Map<String,dynamic>>.from(r[2]);verifications=List<Map<String,dynamic>>.from(r[3]);}catch(e){if(mounted)vyToast(context,'خطا در دریافت پنل مدیریت: '+e.toString());}if(mounted)setState(()=>loading=false);}
  Future<void> moderate(Map<String,dynamic>x,String status)async{try{await db.from('vahedyab_listings').update({'status':status,'reviewed_at':DateTime.now().toIso8601String(),'updated_at':DateTime.now().toIso8601String()}).eq('id',x['id']);await load();}catch(e){if(mounted)vyToast(context,e.toString());}}
  @override Widget build(BuildContext c)=>VyPage(title:'مرکز کنترل واحد‌یاب',actions:[IconButton(onPressed:(){setState(()=>loading=true);load();},icon:const Icon(Icons.refresh))],child:loading?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(15),children:[
    const Text('مدیریت و نظارت سامانه',style:TextStyle(fontSize:21,fontWeight:FontWeight.w900)),
    Wrap(spacing:8,children:[Chip(label:Text('آگهی‌ها: '+listings.length.toString())),Chip(label:Text('کاربران: '+users.length.toString())),Chip(label:Text('گزارش‌ها: '+reports.length.toString()))]),
    Wrap(spacing:6,children:[for(final e in {'listings':'آگهی‌ها','reports':'گزارش‌ها','users':'کاربران','verification':'تأیید مشاوران'}.entries)ChoiceChip(label:Text(e.value),selected:tab==e.key,onSelected:(_)=>setState(()=>tab=e.key))]),
    if(tab=='listings')...listings.map((x)=>Card(child:ListTile(title:Text(x['title']??''),subtitle:Text((x['city']??'').toString()+' · '+(x['status']??'').toString()),trailing:PopupMenuButton<String>(onSelected:(v)=>moderate(x,v),itemBuilder:(_)=>const[PopupMenuItem(value:'published',child:Text('انتشار')),PopupMenuItem(value:'paused',child:Text('توقف انتشار')),PopupMenuItem(value:'rejected',child:Text('رد آگهی'))])))),
    if(tab=='reports')...reports.map((x)=>ListTile(title:Text(x['reason']??'گزارش'),subtitle:Text(x['details']??''))),
    if(tab=='users')...users.map((x)=>ListTile(title:Text(x['display_name']??'کاربر'),subtitle:Text((x['phone']??'').toString()+' · '+(x['account_type']??'').toString()))),
    if(tab=='verification')...verifications.map((x)=>ListTile(title:Text(x['full_name']??''),subtitle:Text((x['agency_name']??'').toString()+' · '+(x['status']??'').toString()))),
  ]));
}

class NotificationsScreen extends StatelessWidget{const NotificationsScreen({super.key});@override Widget build(BuildContext c)=>const VyPage(title:'اعلان‌ها',child:Center(child:Padding(padding:EdgeInsets.all(25),child:Text('مرکز اعلان‌ها در حال تکمیل است. پس از اتصال به رویدادهای حساب و آگهی، اعلان‌های شخصی اینجا نمایش داده می‌شوند.',textAlign:TextAlign.center,style:TextStyle(height:1.9)))));}

class SettingsScreen extends StatelessWidget{const SettingsScreen({super.key});@override Widget build(BuildContext c)=>VyPage(title:'تنظیمات و راهنما',child:ListView(padding:const EdgeInsets.all(16),children:[
  const VyLogo(),
  _SettingTile(icon:Icons.info_outline,title:'درباره واحد‌یاب',body:'واحد‌یاب بستری برای جست‌وجوی فرصت‌های ملکی در سراسر ایران است.'),
  _SettingTile(icon:Icons.rule_outlined,title:'شرایط و قوانین',body:'متن کامل شرایط و قوانین وب‌سایت باید در این صفحه منتقل شود.'),
  _SettingTile(icon:Icons.help_outline,title:'سؤالات متداول',body:'پاسخ پرسش‌های متداول وب‌سایت در این بخش قرار می‌گیرد.'),
  _SettingTile(icon:Icons.support_agent,title:'مرکز تماس و پشتیبانی',body:'اطلاعات ارتباط با پشتیبانی واحد‌یاب.'),
  _SettingTile(icon:Icons.privacy_tip_outlined,title:'حریم خصوصی',body:'سیاست حریم خصوصی سامانه.'),
]));}
class _SettingTile extends StatelessWidget{const _SettingTile({required this.icon,required this.title,required this.body});final IconData icon;final String title,body;@override Widget build(BuildContext c)=>Card(child:ListTile(leading:Icon(icon,color:cGreen),title:Text(title),trailing:const Icon(Icons.chevron_left),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>VyPage(title:title,child:SingleChildScrollView(padding:const EdgeInsets.all(20),child:Text(body,style:const TextStyle(height:2))))))));}

class _SettingsLinks extends StatelessWidget{const _SettingsLinks();@override Widget build(BuildContext c)=>_SettingTile(icon:Icons.settings,title:'تنظیمات و راهنما',body:'قوانین، سؤالات متداول و پشتیبانی واحد‌یاب.');}
