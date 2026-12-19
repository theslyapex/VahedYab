"use client";
import BrandLogo from "@/components/BrandLogo";
import Link from "next/link";

import PremiumSelect from "@/components/PremiumSelect";

import { useEffect, useMemo, useState } from "react";
import { ArrowLeft, ArrowUpLeft, BedDouble, Building2, CheckCircle2, ChevronLeft, Heart, House, LandPlot, MapPin, Search, ShieldCheck, SlidersHorizontal, Store, Trees, Warehouse, BriefcaseBusiness, Repeat2, Plus, UserRound, Home, Bell, Ruler, CalendarDays, Share2 } from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import ListingAnalyticsTracker from "@/components/ListingAnalyticsTracker";
import { formatPrice } from "@/lib/format";
import iranLocations from "@/data/iran-locations.json";
import { PROPERTY_CATEGORIES, EXCHANGE_CATEGORY, propertyTypesForCategory } from "@/data/property-categories";

type Listing = {
  id: string; title: string; property_type: string; transaction_type: string; transaction_types: string[];
  city: string; neighborhood: string | null; area_sqm: number | null;
  bedrooms: number | null; price_total: number | null; deposit_amount: number | null;
  rent_amount: number | null; building_year: number | null; created_at: string;
  vahedyab_listing_media?: { storage_path: string; is_cover: boolean }[];
};

