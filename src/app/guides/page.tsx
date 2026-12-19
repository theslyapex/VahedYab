import type { Metadata } from "next";
import Link from "next/link";

export const metadata: Metadata = {
  title: "راهنمای خرید، فروش و اجاره ملک",
  description: "راهنماهای کاربردی واحد‌یاب برای بررسی آگهی، خرید آپارتمان، اجاره خانه و ارزیابی زمین پیش از معامله.",
  alternates: { canonical: "https://vahedyab.alishams.ir/guides" },
  openGraph: { title: "راهنمای خرید، فروش و اجاره ملک | واحد‌یاب", description: "راهنماهای کاربردی واحد‌یاب برای بررسی آگهی، خرید آپارتمان، اجاره خانه و ارزیابی زمین پیش از معامله.", url: "https://vahedyab.alishams.ir/guides", type: "website", locale: "fa_IR" }
};

const guides = [
  { href: "/guides/buy-apartment", title: "راهنمای خرید آپارتمان", description: "چک‌لیست بررسی موقعیت، سند، ساختمان، قیمت و شرایط قرارداد پیش از خرید." },
  { href: "/guides/rent-home", title: "راهنمای اجاره خانه", description: "نکات بررسی ملک، مبلغ ودیعه و اجاره، تعهدات طرفین و تحویل واحد." },
  { href: "/guides/buy-land", title: "راهنمای خرید زمین", description: "مواردی که پیش از خرید زمین باید درباره موقعیت، کاربری، دسترسی و مدارک بررسی کنید." }
];

export default function GuidesPage() {
  return <main className="container" dir="rtl" style={{padding:"34px 0 90px",maxWidth:900}}>
    <nav aria-label="مسیر صفحه"><Link href="/">صفحه اصلی</Link> / راهنمای املاک</nav>
    <header style={{padding:"28px 0 20px"}}>
      <h1>راهنمای تصمیم‌گیری برای خرید، فروش و اجاره ملک</h1>
      <p>انتخاب ملک فقط مقایسه قیمت و تصاویر نیست. پیش از بازدید، مذاکره یا پرداخت، اطلاعات آگهی را با مدارک و شرایط واقعی ملک تطبیق دهید. راهنماهای زیر برای منظم‌کردن بررسی‌های اولیه تهیه شده‌اند.</p>
    </header>
    <section aria-label="راهنماهای واحد‌یاب">
      {guides.map(item=><article key={item.href} style={{padding:"20px 0",borderTop:"1px solid #e4e9e1"}}>
        <h2><Link href={item.href}>{item.title}</Link></h2><p>{item.description}</p><Link href={item.href}>مطالعه راهنما</Link>
      </article>)}
    </section>
    <p>این مطالب راهنمای عمومی هستند و جایگزین بررسی مستقل اسناد، استعلام از مراجع ذی‌صلاح یا مشاوره تخصصی حقوقی و ثبتی نیستند.</p>
  </main>;
}
