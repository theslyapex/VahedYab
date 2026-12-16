import Link from "next/link";

type BrandLogoProps = {
  className?: string;
  href?: string;
  style?: React.CSSProperties;
};

export default function BrandLogo({ className = "brand", href = "/", style }: BrandLogoProps) {
  return (
    <Link href={href} className={className} style={style} aria-label="واحد‌یاب، صفحه اصلی">
      <img className="brand-logo-image" src="/images/vahedyab-logo.png" alt="واحد‌یاب" />
    </Link>
  );
}
