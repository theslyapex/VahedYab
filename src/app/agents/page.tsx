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
    <AgentsDirectoryClient />
    <section className="container" aria-label="راهنمای معرفی مشاوران و آژانس‌های املاک" style={{padding:"28px 0 18px"}}>
      <h2>راهنمای انتخاب مشاور و آژانس املاک در واحد‌یاب</h2>
      <p>در این بخش، پروفایل عمومی متخصصان و آژانس‌هایی نمایش داده می‌شود که پروفایل آن‌ها برای عموم فعال است و وضعیت تأییدشان در واحد‌یاب ثبت شده است. پیش از شروع همکاری، محدوده فعالیت، اطلاعات معرفی و آگهی‌های منتشرشده هر متخصص را بررسی کنید.</p>
      <p>می‌توانید مشاوران و آژانس‌ها را بر اساس نام، نوع فعالیت، استان، شهرستان و شهر جست‌وجو کنید. نشان تأیید در واحد‌یاب به معنی جایگزینی استعلام رسمی مجوز یا بررسی مستقل مدارک پیش از انجام معامله نیست.</p>
    </section>
    {serverAgents?.length ? (
      <section className="container" aria-label="پیوندهای مستقیم پروفایل متخصصان تأییدشده" style={{padding:"8px 0 36px"}}>
        <h2>پروفایل مشاوران و آژانس‌های تأییدشده</h2>
        <ul>
          {serverAgents.map(profile => (
            <li key={profile.user_id}>
              <Link href={`/agents/${profile.user_id}`}>
                {profile.account_type === "agency" ? (profile.agency_name || profile.display_name || "آژانس املاک") : (profile.display_name || "مشاور املاک")}
              </Link>
              { [profile.city, profile.province_name].filter(Boolean).length ? `، ${[profile.city, profile.province_name].filter(Boolean).join("، ")}` : "" }
            </li>
          ))}
        </ul>
      </section>
    ) : null}
  </>
}
