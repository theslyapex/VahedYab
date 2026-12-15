"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { Home, Search, PlusSquare, UserRound } from "lucide-react";

const items = [
  { href: "/", label: "خانه", Icon: Home, key: "home" },
  { href: "/listings", label: "جست‌وجو", Icon: Search, key: "search" },
  { href: "/submit", label: "ثبت آگهی", Icon: PlusSquare, key: "submit" },
  { href: "/account", label: "حساب من", Icon: UserRound, key: "account" }
];

export default function BottomNavigation() {
  const pathname = usePathname();
  const activeKey = pathname === "/" ? "home"
    : pathname.startsWith("/listings") ? "search"
    : pathname.startsWith("/submit") ? "submit"
    : pathname.startsWith("/account") ? "account" : "";

  return (
    <nav className="floating-bottom-nav" aria-label="ناوبری اصلی">
      {items.map(({ href, label, Icon, key }) => {
        const active = activeKey === key;
        return (
          <Link
            key={key}
            href={href}
            className={`floating-nav-item${active ? " active" : ""}`}
            aria-current={active ? "page" : undefined}
          >
            <span className="floating-nav-icon"><Icon size={20} strokeWidth={active ? 2.5 : 2} /></span>
            <span className="floating-nav-label">{label}</span>
            {active && <span className="floating-nav-indicator" />}
          </Link>
        );
      })}
    </nav>
  );
}
