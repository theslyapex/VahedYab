import Link from "next/link";
import BrandLogo from "@/components/BrandLogo";
import { notFound } from "next/navigation";
import {
  ArrowLeft, ArrowRight, ArrowUpLeft, MapPin, BedDouble, Ruler, CalendarDays,
  ShieldCheck, Sparkles, Building2, Trees, Zap, CheckCircle2,
  House, Building, Landmark, Layers3, FileCheck2, Compass,
  Clock3, Info, MapPinned, BadgeCheck, Share2
} from "lucide-react";
import { createServerSupabase } from "@/lib/supabase/server";
import InquiryForm from "@/components/InquiryForm";
import FavoriteButton from "@/components/FavoriteButton";
import ListingAnalyticsTracker from "@/components/ListingAnalyticsTracker";
import ReportDialog from "@/components/ReportDialog";

const FEATURE_SECTIONS = [
  { title: "امکانات داخل ملک", icon: House, items: ["آسانسور","پارکینگ","انباری","بالکن","تراس","پکیج","شوفاژ","کولر گازی","گرمایش از کف","کابینت MDF","کمد دیواری","نورگیر","بازسازی‌شده","مبله","پنجره دوجداره","آشپزخانه اُپن"] },
  { title: "امکانات ساختمان", icon: Building2, items: ["لابی","لابی‌من","نگهبانی ۲۴ ساعته","دوربین مداربسته","درب ضدسرقت","آیفون تصویری","ژنراتور برق","سیستم اعلام حریق","آسانسور باربر","سالن اجتماعات","سرایداری"] },
  { title: "امکانات رفاهی و تفریحی", icon: Trees, items: ["استخر","سونا","جکوزی","سالن ورزشی","روف‌گاردن","فضای سبز","زمین بازی کودکان","باربیکیو","زمین ورزشی"] },
  { title: "تأسیسات و انرژی", icon: Zap, items: ["آب مستقل","برق مستقل","گاز شهری","موتورخانه","پنل خورشیدی","مخزن ذخیره آب","سیستم تصفیه آب","اینترنت فیبر نوری"] },
  { title: "امنیت و دسترسی", icon: ShieldCheck, items: ["نگهبانی","دوربین امنیتی","ورودی کنترل‌شده","دسترسی آسان به حمل‌ونقل عمومی","دسترسی به مراکز خرید","دسترسی به مدرسه","دسترسی به درمانگاه"] },
  { title: "ویژگی‌های زمین", icon: Trees, items: ["سند شش‌دانگ","دیوارکشی‌شده","بر خیابان اصلی","چهاربر","آب چاه","حق‌آبه","باغچه","درختان مثمر","قابلیت ساخت","کاربری مسکونی","کاربری تجاری","کاربری کشاورزی"] }
];

const PROPERTY_LABELS: Record<string,string> = {
  apartment: "آپارتمان", house: "خانه", villa: "ویلا", land: "زمین",
  shop: "مغازه و واحد تجاری", office: "ملک اداری", industrial: "ملک صنعتی",
  warehouse: "انبار", other: "باغ و باغچه"
};
const TRANSACTION_LABELS: Record<string,string> = {
  sale: "فروش", rent: "اجاره", mortgage: "رهن کامل",
  mortgage_rent: "رهن و اجاره", exchange: "تهاتر"
};
const money = (value: number | null | undefined) =>
  value ? new Intl.NumberFormat("fa-IR").format(value) : "توافقی";
const icon8 = (name: string) => `https://img.icons8.com/fluent-systems-regular/512w/${name}.png`;

