"use client";

import PremiumSelect from "@/components/PremiumSelect";
import LocationMapPicker from "@/components/LocationMapPicker";

import { useEffect, useMemo, useRef, useState } from "react";
import Link from "next/link";
import { ArrowRight, ImagePlus, Trash2, Film, UploadCloud } from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import locations from "@/data/iran-locations.json";

type LocationRow = { id: number; name: string; province_id?: number; county_id?: number };
const provinces = locations.provinces as LocationRow[];
const counties = locations.counties as LocationRow[];
const cities = locations.cities as LocationRow[];
const toEnglishDigits = (value:string) => value.replace(/[۰-۹]/g,d=>String("۰۱۲۳۴۵۶۷۸۹".indexOf(d))).replace(/[٠-٩]/g,d=>String("٠١٢٣٤٥٦٧٨٩".indexOf(d)));

type PhotoItem = { file: File; url: string };

export default function SubmitListingPage(){
 const [busy,setBusy]=useState(false);const [message,setMessage]=useState("");
 const [form,setForm]=useState({title:"",description:"",transaction_type:"sale",property_type:"apartment",province:"فارس",province_id:"107",county_name:"شیراز",county_id:"1070007",city:"شیراز",city_id:"1070007001309",neighborhood:"",area_sqm:"",bedrooms:"",building_year:"",floor_number:"",total_floors:"",district:"",latitude:"",longitude:"",document_type:"",price_total:"",deposit_amount:"",rent_amount:"",exchange_description:"",exchange_cash_difference:"",contact_name:"",contact_phone:""});
 const [photos,setPhotos]=useState<PhotoItem[]>([]);
 const photoUrls=useRef<string[]>([]);
 useEffect(()=>()=>{photoUrls.current.forEach(url=>URL.revokeObjectURL(url));},[]);
 function selectPhotos(files:FileList|null){
  photos.forEach(item=>URL.revokeObjectURL(item.url));
  photoUrls.current=photoUrls.current.filter(url=>!photos.some(item=>item.url===url));
  const selected=Array.from(files||[]);
  const next=selected.map(file=>({file,url:URL.createObjectURL(file)}));
  photoUrls.current.push(...next.map(item=>item.url));
  setPhotos(next);
 }
 function removePhoto(index:number){
  const removed=photos[index];
  if(removed){URL.revokeObjectURL(removed.url);photoUrls.current=photoUrls.current.filter(url=>url!==removed.url);}
  setPhotos(current=>current.filter((_,i)=>i!==index));
 }
 function change(e:React.ChangeEvent<HTMLInputElement|HTMLTextAreaElement|HTMLSelectElement>){setForm(p=>({...p,[e.target.name]:e.target.value}));}
 const availableCounties=useMemo(()=>counties.filter(x=>String(x.province_id)===form.province_id),[form.province_id]);
 const availableCities=useMemo(()=>cities.filter(x=>String(x.province_id)===form.province_id&&String(x.county_id)===form.county_id),[form.province_id,form.county_id]);
 function changeProvince(value:string){const selected=provinces.find(x=>String(x.id)===value);setForm(p=>({...p,province_id:value,province:selected?.name||"",county_id:"",county_name:"",city_id:"",city:""}));}
 function changeCounty(value:string){const selected=counties.find(x=>String(x.id)===value);setForm(p=>({...p,county_id:value,county_name:selected?.name||"",city_id:"",city:""}));}
 function changeCity(value:string){const selected=cities.find(x=>String(x.id)===value);setForm(p=>({...p,city_id:value,city:selected?.name||""}));}
 async function submit(e:React.FormEvent){
  e.preventDefault();
  const normalizedYear=toEnglishDigits(form.building_year).trim();
  if(!form.latitude||!form.longitude){setMessage("لطفاً موقعیت دقیق ملک را روی نقشه انتخاب کنید.");return;}
  if(normalizedYear&&(Number(normalizedYear)<1300||Number(normalizedYear)>1500||!/^[0-9]+$/.test(normalizedYear))){setMessage("سال ساخت را به شمسی و بین ۱۳۰۰ تا ۱۵۰۰ وارد کنید.");return;}
  setBusy(true);setMessage("");
  const supabase=createClient();if(!supabase){setMessage("اتصال Supabase هنوز در تنظیمات میزبانی وارد نشده است.");setBusy(false);return;}
  const {data:{user}}=await supabase.auth.getUser();if(!user){window.location.href="/auth";return;}
  const {data:listing,error}=await supabase.from("vahedyab_listings").insert({
   owner_id:user.id,title:form.title,description:form.description,transaction_type:form.transaction_type,property_type:form.property_type,
   province:form.province,province_id:Number(form.province_id),county_name:form.county_name,county_id:Number(form.county_id),city:form.city,city_id:Number(form.city_id),neighborhood:form.neighborhood||null,area_sqm:form.area_sqm?Number(form.area_sqm):null,
   bedrooms:form.bedrooms?Number(form.bedrooms):null,building_year:normalizedYear?Number(normalizedYear):null,
   floor_number:form.floor_number?Number(form.floor_number):null,total_floors:form.total_floors?Number(form.total_floors):null,
   district:form.district||null,latitude:form.latitude?Number(form.latitude):null,longitude:form.longitude?Number(form.longitude):null,document_type:form.document_type||null,
   exchange_description:form.exchange_description||null,exchange_cash_difference:form.exchange_cash_difference?Number(form.exchange_cash_difference):null,
   price_total:form.price_total?Number(form.price_total):null,deposit_amount:form.deposit_amount?Number(form.deposit_amount):null,
   rent_amount:form.rent_amount?Number(form.rent_amount):null,contact_name:form.contact_name,contact_phone:form.contact_phone,status:"pending_review"
  }).select("id").single();
  if(error||!listing){setMessage(error?.message||"ثبت آگهی انجام نشد.");setBusy(false);return;}
  if(photos?.length){
   for(let i=0;i<photos.length;i++){
    const file=photos[i].file;const safe=file.name.replace(/[^\w.-]/g,"_");const path=`${user.id}/${listing.id}/${Date.now()}-${i}-${safe}`;
    const upload=await supabase.storage.from("vahedyab-property-media").upload(path,file,{upsert:false});
    if(!upload.error)await supabase.from("vahedyab_listing_media").insert({listing_id:listing.id,owner_id:user.id,storage_path:path,media_type:file.type.startsWith("video/")?"video":"image",sort_order:i,is_cover:i===0});
   }
  }
  setMessage("آگهی ثبت شد و پس از بررسی مدیر در واحد‌یاب نمایش داده می‌شود.");setBusy(false);
 }
 const inputStyle={width:"100%",border:0,outline:0,background:"transparent",fontSize:13};
 return <main style={{minHeight:"100vh",padding:"25px 0 100px"}}><div className="container" style={{maxWidth:820}}>
  <Link href="/" className="brand"><span className="brand-mark">و</span><span>واحد‌یاب<small>ثبت آگهی ملک</small></span></Link>
  <h1 style={{fontSize:27,fontWeight:900,margin:"28px 0 6px"}}>ملکت را معرفی کن</h1><p style={{color:"#758078",fontSize:13,margin:"0 0 22px"}}>اطلاعات دقیق‌تر کمک می‌کند خریدار یا مستأجر مناسب‌تری پیداکنی.</p>
  <form onSubmit={submit} className="search-panel" style={{display:"grid",gridTemplateColumns:"repeat(2,minmax(0,1fr))",gap:12}}>
   <label className="field"><label>عنوان آگهی</label><input style={inputStyle} required minLength={8} name="title" value={form.title} onChange={change} placeholder="مثلاً آپارتمان نورگیر در معالی‌آباد"/></label>
   <label className="field"><label>نوع معامله</label><PremiumSelect style={inputStyle} name="transaction_type" value={form.transaction_type} placeholder="نوع معامله" options={[{value:"sale",label:"فروش"},{value:"rent",label:"رهن و اجاره"},{value:"mortgage_rent",label:"رهن و اجاره قابل تبدیل"},{value:"mortgage",label:"رهن کامل"},{value:"exchange",label:"تهاتر"}]} onChange={value=>change({target:{name:"transaction_type",value}} as any)}/></label>
   <label className="field"><label>نوع ملک</label><PremiumSelect style={inputStyle} name="property_type" value={form.property_type} placeholder="نوع ملک" options={[{value:"apartment",label:"آپارتمان"},{value:"house",label:"خانه"},{value:"villa",label:"ویلا"},{value:"land",label:"زمین"},{value:"shop",label:"مغازه"},{value:"office",label:"اداری"},{value:"warehouse",label:"انبار"},{value:"industrial",label:"صنعتی"},{value:"other",label:"سایر"}]} onChange={value=>change({target:{name:"property_type",value}} as any)}/></label>
   <label className="field"><label>استان</label><PremiumSelect style={inputStyle} name="province_id" value={form.province_id} placeholder="انتخاب استان" required options={provinces.map(x=>({value:x.id,label:x.name}))} onChange={changeProvince}/></label>
   <label className="field"><label>شهرستان</label><PremiumSelect style={inputStyle} name="county_id" value={form.county_id} placeholder="انتخاب شهرستان" disabled={!form.province_id} required options={availableCounties.map(x=>({value:x.id,label:x.name}))} onChange={changeCounty}/></label>
   <label className="field"><label>شهر</label><PremiumSelect style={inputStyle} name="city_id" value={form.city_id} placeholder="انتخاب شهر" disabled={!form.county_id} required options={availableCities.map(x=>({value:x.id,label:x.name}))} onChange={changeCity}/></label>
   <label className="field"><label>منطقه / ناحیه</label><input style={inputStyle} name="district" value={form.district} onChange={change} placeholder="مثلاً منطقه ۶"/></label>
   <label className="field"><label>محله</label><input style={inputStyle} name="neighborhood" value={form.neighborhood} onChange={change} placeholder="نام محله"/></label>
   <div style={{gridColumn:"1/-1"}}><LocationMapPicker latitude={form.latitude} longitude={form.longitude} onChange={(latitude,longitude)=>setForm(p=>({...p,latitude,longitude}))}/><input type="hidden" name="latitude" value={form.latitude}/><input type="hidden" name="longitude" value={form.longitude}/></div>
   <label className="field"><label>متراژ (متر مربع)</label><input style={inputStyle} type="number" min="1" name="area_sqm" value={form.area_sqm} onChange={change}/></label>
   <label className="field"><label>تعداد اتاق</label><input style={inputStyle} type="number" min="0" name="bedrooms" value={form.bedrooms} onChange={change}/></label>
   <label className="field"><label>سال ساخت (شمسی)</label><input style={inputStyle} type="text" inputMode="numeric" name="building_year" value={form.building_year} onChange={change} placeholder="مثلاً ۱۴۰۰"/></label>
   <label className="field"><label>طبقه واحد</label><input style={inputStyle} type="number" min="-2" name="floor_number" value={form.floor_number} onChange={change}/></label>
   <label className="field"><label>تعداد طبقات ساختمان</label><input style={inputStyle} type="number" min="1" name="total_floors" value={form.total_floors} onChange={change}/></label>
   <label className="field"><label>نوع سند</label><PremiumSelect style={inputStyle} name="document_type" value={form.document_type} placeholder="نوع سند" options={[{value:"",label:"انتخاب نشده"},{value:"شش‌دانگ",label:"شش‌دانگ"},{value:"تک‌برگ",label:"تک‌برگ"},{value:"قولنامه‌ای",label:"قولنامه‌ای"},{value:"اوقافی",label:"اوقافی"},{value:"سایر",label:"سایر"}]} onChange={value=>change({target:{name:"document_type",value}} as any)}/></label>
   <label className="field"><label>قیمت کل (تومان)</label><input style={inputStyle} type="number" min="0" name="price_total" value={form.price_total} onChange={change}/></label>
   <label className="field"><label>مبلغ رهن (تومان)</label><input style={inputStyle} type="number" min="0" name="deposit_amount" value={form.deposit_amount} onChange={change}/></label>
   <label className="field"><label>اجاره ماهانه (تومان)</label><input style={inputStyle} type="number" min="0" name="rent_amount" value={form.rent_amount} onChange={change}/></label>
   {form.transaction_type==="exchange"&&<><label className="field" style={{gridColumn:"1/-1"}}><label>شرایط و ملک موردنظر برای تهاتر</label><textarea style={{...inputStyle,minHeight:80}} name="exchange_description" value={form.exchange_description} onChange={change} placeholder="چه ملکی را برای معاوضه می‌پذیرید؟"/></label><label className="field"><label>مابه‌التفاوت نقدی (تومان)</label><input style={inputStyle} type="number" name="exchange_cash_difference" value={form.exchange_cash_difference} onChange={change}/></label></>}
   <label className="field" style={{gridColumn:"1/-1"}}><label>توضیحات ملک</label><textarea style={{...inputStyle,minHeight:100,resize:"vertical"}} name="description" value={form.description} onChange={change} placeholder="ویژگی‌ها، امکانات و شرایط معامله..."/></label>
   <label className="field"><label>نام آگهی‌دهنده</label><input style={inputStyle} name="contact_name" value={form.contact_name} onChange={change} required/></label>
   <label className="field"><label>شماره تماس</label><input style={inputStyle} name="contact_phone" value={form.contact_phone} onChange={change} required inputMode="tel"/></label>
   <div className="field upload-field" style={{gridColumn:"1/-1"}}><label className="upload-field-label"><ImagePlus size={15}/> تصاویر ملک (حداکثر ۲۰ مگابایت برای هر فایل)</label><input id="property-media-upload" className="upload-file-input-hidden" type="file" accept="image/jpeg,image/png,image/webp,image/avif,video/mp4,video/webm" multiple onChange={e=>selectPhotos(e.target.files)}/><label className="upload-picker-card" htmlFor="property-media-upload"><span className="upload-picker-icon"><UploadCloud size={23}/></span><span className="upload-picker-copy"><strong>تصاویر و ویدئوهای ملک را انتخاب کن</strong><small>فایل‌ها را از دستگاهت انتخاب کن و پیش‌نمایششان را همین‌جا ببین</small><span className="upload-picker-formats">JPG · PNG · WEBP · MP4 · WEBM</span></span><span className="upload-picker-action"><ImagePlus size={15}/> انتخاب فایل</span></label>{photos.length>0&&<div className="photo-preview-grid" aria-live="polite">{photos.map((photo,index)=><div className="photo-preview-item" key={`${photo.file.name}-${photo.file.lastModified}-${index}`}>{photo.file.type.startsWith("video/")?<video className="photo-preview-media" src={photo.url} muted playsInline/>:<img className="photo-preview-media" src={photo.url} alt={`پیش‌نمایش تصویر ${index+1}`}/>}<span className="photo-preview-index">{index+1}</span><button type="button" className="photo-preview-remove" onClick={()=>removePhoto(index)} aria-label={`حذف فایل ${photo.file.name}`} title="حذف فایل"><Trash2 size={15}/></button><span className="photo-preview-name">{photo.file.name}</span>{photo.file.type.startsWith("video/")&&<span className="photo-preview-video"><Film size={11}/> ویدئو</span>}</div>)}</div>}<p className="upload-field-hint">{photos.length?`${photos.length.toLocaleString("fa-IR")} فایل برای آگهی انتخاب شده است.`:"پس از انتخاب فایل‌ها، پیش‌نمایش آن‌ها در همین بخش نمایش داده می‌شود."}</p></div>
   {message&&<p role="status" style={{gridColumn:"1/-1",color:"#52783b",fontSize:13,lineHeight:2}}>{message}</p>}
   <button className="btn btn-primary" type="submit" disabled={busy} style={{gridColumn:"1/-1",padding:15}}>{busy?"در حال ثبت آگهی...":"ثبت آگهی برای بررسی"} <ArrowRight size={16}/></button>
  </form>
 </div></main>;
}