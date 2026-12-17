import type { Metadata } from "next";
import "./globals.css";
import BottomNavigation from "@/components/BottomNavigation";
import Footer from "@/components/Footer";

const siteUrl = "https://vahedyab.alishams.ir";
const siteTitle = "واحد‌یاب | خرید و فروش ملک، خرید خانه، رهن و اجاره";

export const metadata: Metadata = {
  metadataBase: new URL(siteUrl),
  title: {
    default: siteTitle,
    template: "%s | واحد‌یاب"
  },
  description: "در واحد‌یاب آگهی‌های خرید، فروش، رهن و اجاره آپارتمان، خانه، ویلا، زمین و املاک تجاری را جست‌وجو کنید و ملک مناسب خود را پیدا کنید.",
  applicationName: "واحد‌یاب",
  keywords: ["واحد‌یاب", "واحدیاب", "املاک", "خرید خانه", "خرید آپارتمان", "فروش ملک", "رهن و اجاره", "اجاره آپارتمان"],
  robots: { index: true, follow: true, googleBot: { index: true, follow: true, "max-image-preview": "large", "max-snippet": -1, "max-video-preview": -1 } },
  icons: {
    icon: [{ url: "/images/vahedyab-logo.png", type: "image/png" }],
    shortcut: ["/images/vahedyab-logo.png"],
    apple: [{ url: "/images/vahedyab-logo.png", type: "image/png" }]
  },
  openGraph: {
    title: siteTitle,
    description: "جست‌وجوی آگهی‌های خرید، فروش، رهن و اجاره ملک در سراسر ایران.",
    url: siteUrl,
    siteName: "واحد‌یاب",
    locale: "fa_IR",
    type: "website",
    images: [{ url: "/images/vahedyab-logo.png", alt: "واحد‌یاب، سامانه جست‌وجوی املاک" }]
  },
  twitter: {
    card: "summary",
    title: siteTitle,
    description: "جست‌وجوی خرید، فروش، رهن و اجاره ملک در واحد‌یاب.",
    images: ["/images/vahedyab-logo.png"]
  }
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="fa" dir="rtl">
      <body id="top">
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{
            __html: JSON.stringify({
              "@context": "https://schema.org",
              "@graph": [
                {
                  "@type": "Organization",
                  "@id": `${siteUrl}/#organization`,
                  name: "واحد‌یاب",
                  url: siteUrl,
                  logo: { "@type": "ImageObject", url: `${siteUrl}/images/vahedyab-logo.png` },
                  description: "سامانه جست‌وجو و معرفی آگهی‌های خرید، فروش، رهن و اجاره املاک."
                },
                {
                  "@type": "WebSite",
                  "@id": `${siteUrl}/#website`,
                  url: siteUrl,
                  name: "واحد‌یاب",
                  inLanguage: "fa-IR",
                  publisher: { "@id": `${siteUrl}/#organization` }
                }
              ]
            })
          }}
        />
        {children}
        <Footer />
        <BottomNavigation />
      </body>
    </html>
  );
}
