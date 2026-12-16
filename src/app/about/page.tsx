import type { Metadata } from "next";
import Link from "next/link";
import {
  ArrowLeft, ArrowUpLeft, Building2, Compass, Eye,
  Handshake, HeartHandshake, House, MapPin, Search, ShieldCheck,
  Sparkles, Target, UsersRound
} from "lucide-react";

export const metadata: Metadata = {
  title: "درباره واحد‌یاب | بازار هوشمند املاک",
  description: "با نگاه، هدف و امکانات واحد‌یاب آشنا شوید؛ بستری برای جست‌وجو، معرفی و بررسی فرصت‌های ملکی در ایران.",
  openGraph: {
    title: "درباره واحد‌یاب",
    description: "مسیر روشن‌تری برای پیدا کردن و معرفی ملک.",
    locale: "fa_IR",
    type: "website"
  }
};

const principles = [
  { icon: Eye, title: "شفافیت در اطلاعات", text: "جزئیات مهم ملک را منظم و قابل‌فهم کنار هم قرار می‌دهیم تا مقایسه و بررسی آسان‌تر باشد." },
  { icon: Compass, title: "جست‌وجوی هدفمند", text: "فیلترهای کاربردی کمک می‌کنند گزینه‌ها را بر اساس موقعیت، نوع ملک و شرایط معامله محدود کنی." },
  { icon: Handshake, title: "ارتباط مؤثر", text: "واحد‌یاب مسیر آشنایی متقاضیان، مالکان و فعالان حوزه املاک را ساده‌تر می‌کند." },
  { icon: ShieldCheck, title: "توجه به اعتماد", text: "فرآیند بررسی و مدیریت آگهی‌ها برای ایجاد تجربه‌ای منظم‌تر و قابل‌اتکاتر طراحی شده است." }
];

const capabilities = [
  { icon: Search, title: "جست‌وجوی دقیق ملک", text: "از انتخاب استان و شهر تا محله، نوع ملک، بودجه و ویژگی‌های موردنیاز." },
  { icon: Building2, title: "دسته‌بندی متنوع", text: "آپارتمان، خانه و ویلا، زمین، واحد تجاری، اداری و فرصت‌های دیگر." },
  { icon: UsersRound, title: "معرفی مشاوران", text: "امکان مشاهده پروفایل مشاوران و آژانس‌های فعال و بررسی اطلاعات حرفه‌ای آن‌ها." },
  { icon: HeartHandshake, title: "خرید، اجاره و تهاتر", text: "مسیرهای گوناگون معامله در یک فضای یکپارچه و قابل جست‌وجو." }
];

const steps = [
  { number: "۰۱", title: "نیازت را مشخص کن", text: "نوع ملک، موقعیت و شرایط معامله را انتخاب کن." },
  { number: "۰۲", title: "گزینه‌ها را بررسی کن", text: "جزئیات آگهی‌ها را ببین و موارد مناسب را مقایسه کن." },
  { number: "۰۳", title: "ارتباط بگیر", text: "برای پیگیری گزینه موردنظر با آگهی‌دهنده یا مشاور ارتباط برقرار کن." },
  { number: "۰۴", title: "آگاهانه تصمیم بگیر", text: "با بررسی کافی و هماهنگی‌های لازم، مسیر معامله را پیش ببر." }
];

function ArchitectureArtwork() {
  return (
    <div className="about-artwork" aria-hidden="true">
      <div className="about-art-grid" />
      <div className="about-art-glow about-art-glow-one" />
      <div className="about-art-glow about-art-glow-two" />
      <div className="about-art-orbit about-art-orbit-one" />
      <div className="about-art-orbit about-art-orbit-two" />
      <div className="about-art-sun" />
      <div className="about-art-skyline">
        <div className="about-tower about-tower-small"><i/><i/><i/><i/><i/><i/></div>
        <div className="about-tower about-tower-tall"><i/><i/><i/><i/><i/><i/><i/><i/><i/></div>
        <div className="about-tower about-tower-mid"><i/><i/><i/><i/><i/><i/></div>
        <div className="about-villa"><span/><span/><span/></div>
        <div className="about-art-ground" />
      </div>
      <div className="about-art-pin about-art-pin-one"><MapPin size={17}/></div>
      <div className="about-art-pin about-art-pin-two"><House size={16}/></div>
      <div className="about-art-caption"><span className="about-caption-dot"/> فرصت‌های بیشتر، انتخاب روشن‌تر</div>
    </div>
  );
}

