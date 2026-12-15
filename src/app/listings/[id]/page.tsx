import Link from "next/link";
import { notFound } from "next/navigation";
import { MapPin, BedDouble, Ruler, CalendarDays, ArrowRight, ShieldCheck } from "lucide-react";
import { createServerSupabase } from "@/lib/supabase/server";
import InquiryForm from "@/components/InquiryForm";

export default async function ListingDetailPage({params}:{params:Promise<{id:string}>}){
 const {id}=await params;
 const supabase=await createServerSupabase();
 if(!supabase)return <main className="container" style={{padding:40}}>اتصال سامانه هنوز پیکربندی نشده است.</main>;
 const {data:item}=await supabase.from("vahedyab_listings").select("id,owner_id,title,description,province,city,neighborhood,district,area_sqm,bedrooms,floor_number,total_floors,building_year,document_type,transaction_type,price_total,deposit_amount,rent_amount,contact_name,exchange_description,exchange_cash_difference,vahedyab_listing_media(storage_path,media_type,is_cover,sort_order)").eq("id",id).maybeSingle();
 if(!item)notFound();
 const media=[...(item.vahedyab_listing_media||[])].sort((a:any,b:any)=>Number(b.is_cover)-Number(a.is_cover)||a.sort_order-b.sort_order);
 const url=(path:string)=>`${process.env.NEXT_PUBLIC_SUPABASE_URL}/storage/v1/object/public/vahedyab-property-media/${path}`;
 const isRent=item.transaction_type==="rent"||item.transaction_type==="mortgage_rent";
 const amount=item.transaction_type==="mortgage"?item.deposit_amount:item.price_total;
 return <main className="container" style={{padding:"28px 0 100px",maxWidth:1000}}>
  <Link href="/" className="brand"><span className="brand-mark">و</span><span>واحد‌یاب<small>جزئیات آگهی</small></span></Link>
  <div style={{margin:"25px 0 18px",fontSize:12,color:"#738077"}}><Link href="/">خانه</Link> / <Link href="/listings">آگهی‌ها</Link> / {item.city}</div>
  <h1 style={{fontSize:26,fontWeight:900}}>{item.title}</h1><p style={{display:"flex",alignItems:"center",gap:6,color:"#758078",fontSize:13}}><MapPin size={15}/>{[item.province,item.city,item.neighborhood].filter(Boolean).join("، ")}</p>
  {media.length>0?<div style={{display:"grid",gridTemplateColumns:"repeat(2,minmax(0,1fr))",gap:10,marginTop:20}}>{media.slice(0,4).map((m:any)=><img key={m.storage_path} src={url(m.storage_path)} alt={item.title} style={{width:"100%",height:260,objectFit:"cover",borderRadius:18,gridColumn:media.length===1?"1/-1":undefined}}/>)}</div>:<div className="empty-listings" style={{marginTop:20}}>تصویری برای این آگهی ثبت نشده است.</div>}
  <div className="detail-layout" style={{display:"grid",gridTemplateColumns:"minmax(0,1fr) 300px",gap:20,marginTop:22}}>
   <section className="search-panel"><h2 style={{fontSize:18,fontWeight:900}}>مشخصات ملک</h2><div className="specs">{item.area_sqm&&<span className="spec"><Ruler size={13}/> {item.area_sqm} متر مربع</span>}{item.bedrooms!==null&&<span className="spec"><BedDouble size={13}/> {item.bedrooms} خواب</span>}{item.floor_number!==null&&<span className="spec">طبقه {item.floor_number}</span>}{item.total_floors&&<span className="spec">{item.total_floors} طبقه</span>}{item.building_year&&<span className="spec"><CalendarDays size={13}/> ساخت {item.building_year}</span>}{item.document_type&&<span className="spec">سند {item.document_type}</span>}</div>{item.transaction_type==="exchange"&&item.exchange_description&&<p style={{fontSize:13,lineHeight:2}}>شرایط تهاتر: {item.exchange_description}</p>}<h3 style={{fontSize:15}}>توضیحات</h3><p style={{fontSize:13,lineHeight:2.2,color:"#69756b",whiteSpace:"pre-wrap"}}>{item.description||"توضیحاتی برای این ملک ثبت نشده است."}</p></section>
   <aside className="search-panel" style={{height:"fit-content"}}><span style={{fontSize:11,color:"#758078"}}>قیمت / شرایط معامله</span>{isRent?<div style={{margin:"8px 0"}}><p style={{fontSize:13,margin:"5px 0"}}>رهن: <b style={{color:"#345c38"}}>{item.deposit_amount?new Intl.NumberFormat("fa-IR").format(item.deposit_amount)+" تومان":"توافقی"}</b></p><p style={{fontSize:13,margin:"5px 0"}}>اجاره ماهانه: <b style={{color:"#345c38"}}>{item.rent_amount?new Intl.NumberFormat("fa-IR").format(item.rent_amount)+" تومان":"توافقی"}</b></p></div>:<h2 style={{fontSize:22,color:"#345c38",margin:"8px 0"}}>{amount?new Intl.NumberFormat("fa-IR").format(amount)+" تومان":"توافقی"}</h2>}<p style={{fontSize:11,color:"#758078"}}>{item.transaction_type==="sale"?"قیمت فروش":item.transaction_type==="exchange"?"شرایط تهاتر":item.transaction_type==="mortgage"?"مبلغ رهن کامل":"شرایط اجاره"}</p><div style={{borderTop:"1px solid #e8eee7",paddingTop:14,marginTop:14}}><p style={{fontSize:12,fontWeight:800}}>{item.contact_name||"آگهی‌دهنده"}</p><p style={{fontSize:11,color:"#758078"}}>برای حفظ حریم خصوصی، درخواست ارتباط از طریق سامانه ارسال می‌شود.</p><InquiryForm listingId={item.id} ownerId={item.owner_id}/></div><p style={{fontSize:10,color:"#89948b",lineHeight:1.9,display:"flex",gap:5,marginTop:12}}><ShieldCheck size={14}/> پیش از هرگونه پرداخت یا توافق، مدارک ملک را مستقل بررسی کنید.</p></aside>
  </div>
 </main>;
}