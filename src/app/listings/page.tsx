import type { Metadata } from "next";
import Link from "next/link";
import { createServerSupabase } from "@/lib/supabase/server";
import { formatPrice } from "@/lib/format";
import ListingsPageClient from "./ListingsPageClient";

export const metadata: Metadata = {
  title: "آگهی‌های خرید، فروش، رهن و اجاره ملک",
  description: "آگهی‌های منتشرشده آپارتمان، خانه، ویلا، زمین و املاک تجاری را بر اساس شهر، نوع معامله و مشخصات ملک جست‌وجو کنید.",
  alternates: { canonical: "https://vahedyab.alishams.ir/listings" },
  openGraph: {
    title: "آگهی‌های خرید، فروش، رهن و اجاره ملک | واحد‌یاب",
    description: "آگهی‌های منتشرشده آپارتمان، خانه، ویلا، زمین و املاک تجاری را بر اساس شهر، نوع معامله و مشخصات ملک جست‌وجو کنید.",
    url: "https://vahedyab.alishams.ir/listings",
    type: "website",
    locale: "fa_IR",
  },
};

const transactionLabels: Record<string, string> = {
  sale: "فروش",
  rent: "اجاره",
  mortgage: "رهن کامل",
  mortgage_rent: "رهن و اجاره",
  exchange: "تهاتر",
};

const propertyLabels: Record<string, string> = {
  apartment: "آپارتمان",
  house: "خانه",
  villa: "ویلا",
  land: "زمین",
  shop: "مغازه",
  office: "واحد اداری",
  industrial: "ملک صنعتی",
  warehouse: "انبار",
};

const fallbackImage = "https://vahedyab.alishams.ir/images/vahedyab-logo.png";

export default async function ListingsPage() {
  const supabase = await createServerSupabase();
  const { data: serverListings } = supabase
    ? await supabase
        .from("vahedyab_listings")
        .select("id,title,description,property_type,transaction_type,transaction_types,province,city,district,neighborhood,area_sqm,bedrooms,price_total,deposit_amount,rent_amount,published_at,vahedyab_listing_media(storage_path,is_cover)")
        .eq("status", "published")
        .or("expires_at.is.null,expires_at.gt." + new Date().toISOString())
        .order("published_at", { ascending: false })
        .limit(24)
    : { data: [] };

  const listings = serverListings ?? [];
  const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL ?? "";
  const itemListSchema = {
    "@context": "https://schema.org",
    "@type": "ItemList",
    name: "آگهی‌های منتشرشده ملک در واحد‌یاب",
    itemListOrder: "https://schema.org/ItemListOrderDescending",
    numberOfItems: listings.length,
    itemListElement: listings.map((item, index) => {
      const media = item.vahedyab_listing_media?.find((entry: { storage_path: string; is_cover: boolean }) => entry.is_cover)
        ?? item.vahedyab_listing_media?.[0];
      const image = media
        ? `${supabaseUrl}/storage/v1/object/public/vahedyab-property-media/${media.storage_path}`
        : fallbackImage;
      return {
        "@type": "ListItem",
        position: index + 1,
        url: `https://vahedyab.alishams.ir/listings/${item.id}`,
        name: item.title,
        image,
      };
    }),
  };

  return (
    <>
      <ListingsPageClient />

      <section className="container" aria-label="راهنمای جست‌وجوی آگهی‌های ملکی" style={{ padding: "18px 0 0" }}>
        <p>در واحد‌یاب می‌توانید آگهی‌های منتشرشده خرید و فروش، رهن و اجاره و تهاتر ملک را بررسی کنید. جست‌وجو بر اساس نوع ملک، استان، شهرستان، شهر، محله، قیمت، متراژ، سال ساخت و امکانات انجام می‌شود.</p>
        <p>دسته‌های ملکی شامل آپارتمان، خانه و ویلا، زمین و باغ، مغازه، دفتر اداری و املاک صنعتی است. جزئیات و شرایط هر آگهی را پیش از تماس با منتشرکننده بررسی کنید.</p>
      </section>

      {listings.length > 0 && (
        <section className="container" aria-labelledby="server-listings-title" style={{ padding: "14px 0 24px" }}>
          <h2 id="server-listings-title">آگهی‌های منتشرشده در واحد‌یاب</h2>
          <div className="listing-grid" style={{ marginTop: 14 }}>
            {listings.map((item) => {
              const media = item.vahedyab_listing_media?.find((entry: { storage_path: string; is_cover: boolean }) => entry.is_cover)
                ?? item.vahedyab_listing_media?.[0];
              const image = media
                ? `${supabaseUrl}/storage/v1/object/public/vahedyab-property-media/${media.storage_path}`
                : fallbackImage;
              const transactionTypes = Array.isArray(item.transaction_types) && item.transaction_types.length
                ? item.transaction_types
                : [item.transaction_type];
              const transactionLabel = transactionTypes.map((type: string) => transactionLabels[type] ?? type).join("، ");
              const amount = item.transaction_type === "rent" || item.transaction_type === "mortgage_rent"
                ? item.rent_amount
                : item.transaction_type === "mortgage"
                  ? item.deposit_amount
                  : item.price_total;

              return (
                <article className="listing-card vy-property-card" key={item.id}>
                  <Link className="listing-card-link" href={`/listings/${item.id}`}>
                    <div className="listing-image vy-property-image">
                      <img src={image} alt={item.title} loading="lazy" />
                      <span className="tag">{transactionLabel}</span>
                      <span className="vy-property-type">{propertyLabels[item.property_type] ?? "ملک"}</span>
                    </div>
                    <div className="listing-body vy-property-body">
                      <div className="vy-property-title-row">
                        <h3 className="listing-title">{item.title}</h3>
                        <span className="vy-property-location">
                          {[item.province, item.city, item.neighborhood].filter(Boolean).join("، ") || "موقعیت ثبت نشده"}
                        </span>
                      </div>
                      <div className="specs vy-property-specs">
                        {item.area_sqm != null && <span className="spec">{Number(item.area_sqm).toLocaleString("fa-IR")} متر مربع</span>}
                        {item.bedrooms != null && <span className="spec">{Number(item.bedrooms).toLocaleString("fa-IR")} خواب</span>}
                      </div>
                      <div className="vy-property-price-row">
                        <div>
                          <small>{item.transaction_type === "rent" || item.transaction_type === "mortgage_rent" ? "اجاره ماهانه" : item.transaction_type === "mortgage" ? "مبلغ رهن" : "قیمت پیشنهادی"}</small>
                          <div className="price">{amount ? formatPrice(Number(amount)) : "توافقی"}</div>
                        </div>
                        <span className="vy-property-open">مشاهده جزئیات <span>←</span></span>
                      </div>
                    </div>
                  </Link>
                </article>
              );
            })}
          </div>
        </section>
      )}

      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(itemListSchema).replace(/</g, "\\u003c") }}
      />

    </>
  );
}
