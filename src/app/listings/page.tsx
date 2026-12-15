import Link from "next/link";
import { createServerSupabase } from "@/lib/supabase/server";

export const metadata={title:"آگهی‌های املاک | واحد‌یاب",description:"جست‌وجو در آگهی‌های خرید، فروش، رهن و اجاره املاک."};

export default async function ListingsPage(){
 const supabase=await createServerSupabase();
 const {data}=supabase?await supabase.from("vahedyab_listings").select("id,title,city,neighborhood,transaction_type,area_sqm,price_total,deposit_amount,rent_amount").eq("status","published").order("published_at",{ascending:false}).limit(60):{data:[]};
 return <main className="container" style={{padding:"35px 0 100px"}}><Link href="/" className="brand"><span className="brand-mark">و</span><span>واحد‌یاب<small>آگهی‌های املاک</small></span></Link><h1 style={{fontSize:27,fontWeight:900,marginTop:30}}>همه آگهی‌های ملک</h1><p style={{color:"#758078",fontSize:13}}>فهرست فایل‌های منتشرشده در واحد‌یاب</p><div style={{display:"grid",gap:10,marginTop:22}}>{data?.length?data.map((x)=><Link key={x.id} href={`/listings/${x.id}`} className="listing-card" style={{padding:18}}><b>{x.title}</b><p style={{fontSize:12,color:"#758078"}}>{x.city}، {x.neighborhood||"موقعیت ثبت‌شده"} · {x.area_sqm||"—"} متر</p><strong style={{color:"#345c38"}}>{(x.price_total||x.deposit_amount||x.rent_amount)?new Intl.NumberFormat("fa-IR").format(x.price_total||x.deposit_amount||x.rent_amount)+" تومان":"توافقی"}</strong></Link>):<div className="empty-listings">هنوز آگهی منتشرشده‌ای وجود ندارد.</div>}</div></main>;
}