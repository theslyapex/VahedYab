import type { Metadata } from "next";
import { createServerSupabase } from "@/lib/supabase/server";

const siteUrl = "https://vahedyab.alishams.ir";

export async function generateMetadata({ params }: { params: Promise<{ id: string }> }): Promise<Metadata> {
  const { id } = await params;
  const supabase = await createServerSupabase();
  if (!supabase) return { robots: { index: false, follow: true } };

  const { data: item } = await supabase.from("vahedyab_listings")
    .select("id,title,description,property_type,transaction_type,city,neighborhood,area_sqm,published_at")
    .eq("id", id).eq("status", "published").maybeSingle();

  if (!item) return { title: "آگهی ملک پیدا نشد", robots: { index: false, follow: true } };

  const propertyLabels: Record<string, string> = {
    apartment: "آپارتمان", house: "خانه", villa: "ویلا", land: "زمین",
    shop: "مغازه", office: "ملک اداری", industrial: "ملک صنعتی", warehouse: "انبار", other: "ملک"
  };
  const transactionLabels: Record<string, string> = {
    sale: "فروش", rent: "اجاره", mortgage: "رهن کامل", mortgage_rent: "رهن و اجاره", exchange: "تهاتر"
  };
  const title = [item.title, propertyLabels[item.property_type] || "ملک", transactionLabels[item.transaction_type] || "معامله ملکی", item.city].filter(Boolean).join(" | ");
  const description = [item.description?.slice(0, 145), item.area_sqm ? `${item.area_sqm} متر` : null, item.neighborhood, item.city].filter(Boolean).join("، ").slice(0, 300) || `مشاهده جزئیات آگهی ${item.title} در واحد‌یاب.`;
  const canonical = `/listings/${item.id}`;

  return {
    title,
    description,
    alternates: { canonical },
    robots: { index: true, follow: true, googleBot: { index: true, follow: true, "max-image-preview": "large" } },
    openGraph: { title, description, url: `${siteUrl}${canonical}`, type: "article", locale: "fa_IR" }
  };
}

export default function ListingDetailLayout({ children }: Readonly<{ children: React.ReactNode }>) { return children; }
