import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "مشاوران و آژانس‌های املاک",
  description: "فهرست مشاوران و آژانس‌های املاک تأییدشده در واحد‌یاب را بررسی کنید، سوابق حرفه‌ای و آگهی‌های منتشرشده آن‌ها را ببینید.",
  alternates: { canonical: "/agents" },
  openGraph: { title: "شبکه متخصصان املاک | واحد‌یاب", description: "مشاوران و آژانس‌های املاک تأییدشده را در واحد‌یاب پیدا کنید.", url: "/agents", type: "website" }
};

export default function AgentsLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return children;
}
