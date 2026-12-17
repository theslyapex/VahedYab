import type { Metadata } from "next";
import Link from "next/link";
import { createServerSupabase } from "@/lib/supabase/server";

export const metadata: Metadata = {
  title: "مشاوران و آژانس‌های املاک",
  description: "فهرست مشاوران و آژانس‌های املاک تأییدشده در واحد‌یاب را بررسی کنید، سوابق حرفه‌ای و آگهی‌های منتشرشده آن‌ها را ببینید.",
  alternates: { canonical: "/agents" },
  openGraph: { title: "شبکه متخصصان املاک | واحد‌یاب", description: "مشاوران و آژانس‌های املاک تأییدشده را در واحد‌یاب پیدا کنید.", url: "/agents", type: "website" }
};

export default async function AgentsLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  const supabase = await createServerSupabase();
  let agents: any[] = [];
  if (supabase) {
    const { data } = await supabase.from("vahedyab_profiles")
      .select("user_id,display_name,account_type,agency_name,city,province_name,bio")
      .eq("public_profile_enabled",true).eq("verification_status","verified")
      .in("account_type",["agent","agency"]).order("verified_at",{ascending:false}).limit(12);
    agents = data || [];
  }
  return <>
    <section aria-labelledby="vy-seo-agents-title" style={{maxWidth:1180,margin:"0 auto",padding:"20px",color:"var(--foreground,#26352b)"}}>
      <h2 id="vy-seo-agents-title" style={{fontSize:19,fontWeight:900,margin:"0 0 8px"}}>شبکه مشاوران و آژانس‌های املاک واحد‌یاب</h2>
      <p style={{fontSize:13,lineHeight:2.1,margin:"0 0 14px",color:"var(--muted-foreground,#66736a)"}}>در این بخش می‌توانید پروفایل عمومی متخصصان و آژانس‌های املاک تأییدشده را بررسی کنید، محدوده فعالیت آن‌ها را ببینید و به آگهی‌های منتشرشده هر مجموعه دسترسی پیدا کنید.</p>
      {agents.length>0 && <ul style={{display:"grid",gridTemplateColumns:"repeat(auto-fit,minmax(220px,1fr))",gap:10,listStyle:"none",padding:0,margin:0}}>
        {agents.map(agent=>{const name=agent.account_type==="agency"?(agent.agency_name||agent.display_name||"آژانس املاک"):(agent.display_name||"مشاور املاک");return <li key={agent.user_id} style={{border:"1px solid #e2e9e2",borderRadius:14,padding:12}}>
          <Link href={`/agents/${agent.user_id}`} style={{fontWeight:850,textDecoration:"none",color:"inherit"}}>{name}</Link>
          <p style={{fontSize:12,margin:"5px 0 0",color:"#68756b"}}>{[agent.account_type==="agency"?"آژانس املاک":"مشاور املاک",agent.city,agent.province_name].filter(Boolean).join("، ")}</p>
          {agent.bio&&<p style={{fontSize:12,lineHeight:1.9,margin:"7px 0 0",color:"#68756b"}}>{agent.bio.slice(0,150)}</p>}
        </li>})}
      </ul>}
    </section>
    {children}
  </>;
}
