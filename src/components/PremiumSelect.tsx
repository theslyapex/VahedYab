"use client";

import { useEffect, useMemo, useRef, useState } from "react";
import { Check, ChevronDown, Search } from "lucide-react";

type Option = { value: string | number; label: string };
type Props = {
  value: string | number;
  options: Option[];
  onChange: (value: string) => void;
  placeholder?: string;
  disabled?: boolean;
  name?: string;
  required?: boolean;
  className?: string;
  style?: React.CSSProperties;
  searchable?: boolean;
};

export default function PremiumSelect({
  value, options, onChange, placeholder = "انتخاب کنید", disabled = false,
  name, required = false, className = "", style, searchable
}: Props) {
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState("");
  const [placement, setPlacement] = useState<"down" | "up">("down");
  const root = useRef<HTMLDivElement>(null);
  const searchRef = useRef<HTMLInputElement>(null);
  const selected = options.find(option => String(option.value) === String(value));
  const canSearch = searchable ?? options.length > 8;
  const filtered = useMemo(() => {
    const term = query.trim().toLocaleLowerCase("fa");
    return term ? options.filter(option => option.label.toLocaleLowerCase("fa").includes(term)) : options;
  }, [options, query]);

  useEffect(() => {
    if (!open) return;
    const rect = root.current?.getBoundingClientRect();
    if (rect) setPlacement(window.innerHeight - rect.bottom < 340 && rect.top > 340 ? "up" : "down");
    const close = (event: PointerEvent) => {
      if (!root.current?.contains(event.target as Node)) setOpen(false);
    };
    const escape = (event: KeyboardEvent) => {
      if (event.key === "Escape") setOpen(false);
    };
    document.addEventListener("pointerdown", close);
    document.addEventListener("keydown", escape);
    if (canSearch) requestAnimationFrame(() => searchRef.current?.focus());
    return () => {
      document.removeEventListener("pointerdown", close);
      document.removeEventListener("keydown", escape);
    };
  }, [open, canSearch]);

  const choose = (next: string) => {
    onChange(next);
    setOpen(false);
    setQuery("");
  };

  return (
    <div ref={root} className={`premium-select ${className}`} style={style}>
      {name && <input type="hidden" name={name} value={String(value ?? "")} />}
      <button type="button" className={`premium-select-trigger${open ? " is-open" : ""}`}
        aria-haspopup="listbox" aria-expanded={open} aria-required={required} disabled={disabled}
        onClick={() => setOpen(current => !current)}>
        <span className={selected ? "premium-select-value" : "premium-select-placeholder"}>
          {selected?.label ?? placeholder}
        </span>
        <span className="premium-select-chevron"><ChevronDown size={17} strokeWidth={2.2}/></span>
      </button>
      {open && (
        <div className={`premium-select-popover ${placement === "up" ? "opens-up" : ""}`} role="dialog">
          <div className="premium-select-popover-top">
            <span className="premium-select-popover-title">{placeholder}</span>
            <span className="premium-select-count">{options.length.toLocaleString("fa-IR")} گزینه</span>
          </div>
          {canSearch && (
            <div className="premium-select-search">
              <Search size={16}/>
              <input ref={searchRef} value={query} onChange={event => setQuery(event.target.value)}
                placeholder="جست‌وجو در گزینه‌ها..." aria-label="جست‌وجو در گزینه‌ها"/>
            </div>
          )}
          <div className="premium-select-options" role="listbox" aria-label={placeholder}>
            {filtered.length ? filtered.map(option => {
              const active = String(option.value) === String(value);
              return (
                <button type="button" role="option" aria-selected={active}
                  key={String(option.value)} className={`premium-select-option${active ? " selected" : ""}`}
                  onClick={() => choose(String(option.value))}>
                  <span>{option.label}</span>
                  <span className="premium-select-option-check">{active && <Check size={16} strokeWidth={2.6}/>}</span>
                </button>
              );
            }) : <div className="premium-select-empty">موردی پیدا نشد</div>}
          </div>
          <div className="premium-select-popover-foot">برای انتخاب، روی گزینه موردنظر بزنید</div>
        </div>
      )}
    </div>
  );
}
