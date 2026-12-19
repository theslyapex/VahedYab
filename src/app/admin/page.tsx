"use client";
import BrandLogo from "@/components/BrandLogo";

import { useEffect,useMemo,useState } from "react";
import Link from "next/link";
import { Check, X, RefreshCw, ShieldCheck, Building2, Clock3, Eye, ExternalLink, Users, Flag, Search, PauseCircle, BadgeCheck, MessageSquareWarning } from "lucide-react";
import { createClient } from "@/lib/supabase/client";

type Listing={id:string;title:string;status:string;rejection_reason:string|null;transaction_type:string;property_type:string;city:string;neighborhood:string|null;area_sqm:number|null;price_total:number|null;deposit_amount:number|null;rent_amount:number|null;contact_name:string|null;contact_phone:string|null;created_at:string;owner_id:string;view_count:number;is_featured:boolean;vahedyab_listing_media:{storage_path:string;is_cover:boolean}[]};
type Report={id:string;listing_id:string|null;target_type:"listing"|"profile";target_profile_id:string|null;reporter_id:string|null;reason:string;details:string|null;status:string;created_at:string;vahedyab_listings:{title:string;city:string}|null;vahedyab_profiles:{display_name:string|null;agency_name:string|null;account_type:string}|null};
type Profile={user_id:string;display_name:string;phone:string|null;account_type:"individual"|"agent"|"agency";created_at:string;verification_status:string};
type Verification={id:string;user_id:string;account_type:string;full_name:string;agency_name:string|null;license_number:string|null;contact_phone:string;description:string|null;status:string;created_at:string};
const labels:Record<string,string>={pending_review:"در انتظار بررسی",published:"منتشرشده",rejected:"ردشده",paused:"متوقف‌شده",draft:"پیش‌نویس",expired:"منقضی‌شده",archived:"بایگانی"};
const reportLabels:Record<string,string>={open:"جدید",reviewing:"در حال بررسی",resolved:"رسیدگی‌شده",dismissed:"رد گزارش"};
const accountLabels:Record<string,string>={individual:"کاربر عادی",agent:"مشاور املاک",agency:"آژانس املاک"};

