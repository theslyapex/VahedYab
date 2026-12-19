import 'error_messages.dart';
// ignore_for_file: deprecated_member_use
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_screen.dart';
import 'widgets/vy_searchable_select.dart';

const green = Color(0xFF244B35);
const lime = Color(0xFFB6DF62);
const line = Color(0xFFE5EBE3);
const bucket = 'vahedyab-property-media';

const transactions = {'sale':'فروش','rent':'رهن و اجاره','mortgage_rent':'رهن و اجاره قابل تبدیل','mortgage':'رهن کامل','exchange':'تهاتر'};
const propertyTypes = {'apartment':'آپارتمان','house_villa':'خانه و ویلا','land':'زمین','shop':'مغازه','office':'اداری','industrial':'صنعتی','garden':'باغ و باغچه'};
const documents = ['شش‌دانگ','تک‌برگ','قولنامه‌ای','اوقافی','سایر'];
const featureGroups = {
  'امکانات داخل ملک':['آسانسور','پارکینگ','انباری','بالکن','تراس','پکیج','شوفاژ','کولر گازی','گرمایش از کف','کابینت MDF','کمد دیواری','نورگیر','بازسازی‌شده','مبله','پنجره دوجداره','آشپزخانه اُپن'],
  'امکانات ساختمان':['لابی','لابی‌من','نگهبانی ۲۴ ساعته','دوربین مداربسته','درب ضدسرقت','آیفون تصویری','ژنراتور برق','سیستم اعلام حریق','آسانسور باربر','سالن اجتماعات','سرایداری'],
  'امکانات رفاهی و تفریحی':['استخر','سونا','جکوزی','سالن ورزشی','روف‌گاردن','فضای سبز','زمین بازی کودکان','باربیکیو','زمین ورزشی'],
  'تأسیسات و انرژی':['آب مستقل','برق مستقل','گاز شهری','موتورخانه','پنل خورشیدی','مخزن ذخیره آب','سیستم تصفیه آب','اینترنت فیبر نوری'],
  'امنیت و دسترسی':['نگهبانی','دوربین امنیتی','ورودی کنترل‌شده','دسترسی آسان به حمل‌ونقل عمومی','دسترسی به مراکز خرید','دسترسی به مدرسه','دسترسی به درمانگاه'],
};
const landFeatures = ['سند شش‌دانگ','دیوارکشی‌شده','بر خیابان اصلی','چهاربر','آب چاه','حق‌آبه','باغچه','درختان مثمر','قابلیت ساخت','کاربری مسکونی','کاربری تجاری','کاربری کشاورزی'];

class Loc {
  Loc(this.id,this.name,{this.provinceId,this.countyId});
  final int id; final String name; final int? provinceId; final int? countyId;
  factory Loc.fromJson(Map<String,dynamic> x)=>Loc((x['id'] as num).toInt(),x['name'].toString(),provinceId:(x['province_id'] as num?)?.toInt(),countyId:(x['county_id'] as num?)?.toInt());
}

class _ListingGuestBenefit extends StatelessWidget{
  const _ListingGuestBenefit({required this.icon,required this.title,required this.subtitle});
  final IconData icon;final String title,subtitle;
  @override Widget build(BuildContext context)=>Row(children:[
    Container(width:43,height:43,decoration:BoxDecoration(color:lime.withValues(alpha:.24),borderRadius:BorderRadius.circular(14)),child:Icon(icon,color:green,size:22)),
    const SizedBox(width:12),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(title,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w900,color:Color(0xFF26342A))),
      const SizedBox(height:3),
      Text(subtitle,style:const TextStyle(fontSize:10,height:1.6,color:Color(0xFF657168))),
    ])),
  ]);
}

class CreateListingScreen extends StatefulWidget {
  const CreateListingScreen({super.key,this.listingId});
  final String? listingId;
  bool get isEditing=>listingId!=null;
  @override State<CreateListingScreen> createState()=>_CreateListingScreenState();
}
class _CreateListingScreenState extends State<CreateListingScreen> {
  final formKey=GlobalKey<FormState>();
  final picker=ImagePicker();
  final fields={for(final k in ['title','description','neighborhood','district','area','bedrooms','year','floor','floors','price','deposit','rent','exchange','cash','contactName','phone','agency']) k:TextEditingController()};
  List<Loc> provinces=[],counties=[],cities=[];
  int? provinceId,countyId,cityId;
  String? province,county,city;
  String property='apartment',document='',accountType='individual';
  final selectedTransactions=<String>{'sale'},features=<String>{};
  final selectedViewingDays=<int>{};
  final media=<XFile>[];
  final mediaMimeTypes=<String,String>{};
  final existingMedia=<Map<String,dynamic>>[];
  final removedMedia=<Map<String,dynamic>>[];
  String? originalStatus;
  String? listingOwnerId;
  bool isAdmin=false;
  LatLng? point;
  bool loading=true,busy=false;
  String? message; bool messageError=false; String? loadError;
  SupabaseClient get db=>Supabase.instance.client;
  TextEditingController f(String key)=>fields[key]!;

