import type { MetadataRoute } from "next";

export default function robots(): MetadataRoute.Robots {
  return {
    rules: [
      {
        userAgent: "*",
        allow: ["/", "/listings", "/agents", "/about", "/faq", "/terms"],
        disallow: ["/account", "/auth", "/admin", "/submit", "/api"]
      }
    ],
    sitemap: "https://vahedyab.alishams.ir/sitemap.xml",
    host: "https://vahedyab.alishams.ir"
  };
}
