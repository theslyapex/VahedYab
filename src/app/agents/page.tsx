"use client";

import PremiumSelect from "@/components/PremiumSelect";

import { useEffect, useMemo, useState } from "react";
import Link from "next/link";
import { BadgeCheck, Building2, MapPin, Search, SlidersHorizontal, UserRound, X } from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import locations from "@/data/iran-locations.json";

type Profile = {
  user_id: string; display_name: string | null; avatar_path: string | null;
  account_type: "agent" | "agency"; created_at: string; bio: string | null;
  agency_name: string | null; website: string | null; verification_status: string;
  province_id: number | null; province_name: string | null; county_id: number | null;
  county_name: string | null; city_id: number | null; city: string | null;
};
type LocationRow = { id: number; name: string; province_id?: number; county_id?: number };
const provinces = locations.provinces as LocationRow[];
const counties = locations.counties as LocationRow[];
const cities = locations.cities as LocationRow[];

function normalize(value: string) {
  return value.toLocaleLowerCase("fa").replace(/[يى]/g, "ی").replace(/ك/g, "ک").replace(/[\u200c\s]+/g, " ").trim();
}

export default function AgentsDirectoryPage() {
  const [profiles, setProfiles] = useState<Profile[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [query, setQuery] = useState("");
  const [type, setType] = useState("all");
  const [provinceId, setProvinceId] = useState("");
  const [countyId, setCountyId] = useState("");
  const [cityId, setCityId] = useState("");

  useEffect(() => {
    let alive = true;
    async function load() {
      const supabase = createClient();
      if (!supabase) { setError("اتصال سامانه در دسترس نیست."); setLoading(false); return; }
      const allProfiles: Profile[] = [];
      let offset = 0;
      let requestError: { message: string } | null = null;
      while (true) {
        const { data, error } = await supabase.from("vahedyab_profiles")
          .select("user_id,display_name,avatar_path,account_type,created_at,bio,agency_name,website,verification_status,province_id,province_name,county_id,county_name,city_id,city")
          .eq("public_profile_enabled", true).eq("verification_status", "verified")
          .in("account_type", ["agent", "agency"]).order("verified_at", { ascending: false })
          .range(offset, offset + 499);
        if (error) { requestError = error; break; }
        const batch = (data || []) as Profile[];
        allProfiles.push(...batch);
        if (batch.length < 500) break;
        offset += 500;
      }
      if (!alive) return;
      if (requestError) setError("دریافت فهرست مشاوران با خطا روبه‌رو شد. لطفاً دوباره تلاش کنید.");
      else setProfiles(allProfiles);
      setLoading(false);
    }
    void load();
    return () => { alive = false; };
  }, []);

  const availableCounties = useMemo(() => counties.filter(x => !provinceId || String(x.province_id) === provinceId), [provinceId]);
  const availableCities = useMemo(() => cities.filter(x => (!provinceId || String(x.province_id) === provinceId) && (!countyId || String(x.county_id) === countyId)), [provinceId, countyId]);
  const filtered = useMemo(() => {
    const term = normalize(query);
    return profiles.filter(profile => {
      const searchable = normalize([profile.display_name, profile.agency_name, profile.bio, profile.city, profile.province_name, profile.county_name].filter(Boolean).join(" "));
      return (!term || searchable.includes(term)) && (type === "all" || profile.account_type === type)
        && (!provinceId || String(profile.province_id || "") === provinceId)
        && (!countyId || String(profile.county_id || "") === countyId)
        && (!cityId || String(profile.city_id || "") === cityId);
    });
  }, [profiles, query, type, provinceId, countyId, cityId]);

  function changeProvince(value: string) { setProvinceId(value); setCountyId(""); setCityId(""); }
  function changeCounty(value: string) { setCountyId(value); setCityId(""); }
  function clearFilters() { setQuery(""); setType("all"); setProvinceId(""); setCountyId(""); setCityId(""); }

  return <main className="container" style={{ padding: "28px 0 100px", maxWidth: 1120 }}>
    <header style={{ display: "flex", justifyContent: "space-between", alignItems: "center", gap: 12, flexWrap: "wrap" }}>
      <Link href="/" className="brand"><span className="brand-mark">و</span><span>واحد‌یاب<small>شبکه متخصصان املاک</small></span></Link>
      <Link href="/account" className="btn btn-soft">پنل کاربری</Link>
    </header>
    <section className="agents-hero">
      <span className="agents-eyebrow"><BadgeCheck size={15}/> متخصصان هویت‌سنجی‌شده</span>
      <h1>مشاور املاک مورداعتمادت را پیدا کن.</h1>
      <p>میان مشاوران و آژانس‌های تأییدشده در سراسر ایران جست‌وجو کن و سوابق حرفه‌ای و آگهی‌های منتشرشده آن‌ها را ببین.</p>
      <div className="agents-hero-stats"><strong>{profiles.length.toLocaleString("fa-IR")} <small>پروفایل تأییدشده</small></strong><strong>{provinces.length.toLocaleString("fa-IR")} <small>استان کشور</small></strong><strong>{cities.length.toLocaleString("fa-IR")} <small>شهر قابل انتخاب</small></strong></div>
    </section>
    <section className="search-panel agents-filter-panel">
      <div className="agents-filter-heading"><div><SlidersHorizontal size={17}/><b>جست‌وجو و فیلتر مشاوران</b></div><button type="button" className="agents-clear" onClick={clearFilters}><X size={14}/> پاک‌کردن فیلترها</button></div>
      <div className="agents-filter-grid">
        <label className="field agents-search-field"><span>نام مشاور یا آژانس</span><div className="agents-input-icon"><Search size={16}/><input value={query} onChange={e => setQuery(e.target.value)} placeholder="مثلاً نام مشاور یا دفتر املاک"/></div></label>
        <label className="field"><span>نوع فعالیت</span><PremiumSelect value={type} placeholder="نوع فعالیت" options={[{value:"all",label:"همه متخصصان"},{value:"agent",label:"مشاور املاک"},{value:"agency",label:"آژانس املاک"}]} onChange={setType}/></label>
        <label className="field"><span>استان</span><PremiumSelect value={provinceId} placeholder="تمام استان‌ها" options={[{value:"",label:"تمام استان‌ها"},...provinces.map(x=>({value:x.id,label:x.name}))]} onChange={changeProvince}/></label>
        <label className="field"><span>شهرستان</span><PremiumSelect value={countyId} placeholder="تمام شهرستان‌ها" disabled={!provinceId} options={[{value:"",label:"تمام شهرستان‌ها"},...availableCounties.map(x=>({value:x.id,label:x.name}))]} onChange={changeCounty}/></label>
        <label className="field"><span>شهر</span><PremiumSelect value={cityId} placeholder="تمام شهرها" disabled={!provinceId} options={[{value:"",label:"تمام شهرها"},...availableCities.map(x=>({value:x.id,label:x.name}))]} onChange={setCityId}/></label>
      </div>
      <div className="agents-results-line"><span>{loading ? "در حال دریافت فهرست..." : filtered.length.toLocaleString("fa-IR") + " نتیجه"}</span><span>نمایش پروفایل‌های عمومی و تأییدشده</span></div>
    </section>
    {error ? <div className="empty-listings">{error}</div> : loading ? <div className="empty-listings">در حال بارگذاری متخصصان املاک...</div> : filtered.length ? <section className="agents-directory-grid">
      {filtered.map(profile => {
        const name = profile.account_type === "agency" ? (profile.agency_name || profile.display_name || "آژانس املاک") : (profile.display_name || "مشاور املاک");
        const avatar = profile.avatar_path ? process.env.NEXT_PUBLIC_SUPABASE_URL + "/storage/v1/object/public/user-avatars/" + profile.avatar_path : null;
        return <article className="agent-directory-card" key={profile.user_id}>
          <div className="agent-directory-top"><div className="agent-directory-avatar">{avatar ? <img src={avatar} alt={name}/> : profile.account_type === "agency" ? <Building2 size={26}/> : <UserRound size={26}/>}</div><span className="agent-verified"><BadgeCheck size={14}/> تأییدشده</span></div>
          <div className="agent-directory-type">{profile.account_type === "agency" ? "آژانس املاک" : "مشاور املاک"}</div>
          <h2>{name}</h2>
          {profile.account_type === "agent" && profile.agency_name && <p className="agent-directory-agency">عضو {profile.agency_name}</p>}
          <p className="agent-directory-bio">{profile.bio || "اطلاعات معرفی این متخصص هنوز تکمیل نشده است."}</p>
          <div className="agent-directory-location"><MapPin size={14}/>{[profile.city, profile.county_name, profile.province_name].filter(Boolean).join("، ") || "محدوده فعالیت ثبت نشده"}</div>
          <Link className="btn btn-primary agent-directory-link" href={"/agents/" + profile.user_id}>مشاهده پروفایل <span>←</span></Link>
        </article>;
      })}
    </section> : <div className="empty-listings">نتیجه‌ای با این مشخصات پیدا نشد. فیلترها را تغییر بده یا محدوده دیگری را انتخاب کن.</div>}
    <footer style={{ marginTop: 35, textAlign: "center", fontSize: 11, color: "#879188" }}><Link href="/">صفحه اصلی</Link> · <Link href="/listings">همه آگهی‌ها</Link> · <a href="https://alishams.ir">استودیو دیجیتال علی شمس</a></footer>
  </main>;
}