  @override void initState(){super.initState();init();}
  @override void dispose(){for(final c in fields.values){c.dispose();}super.dispose();}
  String digits(String v){const fa='۰۱۲۳۴۵۶۷۸۹',ar='٠١٢٣٤٥٦٧٨٩';return v.split('').map((c){final i=fa.indexOf(c);if(i>=0)return '$i';final j=ar.indexOf(c);if(j>=0)return '$j';return c;}).join();}
  num? number(String key)=>num.tryParse(digits(f(key).text).replaceAll(',','').trim());
  void msg(String v,{bool error=false}){if(mounted)setState((){message=v;messageError=error;});}

  Future<void> init() async {
    try{
      final raw=await DefaultAssetBundle.of(context).loadString('assets/data/iran-locations.json');
      final data=jsonDecode(raw) as Map<String,dynamic>;
      provinces=(data['provinces'] as List).map((e)=>Loc.fromJson(e)).toList();
      counties=(data['counties'] as List).map((e)=>Loc.fromJson(e)).toList();
      cities=(data['cities'] as List).map((e)=>Loc.fromJson(e)).toList();
      final user=db.auth.currentUser;
      if(user!=null){
        final adminRow=await db.from('vahedyab_admins').select('user_id').eq('user_id',user.id).maybeSingle();
        isAdmin=adminRow!=null;
        final p=await db.from('vahedyab_profiles').select('display_name,phone,account_type,agency_name').eq('user_id',user.id).maybeSingle();
        if(p!=null){
          f('contactName').text=p['display_name']?.toString()??'';
          f('phone').text=p['phone']?.toString()??'';
          accountType=p['account_type']?.toString()??'individual';
          f('agency').text=p['agency_name']?.toString()??'';
        }
      }
      final p=provinces.where((x)=>x.name=='فارس').firstOrNull;
      if(p!=null){provinceId=p.id;province=p.name;}
      final co=counties.where((x)=>x.name=='شیراز'&&x.provinceId==provinceId).firstOrNull;
      if(co!=null){countyId=co.id;county=co.name;}
      final ci=cities.where((x)=>x.name=='شیراز'&&x.countyId==countyId).firstOrNull;
      if(ci!=null){cityId=ci.id;city=ci.name;}
      if(widget.isEditing) await loadListingForEdit();
    }catch(e){if(widget.isEditing)loadError=vyFriendlyError(e,action:'بارگذاری آگهی برای ویرایش');else msg(vyFriendlyError(e,action:'آماده‌سازی فرم ثبت آگهی'),error:true);}
    if(mounted)setState(()=>loading=false);
  }
  Future<void> loadListingForEdit() async {
    final user=db.auth.currentUser;
    if(user==null) throw Exception('برای ویرایش آگهی باید وارد حساب شوی.');
    var query=db.from('vahedyab_listings').select('*,vahedyab_listing_media(id,storage_path,media_type,is_cover,sort_order)').eq('id',widget.listingId!);
    if(!isAdmin) query=query.eq('owner_id',user.id);
    final row=await query.maybeSingle();
    if(row==null) throw Exception('آگهی پیدا نشد یا اجازه ویرایش آن را نداری.');
    final x=Map<String,dynamic>.from(row);
    listingOwnerId=x['owner_id']?.toString()??user.id;
    originalStatus=x['status']?.toString();
    void put(String key,dynamic value){f(key).text=value==null?'':value.toString();}
    put('title',x['title']);put('description',x['description']);put('neighborhood',x['neighborhood']);put('district',x['district']);
    put('area',x['area_sqm']);put('bedrooms',x['bedrooms']);put('year',x['building_year']);put('floor',x['floor_number']);put('floors',x['total_floors']);
    put('price',x['price_total']);put('deposit',x['deposit_amount']);put('rent',x['rent_amount']);put('exchange',x['exchange_description']);put('cash',x['exchange_cash_difference']);
    put('contactName',x['contact_name']);put('phone',x['contact_phone']);
    final tx=x['transaction_types'];
    selectedTransactions..clear()..addAll(tx is List && tx.isNotEmpty?tx.map((v)=>v.toString()):[x['transaction_type']?.toString()??'sale']);
    final rawType=x['property_type']?.toString()??'apartment';
    property=rawType=='house'?'house_villa':rawType=='other'?'garden':propertyTypes.containsKey(rawType)?rawType:'apartment';
    document=x['document_type']?.toString()??'';
    features..clear()..addAll((x['features'] as List?)?.map((v)=>v.toString())??const <String>[]);
    selectedViewingDays..clear()..addAll((x['viewing_days'] as List? ?? const []).map((v)=>(v as num).toInt()));
    provinceId=(x['province_id'] as num?)?.toInt();countyId=(x['county_id'] as num?)?.toInt();cityId=(x['city_id'] as num?)?.toInt();
    province=x['province']?.toString();county=x['county_name']?.toString();city=x['city']?.toString();
    final lat=(x['latitude'] as num?)?.toDouble(),lng=(x['longitude'] as num?)?.toDouble();
    if(lat!=null&&lng!=null)point=LatLng(lat,lng);
    existingMedia.addAll(((x['vahedyab_listing_media'] as List?)??[]).map((v)=>Map<String,dynamic>.from(v as Map)));
  }
  List<Loc> get availableCounties=>counties.where((x)=>x.provinceId==provinceId).toList();
  List<Loc> get availableCities=>cities.where((x)=>x.provinceId==provinceId&&x.countyId==countyId).toList();

