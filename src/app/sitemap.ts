import type { MetadataRoute } from "next";
import { createServerSupabase } from "@/lib/supabase/server";

const siteUrl = "https://vahedyab.alishams.ir";
export const revalidate = 3600;

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const now = new Date();
  const routes: MetadataRoute.Sitemap = [
    { url: siteUrl, lastModified: now, changeFrequency: "daily", priority: 1 },
    { url: `${siteUrl}/listings`, lastModified: now, changeFrequency: "hourly", priority: 0.9 },
    { url: `${siteUrl}/agents`, lastModified: now, changeFrequency: "daily", priority: 0.8 },
    { url: `${siteUrl}/about`, lastModified: now, changeFrequency: "monthly", priority: 0.5 },
    { url: `${siteUrl}/faq`, lastModified: now, changeFrequency: "monthly", priority: 0.5 },
    { url: `${siteUrl}/terms`, lastModified: now, changeFrequency: "yearly", priority: 0.3 },
    { url: `${siteUrl}/guides`, lastModified: now, changeFrequency: "monthly", priority: 0.7 },
    { url: `${siteUrl}/guides/buy-apartment`, lastModified: now, changeFrequency: "yearly", priority: 0.6 },
    { url: `${siteUrl}/guides/rent-home`, lastModified: now, changeFrequency: "yearly", priority: 0.6 },
    { url: `${siteUrl}/guides/buy-land`, lastModified: now, changeFrequency: "yearly", priority: 0.6 }
  ];

  try {
    const supabase = await createServerSupabase();
    if (!supabase) return routes;

    const [{ data: listings }, { data: agents }] = await Promise.all([
      supabase.from("vahedyab_listings").select("id,published_at").eq("status", "published").order("published_at", { ascending: false }).limit(5000),
      supabase.from("vahedyab_profiles").select("user_id,verified_at").eq("public_profile_enabled", true).eq("verification_status", "verified").in("account_type", ["agent", "agency"]).order("verified_at", { ascending: false }).limit(2000)
    ]);

    for (const listing of listings || []) {
      routes.push({
        url: `${siteUrl}/listings/${listing.id}`,
        lastModified: listing.published_at ? new Date(listing.published_at) : now,
        changeFrequency: "weekly",
        priority: 0.8
      });
    }

    for (const agent of agents || []) {
      routes.push({
        url: `${siteUrl}/agents/${agent.user_id}`,
        lastModified: agent.verified_at ? new Date(agent.verified_at) : now,
        changeFrequency: "monthly",
        priority: 0.6
      });
    }
  } catch (error) {
    console.error("Sitemap generation failed:", error);
  }

  return routes;
}
