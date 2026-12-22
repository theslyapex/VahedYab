import type { Metadata } from "next";
import { createServerSupabase } from "@/lib/supabase/server";
import HomePageClient, { type Listing } from "./HomePageClient";

export const metadata: Metadata = {
  title: { absolute: "واحد‌یاب | سامانه جست‌وجوی املاک، خرید، فروش و اجاره" },
  description: "واحد‌یاب (واحد یاب)، سامانه جست‌وجوی آگهی‌های خرید، فروش، رهن و اجاره آپارتمان، خانه، ویلا، زمین و املاک تجاری در سراسر ایران. ملک موردنظرت را در واحد‌یاب پیدا کن.",
  alternates: { canonical: "https://vahedyab.alishams.ir/" },
  openGraph: {
    title: "واحد‌یاب | سامانه جست‌وجوی املاک، خرید، فروش و اجاره",
    description: "واحد‌یاب (واحد یاب)، سامانه جست‌وجوی آگهی‌های خرید، فروش، رهن و اجاره ملک در سراسر ایران.",
    url: "https://vahedyab.alishams.ir/",
    type: "website",
    locale: "fa_IR"
  }
};

export default async function HomePage() {
  const supabase = await createServerSupabase();
  const { data } = supabase
    ? await supabase
        .from("vahedyab_listings")
        .select("id,title,property_type,transaction_type,transaction_types,city,neighborhood,area_sqm,bedrooms,price_total,deposit_amount,rent_amount,building_year,created_at,published_at,vahedyab_listing_media(storage_path,is_cover)")
        .eq("status", "published")
        .or("expires_at.is.null,expires_at.gt." + new Date().toISOString())
        .order("published_at", { ascending: false })
        .limit(100)
    : { data: [] };

  const listings = (data ?? []) as Listing[];
  const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL ?? "";
  const itemListSchema = {
    "@context": "https://schema.org",
    "@type": "ItemList",
    name: "آگهی‌های تازه منتشرشده در واحد‌یاب",
    numberOfItems: listings.length,
    itemListElement: listings.map((item, index) => {
      const media = item.vahedyab_listing_media?.find((entry) => entry.is_cover)
        ?? item.vahedyab_listing_media?.[0];
      return {
        "@type": "ListItem",
        position: index + 1,
        url: `https://vahedyab.alishams.ir/listings/${item.id}`,
        name: item.title,
        ...(media ? { image: `${supabaseUrl}/storage/v1/object/public/vahedyab-property-media/${media.storage_path}` } : {})
      };
    })
  };

  return (
    <>
      <HomePageClient initialListings={listings} />
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(itemListSchema).replace(/</g, "\\u003c") }}
      />
    </>
  );
}
