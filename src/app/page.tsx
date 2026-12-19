import type { Metadata } from "next";
import Link from "next/link";
import HomePageClient from "./HomePageClient";

export const metadata: Metadata = {
  title: { absolute: "واحد‌یاب | سامانه جست‌وجوی املاک، خرید، فروش و اجاره" },
  description: "واحد‌یاب (واحد یاب)، سامانه جست‌وجوی آگهی‌های خرید، فروش، رهن و اجاره آپارتمان، خانه، ویلا، زمین و املاک تجاری در سراسر ایران. ملک موردنظرت را در واحد‌یاب پیدا کن.",
  alternates: { canonical: "https://vahedyab.alishams.ir/" },
  openGraph: { title: "واحد‌یاب | سامانه جست‌وجوی املاک، خرید، فروش و اجاره", description: "واحد‌یاب (واحد یاب)، سامانه جست‌وجوی آگهی‌های خرید، فروش، رهن و اجاره ملک در سراسر ایران.", url: "https://vahedyab.alishams.ir/", type: "website", locale: "fa_IR" }
};

export default function HomePage() {
  return <>
    <section className="container" aria-label="معرفی واحد‌یاب برای موتورهای جست‌وجو" style={{padding:"22px 0 8px"}}>
      <h2>جست‌وجوی خرید، فروش و اجاره ملک در ایران</h2>
      <p>واحد‌یاب بستری برای مشاهده و جست‌وجوی آگهی‌های ملکی است. می‌توانید آگهی‌های آپارتمان، خانه، ویلا، زمین، باغ و املاک تجاری را بر اساس موقعیت و شرایط معامله بررسی کنید.</p>
      <nav aria-label="دسترسی سریع به بخش‌های اصلی"><Link href="/listings">مشاهده آگهی‌های ملکی</Link> · <Link href="/agents">مشاوران و آژانس‌های املاک</Link> · <Link href="/guides">راهنمای خرید و اجاره ملک</Link> · <Link href="/faq">راهنمای کاربران</Link></nav>
    </section>
    <HomePageClient />
  </>;
}
