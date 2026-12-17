import type { Metadata } from "next";
import "./globals.css";
import BottomNavigation from "@/components/BottomNavigation";
import Footer from "@/components/Footer";

export const metadata: Metadata = {
  title: "واحد‌یاب | بازار هوشمند املاک",
  description: "جست‌وجو، خرید، فروش، رهن، اجاره و تهاتر ملک در واحد‌یاب.",
  applicationName: "واحد‌یاب",
  icons: {
    icon: [{ url: "/images/vahedyab-logo.png", type: "image/png" }],
    shortcut: ["/images/vahedyab-logo.png"],
    apple: [{ url: "/images/vahedyab-logo.png", type: "image/png" }]
  },
  metadataBase: new URL("https://vahedyab.alishams.ir"),
  openGraph: {
    title: "واحد‌یاب | بازار هوشمند املاک",
    description: "ملک مناسب خودت را هوشمندانه پیدا کن.",
    locale: "fa_IR",
    type: "website"
  }
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="fa" dir="rtl">
      <body id="top">{children}<Footer /><BottomNavigation /></body>
    </html>
  );
}