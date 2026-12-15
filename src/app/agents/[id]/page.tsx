import Link from "next/link";
import { notFound } from "next/navigation";
import { ArrowRight, BadgeCheck, Building2, Globe, MapPin, ShieldCheck } from "lucide-react";
import { createServerSupabase } from "@/lib/supabase/server";
import { formatPrice } from "@/lib/format";
type AgentListing={id:string;title:string;transaction_type:string;city:string;neighborhood:string|null;area_sqm:number|null;price_total:number|null;deposit_amount:number|null;rent_amount:number|null;vahedyab_listing_media:{storage_path:string;is_cover:boolean}[]};
export default async function PublicAgentPage({params}:{params:Promise<{id:string}>}){
 const {id}=await params;const supabase=await createServerSupabase();
 if(!supabase)return <main className="container" style={{padding:40}}>اتصال سامانه هنوز پیکربندی نشده است.</main>;
 const {data:profile}=await supabase.from("vahedyab_profiles").select("user_id,display_name,avatar_path,account_type,created_at,bio,agency_name,website,verification_status,verified_at,public_profile_enabled,city,province_name,county_name").eq("user_id",id).eq("public_profile_enabled",true).in("account_type",["agent","agency"]).maybeSingle();
 if(!profile)notFound();
 const {data:listings}=await supabase.from("vahedyab_listings").select("id,title,transaction_type,city,neighborhood,area_sqm,price_total,deposit_amount,rent_amount,vahedyab_listing_media(storage_path,is_cover)").eq("owner_id",id).eq("status","published").order("published_at",{ascending:false});
 const items=(listings||[]) as AgentListing[];const verified=profile.verification_status==="verified";const isAgency=profile.account_type==="agency";
 const website=profile.website?.trim()?(/^https?:\/\//i.test(profile.website)?profile.website:"https://"+profile.website):null;
 const avatar=profile.avatar_path? `${process.env.NEXT_PUBLIC_SUPABASE_URL}/storage/v1/object/public/user-avatars/${profile.avatar_path}`:null;
 return <main className="container" style={{padding:"28px 0 100px",maxWidth:1050}}>
  <header style={{display:"flex",justifyContent:"space-between",alignItems:"center",gap:12,flexWrap:"wrap"}}><Link href="/" className="brand"><span className="brand-mark">و</span><span>واحد‌یاب<small>پروفایل حرفه‌ای</small></span></Link><Link href="/listings" className="btn btn-soft"><ArrowRight size={15}/> جست‌وجوی املاک</Link></header>
  <section className="search-panel" style={{marginTop:25,padding:26,display:"grid",gridTemplateColumns:"auto minmax(0,1fr)",gap:20,alignItems:"center"}}>
   <div className="agent-avatar">{avatar?<img src={avatar} alt={profile.display_name}/>:<Building2 size={38}/>}</div><div>
    <div style={{display:"flex",alignItems:"center",gap:9,flexWrap:"wrap"}}><h1 style={{fontSize:25,fontWeight:900,margin:0}}>{isAgency?(profile.agency_name||profile.display_name):profile.display_name}</h1>{verified&&<span className="agent-verified"><BadgeCheck size={15}/> تأییدشده</span>}</div>
    <p style={{fontSize:13,color:"#758078",margin:"8px 0"}}>{isAgency?"آژانس املاک":"مشاور املاک"} در واحد‌یاب</p>{(profile.city||profile.province_name)&&<p style={{fontSize:12,color:"#758078",margin:"5px 0"}}><MapPin size={13} style={{verticalAlign:"middle"}}/> {[profile.city,profile.county_name,profile.province_name].filter(Boolean).join("، ")}</p>}
    {profile.agency_name&&!isAgency&&<p style={{fontSize:12,color:"#758078",margin:"4px 0"}}>همکار آژانس: {profile.agency_name}</p>}
    <div style={{display:"flex",gap:14,flexWrap:"wrap",fontSize:12,color:"#758078",marginTop:12}}><span><ShieldCheck size={14} style={{verticalAlign:"middle"}}/> {verified?"هویت حرفه‌ای تأیید شده":"پروفایل عمومی"}</span><span><Building2 size={14} style={{verticalAlign:"middle"}}/> {items.length.toLocaleString("fa-IR")} آگهی فعال</span></div>
   </div>
  </section>
  <div className="agent-content" style={{display:"grid",gridTemplateColumns:"minmax(0,1fr) 300px",gap:18,marginTop:18}}>
   <section className="search-panel"><h2 style={{fontSize:17,fontWeight:900,marginTop:0}}>درباره {isAgency?"مجموعه":"مشاور"}</h2><p style={{fontSize:13,lineHeight:2.2,color:"#69756b",whiteSpace:"pre-wrap"}}>{profile.bio||"اطلاعات معرفی این پروفایل هنوز تکمیل نشده است."}</p>
    <div style={{display:"flex",alignItems:"center",justifyContent:"space-between",gap:10,marginTop:28,marginBottom:15}}><div><h2 style={{fontSize:18,fontWeight:900,margin:0}}>آگهی‌های منتشرشده</h2><p style={{fontSize:11,color:"#758078",margin:"5px 0 0"}}>فقط فایل‌های فعال و تأییدشده نمایش داده می‌شوند.</p></div><span className="agent-count">{items.length.toLocaleString("fa-IR")} فایل</span></div>
    {items.length?<div className="listing-grid agent-listings">{items.map(item=>{
      const media=item.vahedyab_listing_media?.find(x=>x.is_cover)||item.vahedyab_listing_media?.[0];const image=media?`${process.env.NEXT_PUBLIC_SUPABASE_URL}/storage/v1/object/public/vahedyab-property-media/${media.storage_path}`:null;
      const price=item.transaction_type==="rent"||item.transaction_type==="mortgage_rent"?item.rent_amount:item.transaction_type==="mortgage"?item.deposit_amount:item.price_total;
      const label=({sale:"فروش",rent:"رهن و اجاره",mortgage:"رهن کامل",mortgage_rent:"رهن و اجاره",exchange:"تهاتر"} as Record<string,string>)[item.transaction_type]||"ملک";
      return <Link className="listing-card" href={`/listings/${item.id}`} key={item.id}><div className="listing-image">{image?<img src={image} alt={item.title}/>:<div className="agent-no-image"><Building2 size={28}/></div>}<span className="tag">{label}</span></div><div className="listing-body"><h3 className="listing-title">{item.title}</h3><div className="location"><MapPin size={13}/>{[item.city,item.neighborhood].filter(Boolean).join("، ")}</div><div className="specs">{item.area_sqm&&<span className="spec">{item.area_sqm.toLocaleString("fa-IR")} متر</span>}</div><div className="price">{price?formatPrice(Number(price)):"توافقی"}</div></div></Link>;
    })}</div>:<div className="empty-listings">این پروفایل هنوز آگهی منتشرشده‌ای ندارد.</div>}
   </section>
   <aside className="search-panel" style={{height:"fit-content"}}><h2 style={{fontSize:15,marginTop:0}}>اطلاعات حرفه‌ای</h2><div className="agent-info-row"><span>نوع حساب</span><b>{isAgency?"آژانس املاک":"مشاور املاک"}</b></div><div className="agent-info-row"><span>وضعیت هویت</span><b>{verified?"تأییدشده":"تأییدنشده"}</b></div><div className="agent-info-row"><span>عضویت از</span><b>{new Date(profile.created_at).toLocaleDateString("fa-IR")}</b></div>{website&&<a className="btn btn-soft" href={website} target="_blank" rel="noreferrer" style={{width:"100%",marginTop:14}}><Globe size={15}/> وب‌سایت رسمی</a>}<p style={{fontSize:10,lineHeight:1.9,color:"#89948b",marginTop:15}}>واحد‌یاب اطلاعات تماس خصوصی، شماره پروانه و ایمیل حساب کاربری را در این صفحه منتشر نمی‌کند.</p></aside>
  </div>
  <footer style={{marginTop:35,textAlign:"center",fontSize:11,color:"#879188"}}><Link href="/">صفحه اصلی</Link> · <Link href="/listings">همه آگهی‌ها</Link> · <a href="https://alishams.ir">استودیو دیجیتال علی شمس</a></footer>
 </main>;
}