export async function generateMetadata({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const supabase = await createServerSupabase();
  if (!supabase) return { title: "جزئیات آگهی ملکی | واحد‌یاب" };
  const { data: item } = await supabase.from("vahedyab_listings")
    .select("id,title,description,property_type,transaction_type,province,city,neighborhood,vahedyab_listing_media(storage_path,is_cover)")
    .eq("id", id).eq("status", "published").maybeSingle();
  if (!item) return { title: "آگهی پیدا نشد | واحد‌یاب", robots: { index: false, follow: true } };
  const location = [item.neighborhood, item.city, item.province].filter(Boolean).join("، ");
  const property = PROPERTY_LABELS[item.property_type] || "ملک";
  const transaction = TRANSACTION_LABELS[item.transaction_type] || "معامله ملکی";
  const title = `${item.title} | ${property} برای ${transaction} در ${location || "ایران"}`;
  const description = String(item.description || `مشاهده مشخصات، تصاویر، موقعیت و شرایط ${property} برای ${transaction} در ${location} در واحد‌یاب.`).replace(/\\s+/g, " ").slice(0, 300);
  const cover = (item.vahedyab_listing_media || []).find((media: any) => media.is_cover) || item.vahedyab_listing_media?.[0];
  const image = cover ? `${process.env.NEXT_PUBLIC_SUPABASE_URL}/storage/v1/object/public/vahedyab-property-media/${cover.storage_path}` : undefined;
  return {
    title,
    description,
    alternates: { canonical: `https://vahedyab.alishams.ir/listings/${id}` },
    openGraph: { title, description, url: `https://vahedyab.alishams.ir/listings/${id}`, type: "article", locale: "fa_IR", images: image ? [image] : undefined },
    robots: { index: true, follow: true, googleBot: { index: true, follow: true, "max-image-preview": "large" } }
  };
}

export default async function ListingDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const supabase = await createServerSupabase();
  if (!supabase) return <main className="container" style={{padding:40}}>اتصال سامانه هنوز پیکربندی نشده است.</main>;

  const { data: item } = await supabase.from("vahedyab_listings").select(
    "id,owner_id,title,description,property_type,province,city,neighborhood,district,latitude,longitude,area_sqm,bedrooms,floor_number,total_floors,building_year,document_type,transaction_type,transaction_types,price_total,deposit_amount,rent_amount,contact_name,exchange_description,exchange_cash_difference,features,created_at,vahedyab_listing_media(storage_path,media_type,is_cover,sort_order)"
  ).eq("id", id).eq("status", "published").maybeSingle();
  if (!item) notFound();

  const { data: agent } = await supabase.from("vahedyab_profiles")
    .select("user_id,display_name,account_type,agency_name,verification_status,public_profile_enabled")
    .eq("user_id", item.owner_id).eq("public_profile_enabled", true).maybeSingle();

  const media = [...(item.vahedyab_listing_media || [])].sort(
    (a: any, b: any) => Number(b.is_cover) - Number(a.is_cover) || a.sort_order - b.sort_order
  );
  const url = (path: string) => `${process.env.NEXT_PUBLIC_SUPABASE_URL}/storage/v1/object/public/vahedyab-property-media/${path}`;
  const transactionTypes = Array.isArray(item.transaction_types) && item.transaction_types.length ? item.transaction_types : [item.transaction_type];
  const isRent = transactionTypes.some((type: string) => type === "rent" || type === "mortgage_rent");
  const isMortgage = transactionTypes.includes("mortgage");
  const selectedFeatures = Array.isArray(item.features) ? item.features.filter((feature: any) => typeof feature === "string") : [];
  const visibleFeatureSections = FEATURE_SECTIONS.map(section => ({
    ...section, items: section.items.filter(feature => selectedFeatures.includes(feature))
  })).filter(section => section.items.length > 0);
  const propertyLabel = PROPERTY_LABELS[item.property_type] || "ملک";
  const transactionLabel = transactionTypes.map((type: string) => TRANSACTION_LABELS[type] || "معامله ملکی").join("، ");
  const titleLocation = [item.province, item.city, item.neighborhood].filter(Boolean).join("، ");
  const amount = isMortgage ? item.deposit_amount : item.price_total;
  const formattedDate = item.created_at ? new Intl.DateTimeFormat("fa-IR", { year: "numeric", month: "long", day: "numeric" }).format(new Date(item.created_at)) : null;
  const sellerName = agent?.account_type === "agency" ? (agent.agency_name || agent.display_name) : (agent?.display_name || item.contact_name || "آگهی‌دهنده");
  const hasValidMapCoordinates = Number.isFinite(Number(item.latitude)) && Number.isFinite(Number(item.longitude)) && Number(item.latitude) >= 24 && Number(item.latitude) <= 40 && Number(item.longitude) >= 44 && Number(item.longitude) <= 64 && !(Number(item.latitude) === 0 && Number(item.longitude) === 0);
  const mapUrl = hasValidMapCoordinates
    ? `https://www.openstreetmap.org/?mlat=${item.latitude}&mlon=${item.longitude}#map=16/${item.latitude}/${item.longitude}` : null;

  return (
    <main className="vy-listing-detail" dir="rtl">
      <script type="application/ld+json" dangerouslySetInnerHTML={{__html: JSON.stringify({
        "@context": "https://schema.org",
        "@graph": [
          { "@type": "BreadcrumbList", "itemListElement": [
            { "@type": "ListItem", "position": 1, "name": "صفحه اصلی", "item": "https://vahedyab.alishams.ir/" },
            { "@type": "ListItem", "position": 2, "name": "آگهی‌های ملکی", "item": "https://vahedyab.alishams.ir/listings" },
            { "@type": "ListItem", "position": 3, "name": item.title, "item": `https://vahedyab.alishams.ir/listings/${item.id}` }
          ]},
          { "@type": "WebPage", "name": item.title, "url": `https://vahedyab.alishams.ir/listings/${item.id}`, "inLanguage": "fa-IR", "description": item.description || undefined,
            "about": { "@type": "Residence", "name": item.title, "address": { "@type": "PostalAddress", "addressLocality": item.city || undefined, "addressRegion": item.province || undefined, "addressCountry": "IR" } }
          }
        ]
      })}} />
      <ListingAnalyticsTracker listingId={item.id} eventType="view"/>
      <div className="vy-detail-topline" />
      <div className="vy-detail-container">
        <header className="vy-detail-header">
          <BrandLogo className="brand" />
          <nav className="vy-detail-nav" aria-label="ناوبری صفحه">
            <Link href="/listings"><ArrowRight size={15}/> جست‌وجوی املاک</Link>
            <Link href="/agents"><Building2 size={15}/> متخصصان املاک</Link>
            <Link href="/account"><House size={15}/> حساب کاربری</Link>
          </nav>
        </header>

        <div className="vy-detail-breadcrumb">
          <Link href="/">خانه</Link><span>/</span><Link href="/listings">آگهی‌های املاک</Link><span>/</span><span>{item.city || "جزئیات ملک"}</span>
        </div>

        <section className="vy-detail-heading">
          <div className="vy-detail-title-copy">
            <div className="vy-detail-eyebrows">
              <span className="vy-detail-pill vy-detail-pill-green"><span className="vy-detail-dot"/> آگهی ملکی</span>
              <span className="vy-detail-pill">{propertyLabel}</span>
              <span className="vy-detail-pill">{transactionLabel}</span>
            </div>
            <h1>{item.title}</h1>
            <p className="vy-detail-location"><MapPin size={17}/>{titleLocation || "موقعیت ملک ثبت نشده است"}</p>
            <div className="vy-detail-favorite-row"><FavoriteButton listingId={item.id}/><span>این آگهی را به فهرست علاقه‌مندی‌هایت اضافه کن.</span><button className="vy-detail-share-button" type="button" onClick={async()=>{const url=`${window.location.origin}/listings/${item.id}`;const shareData={title:item.title,text:`مشاهده این آگهی در واحد‌یاب: ${item.title}`,url};try{if(navigator.share)await navigator.share(shareData);else{await navigator.clipboard.writeText(url);window.alert("لینک آگهی کپی شد.");}}catch(error){if(error instanceof Error&&error.name!=="AbortError"){try{await navigator.clipboard.writeText(url);window.alert("لینک آگهی کپی شد.");}catch{window.alert("کپی لینک انجام نشد.");}}}}}><Share2 size={16}/> اشتراک‌گذاری</button></div>
          </div>
          <div className="vy-detail-heading-price">
            <small>شرایط معامله</small>
            {transactionTypes.includes("sale") && <span>قیمت فروش: <b>{money(item.price_total)} تومان</b></span>}
            {isMortgage && !isRent && <span>مبلغ رهن کامل: <b>{money(item.deposit_amount)} تومان</b></span>}
            {isRent && <><span>مبلغ رهن: <b>{money(item.deposit_amount)} تومان</b></span><span>اجاره ماهانه: <b>{money(item.rent_amount)} تومان</b></span></>}
            {transactionTypes.includes("exchange") && <span>امکان تهاتر، مذاکره و بررسی شرایط معاوضه</span>}
          </div>
        </section>

        <section className={`vy-detail-gallery ${media.length === 1 ? "vy-gallery-single" : ""} ${media.length === 0 ? "vy-gallery-empty" : ""}`} aria-label="تصاویر ملک">
          {media.length ? media.slice(0, 5).map((m: any, index: number) => (
            <a className={`vy-gallery-tile vy-gallery-tile-${index + 1}`} key={m.storage_path} href={url(m.storage_path)} target="_blank" rel="noreferrer" aria-label={`مشاهده تصویر ${index + 1} ملک`}>
              {m.media_type === "video"
                ? <video src={url(m.storage_path)} muted playsInline preload="metadata"/>
                : <img src={url(m.storage_path)} alt={`${item.title}، تصویر ${index + 1}`} loading={index > 1 ? "lazy" : "eager"}/>}
              {index === 0 && <span className="vy-gallery-cover-label"><Sparkles size={13}/> تصویر شاخص</span>}
              {index === 4 && media.length > 5 && <span className="vy-gallery-more">+{(media.length - 5).toLocaleString("fa-IR")} تصویر دیگر</span>}
            </a>
          )) : (
            <div className="vy-gallery-placeholder">
              <img src={icon8("real-estate")} alt="" />
              <b>تصویری برای این ملک ثبت نشده است</b>
              <span>اطلاعات و مشخصات ملک را در ادامه بررسی کنید.</span>
            </div>
          )}
          {media.length > 1 && <span className="vy-gallery-count">{media.length.toLocaleString("fa-IR")} تصویر و ویدئو</span>}
        </section>

        <div className="vy-detail-main-grid">
          <div className="vy-detail-content">
            <section className="vy-detail-panel vy-detail-overview">
              <div className="vy-detail-section-head">
                <div><span className="vy-detail-kicker">نمای کلی ملک</span><h2>مشخصات کلیدی</h2></div>
                <span className="vy-detail-section-icon"><img src={icon8("apartment")} alt=""/></span>
              </div>
              <div className="vy-detail-facts">
                {item.area_sqm !== null && <div className="vy-detail-fact"><span className="vy-fact-icon"><Ruler size={19}/></span><div><b>{Number(item.area_sqm).toLocaleString("fa-IR")} متر</b><small>زیربنا / مساحت</small></div></div>}
                {item.bedrooms !== null && <div className="vy-detail-fact"><span className="vy-fact-icon"><BedDouble size={19}/></span><div><b>{Number(item.bedrooms).toLocaleString("fa-IR")} خواب</b><small>تعداد اتاق</small></div></div>}
                {item.floor_number !== null && <div className="vy-detail-fact"><span className="vy-fact-icon"><Layers3 size={19}/></span><div><b>طبقه {Number(item.floor_number).toLocaleString("fa-IR")}</b><small>موقعیت واحد</small></div></div>}
                {item.total_floors !== null && <div className="vy-detail-fact"><span className="vy-fact-icon"><Building size={19}/></span><div><b>{Number(item.total_floors).toLocaleString("fa-IR")} طبقه</b><small>تعداد طبقات ساختمان</small></div></div>}
                {item.building_year && <div className="vy-detail-fact"><span className="vy-fact-icon"><CalendarDays size={19}/></span><div><b>{Number(item.building_year).toLocaleString("fa-IR")}</b><small>سال ساخت</small></div></div>}
                {item.document_type && <div className="vy-detail-fact"><span className="vy-fact-icon"><FileCheck2 size={19}/></span><div><b>{item.document_type}</b><small>نوع سند</small></div></div>}
              </div>
              <div className="vy-detail-meta-strip">
                <span><House size={15}/>{propertyLabel}</span>
                <span><Landmark size={15}/>{transactionLabel}</span>
                {formattedDate && <span><Clock3 size={15}/> ثبت در {formattedDate}</span>}
              </div>
            </section>

            {visibleFeatureSections.length > 0 && (
              <section className="vy-detail-panel vy-detail-features">
                <div className="vy-detail-section-head">
                  <div><span className="vy-detail-kicker">جزئیات امکانات</span><h2>امکانات و ویژگی‌های ملک</h2><p>{selectedFeatures.length.toLocaleString("fa-IR")} ویژگی برای این ملک ثبت شده است.</p></div>
                  <span className="vy-detail-section-icon"><img src={icon8("structural")} alt=""/></span>
                </div>
                <div className="vy-feature-groups">
                  {visibleFeatureSections.map(section => {
                    const Icon = section.icon;
                    return <div className="vy-feature-group" key={section.title}>
                      <h3><span><Icon size={17}/></span>{section.title}<small>{section.items.length.toLocaleString("fa-IR")}</small></h3>
                      <div className="vy-feature-list">{section.items.map(feature => <span className="vy-feature-chip" key={feature}><CheckCircle2 size={14}/>{feature}</span>)}</div>
                    </div>;
                  })}
                </div>
              </section>
            )}

            <section className="vy-detail-panel vy-detail-description">
              <div className="vy-detail-section-head">
                <div><span className="vy-detail-kicker">درباره این فرصت ملکی</span><h2>توضیحات آگهی</h2></div>
                <span className="vy-detail-section-icon"><Info size={20}/></span>
              </div>
              <p className="vy-detail-description-text">{item.description || "توضیح تکمیلی برای این ملک ثبت نشده است."}</p>
              {transactionTypes.includes("exchange") && item.exchange_description && (
                <div className="vy-detail-exchange"><b>شرایط پیشنهادی تهاتر</b><p>{item.exchange_description}</p>{item.exchange_cash_difference !== null && <span>مابه‌التفاوت نقدی: {money(item.exchange_cash_difference)} تومان</span>}</div>
              )}
            </section>

            {hasValidMapCoordinates && (
              <section className="vy-detail-panel vy-detail-map-section">
                <div className="vy-detail-section-head">
                  <div><span className="vy-detail-kicker">محدوده جغرافیایی</span><h2>موقعیت ملک روی نقشه</h2><p>برای حفظ حریم خصوصی، نشانگر ممکن است موقعیت تقریبی ملک را نمایش دهد.</p></div>
                  <span className="vy-detail-section-icon"><MapPinned size={20}/></span>
                </div>
                <div className="vy-detail-map">
                  <iframe title="موقعیت ملک روی نقشه" width="100%" height="320" loading="lazy" referrerPolicy="no-referrer-when-downgrade" src={`https://www.openstreetmap.org/export/embed.html?bbox=${item.longitude-0.008}%2C${item.latitude-0.006}%2C${item.longitude+0.008}%2C${item.latitude+0.006}&layer=mapnik&marker=${item.latitude}%2C${item.longitude}`}/>
                </div>
                {mapUrl && <a className="vy-detail-map-link" href={mapUrl} target="_blank" rel="noreferrer">مشاهده نقشه در اندازه بزرگ‌تر <ArrowUpLeft size={15}/></a>}
              </section>
            )}
            {!hasValidMapCoordinates && (
              <section className="vy-detail-panel vy-detail-map-section">
                <div className="vy-detail-section-head">
                  <div><span className="vy-detail-kicker">محدوده جغرافیایی</span><h2>موقعیت ملک روی نقشه</h2><p>مختصات معتبر برای این آگهی ثبت نشده است؛ برای جلوگیری از نمایش مکان اشتباه، نقشه نمایش داده نمی‌شود.</p></div>
                  <span className="vy-detail-section-icon"><MapPinned size={20}/></span>
                </div>
              </section>
            )}

            <div className="vy-detail-trust-note"><ShieldCheck size={19}/><p><b>معامله‌ای آگاهانه و امن‌تر</b><span>پیش از هرگونه پرداخت یا امضای قرارداد، هویت طرف معامله و مدارک مالکیت ملک را مستقلاً بررسی کنید.</span></p></div>
          </div>

          <aside className="vy-detail-sidebar">
            <div className="vy-detail-contact-card">
              <div className="vy-contact-card-top"><span>شرایط معامله</span><span className="vy-contact-secure"><ShieldCheck size={13}/> ارتباط امن</span></div>
              <div className="vy-contact-price">
                {transactionTypes.includes("sale") && <div><small>قیمت فروش</small><strong>{money(item.price_total)} <em>تومان</em></strong></div>}
                {isMortgage && !isRent && <div><small>مبلغ رهن کامل</small><strong>{money(item.deposit_amount)} <em>تومان</em></strong></div>}
                {isRent && <><div><small>مبلغ رهن</small><strong>{money(item.deposit_amount)} <em>تومان</em></strong></div><div><small>اجاره ماهانه</small><strong>{money(item.rent_amount)} <em>تومان</em></strong></div></>}
                {!transactionTypes.includes("sale") && !isMortgage && !isRent && transactionTypes.includes("exchange") && <div><small>ارزش / شرایط تهاتر</small><strong>توافقی</strong></div>}
              </div>
              {transactionTypes.includes("exchange") && <p className="vy-contact-note">جزئیات تهاتر و شرایط توافق را از طریق درخواست ارتباط پیگیری کنید.</p>}
              <div className="vy-contact-divider"/>
              <div className="vy-contact-agent">
                <span className="vy-contact-avatar">{agent?.account_type === "agency" ? <img src={icon8("building")} alt=""/> : <img src={icon8("real-estate-agent")} alt=""/>}</span>
                <div><b>{sellerName}</b><small>{agent?.account_type === "agency" ? "آژانس املاک" : agent ? "مشاور املاک" : "آگهی‌دهنده"}</small></div>
                {agent?.verification_status === "verified" && <span className="vy-agent-verified" title="تأیید حرفه‌ای"><BadgeCheck size={17}/></span>}
              </div>
              {agent?.verification_status === "verified" && <div className="vy-contact-verified-line"><BadgeCheck size={14}/> اطلاعات حرفه‌ای این مشاور تأیید شده است.</div>}
              {agent && <Link className="vy-contact-profile-link" href={`/agents/${agent.user_id}`}>مشاهده پروفایل حرفه‌ای <ArrowLeft size={15}/></Link>}
              <p className="vy-contact-privacy">شماره تماس مستقیم نمایش داده نمی‌شود؛ درخواست ارتباط از مسیر امن واحد‌یاب برای آگهی‌دهنده ارسال خواهد شد.</p>
              <InquiryForm listingId={item.id} ownerId={item.owner_id} returnTo={`/listings/${item.id}`}/>
              <ReportDialog targetType="listing" targetId={item.id} targetTitle={item.title} compact/>
              <div className="vy-contact-foot"><ShieldCheck size={14}/> اطلاعات تماس شما بدون اجازه منتشر نمی‌شود.</div>
            </div>
            <div className="vy-detail-side-help"><span><img src={icon8("house--v2")} alt=""/></span><div><b>هنوز در حال بررسی هستی؟</b><p>مشخصات ملک، امکانات و موقعیت را با دقت مقایسه کن.</p><Link href="/listings">مشاهده سایر آگهی‌ها <ArrowLeft size={13}/></Link></div></div>
          </aside>
        </div>
      </div>

    </main>
  );
}