  String mediaMime(XFile file) {
    final reported=(file.mimeType??'').toLowerCase().trim();
    if(reported.startsWith('image/')||reported.startsWith('video/')) return reported;
    final name=file.name.toLowerCase();
    final ext=name.contains('.')?name.split('.').last:'';
    const imageTypes={
      'jpg':'image/jpeg','jpeg':'image/jpeg','jfif':'image/jpeg',
      'png':'image/png','apng':'image/apng','gif':'image/gif',
      'webp':'image/webp','bmp':'image/bmp','dib':'image/bmp',
      'tif':'image/tiff','tiff':'image/tiff','heic':'image/heic',
      'heif':'image/heif','avif':'image/avif','ico':'image/x-icon',
      'svg':'image/svg+xml',
    };
    const videoTypes={'mp4':'video/mp4','m4v':'video/x-m4v','mov':'video/quicktime','webm':'video/webm','3gp':'video/3gpp'};
    return imageTypes[ext]??videoTypes[ext]??'';
  }
  Future<String> detectMediaMime(XFile file) async {
    final byName=mediaMime(file);
    if(byName.isNotEmpty)return byName;
    final bytes=await file.readAsBytes();
    if(bytes.length>=3&&bytes[0]==0xFF&&bytes[1]==0xD8&&bytes[2]==0xFF)return 'image/jpeg';
    if(bytes.length>=8&&bytes[0]==0x89&&bytes[1]==0x50&&bytes[2]==0x4E&&bytes[3]==0x47)return 'image/png';
    if(bytes.length>=6&&(String.fromCharCodes(bytes.take(6))=='GIF87a'||String.fromCharCodes(bytes.take(6))=='GIF89a'))return 'image/gif';
    if(bytes.length>=12&&String.fromCharCodes(bytes.sublist(0,4))=='RIFF'&&String.fromCharCodes(bytes.sublist(8,12))=='WEBP')return 'image/webp';
    if(bytes.length>=2&&bytes[0]==0x42&&bytes[1]==0x4D)return 'image/bmp';
    if(bytes.length>=4&&((bytes[0]==0x49&&bytes[1]==0x49&&bytes[2]==0x2A&&bytes[3]==0)||(bytes[0]==0x4D&&bytes[1]==0x4D&&bytes[2]==0&&bytes[3]==0x2A)))return 'image/tiff';
    if(bytes.length>=12&&String.fromCharCodes(bytes.sublist(4,8))=='ftyp'){
      final brand=String.fromCharCodes(bytes.sublist(8,12));
      if(brand=='avif'||brand=='avis')return 'image/avif';
      if(brand=='heic'||brand=='heix'||brand=='hevc'||brand=='mif1')return 'image/heic';
    }
    final head=String.fromCharCodes(bytes.take(bytes.length<512?bytes.length:512)).trimLeft().toLowerCase();
    if(head.startsWith('<svg')||head.startsWith('<?xml')&&head.contains('<svg'))return 'image/svg+xml';
    return '';
  }
  bool isImageFile(XFile file) => mediaMime(file).startsWith('image/');
  bool isVideoFile(XFile file) => (mediaMimeTypes[file.path]??mediaMime(file)).startsWith('video/');

  Future<void> chooseMedia() async {
    try{
      final picked=await picker.pickMultipleMedia();
      if(picked.isEmpty)return;
      var added=0;
      for(final file in picked){
        final size=await file.length();
        final mime=await detectMediaMime(file);
        if(size>20*1024*1024){msg('حجم هر فایل نباید بیشتر از ۲۰ مگابایت باشد.',error:true);continue;}
        if(!mime.startsWith('image/')&&!mime.startsWith('video/')){
          msg('نوع فایل '+file.name+' قابل تشخیص نیست. لطفاً تصویر یا ویدئو انتخاب کن.',error:true);
          continue;
        }
        media.add(file);
        mediaMimeTypes[file.path]=mime;
        added++;
      }
      if(mounted&&added>0)setState((){});
    }catch(e){msg(vyFriendlyError(e,action:'انتخاب تصویر'),error:true);}
  }
  bool validate(){
    if(!formKey.currentState!.validate())return false;
    if(selectedTransactions.isEmpty){msg('حداقل یک نوع معامله انتخاب کن.',error:true);return false;}
    if(provinceId==null||countyId==null||cityId==null){msg('استان، شهرستان و شهر ملک را انتخاب کن.',error:true);return false;}
    if(point==null||point!.latitude<24||point!.latitude>40||point!.longitude<44||point!.longitude>64){msg('موقعیت دقیق ملک را روی نقشه ایران انتخاب کن.',error:true);return false;}
    if(accountType=='agency'&&f('agency').text.trim().length<2){msg('نام آژانس را وارد کن.',error:true);return false;}
    final phone=digits(f('phone').text).replaceAll(RegExp(r'[\s-]'),'');
    if(!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(phone)){msg('شماره تماس معتبر وارد کن.',error:true);return false;}
    final year=digits(f('year').text).trim();
    if(year.isNotEmpty&&(!RegExp(r'^[0-9]+$').hasMatch(year)||int.parse(year)<1300||int.parse(year)>1500)){msg('سال ساخت باید بین ۱۳۰۰ تا ۱۵۰۰ باشد.',error:true);return false;}
    return true;
  }

