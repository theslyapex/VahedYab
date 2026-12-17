import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "آگهی‌های خرید، فروش، رهن و اجاره ملک",
  description: "جست‌وجوی آگهی‌های منتشرشده آپارتمان، خانه، ویلا، زمین و املاک تجاری در سراسر ایران. خرید، فروش، رهن و اجاره ملک در واحد‌یاب.",
  alternates: { canonical: "/listings" },
  openGraph: {
    title: "جست‌وجوی آگهی‌های ملک | واحد‌یاب",
    description: "آگهی‌های خرید، فروش، رهن و اجاره ملک را در واحد‌یاب جست‌وجو کنید.",
    url: "/listings",
    type: "website",
  },
};

export default function ListingsLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return children;
}
