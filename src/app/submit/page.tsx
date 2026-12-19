"use client";
import BrandLogo from "@/components/BrandLogo";

import PremiumSelect from "@/components/PremiumSelect";
import LocationMapPicker from "@/components/LocationMapPicker";

import { useEffect, useMemo, useRef, useState } from "react";
import Link from "next/link";
import { ArrowRight, ImagePlus, Trash2, Film, UploadCloud, Check, Sparkles, ShieldCheck, Building2, Trees, Zap, AlertTriangle } from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import locations from "@/data/iran-locations.json";
import { PROPERTY_CATEGORIES } from "@/data/property-categories";

type LocationRow = { id: number; name: string; province_id?: number; county_id?: number };
const provinces = locations.provinces as LocationRow[];
const counties = locations.counties as LocationRow[];
const cities = locations.cities as LocationRow[];
const toEnglishDigits = (value:string) => value.replace(/[۰-۹]/g,d=>String("۰۱۲۳۴۵۶۷۸۹".indexOf(d))).replace(/[٠-٩]/g,d=>String("٠١٢٣٤٥٦٧٨٩".indexOf(d)));

type PhotoItem = { file: File; url: string };

const FEATURE_GROUPS = [
 {id:"interior",title:"امکانات داخل ملک",description:"ویژگی‌های فضای داخلی و رفاهی",icon:Sparkles,items:["آسانسور","پارکینگ","انباری","بالکن","تراس","پکیج","شوفاژ","کولر گازی","گرمایش از کف","کابینت MDF","کمد دیواری","نورگیر","بازسازی‌شده","مبله","پنجره دوجداره","آشپزخانه اُپن"]},
 {id:"building",title:"امکانات ساختمان",description:"خدمات و تجهیزات مشاعات",icon:Building2,items:["لابی","لابی‌من","نگهبانی ۲۴ ساعته","دوربین مداربسته","درب ضدسرقت","آیفون تصویری","ژنراتور برق","سیستم اعلام حریق","آسانسور باربر","سالن اجتماعات","سرایداری"]},
 {id:"leisure",title:"امکانات رفاهی و تفریحی",description:"فضاهای اختصاصی و تفریحی",icon:Trees,items:["استخر","سونا","جکوزی","سالن ورزشی","روف‌گاردن","فضای سبز","زمین بازی کودکان","باربیکیو","زمین ورزشی"]},
 {id:"utilities",title:"تأسیسات و انرژی",description:"زیرساخت‌ها و تجهیزات فنی",icon:Zap,items:["آب مستقل","برق مستقل","گاز شهری","موتورخانه","پنل خورشیدی","مخزن ذخیره آب","سیستم تصفیه آب","اینترنت فیبر نوری"]},
 {id:"security",title:"امنیت و دسترسی",description:"شرایط ایمنی و موقعیت دسترسی",icon:ShieldCheck,items:["نگهبانی","دوربین امنیتی","ورودی کنترل‌شده","دسترسی آسان به حمل‌ونقل عمومی","دسترسی به مراکز خرید","دسترسی به مدرسه","دسترسی به درمانگاه"]}
];
const LAND_FEATURES = ["سند شش‌دانگ","دیوارکشی‌شده","بر خیابان اصلی","چهاربر","آب چاه","حق‌آبه","باغچه","درختان مثمر","قابلیت ساخت","کاربری مسکونی","کاربری تجاری","کاربری کشاورزی"];
const TRANSACTION_OPTIONS=[{value:"sale",label:"فروش"},{value:"rent",label:"رهن و اجاره"},{value:"mortgage_rent",label:"رهن و اجاره قابل تبدیل"},{value:"mortgage",label:"رهن کامل"},{value:"exchange",label:"تهاتر"}];


