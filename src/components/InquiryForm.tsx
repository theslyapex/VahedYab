"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { Send } from "lucide-react";
import { createClient } from "@/lib/supabase/client";

const VIEWING_DAYS=[{value:6,label:"شنبه"},{value:7,label:"یکشنبه"},{value:1,label:"دوشنبه"},{value:2,label:"سه‌شنبه"},{value:3,label:"چهارشنبه"},{value:4,label:"پنجشنبه"},{value:5,label:"جمعه"}];
const jalaliDateLabel=(iso:string)=>new Intl.DateTimeFormat("fa-IR-u-ca-persian",{year:"numeric",month:"long",day:"numeric"}).format(new Date(iso+"T12:00:00"));

export default function InquiryForm({listingId,ownerId,returnTo}:{listingId:string;ownerId:string;returnTo:string}){
 const [authChecking,setAuthChecking]=useState(true);const [authenticated,setAuthenticated]=useState(false);const [profileComplete,setProfileComplete]=useState(false);
 const [viewingDays,setViewingDays]=useState<number[]>([]);const [name,setName]=useState("");const [phone,setPhone]=useState("");const [message,setMessage]=useState("");const [requestType,setRequestType]=useState<"contact"|"visit"|"information">("contact");const [preferredDate,setPreferredDate]=useState("");const [preferredTime,setPreferredTime]=useState("فرقی ندارد");const [busy,setBusy]=useState(false);const [notice,setNotice]=useState("");
 useEffect(()=>{let active=true;async function check(){const supabase=createClient();if(!supabase){if(active)setAuthChecking(false);return;}const {data:listing}=await supabase.from("vahedyab_listings").select("viewing_days").eq("id",listingId).maybeSingle();if(active)setViewingDays(Array.isArray(listing?.viewing_days)?listing.viewing_days.map(Number):[]);const {data:{user}}=await supabase.auth.getUser();let complete=false;if(user){const {data:profile,error}=await supabase.from("vahedyab_profiles").select("display_name,phone,account_type,agency_name").eq("user_id",user.id).maybeSingle();if(error){console.error("Could not check inquiry profile",error);if(active){setNotice("بررسی اطلاعات حساب انجام نشد. صفحه را تازه‌سازی کنید.");setAuthChecking(false);}return;}if(profile){const normalized=String(profile.phone||"").replace(/[۰-۹]/g,d=>String("۰۱۲۳۴۵۶۷۸۹".indexOf(d))).replace(/[٠-٩]/g,d=>String("٠١٢٣٤٥٦٧٨٩".indexOf(d))).replace(/\D/g,"");complete=profile.display_name.trim().length>=3&&normalized.length>=10&&["individual","agent","agency"].includes(profile.account_type)&&(profile.account_type!=="agency"||!!profile.agency_name?.trim());if(active){setName(profile.display_name||"");setPhone(profile.phone||"");}}}if(active){setAuthenticated(!!user);setProfileComplete(complete);setAuthChecking(false);}}void check();return()=>{active=false;};},[listingId]);
 async function submit(e:React.FormEvent){
  e.preventDefault();setNotice("");
  const normalizedPhone=phone.replace(/[۰-۹]/g,d=>String("۰۱۲۳۴۵۶۷۸۹".indexOf(d))).replace(/[٠-٩]/g,d=>String("٠١٢٣٤٥٦٧٨٩".indexOf(d))).replace(/\D/g,"");
  if(name.trim().length<3){setNotice("نام و نام خانوادگی را کامل وارد کنید.");return;}
  if(normalizedPhone.length<10){setNotice("لطفاً شماره تماس معتبر و کامل وارد کنید.");return;}
  if(requestType==="visit"&&(!preferredDate||!viewingDays.includes(new Date(preferredDate+"T12:00:00").getDay()===0?7:new Date(preferredDate+"T12:00:00").getDay()))){setNotice("تاریخ انتخابی باید یکی از روزهای اعلام‌شده برای بازدید باشد.");return;}
  setBusy(true);
  const supabase=createClient();if(!supabase){setNotice("اتصال سامانه برقرار نیست.");setBusy(false);return;}
  const {data:{user}}=await supabase.auth.getUser();
  if(!user){window.location.href="/auth?next="+encodeURIComponent(returnTo);return;}
  const {data:created,error}=await supabase.from("vahedyab_inquiries").insert({listing_id:listingId,sender_id:user.id,recipient_id:ownerId,sender_name:name.trim(),sender_phone:normalizedPhone,message:message.trim()||("درخواست: "+(requestType==="visit"?"بازدید ملک":requestType==="information"?"دریافت اطلاعات":"درخواست تماس")),request_type:requestType,preferred_date:preferredDate||null,preferred_time:preferredTime||null}).select("id").single();
  if(error){console.error("VahedYab inquiry submission failed",{code:error.code,message:error.message,details:error.details,hint:error.hint,listingId,ownerId});const detail=error.code==="42501"?"اجازه ثبت درخواست صادر نشد. لطفاً دوباره وارد حساب شوید.":error.code==="23514"?(String(error.message||"").includes("روز")?"روز انتخاب‌شده با برنامه بازدید این آگهی مطابقت ندارد. تاریخ دیگری انتخاب کنید.":"اطلاعات پروفایل شما کامل نیست یا شرایط ثبت درخواست را ندارد. ابتدا حساب کاربری را بررسی کنید."):"ثبت درخواست انجام نشد. لطفاً چند دقیقه بعد دوباره تلاش کنید.";setNotice(detail);}
  else if(!created?.id){setNotice("ثبت درخواست تأیید نشد. لطفاً دوباره تلاش کنید.");}
  else{setNotice("درخواست شما با موفقیت برای آگهی‌دهنده ارسال شد.");setName("");setPhone("");setMessage("");setPreferredDate("");setPreferredTime("");}
  setBusy(false);
 }
 const viewingDaysDisplay=viewingDays.length>0?<div style={{display:"grid",gap:7}}><span style={{fontSize:12,fontWeight:800}}>روزهای امکان بازدید این ملک</span><div style={{display:"flex",flexWrap:"wrap",gap:6}}>{VIEWING_DAYS.filter(day=>viewingDays.includes(day.value)).map(day=><span key={day.value} style={{padding:"6px 10px",borderRadius:20,background:"#edf5df",color:"#31583a",fontSize:11,fontWeight:800}}>{day.label}</span>)}</div></div>:null;
 if(authChecking)return <p style={{fontSize:12,color:"#758078"}}>در حال بررسی وضعیت ورود...</p>;
 if(!authenticated)return <div style={{display:"grid",gap:10,marginTop:12}}>{viewingDaysDisplay}<p style={{fontSize:12,lineHeight:2,color:"#68756b"}}>برای تماس با صاحب آگهی و ارسال درخواست بازدید، ابتدا وارد حساب کاربری‌ات شو.</p><Link className="btn btn-primary" href={"/auth?next="+encodeURIComponent(returnTo)}>ورود به حساب برای تماس</Link></div>;
 if(!profileComplete)return <div style={{display:"grid",gap:10,marginTop:12}}>{viewingDaysDisplay}<p style={{fontSize:12,lineHeight:2,color:"#8a5b24"}}>برای تماس با آگهی‌دهنده، ابتدا پروفایل خود را تکمیل کنید. نام و نام خانوادگی، شماره همراه و نوع حساب الزامی است.</p><Link className="btn btn-primary" href="/account?complete=1">تکمیل حساب کاربری</Link></div>;
 return <form onSubmit={submit} style={{display:"grid",gap:10,marginTop:12}}>
  <label className="field"><label>نام شما</label><input required maxLength={100} value={name} onChange={e=>setName(e.target.value)} placeholder="نام و نام خانوادگی"/></label>
  <label className="field"><label>شماره تماس <span aria-hidden="true" style={{color:"#d94354"}}>*</span></label><input type="tel" inputMode="tel" required minLength={10} maxLength={20} value={phone} onChange={e=>setPhone(e.target.value)} placeholder="۰۹۱۲..."/></label>
  {viewingDaysDisplay}
  <label className="field"><label>نوع درخواست</label><select required value={requestType} onChange={e=>{const value=e.target.value as "contact"|"visit"|"information";setRequestType(value);setPreferredDate("");}}><option value="contact">درخواست تماس</option>{viewingDays.length>0&&<option value="visit">درخواست بازدید</option>}<option value="information">دریافت اطلاعات بیشتر</option></select></label>
  {requestType==="visit"&&<label className="field"><label>تاریخ پیشنهادی بازدید (شمسی)</label><select required value={preferredDate} onChange={e=>setPreferredDate(e.target.value)}><option value="">انتخاب تاریخ مجاز بازدید</option>{Array.from({length:90},(_,i)=>{const date=new Date();date.setHours(12,0,0,0);date.setDate(date.getDate()+i+1);const iso=`${date.getFullYear()}-${String(date.getMonth()+1).padStart(2,"0")}-${String(date.getDate()).padStart(2,"0")}`;const isoDay=date.getDay()===0?7:date.getDay();return {iso,isoDay,label:jalaliDateLabel(iso)};}).filter(day=>viewingDays.includes(day.isoDay)).map(day=><option key={day.iso} value={day.iso}>{day.label}، {VIEWING_DAYS.find(x=>x.value===day.isoDay)?.label}</option>)}</select></label>}
  <label className="field"><label>زمان مناسب تماس یا بازدید</label><select value={preferredTime} onChange={e=>setPreferredTime(e.target.value)}>{["فرقی ندارد","صبح","ظهر","عصر","شب"].map(t=><option key={t} value={t}>{t}</option>)}</select></label>
  <label className="field"><label>پیام به آگهی‌دهنده (اختیاری)</label><textarea maxLength={500} value={message} onChange={e=>setMessage(e.target.value)} placeholder="برای بازدید یا دریافت اطلاعات بیشتر پیام بگذار..." style={{width:"100%",minHeight:95,border:0,outline:0,resize:"vertical",background:"transparent",font:"inherit",fontSize:12}}/></label>
  {notice&&<p role="status" style={{fontSize:11,color:notice.startsWith("درخواست شما با موفقیت")?"#52783b":"#a45a32",lineHeight:1.8}}>{notice}</p>}
  <button className="btn btn-primary" type="submit" disabled={busy}>{busy?"در حال ارسال...":requestType==="visit"?"ارسال درخواست بازدید":requestType==="information"?"ارسال درخواست اطلاعات":"ارسال درخواست تماس"} <Send size={14}/></button>
 </form>;
}