  Future<void> _openGuestAuth({bool signup=false}) async {
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>AuthScreen(
      initialSignup:signup,
      onAuthenticated:()=>Navigator.pop(context),
    )));
    if(mounted){setState(()=>loading=true);await init();}
  }

  Future<void> submit() async {
    if(busy||!validate())return;
    final user=db.auth.currentUser;
    if(user==null){msg('برای ثبت آگهی ابتدا وارد حساب شو.',error:true);return;}
    setState((){busy=true;message=null;});
    String? listingId;
    try{
      final name=f('contactName').text.trim();
      final phone=digits(f('phone').text).replaceAll(RegExp(r'[\s-]'),'');
      if(!widget.isEditing||!isAdmin) await db.from('vahedyab_profiles').upsert({'user_id':user.id,'display_name':name,'phone':phone,'account_type':accountType,'agency_name':accountType=='agency'?f('agency').text.trim():null});
      final tx=selectedTransactions.toList();
      final payload=<String,dynamic>{
        'title':f('title').text.trim(),'description':f('description').text.trim(),
        'transaction_type':tx.first,'transaction_types':tx,
        'property_type':property=='house_villa'?'house':property=='garden'?'other':property,
        'features':features.toList(),'viewing_days':selectedViewingDays.toList(),'province':province,'province_id':provinceId,
        'county_name':county,'county_id':countyId,'city':city,'city_id':cityId,
        'neighborhood':f('neighborhood').text.trim().isEmpty?null:f('neighborhood').text.trim(),
        'district':f('district').text.trim().isEmpty?null:f('district').text.trim(),
        'area_sqm':number('area'),'bedrooms':number('bedrooms'),
        'building_year':number('year')==null?null:int.tryParse(digits(f('year').text)),
        'floor_number':number('floor'),'total_floors':number('floors'),
        'document_type':document.isEmpty?null:document,
        'price_total':number('price'),'deposit_amount':number('deposit'),'rent_amount':number('rent'),
        'exchange_description':selectedTransactions.contains('exchange')&&f('exchange').text.trim().isNotEmpty?f('exchange').text.trim():null,
        'exchange_cash_difference':selectedTransactions.contains('exchange')?number('cash'):null,
        'latitude':point!.latitude,'longitude':point!.longitude,
        'contact_name':name,'contact_phone':phone,'updated_at':DateTime.now().toUtc().toIso8601String(),
      };
      if(widget.isEditing){
        final editPayload=<String,dynamic>{...payload};
        if(!isAdmin&&originalStatus!='rejected') editPayload['status']='pending_review';
        var updateQuery=db.from('vahedyab_listings').update(editPayload).eq('id',widget.listingId!);
        if(!isAdmin) updateQuery=updateQuery.eq('owner_id',user.id);
        final updated=await updateQuery.select('id').maybeSingle();
        if(updated==null) throw Exception('ذخیره آگهی انجام نشد. دسترسی و وضعیت آگهی را بررسی کن.');
        listingId=widget.listingId;
      }else{
        final inserted=await db.from('vahedyab_listings').insert({...payload,'owner_id':user.id,'status':'draft','payment_status':'free'}).select('id').single();
        listingId=inserted['id'].toString();
      }
      final savedListingId=listingId!;
      for(var i=0;i<media.length;i++){
        final file=media[i];final bytes=await file.readAsBytes();final mime=mediaMimeTypes[file.path]??mediaMime(file);
        final safe=file.name.replaceAll(RegExp(r'[^\w.-]'),'_');
        final mediaOwnerId=listingOwnerId??user.id;
        final path=mediaOwnerId+'/'+savedListingId+'/'+DateTime.now().millisecondsSinceEpoch.toString()+'-'+i.toString()+'-'+safe;
        await db.storage.from(bucket).uploadBinary(path,bytes,fileOptions:FileOptions(contentType:mime,upsert:false));
        await db.from('vahedyab_listing_media').insert({'listing_id':savedListingId,'owner_id':listingOwnerId??user.id,'storage_path':path,'media_type':isVideoFile(file)?'video':'image','sort_order':existingMedia.length+i,'is_cover':existingMedia.isEmpty&&i==0});
      }
      if(removedMedia.isNotEmpty){
        final paths=removedMedia.map((m)=>m['storage_path']?.toString()??'').where((p)=>p.isNotEmpty).toList();
        if(paths.isNotEmpty) await db.storage.from(bucket).remove(paths);
        for(final old in removedMedia){if(old['id']!=null){var deleteQuery=db.from('vahedyab_listing_media').delete().eq('id',old['id']);if(!isAdmin)deleteQuery=deleteQuery.eq('owner_id',user.id);await deleteQuery;}}
      }
      if(widget.isEditing){
        if(!isAdmin&&originalStatus=='rejected') await db.rpc('vahedyab_resubmit_paid_listing',params:{'p_listing_id':savedListingId});
        if(!isAdmin&&(await db.from('vahedyab_listings').select('id').eq('id',savedListingId).eq('owner_id',user.id).eq('status','pending_review').maybeSingle())==null) throw Exception('تغییرات ذخیره شد اما ارسال برای بررسی مجدد کامل نشد.');
        msg(isAdmin?'تغییرات آگهی با دسترسی مدیر ذخیره شد.':'تغییرات آگهی ذخیره شد و برای بررسی مدیران ارسال شد.');
        if(mounted) Navigator.pop(context,true);
        return;
      }
      final sent=await db.from('vahedyab_listings').update({'status':'pending_review','updated_at':DateTime.now().toUtc().toIso8601String()}).eq('id',savedListingId).eq('owner_id',user.id).eq('status','draft').select('id').maybeSingle();
      if(sent==null){msg('آگهی ذخیره شد اما ارسال برای بررسی انجام نشد. از بخش آگهی‌های من پیگیری کن.',error:true);return;}
      msg('آگهی با موفقیت ثبت شد و برای بررسی مدیران ارسال شد.');
      if(mounted)formKey.currentState?.reset();
    }on PostgrestException catch(e){
      msg(vyFriendlyError(e,action:'ثبت آگهی'),error:true);
      if(listingId!=null)msg(widget.isEditing?'اطلاعات آگهی ذخیره شده، اما تکمیل عملیات با خطا روبه‌رو شد. '+vyFriendlyError(e,action:'ویرایش آگهی'):'آگهی به‌صورت پیش‌نویس ذخیره شد، اما ثبت نهایی انجام نشد. '+vyFriendlyError(e,action:'ثبت آگهی'),error:true);
    }on StorageException catch(e){msg(vyFriendlyError(e,action:'بارگذاری تصاویر آگهی'),error:true);}
    catch(e){msg(vyFriendlyError(e,action:'ثبت آگهی'),error:true);}
    finally{if(mounted)setState(()=>busy=false);}
  }

  InputDecoration dec(String label,{String? hint})=>InputDecoration(labelText:label,hintText:hint,filled:true,fillColor:Colors.white,contentPadding:const EdgeInsets.symmetric(horizontal:13,vertical:14),border:OutlineInputBorder(borderRadius:BorderRadius.circular(13),borderSide:const BorderSide(color:line)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(13),borderSide:const BorderSide(color:line)),focusedBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(13),borderSide:const BorderSide(color:green,width:1.5)));
  Widget field(String key,String label,{String? hint,TextInputType? keyboard,int lines=1,String? Function(String?)? validator,bool required=false})=>TextFormField(controller:f(key),keyboardType:keyboard??(lines>1?TextInputType.multiline:TextInputType.text),maxLines:lines,validator:validator??(required?(v)=>(v==null||v.trim().isEmpty)?label+' را وارد کن.':null:null),decoration:dec(label,hint:hint));
  Widget section(String title,String subtitle,IconData icon,List<Widget> children)=>Container(margin:const EdgeInsets.only(bottom:13),padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18),border:Border.all(color:line)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Container(width:38,height:38,decoration:BoxDecoration(color:lime.withValues(alpha:.2),borderRadius:BorderRadius.circular(12)),child:Icon(icon,color:green)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:15)),Text(subtitle,style:const TextStyle(fontSize:11,color:Colors.black54))]))]),const SizedBox(height:14),...children]));
  Widget dropdown<T>(String label,T? value,List<DropdownMenuItem<T>> items,ValueChanged<T?> onChanged,{bool enabled=true})=>VySearchableSelect<T>(label:label,value:value,enabled:enabled,options:items.map((item)=>VySelectOption<T>(item.value,item.child is Text?((item.child as Text).data??''):item.value.toString())).toList(),onChanged:onChanged,icon:label=='استان'?Icons.map_outlined:label=='شهرستان'?Icons.location_city_outlined:label=='شهر'?Icons.location_on_outlined:Icons.tune_rounded);
  Widget chips(Map<String,String> values)=>Wrap(spacing:6,runSpacing:6,children:values.entries.map((e)=>FilterChip(label:Text(e.value,style:const TextStyle(fontSize:12)),selected:selectedTransactions.contains(e.key),onSelected:(_)=>setState(()=>selectedTransactions.contains(e.key)?selectedTransactions.remove(e.key):selectedTransactions.add(e.key)),selectedColor:lime.withValues(alpha:.3),checkmarkColor:green)).toList());
  Widget mapPicker()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('روی محل ملک لمس کن تا نشانگر روی نقشه قرار بگیرد.',style:TextStyle(fontSize:12,color:Colors.black54)),const SizedBox(height:9),
    ClipRRect(borderRadius:BorderRadius.circular(14),child:SizedBox(height:230,child:FlutterMap(options:MapOptions(initialCenter:point??const LatLng(32.2,53.1),initialZoom:point==null?5:15,onTap:(tap,p)=>setState(()=>point=p)),children:[TileLayer(urlTemplate:'https://tile.openstreetmap.org/{z}/{x}/{y}.png',userAgentPackageName:'ir.alishams.vahedyab'),if(point!=null)MarkerLayer(markers:[Marker(point:point!,width:42,height:48,child:const Icon(Icons.location_on,color:green,size:42))])]))),
    const SizedBox(height:6),Text(point==null?'موقعیت انتخاب نشده است':point!.latitude.toStringAsFixed(5)+' ، '+point!.longitude.toStringAsFixed(5),style:const TextStyle(color:green,fontSize:11)),
  ]);
  Widget mediaPicker()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    OutlinedButton.icon(onPressed:busy?null:chooseMedia,icon:const Icon(Icons.add_photo_alternate_outlined),label:const Text('افزودن تصاویر و ویدئوها')),
    const Text('حداکثر حجم هر فایل ۲۰ مگابایت است. برای حذف فایل‌های قبلی، علامت × را بزن.',style:TextStyle(fontSize:11,color:Colors.black54)),
    if(existingMedia.isNotEmpty||media.isNotEmpty)SizedBox(height:118,child:ListView(scrollDirection:Axis.horizontal,children:[
      ...existingMedia.map((item){final path=item['storage_path']?.toString()??'';final url=path.isEmpty?'':db.storage.from(bucket).getPublicUrl(path);return Padding(padding:const EdgeInsets.only(left:8),child:Stack(children:[Container(width:108,height:108,decoration:BoxDecoration(color:const Color(0xFFEAF0E5),borderRadius:BorderRadius.circular(12)),child:item['media_type']=='video'?const Icon(Icons.videocam_outlined,color:green,size:32):ClipRRect(borderRadius:BorderRadius.circular(12),child:Image.network(url,fit:BoxFit.cover,width:108,height:108,errorBuilder:(_,__,___)=>const Icon(Icons.image_outlined,color:green,size:32)))),Positioned(left:2,top:2,child:IconButton.filledTonal(onPressed:busy?null:()=>setState((){existingMedia.remove(item);removedMedia.add(item);}),icon:const Icon(Icons.close,size:16),style:IconButton.styleFrom(minimumSize:const Size(28,28),padding:EdgeInsets.zero,backgroundColor:Colors.white)))]));}),
      ...media.asMap().entries.map((entry){final i=entry.key,file=entry.value;return Padding(padding:const EdgeInsets.only(left:8),child:Stack(children:[Container(width:108,height:108,decoration:BoxDecoration(color:const Color(0xFFEAF0E5),borderRadius:BorderRadius.circular(12)),child:isVideoFile(file)?const Icon(Icons.videocam_outlined,color:green,size:32):FutureBuilder<dynamic>(future:file.readAsBytes(),builder:(c,s)=>s.hasData?Image.memory(s.data,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.image_outlined,color:green,size:32)):const Center(child:CircularProgressIndicator()))),Positioned(left:2,top:2,child:IconButton.filledTonal(onPressed:busy?null:()=>setState((){mediaMimeTypes.remove(file.path);media.removeAt(i);}),icon:const Icon(Icons.close,size:16),style:IconButton.styleFrom(minimumSize:const Size(28,28),padding:EdgeInsets.zero,backgroundColor:Colors.white)))]));}),
    ])),
  ]);

  @override Widget build(BuildContext context){
    if(loading)return const Center(child:CircularProgressIndicator());
    if(loadError!=null)return Scaffold(appBar:AppBar(title:const Text('ویرایش آگهی')),body:Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.error_outline,color:Colors.red,size:42),const SizedBox(height:12),Text(loadError!,textAlign:TextAlign.center),const SizedBox(height:12),FilledButton(onPressed:()=>Navigator.pop(context,false),child:const Text('بازگشت'))]))));
    if(db.auth.currentUser==null&&!widget.isEditing)return Scaffold(
      backgroundColor:const Color(0xFFF6F8F4),
      appBar:AppBar(
        backgroundColor:const Color(0xFFF6F8F4),
        surfaceTintColor:Colors.transparent,
        title:const Text('ثبت آگهی',style:TextStyle(fontWeight:FontWeight.w900,color:green)),
        centerTitle:false,
      ),
      body:SafeArea(child:LayoutBuilder(builder:(context,constraints)=>SingleChildScrollView(
        physics:const AlwaysScrollableScrollPhysics(),
        padding:const EdgeInsets.fromLTRB(20,18,20,30),
        child:ConstrainedBox(
          constraints:BoxConstraints(minHeight:constraints.maxHeight-48),
          child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
            Container(
              width:112,height:112,
              decoration:BoxDecoration(
                gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF315C40),Color(0xFF193B2A)]),
                borderRadius:BorderRadius.circular(34),
                boxShadow:[BoxShadow(color:green.withValues(alpha:.18),blurRadius:28,offset:const Offset(0,12))],
              ),
              child:const Icon(Icons.add_home_work_rounded,color:lime,size:52),
            ),
            const SizedBox(height:25),
            const Text('آگهی ملک خودت رو\nدر واحد‌یاب منتشر کن',textAlign:TextAlign.center,
              style:TextStyle(fontSize:24,height:1.5,fontWeight:FontWeight.w900,color:green)),
            const SizedBox(height:10),
            const Text('برای ثبت و مدیریت آگهی، کافیه وارد حساب کاربریت بشی. بعد از ورود می‌تونی مشخصات ملک، تصاویر و راه‌های ارتباطی رو ثبت کنی.',
              textAlign:TextAlign.center,style:TextStyle(fontSize:12,height:2,color:Color(0xFF657168))),
            const SizedBox(height:25),
            Container(
              width:double.infinity,padding:const EdgeInsets.all(17),
              decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(22),border:Border.all(color:line),
                boxShadow:[BoxShadow(color:green.withValues(alpha:.045),blurRadius:18,offset:const Offset(0,6))]),
              child:Column(children:[
                _ListingGuestBenefit(icon:Icons.edit_note_rounded,title:'ثبت مشخصات کامل ملک',subtitle:'نوع معامله، موقعیت، متراژ و امکانات'),
                const SizedBox(height:16),
                _ListingGuestBenefit(icon:Icons.add_photo_alternate_outlined,title:'افزودن عکس و ویدئو',subtitle:'معرفی بهتر ملک به خریداران و مستأجران'),
                const SizedBox(height:16),
                _ListingGuestBenefit(icon:Icons.fact_check_outlined,title:'پیگیری وضعیت آگهی',subtitle:'مشاهده نتیجه بررسی و مدیریت آگهی‌ها'),
              ]),
            ),
            const SizedBox(height:23),
            SizedBox(width:double.infinity,height:54,child:FilledButton.icon(
              onPressed:()=>_openGuestAuth(),
              icon:const Icon(Icons.login_rounded,size:20),
              label:const Text('ورود به حساب کاربری',style:TextStyle(fontSize:14,fontWeight:FontWeight.w900)),
              style:FilledButton.styleFrom(backgroundColor:green,foregroundColor:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),elevation:0),
            )),
            const SizedBox(height:10),
            SizedBox(width:double.infinity,height:51,child:OutlinedButton.icon(
              onPressed:()=>_openGuestAuth(signup:true),
              icon:const Icon(Icons.person_add_alt_1_rounded,size:19),
              label:const Text('ساخت حساب جدید',style:TextStyle(fontSize:13,fontWeight:FontWeight.w800)),
              style:OutlinedButton.styleFrom(foregroundColor:green,side:const BorderSide(color:Color(0xFFD5E1D1)),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16))),
            )),
            const SizedBox(height:16),
            const Row(mainAxisAlignment:MainAxisAlignment.center,children:[
              Icon(Icons.shield_outlined,size:14,color:Color(0xFF829087)),
              SizedBox(width:6),
              Text('ثبت آگهی پس از بررسی، منتشر خواهد شد.',style:TextStyle(fontSize:10,color:Color(0xFF829087))),
            ]),
          ]),
        ),
      ))),
    );
    return Scaffold(appBar:AppBar(title:Text(widget.isEditing?'ویرایش کامل آگهی':'ثبت آگهی جدید',style:const TextStyle(fontWeight:FontWeight.w900))),body:Form(key:formKey,child:ListView(padding:const EdgeInsets.fromLTRB(15,12,15,28),children:[
      const Text('ملکت را معرفی کن',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900)),const Text('اطلاعات دقیق‌تر کمک می‌کند خریدار یا مستأجر مناسب‌تری پیدا کنی.',style:TextStyle(fontSize:11,color:Colors.black54)),const SizedBox(height:15),
      section('اطلاعات اصلی آگهی','عنوان، نوع معامله و دسته‌بندی ملک',Icons.description_outlined,[field('title','عنوان آگهی',hint:'مثلاً آپارتمان نورگیر در معالی‌آباد',required:true,validator:(v)=>(v==null||v.trim().length<8)?'عنوان آگهی باید حداقل ۸ نویسه داشته باشد.':null),const SizedBox(height:10),const Text('نوع معامله، امکان انتخاب چند مورد',style:TextStyle(fontSize:12,fontWeight:FontWeight.w700)),const SizedBox(height:6),chips(transactions),const SizedBox(height:10),dropdown<String>('نوع ملک',property,propertyTypes.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),(v)=>setState(()=>property=v??'apartment'))]),
      section('موقعیت ملک','استان، شهرستان، شهر و نقطه دقیق روی نقشه',Icons.location_on_outlined,[dropdown<int>('استان',provinceId,provinces.map((x)=>DropdownMenuItem(value:x.id,child:Text(x.name))).toList(),(v)=>setState((){provinceId=v;province=provinces.where((x)=>x.id==v).firstOrNull?.name;countyId=null;county=null;cityId=null;city=null;})),const SizedBox(height:9),dropdown<int>('شهرستان',countyId,availableCounties.map((x)=>DropdownMenuItem(value:x.id,child:Text(x.name))).toList(),(v)=>setState((){countyId=v;county=availableCounties.where((x)=>x.id==v).firstOrNull?.name;cityId=null;city=null;}),enabled:provinceId!=null),const SizedBox(height:9),dropdown<int>('شهر',cityId,availableCities.map((x)=>DropdownMenuItem(value:x.id,child:Text(x.name))).toList(),(v)=>setState((){cityId=v;city=availableCities.where((x)=>x.id==v).firstOrNull?.name;}),enabled:countyId!=null),const SizedBox(height:9),field('district','منطقه / ناحیه',hint:'مثلاً منطقه ۶'),const SizedBox(height:9),field('neighborhood','محله'),const SizedBox(height:12),mapPicker()]),
      section('مشخصات و جزئیات ملک','متراژ، اتاق‌ها، طبقه و سند',Icons.apartment_outlined,[field('area','متراژ (متر مربع)',keyboard:TextInputType.number,validator:(v){final n=number('area');return f('area').text.isNotEmpty&&(n==null||n<1)?'متراژ معتبر نیست.':null;}),const SizedBox(height:9),field('bedrooms','تعداد اتاق',keyboard:TextInputType.number),const SizedBox(height:9),field('year','سال ساخت (شمسی)',hint:'مثلاً ۱۴۰۰',keyboard:TextInputType.number),const SizedBox(height:9),field('floor','طبقه واحد',keyboard:TextInputType.number),const SizedBox(height:9),field('floors','تعداد طبقات ساختمان',keyboard:TextInputType.number),const SizedBox(height:9),dropdown<String>('نوع سند',document.isEmpty?null:document,documents.map((x)=>DropdownMenuItem(value:x,child:Text(x))).toList(),(v)=>setState(()=>document=v??''))]),
      section('قیمت و شرایط معامله','مبالغ را به تومان وارد کن',Icons.payments_outlined,[field('price','قیمت کل (تومان)',keyboard:TextInputType.number),const SizedBox(height:9),field('deposit','مبلغ رهن (تومان)',keyboard:TextInputType.number),const SizedBox(height:9),field('rent','اجاره ماهانه (تومان)',keyboard:TextInputType.number),if(selectedTransactions.contains('exchange'))... [const SizedBox(height:9),field('exchange','شرایط و ملک موردنظر برای تهاتر',lines:3),const SizedBox(height:9),field('cash','مابه‌التفاوت نقدی (تومان)',keyboard:TextInputType.number)]]),
      section('امکانات و ویژگی‌های ملک','فقط امکانات واقعی ملک را انتخاب کن',Icons.auto_awesome_outlined,[if(property=='land')... [const Text('ویژگی‌های اختصاصی زمین',style:TextStyle(fontWeight:FontWeight.w800)),Wrap(spacing:5,children:landFeatures.map((x)=>FilterChip(label:Text(x,style:const TextStyle(fontSize:10)),selected:features.contains(x),onSelected:(_)=>setState(()=>features.contains(x)?features.remove(x):features.add(x)))).toList()),const Divider()],...featureGroups.entries.map((g)=>Padding(padding:const EdgeInsets.only(bottom:12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(g.key,style:const TextStyle(fontWeight:FontWeight.w800)),Wrap(spacing:5,runSpacing:2,children:g.value.map((x)=>FilterChip(label:Text(x,style:const TextStyle(fontSize:10)),selected:features.contains(x),onSelected:(_)=>setState(()=>features.contains(x)?features.remove(x):features.add(x)))).toList())]))) ]),
      section('توضیحات ملک','ویژگی‌ها، امکانات و شرایط معامله را شرح بده',Icons.notes_outlined,[field('description','توضیحات ملک',lines:4)]),
      section('اطلاعات آگهی‌دهنده','اطلاعات تماس برای هماهنگی بازدید',Icons.person_outline,[field('contactName','نام آگهی‌دهنده',required:true,validator:(v)=>(v==null||v.trim().length<3)?'نام و نام خانوادگی را وارد کن.':null),const SizedBox(height:9),field('phone','شماره تماس',keyboard:TextInputType.phone,required:true,validator:(v)=>RegExp(r'^\+?[0-9]{10,15}$').hasMatch(digits(v??'').replaceAll(RegExp(r'[\s-]'),''))?null:'شماره تماس معتبر وارد کن.'),const SizedBox(height:9),dropdown<String>('نوع حساب',accountType,const[DropdownMenuItem(value:'individual',child:Text('شخصی')),DropdownMenuItem(value:'agent',child:Text('مشاور املاک')),DropdownMenuItem(value:'agency',child:Text('آژانس املاک'))],(v)=>setState(()=>accountType=v??'individual')),if(accountType=='agency')... [const SizedBox(height:9),field('agency','نام آژانس',required:true)]]),
      section('روزهای امکان بازدید','روزهایی را انتخاب کن که امکان هماهنگی بازدید حضوری وجود دارد.',Icons.calendar_month_outlined,[const Text('خریداران فقط همین روزها را برای انتخاب تاریخ بازدید مشاهده می‌کنند.',style:TextStyle(fontSize:11,color:Colors.black54)),const SizedBox(height:9),Wrap(spacing:7,runSpacing:7,children:[for(final day in [(6,'شنبه'),(7,'یکشنبه'),(1,'دوشنبه'),(2,'سه‌شنبه'),(3,'چهارشنبه'),(4,'پنجشنبه'),(5,'جمعه')])FilterChip(label:Text(day.$2),selected:selectedViewingDays.contains(day.$1),onSelected:(v)=>setState(()=>v?selectedViewingDays.add(day.$1):selectedViewingDays.remove(day.$1)),selectedColor:lime,checkmarkColor:green)])]),
      section('تصاویر و ویدئوهای ملک','حداکثر ۲۰ مگابایت برای هر فایل',Icons.photo_library_outlined,[mediaPicker()]),
      Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:lime.withValues(alpha:.14),borderRadius:BorderRadius.circular(14),border:Border.all(color:lime.withValues(alpha:.5))),child:const Row(children:[Icon(Icons.verified_outlined,color:green),SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('ثبت آگهی کاملاً رایگان است',style:TextStyle(fontWeight:FontWeight.w900)),Text('پس از ثبت، آگهی برای بررسی و تأیید مدیران ارسال می‌شود.',style:TextStyle(fontSize:11,color:Colors.black54))]))])),
      if(message!=null)Padding(padding:const EdgeInsets.only(top:12),child:Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:messageError?Colors.red.withValues(alpha:.08):lime.withValues(alpha:.16),borderRadius:BorderRadius.circular(12)),child:Text(message!,style:TextStyle(color:messageError?Colors.red.shade800:green)))),
      const SizedBox(height:12),SizedBox(height:52,child:FilledButton.icon(onPressed:busy?null:submit,icon:busy?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white)):const Icon(Icons.send_outlined),label:Text(busy?(widget.isEditing?'در حال ذخیره تغییرات...':'در حال ذخیره و ارسال...'):(widget.isEditing?'ذخیره تغییرات و ارسال برای بررسی':'ثبت رایگان آگهی و ارسال برای بررسی')),style:FilledButton.styleFrom(backgroundColor:green,foregroundColor:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14))))),
    ])));
  }
}
