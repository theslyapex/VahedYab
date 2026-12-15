"use client";

import { useEffect,useState } from "react";
import Link from "next/link";
import { Heart, Pause, RefreshCw, Trash2, Plus, UserRound, Globe, ShieldCheck } from "lucide-react";
import { createClient } from "@/lib/supabase/client";

type Row={id:string;title:string;status:string;city:string;neighborhood:string|null;area_sqm:number|null;price_total:number|null;deposit_amount:number|null;rent_amount:number|null;created_at:string;vahedyab_listing_media:{storage_path:string;is_cover:boolean}[]};
type Inquiry={id:string;listing_id:string;sender_name:string;sender_phone:string|null;message:string;status:string;created_at:string;vahedyab_listings:{title:string}|null};
const statusLabel:Record<string,string>={draft:"پیش‌نویس",pending_review:"در انتظار بررسی",published:"منتشرشده",rejected:"ردشده",paused:"متوقف‌شده",expired:"منقضی‌شده",archived:"بایگانی"};

export default function AccountPage(){
 const [user,setUser]=useState<any>(null);const [profile,setProfile]=useState<any>(null);const [listings,setListings]=useState<Row[]>([]);const [favorites,setFavorites]=useState<Row[]>([]);const [inquiries,setInquiries]=useState<Inquiry[]>([]);const [tab,setTab]=useState("listings");const [loading,setLoading]=useState(true);const [message,setMessage]=useState("");const [editing,setEditing]=useState(false);const [saving,setSaving]=useState(false);const [profileForm,setProfileForm]=useState({display_name:"",phone:"",bio:"",agency_name:"",license_number:"",website:"",public_profile_enabled:false,account_type:"individual"});const [verification,setVerification]=useState<any>(null);const [verifyForm,setVerifyForm]=useState({account_type:"agent",full_name:"",agency_name:"",license_number:"",contact_phone:"",description:""});const supabase=createClient();
 async function load(){
  if(!supabase){setLoading(false);return;}
  const {data:{user:u}}=await supabase.auth.getUser();if(!u){window.location.href="/auth";return;}setUser(u);
  const [{data:p},{data:mine},{data:favs},{data:inbox}]=await Promise.all([
   supabase.from("vahedyab_profiles").select("*").eq("user_id",u.id).maybeSingle(),
   supabase.from("vahedyab_listings").select("id,title,status,city,neighborhood,area_sqm,price_total,deposit_amount,rent_amount,created_at,vahedyab_listing_media(storage_path,is_cover)").eq("owner_id",u.id).order("created_at",{ascending:false}),
   supabase.from("vahedyab_favorites").select("listing_id").eq("user_id",u.id),
   supabase.from("vahedyab_inquiries").select("id,listing_id,sender_name,sender_phone,message,status,created_at,vahedyab_listings(title)").eq("recipient_id",u.id).order("created_at",{ascending:false})
  ]);
  setProfile(p);setProfileForm({display_name:p?.display_name||"",phone:p?.phone||"",bio:p?.bio||"",agency_name:p?.agency_name||"",license_number:p?.license_number||"",website:p?.website||"",public_profile_enabled:!!p?.public_profile_enabled,account_type:p?.account_type||"individual"});setInquiries((inbox||[]) as unknown as Inquiry[]);
  const {data:vr}=await supabase.from("vahedyab_verification_requests").select("*").eq("user_id",u.id).order("created_at",{ascending:false}).limit(1).maybeSingle();setVerification(vr);setVerifyForm(f=>({...f,full_name:p?.display_name||"",agency_name:p?.agency_name||"",license_number:p?.license_number||"",contact_phone:p?.phone||""}));
  const ids=(favs||[]).map(x=>x.listing_id);
  if(ids.length){const {data}=await supabase.from("vahedyab_listings").select("id,title,status,city,neighborhood,area_sqm,price_total,deposit_amount,rent_amount,created_at,vahedyab_listing_media(storage_path,is_cover)").in("id",ids).eq("status","published");setFavorites((data||[]) as Row[]);}else setFavorites([]);
  setLoading(false);
 }
 useEffect(()=>{void load();},[]);
 async function saveProfile(){
  if(!supabase||!user)return;setSaving(true);setMessage("");
  const {display_name,phone,bio,agency_name,license_number,website,public_profile_enabled}=profileForm;
  const {error}=await supabase.from("vahedyab_profiles").update({display_name,phone,bio,agency_name,license_number,website,public_profile_enabled,updated_at:new Date().toISOString()}).eq("user_id",user.id);
  if(error)setMessage("ذخیره پروفایل انجام نشد: "+error.message);else{setProfile((p:any)=>({...p,...profileForm}));setEditing(false);setMessage("اطلاعات پروفایل ذخیره شد.");}
  setSaving(false);
 }
 async function requestVerification(e:React.FormEvent){
  e.preventDefault();if(!supabase||!user)return;setSaving(true);setMessage("");
  const {error}=await supabase.from("vahedyab_verification_requests").insert({...verifyForm,user_id:user.id,status:"pending"});
  if(error)setMessage("ثبت درخواست تأیید انجام نشد: "+error.message);else{setVerification({...verifyForm,status:"pending"});setMessage("درخواست تأیید برای بررسی مدیران ارسال شد.");}
  setSaving(false);
 }
 async function changeStatus(item:Row,status:"paused"|"pending_review"){
  if(!supabase)return;const {error}=await supabase.from("vahedyab_listings").update({status,updated_at:new Date().toISOString()}).eq("id",item.id);
  if(error)setMessage("تغییر وضعیت انجام نشد: "+error.message);else{setMessage(status==="paused"?"آگهی متوقف شد.":"آگهی برای بررسی مجدد ارسال شد.");await load();}
 }
 async function markInquiryRead(id:string){
  if(!supabase)return;const {error}=await supabase.from("vahedyab_inquiries").update({status:"read"}).eq("id",id);
  if(error)setMessage("وضعیت پیام تغییر نکرد.");else setInquiries(prev=>prev.map(x=>x.id===id?{...x,status:"read"}:x));
 }
 async function removeFavorite(id:string){
  if(!supabase||!user)return;const {error}=await supabase.from("vahedyab_favorites").delete().eq("user_id",user.id).eq("listing_id",id);
  if(error)setMessage(error.message);else setFavorites(p=>p.filter(x=>x.id!==id));
 }
 if(loading)return <main className="container" style={{padding:40}}>در حال بارگذاری حساب کاربری...</main>;
 return <main className="container" style={{padding:"28px 0 100px",maxWidth:1000}}>
  <header style={{display:"flex",justifyContent:"space-between",alignItems:"center",gap:12,flexWrap:"wrap"}}><Link href="/" className="brand"><span className="brand-mark">و</span><span>واحد‌یاب<small>حساب کاربری</small></span></Link><Link href="/submit" className="btn btn-primary"><Plus size={15}/> ثبت آگهی جدید</Link></header>
  <section className="search-panel" style={{marginTop:25,display:"flex",alignItems:"center",gap:15}}><div className="brand-mark" style={{width:54,height:54,borderRadius:18}}><UserRound size={25}/></div><div style={{flex:1}}><h1 style={{fontSize:20,fontWeight:900,margin:0}}>{profile?.display_name||user?.email}</h1><p style={{fontSize:11,color:"#758078",margin:"4px 0 0"}}>{user?.email}</p><p style={{fontSize:11,color:"#758078",margin:"5px 0 0"}}>{profile?.verification_status==="verified"?"حساب تأییدشده":profile?.verification_status==="pending"?"در انتظار تأیید":"حساب تأییدنشده"}</p></div><button className="btn btn-soft" onClick={()=>setEditing(v=>!v)}>{editing?"بستن ویرایش":"ویرایش پروفایل"}</button></section>
  {editing&&<form className="search-panel" style={{marginTop:12,display:"grid",gridTemplateColumns:"repeat(2,minmax(0,1fr))",gap:10}} onSubmit={e=>{e.preventDefault();void saveProfile();}}><label className="field"><label>نام نمایشی</label><input required value={profileForm.display_name} onChange={e=>setProfileForm(p=>({...p,display_name:e.target.value}))}/></label><label className="field"><label>شماره تماس</label><input value={profileForm.phone} onChange={e=>setProfileForm(p=>({...p,phone:e.target.value}))}/></label><label className="field"><label>نام آژانس</label><input value={profileForm.agency_name} onChange={e=>setProfileForm(p=>({...p,agency_name:e.target.value}))}/></label><label className="field"><label>شماره پروانه کسب</label><input value={profileForm.license_number} onChange={e=>setProfileForm(p=>({...p,license_number:e.target.value}))}/></label><label className="field"><label>وب‌سایت</label><input value={profileForm.website} onChange={e=>setProfileForm(p=>({...p,website:e.target.value}))}/></label><label className="field" style={{gridColumn:"1/-1"}}><label>معرفی کوتاه</label><textarea value={profileForm.bio} onChange={e=>setProfileForm(p=>({...p,bio:e.target.value}))}/></label><label className="field" style={{gridColumn:"1/-1",display:"flex",alignItems:"center",gap:10}}><input type="checkbox" checked={profileForm.public_profile_enabled} onChange={e=>setProfileForm(p=>({...p,public_profile_enabled:e.target.checked}))} style={{width:18,height:18}}/><span><b>نمایش صفحه عمومی مشاور / آژانس</b><small style={{display:"block",color:"#758078",marginTop:4}}>با فعال‌کردن این گزینه، نام، معرفی، وب‌سایت و آگهی‌های منتشرشده‌ات برای عموم قابل مشاهده می‌شود. شماره تماس و شماره پروانه نمایش داده نمی‌شوند.</small></span></label><button className="btn btn-primary" disabled={saving}>ذخیره تغییرات</button></form>}{profile?.public_profile_enabled&&["agent","agency"].includes(profile?.account_type)&&<Link className="btn btn-soft" href={`/agents/${user.id}`} style={{marginTop:10}}><Globe size={15}/> مشاهده صفحه عمومی من</Link>}
  <section className="search-panel" style={{marginTop:12}}><h2 style={{fontSize:16}}>تأیید هویت مشاور / آژانس</h2>{verification?<p style={{fontSize:13}}>وضعیت درخواست: <b>{verification.status==="pending"?"در انتظار بررسی":verification.status==="reviewing"?"در حال بررسی":verification.status==="approved"?"تأییدشده":"نیازمند اصلاح"}</b></p>:<form onSubmit={requestVerification} style={{display:"grid",gridTemplateColumns:"repeat(2,minmax(0,1fr))",gap:10}}><label className="field"><label>نوع درخواست</label><select value={verifyForm.account_type} onChange={e=>setVerifyForm(p=>({...p,account_type:e.target.value}))}><option value="agent">مشاور املاک</option><option value="agency">آژانس املاک</option></select></label><label className="field"><label>نام و نام خانوادگی</label><input required value={verifyForm.full_name} onChange={e=>setVerifyForm(p=>({...p,full_name:e.target.value}))}/></label><label className="field"><label>نام آژانس</label><input value={verifyForm.agency_name} onChange={e=>setVerifyForm(p=>({...p,agency_name:e.target.value}))}/></label><label className="field"><label>شماره پروانه</label><input value={verifyForm.license_number} onChange={e=>setVerifyForm(p=>({...p,license_number:e.target.value}))}/></label><label className="field"><label>شماره تماس</label><input required value={verifyForm.contact_phone} onChange={e=>setVerifyForm(p=>({...p,contact_phone:e.target.value}))}/></label><label className="field"><label>توضیحات تکمیلی</label><input value={verifyForm.description} onChange={e=>setVerifyForm(p=>({...p,description:e.target.value}))}/></label><button className="btn btn-primary" disabled={saving} style={{gridColumn:"1/-1"}}>ارسال درخواست تأیید</button></form>}</section>
  <div className="search-tabs" style={{marginTop:22}}><button className={`search-tab ${tab==="listings"?"active":""}`} onClick={()=>setTab("listings")}>آگهی‌های من ({listings.length})</button><button className={`search-tab ${tab==="favorites"?"active":""}`} onClick={()=>setTab("favorites")}><Heart size={13} style={{verticalAlign:"middle"}}/> علاقه‌مندی‌ها ({favorites.length})</button><button className={`search-tab ${tab==="inquiries"?"active":""}`} onClick={()=>setTab("inquiries")}>درخواست‌های تماس ({inquiries.length})</button></div>
  {message&&<p role="status" style={{fontSize:12,color:"#52783b"}}>{message}</p>}
  <div style={{display:"grid",gap:12}}>{tab==="inquiries"?inquiries.length?inquiries.map(msg=><article className="listing-card" key={msg.id} style={{padding:17}}><div style={{display:"flex",justifyContent:"space-between",gap:10,flexWrap:"wrap"}}><b>{msg.sender_name}</b><span className="tag" style={{position:"static"}}>{msg.status==="new"?"جدید":msg.status==="read"?"خوانده‌شده":msg.status}</span></div><p style={{fontSize:12,color:"#758078"}}>درباره: {msg.vahedyab_listings?.title||"آگهی ملک"}</p><p style={{fontSize:13,lineHeight:2}}>{msg.message}</p><div style={{display:"flex",gap:8,flexWrap:"wrap"}}>{msg.sender_phone&&<a className="btn btn-soft" href={"tel:"+msg.sender_phone}>تماس با {msg.sender_phone}</a>}{msg.status==="new"&&<button className="btn btn-soft" onClick={()=>void markInquiryRead(msg.id)}>علامت‌گذاری به‌عنوان خوانده‌شده</button>}</div></article>):<div className="empty-listings">هنوز درخواست تماسی دریافت نکرده‌ای.</div>:(tab==="listings"?listings:favorites).length?(tab==="listings"?listings:favorites).map(item=>{
   const media=item.vahedyab_listing_media?.find(x=>x.is_cover)||item.vahedyab_listing_media?.[0];const image=media?`${process.env.NEXT_PUBLIC_SUPABASE_URL}/storage/v1/object/public/vahedyab-property-media/${media.storage_path}`:null;
   return <article className="listing-card" key={item.id} style={{display:"grid",gridTemplateColumns:"130px minmax(0,1fr)",padding:12,gap:13}}>
    {image?<img src={image} alt={item.title} style={{width:"100%",height:112,objectFit:"cover",borderRadius:12}}/>:<div className="empty-listings">بدون تصویر</div>}
    <div><div style={{display:"flex",justifyContent:"space-between",gap:8,flexWrap:"wrap"}}><b>{item.title}</b><span className="tag" style={{position:"static"}}>{statusLabel[item.status]||item.status}</span></div><p style={{fontSize:11,color:"#758078"}}>{item.city}، {item.neighborhood||"محله نامشخص"} · {item.area_sqm||"—"} متر</p>
     <div style={{display:"flex",gap:7,flexWrap:"wrap"}}><Link className="btn btn-soft" href={`/listings/${item.id}`}>مشاهده آگهی</Link>{tab==="favorites"?<button className="btn" style={{background:"#fff0ed",color:"#a74432"}} onClick={()=>void removeFavorite(item.id)}><Trash2 size={13}/> حذف از علاقه‌مندی</button>:item.status==="published"?<button className="btn btn-soft" onClick={()=>void changeStatus(item,"paused")}><Pause size={13}/> توقف آگهی</button>:item.status==="paused"||item.status==="rejected"?<button className="btn btn-primary" onClick={()=>void changeStatus(item,"pending_review")}><RefreshCw size={13}/> ارسال مجدد برای بررسی</button>:null}</div>
    </div>
   </article>;
  }):<div className="empty-listings">{tab==="listings"?"هنوز آگهی‌ای ثبت نکرده‌ای.":"هنوز ملکی را به علاقه‌مندی‌ها اضافه نکرده‌ای."}</div>}</div>
  <button className="btn btn-soft" style={{marginTop:20}} onClick={async()=>{await supabase?.auth.signOut();window.location.href="/";}}>خروج از حساب</button>
 </main>;
}