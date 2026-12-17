import type { Metadata } from "next";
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

export default function PublicAgentLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return children;
}
