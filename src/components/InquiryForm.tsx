"use client";

import { useState } from "react";
import { Send } from "lucide-react";
import { createClient } from "@/lib/supabase/client";

export default function InquiryForm({listingId,ownerId}:{listingId:string;ownerId:string}){
 const [name,setName]=useState("");const [phone,setPhone]=useState("");const [message,setMessage]=useState("");const [busy,setBusy]=useState(false);const [notice,setNotice]=useState("");
 async function submit(e:React.FormEvent){
  e.preventDefault();setBusy(true);setNotice("");
  const supabase=createClient();if(!supabase){setNotice("اتصال سامانه برقرار نیست.");setBusy(false);return;}
  const {data:{user}}=await supabase.auth.getUser();
  if(!user){window.location.href="/auth";return;}
  const {error}=await supabase.from("vahedyab_inquiries").insert({listing_id:listingId,sender_id:user.id,recipient_id:ownerId,sender_name:name,sender_phone:phone||null,message});
  setNotice(error?"ارسال پیام انجام نشد. لطفاً دوباره تلاش کن.":"پیام شما برای آگهی‌دهنده ارسال شد.");
  if(!error){setName("");setPhone("");setMessage("");}
  setBusy(false);
 }
 return <form onSubmit={submit} style={{display:"grid",gap:10,marginTop:12}}>
  <label className="field"><label>نام شما</label><input required maxLength={100} value={name} onChange={e=>setName(e.target.value)} placeholder="نام و نام خانوادگی"/></label>
  <label className="field"><label>شماره تماس (اختیاری)</label><input inputMode="tel" maxLength={20} value={phone} onChange={e=>setPhone(e.target.value)} placeholder="۰۹۱۲..."/></label>
  <label className="field"><label>پیام به آگهی‌دهنده</label><textarea required minLength={5} maxLength={3000} value={message} onChange={e=>setMessage(e.target.value)} placeholder="برای بازدید یا دریافت اطلاعات بیشتر پیام بگذار..." style={{width:"100%",minHeight:95,border:0,outline:0,resize:"vertical",background:"transparent",font:"inherit",fontSize:12}}/></label>
  {notice&&<p role="status" style={{fontSize:11,color:notice.startsWith("پیام")?"#52783b":"#a45a32",lineHeight:1.8}}>{notice}</p>}
  <button className="btn btn-primary" type="submit" disabled={busy}>{busy?"در حال ارسال...":"ارسال درخواست تماس"} <Send size={14}/></button>
 </form>;
}