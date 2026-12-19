"use client";
import BrandLogo from "@/components/BrandLogo";

import PremiumSelect from "@/components/PremiumSelect";
import ListingRadiusMap from "@/components/ListingRadiusMap";
import FavoriteButton from "@/components/FavoriteButton";
import ListingAnalyticsTracker from "@/components/ListingAnalyticsTracker";

import { useEffect,useMemo,useState } from "react";
import Link from "next/link";
import { ArrowRight, BedDouble, Building2, CalendarDays, ChevronDown, MapPin, Ruler, Search, SlidersHorizontal } from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import { formatPrice } from "@/lib/format";
import iranLocations from "@/data/iran-locations.json";
import { PROPERTY_CATEGORIES, propertyTypesForCategory } from "@/data/property-categories";

type Listing={id:string;title:string;property_type:string;transaction_type:string;transaction_types:string[];city:string;neighborhood:string|null;area_sqm:number|null;bedrooms:number|null;price_total:number|null;deposit_amount:number|null;rent_amount:number|null;building_year:number|null;published_at:string;vahedyab_listing_media:{storage_path:string;is_cover:boolean}[]};

const transactions=[["sale","فروش"],["rent","رهن و اجاره"],["mortgage_rent","رهن و اجاره قابل تبدیل"],["mortgage","رهن کامل"],["exchange","تهاتر"]];
type LocationRow={id:number;name:string;province_id?:number;county_id?:number};
const provinces=iranLocations.provinces as LocationRow[];
const counties=iranLocations.counties as LocationRow[];
const cities=iranLocations.cities as LocationRow[];
const FEATURE_GROUPS = [
 {id:"interior",title:"امکانات داخل ملک",items:["آسانسور","پارکینگ","انباری","بالکن","تراس","پکیج","شوفاژ","کولر گازی","گرمایش از کف","کابینت MDF","کمد دیواری","نورگیر","بازسازی‌شده","مبله","پنجره دوجداره","آشپزخانه اُپن"]},
 {id:"building",title:"امکانات ساختمان",items:["لابی","لابی‌من","نگهبانی ۲۴ ساعته","دوربین مداربسته","درب ضدسرقت","آیفون تصویری","ژنراتور برق","سیستم اعلام حریق","آسانسور باربر","سالن اجتماعات","سرایداری"]},
 {id:"leisure",title:"امکانات رفاهی و تفریحی",items:["استخر","سونا","جکوزی","سالن ورزشی","روف‌گاردن","فضای سبز","زمین بازی کودکان","باربیکیو","زمین ورزشی"]},
 {id:"utilities",title:"تأسیسات و انرژی",items:["آب مستقل","برق مستقل","گاز شهری","موتورخانه","پنل خورشیدی","مخزن ذخیره آب","سیستم تصفیه آب","اینترنت فیبر نوری"]},
 {id:"security",title:"امنیت و دسترسی",items:["نگهبانی","دوربین امنیتی","ورودی کنترل‌شده","دسترسی آسان به حمل‌ونقل عمومی","دسترسی به مراکز خرید","دسترسی به مدرسه","دسترسی به درمانگاه"]}
];
const LAND_FEATURES = ["سند شش‌دانگ","دیوارکشی‌شده","بر خیابان اصلی","چهاربر","آب چاه","حق‌آبه","باغچه","درختان مثمر","قابلیت ساخت","کاربری مسکونی","کاربری تجاری","کاربری کشاورزی"];
const imageFallback="https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?w=900&q=85";
const numberValue=(value:string)=>Number(value.replace(/[۰-۹]/g,d=>String("۰۱۲۳۴۵۶۷۸۹".indexOf(d))).replace(/[٠-٩]/g,d=>String("٠١٢٣٤٥٦٧٨٩".indexOf(d))).replace(/[^0-9]/g,""));

