import Link from "next/link";
import BrandLogo from "@/components/BrandLogo";
import { notFound } from "next/navigation";
import {
  ArrowLeft, ArrowUpLeft, MapPin, BedDouble, Ruler, CalendarDays,
  ShieldCheck, Sparkles, Building2, Trees, Zap, CheckCircle2,
  House, Building, Landmark, Layers3, FileCheck2, Compass,
  Maximize2, Clock3, Share2, Info, MapPinned, BadgeCheck
} from "lucide-react";
import { createServerSupabase } from "@/lib/supabase/server";
import InquiryForm from "@/components/InquiryForm";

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

export default async function ListingDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const supabase = await createServerSupabase();
  if (!supabase) return <main className="container" style={{padding:40}}>اتصال سامانه هنوز پیکربندی نشده است.</main>;

  const { data: item } = await supabase.from("vahedyab_listings").select(
    "id,owner_id,title,description,property_type,province,city,neighborhood,district,latitude,longitude,area_sqm,bedrooms,floor_number,total_floors,building_year,document_type,transaction_type,price_total,deposit_amount,rent_amount,contact_name,exchange_description,exchange_cash_difference,features,created_at,vahedyab_listing_media(storage_path,media_type,is_cover,sort_order)"
  ).eq("id", id).maybeSingle();
  if (!item) notFound();

  const { data: agent } = await supabase.from("vahedyab_profiles")
    .select("user_id,display_name,account_type,agency_name,verification_status,public_profile_enabled")
    .eq("user_id", item.owner_id).eq("public_profile_enabled", true).maybeSingle();

  const media = [...(item.vahedyab_listing_media || [])].sort(
    (a: any, b: any) => Number(b.is_cover) - Number(a.is_cover) || a.sort_order - b.sort_order
  );
  const url = (path: string) => `${process.env.NEXT_PUBLIC_SUPABASE_URL}/storage/v1/object/public/vahedyab-property-media/${path}`;
  const isRent = item.transaction_type === "rent" || item.transaction_type === "mortgage_rent";
  const isMortgage = item.transaction_type === "mortgage";
  const selectedFeatures = Array.isArray(item.features) ? item.features.filter((feature: any) => typeof feature === "string") : [];
  const visibleFeatureSections = FEATURE_SECTIONS.map(section => ({
    ...section, items: section.items.filter(feature => selectedFeatures.includes(feature))
  })).filter(section => section.items.length > 0);
  const propertyLabel = PROPERTY_LABELS[item.property_type] || "ملک";
  const transactionLabel = TRANSACTION_LABELS[item.transaction_type] || "معامله ملکی";
  const titleLocation = [item.province, item.city, item.neighborhood].filter(Boolean).join("، ");
  const amount = isMortgage ? item.deposit_amount : item.price_total;
  const formattedDate = item.created_at ? new Intl.DateTimeFormat("fa-IR", { year: "numeric", month: "long", day: "numeric" }).format(new Date(item.created_at)) : null;
  const sellerName = agent?.account_type === "agency" ? (agent.agency_name || agent.display_name) : (agent?.display_name || item.contact_name || "آگهی‌دهنده");
  const mapUrl = item.latitude !== null && item.longitude !== null
    ? `https://www.openstreetmap.org/?mlat=${item.latitude}&mlon=${item.longitude}#map=16/${item.latitude}/${item.longitude}` : null;

  return (
    <main className="vy-listing-detail" dir="rtl">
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
          </div>
          <div className="vy-detail-heading-price">
            <small>{isRent ? "شرایط پرداخت" : isMortgage ? "مبلغ رهن کامل" : "قیمت پیشنهادی"}</small>
            {isRent ? <strong>{money(item.deposit_amount)} <small>تومان رهن</small></strong> : <strong>{money(amount)} <small>تومان</small></strong>}
            {isRent && <span>اجاره ماهانه: <b>{money(item.rent_amount)} تومان</b></span>}
            {item.transaction_type === "exchange" && <span>مذاکره و بررسی شرایط تهاتر</span>}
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
              {item.transaction_type === "exchange" && item.exchange_description && (
                <div className="vy-detail-exchange"><b>شرایط پیشنهادی تهاتر</b><p>{item.exchange_description}</p>{item.exchange_cash_difference !== null && <span>مابه‌التفاوت نقدی: {money(item.exchange_cash_difference)} تومان</span>}</div>
              )}
            </section>

            {item.latitude !== null && item.longitude !== null && (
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

            <div className="vy-detail-trust-note"><ShieldCheck size={19}/><p><b>معامله‌ای آگاهانه و امن‌تر</b><span>پیش از هرگونه پرداخت یا امضای قرارداد، هویت طرف معامله و مدارک مالکیت ملک را مستقلاً بررسی کنید.</span></p></div>
          </div>

          <aside className="vy-detail-sidebar">
            <div className="vy-detail-contact-card">
              <div className="vy-contact-card-top"><span>شرایط معامله</span><span className="vy-contact-secure"><ShieldCheck size={13}/> ارتباط امن</span></div>
              <div className="vy-contact-price">
                {isRent ? <>
                  <div><small>مبلغ رهن</small><strong>{money(item.deposit_amount)} <em>تومان</em></strong></div>
                  <div><small>اجاره ماهانه</small><strong>{money(item.rent_amount)} <em>تومان</em></strong></div>
                </> : <div><small>{isMortgage ? "مبلغ رهن کامل" : item.transaction_type === "exchange" ? "ارزش / شرایط تهاتر" : "قیمت کل ملک"}</small><strong>{money(amount)} <em>تومان</em></strong></div>}
              </div>
              {item.transaction_type === "exchange" && <p className="vy-contact-note">جزئیات تهاتر و شرایط توافق را از طریق درخواست ارتباط پیگیری کنید.</p>}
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
              <div className="vy-contact-foot"><ShieldCheck size={14}/> اطلاعات تماس شما بدون اجازه منتشر نمی‌شود.</div>
            </div>
            <div className="vy-detail-side-help"><span><img src={icon8("house--v2")} alt=""/></span><div><b>هنوز در حال بررسی هستی؟</b><p>مشخصات ملک، امکانات و موقعیت را با دقت مقایسه کن.</p><Link href="/listings">مشاهده سایر آگهی‌ها <ArrowLeft size={13}/></Link></div></div>
          </aside>
        </div>
      </div>
      <style jsx global>{`
        .vy-listing-detail{--vy-ink:#17271d;--vy-muted:#78857b;--vy-line:#e7eee5;--vy-green:#234a34;--vy-lime:#b9e36b;min-height:100vh;background:radial-gradient(ellipse at 86% 0%,#e8f1df 0,transparent 28%),#f6f8f4;color:var(--vy-ink);padding-bottom:125px}
        .vy-detail-topline{height:5px;background:linear-gradient(90deg,#244b35,#b6df62,#d5e9a6)}
        .vy-detail-container{width:min(1200px,calc(100% - 40px));margin:auto}
        .vy-detail-header{height:82px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid #e6ede3}
        .vy-detail-header .brand{font-size:23px}
        .vy-detail-nav{display:flex;align-items:center;gap:22px}
        .vy-detail-nav a{display:inline-flex;align-items:center;gap:7px;color:#627064;font-size:12px;font-weight:700;transition:.2s}
        .vy-detail-nav a:hover{color:#315c39}
        .vy-detail-breadcrumb{display:flex;align-items:center;gap:10px;color:#98a298;font-size:10px;padding:20px 0 15px}
        .vy-detail-breadcrumb a:hover{color:#345d39}
        .vy-detail-heading{display:flex;align-items:flex-end;justify-content:space-between;gap:22px;margin:6px 0 22px}
        .vy-detail-title-copy{min-width:0}
        .vy-detail-eyebrows{display:flex;gap:7px;flex-wrap:wrap;margin-bottom:9px}
        .vy-detail-pill{display:inline-flex;align-items:center;gap:6px;border:1px solid #e3eae0;background:#fff;border-radius:99px;padding:5px 10px;color:#657367;font-size:10px;font-weight:700}
        .vy-detail-pill-green{background:#edf5e6;border-color:#dbe9ce;color:#456b37}
        .vy-detail-dot{width:6px;height:6px;border-radius:50%;background:#83b64a;box-shadow:0 0 0 3px #83b64a20}
        .vy-detail-heading h1{font-size:clamp(23px,3vw,34px);line-height:1.55;letter-spacing:-.7px;font-weight:950;margin:0 0 5px}
        .vy-detail-location{display:flex;align-items:center;gap:7px;color:#7a877d;font-size:12px;margin:0}
        .vy-detail-location svg{color:#73944d}
        .vy-detail-heading-price{flex:0 0 260px;padding:15px 18px;border:1px solid #e2eadc;border-radius:18px;background:linear-gradient(135deg,#fff,#f8fbf4);box-shadow:0 10px 28px #234a3409}
        .vy-detail-heading-price>small,.vy-contact-price small{display:block;color:#8a958b;font-size:10px;margin-bottom:5px}
        .vy-detail-heading-price>strong{display:block;color:#315d39;font-size:20px;font-weight:950}
        .vy-detail-heading-price>strong small{font-size:10px;color:#819080;font-weight:500}
        .vy-detail-heading-price>span{display:block;margin-top:6px;color:#7d897d;font-size:10px}
        .vy-detail-heading-price>span b{color:#315d39}
        .vy-detail-gallery{position:relative;display:grid;grid-template-columns:1.45fr 1fr 1fr;grid-template-rows:185px 185px;gap:9px;overflow:hidden;border-radius:25px;margin-bottom:22px}
        .vy-gallery-tile{position:relative;display:block;min-width:0;min-height:0;overflow:hidden;background:#e8eee5}
        .vy-gallery-tile-1{grid-row:1/3;grid-column:1}
        .vy-gallery-tile img,.vy-gallery-tile video{width:100%;height:100%;display:block;object-fit:cover;transition:transform .55s cubic-bezier(.2,.7,.2,1)}
        .vy-gallery-tile:hover img,.vy-gallery-tile:hover video{transform:scale(1.035)}
        .vy-gallery-tile-2{grid-column:2;grid-row:1}.vy-gallery-tile-3{grid-column:3;grid-row:1}.vy-gallery-tile-4{grid-column:2;grid-row:2}.vy-gallery-tile-5{grid-column:3;grid-row:2}
        .vy-gallery-cover-label{position:absolute;right:14px;top:14px;display:flex;align-items:center;gap:6px;border:1px solid #ffffff50;background:#10251c9c;color:#fff;border-radius:99px;padding:7px 10px;font-size:10px;backdrop-filter:blur(10px)}
        .vy-gallery-more{position:absolute;inset:0;display:grid;place-items:center;background:#10251ca8;color:white;font-size:15px;font-weight:800;backdrop-filter:blur(3px)}
        .vy-gallery-count{position:absolute;left:13px;bottom:13px;border:1px solid #ffffff5c;background:#14291fc9;color:white;border-radius:10px;padding:7px 10px;font-size:10px;backdrop-filter:blur(12px)}
        .vy-gallery-single{grid-template-columns:1fr;grid-template-rows:minmax(260px,470px)}
        .vy-gallery-single .vy-gallery-tile-1{grid-row:1;grid-column:1}
        .vy-gallery-empty{display:block;min-height:270px}
        .vy-gallery-placeholder{height:270px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:10px;background:radial-gradient(circle at 50% 35%,#e4edda,#eaf0e7 65%);color:#557052}
        .vy-gallery-placeholder img{width:74px;height:74px;opacity:.5}
        .vy-gallery-placeholder b{font-size:13px}.vy-gallery-placeholder span{font-size:10px;color:#879286}
        .vy-detail-main-grid{display:grid;grid-template-columns:minmax(0,1fr) 340px;align-items:start;gap:20px}
        .vy-detail-content{display:grid;gap:16px;min-width:0}
        .vy-detail-panel{background:#fff;border:1px solid var(--vy-line);border-radius:21px;padding:22px;box-shadow:0 9px 28px #1e3b2307}
        .vy-detail-section-head{display:flex;align-items:flex-start;justify-content:space-between;gap:15px;margin-bottom:19px}
        .vy-detail-section-head h2{font-size:18px;font-weight:900;margin:3px 0 0}
        .vy-detail-section-head p{font-size:10px;color:#89958a;margin:5px 0 0}
        .vy-detail-kicker{font-size:9px;font-weight:800;color:#85a35e;letter-spacing:.1px}
        .vy-detail-section-icon{width:42px;height:42px;flex:0 0 42px;border-radius:14px;display:grid;place-items:center;background:#f0f5e9;color:#547c3c}
        .vy-detail-section-icon img{width:27px;height:27px;object-fit:contain}
        .vy-detail-facts{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:10px}
        .vy-detail-fact{display:flex;align-items:center;gap:10px;min-width:0;padding:13px 11px;border:1px solid #edf1ea;border-radius:14px;background:linear-gradient(135deg,#fff,#fbfcf9)}
        .vy-fact-icon{width:36px;height:36px;flex:0 0 36px;border-radius:12px;background:#eff5e9;color:#557a3b;display:grid;place-items:center}
        .vy-detail-fact b{display:block;font-size:12px;font-weight:900;color:#314b36;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
        .vy-detail-fact small{display:block;font-size:9px;color:#8b968c;margin-top:3px}
        .vy-detail-meta-strip{display:flex;align-items:center;gap:15px;flex-wrap:wrap;border-top:1px solid #edf1ea;margin-top:17px;padding-top:14px}
        .vy-detail-meta-strip span{display:inline-flex;align-items:center;gap:6px;color:#78867a;font-size:10px}
        .vy-detail-meta-strip svg{color:#789a50}
        .vy-feature-groups{display:grid;grid-template-columns:1fr 1fr;gap:18px 22px}
        .vy-feature-group{min-width:0}
        .vy-feature-group h3{display:flex;align-items:center;gap:8px;font-size:11px;font-weight:900;margin:0 0 11px;color:#3b523e}
        .vy-feature-group h3>span{width:27px;height:27px;display:grid;place-items:center;border-radius:9px;background:#f0f5e9;color:#648a45}
        .vy-feature-group h3 small{margin-right:auto;min-width:20px;text-align:center;border-radius:99px;background:#f2f5ef;color:#849080;font-size:9px;padding:3px 5px}
        .vy-feature-list{display:flex;flex-wrap:wrap;gap:7px}
        .vy-feature-chip{display:inline-flex;align-items:center;gap:5px;border:1px solid #e9efe5;border-radius:9px;background:#fbfcfa;color:#667467;padding:6px 8px;font-size:10px}
        .vy-feature-chip svg{color:#79a34e}
        .vy-detail-description-text{white-space:pre-wrap;color:#69766b;font-size:12px;line-height:2.35;margin:0}
        .vy-detail-exchange{margin-top:15px;padding:14px;border:1px solid #e5eddc;border-radius:13px;background:#f7faf3}
        .vy-detail-exchange b{font-size:11px;color:#3b5a3b}.vy-detail-exchange p{font-size:11px;line-height:2;color:#69766b}.vy-detail-exchange span{font-size:10px;color:#4f713b;font-weight:800}
        .vy-detail-map{overflow:hidden;border:1px solid #e5ece2;border-radius:15px;background:#f0f3ed}
        .vy-detail-map iframe{display:block;border:0}
        .vy-detail-map-link{display:inline-flex;align-items:center;gap:6px;margin-top:12px;color:#547c3c;font-size:10px;font-weight:800}
        .vy-detail-trust-note{display:flex;align-items:flex-start;gap:11px;padding:15px 17px;border:1px solid #dfead6;border-radius:16px;background:linear-gradient(110deg,#f2f8eb,#fbfcf8);color:#5d7b45}
        .vy-detail-trust-note>svg{flex:0 0 auto;margin-top:2px}.vy-detail-trust-note p{margin:0}.vy-detail-trust-note b{display:block;font-size:11px}.vy-detail-trust-note span{display:block;font-size:10px;line-height:1.9;color:#7a8976;margin-top:3px}
        .vy-detail-sidebar{position:sticky;top:100px;display:grid;gap:13px}
        .vy-detail-contact-card{border:1px solid #dce8d7;border-radius:22px;background:#fff;padding:19px;box-shadow:0 18px 45px #254a3212;overflow:hidden;position:relative}
        .vy-detail-contact-card:before{content:"";position:absolute;inset:0 0 auto;height:4px;background:linear-gradient(90deg,#244b35,#b6df62)}
        .vy-contact-card-top{display:flex;justify-content:space-between;align-items:center;gap:8px;font-size:12px;font-weight:900}
        .vy-contact-secure{display:inline-flex;align-items:center;gap:4px;color:#648349;background:#f0f6e9;border-radius:99px;padding:5px 7px;font-size:9px;font-weight:700}
        .vy-contact-price{display:grid;gap:12px;margin:17px 0}
        .vy-contact-price strong{display:block;color:#315b38;font-size:20px;font-weight:950;letter-spacing:-.4px}
        .vy-contact-price em{font-size:9px;color:#819080;font-style:normal;font-weight:500}
        .vy-contact-divider{height:1px;background:#edf1ea;margin:15px 0}
        .vy-contact-agent{display:flex;align-items:center;gap:10px}
        .vy-contact-avatar{width:43px;height:43px;flex:0 0 43px;border-radius:14px;background:#eff5e8;display:grid;place-items:center}
        .vy-contact-avatar img{width:28px;height:28px;object-fit:contain}
        .vy-contact-agent>div{min-width:0;flex:1}
        .vy-contact-agent b{display:block;font-size:12px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
        .vy-contact-agent small{display:block;color:#849084;font-size:9px;margin-top:3px}
        .vy-agent-verified{color:#5b913e;display:grid;place-items:center}
        .vy-contact-verified-line{display:flex;align-items:center;gap:5px;color:#5b8544;font-size:9px;margin-top:9px}
        .vy-contact-profile-link{display:flex;align-items:center;justify-content:space-between;margin-top:11px;border:1px solid #e3ebdc;border-radius:10px;padding:9px 10px;color:#4e713b;font-size:10px;font-weight:800}
        .vy-contact-profile-link:hover{background:#f4f8ef}
        .vy-contact-privacy{font-size:9px;line-height:1.9;color:#8a958a;margin:13px 0 12px}
        .vy-detail-contact-card .inquiry-form,.vy-detail-contact-card form{width:100%}
        .vy-contact-foot{display:flex;align-items:center;gap:6px;border-top:1px solid #edf1ea;margin-top:13px;padding-top:11px;color:#829080;font-size:9px}
        .vy-contact-note{font-size:10px;line-height:1.8;color:#7d897c;margin:0}
        .vy-detail-side-help{display:flex;align-items:flex-start;gap:11px;padding:14px;border:1px solid #e5ece1;border-radius:17px;background:#fdfefc}
        .vy-detail-side-help>span{width:38px;height:38px;flex:0 0 38px;border-radius:12px;background:#eef4e7;display:grid;place-items:center}
        .vy-detail-side-help img{width:25px;height:25px;object-fit:contain}
        .vy-detail-side-help b{font-size:10px}.vy-detail-side-help p{font-size:9px;line-height:1.8;color:#829080;margin:4px 0 7px}
        .vy-detail-side-help a{display:inline-flex;align-items:center;gap:4px;color:#587c3e;font-size:9px;font-weight:800}
        @media(max-width:900px){.vy-detail-main-grid{grid-template-columns:minmax(0,1fr) 300px;gap:14px}.vy-detail-facts{grid-template-columns:repeat(2,minmax(0,1fr))}.vy-detail-gallery{grid-template-rows:160px 160px}}
        @media(max-width:760px){.vy-detail-main-grid{grid-template-columns:1fr}.vy-detail-sidebar{position:static;grid-row:1}.vy-detail-sidebar .vy-detail-side-help{display:none}.vy-detail-contact-card{padding:16px}.vy-detail-header{height:70px}.vy-detail-nav{gap:12px}.vy-detail-nav a{font-size:10px}.vy-detail-heading{align-items:stretch;flex-direction:column}.vy-detail-heading-price{flex-basis:auto;width:100%}.vy-detail-gallery{grid-template-rows:150px 120px}.vy-feature-groups{grid-template-columns:1fr 1fr}}
        @media(max-width:560px){.vy-detail-container{width:calc(100% - 26px)}.vy-detail-header{height:66px}.vy-detail-header .brand{font-size:19px}.vy-detail-nav{gap:9px}.vy-detail-nav a{font-size:0;gap:0}.vy-detail-nav a svg{width:18px;height:18px}.vy-detail-breadcrumb{padding:15px 0 12px;font-size:9px;gap:7px}.vy-detail-heading{gap:13px;margin-bottom:15px}.vy-detail-heading h1{font-size:22px;line-height:1.65}.vy-detail-location{font-size:10px}.vy-detail-heading-price{padding:12px 14px;border-radius:15px}.vy-detail-heading-price>strong{font-size:18px}.vy-detail-gallery{grid-template-columns:1.2fr 1fr;grid-template-rows:190px 105px 105px;gap:6px;border-radius:18px;margin-bottom:15px}.vy-gallery-tile-1{grid-column:1/-1;grid-row:1}.vy-gallery-tile-2{grid-column:1;grid-row:2}.vy-gallery-tile-3{grid-column:2;grid-row:2}.vy-gallery-tile-4{grid-column:1;grid-row:3}.vy-gallery-tile-5{grid-column:2;grid-row:3}.vy-gallery-single{grid-template-columns:1fr;grid-template-rows:240px}.vy-gallery-single .vy-gallery-tile-1{grid-column:1;grid-row:1}.vy-gallery-placeholder{height:230px}.vy-detail-panel{padding:16px;border-radius:17px}.vy-detail-section-head{margin-bottom:14px}.vy-detail-section-head h2{font-size:15px}.vy-detail-section-icon{width:36px;height:36px;flex-basis:36px}.vy-detail-facts{gap:7px}.vy-detail-fact{padding:10px 8px;gap:7px}.vy-fact-icon{width:31px;height:31px;flex-basis:31px;border-radius:10px}.vy-detail-fact b{font-size:10px}.vy-detail-fact small{font-size:8px}.vy-detail-meta-strip{gap:9px}.vy-detail-meta-strip span{font-size:8px}.vy-feature-groups{grid-template-columns:1fr;gap:15px}.vy-feature-chip{font-size:9px;padding:6px 7px}.vy-detail-description-text{font-size:11px}.vy-detail-map iframe{height:240px}.vy-detail-trust-note{padding:12px}.vy-detail-trust-note b{font-size:10px}.vy-detail-trust-note span{font-size:9px}.vy-detail-contact-card{border-radius:18px}.vy-contact-price strong{font-size:18px}}
        @media(prefers-reduced-motion:reduce){.vy-gallery-tile img,.vy-gallery-tile video{transition:none}}
      `}</style>
    </main>
  );
}