export default function AboutPage() {
  return (
    <main className="about-page" dir="rtl">
      <header className="about-header"><div className="container about-header-inner"><Link href="/" className="about-brand"><span className="about-brand-mark">و</span><span>واحد‌یاب<small>بازار هوشمند املاک</small></span></Link><nav aria-label="ناوبری درباره واحد‌یاب"><Link href="/">خانه</Link><Link href="/listings">آگهی‌های ملک</Link><Link href="/agents">مشاوران</Link><span className="about-nav-active">درباره ما</span></nav><Link href="/listings" className="about-header-action">جست‌وجوی ملک <ArrowLeft size={15}/></Link></div></header>
      <section className="about-hero">
        <div className="container about-hero-grid">
          <div className="about-hero-copy">
            <div className="about-eyebrow"><Sparkles size={14}/> درباره واحد‌یاب</div>
            <h1>پیدا کردن ملک،<br/><span>با نگاه روشن‌تر.</span></h1>
            <p>واحد‌یاب بستری برای جست‌وجو و معرفی فرصت‌های ملکی در ایران است؛ جایی برای دیدن گزینه‌ها، بررسی جزئیات و نزدیک‌تر شدن به تصمیمی آگاهانه.</p>
            <div className="about-hero-actions">
              <Link href="/listings" className="about-button about-button-primary">جست‌وجوی املاک <ArrowLeft size={17}/></Link>
              <Link href="/submit" className="about-button about-button-ghost">ثبت آگهی <ArrowUpLeft size={16}/></Link>
            </div>
            <div className="about-hero-signals">
              <span><Search size={15}/> جست‌وجوی هدفمند</span>
              <span><ShieldCheck size={15}/> تجربه منظم‌تر</span>
              <span><MapPin size={15}/> سراسر ایران</span>
            </div>
          </div>
          <ArchitectureArtwork />
        </div>
        <div className="about-hero-bottom-line"/>
      </section>

      <section className="about-intro-section">
        <div className="container about-intro-grid">
          <div className="about-section-index"><span>01</span><i/></div>
          <div className="about-intro-heading">
            <span className="about-kicker">داستان واحد‌یاب</span>
            <h2>بازار املاک،<br/>ساده‌تر و قابل‌فهم‌تر.</h2>
          </div>
          <div className="about-intro-copy">
            <p>پیدا کردن ملک مناسب معمولاً با جست‌وجو میان آگهی‌های پراکنده، مقایسه اطلاعات و پیگیری‌های متعدد همراه است. واحد‌یاب با تمرکز بر همین نیاز شکل گرفته است: جمع کردن مسیرهای اصلی جست‌وجو و معرفی ملک در یک تجربه یکپارچه.</p>
            <p>هدف ما این است که کاربران بتوانند راحت‌تر جست‌وجو کنند، اطلاعات را کنار هم ببینند و با شناخت بهتر، قدم بعدی را انتخاب کنند. واحد‌یاب یک نقطه شروع برای بررسی فرصت‌هاست، نه جایگزین بررسی میدانی و توافق مستقیم طرفین.</p>
          </div>
        </div>
      </section>

      <section className="about-principles-section">
        <div className="container">
          <div className="about-section-heading">
            <div><span className="about-kicker">نگاه و رویکرد ما</span><h2>چه چیزهایی برای ما مهم‌اند؟</h2></div>
            <p>تجربه‌ای که طراحی می‌کنیم، بر چند اصل ساده و کاربردی تکیه دارد.</p>
          </div>
          <div className="about-principles-grid">
            {principles.map(({icon:Icon,title,text},index)=>(
              <article className="about-principle-card" key={title}>
                <div className="about-card-top"><span className="about-card-icon"><Icon size={21}/></span><span className="about-card-number">{["۰۱","۰۲","۰۳","۰۴"][index]}</span></div>
                <h3>{title}</h3><p>{text}</p><span className="about-card-line"/>
              </article>
            ))}
          </div>
        </div>
      </section>

      <section className="about-capabilities-section">
        <div className="container">
          <div className="about-section-heading about-capabilities-heading">
            <div><span className="about-kicker">امکانات پلتفرم</span><h2>ابزارهایی برای مسیر ملک</h2></div>
            <p>از اولین جست‌وجو تا آشنایی با آگهی‌دهنده، بخش‌های اصلی بازار ملک در کنار هم قرار گرفته‌اند.</p>
          </div>
          <div className="about-capabilities-grid">
            {capabilities.map(({icon:Icon,title,text})=>(
              <article className="about-capability" key={title}>
                <span className="about-capability-icon"><Icon size={22}/></span>
                <div><h3>{title}</h3><p>{text}</p></div>
                <ArrowUpLeft className="about-capability-arrow" size={17}/>
              </article>
            ))}
          </div>
        </div>
      </section>

      <section className="about-journey-section">
        <div className="container about-journey-wrap">
          <div className="about-journey-heading">
            <span className="about-kicker">از جست‌وجو تا انتخاب</span>
            <h2>مسیرت را قدم‌به‌قدم پیش ببر.</h2>
            <p>برای شروع لازم نیست همه‌چیز پیچیده باشد. نیازت را مشخص کن و با بررسی دقیق‌تر جلو برو.</p>
          </div>
          <div className="about-steps">
            {steps.map((step,index)=>(
              <article className="about-step" key={step.number}>
                <span className="about-step-number">{step.number}</span>
                <div className="about-step-content"><h3>{step.title}</h3><p>{step.text}</p></div>
                {index!==steps.length-1&&<span className="about-step-connector"/>}
              </article>
            ))}
          </div>
        </div>
      </section>

      <section className="about-final-cta-section">
        <div className="container">
          <div className="about-final-cta">
            <div className="about-cta-orb about-cta-orb-one"/><div className="about-cta-orb about-cta-orb-two"/>
            <div className="about-final-icon"><Target size={25}/></div>
            <div className="about-final-copy"><span>قدم بعدی با توست</span><h2>برای کشف فرصت‌های ملکی آماده‌ای؟</h2><p>جست‌وجو را شروع کن یا ملک خودت را به کاربران واحد‌یاب معرفی کن.</p></div>
            <div className="about-final-actions">
              <Link href="/listings" className="about-button about-button-light">شروع جست‌وجو <ArrowLeft size={16}/></Link>
              <Link href="/" className="about-home-link">بازگشت به صفحه اصلی <ArrowUpLeft size={15}/></Link>
            </div>
          </div>
        </div>
      </section>
    </main>
  );
}
