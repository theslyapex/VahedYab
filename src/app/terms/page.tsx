import Link from "next/link";
import {
  ArrowLeft, ArrowUpLeft, BadgeCheck, Building2, ClipboardCheck, FileText,
  Handshake, LockKeyhole, MessageCircle, Scale, ShieldCheck, Sparkles,
  UserRoundCheck, WalletCards
} from "lucide-react";

const sections = [
  { id: "acceptance", title: "پذیرش و دامنه قوانین", icon: ClipboardCheck },
  { id: "account", title: "حساب کاربری و اطلاعات", icon: UserRoundCheck },
  { id: "listings", title: "ثبت و انتشار آگهی", icon: Building2 },
  { id: "accuracy", title: "صحت اطلاعات و مسئولیت کاربران", icon: BadgeCheck },
  { id: "communication", title: "ارتباط و مذاکره", icon: MessageCircle },
  { id: "payments", title: "هزینه‌ها و پرداخت‌ها", icon: WalletCards },
  { id: "privacy", title: "حریم خصوصی و امنیت", icon: LockKeyhole },
  { id: "conduct", title: "رفتارهای غیرمجاز", icon: Scale },
  { id: "service", title: "حدود خدمات واحد‌یاب", icon: Handshake },
  { id: "changes", title: "تغییر قوانین و ارتباط", icon: FileText },
];

export const metadata = {
  title: "شرایط و قوانین استفاده | واحد‌یاب",
  description: "شرایط استفاده، ضوابط ثبت آگهی، مسئولیت کاربران و سیاست‌های عمومی واحد‌یاب.",
};

