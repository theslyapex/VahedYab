import type { Metadata } from "next";
export const metadata: Metadata = { title: "قوانین و شرایط استفاده", description: "قوانین ثبت آگهی و استفاده از خدمات سامانه واحد‌یاب.", alternates: { canonical: "/terms" } };
export default function TermsLayout({ children }: Readonly<{ children: React.ReactNode }>) { return children; }
