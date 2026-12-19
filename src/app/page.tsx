import type { Metadata } from "next";
import HomePageClient from "./HomePageClient";

export const metadata: Metadata = {
  title: "خرید و فروش ملک، خرید خانه، رهن و اجاره",
  description: "جست‌وجوی آگهی‌های واقعی خرید، فروش، رهن و اجاره آپارتمان، خانه، ویلا، زمین و املاک تجاری در ایران.",
  alternates: { canonical: "https://vahedyab.alishams.ir/" },
  openGraph: { title: "واحد‌یاب | خرید و فروش ملک، خرید خانه، رهن و اجاره", description: "جست‌وجوی آگهی‌های واقعی خرید، فروش، رهن و اجاره آپارتمان، خانه، ویلا، زمین و املاک تجاری در ایران.", url: "https://vahedyab.alishams.ir/", type: "website", locale: "fa_IR" }
};

export default function HomePage() {
  return <>
    <section className="container" aria-label="معرفی واحد‌یاب برای موتورهای جست‌وجو" style={{padding:"22px 0 8px"}}>
      <h2>جست‌وجوی خرید، فروش و اجاره ملک در ایران</h2>
      <p>واحد‌یاب بستری برای مشاهده و جست‌وجوی آگهی‌های ملکی است. می‌توانید آگهی‌های آپارتمان، خانه، ویلا، زمین، باغ و املاک تجاری را بر اساس موقعیت و شرایط معامله بررسی کنید.</p>
      <nav aria-label="دسترسی سریع به بخش‌های اصلی"><a href="/listings">مشاهده آگهی‌های ملکی</a> · <a href="/agents">مشاوران و آژانس‌های املاک</a> · <a href="/guides">راهنمای خرید و اجاره ملک</a> · <a href="/faq">راهنمای کاربران</a></nav>
    </section>
    <HomePageClient />
  </>;
}
