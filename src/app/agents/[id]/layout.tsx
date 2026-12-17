import type { Metadata } from "next";
import Link from "next/link";
import { createServerSupabase } from "@/lib/supabase/server";

const siteUrl = "https://vahedyab.alishams.ir";

async function getPublicProfile(id: string) {
  const supabase = await createServerSupabase();
  if (!supabase) return null;
  const { data } = await supabase.from("vahedyab_profiles")
    .select("user_id,display_name,account_type,agency_name,bio,city,province_name,verification_status,public_profile_enabled")
    .eq("user_id",id).eq("public_profile_enabled",true).eq("verification_status","verified")
    .in("account_type",["agent","agency"]).maybeSingle();
  return data;
}

export async function generateMetadata({ params }: { params: Promise<{ id: string }> }): Promise<Metadata> {
  const { id } = await params;
  const profile = await getPublicProfile(id);
  if (!profile) return { title: "پروفایل متخصص پیدا نشد", robots: { index: false, follow: true } };
  const name = profile.account_type === "agency" ? (profile.agency_name || profile.display_name || "آژانس املاک") : (profile.display_name || "مشاور املاک");
  const location = [profile.city, profile.province_name].filter(Boolean).join("، ");
  const title = `${name} | ${profile.account_type === "agency" ? "آژانس املاک" : "مشاور املاک"}${location ? ` در ${location}` : ""}`;
  const description = [profile.bio, location, "مشاهده پروفایل و آگهی‌های منتشرشده در واحد‌یاب."].filter(Boolean).join(" ").slice(0,300);
  const canonical = `/agents/${profile.user_id}`;
  return { title, description, alternates:{canonical}, robots:{index:true,follow:true}, openGraph:{title,description,url:`${siteUrl}${canonical}`,type:"profile",locale:"fa_IR"} };
}

export default async function PublicAgentLayout({ children, params }: Readonly<{ children: React.ReactNode; params: Promise<{id:string}> }>) {
  const { id } = await params;
  const profile = await getPublicProfile(id);
  if (!profile) return children;
  const supabase = await createServerSupabase();
  const { data: listings } = supabase ? await supabase.from("vahedyab_listings")
    .select("id,title,property_type,transaction_type,city,neighborhood,area_sqm")
    .eq("owner_id",id).eq("status","published").order("published_at",{ascending:false}).limit(8) : {data:[]};
  const name = profile.account_type === "agency" ? (profile.agency_name || profile.display_name || "آژانس املاک") : (profile.display_name || "مشاور املاک");
  const location = [profile.city,profile.province_name].filter(Boolean).join("، ");
  return <>
    <section aria-labelledby="vy-agent-seo-title" style={{maxWidth:1120,margin:"0 auto",padding:"16px 20px",color:"var(--foreground,#26352b)"}}>
      <h2 id="vy-agent-seo-title" style={{fontSize:18,fontWeight:900,margin:"0 0 6px"}}>{name}، {profile.account_type==="agency"?"آژانس املاک":"مشاور املاک"}{location?` در ${location}`:""}</h2>
      {profile.bio&&<p style={{fontSize:13,lineHeight:2,margin:"0 0 8px",color:"#68756b"}}>{profile.bio}</p>}
      <p style={{fontSize:12,lineHeight:2,margin:"0 0 10px",color:"#68756b"}}>پروفایل عمومی متخصص تأییدشده در شبکه املاک واحد‌یاب. اطلاعات فعالیت و آگهی‌های منتشرشده را در این صفحه مشاهده کنید.</p>
      {listings&&listings.length>0&&<div><h3 style={{fontSize:14,fontWeight:850,margin:"0 0 8px"}}>آگهی‌های منتشرشده {name}</h3><ul style={{display:"grid",gridTemplateColumns:"repeat(auto-fit,minmax(220px,1fr))",gap:8,listStyle:"none",padding:0,margin:0}}>
        {listings.map(item=><li key={item.id} style={{border:"1px solid #e2e9e2",borderRadius:12,padding:10}}><Link href={`/listings/${item.id}`} style={{fontWeight:800,textDecoration:"none",color:"inherit"}}>{item.title}</Link><p style={{fontSize:11,color:"#68756b",margin:"5px 0 0"}}>{[item.property_type,item.transaction_type,item.city,item.neighborhood,item.area_sqm?`${item.area_sqm} متر`:null].filter(Boolean).join("، ")}</p></li>)}
      </ul></div>}
    </section>
    {children}
  </>;
}
