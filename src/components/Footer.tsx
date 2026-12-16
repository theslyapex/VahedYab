import Link from "next/link";
import {
  ArrowLeft, ArrowUpLeft, Building2, Compass, FileText, House, MapPin, CircleHelp,
  PlusCircle, Search, Sparkles, UsersRound
} from "lucide-react";

const quickLinks = [
  { href: "/", label: "صفحه اصلی", icon: House },
  { href: "/listings", label: "جست‌وجوی آگهی‌ها", icon: Search },
  { href: "/agents", label: "مشاوران املاک", icon: UsersRound },
  { href: "/submit", label: "ثبت آگهی ملک", icon: PlusCircle },
];

const propertyLinks = [
  { href: "/listings?property=apartment", label: "آپارتمان" },
  { href: "/listings?property=villa", label: "خانه و ویلا" },
  { href: "/listings?property=land", label: "زمین و باغ" },
  { href: "/listings?property=shop", label: "مغازه و تجاری" },
  { href: "/listings?transaction=exchange", label: "تهاتر املاک" },
];

const accountLinks = [
  { href: "/auth", label: "ورود و ثبت‌نام" },
  { href: "/account", label: "حساب کاربری" },
  { href: "https://alishams.ir", label: "استودیو دیجیتال علی شمس", external: true },
];

export default function Footer() {
  const year = new Intl.DateTimeFormat("fa-IR-u-ca-persian", { year: "numeric" }).format(new Date());

  return (
    <footer className="site-footer" id="site-footer" dir="rtl">
      <div className="footer-ambient footer-ambient-one" aria-hidden="true" />
      <div className="footer-ambient footer-ambient-two" aria-hidden="true" />
      <div className="container footer-container">
        <section className="footer-cta">
          <div className="footer-cta-icon"><Building2 size={27} strokeWidth={1.8} /></div>
          <div className="footer-cta-copy">
            <span className="footer-kicker"><Sparkles size={13} /> مسیر بعدی از اینجا شروع می‌شود</span>
            <h2>برای پیدا کردن ملک مناسب، آماده‌ای؟</h2>
            <p>آگهی‌ها را بررسی کن یا ملک خودت را در واحد‌یاب معرفی کن.</p>
          </div>
          <div className="footer-cta-actions">
            <Link href="/listings" className="footer-primary-action">جست‌وجوی املاک <ArrowLeft size={16} /></Link>
            <Link href="/submit" className="footer-secondary-action">ثبت آگهی <PlusCircle size={16} /></Link>
          </div>
          <div className="footer-cta-orbit" aria-hidden="true" />
        </section>

        <div className="footer-main">
          <div className="footer-brand-column">
            <Link className="footer-brand" href="/" aria-label="واحد‌یاب، صفحه اصلی">
              <span className="footer-brand-mark">و</span>
              <span className="footer-brand-name">واحد‌یاب<small>بازار هوشمند املاک</small></span>
            </Link>
            <p className="footer-description">
              بستری برای جست‌وجو و معرفی فرصت‌های ملکی؛ از خرید و فروش تا رهن، اجاره و تهاتر. مسیر پیدا کردن ملک را ساده‌تر و شفاف‌تر دنبال کن.
            </p>
            <div className="footer-location-note"><MapPin size={15} /><span>همراه جست‌وجوی ملک در سراسر ایران</span></div>
          </div>

          <nav className="footer-link-column" aria-label="دسترسی سریع">
            <h3>دسترسی سریع</h3>
            {quickLinks.map(({ href, label, icon: Icon }) => (
              <Link href={href} key={href}><Icon size={15} /><span>{label}</span><ArrowUpLeft className="footer-link-arrow" size={13} /></Link>
            ))}
          </nav>

          <nav className="footer-link-column" aria-label="دسته‌بندی املاک">
            <h3>دسته‌بندی املاک</h3>
            {propertyLinks.map(({ href, label }) => (
              <Link href={href} key={href}><span className="footer-link-dot" /><span>{label}</span><ArrowUpLeft className="footer-link-arrow" size={13} /></Link>
            ))}
          </nav>

          <nav className="footer-link-column" aria-label="حساب و ارتباط">
            <h3>حساب و ارتباط</h3>
            {accountLinks.map(({ href, label, external }) => (
              <Link href={href} key={href} target={external ? "_blank" : undefined} rel={external ? "noreferrer" : undefined}>
                <span className="footer-link-dot" /><span>{label}</span><ArrowUpLeft className="footer-link-arrow" size={13} />
              </Link>
            ))}
            <Link href="/about"><Compass size={15} /><span>درباره واحد‌یاب</span><ArrowUpLeft className="footer-link-arrow" size={13} /></Link>
            <Link href="/terms"><FileText size={15} /><span>شرایط و قوانین</span><ArrowUpLeft className="footer-link-arrow" size={13} /></Link>
            <Link href="/faq"><CircleHelp size={15} /><span>سؤالات متداول</span><ArrowUpLeft className="footer-link-arrow" size={13} /></Link>
            <a href="https://alishams.ir/contact-center.html" target="_blank" rel="noreferrer"><CircleHelp size={15} /><span>مرکز تماس و پشتیبانی</span><ArrowUpLeft className="footer-link-arrow" size={13} /></a>
          </nav>
        </div>

        <div className="footer-bottom">
          <p>© {year} واحد‌یاب. تمامی حقوق محفوظ است.</p>
          <span className="footer-bottom-tag"><span /> ساخته‌شده برای تجربه بهتر جست‌وجوی ملک</span>
          <Link href="/" className="footer-back-top">بازگشت به صفحه اصلی <ArrowUpLeft size={14} /></Link>
        </div>
      </div>
    </footer>
  );
}
