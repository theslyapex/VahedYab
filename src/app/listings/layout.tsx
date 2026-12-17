import type { Metadata } from "next";
import Link from "next/link";
import { createServerSupabase } from "@/lib/supabase/server";

export const metadata: Metadata = {
  title: "آگهی‌های خرید، فروش، رهن و اجاره ملک",
  description: "جست‌وجوی آگهی‌های منتشرشده آپارتمان، خانه، ویلا، زمین و املاک تجاری در سراسر ایران. خرید، فروش، رهن و اجاره ملک در واحد‌یاب.",
  alternates: { canonical: "/listings" },
  openGraph: { title: "جست‌وجوی آگهی‌های ملک | واحد‌یاب", description: "آگهی‌های خرید، فروش، رهن و اجاره ملک را در واحد‌یاب جست‌وجو کنید.", url: "/listings", type: "website" }
};

const propertyLabels: Record<string,string> = { apartment:"آپارتمان",house:"خانه",villa:"ویلا",land:"زمین",shop:"مغازه",office:"ملک اداری",industrial:"ملک صنعتی",warehouse:"انبار",other:"ملک" };
const transactionLabels: Record<string,string> = { sale:"فروش",rent:"اجاره",mortgage:"رهن کامل",mortgage_rent:"رهن و اجاره",exchange:"تهاتر" };
const money = (value: number | null) => value ? new Intl.NumberFormat("fa-IR").format(value) + " تومان" : "توافقی";

export default async function ListingsLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  const supabase = await createServerSupabase();
  let items: any[] = [];
  if (supabase) {
    const { data } = await supabase.from("vahedyab_listings")
      .select("id,title,property_type,transaction_type,city,neighborhood,area_sqm,price_total,deposit_amount,rent_amount,published_at")
      .eq("status","published").order("published_at",{ascending:false}).limit(12);
    items = data || [];
  }

  return <>
    <section aria-labelledby="vy-seo-listings-title" style={{maxWidth:1180,margin:"0 auto",padding:"22px 20px 10px",color:"var(--foreground,#26352b)"}}>
      <h2 id="vy-seo-listings-title" style={{fontSize:19,fontWeight:900,margin:"0 0 8px"}}>جست‌وجوی خرید، فروش، رهن و اجاره ملک در واحد‌یاب</h2>
      <p style={{fontSize:13,lineHeight:2.1,margin:"0 0 12px",color:"var(--muted-foreground,#66736a)"}}>
        در واحد‌یاب می‌توانید آگهی‌های آپارتمان، خانه، ویلا، زمین و املاک تجاری را بر اساس نوع معامله و موقعیت مکانی بررسی کنید. برای انتخاب آگاهانه‌تر، متراژ، تعداد اتاق، محدوده قیمت و امکانات ملک را با هم مقایسه کنید.
      </p>
      <nav aria-label="دسته‌بندی‌های جست‌وجوی ملک" style={{display:"flex",flexWrap:"wrap",gap:8,fontSize:12}}>
        {["خرید آپارتمان","فروش خانه","رهن و اجاره آپارتمان","خرید ویلا","خرید زمین","اجاره ملک تجاری"].map(label=><Link key={label} href="/listings" style={{padding:"7px 11px",border:"1px solid #dce5dc",borderRadius:999,textDecoration:"none",color:"inherit"}}>{label}</Link>)}
      </nav>
    </section>
    {items.length>0 && <section aria-labelledby="vy-latest-listings-title" style={{maxWidth:1180,margin:"0 auto",padding:"14px 20px 26px"}}>
      <h2 id="vy-latest-listings-title" style={{fontSize:17,fontWeight:900,margin:"0 0 12px"}}>آخرین آگهی‌های منتشرشده ملک</h2>
      <ul style={{display:"grid",gridTemplateColumns:"repeat(auto-fit,minmax(230px,1fr))",gap:10,listStyle:"none",padding:0,margin:0}}>
        {items.map(item=><li key={item.id} style={{border:"1px solid #e2e9e2",borderRadius:14,padding:12}}>
          <Link href={`/listings/${item.id}`} style={{fontWeight:800,textDecoration:"none",color:"inherit"}}>{item.title}</Link>
          <p style={{fontSize:12,lineHeight:1.9,margin:"6px 0 0",color:"#68756b"}}>{[propertyLabels[item.property_type]||"ملک",transactionLabels[item.transaction_type]||"معامله ملکی",item.city,item.neighborhood,item.area_sqm?`${item.area_sqm} متر`:null].filter(Boolean).join("، ")}</p>
          <p style={{fontSize:12,fontWeight:800,margin:"5px 0 0"}}>{item.transaction_type==="rent"||item.transaction_type==="mortgage_rent"?`رهن ${money(item.deposit_amount)}، اجاره ${money(item.rent_amount)}`:money(item.price_total||item.deposit_amount)}</p>
        </li>)}
      </ul>
    </section>}
    {children}
  </>;
}