export default function TermsPage() {
  return (
    <main className="terms-page" dir="rtl">
      <section className="terms-hero">
        <div className="terms-hero-orb terms-orb-one" aria-hidden="true" />
        <div className="terms-hero-orb terms-orb-two" aria-hidden="true" />
        <div className="container terms-hero-inner">
          <div className="terms-breadcrumb"><Link href="/">صفحه اصلی</Link><ArrowUpLeft size={13}/><span>شرایط و قوانین</span></div>
          <div className="terms-hero-copy">
            <span className="terms-eyebrow"><ShieldCheck size={15}/> شفافیت، اعتماد و مسئولیت‌پذیری</span>
            <h1>قوانین روشن،<br/><em>تجربه‌ای مطمئن‌تر</em></h1>
            <p>استفاده آگاهانه از واحد‌یاب با شناخت حقوق و مسئولیت‌های همه کاربران آغاز می‌شود. این صفحه چارچوب استفاده از خدمات، ثبت آگهی و تعامل در پلتفرم را توضیح می‌دهد.</p>
            <div className="terms-hero-points"><span><BadgeCheck size={15}/> ضوابط شفاف استفاده</span><span><LockKeyhole size={15}/> توجه به حریم خصوصی</span><span><Handshake size={15}/> تعامل مسئولانه</span></div>
          </div>
          <div className="terms-hero-art" aria-hidden="true">
            <div className="terms-art-glow"/>
            <div className="terms-art-sheet"><div className="terms-art-top"><span/><span/><span/></div><div className="terms-art-emblem"><ShieldCheck size={48}/></div><i className="terms-art-line wide"/><i className="terms-art-line"/><i className="terms-art-line medium"/><div className="terms-art-sign"><BadgeCheck size={19}/><span/></div></div>
            <div className="terms-art-float terms-float-check"><ShieldCheck size={18}/><span>اعتماد و شفافیت</span></div>
            <div className="terms-art-float terms-float-doc"><FileText size={17}/><span>قوانین استفاده</span></div>
          </div>
        </div>
      </section>

      <section className="container terms-content-wrap">
        <div className="terms-intro-strip"><div className="terms-intro-icon"><Sparkles size={20}/></div><div><strong>پیش از استفاده، این موارد را با دقت بخوانید</strong><p>با ساخت حساب یا استفاده از امکانات واحد‌یاب، می‌پذیرید که مطابق این شرایط و قوانین عمل کنید.</p></div></div>
        <div className="terms-layout">
          <aside className="terms-sidebar">
            <div className="terms-sidebar-card"><span className="terms-sidebar-label">راهنمای این صفحه</span><strong>دسترسی سریع به موضوعات</strong><nav>{sections.map(({id,title,icon:Icon})=><a href={`#${id}`} key={id}><Icon size={15}/><span>{title}</span><ArrowLeft size={13}/></a>)}</nav><div className="terms-sidebar-help"><ShieldCheck size={17}/><span>مطالعه قوانین به تصمیم‌گیری آگاهانه کمک می‌کند.</span></div></div>
          </aside>
          <article className="terms-article">
            <section className="terms-article-section" id="acceptance"><span className="terms-section-icon"><ClipboardCheck size={19}/></span><div><h2>پذیرش و دامنه قوانین</h2><p>این شرایط، چارچوب استفاده از وب‌سایت و خدمات واحد‌یاب را مشخص می‌کند. ایجاد حساب کاربری، ثبت آگهی، ارسال درخواست تماس یا استفاده از سایر امکانات به معنای مطالعه و پذیرش این شرایط است. اگر با هر بخش از قوانین موافق نیستید، از ایجاد حساب یا استفاده از قابلیت مربوط خودداری کنید.</p><p>این قوانین برای همه بازدیدکنندگان، کاربران عادی، آگهی‌دهندگان، مالکان، مشاوران و آژانس‌های املاک که از خدمات واحد‌یاب استفاده می‌کنند لازم‌الرعایه است.</p></div></section>
            <section className="terms-article-section" id="account"><span className="terms-section-icon"><UserRoundCheck size={19}/></span><div><h2>حساب کاربری و اطلاعات</h2><ul><li>اطلاعات هویتی و راه‌های ارتباطی را صحیح، معتبر و به‌روز وارد کنید.</li><li>هر کاربر مسئول حفظ محرمانگی رمز عبور و فعالیت‌هایی است که از طریق حساب او انجام می‌شود.</li><li>از ایجاد حساب با هویت جعلی، اطلاعات دیگران یا با هدف دور زدن محدودیت‌ها خودداری کنید.</li><li>در صورت مشاهده دسترسی غیرمجاز یا فعالیت مشکوک، در اسرع وقت از مسیرهای ارتباطی رسمی واحد‌یاب اطلاع دهید.</li><li>واحد‌یاب می‌تواند برای حفظ امنیت و صحت خدمات، اطلاعات حساب یا مدارک مرتبط را در حدود ضرورت بررسی کند.</li></ul></div></section>
            <section className="terms-article-section" id="listings"><span className="terms-section-icon"><Building2 size={19}/></span><div><h2>ثبت و انتشار آگهی</h2><p>ثبت‌کننده آگهی باید مالک، نماینده قانونی مالک یا دارای اختیار معتبر برای معرفی ملک باشد. ثبت آگهی به منزله تأیید مالکیت یا اختیار قانونی توسط واحد‌یاب نیست.</p><ul><li>عنوان، توضیحات، قیمت، موقعیت مکانی، تصاویر، امکانات و وضعیت معامله باید با واقعیت ملک مطابقت داشته باشند.</li><li>درج آگهی تکراری، گمراه‌کننده، منقضی یا مربوط به ملکی که اختیار معرفی آن را ندارید مجاز نیست.</li><li>تصاویر و ویدئوها باید متعلق به ملک معرفی‌شده باشند یا اجازه قانونی استفاده از آن‌ها را داشته باشید.</li><li>هرگونه تغییر مهم در قیمت، وضعیت معامله، مشخصات یا در دسترس بودن ملک باید در آگهی اصلاح شود.</li><li>واحد‌یاب می‌تواند آگهی ناقص، مشکوک، مغایر قوانین یا گزارش‌شده را بررسی، موقتاً محدود یا حذف کند.</li></ul></div></section>
            <section className="terms-article-section" id="accuracy"><span className="terms-section-icon"><BadgeCheck size={19}/></span><div><h2>صحت اطلاعات و مسئولیت کاربران</h2><p>مسئولیت صحت اطلاعات آگهی، مدارک، ادعاها، قیمت پیشنهادی و مجوزهای لازم بر عهده منتشرکننده آن است. کاربران باید پیش از هر تصمیم مالی یا حقوقی، اطلاعات ملک و هویت طرف مقابل را مستقلاً بررسی کنند.</p><p>نمایش آگهی در واحد‌یاب به معنای کارشناسی، ارزش‌گذاری، تضمین مالکیت، تأیید اصالت مدارک یا تضمین انجام معامله از سوی واحد‌یاب نیست. هرگونه توافق باید با بررسی اسناد و رعایت تشریفات قانونی میان طرفین انجام شود.</p></div></section>
            <section className="terms-article-section" id="communication"><span className="terms-section-icon"><MessageCircle size={19}/></span><div><h2>ارتباط و مذاکره</h2><ul><li>کاربران باید در تماس‌ها و مذاکرات، ادب، احترام و صداقت را رعایت کنند.</li><li>ارسال پیام ناخواسته، تبلیغات مزاحم، تهدید، توهین یا درخواست اطلاعات غیرضروری از دیگران ممنوع است.</li><li>اطلاعات تماس و مشخصات اشخاص را بدون رضایت آن‌ها منتشر یا در اختیار دیگران قرار ندهید.</li><li>پیش از بازدید، پرداخت وجه یا امضای قرارداد، هویت و اختیار طرف مقابل و مدارک ملک را بررسی کنید.</li></ul></div></section>
            <section className="terms-article-section" id="payments"><span className="terms-section-icon"><WalletCards size={19}/></span><div><h2>هزینه‌ها و پرداخت‌ها</h2><p>در صورت ارائه خدمات پولی، مبلغ، شرح خدمت و شرایط پرداخت باید پیش از ثبت سفارش یا پرداخت به کاربر نمایش داده شود. پرداخت فقط از مسیرهای رسمی اعلام‌شده در همان خدمت انجام شود.</p><p>واحد‌یاب از کاربران نمی‌خواهد برای تضمین معامله یا آزادسازی ملک، وجهی را به حساب شخصی افراد ناشناس واریز کنند. هر پرداخت مستقیم میان خریدار، فروشنده یا مشاور، مسئولیت و توافق مستقل همان اشخاص را دارد؛ مگر آنکه خدمت مشخصی صراحتاً از سوی واحد‌یاب ارائه شده باشد.</p></div></section>
            <section className="terms-article-section" id="privacy"><span className="terms-section-icon"><LockKeyhole size={19}/></span><div><h2>حریم خصوصی و امنیت</h2><p>واحد‌یاب برای ارائه خدمات، مدیریت حساب، ارتباطات مرتبط با آگهی و حفظ امنیت سامانه ممکن است اطلاعاتی را که کاربر ثبت می‌کند پردازش کند. دسترسی به اطلاعات باید متناسب با هدف ارائه خدمت و الزامات امنیتی باشد.</p><ul><li>اطلاعات ورود و رمز عبور خود را در اختیار هیچ شخصی قرار ندهید.</li><li>اطلاعات شخصی دیگران را بدون مجوز جمع‌آوری، ذخیره یا منتشر نکنید.</li><li>نمایش عمومی اطلاعات تماس یا مشخصات حساب تابع تنظیمات و قابلیت‌های همان بخش است.</li><li>برای درخواست‌های مرتبط با حریم خصوصی، از مسیرهای ارتباطی رسمی معرفی‌شده در وب‌سایت استفاده کنید.</li></ul></div></section>
            <section className="terms-article-section" id="conduct"><span className="terms-section-icon"><Scale size={19}/></span><div><h2>رفتارهای غیرمجاز</h2><p>هرگونه استفاده‌ای که امنیت، حقوق کاربران یا عملکرد صحیح سامانه را مختل کند ممنوع است؛ از جمله:</p><ul><li>جعل هویت، ارائه اسناد یا اطلاعات خلاف واقع و فریب کاربران.</li><li>تلاش برای دسترسی غیرمجاز به حساب‌ها، داده‌ها یا زیرساخت‌های سامانه.</li><li>ارسال بدافزار، محتوای مخرب، هرزنامه یا اجرای فعالیت خودکار آسیب‌زا.</li><li>نقض حقوق مالکیت فکری، حریم خصوصی یا حقوق قانونی اشخاص.</li><li>استفاده از خدمات برای فعالیت غیرقانونی، کلاهبرداری یا دور زدن محدودیت‌های سامانه.</li></ul></div></section>
            <section className="terms-article-section" id="service"><span className="terms-section-icon"><Handshake size={19}/></span><div><h2>حدود خدمات واحد‌یاب</h2><p>واحد‌یاب بستری برای معرفی و جست‌وجوی فرصت‌های ملکی و تسهیل ارتباط میان کاربران است. تصمیم‌گیری، مذاکره، بازدید، بررسی اسناد، پرداخت و انعقاد قرارداد بر عهده اشخاص و طرفین معامله است.</p><p>واحد‌یاب تلاش می‌کند دسترس‌پذیری و کیفیت خدمات را حفظ کند، اما نمی‌تواند بدون وقفه بودن سامانه، صحت تمام اطلاعات منتشرشده توسط کاربران یا نتیجه مذاکرات و معاملات خارج از بستر را تضمین کند. در صورت بروز اختلال، گزارش تخلف یا ضرورت نگهداری فنی، ممکن است بخشی از خدمات موقتاً محدود شود.</p></div></section>
            <section className="terms-article-section" id="changes"><span className="terms-section-icon"><FileText size={19}/></span><div><h2>تغییر قوانین و ارتباط</h2><p>با توسعه خدمات یا تغییر الزامات فنی و قانونی، ممکن است این شرایط بازبینی شود. نسخه به‌روز از همین صفحه در دسترس خواهد بود. ادامه استفاده از خدمات پس از انتشار تغییرات، به معنای پذیرش نسخه جدید است؛ مگر در مواردی که قانون یا ماهیت تغییر، اخذ موافقت جداگانه را لازم بداند.</p><p>اگر درباره مفاد این صفحه پرسشی دارید یا می‌خواهید تخلفی را گزارش کنید، از راه‌های ارتباطی رسمی درج‌شده در وب‌سایت اقدام کنید.</p></div></section>
            <div className="terms-acknowledgement"><div className="terms-ack-icon"><ShieldCheck size={23}/></div><div><strong>استفاده آگاهانه، شروع یک تجربه بهتر است</strong><p>با رعایت این اصول، به حفظ محیطی امن‌تر و شفاف‌تر برای همه کاربران کمک می‌کنید.</p></div></div>
            <div className="terms-back-actions"><Link href="/auth" className="terms-primary-link">رفتن به ورود و ثبت‌نام <ArrowLeft size={16}/></Link><Link href="/" className="terms-secondary-link">بازگشت به صفحه اصلی</Link></div>
          </article>
        </div>
      </section>
    </main>
  );
}