// The same validated submission form also supports owner-only editing of existing listings.
export default function SubmitListingPage(){
 const [busy,setBusy]=useState(false);const [message,setMessage]=useState("");const [authChecking,setAuthChecking]=useState(true);
 const [errors,setErrors]=useState<Record<string,string>>({});
 const [errorSummary,setErrorSummary]=useState<string[]>([]);
 const errorText=(key:string)=>errors[key]?<span className="field-error-text" role="alert">{errors[key]}</span>:null;
 const [form,setForm]=useState({title:"",description:"",transaction_type:"sale",property_type:"apartment",province:"فارس",province_id:"107",county_name:"شیراز",county_id:"1070007",city:"شیراز",city_id:"1070007001309",neighborhood:"",area_sqm:"",bedrooms:"",building_year:"",floor_number:"",total_floors:"",district:"",latitude:"",longitude:"",document_type:"",price_total:"",deposit_amount:"",rent_amount:"",exchange_description:"",exchange_cash_difference:"",contact_name:"",contact_phone:""});
 const [selectedTransactionTypes,setSelectedTransactionTypes]=useState<string[]>(["sale"]);
 const toggleTransactionType=(value:string)=>setSelectedTransactionTypes(current=>current.includes(value)?current.filter(item=>item!==value):[...current,value]);
 const [photos,setPhotos]=useState<PhotoItem[]>([]);
 const [editingListingId,setEditingListingId]=useState<string|null>(null);
  const [editingStatus,setEditingStatus]=useState<string|null>(null);
 const [existingMedia,setExistingMedia]=useState<any[]>([]);
 const [removedMedia,setRemovedMedia]=useState<any[]>([]);
 const [selectedFeatures,setSelectedFeatures]=useState<string[]>([]);
 const [selectedViewingDays,setSelectedViewingDays]=useState<number[]>([]);
 const VIEWING_DAYS=[{value:6,label:"شنبه"},{value:7,label:"یکشنبه"},{value:1,label:"دوشنبه"},{value:2,label:"سه‌شنبه"},{value:3,label:"چهارشنبه"},{value:4,label:"پنجشنبه"},{value:5,label:"جمعه"}];
 function toggleFeature(feature:string){setSelectedFeatures(current=>current.includes(feature)?current.filter(item=>item!==feature):[...current,feature]);}
 const photoUrls=useRef<string[]>([]);
 useEffect(()=>()=>{photoUrls.current.forEach(url=>URL.revokeObjectURL(url));},[]);
 useEffect(()=>{let active=true;async function loadForEdit(){const id=new URLSearchParams(window.location.search).get("edit");if(!id)return;const client=createClient();if(!client)return;const {data:{user}}=await client.auth.getUser();if(!user)return;const {data,error}=await client.from("vahedyab_listings").select("*,vahedyab_listing_media(*)").eq("id",id).eq("owner_id",user.id).single();if(error||!data){setMessage("دریافت اطلاعات آگهی برای ویرایش انجام نشد.");return;}if(!active)return;setEditingListingId(id);setEditingStatus(data.status||"draft");setSelectedTransactionTypes(Array.isArray(data.transaction_types)&&data.transaction_types.length?data.transaction_types:[data.transaction_type||"sale"]);setForm({title:data.title||"",description:data.description||"",transaction_type:data.transaction_type||"sale",property_type:data.property_type==="house"||data.property_type==="villa"?"house_villa":data.property_type==="other"?"garden":data.property_type||"apartment",province:data.province||"",province_id:String(data.province_id||""),county_name:data.county_name||"",county_id:String(data.county_id||""),city:data.city||"",city_id:String(data.city_id||""),neighborhood:data.neighborhood||"",area_sqm:data.area_sqm==null?"":String(data.area_sqm),bedrooms:data.bedrooms==null?"":String(data.bedrooms),building_year:data.building_year==null?"":String(data.building_year),floor_number:data.floor_number==null?"":String(data.floor_number),total_floors:data.total_floors==null?"":String(data.total_floors),district:data.district||"",latitude:data.latitude==null?"":String(data.latitude),longitude:data.longitude==null?"":String(data.longitude),document_type:data.document_type||"",price_total:data.price_total==null?"":String(data.price_total),deposit_amount:data.deposit_amount==null?"":String(data.deposit_amount),rent_amount:data.rent_amount==null?"":String(data.rent_amount),exchange_description:data.exchange_description||"",exchange_cash_difference:data.exchange_cash_difference==null?"":String(data.exchange_cash_difference),contact_name:data.contact_name||"",contact_phone:data.contact_phone||""});setSelectedFeatures(Array.isArray(data.features)?data.features:[]);setSelectedViewingDays(Array.isArray(data.viewing_days)?data.viewing_days.map(Number):[]);setExistingMedia([...(data.vahedyab_listing_media||[])].sort((a:any,b:any)=>a.sort_order-b.sort_order));}void loadForEdit();return()=>{active=false;};},[]);
 useEffect(()=>{let active=true;async function verifyAccess(){const client=createClient();if(!client){if(active)setAuthChecking(false);return;}const {data:{user}}=await client.auth.getUser();if(!active)return;if(!user){window.location.replace("/auth?next=%2Fsubmit");return;}const {data:profile}=await client.from("vahedyab_profiles").select("display_name,phone,account_type,agency_name").eq("user_id",user.id).maybeSingle();const complete=!!profile&&profile.display_name.trim().length>=3&&String(profile.phone||"").replace(/[^0-9]/g,"").length>=10&&["individual","agent","agency"].includes(profile.account_type)&&(profile.account_type!=="agency"||!!profile.agency_name?.trim());if(!complete){window.location.replace("/account?complete=1");return;}setAuthChecking(false);}void verifyAccess();return()=>{active=false;};},[]);
 function selectPhotos(files:FileList|null){
  photos.forEach(item=>URL.revokeObjectURL(item.url));
  photoUrls.current=photoUrls.current.filter(url=>!photos.some(item=>item.url===url));
  const selected=Array.from(files||[]);
  const next=selected.map(file=>({file,url:URL.createObjectURL(file)}));
  photoUrls.current.push(...next.map(item=>item.url));
  setPhotos(next);setErrors(p=>({...p,photos:""}));
 }
 function removePhoto(index:number){
  const removed=photos[index];
  if(removed){URL.revokeObjectURL(removed.url);photoUrls.current=photoUrls.current.filter(url=>url!==removed.url);}
  setPhotos(current=>current.filter((_,i)=>i!==index));
 }
 function change(e:React.ChangeEvent<HTMLInputElement|HTMLTextAreaElement|HTMLSelectElement>){const {name,value}=e.target;setForm(p=>({...p,[name]:value}));if(errors[name])setErrors(p=>({...p,[name]:""}));}
 const availableCounties=useMemo(()=>counties.filter(x=>String(x.province_id)===form.province_id),[form.province_id]);
 const availableCities=useMemo(()=>cities.filter(x=>String(x.province_id)===form.province_id&&String(x.county_id)===form.county_id),[form.province_id,form.county_id]);
 function changeProvince(value:string){const selected=provinces.find(x=>String(x.id)===value);setForm(p=>({...p,province_id:value,province:selected?.name||"",county_id:"",county_name:"",city_id:"",city:""}));setErrors(p=>({...p,province_id:"",county_id:"",city_id:""}));}
 function changeCounty(value:string){const selected=counties.find(x=>String(x.id)===value);setForm(p=>({...p,county_id:value,county_name:selected?.name||"",city_id:"",city:""}));setErrors(p=>({...p,county_id:"",city_id:""}));}
 function changeCity(value:string){const selected=cities.find(x=>String(x.id)===value);setForm(p=>({...p,city_id:value,city:selected?.name||""}));setErrors(p=>({...p,city_id:""}));}
 async function submit(e:React.FormEvent){
  e.preventDefault();setMessage("");setErrors({});setErrorSummary([]);
  const normalizedYear=toEnglishDigits(form.building_year).trim();
  const nextErrors:Record<string,string>={};
  if(form.title.trim().length<8)nextErrors.title="عنوان آگهی باید حداقل ۸ نویسه داشته باشد.";
   if(!selectedTransactionTypes.length)nextErrors.transaction_types="حداقل یک نوع معامله انتخاب کنید.";
  if(!form.province_id)nextErrors.province_id="استان ملک را انتخاب کنید.";
  if(!form.county_id)nextErrors.county_id="شهرستان ملک را انتخاب کنید.";
  if(!form.city_id)nextErrors.city_id="شهر ملک را انتخاب کنید.";
  const selectedLatitude=Number(form.latitude);
  const selectedLongitude=Number(form.longitude);
  if(!form.latitude.trim()||!form.longitude.trim()||!Number.isFinite(selectedLatitude)||!Number.isFinite(selectedLongitude)||selectedLatitude<24||selectedLatitude>40||selectedLongitude<44||selectedLongitude>64||(selectedLatitude===0&&selectedLongitude===0))nextErrors.location="موقعیت معتبر ملک را داخل محدوده ایران روی نقشه انتخاب کنید.";
  if(normalizedYear&&(Number(normalizedYear)<1300||Number(normalizedYear)>1500||!/^[0-9]+$/.test(normalizedYear)))nextErrors.building_year="سال ساخت باید عددی و بین ۱۳۰۰ تا ۱۵۰۰ باشد.";
  if(form.area_sqm&&(!Number.isFinite(Number(form.area_sqm))||Number(form.area_sqm)<1))nextErrors.area_sqm="متراژ باید عددی بزرگ‌تر از صفر باشد.";
  if(form.bedrooms&&(!Number.isInteger(Number(form.bedrooms))||Number(form.bedrooms)<0))nextErrors.bedrooms="تعداد اتاق باید عدد صحیح و صفر یا بیشتر باشد.";
  if(form.floor_number&&(!Number.isInteger(Number(form.floor_number))||Number(form.floor_number)<-2))nextErrors.floor_number="شماره طبقه معتبر نیست.";
  if(form.total_floors&&(!Number.isInteger(Number(form.total_floors))||Number(form.total_floors)<1))nextErrors.total_floors="تعداد طبقات باید حداقل یک باشد.";
  for(const key of ["price_total","deposit_amount","rent_amount","exchange_cash_difference"]){const value=form[key as keyof typeof form];if(value&&(!Number.isFinite(Number(value))||Number(value)<0))nextErrors[key]="مبلغ نمی‌تواند منفی یا نامعتبر باشد.";}
  if(!form.contact_name.trim())nextErrors.contact_name="نام آگهی‌دهنده را وارد کنید.";
  const phone=toEnglishDigits(form.contact_phone).replace(/[\s-]/g,"");
  if(!phone)nextErrors.contact_phone="شماره تماس را وارد کنید.";else if(!/^\+?[0-9]{8,15}$/.test(phone))nextErrors.contact_phone="شماره تماس باید بین ۸ تا ۱۵ رقم باشد.";
  if(photos.some(item=>!["image/jpeg","image/png","image/webp","image/avif","video/mp4","video/webm"].includes(item.file.type)))nextErrors.photos="فرمت یکی از فایل‌ها پشتیبانی نمی‌شود.";
  if(photos.some(item=>item.file.size>20*1024*1024))nextErrors.photos="حجم هر فایل نباید بیشتر از ۲۰ مگابایت باشد.";
  if(Object.keys(nextErrors).length){
   setErrors(nextErrors);
   const labels:Record<string,string>={title:"عنوان آگهی",province_id:"استان",county_id:"شهرستان",city_id:"شهر",location:"موقعیت روی نقشه",building_year:"سال ساخت",area_sqm:"متراژ",bedrooms:"تعداد اتاق",floor_number:"طبقه واحد",total_floors:"تعداد طبقات",price_total:"قیمت کل",deposit_amount:"مبلغ رهن",rent_amount:"اجاره ماهانه",exchange_cash_difference:"مابه‌التفاوت نقدی",contact_name:"نام آگهی‌دهنده",contact_phone:"شماره تماس",photos:"فایل‌های رسانه‌ای"};
   setErrorSummary(Object.keys(nextErrors).map(key=>labels[key]||key));
   window.setTimeout(()=>document.querySelector('[data-invalid="true"]')?.scrollIntoView({behavior:"smooth",block:"center"}),80);
   return;
  }
  setBusy(true);
  try{
   const supabase=createClient();
   if(!supabase){setMessage("اتصال سامانه برقرار نشد. لطفاً کمی بعد دوباره تلاش کنید.");return;}
   const {data:{user},error:authError}=await supabase.auth.getUser();
   if(authError||!user){window.location.href="/auth";return;}
   const listingPayload={title:form.title.trim(),description:form.description,transaction_type:selectedTransactionTypes[0],transaction_types:selectedTransactionTypes,property_type:form.property_type==="house_villa"?"house":form.property_type==="garden"?"other":form.property_type,features:selectedFeatures,viewing_days:selectedViewingDays,province:form.province,province_id:Number(form.province_id),county_name:form.county_name,county_id:Number(form.county_id),city:form.city,city_id:Number(form.city_id),neighborhood:form.neighborhood||null,area_sqm:form.area_sqm?Number(form.area_sqm):null,bedrooms:form.bedrooms?Number(form.bedrooms):null,building_year:normalizedYear?Number(normalizedYear):null,floor_number:form.floor_number?Number(form.floor_number):null,total_floors:form.total_floors?Number(form.total_floors):null,district:form.district||null,latitude:Number(form.latitude),longitude:Number(form.longitude),document_type:form.document_type||null,exchange_description:form.exchange_description||null,exchange_cash_difference:form.exchange_cash_difference?Number(form.exchange_cash_difference):null,price_total:form.price_total?Number(form.price_total):null,deposit_amount:form.deposit_amount?Number(form.deposit_amount):null,rent_amount:form.rent_amount?Number(form.rent_amount):null,contact_name:form.contact_name.trim(),contact_phone:phone,updated_at:new Date().toISOString()};
   let listing:any=null;let error:any=null;
   if(editingListingId){const result=await supabase.from("vahedyab_listings").update(listingPayload).eq("id",editingListingId).eq("owner_id",user.id).select("id").single();listing=result.data;error=result.error;}
   else{const result=await supabase.from("vahedyab_listings").insert({...listingPayload,owner_id:user.id,status:"draft",payment_status:"free"}).select("id").single();listing=result.data;error=result.error;}
   if(error||!listing){
    const detail=error?.message||"خطای نامشخص";
    setMessage(detail.toLowerCase().includes("row-level security")?"اجازه ثبت آگهی برای این حساب صادر نشد. لطفاً دوباره وارد حساب شوید.":detail.toLowerCase().includes("duplicate")?"این آگهی قبلاً ثبت شده است. اطلاعات را بررسی کنید.":"ثبت اطلاعات آگهی با مشکل روبه‌رو شد. لطفاً اطلاعات را بررسی و دوباره تلاش کنید.");
    setErrorSummary(["ثبت اطلاعات آگهی"]);setErrors({submit:"ثبت اطلاعات آگهی با مشکل روبه‌رو شد."});return;
   }
   const uploadFailures:string[]=[];
   if(editingListingId&&removedMedia.length){for(const media of removedMedia){await supabase.storage.from("vahedyab-property-media").remove([media.storage_path]);await supabase.from("vahedyab_listing_media").delete().eq("id",media.id).eq("owner_id",user.id);}}
   
   for(let i=0;i<photos.length;i++){
    const file=photos[i].file;const safe=file.name.replace(/[^\\w.-]/g,"_");const path=`${user.id}/${listing.id}/${Date.now()}-${i}-${safe}`;
    const upload=await supabase.storage.from("vahedyab-property-media").upload(path,file,{upsert:false});
    if(upload.error){uploadFailures.push(file.name);continue;}
    const mediaInsert=await supabase.from("vahedyab_listing_media").insert({listing_id:listing.id,owner_id:user.id,storage_path:path,media_type:file.type.startsWith("video/")?"video":"image",sort_order:existingMedia.length+i,is_cover:existingMedia.length===0&&i===0});
    if(mediaInsert.error)uploadFailures.push(file.name);
   }
   if(uploadFailures.length){
    setMessage("بارگذاری برخی فایل‌ها کامل نشد: "+uploadFailures.join("، ")+"؛ آگهی به‌صورت پیش‌نویس ذخیره شد. فایل‌ها را بررسی و دوباره تلاش کن.");
    return;
   }
   if(!editingListingId){const {data:submitted,error:submitError}=await supabase.from("vahedyab_listings").update({status:"pending_review",updated_at:new Date().toISOString()}).eq("id",listing.id).eq("owner_id",user.id).eq("status","draft").select("id").single();if(submitError||!submitted){setMessage("آگهی ذخیره شد، اما ارسال آن برای بررسی انجام نشد. از حساب کاربری دوباره تلاش کن.");return;}}
   else{const {data:current,error:currentError}=await supabase.from("vahedyab_listings").select("status").eq("id",listing.id).eq("owner_id",user.id).single();if(currentError||!current){setMessage("اطلاعات ذخیره شد، اما وضعیت آگهی برای ارسال قابل بررسی نیست. دوباره تلاش کن.");return;}if(current.status==="draft"){const {data:submittedDraft,error:submitDraftError}=await supabase.from("vahedyab_listings").update({status:"pending_review",payment_status:"free",updated_at:new Date().toISOString()}).eq("id",listing.id).eq("owner_id",user.id).eq("status","draft").select("id,status").single();if(submitDraftError||!submittedDraft||submittedDraft.status!=="pending_review"){setMessage("تغییرات ذخیره شد، اما ارسال آگهی برای بررسی تأیید نشد. وضعیت آگهی همچنان پیش‌نویس است؛ دوباره تلاش کن.");return;}setEditingStatus("pending_review");}else if(current.status==="rejected"){const {error:resubmitError}=await supabase.rpc("vahedyab_resubmit_paid_listing",{p_listing_id:listing.id});if(resubmitError){setMessage("اطلاعات ذخیره شد اما ارسال مجدد انجام نشد: "+resubmitError.message);return;}setEditingStatus("pending_review");}}
   setMessage(editingListingId&&editingStatus==="draft"?"پیش‌نویس با موفقیت ذخیره و برای بررسی مدیران ارسال شد.":editingListingId&&editingStatus==="rejected"?"تغییرات ذخیره و آگهی برای بررسی مجدد ارسال شد.":editingListingId?"تغییرات آگهی با موفقیت ذخیره شد.":"آگهی با موفقیت و بدون پرداخت ثبت شد و برای بررسی مدیران ارسال شد.");
   window.setTimeout(()=>window.location.assign("/account"),900);
  }catch{setMessage("ارتباط با سرور با مشکل روبه‌رو شد. اتصال اینترنت را بررسی کنید و دوباره تلاش کنید.");}
  finally{setBusy(false);}
 }
 const inputStyle={width:"100%",border:0,outline:0,background:"transparent",fontSize:13};
 if(authChecking)return <main className="container" style={{minHeight:"60vh",display:"grid",placeItems:"center",padding:30}}><p style={{color:"#758078",fontSize:13}}>در حال بررسی ورود به حساب کاربری...</p></main>;
 return <main style={{minHeight:"100vh",padding:"25px 0 100px"}}><div className="container" style={{maxWidth:820}}>
  <BrandLogo className="brand" />
  <h1 style={{fontSize:27,fontWeight:900,margin:"28px 0 6px"}}>{editingListingId?"ویرایش کامل آگهی":"ملکت را معرفی کن"}</h1><p style={{color:"#758078",fontSize:13,margin:"0 0 22px"}}>{editingListingId?"تمام اطلاعات، امکانات و تصاویر آگهی را در همین فرم تغییر بده.":"اطلاعات دقیق‌تر کمک می‌کند خریدار یا مستأجر مناسب‌تری پیداکنی."}</p>
  <form noValidate onSubmit={submit} className="search-panel" style={{display:"grid",gridTemplateColumns:"repeat(2,minmax(0,1fr))",gap:12}}>
   <label className="field" data-invalid={!!errors.title} style={{gridColumn:"1/-1"}}><label>عنوان آگهی</label><input style={inputStyle} required minLength={8} name="title" value={form.title} onChange={change} aria-invalid={!!errors.title} placeholder="مثلاً آپارتمان نورگیر در معالی‌آباد"/>{errorText("title")}</label>
   <div className="field" style={{gridColumn:"1/-1"}}><label>نوع معامله</label><p style={{fontSize:11,color:"#758078",margin:"3px 0 9px"}}>می‌توانید یک یا چند نوع معامله را هم‌زمان انتخاب کنید.</p><div className="property-feature-options">{TRANSACTION_OPTIONS.map(option=><button type="button" key={option.value} className={selectedTransactionTypes.includes(option.value)?"property-feature-chip selected":"property-feature-chip"} aria-pressed={selectedTransactionTypes.includes(option.value)} onClick={()=>toggleTransactionType(option.value)}>{selectedTransactionTypes.includes(option.value)&&<Check size={14}/ >}{option.label}</button>)}</div>{errorText("transaction_types")}</div>
   <label className="field"><label>نوع ملک</label><PremiumSelect style={inputStyle} name="property_type" value={form.property_type} placeholder="نوع ملک" options={PROPERTY_CATEGORIES.map(category=>({value:category.value,label:category.label}))} onChange={value=>change({target:{name:"property_type",value}} as any)}/></label>
   <label className="field" data-invalid={!!errors.province_id}><label>استان</label><PremiumSelect style={inputStyle} name="province_id" value={form.province_id} placeholder="انتخاب استان" required options={provinces.map(x=>({value:x.id,label:x.name}))} onChange={changeProvince}/>{errorText("province_id")}</label>
   <label className="field" data-invalid={!!errors.county_id}><label>شهرستان</label><PremiumSelect style={inputStyle} name="county_id" value={form.county_id} placeholder="انتخاب شهرستان" disabled={!form.province_id} required options={availableCounties.map(x=>({value:x.id,label:x.name}))} onChange={changeCounty}/>{errorText("county_id")}</label>
   <label className="field" data-invalid={!!errors.city_id}><label>شهر</label><PremiumSelect style={inputStyle} name="city_id" value={form.city_id} placeholder="انتخاب شهر" disabled={!form.county_id} required options={availableCities.map(x=>({value:x.id,label:x.name}))} onChange={changeCity}/>{errorText("city_id")}</label>
   <label className="field"><label>منطقه / ناحیه</label><input style={inputStyle} name="district" value={form.district} onChange={change} placeholder="مثلاً منطقه ۶"/></label>
   <label className="field"><label>محله</label><input style={inputStyle} name="neighborhood" value={form.neighborhood} onChange={change} placeholder="نام محله"/></label>
   <div style={{gridColumn:"1/-1"}} data-invalid={!!errors.location}><LocationMapPicker latitude={form.latitude} longitude={form.longitude} onChange={(latitude,longitude)=>{setForm(p=>({...p,latitude,longitude}));setErrors(p=>({...p,location:""}));}}/><input type="hidden" name="latitude" value={form.latitude}/><input type="hidden" name="longitude" value={form.longitude}/>{errorText("location")}</div>
   <label className="field" data-invalid={!!errors.area_sqm}><label>متراژ (متر مربع)</label><input style={inputStyle} type="number" min="1" name="area_sqm" value={form.area_sqm} onChange={change}/>{errorText("area_sqm")}</label>
   <label className="field" data-invalid={!!errors.bedrooms}><label>تعداد اتاق</label><input style={inputStyle} type="number" min="0" name="bedrooms" value={form.bedrooms} onChange={change}/>{errorText("bedrooms")}</label>
   <label className="field" data-invalid={!!errors.building_year}><label>سال ساخت (شمسی)</label><input style={inputStyle} type="text" inputMode="numeric" name="building_year" value={form.building_year} onChange={change} placeholder="مثلاً ۱۴۰۰"/>{errorText("building_year")}</label>
   <label className="field" data-invalid={!!errors.floor_number}><label>طبقه واحد</label><input style={inputStyle} type="number" min="-2" name="floor_number" value={form.floor_number} onChange={change}/>{errorText("floor_number")}</label>
   <label className="field" data-invalid={!!errors.total_floors}><label>تعداد طبقات ساختمان</label><input style={inputStyle} type="number" min="1" name="total_floors" value={form.total_floors} onChange={change}/>{errorText("total_floors")}</label>
   <label className="field"><label>نوع سند</label><PremiumSelect style={inputStyle} name="document_type" value={form.document_type} placeholder="نوع سند" options={[{value:"",label:"انتخاب نشده"},{value:"شش‌دانگ",label:"شش‌دانگ"},{value:"تک‌برگ",label:"تک‌برگ"},{value:"قولنامه‌ای",label:"قولنامه‌ای"},{value:"اوقافی",label:"اوقافی"},{value:"سایر",label:"سایر"}]} onChange={value=>change({target:{name:"document_type",value}} as any)}/></label>
   <label className="field" data-invalid={!!errors.price_total}><label>قیمت کل (تومان)</label><input style={inputStyle} type="number" min="0" name="price_total" value={form.price_total} onChange={change}/>{errorText("price_total")}</label>
   <label className="field" data-invalid={!!errors.deposit_amount}><label>مبلغ رهن (تومان)</label><input style={inputStyle} type="number" min="0" name="deposit_amount" value={form.deposit_amount} onChange={change}/>{errorText("deposit_amount")}</label>
   <label className="field" data-invalid={!!errors.rent_amount}><label>اجاره ماهانه (تومان)</label><input style={inputStyle} type="number" min="0" name="rent_amount" value={form.rent_amount} onChange={change}/>{errorText("rent_amount")}</label>
   {selectedTransactionTypes.includes("exchange")&&<><label className="field" style={{gridColumn:"1/-1"}}><label>شرایط و ملک موردنظر برای تهاتر</label><textarea style={{...inputStyle,minHeight:80}} name="exchange_description" value={form.exchange_description} onChange={change} placeholder="چه ملکی را برای معاوضه می‌پذیرید؟"/></label><label className="field" data-invalid={!!errors.exchange_cash_difference}><label>مابه‌التفاوت نقدی (تومان)</label><input style={inputStyle} type="number" name="exchange_cash_difference" value={form.exchange_cash_difference} onChange={change}/>{errorText("exchange_cash_difference")}</label></>}

   <section className="search-panel" style={{gridColumn:"1/-1",padding:16,border:"1px solid #e4eadf",borderRadius:16}}><div style={{fontWeight:900,marginBottom:6}}>روزهای امکان بازدید</div><p style={{fontSize:12,color:"#758078",margin:"0 0 12px"}}>روزهایی را انتخاب کنید که امکان هماهنگی بازدید حضوری ملک وجود دارد. خریداران فقط همین روزها را برای انتخاب تاریخ مشاهده می‌کنند.</p><div className="property-feature-options">{VIEWING_DAYS.map(day=><button type="button" key={day.value} className={selectedViewingDays.includes(day.value)?"property-feature-chip selected":"property-feature-chip"} aria-pressed={selectedViewingDays.includes(day.value)} onClick={()=>setSelectedViewingDays(current=>current.includes(day.value)?current.filter(value=>value!==day.value):[...current,day.value])}>{selectedViewingDays.includes(day.value)&&<Check size={14}/ >}{day.label}</button>)}</div>{selectedViewingDays.length===0&&<small style={{display:"block",color:"#9a6a2b",marginTop:9}}>تا زمان انتخاب روز، امکان ثبت درخواست بازدید برای این آگهی نمایش داده نمی‌شود.</small>}</section>
   <section className="property-features-editor" style={{gridColumn:"1/-1"}}>
    <div className="property-features-heading"><span className="property-features-heading-icon"><Sparkles size={19}/></span><div><h2>امکانات و ویژگی‌های ملک</h2><p>هر موردی که ملک شما دارد انتخاب کنید تا در صفحه آگهی به خریداران نمایش داده شود.</p></div><span className="property-features-count">{selectedFeatures.length.toLocaleString("fa-IR")} انتخاب</span></div>
    {form.property_type==="land"&&<div className="property-feature-group"><div className="property-feature-group-title"><Trees size={16}/><div><strong>ویژگی‌های زمین</strong><small>مشخصات و قابلیت‌های زمین</small></div></div><div className="property-feature-options">{LAND_FEATURES.map(feature=><button type="button" key={feature} className={selectedFeatures.includes(feature)?"property-feature-chip selected":"property-feature-chip"} aria-pressed={selectedFeatures.includes(feature)} onClick={()=>toggleFeature(feature)}>{selectedFeatures.includes(feature)&&<Check size={14}/ >}{feature}</button>)}</div></div>}
    {FEATURE_GROUPS.map(group=>{const Icon=group.icon;return <div className="property-feature-group" key={group.id}><div className="property-feature-group-title"><Icon size={16}/><div><strong>{group.title}</strong><small>{group.description}</small></div></div><div className="property-feature-options">{group.items.map(feature=><button type="button" key={feature} className={selectedFeatures.includes(feature)?"property-feature-chip selected":"property-feature-chip"} aria-pressed={selectedFeatures.includes(feature)} onClick={()=>toggleFeature(feature)}>{selectedFeatures.includes(feature)&&<Check size={14}/ >}{feature}</button>)}</div></div>})}
    <div className="property-features-footer"><ShieldCheck size={15}/> فقط امکانات واقعی ملک را انتخاب کنید تا اطلاعات آگهی دقیق و قابل اعتماد باشد.</div>
   </section>
   <label className="field" style={{gridColumn:"1/-1"}}><label>توضیحات ملک</label><textarea style={{...inputStyle,minHeight:100,resize:"vertical"}} name="description" value={form.description} onChange={change} placeholder="ویژگی‌ها، امکانات و شرایط معامله..."/></label>
   <label className="field" data-invalid={!!errors.contact_name}><label>نام آگهی‌دهنده</label><input style={inputStyle} name="contact_name" value={form.contact_name} onChange={change} required/>{errorText("contact_name")}</label>
   <label className="field" data-invalid={!!errors.contact_phone}><label>شماره تماس</label><input style={inputStyle} name="contact_phone" value={form.contact_phone} onChange={change} required inputMode="tel"/>{errorText("contact_phone")}</label>
   <div className="field upload-field" style={{gridColumn:"1/-1"}}>{existingMedia.length>0&&<><label className="upload-field-label">رسانه‌های فعلی آگهی</label><div className="photo-preview-grid">{existingMedia.map((media:any,index:number)=><div className="photo-preview-item" key={media.id}>{media.media_type==="video"?<video className="photo-preview-media" src={process.env.NEXT_PUBLIC_SUPABASE_URL+"/storage/v1/object/public/vahedyab-property-media/"+media.storage_path} muted playsInline/>:<img className="photo-preview-media" src={process.env.NEXT_PUBLIC_SUPABASE_URL+"/storage/v1/object/public/vahedyab-property-media/"+media.storage_path} alt={"رسانه فعلی "+(index+1)}/>}<span className="photo-preview-index">{index+1}</span><button type="button" className="photo-preview-remove" onClick={()=>{setRemovedMedia(p=>[...p,media]);setExistingMedia(p=>p.filter(x=>x.id!==media.id));}} aria-label="حذف رسانه فعلی"><Trash2 size={15}/></button></div>)}</div></>}</div><div className="field upload-field" data-invalid={!!errors.photos} style={{gridColumn:"1/-1"}}><label className="upload-field-label"><ImagePlus size={15}/> تصاویر ملک (حداکثر ۲۰ مگابایت برای هر فایل)</label><input id="property-media-upload" className="upload-file-input-hidden" type="file" accept="image/jpeg,image/png,image/webp,image/avif,video/mp4,video/webm" multiple onChange={e=>selectPhotos(e.target.files)}/><label className="upload-picker-card" htmlFor="property-media-upload"><span className="upload-picker-icon"><UploadCloud size={23}/></span><span className="upload-picker-copy"><strong>تصاویر و ویدئوهای ملک را انتخاب کن</strong><small>فایل‌ها را از دستگاهت انتخاب کن و پیش‌نمایششان را همین‌جا ببین</small><span className="upload-picker-formats">JPG · PNG · WEBP · MP4 · WEBM</span></span><span className="upload-picker-action"><ImagePlus size={15}/> انتخاب فایل</span></label>{photos.length>0&&<div className="photo-preview-grid" aria-live="polite">{photos.map((photo,index)=><div className="photo-preview-item" key={`${photo.file.name}-${photo.file.lastModified}-${index}`}>{photo.file.type.startsWith("video/")?<video className="photo-preview-media" src={photo.url} muted playsInline/>:<img className="photo-preview-media" src={photo.url} alt={`پیش‌نمایش تصویر ${index+1}`}/>}<span className="photo-preview-index">{index+1}</span><button type="button" className="photo-preview-remove" onClick={()=>removePhoto(index)} aria-label={`حذف فایل ${photo.file.name}`} title="حذف فایل"><Trash2 size={15}/></button><span className="photo-preview-name">{photo.file.name}</span>{photo.file.type.startsWith("video/")&&<span className="photo-preview-video"><Film size={11}/> ویدئو</span>}</div>)}</div>}<p className="upload-field-hint">{photos.length?`${photos.length.toLocaleString("fa-IR")} فایل برای آگهی انتخاب شده است.` :"پس از انتخاب فایل‌ها، پیش‌نمایش آن‌ها در همین بخش نمایش داده می‌شود."}</p>{errorText("photos")}</div>
   {errorSummary.length>0&&<section className="submit-error-summary" role="alert" aria-live="assertive" aria-labelledby="submit-error-title" style={{gridColumn:"1/-1"}}><div className="submit-error-top"><span className="submit-error-icon"><AlertTriangle size={21}/></span><div className="submit-error-heading"><strong id="submit-error-title">چند مورد نیاز به اصلاح دارد</strong><span>برای ارسال آگهی، موارد زیر را بررسی و تکمیل کن.</span></div><span className="submit-error-count">{errorSummary.length.toLocaleString("fa-IR")} مورد</span></div><div className="submit-error-list">{errorSummary.map((item,index)=><div className="submit-error-item" key={item}><span className="submit-error-item-mark">{(index+1).toLocaleString("fa-IR")}</span><span>{item}</span><span className="submit-error-item-status">نیازمند بررسی</span></div>)}</div><div className="submit-error-foot"><span className="submit-error-dot"/><span>فیلدهای دارای خطا با کادر مشخص شده‌اند و توضیح هرکدام کنار همان فیلد نمایش داده می‌شود.</span></div></section>}{message&&<p role="status" className={message.includes("موفقیت")?"submit-success-message":"submit-server-message"} style={{gridColumn:"1/-1"}}>{message}</p>}
   <section className="listing-publish-free" style={{gridColumn:"1/-1",display:"flex",alignItems:"center",gap:12,padding:"14px 16px",borderRadius:16,background:"rgba(132,204,22,.08)",border:"1px solid rgba(132,204,22,.2)"}}><div style={{width:36,height:36,borderRadius:12,display:"grid",placeItems:"center",background:"rgba(132,204,22,.14)",color:"#65a30d",fontSize:20,fontWeight:900}}>✓</div><div><strong style={{display:"block",fontSize:14}}>ثبت آگهی کاملاً رایگان است</strong><span style={{display:"block",fontSize:12,color:"#758078",marginTop:3}}>پس از ثبت، آگهی برای بررسی و تأیید مدیران ارسال می‌شود.</span></div></section>
   <button className="btn btn-primary" type="submit" disabled={busy} style={{gridColumn:"1/-1",padding:15}}>{busy?"در حال ذخیره و ارسال...":editingListingId&&editingStatus==="draft"?"ذخیره و ارسال برای بررسی":editingListingId&&editingStatus==="rejected"?"ذخیره و ارسال مجدد برای بررسی":editingListingId?"ذخیره تغییرات آگهی":"ثبت رایگان آگهی و ارسال برای بررسی"} <ArrowRight size={16}/></button>
  </form>
 </div></main>;
}