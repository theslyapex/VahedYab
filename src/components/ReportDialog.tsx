"use client";

import { useEffect, useState } from "react";
import { createPortal } from "react-dom";
import { createClient } from "@/lib/supabase/client";
import { Flag, X, ShieldAlert, CheckCircle2, Send, ChevronDown, LockKeyhole, AlertTriangle, Check } from "lucide-react";

type Props = {
  targetType: "listing" | "profile";
  targetId: string;
  targetTitle: string;
  compact?: boolean;
};

const reasons = [
  "اطلاعات نادرست یا گمراه‌کننده",
  "قیمت یا شرایط معامله غیرواقعی",
  "تصاویر یا محتوای غیرمرتبط",
  "آگهی یا پروفایل تکراری",
  "رفتار نامناسب یا درخواست خارج از سامانه",
  "احتمال کلاهبرداری یا سوءاستفاده",
  "نقض حریم خصوصی یا انتشار اطلاعات شخصی",
  "سایر موارد"
];

export default function ReportDialog({ targetType, targetId, targetTitle, compact = false }: Props) {
  const [open, setOpen] = useState(false);
  const [reason, setReason] = useState("");
  const [reasonOpen, setReasonOpen] = useState(false);
  const [details, setDetails] = useState("");
  const [busy, setBusy] = useState(false);
  const [notice, setNotice] = useState("");
  const [success, setSuccess] = useState(false);

  async function submit() {
    if (!reason || busy) return;
    const supabase = createClient();
    if (!supabase) { setNotice("ارتباط با سامانه برقرار نشد. دوباره تلاش کنید."); return; }
    setBusy(true); setNotice("");
    const { data: { user }, error: authError } = await supabase.auth.getUser();
    if (authError || !user) {
      window.location.assign("/auth?next=" + encodeURIComponent(window.location.pathname));
      setBusy(false);
      return;
    }
    if (targetType === "profile" && user.id === targetId) {
      setNotice("امکان ثبت گزارش برای پروفایل خودتان وجود ندارد."); setBusy(false); return;
    }
    const payload = {
      reporter_id: user.id,
      target_type: targetType,
      listing_id: targetType === "listing" ? targetId : null,
      target_profile_id: targetType === "profile" ? targetId : null,
      reason,
      details: details.trim() || null
    };
    const { error } = await supabase.from("vahedyab_reports").insert(payload);
    if (error) {
      setNotice(error.code === "23505" ? "برای این مورد قبلاً گزارشی از حساب شما ثبت شده است." : "ثبت گزارش انجام نشد. لطفاً کمی بعد دوباره تلاش کنید.");
      setBusy(false);
      return;
    }
    setSuccess(true); setBusy(false);
  }

  function close() {
    if (busy) return;
    setOpen(false); setReason(""); setReasonOpen(false); setDetails(""); setNotice(""); setSuccess(false);
  }

  useEffect(() => {
    if (!open) return;
    const previousOverflow = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    const handleKeyDown = (event: KeyboardEvent) => { if (event.key === "Escape" && reasonOpen) { setReasonOpen(false); return; } if (event.key === "Escape" && !busy) close(); };
    window.addEventListener("keydown", handleKeyDown);
    return () => { document.body.style.overflow = previousOverflow; window.removeEventListener("keydown", handleKeyDown); };
  }, [open, busy, reasonOpen]);

  return <>
    <button type="button" className={compact ? "vy-report-trigger is-compact" : "vy-report-trigger"} onClick={() => setOpen(true)}>
      <Flag size={compact ? 14 : 16} />
      <span>گزارش تخلف</span>
    </button>
    {open && typeof document !== "undefined" && createPortal(<div className="vy-report-backdrop" onMouseDown={e => { if (e.target === e.currentTarget) close(); }}>
      <section className="vy-report-dialog" dir="rtl" role="dialog" aria-modal="true" aria-labelledby="vy-report-title">
        <button type="button" className="vy-report-close" aria-label="بستن" onClick={close} disabled={busy}><X size={19}/></button>
        <div className="vy-report-orb vy-report-orb-one"/><div className="vy-report-orb vy-report-orb-two"/>
        {success ? <div className="vy-report-success">
          <span className="vy-report-success-icon"><CheckCircle2 size={34}/></span>
          <span className="vy-report-eyebrow">گزارش شما ثبت شد</span>
          <h2 id="vy-report-title">از همراهی شما سپاسگزاریم</h2>
          <p>گزارش مربوط به «{targetTitle}» برای بررسی به واحد نظارت واحد‌یاب ارسال شد. نتیجه بررسی در صورت نیاز پیگیری خواهد شد.</p>
          <button type="button" className="vy-report-submit" onClick={close}>متوجه شدم</button>
        </div> : <>
          <div className="vy-report-heading">
            <span className="vy-report-icon"><img src="https://img.icons8.com/fluency/96/flag.png" alt=""/></span>
            <div><span className="vy-report-eyebrow">امنیت و اعتماد در واحد‌یاب</span><h2 id="vy-report-title">گزارش تخلف</h2><p>به ما کمک کنید محتوای سالم و قابل‌اعتماد حفظ شود.</p></div>
          </div>
          <div className="vy-report-target"><span>{targetType === "listing" ? "آگهی موردنظر" : "پروفایل موردنظر"}</span><b>{targetTitle}</b></div>
          <label className="vy-report-label" id="vy-report-reason-label">دلیل گزارش را انتخاب کنید <i>*</i></label>
          <div className={"vy-report-select-wrap" + (reasonOpen ? " is-open" : "")}>
            <button type="button" id="vy-report-reason" className={"vy-report-select-trigger" + (reason ? " has-value" : "")} aria-labelledby="vy-report-reason-label" aria-haspopup="listbox" aria-expanded={reasonOpen} onClick={() => setReasonOpen(value => !value)}>
              <span className="vy-report-select-leading"><Flag size={17}/></span>
              <span className="vy-report-select-value">{reason || "یکی از موارد زیر را انتخاب کنید"}</span>
              <span className="vy-report-select-meta">{reason ? "انتخاب‌شده" : "الزامی"}</span>
              <ChevronDown className="vy-report-select-chevron" size={18}/>
            </button>
            {reasonOpen && <div className="vy-report-options" role="listbox" aria-labelledby="vy-report-reason-label">
              <div className="vy-report-options-heading"><span>موضوع گزارش</span><small>{reasons.length.toLocaleString("fa-IR")} دسته‌بندی</small></div>
              {reasons.map((item, index) => <button type="button" role="option" aria-selected={reason === item} className={"vy-report-option" + (reason === item ? " is-selected" : "")} key={item} onClick={() => { setReason(item); setReasonOpen(false); }}>
                <span className="vy-report-option-index">{(index + 1).toLocaleString("fa-IR")}</span><span className="vy-report-option-copy">{item}<small>{index === 5 ? "در صورت مشاهده نشانه‌های فریب یا سوءاستفاده" : index === 6 ? "انتشار شماره تماس یا اطلاعات خصوصی بدون اجازه" : index === 7 ? "برای مواردی که در دسته‌های بالا نیستند" : "انتخاب این مورد برای بررسی تیم نظارت"}</small></span><span className="vy-report-option-check">{reason === item && <Check size={15}/>}</span>
              </button>)}
            </div>}
          </div>
          <label className="vy-report-label" htmlFor="vy-report-details">توضیحات تکمیلی <small>اختیاری</small></label>
          <textarea id="vy-report-details" value={details} onChange={e => setDetails(e.target.value.slice(0,1200))} rows={4} placeholder="اگر توضیح یا جزئیات بیشتری دارید، اینجا بنویسید..." />
          <div className="vy-report-helper"><LockKeyhole size={15}/><span>گزارش شما محرمانه است و اطلاعات حساب شما برای شخص گزارش‌شده نمایش داده نمی‌شود.</span></div>
          {notice && <p className="vy-report-notice" role="alert"><AlertTriangle size={15}/>{notice}</p>}
          <div className="vy-report-actions">
            <button type="button" className="vy-report-cancel" onClick={close} disabled={busy}>انصراف</button>
            <button type="button" className="vy-report-submit" onClick={() => void submit()} disabled={!reason || busy}>{busy ? <><span className="vy-report-spinner"/>در حال ثبت...</> : <><Send size={16}/> ثبت گزارش</>}</button>
          </div>
          <p className="vy-report-foot"><ShieldAlert size={13}/> ثبت گزارش نادرست یا با هدف سوءاستفاده، قابل پیگیری است.</p>
        </>}
      </section>
      <style jsx>{`
        .vy-report-backdrop{position:fixed;inset:0;z-index:2147483000;display:flex;align-items:center;justify-content:center;overflow-y:auto;overscroll-behavior:contain;padding:max(14px,env(safe-area-inset-top)) 14px max(14px,env(safe-area-inset-bottom));background:rgba(9,24,15,.72);backdrop-filter:blur(13px);-webkit-backdrop-filter:blur(13px);animation:vy-r-fade .18s ease}
        .vy-report-dialog{position:relative;isolation:isolate;overflow:hidden;width:min(100%,510px);max-height:min(90dvh,780px);overflow-y:auto;overscroll-behavior:contain;scrollbar-gutter:stable;padding:28px;border:1px solid #ffffffb8;border-radius:27px;background:linear-gradient(145deg,#fff 0%,#fbfdf9 68%,#f2f8eb 100%);box-shadow:0 32px 100px #06190f66;color:#26382b}
        .vy-report-orb{position:absolute;z-index:-1;width:220px;height:220px;border-radius:50%;filter:blur(2px);pointer-events:none}.vy-report-orb-one{top:-150px;left:-75px;background:#d9edbd70}.vy-report-orb-two{right:-140px;bottom:-155px;background:#c9e6d366}
        .vy-report-close{position:absolute;top:17px;left:17px;display:grid;place-items:center;width:37px;height:37px;border:1px solid #e6ece2;border-radius:12px;background:#ffffffc9;color:#647365;cursor:pointer}
        .vy-report-heading{display:flex;align-items:center;gap:15px;padding:3px 0 20px;border-bottom:1px solid #e9eee5}
        .vy-report-icon{display:grid;place-items:center;flex:0 0 64px;width:64px;height:64px;border:1px solid #e0ebd7;border-radius:20px;background:linear-gradient(145deg,#f3f9ec,#e7f2dc);box-shadow:0 9px 22px #34552a12}
        .vy-report-icon img{width:39px;height:39px;object-fit:contain}
        .vy-report-eyebrow{display:block;color:#72915e;font-size:10px;font-weight:900;letter-spacing:.02em}
        .vy-report-heading h2,.vy-report-success h2{margin:5px 0;color:#253d2c;font-size:22px;font-weight:950}
        .vy-report-heading p{margin:0;color:#7e8b7e;font-size:11px;line-height:1.9}
        .vy-report-target{display:flex;flex-direction:column;gap:5px;margin:17px 0 19px;padding:12px 14px;border:1px solid #e5ecdf;border-radius:14px;background:#f7faf4}
        .vy-report-target span{color:#879383;font-size:9px}.vy-report-target b{color:#405a3e;font-size:12px;line-height:1.8}
        .vy-report-label{display:flex;align-items:center;gap:5px;margin:13px 0 8px;color:#425544;font-size:11px;font-weight:850}
        .vy-report-label i{color:#cf6654;font-style:normal}.vy-report-label small{color:#9aa397;font-size:9px;font-weight:500}
        .vy-report-select-wrap{position:relative;z-index:5}
        .vy-report-select-trigger{position:relative;display:flex;align-items:center;gap:11px;width:100%;min-height:58px;padding:9px 13px;border:1px solid #dfe8d9;border-radius:16px;background:linear-gradient(135deg,#fff 0%,#f9fcf6 100%);color:#354b38;font:inherit;text-align:right;cursor:pointer;outline:none;box-shadow:0 5px 15px #29482b08;transition:border-color .2s,box-shadow .2s,background .2s}
        .vy-report-select-trigger:hover,.vy-report-select-wrap.is-open .vy-report-select-trigger{border-color:#9cbd80;box-shadow:0 0 0 4px #a8c88b20,0 9px 22px #29482b0b;background:#fff}
        .vy-report-select-leading{display:grid;place-items:center;flex:0 0 36px;width:36px;height:36px;border:1px solid #e3eddc;border-radius:11px;background:#f1f7eb;color:#72935f}
        .vy-report-select-value{flex:1;min-width:0;font-size:11px;font-weight:800;line-height:1.9;color:#50634f}
        .vy-report-select-trigger:not(.has-value) .vy-report-select-value{color:#99a496;font-weight:600}
        .vy-report-select-meta{padding:5px 8px;border:1px solid #e5ecdf;border-radius:8px;background:#f7faf4;color:#84927d;font-size:8px;font-weight:800;white-space:nowrap}
        .vy-report-select-trigger.has-value .vy-report-select-meta{border-color:#d8e8cb;background:#eef6e7;color:#64884e}
        .vy-report-select-chevron{flex:0 0 auto;color:#84947e;transition:transform .2s}.vy-report-select-wrap.is-open .vy-report-select-chevron{transform:rotate(180deg)}
        .vy-report-options{max-height:min(42vh,320px);overflow-y:auto;overscroll-behavior:contain;margin-top:8px;padding:8px;border:1px solid #e2ebdc;border-radius:17px;background:linear-gradient(155deg,#fff,#f8fbf5);box-shadow:0 16px 38px #1e3a2418;animation:vy-r-options-in .18s ease both}
        .vy-report-options-heading{display:flex;align-items:center;justify-content:space-between;padding:5px 8px 9px;color:#70836b;font-size:9px;font-weight:900}.vy-report-options-heading small{color:#a0ab9b;font-size:8px;font-weight:600}
        .vy-report-option{display:flex;align-items:center;gap:10px;width:100%;padding:9px 8px;border:1px solid transparent;border-radius:12px;background:transparent;color:#4a5d49;text-align:right;font:inherit;cursor:pointer;transition:background .16s,border-color .16s,transform .16s}
        .vy-report-option:hover{background:#f1f7eb;border-color:#e3edd9;transform:translateX(-2px)}
        .vy-report-option.is-selected{border-color:#dceacc;background:linear-gradient(100deg,#f3f8ed,#eaf4e1)}
        .vy-report-option-index{display:grid;place-items:center;flex:0 0 27px;width:27px;height:27px;border:1px solid #e8eee3;border-radius:9px;background:#fff;color:#8a9a82;font-size:9px;font-weight:900}
        .vy-report-option.is-selected .vy-report-option-index{border-color:#cfe2bd;background:#dceccb;color:#547a40}
        .vy-report-option-copy{display:flex;flex:1;min-width:0;flex-direction:column;gap:2px;color:#405641;font-size:10px;font-weight:850;line-height:1.8}
        .vy-report-option-copy small{color:#9aa596;font-size:8px;font-weight:500;line-height:1.7}
        .vy-report-option-check{display:grid;place-items:center;flex:0 0 23px;width:23px;height:23px;border:1px solid #e6ece1;border-radius:50%;background:#fff;color:#5f8c49}
        .vy-report-option.is-selected .vy-report-option-check{border-color:#cfe2bd;background:#dceccb}
        .vy-report-dialog textarea{width:100%;border:1px solid #e0e8dc;border-radius:13px;background:#fff;color:#354b38;font:inherit;font-size:11px;outline:none;transition:border-color .2s,box-shadow .2s;display:block;min-height:100px;padding:12px 13px;resize:vertical;line-height:2}
        .vy-report-select-trigger:focus-visible,.vy-report-option:focus-visible{outline:3px solid #a8c88b65;outline-offset:2px}
        @keyframes vy-r-options-in{from{opacity:0;transform:translateY(-5px)}to{opacity:1;transform:translateY(0)}}
        .vy-report-select-wrap select:focus,.vy-report-dialog textarea:focus{border-color:#9bbd7c;box-shadow:0 0 0 4px #a8c88b25}
        .vy-report-helper{display:flex;align-items:flex-start;gap:8px;margin-top:12px;padding:11px 12px;border:1px solid #e4eddd;border-radius:12px;background:#f5f9f0;color:#71816c;font-size:9px;line-height:1.9}
        .vy-report-helper svg{flex:0 0 auto;margin-top:2px;color:#72945f}
        .vy-report-notice{display:flex;align-items:flex-start;gap:7px;margin:12px 0 0;color:#a64d3c;font-size:10px;line-height:1.8}.vy-report-notice svg{flex:0 0 auto;margin-top:2px}
        .vy-report-actions{display:grid;grid-template-columns:.8fr 1.2fr;gap:9px;margin-top:18px}
        .vy-report-actions button,.vy-report-success button{min-height:47px;display:flex;align-items:center;justify-content:center;gap:8px;border-radius:13px;font:inherit;font-size:11px;font-weight:900;cursor:pointer;transition:transform .18s,box-shadow .18s}
        .vy-report-actions button:hover:not(:disabled),.vy-report-success button:hover{transform:translateY(-2px)}
        .vy-report-actions button:disabled{opacity:.55;cursor:not-allowed}
        .vy-report-cancel{border:1px solid #e2e9df;background:#fff;color:#657365}
        .vy-report-submit{border:1px solid #2e633c;background:linear-gradient(135deg,#3b7949,#285b38);color:#fff;box-shadow:0 9px 20px #2c653c26}
        .vy-report-foot{display:flex;align-items:center;justify-content:center;gap:6px;margin:14px 0 0;color:#99a296;font-size:9px}
        .vy-report-spinner{width:14px;height:14px;border:2px solid #ffffff70;border-top-color:#fff;border-radius:50%;animation:vy-r-spin .7s linear infinite}
        .vy-report-success{padding:27px 5px 8px;text-align:center}.vy-report-success-icon{display:grid;place-items:center;width:76px;height:76px;margin:0 auto 17px;border:1px solid #d6e8ca;border-radius:24px;background:#edf6e6;color:#578849}
        .vy-report-success p{max-width:380px;margin:10px auto 22px;color:#738174;font-size:12px;line-height:2.1}.vy-report-success button{width:100%}
        @keyframes vy-r-fade{from{opacity:0}to{opacity:1}}@keyframes vy-r-spin{to{transform:rotate(360deg)}}
        @media(max-width:520px){.vy-report-backdrop{padding:12px max(12px,env(safe-area-inset-right)) max(12px,env(safe-area-inset-bottom)) max(12px,env(safe-area-inset-left))}.vy-report-dialog{width:100%;max-height:calc(100dvh - 24px);padding:23px 18px 19px;border-radius:23px}.vy-report-heading{gap:11px}.vy-report-icon{flex-basis:54px;width:54px;height:54px;border-radius:17px}.vy-report-icon img{width:33px;height:33px}.vy-report-heading h2{font-size:19px}.vy-report-actions{grid-template-columns:1fr}.vy-report-actions button{min-height:44px}}
        @media(prefers-reduced-motion:reduce){.vy-report-backdrop,.vy-report-spinner,.vy-report-options{animation:none}.vy-report-actions button{transition:none}}
      `}</style>
    </div>, document.body)}
  </>;
}
