"use client";

import { useState } from "react";
import Link from "next/link";
import { ArrowRight, KeyRound, Mail, UserRound } from "lucide-react";
import { createClient } from "@/lib/supabase/client";

export default function AuthPage() {
  const [mode,setMode]=useState<"login"|"signup">("login");
  const [email,setEmail]=useState("");
  const [password,setPassword]=useState("");
  const [name,setName]=useState("");
  const [busy,setBusy]=useState(false);
  const [message,setMessage]=useState("");
  async function submit(e:React.FormEvent){
    e.preventDefault();setBusy(true);setMessage("");
    const supabase=createClient();
    if(!supabase){setMessage("اتصال سامانه هنوز پیکربندی نشده است.");setBusy(false);return;}
    if(mode==="signup"){
      const {data,error}=await supabase.auth.signUp({email,password,options:{data:{display_name:name}}});
      if(error){setMessage(error.message);setBusy(false);return;}
      if(data.user){await supabase.from("vahedyab_profiles").upsert({user_id:data.user.id,display_name:name});}
      setMessage("ثبت‌نام انجام شد. اگر تأیید ایمیل فعال باشد، صندوق ورودی‌ات را بررسی کن.");
    }else{
      const {error}=await supabase.auth.signInWithPassword({email,password});
      if(error)setMessage("ایمیل یا رمز عبور صحیح نیست.");
      else window.location.href="/";
    }
    setBusy(false);
  }
  return <main style={{minHeight:"100vh",display:"grid",placeItems:"center",padding:20,background:"radial-gradient(circle at 80% 10%,#e8f1dc,transparent 35%),#f6f8f4"}}>
    <section style={{width:"min(100%,440px)",background:"white",border:"1px solid #e8eee7",borderRadius:25,padding:28,boxShadow:"0 20px 70px #1e3d2410"}}>
      <Link href="/" className="brand" style={{marginBottom:30}}><span className="brand-mark">و</span><span>واحد‌یاب<small>بازار هوشمند املاک</small></span></Link>
      <h1 style={{fontSize:25,fontWeight:900,margin:"15px 0 5px"}}>{mode==="login"?"خوش برگشتی":"به واحد‌یاب بپیوند"}</h1>
      <p style={{fontSize:12,color:"#758078",margin:"0 0 22px"}}>برای مدیریت آگهی‌ها و ذخیره ملک‌های دلخواه وارد حساب خودت شو.</p>
      <div style={{display:"flex",background:"#f3f6f0",padding:4,borderRadius:12,marginBottom:20}}>
        <button className="btn" style={{flex:1,background:mode==="login"?"white":"transparent",color:"#244b35"}} onClick={()=>setMode("login")}>ورود</button>
        <button className="btn" style={{flex:1,background:mode==="signup"?"white":"transparent",color:"#244b35"}} onClick={()=>setMode("signup")}>ثبت‌نام</button>
      </div>
      <form onSubmit={submit} style={{display:"grid",gap:12}}>
        {mode==="signup"&&<label className="field"><label>نام و نام خانوادگی</label><input required value={name} onChange={e=>setName(e.target.value)} placeholder="نام شما"/></label>}
        <label className="field"><label>ایمیل</label><input required type="email" autoComplete="email" value={email} onChange={e=>setEmail(e.target.value)} placeholder="name@example.com"/></label>
        <label className="field"><label>رمز عبور</label><input required minLength={8} type="password" autoComplete={mode==="login"?"current-password":"new-password"} value={password} onChange={e=>setPassword(e.target.value)} placeholder="حداقل ۸ کاراکتر"/></label>
        {message&&<p role="status" style={{fontSize:12,color:"#557b36",lineHeight:1.9}}>{message}</p>}
        <button disabled={busy} className="btn btn-primary" type="submit" style={{width:"100%",marginTop:4}}>{busy?"در حال انجام...":mode==="login"?"ورود به حساب":"ایجاد حساب کاربری"} <ArrowRight size={16}/></button>
      </form>
      <Link href="/" style={{display:"block",textAlign:"center",fontSize:12,color:"#718071",marginTop:22}}>بازگشت به صفحه اصلی</Link>
    </section>
  </main>;
}