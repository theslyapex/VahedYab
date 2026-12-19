import type { Metadata } from "next";
import Link from "next/link";
import { createServerSupabase } from "@/lib/supabase/server";
import AgentsDirectoryClient from "./AgentsDirectoryClient";

export const metadata: Metadata = {
  title: "مشاوران و آژانس‌های املاک",
  description: "پروفایل عمومی مشاوران و آژانس‌های املاک تأییدشده و آگهی‌های منتشرشده آن‌ها را در واحد‌یاب بررسی کنید.",
  alternates: { canonical: "https://vahedyab.alishams.ir/agents" },
  openGraph: { title: "مشاوران و آژانس‌های املاک | واحد‌یاب", description: "پروفایل عمومی مشاوران و آژانس‌های املاک تأییدشده و آگهی‌های منتشرشده آن‌ها را در واحد‌یاب بررسی کنید.", url: "https://vahedyab.alishams.ir/agents", type: "website", locale: "fa_IR" }
};

export default async function AgentsDirectoryPage() {
  const supabase = await createServerSupabase();
  const { data: serverAgents } = supabase ? await supabase.from("vahedyab_profiles")
    .select("user_id,display_name,agency_name,account_type,city,province_name")
    .eq("public_profile_enabled", true).eq("verification_status", "verified")
    .in("account_type", ["agent", "agency"]).order("verified_at", { ascending: false }).limit(100) : { data: [] };
  return <>
    <section className="container" aria-label="معرفی مشاوران و آژانس‌های املاک" style={{padding:"18px 0 0"}}>
      <h2>مشاوران و آژانس‌های املاک</h2>
      <p>در این بخش، پروفایل عمومی متخصصان و آژانس‌هایی نمایش داده می‌شود که شرایط انتشار پروفایل و وضعیت تأیید آن‌ها در واحد‌یاب ثبت شده است. می‌توانید اطلاعات عمومی، محدوده فعالیت و آگهی‌های منتشرشده هر پروفایل را بررسی کنید.</p>
      <p>نمایش نشان تأیید در واحد‌یاب جایگزین استعلام رسمی مجوز یا بررسی مستقل هویت و مدارک پیش از معامله نیست.</p>
    </section>
    {serverAgents?.length ? <section className="container" aria-label="پیوند مستقیم به پروفایل متخصصان تأییدشده" style={{padding:"14px 0"}}><h2>پروفایل متخصصان املاک</h2><ul>{serverAgents.map(profile=><li key={profile.user_id}><Link href={`/agents/${profile.user_id}`}>{profile.account_type === "agency" ? (profile.agency_name || profile.display_name || "آژانس املاک") : (profile.display_name || "مشاور املاک")}</Link>، {[profile.city,profile.province_name].filter(Boolean).join("، ")}</li>)}</ul></section> : null}
    <AgentsDirectoryClient />
  </>;
}
