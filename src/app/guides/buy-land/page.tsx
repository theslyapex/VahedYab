import type { Metadata } from "next";
import Link from "next/link";

const title = "راهنمای خرید زمین، بررسی کاربری و مدارک";
const description = "پیش از خرید زمین، موقعیت، حدود و مساحت، نوع کاربری، دسترسی، حقوق و محدودیت‌ها و مدارک ثبتی را بررسی کنید.";

export const metadata: Metadata = {
  title,
  description,
  alternates: { canonical: "https://vahedyab.alishams.ir/guides/buy-land" },
  openGraph: { title: title + " | واحد‌یاب", description, url: "https://vahedyab.alishams.ir/guides/buy-land", type: "article", locale: "fa_IR" }
};

const sections = [
  ["موقعیت و دسترسی زمین را بررسی کنید", "نشانی، راه دسترسی، وضعیت راه در فصل‌های مختلف، همجواری‌ها، شیب زمین و امکانات زیرساختی مانند آب، برق و گاز را بررسی کنید. فاصله واقعی تا راه اصلی و خدمات موردنیاز را در بازدید حضوری بسنجید."],
  ["حدود و مساحت را با مدارک تطبیق دهید", "حدود اربعه، مساحت، مختصات و نشانه‌های مرزی باید با مدارک معتبر و وضعیت موجود تطبیق داده شوند. در صورت ابهام یا اختلاف، پیش از معامله از کارشناس نقشه‌برداری و مرجع ثبتی ذی‌صلاح کمک بگیرید."],
  ["کاربری و امکان استفاده را استعلام کنید", "عنوان‌هایی مانند مسکونی، کشاورزی، باغی یا صنعتی را صرفاً بر اساس گفته فروشنده قطعی تلقی نکنید. نوع کاربری، محدودیت ساخت‌وساز، قرارگیری در محدوده یا حریم و ضوابط محلی باید از مراجع رسمی مرتبط استعلام شوند."],
  ["وضعیت حقوقی و ثبتی را بررسی کنید", "مالکیت، پلاک ثبتی، بازداشت، وثیقه، حقوق ارتفاقی، حق عبور، حق‌آبه و ادعاهای اشخاص ثالث را بررسی کنید. برای زمین‌های مشاع یا دارای وراث، حدود اختیار و سهم هر شخص باید روشن باشد."],
  ["هزینه‌های پنهان را در نظر بگیرید", "هزینه آماده‌سازی، دیوارکشی، تسطیح، دسترسی، انشعابات، نگهداری و عوارض احتمالی را برآورد کنید. زمینی که قیمت اولیه پایین‌تری دارد ممکن است برای قابل استفاده شدن هزینه بیشتری نیاز داشته باشد."],
  ["شرایط معامله را دقیق مکتوب کنید", "مشخصات ثبتی و مکانی زمین، مساحت مورد توافق، مبلغ، زمان‌بندی پرداخت، زمان تحویل، تعهد به ارائه مدارک و مسئولیت پیگیری استعلام‌ها را در قرارداد روشن کنید."]
];

export default function BuyLandGuide() {
  const schema = { "@context":"https://schema.org", "@type":"Article", "headline":title, "description":description, "inLanguage":"fa-IR", "author":{"@type":"Organization","name":"واحد‌یاب","url":"https://vahedyab.alishams.ir"}, "publisher":{"@type":"Organization","name":"واحد‌یاب","url":"https://vahedyab.alishams.ir"}, "mainEntityOfPage":"https://vahedyab.alishams.ir/guides/buy-land" };
  return <main className="container" dir="rtl" style={{maxWidth:850,padding:"30px 0 90px"}}>
    <nav aria-label="مسیر صفحه"><Link href="/">صفحه اصلی</Link> / <Link href="/guides">راهنمای املاک</Link> / خرید زمین</nav>
    <article><header style={{padding:"28px 0 16px"}}><h1>{title}</h1><p>{description}</p></header>
      <p>خرید زمین به بررسی‌های متفاوتی نسبت به خرید آپارتمان نیاز دارد. موقعیت مناسب به‌تنهایی کافی نیست؛ کاربری، حدود، دسترسی و وضعیت حقوقی باید پیش از هر پرداخت بررسی شوند.</p>
      {sections.map(([heading,body])=><section key={heading} style={{padding:"15px 0",borderTop:"1px solid #e4e9e1"}}><h2>{heading}</h2><p>{body}</p></section>)}
      <p>برای مشاهده فایل‌های موجود، <Link href="/listings">آگهی‌های ملکی واحد‌یاب</Link> را ببینید. این مطلب راهنمای عمومی است و استعلام رسمی و بررسی تخصصی هر زمین ضروری است.</p>
    </article>
    <script type="application/ld+json" dangerouslySetInnerHTML={{__html:JSON.stringify(schema)}}/>
  </main>;
}