export default function AdminPage(){
 const [items,setItems]=useState<Listing[]>([]);const [reports,setReports]=useState<Report[]>([]);const [profiles,setProfiles]=useState<Profile[]>([]);const [verifications,setVerifications]=useState<Verification[]>([]);
 const [loading,setLoading]=useState(true);const [allowed,setAllowed]=useState(false);const [tab,setTab]=useState("overview");const [filter,setFilter]=useState("pending_review");const [busy,setBusy]=useState("");const [message,setMessage]=useState("");const [term,setTerm]=useState("");const [rejecting,setRejecting]=useState<Listing|null>(null);const [rejectionReason,setRejectionReason]=useState("");
 const supabase=createClient();
 async function load(){
  if(!supabase){setLoading(false);return;}
  const {data:{user}}=await supabase.auth.getUser();
  if(!user){setAllowed(false);setLoading(false);return;}
  const {data:membership}=await supabase.from("vahedyab_admins").select("user_id").eq("user_id",user.id).maybeSingle();
  if(!membership){setAllowed(false);setLoading(false);return;}
  setAllowed(true);
  const [l,r,p,v]=await Promise.all([
   supabase.from("vahedyab_listings").select("id,title,status,rejection_reason,transaction_type,property_type,city,neighborhood,area_sqm,price_total,deposit_amount,rent_amount,contact_name,contact_phone,created_at,owner_id,view_count,is_featured,vahedyab_listing_media(storage_path,is_cover)").order("created_at",{ascending:false}).limit(300),
   supabase.from("vahedyab_reports").select("id,listing_id,target_type,target_profile_id,reporter_id,reason,details,status,created_at,vahedyab_listings(title,city),vahedyab_profiles!vahedyab_reports_target_profile_id_fkey(display_name,agency_name,account_type)").order("created_at",{ascending:false}).limit(200),
   supabase.from("vahedyab_profiles").select("user_id,display_name,phone,account_type,created_at,verification_status").order("created_at",{ascending:false}).limit(300),
   supabase.from("vahedyab_verification_requests").select("*").order("created_at",{ascending:false}).limit(200)
  ]);
  if(l.error)setMessage("دریافت آگهی‌ها با خطا روبه‌رو شد: "+l.error.message);else setItems((l.data||[]) as Listing[]);
  if(r.error)setMessage("دریافت گزارش‌ها با خطا روبه‌رو شد: "+r.error.message);else setReports((r.data||[]) as unknown as Report[]);
  if(p.error)setMessage("دریافت کاربران با خطا روبه‌رو شد: "+p.error.message);else setProfiles((p.data||[]) as Profile[]);
  if(v.error)setMessage("دریافت درخواست‌های تأیید با خطا روبه‌رو شد: "+v.error.message);else setVerifications((v.data||[]) as Verification[]);
  setLoading(false);
 }
 useEffect(()=>{void load();},[]);
 const count=(s:string)=>items.filter(x=>x.status===s).length;
 const openReports=reports.filter(x=>x.status==="open"||x.status==="reviewing").length;
 const totalViews=items.reduce((n,x)=>n+Number(x.view_count||0),0);
 const visible=useMemo(()=>items.filter(x=>(filter==="all"||x.status===filter)&&(!term||[x.title,x.city,x.neighborhood,x.contact_name,x.contact_phone].filter(Boolean).join(" ").toLowerCase().includes(term.toLowerCase()))),[items,filter,term]);
 const visibleReports=useMemo(()=>reports.filter(x=>tab==="reports"?true:false),[reports,tab]);
 async function moderate(item:Listing,status:"published"|"rejected"|"paused",reason=""){
  if(!supabase)return;setBusy(item.id);setMessage("");
  const patch=status==="published"?{status,published_at:new Date().toISOString(),rejection_reason:null,reviewed_at:new Date().toISOString(),updated_at:new Date().toISOString()}:{status,published_at:null,rejection_reason:status==="rejected"?reason:null,reviewed_at:new Date().toISOString(),updated_at:new Date().toISOString()};
  const {error}=await supabase.from("vahedyab_listings").update(patch).eq("id",item.id);
  if(error)setMessage("تغییر وضعیت ذخیره نشد: "+error.message);else setItems(prev=>prev.map(x=>x.id===item.id?{...x,...patch}:x));
  setBusy("");
 }
 async function changeReport(report:Report,status:"reviewing"|"resolved"|"dismissed"){
  if(!supabase)return;setBusy(report.id);setMessage("");
  const {error}=await supabase.from("vahedyab_reports").update({status}).eq("id",report.id);
  if(error)setMessage("تغییر وضعیت گزارش انجام نشد: "+error.message);else setReports(prev=>prev.map(x=>x.id===report.id?{...x,status}:x));
  setBusy("");
 }
 async function reviewVerification(item:Verification,status:"reviewing"|"approved"|"rejected"){
  if(!supabase)return;setBusy(item.id);setMessage("");
  const {error}=await supabase.from("vahedyab_verification_requests").update({status,reviewed_at:status==="reviewing"?null:new Date().toISOString(),updated_at:new Date().toISOString()}).eq("id",item.id);
  if(error)setMessage("ثبت نتیجه بررسی ناموفق بود: "+error.message);else{
   setVerifications(prev=>prev.map(x=>x.id===item.id?{...x,status}:x));
   if(status==="approved")await supabase.from("vahedyab_profiles").update({display_name:item.full_name,verification_status:"verified",verified_at:new Date().toISOString(),account_type:item.account_type,agency_name:item.agency_name,license_number:item.license_number}).eq("user_id",item.user_id);
   if(status==="rejected")await supabase.from("vahedyab_profiles").update({verification_status:"rejected"}).eq("user_id",item.user_id);
  }
  setBusy("");
 }
 async function toggleFeatured(item:Listing){
  if(!supabase)return;setBusy(item.id);
  const {error}=await supabase.from("vahedyab_listings").update({is_featured:!item.is_featured,updated_at:new Date().toISOString()}).eq("id",item.id);
  if(error)setMessage("تغییر نشان ویژه انجام نشد.");else setItems(prev=>prev.map(x=>x.id===item.id?{...x,is_featured:!x.is_featured}:x));
  setBusy("");
 }
 if(loading)return <main className="container" style={{padding:40}}>در حال بررسی دسترسی و دریافت اطلاعات سامانه...</main>;
 if(!allowed)return <main className="container" style={{padding:"70px 20px",textAlign:"center"}}><ShieldCheck size={42}/><h1>دسترسی مدیران</h1><p>این بخش فقط برای حساب‌هایی فعال است که در فهرست مدیران واحد‌یاب ثبت شده باشند.</p><Link className="btn btn-primary" href="/auth">ورود به حساب</Link></main>;
 const tabs=[["overview","نمای کلی"],["listings","مدیریت آگهی‌ها"],["reports","گزارش تخلفات"],["users","کاربران و مشاوران"],["verification","تأیید مشاوران"]];
 return <main className="container" style={{padding:"30px 0 100px",maxWidth:1120}}>
  <header style={{display:"flex",alignItems:"center",justifyContent:"space-between",gap:15,flexWrap:"wrap"}}><BrandLogo className="brand" /><button className="btn btn-soft" onClick={()=>{setLoading(true);void load();}}><RefreshCw size={15}/> بروزرسانی اطلاعات</button></header>
  <div style={{margin:"30px 0 20px"}}><span className="eyebrow"><ShieldCheck size={13}/> مدیریت و نظارت</span><h1 style={{fontSize:28,fontWeight:900,margin:"10px 0 4px"}}>مرکز کنترل واحد‌یاب</h1><p style={{fontSize:13,color:"#758078"}}>مدیریت آگهی‌ها، کاربران و گزارش‌های ثبت‌شده در سامانه</p></div>
  <div className="admin-stats" style={{marginBottom:22}}>
   {[[ "کل آگهی‌ها",items.length,Building2],[ "در انتظار بررسی",count("pending_review"),Clock3],[ "بازدید ثبت‌شده",totalViews,Eye],[ "گزارش‌های باز",openReports,Flag],[ "کاربران",profiles.length,Users],[ "آگهی‌های منتشرشده",count("published"),BadgeCheck],[ "مشاوران و آژانس‌ها",profiles.filter(x=>x.account_type!=="individual").length,Users],[ "آگهی‌های ویژه",items.filter(x=>x.is_featured).length,Building2]].map(([label,value,Icon]:any)=><div className="search-panel" key={label} style={{padding:16}}><Icon size={17}/><div style={{fontSize:23,fontWeight:900,marginTop:7}}>{Number(value).toLocaleString("fa-IR")}</div><div style={{fontSize:11,color:"#758078"}}>{label}</div></div>)}
  </div>
  <div className="search-tabs admin-tabs">{tabs.map(([value,label])=><button key={value} className={`search-tab ${tab===value?"active":""}`} onClick={()=>setTab(value)}>{label}{value==="reports"&&openReports>0? ` · ${openReports.toLocaleString("fa-IR")}`:""}</button>)}</div>
  {message&&<p role="status" style={{color:"#a45a32",fontSize:13}}>{message}</p>}
  {rejecting&&<div className="admin-reject-backdrop" role="presentation"><section className="search-panel admin-reject-dialog" role="dialog" aria-modal="true" aria-labelledby="reject-dialog-title"><div className="admin-reject-heading"><span><MessageSquareWarning size={21}/></span><div><h2 id="reject-dialog-title">ثبت دلیل رد آگهی</h2><p>این توضیح در حساب کاربری صاحب آگهی نمایش داده می‌شود.</p></div></div><b className="admin-reject-listing-title">{rejecting.title}</b><label className="field"><span>دلیل رد و موارد نیازمند اصلاح</span><textarea rows={5} value={rejectionReason} onChange={e=>setRejectionReason(e.target.value)} placeholder="مواردی که باید اصلاح شوند را دقیق و محترمانه بنویسید..." /></label><div className="admin-actions"><button className="btn btn-soft" onClick={()=>setRejecting(null)} disabled={busy===rejecting.id}>انصراف</button><button className="btn admin-danger" disabled={busy===rejecting.id||rejectionReason.trim().length<5} onClick={async()=>{await moderate(rejecting,"rejected",rejectionReason.trim());setRejecting(null);setRejectionReason("");}}>ثبت رد آگهی و ارسال دلیل</button></div></section></div>}
  {tab==="overview"&&<div className="admin-overview-grid">
   <section className="search-panel"><h2 style={{fontSize:16,margin:"0 0 14px"}}>وضعیت آگهی‌ها</h2>{[["در انتظار بررسی",count("pending_review")],["منتشرشده",count("published")],["ردشده",count("rejected")],["متوقف‌شده",count("paused")]].map(([label,value]:any)=><div className="admin-overview-row" key={label}><span>{label}</span><b>{Number(value).toLocaleString("fa-IR")}</b></div>)}<button className="btn btn-primary" style={{marginTop:15}} onClick={()=>{setTab("listings");setFilter("pending_review");}}>بررسی آگهی‌های جدید</button></section>
   <section className="search-panel"><h2 style={{fontSize:16,margin:"0 0 14px"}}>گزارش‌های اخیر</h2>{reports.slice(0,4).length?reports.slice(0,4).map(r=><div className="admin-overview-row" key={r.id}><span>{r.reason} · {r.vahedyab_listings?.title||"آگهی"}</span><b>{reportLabels[r.status]}</b></div>):<p style={{fontSize:12,color:"#758078"}}>هنوز گزارشی ثبت نشده است.</p>}<button className="btn btn-soft" style={{marginTop:15}} onClick={()=>setTab("reports")}>مشاهده گزارش‌ها</button></section>
  </div>}
  {tab==="listings"&&<>
   <div className="search-tabs">{[["pending_review","در انتظار بررسی"],["published","منتشرشده"],["rejected","ردشده"],["paused","متوقف‌شده"],["all","همه"]].map(([v,l])=><button key={v} className={`search-tab ${filter===v?"active":""}`} onClick={()=>setFilter(v)}>{l}</button>)}</div>
   <label className="field admin-search"><Search size={15}/><input value={term} onChange={e=>setTerm(e.target.value)} placeholder="جست‌وجوی عنوان، شهر، محله یا نام ثبت‌کننده"/></label>
   <div style={{display:"grid",gap:14,marginTop:15}}>{visible.length?visible.map(item=>{
    const media=item.vahedyab_listing_media?.find(x=>x.is_cover)||item.vahedyab_listing_media?.[0];const image=media?`${process.env.NEXT_PUBLIC_SUPABASE_URL}/storage/v1/object/public/vahedyab-property-media/${media.storage_path}`:null;
    const amount=item.price_total||item.deposit_amount||item.rent_amount;
    return <article className="listing-card admin-listing" key={item.id}>{image?<img src={image} alt={item.title}/>:<div className="empty-listings">بدون تصویر</div>}<div style={{minWidth:0}}><div style={{display:"flex",justifyContent:"space-between",gap:10,flexWrap:"wrap"}}><b>{item.title}</b><span className="tag" style={{position:"static"}}>{labels[item.status]||item.status}</span></div><p className="admin-muted">{item.city}، {item.neighborhood||"محله ثبت نشده"} · {item.area_sqm||"—"} متر · {amount?new Intl.NumberFormat("fa-IR").format(amount)+" تومان":"توافقی"}</p><p className="admin-muted">ثبت‌کننده: {item.contact_name||"نامشخص"} · {item.contact_phone||"بدون شماره تماس"} · {Number(item.view_count||0).toLocaleString("fa-IR")} بازدید</p><div className="admin-actions"><Link className="btn btn-soft" href={`/listings/${item.id}`}><ExternalLink size={14}/> مشاهده آگهی</Link><button className="btn btn-soft" disabled={busy===item.id} onClick={()=>void toggleFeatured(item)}>{item.is_featured?"حذف از ویژه":"نشان آگهی ویژه"}</button>{item.status!=="published"&&<button className="btn btn-primary" disabled={busy===item.id} onClick={()=>void moderate(item,"published")}><Check size={14}/> انتشار</button>}{item.status!=="rejected"&&item.status!=="published"&&<button className="btn admin-danger" disabled={busy===item.id} onClick={()=>{setRejecting(item);setRejectionReason("");}}><X size={14}/> رد آگهی</button>}{item.status==="rejected"&&item.rejection_reason&&<span className="admin-muted">دلیل رد: {item.rejection_reason}</span>}{item.status==="published"&&<button className="btn admin-danger" disabled={busy===item.id} onClick={()=>void moderate(item,"paused")}><PauseCircle size={14}/> توقف انتشار</button>}</div></div></article>;
   }):<div className="empty-listings">آگهی‌ای با این مشخصات پیدا نشد.</div>}</div>
  </>}
  {tab==="reports"&&<div style={{display:"grid",gap:12}}>{visibleReports.length?visibleReports.map(report=><article className="search-panel" key={report.id}><div style={{display:"flex",justifyContent:"space-between",gap:10,flexWrap:"wrap"}}><b>{report.reason}</b><span className="tag" style={{position:"static"}}>{reportLabels[report.status]||report.status}</span></div><p className="admin-muted">{report.target_type==="profile"?"پروفایل: "+(report.vahedyab_profiles?.agency_name||report.vahedyab_profiles?.display_name||"پروفایل حذف‌شده"):"آگهی: "+(report.vahedyab_listings?.title||"آگهی حذف‌شده")+" · "+(report.vahedyab_listings?.city||"")}</p>{report.details&&<p style={{fontSize:13,lineHeight:2}}>{report.details}</p>}<div className="admin-actions">{report.target_type==="profile"&&report.target_profile_id?<Link className="btn btn-soft" href={`/agents/${report.target_profile_id}`}><ExternalLink size={14}/> مشاهده پروفایل</Link>:report.listing_id?<Link className="btn btn-soft" href={`/listings/${report.listing_id}`}><ExternalLink size={14}/> مشاهده آگهی</Link>:null}{report.status==="open"&&<button className="btn btn-soft" disabled={busy===report.id} onClick={()=>void changeReport(report,"reviewing")}>شروع بررسی</button>}{report.status!=="resolved"&&<button className="btn btn-primary" disabled={busy===report.id} onClick={()=>void changeReport(report,"resolved")}><Check size={14}/> رسیدگی شد</button>}{report.status!=="dismissed"&&<button className="btn admin-danger" disabled={busy===report.id} onClick={()=>void changeReport(report,"dismissed")}>رد گزارش</button>}</div></article>):<div className="empty-listings">هنوز گزارشی ثبت نشده است.</div>}</div>}
  {tab==="verification"&&<div style={{display:"grid",gap:12}}>{verifications.length?verifications.map(item=><article className="search-panel" key={item.id}><div style={{display:"flex",justifyContent:"space-between",gap:10,flexWrap:"wrap"}}><b>{item.full_name}</b><span className="tag" style={{position:"static"}}>{item.status==="pending"?"در انتظار بررسی":item.status==="reviewing"?"در حال بررسی":item.status==="approved"?"تأییدشده":"ردشده"}</span></div><p className="admin-muted">{item.account_type==="agency"?"آژانس املاک":"مشاور املاک"} · {item.agency_name||"بدون نام آژانس"} · پروانه: {item.license_number||"ثبت نشده"}</p><p className="admin-muted">تماس: {item.contact_phone} · {item.description||"بدون توضیحات"}</p><div className="admin-actions">{item.status==="pending"&&<button className="btn btn-soft" disabled={busy===item.id} onClick={()=>void reviewVerification(item,"reviewing")}>شروع بررسی</button>}{item.status!=="approved"&&<button className="btn btn-primary" disabled={busy===item.id} onClick={()=>void reviewVerification(item,"approved")}><Check size={14}/> تأیید مشاور</button>}{item.status!=="rejected"&&<button className="btn admin-danger" disabled={busy===item.id} onClick={()=>void reviewVerification(item,"rejected")}><X size={14}/> رد درخواست</button>}</div></article>):<div className="empty-listings">درخواست تأیید جدیدی وجود ندارد.</div>}</div>}
  {tab==="users"&&<><div className="search-panel" style={{marginBottom:14}}><div style={{fontSize:14,fontWeight:800}}>کاربران ثبت‌نام‌شده</div><p className="admin-muted">اطلاعات پروفایل‌های واحد‌یاب. برای حفظ امنیت، اطلاعات ورود و رمز عبور در این بخش نمایش داده نمی‌شود.</p></div><div style={{display:"grid",gap:10}}>{profiles.length?profiles.map(profile=><article className="search-panel admin-user" key={profile.user_id}><div className="brand-mark"><Users size={18}/></div><div style={{flex:1,minWidth:0}}><b>{profile.display_name}</b><p className="admin-muted">{profile.phone||"شماره تماس ثبت نشده"} · {accountLabels[profile.account_type]||profile.account_type}</p><small className="admin-muted">عضویت: {new Date(profile.created_at).toLocaleDateString("fa-IR")}</small></div><span className="tag" style={{position:"static"}}>{accountLabels[profile.account_type]} · {profile.verification_status==="verified"?"تأییدشده":profile.verification_status==="pending"?"در انتظار تأیید":"تأییدنشده"}</span></article>):<div className="empty-listings">هنوز کاربری ثبت‌نام نکرده است.</div>}</div></>}
  <footer style={{marginTop:35,textAlign:"center",fontSize:11,color:"#879188"}}><Link href="/">بازگشت به وب‌سایت</Link> · <Link href="/account">حساب کاربری</Link> · <a href="https://alishams.ir">استودیو دیجیتال علی شمس</a></footer>
 </main>;
}