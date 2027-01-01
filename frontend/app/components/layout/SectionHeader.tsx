import { ArrowRight } from "lucide-react";
import { Link } from "react-router";
import { cn } from "~/lib/utils";

export default function SectionHeader({
  title,
  sub,
  linkText,
  linkHref,
  dark = false,
  trailing,
  trailingInline = false,
}: {
  title: string;
  sub?: string;
  linkText?: string;
  linkHref?: string;
  dark?: boolean;
  /** Optional element rendered on the right (badge, icon, count) */
  trailing?: React.ReactNode;
  /** Petite icône : reste à droite du titre au lieu de passer dessous sur téléphone */
  trailingInline?: boolean;
}) {
  // Ne rien rendre si le titre est vide ou espace (utilisé pour masquer le H2 quand le parent fournit le sien)
  if (!title || !title.trim()) return null;

  return (
    <div
      className={cn(
        "flex sm:flex-row sm:items-end sm:justify-between gap-2 mb-5 sm:mb-6",
        trailingInline ? "items-start justify-between" : "flex-col",
      )}
    >
      <div>
        <h2
          className={cn(
            "text-lg sm:text-xl md:text-2xl font-bold tracking-tight font-heading",
            dark ? "text-white" : "text-slate-900",
          )}
        >
          {title}
        </h2>
        {sub && (
          <p
            className={cn(
              "text-sm mt-1 font-body",
              dark ? "text-white/60" : "text-slate-500",
            )}
          >
            {sub}
          </p>
        )}
      </div>
      {trailing}
      {linkText && linkHref && (
        <Link
          to={linkHref}
          className="flex items-center gap-1 text-sm font-semibold text-cta whitespace-nowrap shrink-0"
        >
          {linkText} <ArrowRight className="w-3.5 h-3.5" />
        </Link>
      )}
    </div>
  );
}
