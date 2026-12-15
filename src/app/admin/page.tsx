"use client";

import { useEffect, useMemo, useState } from "react";
import Link from "next/link";
import { Check, X, RefreshCw, ShieldCheck, Building2, Clock3, Eye, ExternalLink } from "lucide-react";
import { createClient } from "@/lib/supabase/client";

type Listing={id:string;title:string;status:string;transaction_type:string;property_type:string;city:string;neighborhood:string|null;area_sqm:number|null;price_total:number|null;deposit_amount:number|null;rent_amount:number|null;contact_name:string|null;contact_phone:string|null;created_at:string;owner_id:string;vahedyab_listing_media:{storage_path:string;is_cover:boolean}[]};

const labels:Record<string,string>={pending_review:"در انتظار بررسی",published:"منتشرشده",rejected:"ردشده",paused:"متوقف‌شده",draft:"پیش‌نویس",expired:"منقضی‌شده",archived:"بایگانی"};

export default function AdminPage(){
 const [items,setItems]=useState<Listing[]>([]);const [loading,setLoading]=useState(true);const [allowed,setAllowed]=useState(false);const [filter,setFilter]=useState("pending_review");const [busy,setBusy]=useState("");const [message,setMessage]=useState("");
 const supabase=createClient();
 async function load(){
  if(!supabase){setLoading(false);return;}
  const {data:{user}}=await supabase.auth.getUser();
  if(!user){setAllowed(false);setLoading(false);return;}
  const {data:membership}=await supabase.from("vahedyab_admins").select("user_id").eq("user_id",user.id).maybeSingle();
  if(!membership){setAllowed(false);setLoading(false);return;}
  setAllowed(true);
  const {data,error}=await supabase.from("vahedyab_listings").select("id,title,status,transaction_type,property_type,city,neighborhood,area_sqm,price_total,deposit_amount,rent_amount,contact_name,contact_phone,created_at,owner_id,vahedyab_listing_media(storage_path,is_cover)").order("created_at",{ascending:false}).limit(150);
  if(error)setMessage("دریافت آگهی‌ها با خطا روبه‌رو شد: "+error.message);else setItems((data||[]) as Listing[]);
  setLoading(false);
 }
 useEffect(()=>{void load();},[]);
 const visible=useMemo(()=>filter==="all"?items:items.filter(x=>x.status===filter),[items,filter]);
 const count=(s:string)=>items.filter(x=>x.status===s).length;
 async function moderate(item:Listing,status:"published"|"rejected"){
  if(!supabase)return;setBusy(item.id);setMessage("");
  const patch=status==="published"?{status,published_at:new Date().toISOString(),updated_at:new Date().toISOString()}:{status,published_at:null,updated_at:new Date().toISOString()};
  const {error}=await supabase.from("vahedyab_listings").update(patch).eq("id",item.id);
  if(error)setMessage("تغییر وضعیت ذخیره نشد: "+error.message);else setItems(prev=>prev.map(x=>x.id===item.id?{...x,...patch}:x));
  setBusy(""); 
 }
 if(loading)return <main className="container" style={{padding:40}}>در حال بررسی دسترسی و دریافت آگهی‌ها...</main>;
 if(!allowed)return <main className="container" style={{padding:"70px 20px",textAlign:"center"}}><ShieldCheck size={42}/><h1>دسترسی مدیران</h1><p>این بخش فقط برای حساب‌هایی فعال است که نقش مدیر در اطلاعات امن حسابشان ثبت شده باشد.</p><Link className="btn btn-primary" href="/auth">ورود به حساب</Link></main>;
 return <main className="container" style={{padding:"30px 0 100px",maxWidth:1050}}>
  <header style={{display:"flex",alignItems:"center",justifyContent:"space-between",gap:15,flexWrap:"wrap"}}><Link href="/" className="brand"><span className="brand-mark">و</span><span>واحد‌یاب<small>مدیریت سامانه</small></span></Link><button className="btn btn-soft" onClick={()=>{setLoading(true);void load();}}><RefreshCw size={15}/> بروزرسانی</button></header>
  <div style={{margin:"30px 0 20px"}}><span className="eyebrow">مرکز کنترل واحد‌یاب</span><h1 style={{fontSize:28,fontWeight:900,margin:"10px 0 4px"}}>مدیریت آگهی‌ها</h1><p style={{fontSize:13,color:"#758078"}}>بررسی، تأیید و مدیریت انتشار فایل‌های ملکی</p></div>
  <div className="category-grid" style={{gridTemplateColumns:"repeat(4,minmax(0,1fr))",marginBottom:22}}>
   {[["در انتظار بررسی",count("pending_review"),Clock3],["منتشرشده",count("published"),Eye],["ردشده",count("rejected"),X],["کل آگهی‌ها",items.length,Building2]].map(([label,value,Icon]:any)=><div className="search-panel" key={label} style={{padding:17}}><Icon size={18}/><div style={{fontSize:24,fontWeight:900,marginTop:8}}>{value}</div><div style={{fontSize:11,color:"#758078"}}>{label}</div></div>)}
  </div>
  <div className="search-tabs">{[["pending_review","در انتظار بررسی"],["published","منتشرشده"],["rejected","ردشده"],["all","همه"]].map(([value,label])=><button key={value} className={`search-tab ${filter===value?"active":""}`} onClick={()=>setFilter(value)}>{label}</button>)}</div>
  {message&&<p role="status" style={{color:"#a45a32",fontSize:13}}>{message}</p>}
  <div style={{display:"grid",gap:14}}>{visible.length?visible.map(item=>{
   const media=item.vahedyab_listing_media?.find(x=>x.is_cover)||item.vahedyab_listing_media?.[0];
   const image=media?`${process.env.NEXT_PUBLIC_SUPABASE_URL}/storage/v1/object/public/vahedyab-property-media/${media.storage_path}`:null;
   const amount=item.price_total||item.deposit_amount||item.rent_amount;
   return <article className="listing-card" key={item.id} style={{display:"grid",gridTemplateColumns:"170px minmax(0,1fr)",padding:13,gap:15}}>
    {image?<img src={image} alt={item.title} style={{width:"100%",height:150,objectFit:"cover",borderRadius:13}}/>:<div className="empty-listings">بدون تصویر</div>}
    <div style={{minWidth:0}}><div style={{display:"flex",justifyContent:"space-between",gap:10,flexWrap:"wrap"}}><b>{item.title}</b><span className="tag" style={{position:"static"}}>{labels[item.status]||item.status}</span></div>
     <p style={{fontSize:12,color:"#758078",lineHeight:2}}>{item.city}، {item.neighborhood||"محله ثبت نشده"} · {item.area_sqm||"—"} متر · {amount?new Intl.NumberFormat("fa-IR").format(amount)+" تومان":"توافقی"}</p>
     <p style={{fontSize:11,color:"#758078"}}>ثبت‌کننده: {item.contact_name||"نامشخص"} · {item.contact_phone||"بدون شماره تماس"}</p>
     <div style={{display:"flex",gap:8,flexWrap:"wrap",marginTop:12}}><Link className="btn btn-soft" href={`/listings/${item.id}`}><ExternalLink size={14}/> مشاهده</Link>{item.status!=="published"&&<button className="btn btn-primary" disabled={busy===item.id} onClick={()=>void moderate(item,"published")}><Check size={14}/> تأیید و انتشار</button>}{item.status!=="rejected"&&item.status!=="published"&&<button className="btn" style={{background:"#fff0ed",color:"#a74432"}} disabled={busy===item.id} onClick={()=>void moderate(item,"rejected")}><X size={14}/> رد آگهی</button>}</div>
    </div>
   </article>;
  }):<div className="empty-listings">در این بخش آگهی‌ای وجود ندارد.</div>}</div>
 </main>;
}