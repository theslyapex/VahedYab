import type { Metadata } from "next";
import Link from "next/link";
import { createServerSupabase } from "@/lib/supabase/server";
import ListingsPageClient from "./ListingsPageClient";

export const metadata: Metadata = {
  title: "آگهی‌های خرید، فروش، رهن و اجاره ملک",
  description: "آگهی‌های منتشرشده آپارتمان، خانه، ویلا، زمین و املاک تجاری را بر اساس شهر، نوع معامله و مشخصات ملک جست‌وجو کنید.",
  alternates: { canonical: "https://vahedyab.alishams.ir/listings" },
  openGraph: { title: "آگهی‌های خرید، فروش، رهن و اجاره ملک | واحد‌یاب", description: "آگهی‌های منتشرشده آپارتمان، خانه، ویلا، زمین و املاک تجاری را بر اساس شهر، نوع معامله و مشخصات ملک جست‌وجو کنید.", url: "https://vahedyab.alishams.ir/listings", type: "website", locale: "fa_IR" }
};

export default async function ListingsPage() {
  const supabase = await createServerSupabase();
  const { data: serverListings } = supabase ? await supabase.from("vahedyab_listings")
    .select("id,title,property_type,transaction_type,city,neighborhood,published_at")
    .eq("status", "published").order("published_at", { ascending: false }).limit(60) : { data: [] };
  return <>
    <section className="container" aria-label="راهنمای جست‌وجوی آگهی‌های ملکی" style={{padding:"18px 0 0"}}>
      <p>در واحد‌یاب می‌توانید آگهی‌های منتشرشده خرید و فروش، رهن و اجاره و تهاتر ملک را بررسی کنید. جست‌وجو بر اساس نوع ملک، استان، شهرستان، شهر، محله، قیمت، متراژ، سال ساخت و امکانات انجام می‌شود.</p>
      <p>دسته‌های ملکی شامل آپارتمان، خانه و ویلا، زمین و باغ، مغازه، دفتر اداری و املاک صنعتی است. جزئیات و شرایط هر آگهی را پیش از تماس با منتشرکننده بررسی کنید.</p>
    </section>
    {serverListings?.length ? <section className="container" aria-label="پیوند مستقیم به آگهی‌های منتشرشده" style={{padding:"14px 0"}}><h2>آگهی‌های منتشرشده در واحد‌یاب</h2><ul>{serverListings.map(item=><li key={item.id}><Link href={`/listings/${item.id}`}>{item.title}</Link>، {[item.neighborhood,item.city].filter(Boolean).join("، ")}</li>)}</ul></section> : null}
    <ListingsPageClient />
  </>;
}
