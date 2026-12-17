import type { Metadata } from "next";
export const metadata: Metadata = { title: "درباره واحد‌یاب", description: "با سامانه واحد‌یاب و راهکارهای آن برای جست‌وجو و معرفی آگهی‌های املاک آشنا شوید.", alternates: { canonical: "/about" } };
export default function AboutLayout({ children }: Readonly<{ children: React.ReactNode }>) { return children; }