export default function ListingsPage(){
 const [items,setItems]=useState<Listing[]>([]);const [loading,setLoading]=useState(true);const [error,setError]=useState("");const [count,setCount]=useState(0);const [page,setPage]=useState(0);const [initialized,setInitialized]=useState(false);
 const [radiusFilter,setRadiusFilter]=useState<{latitude:number;longitude:number;radiusKm:number}|null>(null);
 const [transaction,setTransaction]=useState<string[]>([]);const [property,setProperty]=useState("");const [provinceId,setProvinceId]=useState("");const [countyId,setCountyId]=useState("");const [cityId,setCityId]=useState("");const [city,setCity]=useState("");const [min,setMin]=useState("");const [max,setMax]=useState("");const [rentMin,setRentMin]=useState("");const [rentMax,setRentMax]=useState("");const [areaMin,setAreaMin]=useState("");const [areaMax,setAreaMax]=useState("");const [yearMin,setYearMin]=useState("");const [yearMax,setYearMax]=useState("");const [bedrooms,setBedrooms]=useState("");const [sort,setSort]=useState("newest");const [selectedFeatures,setSelectedFeatures]=useState<string[]>([]);
 const pageSize=24;
 useEffect(()=>{
  const p=new URLSearchParams(window.location.search);
  setTransaction((p.get("transaction")||"").split(",").filter(Boolean));setProperty(p.get("property")||"");setProvinceId(p.get("province_id")||"");setCountyId(p.get("county_id")||"");setCityId(p.get("city_id")||"");setCity(p.get("city")||"");setMin(p.get("min")||"");setMax(p.get("max")||"");setRentMin(p.get("rent_min")||"");setRentMax(p.get("rent_max")||"");setAreaMin(p.get("area_min")||"");setAreaMax(p.get("area_max")||"");setYearMin(p.get("year_min")||"");setYearMax(p.get("year_max")||"");setBedrooms(p.get("bedrooms")||"");setSelectedFeatures((p.get("features")||"").split(",").filter(Boolean));setInitialized(true);
 },[]);
 async function search(nextPage=0){
  const supabase=createClient();if(!supabase){setError("اتصال سامانه هنوز پیکربندی نشده است.");setLoading(false);return;}
  setLoading(true);setError("");
  let radiusIds:string[]|null=null;
  if(radiusFilter){
   const {data:nearby,error:nearbyError}=await supabase.rpc("vahedyab_listings_within_radius",{center_lat:radiusFilter.latitude,center_lng:radiusFilter.longitude,radius_meters:radiusFilter.radiusKm*1000});
   if(nearbyError){setError("فیلتر محدوده نقشه با خطا روبه‌رو شد.");setItems([]);setCount(0);setLoading(false);return;}
   radiusIds=((nearby||[]) as {id:string}[]).map(row=>row.id);
   if(!radiusIds.length){setItems([]);setCount(0);setPage(0);setLoading(false);return;}
  }
  if(selectedFeatures.length){
   const {data:matching,error:featureError}=await supabase.rpc("vahedyab_listings_with_features",{selected_features:selectedFeatures});
   if(featureError){setError("فیلتر امکانات ملک با خطا روبه‌رو شد.");setItems([]);setCount(0);setLoading(false);return;}
   const featureIds=((matching||[]) as {id:string}[]).map(row=>row.id);
   if(!featureIds.length){setItems([]);setCount(0);setPage(0);setLoading(false);return;}
   if(radiusIds){const allowed=new Set(radiusIds);radiusIds=featureIds.filter(id=>allowed.has(id));if(!radiusIds.length){setItems([]);setCount(0);setPage(0);setLoading(false);return;}}
   else radiusIds=featureIds;
  }
  let query=supabase.from("vahedyab_listings").select("id,title,property_type,transaction_type,transaction_types,city,neighborhood,area_sqm,bedrooms,price_total,deposit_amount,rent_amount,building_year,published_at,vahedyab_listing_media(storage_path,is_cover)",{count:"exact"}).eq("status","published");
  if(radiusIds)query=query.in("id",radiusIds);
  if(transaction.length)query=query.overlaps("transaction_types",transaction);
  if(property){const matchingTypes=propertyTypesForCategory(property);if(matchingTypes.length===1)query=query.eq("property_type",matchingTypes[0]);else if(matchingTypes.length>1)query=query.in("property_type",matchingTypes);}
  if(provinceId)query=query.eq("province_id",Number(provinceId));
  if(countyId)query=query.eq("county_id",Number(countyId));
  if(cityId)query=query.eq("city_id",Number(cityId));
  const term=city.trim().replace(/[,%()]/g," ");
  if(term)query=query.or("city.ilike.%"+term+"%,neighborhood.ilike.%"+term+"%");
  if(bedrooms)query=query.gte("bedrooms",Number(bedrooms));
  const minValue=numberValue(min)*1000000;const maxValue=numberValue(max)*1000000;
  const isRental=transaction.some(type=>["rent","mortgage_rent","mortgage"].includes(type));
  if(minValue>0)query=query.gte(isRental?"deposit_amount":"price_total",minValue);
  if(maxValue>0)query=query.lte(isRental?"deposit_amount":"price_total",maxValue);
  const rentMinValue=numberValue(rentMin)*1000000;const rentMaxValue=numberValue(rentMax)*1000000;
  if(isRental&&rentMinValue>0)query=query.gte("rent_amount",rentMinValue);
  if(isRental&&rentMaxValue>0)query=query.lte("rent_amount",rentMaxValue);
  const areaMinValue=numberValue(areaMin);const areaMaxValue=numberValue(areaMax);
  if(areaMinValue>0)query=query.gte("area_sqm",areaMinValue);
  if(areaMaxValue>0)query=query.lte("area_sqm",areaMaxValue);
  const yearMinValue=numberValue(yearMin);const yearMaxValue=numberValue(yearMax);
  if(yearMinValue>0)query=query.gte("building_year",yearMinValue);
  if(yearMaxValue>0)query=query.lte("building_year",yearMaxValue);
  if(sort==="price_asc")query=query.order("price_total",{ascending:true,nullsFirst:false});
  else if(sort==="price_desc")query=query.order("price_total",{ascending:false,nullsFirst:false});
  else if(sort==="area_desc")query=query.order("area_sqm",{ascending:false,nullsFirst:false});
  else query=query.order("published_at",{ascending:false});
  const {data,error,count:total}=await query.range(nextPage*pageSize,(nextPage+1)*pageSize-1);
  if(error)setError("دریافت آگهی‌ها با خطا روبه‌رو شد.");
  setItems(prev=>nextPage>0?[...prev,...((data||[]) as Listing[])]:((data||[]) as Listing[]));setCount(total||0);setPage(nextPage);setLoading(false);
 }
 useEffect(()=>{if(initialized)void search(0);},[initialized,transaction,property,provinceId,countyId,cityId,city,min,max,rentMin,rentMax,areaMin,areaMax,yearMin,yearMax,bedrooms,sort,selectedFeatures.join("|"),radiusFilter?.latitude,radiusFilter?.longitude,radiusFilter?.radiusKm]);
 const transactionName=useMemo(()=>transaction.length?transaction.map(type=>transactions.find(x=>x[0]===type)?.[1]||type).join("، "):"همه معاملات",[transaction.join("|")]);
 function applyUrl(){const p=new URLSearchParams();if(transaction.length)p.set("transaction",transaction.join(","));if(property)p.set("property",property);if(provinceId)p.set("province_id",provinceId);if(countyId)p.set("county_id",countyId);if(cityId)p.set("city_id",cityId);if(city)p.set("city",city);if(min)p.set("min",min);if(max)p.set("max",max);if(rentMin)p.set("rent_min",rentMin);if(rentMax)p.set("rent_max",rentMax);if(areaMin)p.set("area_min",areaMin);if(areaMax)p.set("area_max",areaMax);if(yearMin)p.set("year_min",yearMin);if(yearMax)p.set("year_max",yearMax);if(bedrooms)p.set("bedrooms",bedrooms);if(selectedFeatures.length)p.set("features",selectedFeatures.join(","));window.history.replaceState(null,"","/listings"+(p.size?"?"+p.toString():""));}
 return <main className="container" style={{padding:"28px 0 110px"}}>
  <header style={{display:"flex",justifyContent:"space-between",alignItems:"center",gap:12,flexWrap:"wrap"}}><BrandLogo className="brand" /><Link href="/submit" className="btn btn-primary">ثبت آگهی <ArrowRight size={15}/></Link></header>
  <div style={{margin:"28px 0 18px"}}><span className="eyebrow"><Search size={13}/> جست‌وجوی دقیق‌تر</span><h1 style={{fontSize:28,fontWeight:900,margin:"10px 0 4px"}}>فایل‌های ملکی</h1><p style={{fontSize:12,color:"#758078"}}>در میان آگهی‌های منتشرشده، ملک مناسب خودت را پیدا کن.</p></div>
  <section className="search-panel listing-filters">
   <div className="field" style={{gridColumn:"1/-1"}}><label>نوع معامله</label><p style={{fontSize:11,color:"#758078",margin:"3px 0 9px"}}>برای دیدن چند گروه از معاملات، بیش از یک مورد را انتخاب کن.</p><div className="listing-feature-options">{transactions.map(([value,label])=><button type="button" key={value} className={transaction.includes(value)?"listing-feature-chip selected":"listing-feature-chip"} aria-pressed={transaction.includes(value)} onClick={()=>setTransaction(current=>current.includes(value)?current.filter(item=>item!==value):[...current,value])}>{transaction.includes(value)&&<span className="listing-feature-check">✓</span>}{label}</button>)}</div>{transaction.length>0&&<button type="button" className="listing-feature-clear" onClick={()=>setTransaction([])}>پاک کردن انتخاب نوع معامله</button>}</div>
   <label className="field"><label>نوع ملک</label><PremiumSelect value={property} placeholder="همه انواع ملک" options={[{value:"",label:"همه انواع ملک"},...PROPERTY_CATEGORIES.map(category=>({value:category.value,label:category.label}))]} onChange={setProperty}/></label>
   <label className="field"><label>استان</label><PremiumSelect value={provinceId} placeholder="همه استان‌ها" options={[{value:"",label:"همه استان‌ها"},...provinces.map(p=>({value:p.id,label:p.name}))]} onChange={value=>{setProvinceId(value);setCountyId("");setCityId("");}}/></label>
   <label className="field"><label>شهرستان</label><PremiumSelect value={countyId} placeholder="همه شهرستان‌ها" disabled={!provinceId} options={[{value:"",label:"همه شهرستان‌ها"},...counties.filter(c=>c.province_id===Number(provinceId)).map(c=>({value:c.id,label:c.name}))]} onChange={value=>{setCountyId(value);setCityId("");}}/></label>
   <label className="field"><label>شهر / محدوده</label><PremiumSelect value={cityId} placeholder="همه شهرها" disabled={!countyId} options={[{value:"",label:"همه شهرها"},...cities.filter(c=>c.county_id===Number(countyId)).map(c=>({value:c.id,label:c.name}))]} onChange={setCityId}/></label>
   <label className="field"><label>جست‌وجوی محله</label><input value={city} onChange={e=>setCity(e.target.value)} placeholder="مثلاً معالی‌آباد"/></label>
   <label className="field"><label>{transaction.some(type=>["rent","mortgage_rent","mortgage"].includes(type))?"حداقل ودیعه (میلیون تومان)":"حداقل قیمت (میلیون تومان)"}</label><input inputMode="numeric" value={min} onChange={e=>setMin(e.target.value)} placeholder="از"/></label>
   <label className="field"><label>{transaction.some(type=>["rent","mortgage_rent","mortgage"].includes(type))?"حداکثر ودیعه (میلیون تومان)":"حداکثر قیمت (میلیون تومان)"}</label><input inputMode="numeric" value={max} onChange={e=>setMax(e.target.value)} placeholder="تا"/></label>
   {transaction.some(type=>["rent","mortgage_rent","mortgage"].includes(type))&&<><label className="field"><label>حداقل اجاره ماهانه (میلیون تومان)</label><input inputMode="numeric" value={rentMin} onChange={e=>setRentMin(e.target.value)} placeholder="از"/></label><label className="field"><label>حداکثر اجاره ماهانه (میلیون تومان)</label><input inputMode="numeric" value={rentMax} onChange={e=>setRentMax(e.target.value)} placeholder="تا"/></label></>}
   <label className="field"><label>حداقل متراژ (متر مربع)</label><input inputMode="numeric" value={areaMin} onChange={e=>setAreaMin(e.target.value)} placeholder="از"/></label>
   <label className="field"><label>حداکثر متراژ (متر مربع)</label><input inputMode="numeric" value={areaMax} onChange={e=>setAreaMax(e.target.value)} placeholder="تا"/></label>
   <label className="field"><label>حداقل سال ساخت (شمسی)</label><input inputMode="numeric" value={yearMin} onChange={e=>setYearMin(e.target.value)} placeholder="مثلاً ۱۳۹۵"/></label>
   <label className="field"><label>حداکثر سال ساخت (شمسی)</label><input inputMode="numeric" value={yearMax} onChange={e=>setYearMax(e.target.value)} placeholder="مثلاً ۱۴۰۵"/></label>
   <label className="field"><label>حداقل تعداد اتاق</label><PremiumSelect value={bedrooms} placeholder="تعداد خواب" options={[{value:"",label:"مهم نیست"},{value:"1",label:"۱ خواب و بیشتر"},{value:"2",label:"۲ خواب و بیشتر"},{value:"3",label:"۳ خواب و بیشتر"},{value:"4",label:"۴ خواب و بیشتر"}]} onChange={setBedrooms}/></label>
  </section>
  <section className="search-panel listing-feature-filters">
   <div className="listing-feature-heading"><div><span className="eyebrow"><SlidersHorizontal size={13}/> فیلترهای تخصصی</span><h2>ویژگی‌ها و امکانات ملک</h2><p>امکانات موردنظرت را انتخاب کن تا آگهی‌های دارای این ویژگی‌ها نمایش داده شوند.</p></div><div className="listing-feature-count">{selectedFeatures.length.toLocaleString("fa-IR")} انتخاب</div></div>
   {FEATURE_GROUPS.map(group=><div className="listing-feature-group" key={group.id}><h3>{group.title}</h3><div className="listing-feature-options">{group.items.map(feature=><button type="button" key={feature} className={selectedFeatures.includes(feature)?"listing-feature-chip selected":"listing-feature-chip"} aria-pressed={selectedFeatures.includes(feature)} onClick={()=>setSelectedFeatures(current=>current.includes(feature)?current.filter(x=>x!==feature):[...current,feature])}>{selectedFeatures.includes(feature)&&<span className="listing-feature-check">✓</span>}{feature}</button>)}</div></div>)}
   {property==="land"&&<div className="listing-feature-group listing-land-features"><h3>ویژگی‌های اختصاصی زمین</h3><div className="listing-feature-options">{LAND_FEATURES.map(feature=><button type="button" key={feature} className={selectedFeatures.includes(feature)?"listing-feature-chip selected":"listing-feature-chip"} aria-pressed={selectedFeatures.includes(feature)} onClick={()=>setSelectedFeatures(current=>current.includes(feature)?current.filter(x=>x!==feature):[...current,feature])}>{selectedFeatures.includes(feature)&&<span className="listing-feature-check">✓</span>}{feature}</button>)}</div></div>}
   {selectedFeatures.length>0&&<button type="button" className="listing-feature-clear" onClick={()=>setSelectedFeatures([])}>پاک کردن انتخاب امکانات</button>}
  </section>
  <ListingRadiusMap onChange={setRadiusFilter}/>
  <div style={{display:"flex",justifyContent:"space-between",alignItems:"center",gap:10,flexWrap:"wrap",margin:"20px 0 14px"}}><div><b style={{fontSize:14}}>{count.toLocaleString("fa-IR")} فایل</b><span style={{fontSize:11,color:"#758078"}}> {transactionName!=="همه معاملات"?"· "+transactionName:"· همه معاملات"}</span></div><label className="field" style={{display:"flex",alignItems:"center",gap:8}}><SlidersHorizontal size={14}/><PremiumSelect value={sort} placeholder="مرتب‌سازی" options={[{value:"newest",label:"جدیدترین"},{value:"price_asc",label:"ارزان‌ترین"},{value:"price_desc",label:"گران‌ترین"},{value:"area_desc",label:"بیشترین متراژ"}]} onChange={setSort}/></label></div>
  {loading?<div className="empty-listings">در حال جست‌وجو در فایل‌های ملکی...</div>:error?<div className="empty-listings">{error}</div>:items.length?<div className="listing-grid">{items.map((item,index)=>{
   const media=item.vahedyab_listing_media?.find(x=>x.is_cover)||item.vahedyab_listing_media?.[0];const image=media?`${process.env.NEXT_PUBLIC_SUPABASE_URL}/storage/v1/object/public/vahedyab-property-media/${media.storage_path}`:imageFallback;
   const amount=item.transaction_type==="rent"||item.transaction_type==="mortgage_rent"?item.rent_amount:item.transaction_type==="mortgage"?item.deposit_amount:item.price_total;
   const listingTransactions=Array.isArray(item.transaction_types)&&item.transaction_types.length?item.transaction_types:[item.transaction_type];const label=listingTransactions.map(type=>transactions.find(x=>x[0]===type)?.[1]||type).join(" · ")||"ملک";
   return <article className="listing-card vy-property-card" key={item.id}><ListingAnalyticsTracker listingId={item.id} eventType="impression"/><Link className="listing-card-link" href={"/listings/"+item.id}><div className="listing-image vy-property-image"><img src={image} alt={item.title}/><span className="tag">{label}</span><span className="vy-property-type">{item.property_type==="apartment"?"آپارتمان":item.property_type==="house"?"خانه":item.property_type==="villa"?"ویلا":item.property_type==="land"?"زمین":item.property_type==="shop"?"مغازه":item.property_type==="office"?"اداری":item.property_type==="industrial"?"صنعتی":item.property_type==="warehouse"?"انبار":"ملک"}</span>{item.vahedyab_listing_media?.length>1&&<span className="vy-property-media-count">{item.vahedyab_listing_media.length.toLocaleString("fa-IR")} تصویر</span>}</div><div className="listing-body vy-property-body"><div className="vy-property-title-row"><h2 className="listing-title">{item.title}</h2><span className="vy-property-location"><MapPin size={13}/>{[item.city,item.neighborhood].filter(Boolean).join("، ")||"موقعیت ثبت نشده"}</span></div><div className="specs vy-property-specs">{item.area_sqm!==null&&<span className="spec"><Ruler size={12}/> {Number(item.area_sqm).toLocaleString("fa-IR")} متر</span>}{item.bedrooms!==null&&<span className="spec"><BedDouble size={12}/> {Number(item.bedrooms).toLocaleString("fa-IR")} خواب</span>}{item.building_year&&<span className="spec"><CalendarDays size={12}/> ساخت {Number(item.building_year).toLocaleString("fa-IR")}</span>}</div><div className="vy-property-price-row"><div><small>{item.transaction_type==="rent"||item.transaction_type==="mortgage_rent"?"اجاره ماهانه":item.transaction_type==="mortgage"?"مبلغ رهن":"قیمت پیشنهادی"}</small><div className="price">{amount?formatPrice(Number(amount)):"توافقی"} <small>تومان</small></div></div><span className="vy-property-open">جزئیات ملک <span>←</span></span></div></div></Link><FavoriteButton listingId={item.id} compact/></article>;
  })}</div>:<div className="empty-listings">با این مشخصات آگهی‌ای پیدا نشد. فیلترها را تغییر بده.</div>}
  {!loading&&items.length===pageSize&&<div style={{display:"flex",justifyContent:"center",marginTop:24}}><button className="btn btn-soft" onClick={()=>void search(page+1)}>نمایش فایل‌های بیشتر <ChevronDown size={15}/></button></div>}
  <section aria-labelledby="vy-seo-listings-title" style={{margin:"42px 0 0",padding:"22px 20px",border:"1px solid #e2e9e2",borderRadius:18,background:"var(--card, #fff)"}}>
   <h2 id="vy-seo-listings-title" style={{fontSize:18,fontWeight:900,margin:"0 0 8px"}}>جست‌وجوی خرید، فروش، رهن و اجاره ملک در واحد‌یاب</h2>
   <p style={{fontSize:13,lineHeight:2.1,margin:"0 0 14px",color:"var(--muted-foreground,#66736a)"}}>در واحد‌یاب می‌توانید آگهی‌های آپارتمان، خانه، ویلا، زمین و املاک تجاری را بر اساس نوع معامله و موقعیت مکانی بررسی کنید. برای انتخاب آگاهانه‌تر، متراژ، تعداد اتاق، محدوده قیمت و امکانات ملک را با هم مقایسه کنید.</p>
   <nav aria-label="دسته‌بندی‌های جست‌وجوی ملک" style={{display:"flex",flexWrap:"wrap",gap:8,fontSize:12}}>
    {[{label:"خرید آپارتمان",href:"/listings?transaction=sale&property=apartment"},{label:"فروش خانه",href:"/listings?transaction=sale&property=house"},{label:"رهن و اجاره آپارتمان",href:"/listings?transaction=rent&property=apartment"},{label:"خرید ویلا",href:"/listings?transaction=sale&property=villa"},{label:"خرید زمین",href:"/listings?transaction=sale&property=land"},{label:"اجاره ملک تجاری",href:"/listings?transaction=rent&property=shop"}].map(item=><Link key={item.label} href={item.href} style={{padding:"7px 11px",border:"1px solid #dce5dc",borderRadius:999,textDecoration:"none",color:"inherit"}}>{item.label}</Link>)}
   </nav>
  </section>
 </main>;
}