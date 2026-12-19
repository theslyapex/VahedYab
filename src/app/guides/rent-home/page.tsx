import type { Metadata } from "next";
import Link from "next/link";

const title = "راهنمای اجاره خانه و آپارتمان، نکات پیش از قرارداد";
const description = "راهنمای بررسی خانه اجاره‌ای؛ بازدید، ودیعه و اجاره ماهانه، وضعیت وسایل، تعهدات موجر و مستأجر و صورت‌جلسه تحویل.";

export const metadata: Metadata = {
  title,
  description,
  alternates: { canonical: "https://vahedyab.alishams.ir/guides/rent-home" },
  openGraph: { title: title + " | واحد‌یاب", description, url: "https://vahedyab.alishams.ir/guides/rent-home", type: "article", locale: "fa_IR" }
};

const sections = [
  ["ملک و محله را حضوری بررسی کنید", "موقعیت، دسترسی، نور، تهویه، فشار آب، سیستم گرمایش و سرمایش، وضعیت آسانسور و پارکینگ را بررسی کنید. درباره هزینه شارژ، مقررات ساختمان، حیوانات خانگی در صورت اهمیت و محدودیت‌های استفاده از مشاعات سؤال کنید."],
  ["مبلغ ودیعه و اجاره را دقیق ثبت کنید", "مبلغ ودیعه، اجاره ماهانه، زمان پرداخت و روش پرداخت باید در قرارداد روشن باشد. اگر درباره تبدیل ودیعه و اجاره توافق می‌کنید، مبلغ و زمان اجرای تغییر را دقیق و مکتوب کنید و به توافق شفاهی اکتفا نکنید."],
  ["هویت و اختیار موجر را بررسی کنید", "هویت طرف قرارداد و مالکیت یا اختیار قانونی او برای اجاره‌دادن ملک را بررسی کنید. اگر شخص دیگری به نمایندگی اقدام می‌کند، مدارک نمایندگی و حدود اختیار او را ببینید."],
  ["وضعیت وسایل و عیب‌های ملک را ثبت کنید", "در خانه‌های دارای وسایل یا تجهیزات، فهرست اقلام، وضعیت ظاهری و کارکرد آن‌ها را در زمان تحویل ثبت کنید. خرابی‌های موجود، لکه‌ها، آسیب‌ها و تعداد کلیدها را در صورت‌جلسه بنویسید و در صورت توافق، عکس‌های تاریخ‌دار نگه دارید."],
  ["تعهدات و هزینه‌ها را روشن کنید", "مسئولیت تعمیرات، هزینه شارژ، قبوض، نگهداری تجهیزات و نحوه رسیدگی به خرابی‌ها را مشخص کنید. شرایط تمدید، تخلیه، بازگرداندن ودیعه و خسارت‌های احتمالی باید در قرارداد قابل فهم باشد."],
  ["تحویل و تخلیه را مستند کنید", "در زمان تحویل، قرائت کنتورها، تعداد کلیدها، وضعیت وسایل و تاریخ تحویل را ثبت کنید. هنگام تخلیه نیز صورت‌جلسه و رسید تحویل تهیه کنید تا اختلاف درباره وضعیت ملک و زمان تحویل کاهش یابد."]
];

export default function RentHomeGuide() {
  const schema = { "@context":"https://schema.org", "@type":"Article", "headline":title, "description":description, "inLanguage":"fa-IR", "author":{"@type":"Organization","name":"واحد‌یاب","url":"https://vahedyab.alishams.ir"}, "publisher":{"@type":"Organization","name":"واحد‌یاب","url":"https://vahedyab.alishams.ir"}, "mainEntityOfPage":"https://vahedyab.alishams.ir/guides/rent-home" };
  return <main className="container" dir="rtl" style={{maxWidth:850,padding:"30px 0 90px"}}>
    <nav aria-label="مسیر صفحه"><Link href="/">صفحه اصلی</Link> / <Link href="/guides">راهنمای املاک</Link> / اجاره خانه</nav>
    <article><header style={{padding:"28px 0 16px"}}><h1>{title}</h1><p>{description}</p></header>
      <p>پیش از اجاره، فقط ظاهر خانه و مبلغ اجاره را مقایسه نکنید. وضعیت ملک، مدارک طرف قرارداد و جزئیات تعهدات باید پیش از پرداخت و امضا روشن باشند.</p>
      {sections.map(([heading,body])=><section key={heading} style={{padding:"15px 0",borderTop:"1px solid #e4e9e1"}}><h2>{heading}</h2><p>{body}</p></section>)}
      <p>برای یافتن گزینه‌های موجود، <Link href="/listings">آگهی‌های رهن و اجاره</Link> را بررسی کنید. این راهنما عمومی است و جایگزین بررسی مدارک یا مشاوره حقوقی مستقل نیست.</p>
    </article>
    <script type="application/ld+json" dangerouslySetInnerHTML={{__html:JSON.stringify(schema)}}/>
  </main>;
}
