import type { Metadata } from "next";
import AgentsDirectoryClient from "./AgentsDirectoryClient";

export const metadata: Metadata = {
  title: "مشاوران و آژانس‌های املاک",
  description: "پروفایل عمومی مشاوران و آژانس‌های املاک تأییدشده و آگهی‌های منتشرشده آن‌ها را در واحد‌یاب بررسی کنید.",
  alternates: { canonical: "https://vahedyab.alishams.ir/agents" },
  openGraph: { title: "مشاوران و آژانس‌های املاک | واحد‌یاب", description: "پروفایل عمومی مشاوران و آژانس‌های املاک تأییدشده و آگهی‌های منتشرشده آن‌ها را در واحد‌یاب بررسی کنید.", url: "https://vahedyab.alishams.ir/agents", type: "website", locale: "fa_IR" }
};

export default function AgentsDirectoryPage() {
  return <>
    <section className="container" aria-label="معرفی مشاوران و آژانس‌های املاک" style={{padding:"18px 0 0"}}>
      <h1>مشاوران و آژانس‌های املاک</h1>
      <p>در این بخش، پروفایل عمومی متخصصان و آژانس‌هایی نمایش داده می‌شود که شرایط انتشار پروفایل و وضعیت تأیید آن‌ها در واحد‌یاب ثبت شده است. می‌توانید اطلاعات عمومی، محدوده فعالیت و آگهی‌های منتشرشده هر پروفایل را بررسی کنید.</p>
      <p>نمایش نشان تأیید در واحد‌یاب جایگزین استعلام رسمی مجوز یا بررسی مستقل هویت و مدارک پیش از معامله نیست.</p>
    </section>
    <AgentsDirectoryClient />
  </>;
}
