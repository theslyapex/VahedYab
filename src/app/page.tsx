"use client";

import { useEffect, useMemo, useState } from "react";
import { ArrowLeft, ArrowUpLeft, BedDouble, Building2, CheckCircle2, ChevronLeft, Heart, House, LandPlot, MapPin, Menu, Search, ShieldCheck, SlidersHorizontal, Store, Trees, Warehouse, BriefcaseBusiness, Repeat2, Plus, UserRound, Home, Bell, Ruler, CalendarDays } from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import { formatPrice } from "@/lib/format";
import iranLocations from "@/data/iran-locations.json";
import RealEstateScene from "@/components/real-estate-scene";

type Listing = {
  id: string; title: string; property_type: string; transaction_type: string;
  city: string; neighborhood: string | null; area_sqm: number | null;
  bedrooms: number | null; price_total: number | null; deposit_amount: number | null;
  rent_amount: number | null; building_year: number | null; created_at: string;
  vahedyab_listing_media?: { storage_path: string; is_cover: boolean }[];
};

const categories = [
  { label: "آپارتمان", icon: Building2, type: "apartment" },
  { label: "خانه و ویلا", icon: House, type: "villa" },
  { label: "زمین", icon: LandPlot, type: "land" },
  { label: "مغازه", icon: Store, type: "shop" },
  { label: "اداری", icon: BriefcaseBusiness, type: "office" },
  { label: "صنعتی", icon: Warehouse, type: "industrial" },
  { label: "باغ و باغچه", icon: Trees, type: "other" },
  { label: "تهاتر", icon: Repeat2, type: "exchange" }
];
const transactionTabs = [
  { label: "همه", value: "" }, { label: "خرید و فروش", value: "sale" },
  { label: "رهن و اجاره", value: "rent" }, { label: "رهن کامل", value: "mortgage" },
  { label: "تهاتر", value: "exchange" }
];
type LocationRow={id:number;name:string;province_id?:number;county_id?:number};
const provinces=iranLocations.provinces as LocationRow[];
const counties=iranLocations.counties as LocationRow[];
const cities=iranLocations.cities as LocationRow[];
const parseMillions = (value:string) => Number(value.replace(/[۰-۹]/g,d=>String("۰۱۲۳۴۵۶۷۸۹".indexOf(d))).replace(/[٠-٩]/g,d=>String("٠١٢٣٤٥٦٧٨٩".indexOf(d))).replace(/[^0-9]/g,""));
const fallbackImages = [
  "https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?w=900&q=85",
  "https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?w=900&q=85",
  "https://images.unsplash.com/photo-1600566753086-00f18fb6b3ea?w=900&q=85"
];

function transactionLabel(value: string) {
  return ({ sale: "فروش", rent: "رهن و اجاره", mortgage: "رهن کامل", mortgage_rent: "رهن و اجاره", exchange: "تهاتر" } as Record<string,string>)[value] || "ملک";
}

