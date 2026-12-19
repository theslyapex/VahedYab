import type { Metadata } from "next";
import HomePageClient from "./HomePageClient";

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

export default function HomePage() {
  return <HomePageClient />;
}