const categoryIcons: Record<string, typeof Building2> = {
  apartment: Building2, house_villa: House, land: LandPlot, shop: Store,
  office: BriefcaseBusiness, industrial: Warehouse, garden: Trees,
};
const categories = [
  ...PROPERTY_CATEGORIES.map(category => ({ ...category, icon: categoryIcons[category.value] || Building2 })),
  { value: "exchange", label: EXCHANGE_CATEGORY.label, icon: Repeat2, propertyTypes: [] as string[] },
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

function propertyLabel(value:string){return ({apartment:"آپارتمان",house:"خانه",villa:"ویلا",land:"زمین",shop:"مغازه",office:"اداری",industrial:"صنعتی",warehouse:"انبار",other:"باغ و باغچه"} as Record<string,string>)[value]||"ملک";}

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
      if (!client) return;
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
      const normalizedName = String(name).trim();
      setUserName(!normalizedName || normalizedName.length > 20 ? "کاربر عزیز" : normalizedName);
    }
    void loadCurrentUser();
    return () => { alive = false; };
  }, []);

  useEffect(() => {
    const client = createClient();
    if (!client) { setLoading(false); return; }
    let alive = true;
    async function load() {
      if (!client) return;
      const { data } = await client.from("vahedyab_listings")
        .select("id,title,property_type,transaction_type,transaction_types,city,neighborhood,area_sqm,bedrooms,price_total,deposit_amount,rent_amount,building_year,created_at,vahedyab_listing_media(storage_path,is_cover)")
        .eq("status", "published").order("published_at", { ascending: false }).limit(100);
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
    const listingTransactions = Array.isArray(item.transaction_types) && item.transaction_types.length ? item.transaction_types : [item.transaction_type];
     const matchesTab = !activeTab || listingTransactions.includes(activeTab) || (activeTab === "rent" && listingTransactions.includes("mortgage_rent"));
    const matchesCity = !city || item.city.includes(city) || Boolean(item.neighborhood?.includes(city));
    const allowedTypes = propertyTypesForCategory(propertyType);
    const matchesType = !propertyType || allowedTypes.includes(item.property_type);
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
          <BrandLogo className="brand" />
          
          <div className="header-actions"><a className="btn btn-soft" href="/account"><Heart size={15}/> علاقه‌مندی‌ها</a>{userName ? <a className="btn btn-primary" href="/account" aria-label={`سلام، ${userName}، خوش برگشتی`}>سلام، {userName}، خوش برگشتی</a> : <a className="btn btn-primary" href="/auth">ورود / ثبت‌نام</a>}</div>
        </div>
      </header>

      <section className="hero">
        <div className="container hero-grid">
          <div>
            <span className="eyebrow"><span className="pulse"/> مسیر ساده‌تر برای پیدا کردن ملک</span>
            <h1>واحد‌یاب،<br/><span>هوشمندانه ملک پیدا کن.</span></h1>
            <p className="hero-copy">از یک آپارتمان دنج تا زمین و ویلای رویایی. فایل‌های خرید، فروش، رهن، اجاره و تهاتر را یک‌جا ببین و با خیال روشن‌تر تصمیم بگیر.</p>
            <a className="btn btn-primary" href="#properties">جست‌وجوی املاک <ArrowLeft size={16}/></a>
            <div className="hero-stats"><div className="stat"><strong>همه‌جا</strong><span>جست‌وجوی املاک در ایران</span></div><div className="stat"><strong>یک‌جا</strong><span>خرید، اجاره و تهاتر</span></div><div className="stat"><strong>شفاف</strong><span>اطلاعات منظم و کاربردی</span></div></div>
          </div>
        </div>
      </section>

      <div className="container search-wrap">
        <div className="search-panel">
          <div className="search-tabs">{transactionTabs.map(tab=><button key={tab.value} className={`search-tab ${activeTab===tab.value?"active":""}`} onClick={()=>setActiveTab(tab.value)}>{tab.label}</button>)}</div>
          <div className="search-fields">
            <div className="field"><label>استان</label><PremiumSelect value={provinceId} placeholder="همه استان‌ها" options={[{value:"",label:"همه استان‌ها"},...provinces.map(p=>({value:p.id,label:p.name}))]} onChange={value=>{setProvinceId(value);setCountyId("");setCityId("");}}/></div>
            <div className="field"><label>شهرستان</label><PremiumSelect value={countyId} placeholder="همه شهرستان‌ها" disabled={!provinceId} options={[{value:"",label:"همه شهرستان‌ها"},...counties.filter(c=>c.province_id===Number(provinceId)).map(c=>({value:c.id,label:c.name}))]} onChange={value=>{setCountyId(value);setCityId("");}}/></div>
            <div className="field"><label>شهر</label><PremiumSelect value={cityId} placeholder="همه شهرها" disabled={!countyId} options={[{value:"",label:"همه شهرها"},...cities.filter(c=>c.county_id===Number(countyId)).map(c=>({value:c.id,label:c.name}))]} onChange={setCityId}/></div>
            <div className="field"><label>محله (اختیاری)</label><input value={city} onChange={e=>setCity(e.target.value)} placeholder="مثلاً معالی‌آباد"/></div>
            <div className="field"><label>نوع ملک</label><PremiumSelect value={propertyType} placeholder="همه املاک" options={[{value:"",label:"همه املاک"},...PROPERTY_CATEGORIES.map(c=>({value:c.value,label:c.label}))]} onChange={setPropertyType}/></div>
            <div className="field"><label>حداقل قیمت (میلیون تومان)</label><input inputMode="numeric" value={minPrice} onChange={e=>setMinPrice(e.target.value)} placeholder="از"/></div>
            <div className="field"><label>حداکثر قیمت (میلیون تومان)</label><input inputMode="numeric" value={maxPrice} onChange={e=>setMaxPrice(e.target.value)} placeholder="تا"/></div>
            <button className="btn btn-primary search-submit" onClick={goSearch}><Search className="search-submit-icon" size={16} aria-hidden="true"/> جست‌وجو</button>
          </div>
        </div>
      </div>

      <section className="section" id="categories">
        <div className="container"><div className="section-head"><div><h2>از کجا شروع کنیم؟</h2><p>نوع ملک موردنظرت را انتخاب کن.</p></div><a className="text-link" href="#properties">مشاهده همه <ChevronLeft size={14} style={{verticalAlign:"middle"}}/></a></div>
          <div className="category-grid">{categories.map(({label,icon:Icon,value})=><button className="category" key={label} onClick={()=>{if(value==="exchange"){setPropertyType("");setActiveTab("exchange");}else{setPropertyType(value);setActiveTab("");}document.getElementById("properties")?.scrollIntoView({behavior:"smooth"});}}><span className="category-icon"><Icon size={21}/></span><b>{label}</b></button>)}</div>
        </div>
      </section>

      <section className="section" id="properties" style={{paddingTop:5}}>
        <div className="container"><div className="section-head"><div><h2>تازه‌های بازار ملک</h2><p>آگهی‌هایی که به‌تازگی در واحد‌یاب منتشر شده‌اند.</p></div><Link className="text-link" href="/listings">همه آگهی‌ها <ChevronLeft size={14} style={{verticalAlign:"middle"}}/></Link></div>
          <div className="listing-grid">
            {loading ? <div className="empty-listings">در حال دریافت تازه‌ترین آگهی‌ها...</div> : filtered.length ? filtered.map((item,index)=>{
              const media=item.vahedyab_listing_media?.find(m=>m.is_cover)||item.vahedyab_listing_media?.[0];
              const imageUrl=media ? `${process.env.NEXT_PUBLIC_SUPABASE_URL}/storage/v1/object/public/vahedyab-property-media/${media.storage_path}` : fallbackImages[index%fallbackImages.length];
              const price=item.transaction_type==="rent"||item.transaction_type==="mortgage_rent" ? item.rent_amount : item.transaction_type==="mortgage" ? item.deposit_amount : item.price_total;
              return <article className="listing-card vy-property-card" key={item.id}><ListingAnalyticsTracker listingId={item.id} eventType="impression"/><div className="listing-image vy-property-image"><a href={"/listings/"+item.id} aria-label={"مشاهده آگهی "+item.title}><img src={imageUrl} alt={item.title}/></a><span className="tag">{(Array.isArray(item.transaction_types)&&item.transaction_types.length?item.transaction_types:[item.transaction_type]).map(transactionLabel).join(" · ")}</span><span className="vy-property-type">{propertyLabel(item.property_type)}</span><button className={favorites.includes(item.id)?"favorite is-saved":"favorite"} aria-label={favorites.includes(item.id)?"حذف از علاقه‌مندی‌ها":"افزودن به علاقه‌مندی‌ها"} aria-pressed={favorites.includes(item.id)} onClick={()=>void toggleFavorite(item.id)}><Heart className="vy-home-favorite-icon" size={17} strokeWidth={2} fill={favorites.includes(item.id)?"currentColor":"none"}/></button><button className="vy-share-card-button" type="button" aria-label="اشتراک‌گذاری آگهی" title="اشتراک‌گذاری آگهی" onClick={async()=>{const url=`${window.location.origin}/listings/${item.id}`;const shareData={title:item.title,text:`مشاهده این آگهی در واحد‌یاب: ${item.title}`,url};try{if(navigator.share)await navigator.share(shareData);else{await navigator.clipboard.writeText(url);window.alert("لینک آگهی کپی شد.");}}catch(error){if(error instanceof Error&&error.name!=="AbortError"){try{await navigator.clipboard.writeText(url);window.alert("لینک آگهی کپی شد.");}catch{window.alert("کپی لینک انجام نشد.");}}}}}><Share2 size={17}/></button>{item.vahedyab_listing_media&&item.vahedyab_listing_media.length>1&&<span className="vy-property-media-count">{item.vahedyab_listing_media.length.toLocaleString("fa-IR")} تصویر</span>}</div><div className="listing-body vy-property-body"><div className="vy-property-title-row"><h3 className="listing-title"><a href={"/listings/"+item.id}>{item.title}</a></h3><span className="vy-property-location"><MapPin size={13}/>{[item.city,item.neighborhood].filter(Boolean).join("، ")||"موقعیت ثبت نشده"}</span></div><div className="specs vy-property-specs">{item.area_sqm!==null&&<span className="spec"><Ruler size={12}/> {Number(item.area_sqm).toLocaleString("fa-IR")} متر</span>}{item.bedrooms!==null&&<span className="spec"><BedDouble size={12}/> {Number(item.bedrooms).toLocaleString("fa-IR")} خواب</span>}{item.building_year&&<span className="spec"><CalendarDays size={12}/> ساخت {Number(item.building_year).toLocaleString("fa-IR")}</span>}</div><div className="vy-property-price-row"><div><small>{item.transaction_type==="rent"||item.transaction_type==="mortgage_rent"?"اجاره ماهانه":item.transaction_type==="mortgage"?"مبلغ رهن":"قیمت پیشنهادی"}</small><div className="price">{price?formatPrice(Number(price)):"توافقی"} <small>تومان</small></div></div><a className="vy-property-open" href={"/listings/"+item.id}>جزئیات ملک <ArrowLeft size={14}/></a></div></div></article>
            }) : <div className="empty-listings">{listings.length ? "با این فیلترها آگهی‌ای پیدا نشد." : "هنوز آگهی تأییدشده‌ای منتشر نشده است. اولین آگهی را ثبت کن."}</div>}
          </div>
        </div>
      </section>

      <section className="container" id="exchange"><div className="promo"><div><h3>ملکت را با گزینه‌ای تازه عوض کن.</h3><p>در بخش تهاتر، پیشنهادهای معاوضه ملک را ببین یا شرایط خودت را ثبت کن.</p></div><Link className="btn" href="/listings?transaction=exchange">کشف فرصت‌های تهاتر <ArrowLeft size={15}/></Link></div></section>

    </main>
  );
}