export default function HomePage() {
  const [activeTab, setActiveTab] = useState("");
  const [provinceId, setProvinceId] = useState("");
  const [countyId, setCountyId] = useState("");
  const [cityId, setCityId] = useState("");
  const [city, setCity] = useState("");
  const [propertyType, setPropertyType] = useState("");
  const [minPrice, setMinPrice] = useState("");
  const [maxPrice, setMaxPrice] = useState("");
  const [listings, setListings] = useState<Listing[]>([]);
  const [loading, setLoading] = useState(true);
  const [favorites, setFavorites] = useState<string[]>([]);
  const [userName, setUserName] = useState<string | null>(null);

  useEffect(() => {
    const client = createClient();
    if (!client) return;
    let alive = true;
    async function loadCurrentUser() {
      const { data: { user } } = await client.auth.getUser();
      if (!alive) return;
      if (!user) { setUserName(null); return; }
      const { data: profile } = await client
        .from("vahedyab_profiles")
        .select("display_name")
        .eq("user_id", user.id)
        .maybeSingle();
      if (!alive) return;
      const name = profile?.display_name || user.user_metadata?.display_name || user.email?.split("@")[0] || "کاربر عزیز";
      setUserName(String(name).trim() || "کاربر عزیز");
    }
    void loadCurrentUser();
    const { data: { subscription } } = client.auth.onAuthStateChange(() => {
      void loadCurrentUser();
    });
    return () => { alive = false; subscription.unsubscribe(); };
  }, []);

  useEffect(() => {
    const client = createClient();
    if (!client) { setLoading(false); return; }
    let alive = true;
    async function load() {
      if (!client) return;
      const { data } = await client.from("vahedyab_listings")
        .select("id,title,property_type,transaction_type,city,neighborhood,area_sqm,bedrooms,price_total,deposit_amount,rent_amount,building_year,created_at,vahedyab_listing_media(storage_path,is_cover)")
        .eq("status", "published").order("published_at", { ascending: false }).limit(9);
      if (alive) setListings((data || []) as Listing[]);
      if (alive) setLoading(false);
    }
    load();
    return () => { alive = false; };
  }, []);

  useEffect(() => {
    const client = createClient();
    if (!client) return;
    let alive = true;
    async function loadFavorites() {
      if (!client) return;
      const { data: { user } } = await client.auth.getUser();
      if (!user) return;
      const { data } = await client.from("vahedyab_favorites").select("listing_id").eq("user_id", user.id);
      if (alive) setFavorites((data || []).map(row => row.listing_id));
    }
    void loadFavorites();
    return () => { alive = false; };
  }, []);

  async function toggleFavorite(listingId: string) {
    const client = createClient();
    if (!client) return;
    const { data: { user } } = await client.auth.getUser();
    if (!user) { window.location.href = "/auth"; return; }
    const exists = favorites.includes(listingId);
    if (exists) {
      const { error } = await client.from("vahedyab_favorites").delete().eq("user_id", user.id).eq("listing_id", listingId);
      if (!error) setFavorites(prev => prev.filter(id => id !== listingId));
    } else {
      const { error } = await client.from("vahedyab_favorites").insert({ user_id: user.id, listing_id: listingId });
      if (!error) setFavorites(prev => [...prev, listingId]);
    }
  }

  function goSearch() {
    const params = new URLSearchParams();
    if (activeTab) params.set("transaction", activeTab);
    if (propertyType) params.set("property", propertyType);
    if (provinceId) params.set("province_id", provinceId);
    if (countyId) params.set("county_id", countyId);
    if (cityId) params.set("city_id", cityId);
    if (city) params.set("city", city);
    if (minPrice) params.set("min", minPrice);
    if (maxPrice) params.set("max", maxPrice);
    window.location.href = "/listings" + (params.size ? "?" + params.toString() : "");
  }

  const filtered = useMemo(() => listings.filter((item) => {
    const matchesTab = !activeTab || item.transaction_type === activeTab || (activeTab === "rent" && item.transaction_type === "mortgage_rent");
    const matchesCity = !city || item.city.includes(city) || Boolean(item.neighborhood?.includes(city));
    const matchesType = !propertyType || item.property_type === propertyType;
    const price = item.price_total || item.deposit_amount || 0;
    const matchesMin = !minPrice || price >= parseMillions(minPrice) * 1000000;
    const matchesMax = !maxPrice || price <= parseMillions(maxPrice) * 1000000;
    return matchesTab && matchesCity && matchesType && matchesMin && matchesMax;
  }), [listings, activeTab, city, propertyType, minPrice, maxPrice]);

  return (
    <main>
      <div className="topline" />
      <header className="site-header">
        <div className="container header-inner">
          <a className="brand" href="#" aria-label="واحد‌یاب، صفحه اصلی">
            <span className="brand-mark">و</span><span>واحد‌یاب<small>بازار هوشمند املاک</small></span>
          </a>
          <nav className="nav-links"><a href="#properties">آگهی‌های ملک</a><a href="#categories">دسته‌بندی‌ها</a><a href="#exchange">تهاتر املاک</a><a href="/agents">مشاوران املاک</a><a href="#about">درباره واحد‌یاب</a></nav>
          <div className="header-actions"><a className="btn btn-soft" href="/account"><Heart size={15}/> علاقه‌مندی‌ها</a>{userName ? <a className="btn btn-primary" href="/account" aria-label={`سلام، ${userName}، خوش برگشتی`}>سلام، {userName}، خوش برگشتی</a> : <a className="btn btn-primary" href="/auth">ورود / ثبت‌نام</a>}</div>
        </div>
      </header>

      <section className="hero">
        <div className="container hero-grid">
          <div>
            <span className="eyebrow"><span className="pulse"/> مسیر ساده‌تر برای پیدا کردن ملک</span>
            <h1>ملکِ بعدی‌ات را<br/><span>هوشمندانه پیدا کن.</span></h1>
            <p className="hero-copy">از یک آپارتمان دنج تا زمین و ویلای رویایی. فایل‌های خرید، فروش، رهن، اجاره و تهاتر را یک‌جا ببین و با خیال روشن‌تر تصمیم بگیر.</p>
            <a className="btn btn-primary" href="#properties">جست‌وجوی املاک <ArrowLeft size={16}/></a>
            <div className="hero-stats"><div className="stat"><strong>همه‌جا</strong><span>جست‌وجوی املاک در ایران</span></div><div className="stat"><strong>یک‌جا</strong><span>خرید، اجاره و تهاتر</span></div><div className="stat"><strong>شفاف</strong><span>اطلاعات منظم و کاربردی</span></div></div>
          </div>
          <div className="hero-art"><RealEstateScene /></div>
        </div>
      </section>

      <div className="container search-wrap">
        <div className="search-panel">
          <div className="search-tabs">{transactionTabs.map(tab=><button key={tab.value} className={`search-tab ${activeTab===tab.value?"active":""}`} onClick={()=>setActiveTab(tab.value)}>{tab.label}</button>)}</div>
          <div className="search-fields">
            <div className="field"><label>استان</label><select value={provinceId} onChange={e=>{setProvinceId(e.target.value);setCountyId("");setCityId("");}}><option value="">همه استان‌ها</option>{provinces.map(p=><option key={p.id} value={p.id}>{p.name}</option>)}</select></div>
            <div className="field"><label>شهرستان</label><select value={countyId} disabled={!provinceId} onChange={e=>{setCountyId(e.target.value);setCityId("");}}><option value="">همه شهرستان‌ها</option>{counties.filter(c=>c.province_id===Number(provinceId)).map(c=><option key={c.id} value={c.id}>{c.name}</option>)}</select></div>
            <div className="field"><label>شهر</label><select value={cityId} disabled={!countyId} onChange={e=>setCityId(e.target.value)}><option value="">همه شهرها</option>{cities.filter(c=>c.county_id===Number(countyId)).map(c=><option key={c.id} value={c.id}>{c.name}</option>)}</select></div>
            <div className="field"><label>محله (اختیاری)</label><input value={city} onChange={e=>setCity(e.target.value)} placeholder="مثلاً معالی‌آباد"/></div>
            <div className="field"><label>نوع ملک</label><select value={propertyType} onChange={e=>setPropertyType(e.target.value)}><option value="">همه املاک</option>{categories.slice(0,7).map(c=><option key={c.type} value={c.type}>{c.label}</option>)}</select></div>
            <div className="field"><label>حداقل قیمت (میلیون تومان)</label><input inputMode="numeric" value={minPrice} onChange={e=>setMinPrice(e.target.value)} placeholder="از"/></div>
            <div className="field"><label>حداکثر قیمت (میلیون تومان)</label><input inputMode="numeric" value={maxPrice} onChange={e=>setMaxPrice(e.target.value)} placeholder="تا"/></div>
            <button className="btn btn-primary search-submit" onClick={goSearch}><Search size={16}/> جست‌وجو</button>
          </div>
        </div>
      </div>

      <section className="section" id="categories">
        <div className="container"><div className="section-head"><div><h2>از کجا شروع کنیم؟</h2><p>نوع ملک موردنظرت را انتخاب کن.</p></div><a className="text-link" href="#properties">مشاهده همه <ChevronLeft size={14} style={{verticalAlign:"middle"}}/></a></div>
          <div className="category-grid">{categories.map(({label,icon:Icon,type})=><button className="category" key={label} onClick={()=>{setPropertyType(type==="exchange"?"":type);if(type==="exchange")setActiveTab("exchange");document.getElementById("properties")?.scrollIntoView({behavior:"smooth"});}}><span className="category-icon"><Icon size={21}/></span><b>{label}</b></button>)}</div>
        </div>
      </section>

      <section className="section" id="properties" style={{paddingTop:5}}>
        <div className="container"><div className="section-head"><div><h2>تازه‌های بازار ملک</h2><p>آگهی‌هایی که به‌تازگی در واحد‌یاب منتشر شده‌اند.</p></div><a className="text-link" href="/listings">همه آگهی‌ها <ChevronLeft size={14} style={{verticalAlign:"middle"}}/></a></div>
          <div className="listing-grid">
            {loading ? <div className="empty-listings">در حال دریافت تازه‌ترین آگهی‌ها...</div> : filtered.length ? filtered.map((item,index)=>{
              const media=item.vahedyab_listing_media?.find(m=>m.is_cover)||item.vahedyab_listing_media?.[0];
              const imageUrl=media ? `${process.env.NEXT_PUBLIC_SUPABASE_URL}/storage/v1/object/public/vahedyab-property-media/${media.storage_path}` : fallbackImages[index%fallbackImages.length];
              const price=item.transaction_type==="rent"||item.transaction_type==="mortgage_rent" ? item.rent_amount : item.transaction_type==="mortgage" ? item.deposit_amount : item.price_total;
              return <article className="listing-card" key={item.id}><div className="listing-image"><img src={imageUrl} alt={item.title}/><span className="tag">{transactionLabel(item.transaction_type)}</span><button className="favorite" aria-label="افزودن به علاقه‌مندی‌ها" onClick={()=>void toggleFavorite(item.id)}><Heart size={17} fill={favorites.includes(item.id)?"#648d36":"none"} color={favorites.includes(item.id)?"#648d36":"currentColor"}/></button></div><div className="listing-body"><h3 className="listing-title"><a href={"/listings/"+item.id}>{item.title}</a></h3><div className="location"><MapPin size={13}/>{[item.city,item.neighborhood].filter(Boolean).join("، ")}</div><div className="specs">{item.area_sqm&&<span className="spec"><Ruler size={11} style={{verticalAlign:"middle"}}/> {item.area_sqm} متر</span>}{item.bedrooms!==null&&<span className="spec"><BedDouble size={11} style={{verticalAlign:"middle"}}/> {item.bedrooms} خواب</span>}{item.building_year&&<span className="spec"><CalendarDays size={11} style={{verticalAlign:"middle"}}/> ساخت {item.building_year}</span>}</div><div className="price">{price?formatPrice(Number(price)):"توافقی"} <small>{item.transaction_type==="rent"?"اجاره ماهانه":""}</small></div></div></article>
            }) : <div className="empty-listings">{listings.length ? "با این فیلترها آگهی‌ای پیدا نشد." : "هنوز آگهی تأییدشده‌ای منتشر نشده است. اولین آگهی را ثبت کن."}</div>}
          </div>
        </div>
      </section>

      <section className="container" id="exchange"><div className="promo"><div><h3>ملکت را با گزینه‌ای تازه عوض کن.</h3><p>در بخش تهاتر، پیشنهادهای معاوضه ملک را ببین یا شرایط خودت را ثبت کن.</p></div><a className="btn" href="/listings?transaction=exchange">کشف فرصت‌های تهاتر <ArrowLeft size={15}/></a></div></section>

      <footer className="footer" id="about"><div className="container footer-grid"><div><a className="brand" href="#"><span className="brand-mark">و</span><span>واحد‌یاب<small style={{color:"#b9c8ba"}}>بازار هوشمند املاک</small></span></a><p>واحد‌یاب بستری برای جست‌وجو و معرفی فرصت‌های ملکی است؛ از خرید و فروش تا رهن، اجاره و تهاتر.</p></div><div className="footer-links"><a href="#properties">آگهی‌ها</a><a href="#categories">دسته‌بندی‌ها</a><a href="/auth">حساب کاربری</a><a href="https://alishams.ir">استودیو دیجیتال علی شمس</a></div></div></footer>
      <nav className="mobile-nav"><a href="#"><Home className="nav-icon" size={20}/><span>خانه</span></a><a href="#properties"><Search className="nav-icon" size={20}/><span>جست‌وجو</span></a><a className="primary" href="/submit"><Plus className="nav-icon" size={24}/><span>ثبت آگهی</span></a><a href="/account"><UserRound className="nav-icon" size={20}/><span>حساب من</span></a></nav>
    </main>
  );
}