"use client";

import { Share2 } from "lucide-react";

export default function ShareListingButton({ listingId, title }: { listingId: string; title: string }) {
  async function share() {
    const url = `${window.location.origin}/listings/${listingId}`;
    const shareData = { title, text: `مشاهده این آگهی در واحد‌یاب: ${title}`, url };
    try {
      if (navigator.share) await navigator.share(shareData);
      else { await navigator.clipboard.writeText(url); window.alert("لینک آگهی کپی شد."); }
    } catch (error) {
      if (error instanceof Error && error.name !== "AbortError") {
        try { await navigator.clipboard.writeText(url); window.alert("لینک آگهی کپی شد."); }
        catch { window.alert("کپی لینک انجام نشد."); }
      }
    }
  }

  return <button className="vy-detail-share-button" type="button" onClick={() => void share()}><Share2 size={16}/> اشتراک‌گذاری</button>;
}
