"use client";

import { useEffect, useState } from "react";
import { Heart } from "lucide-react";
import { createClient } from "@/lib/supabase/client";

export default function FavoriteButton({ listingId, compact = false }: { listingId: string; compact?: boolean }) {
  const [userId, setUserId] = useState<string | null>(null);
  const [saved, setSaved] = useState(false);
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [notice, setNotice] = useState("");
  const supabase = createClient();

  useEffect(() => {
    let active = true;
    async function check() {
      if (!supabase) { if (active) setLoading(false); return; }
      const { data: { user } } = await supabase.auth.getUser();
      if (!active) return;
      setUserId(user?.id || null);
      if (user) {
        const { data, error } = await supabase.from("vahedyab_favorites")
          .select("listing_id").eq("user_id", user.id).eq("listing_id", listingId).maybeSingle();
        if (active && !error) setSaved(!!data);
      }
      if (active) setLoading(false);
    }
    void check();
    return () => { active = false; };
  }, [listingId]);

  async function toggle() {
    if (!supabase || busy) return;
    if (!userId) {
      window.location.href = "/auth?next=" + encodeURIComponent(window.location.pathname);
      return;
    }
    setBusy(true);
    setNotice("");
    if (saved) {
      const { error } = await supabase.from("vahedyab_favorites").delete()
        .eq("user_id", userId).eq("listing_id", listingId);
      if (error) setNotice("حذف از علاقه‌مندی‌ها انجام نشد. دوباره تلاش کن.");
      else { setSaved(false); setNotice("از علاقه‌مندی‌ها حذف شد."); }
    } else {
      const { error } = await supabase.from("vahedyab_favorites")
        .upsert({ user_id: userId, listing_id: listingId }, { onConflict: "user_id,listing_id", ignoreDuplicates: true });
      if (error) setNotice("افزودن به علاقه‌مندی‌ها انجام نشد. دوباره تلاش کن.");
      else { setSaved(true); setNotice("به علاقه‌مندی‌ها اضافه شد."); }
    }
    setBusy(false);
  }

  return (
    <span className={compact ? "vy-favorite-wrap compact" : "vy-favorite-wrap"}>
      <button type="button" className={saved ? "vy-favorite-button is-saved" : "vy-favorite-button"}
        onClick={(event) => { event.preventDefault(); event.stopPropagation(); void toggle(); }}
        disabled={loading || busy} aria-pressed={saved}
        aria-label={saved ? "حذف از علاقه‌مندی‌ها" : "افزودن به علاقه‌مندی‌ها"}
        title={saved ? "حذف از علاقه‌مندی‌ها" : "افزودن به علاقه‌مندی‌ها"}>
        <Heart size={compact ? 19 : 18} fill={saved ? "currentColor" : "none"} />
      </button>
      {notice && <span className="vy-favorite-notice" role="status">{notice}</span>}
    </span>
  );
}
