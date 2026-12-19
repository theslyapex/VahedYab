import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { createServerSupabase } from "@/lib/supabase/server";
import AgentProfileClient from "./AgentProfileClient";

const siteUrl = "https://vahedyab.alishams.ir";

async function getPublicProfile(id: string) {
  const supabase = await createServerSupabase();
  if (!supabase) return null;
  const { data } = await supabase.from("vahedyab_profiles")
    .select("user_id,display_name,account_type,agency_name,bio,city,province_name,verification_status,public_profile_enabled,verified_at")
    .eq("user_id", id)
    .eq("public_profile_enabled", true)
    .eq("verification_status", "verified")
    .maybeSingle();
  return data;
}

export async function generateMetadata({ params }: { params: Promise<{ id: string }> }): Promise<Metadata> {
  const { id } = await params;
  const profile = await getPublicProfile(id);
  if (!profile) return { title: "پروفایل متخصص پیدا نشد | واحد‌یاب", robots: { index: false, follow: true } };
  const name = profile.account_type === "agency" ? (profile.agency_name || profile.display_name || "آژانس املاک") : (profile.display_name || "مشاور املاک");
  const location = [profile.city, profile.province_name].filter(Boolean).join("، ");
  const title = `${name} | ${profile.account_type === "agency" ? "آژانس املاک" : "مشاور املاک"} در ${location || "ایران"}`;
  const description = String(profile.bio || `مشاهده پروفایل عمومی، محدوده فعالیت و آگهی‌های منتشرشده ${name} در واحد‌یاب.`).replace(/\\s+/g, " ").slice(0, 300);
  return {
    title,
    description,
    alternates: { canonical: `${siteUrl}/agents/${id}` },
    openGraph: { title, description, url: `${siteUrl}/agents/${id}`, type: "profile", locale: "fa_IR" },
    robots: { index: true, follow: true }
  };
}

export default async function PublicAgentPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const profile = await getPublicProfile(id);
  if (!profile) notFound();
  const isAgency = profile.account_type === "agency";
  const name = isAgency ? (profile.agency_name || profile.display_name || "آژانس املاک") : (profile.display_name || "مشاور املاک");
  const location = [profile.city, profile.province_name].filter(Boolean).join("، ");
  const entity = isAgency ? {
    "@type": "RealEstateAgent",
    "name": name,
    "url": `${siteUrl}/agents/${id}`,
    "description": profile.bio || undefined,
    "areaServed": location || undefined
  } : {
    "@type": "Person",
    "name": name,
    "url": `${siteUrl}/agents/${id}`,
    "description": profile.bio || undefined,
    "jobTitle": "مشاور املاک",
    "homeLocation": location ? { "@type": "Place", "name": location } : undefined
  };
  return <>
    <script type="application/ld+json" dangerouslySetInnerHTML={{__html: JSON.stringify({
      "@context": "https://schema.org",
      "@graph": [
        { "@type": "BreadcrumbList", "itemListElement": [
          { "@type": "ListItem", "position": 1, "name": "صفحه اصلی", "item": siteUrl },
          { "@type": "ListItem", "position": 2, "name": "مشاوران و آژانس‌های املاک", "item": `${siteUrl}/agents` },
          { "@type": "ListItem", "position": 3, "name": name, "item": `${siteUrl}/agents/${id}` }
        ]},
        entity
      ]
    })}} />
    <section className="container" aria-label="معرفی متخصص املاک" style={{padding:"16px 0 0"}}>
      <p>پروفایل عمومی {isAgency ? "آژانس املاک" : "مشاور املاک"} {name} در واحد‌یاب. محدوده فعالیت: {location || "در اطلاعات عمومی ثبت نشده است"}. در این صفحه می‌توانید معرفی حرفه‌ای و آگهی‌های منتشرشده این پروفایل را بررسی کنید.</p>
    </section>
    <AgentProfileClient />
  </>;
}
