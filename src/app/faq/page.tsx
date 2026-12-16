import type { Metadata } from "next";
import FAQContent from "./FAQContent";

export const metadata: Metadata = {
  title: "سؤالات متداول | واحد‌یاب",
  description: "پاسخ پرسش‌های متداول درباره جست‌وجوی ملک، ثبت آگهی، حساب کاربری، مشاوران، امنیت و پرداخت در واحد‌یاب.",
};

export default function FAQPage() {
  return <FAQContent />;
}
