
class FavoritesScreen extends StatefulWidget {const FavoritesScreen({super.key});@override State<FavoritesScreen> createState()=>_FavoritesScreenState();}
class _FavoritesScreenState extends State<FavoritesScreen>{
  late Future<List<Map<String,dynamic>>> future;
  @override void initState(){super.initState();future=load();}
  Future<List<Map<String,dynamic>>> load() async {final u=db.auth.currentUser;if(u==null)return[];final f=await db.from('vahedyab_favorites').select('listing_id').eq('user_id',u.id);final ids=List<Map<String,dynamic>>.from(f).map((x)=>x['listing_id'].toString()).toList();if(ids.isEmpty)return[];final r=await db.from('vahedyab_listings').select('id,title,city,neighborhood,property_type,transaction_type,price_total,deposit_amount,rent_amount,area_sqm,bedrooms,status,published_at,vahedyab_listing_media(storage_path,is_cover,sort_order)').inFilter('id',ids).eq('status','published');return List<Map<String,dynamic>>.from(r);}
  void _openAuth({bool signup=false}){Navigator.push(context,MaterialPageRoute(builder:(_)=>AuthScreen(initialSignup:signup,onAuthenticated:(){if(mounted)setState(()=>future=load());Navigator.pop(context);}));}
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