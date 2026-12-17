import type { Metadata } from "next";
export const metadata: Metadata = { title: "سؤالات متداول", description: "پاسخ پرسش‌های متداول درباره ثبت آگهی رایگان، جست‌وجوی ملک و استفاده از خدمات واحد‌یاب.", alternates: { canonical: "/faq" } };
export default function FAQLayout({ children }: Readonly<{ children: React.ReactNode }>) { return children; }
