/**
 * GuideCard — Primitive base for all Guide section components.
 * Provides the shared shell: header (icon + label + h2) + body + optional sources badge.
 *
 * Deux apparences :
 *  - sans `tone` : en-tête en dégradé choisi par l'appelant (guides d'achat R6) ;
 *  - avec `tone` : en-tête uni aux couleurs de la marque (page conseil R3),
 *    marges réduites sur mobile. `danger` est réservé aux erreurs.
 */

import { type LucideIcon, FileText } from "lucide-react";
import { type ReactNode } from "react";
import { slugifyTitle } from "~/components/blog/conseil/section-config";

interface GuideCardBaseProps {
  title: string;
  anchor?: string;
  icon: LucideIcon;
  bodyBg?: string;
  subHeader?: ReactNode;
  sources?: string[];
  children: ReactNode;
}

interface GuideCardGradientProps extends GuideCardBaseProps {
  tone?: undefined;
  label: string;
  gradient: string;
  border: string;
  labelColor?: string;
  shadow?: "md" | "lg" | "xl";
}

interface GuideCardToneProps extends GuideCardBaseProps {
  tone: "navy" | "danger";
  label?: string;
}

type GuideCardProps = GuideCardGradientProps | GuideCardToneProps;

const TONES = {
  navy: { frame: "border-neutral-200", header: "bg-navy text-white" },
  danger: {
    frame: "border-error/40",
    header: "bg-error text-error-foreground",
  },
} as const;

export function GuideCard(props: GuideCardProps) {
  const {
    title,
    anchor,
    icon: Icon,
    label,
    bodyBg = "bg-white",
    subHeader,
    sources,
    children,
  } = props;
  const id = anchor ?? slugifyTitle(title);

  const look = props.tone
    ? {
        frame: `rounded-xl border ${TONES[props.tone].frame} overflow-hidden shadow-sm`,
        header: `flex items-center gap-3 px-4 py-3 sm:px-5 sm:py-4 ${TONES[props.tone].header}`,
        label: "text-white/70",
        title: "text-lg sm:text-xl font-bold leading-tight",
        body: "px-4 py-4 sm:px-6 sm:py-5",
        sources: "px-4 sm:px-6 pb-4 -mt-2",
      }
    : {
        frame: `rounded-xl border-2 ${props.border} overflow-hidden shadow-${props.shadow ?? "lg"}`,
        header: `flex items-center gap-3 px-5 py-4 bg-gradient-to-r ${props.gradient} text-white`,
        label: props.labelColor ?? "text-white/70",
        title: "text-xl font-bold leading-tight",
        body: "px-6 py-5",
        sources: "px-6 pb-4 -mt-2",
      };

  return (
    <div id={id} className="mb-8">
      <div className={look.frame}>
        <div className={look.header}>
          <div className="p-1.5 bg-white/20 rounded-lg">
            <Icon className="w-6 h-6" />
          </div>
          <div>
            {label && (
              <div
                className={`text-xs font-semibold uppercase tracking-widest ${look.label} mb-0.5`}
              >
                {label}
              </div>
            )}
            <h2 className={look.title}>{title}</h2>
          </div>
        </div>
        {subHeader}
        <div className={`${bodyBg} ${look.body}`}>{children}</div>
        {sources && sources.length > 0 && (
          <div className={look.sources}>
            <div className="pt-2 border-t border-gray-100 flex items-center gap-1.5 text-[10px] text-gray-400">
              <FileText className="w-3 h-3" />
              Sources : {sources.join(" · ")}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
