/**
 * GuideAlert — Danger (S5) or warning (S2) alert section.
 * severity="danger" → en-tête rouge (erreurs), repère 3 colonnes, danger-prose
 * severity="warning" → en-tête navy, tableaux et listes de symptômes
 */

import { ShieldAlert, AlertTriangle } from "lucide-react";
import {
  type GammeConseil,
  normalizeDangerHtml,
} from "~/components/blog/conseil/section-config";
import { HtmlContent } from "~/components/seo/HtmlContent";
import { GuideCard } from "./GuideCard";

interface GuideAlertProps {
  section: GammeConseil;
  severity: "danger" | "warning";
}

const CONFIG = {
  danger: {
    icon: ShieldAlert,
    tone: "danger",
    label: "Risques si mal fait",
    proseClass: "danger-prose",
    htmlClass: `text-sm text-neutral-600 leading-relaxed
      [&_p]:mb-3 [&_strong]:font-bold [&_strong]:text-error`,
  },
  warning: {
    icon: AlertTriangle,
    tone: "navy",
    label: "Quand remplacer ?",
    proseClass: "",
    htmlClass: `text-sm text-neutral-600 leading-relaxed
      [&_p]:mb-3 [&_a]:text-cta-700 [&_a]:underline [&_a]:underline-offset-2 [&_a:hover]:text-cta-800
      [&_strong]:font-semibold [&_strong]:text-navy
      [&_ul]:list-disc [&_ul]:pl-5 [&_li]:mb-1
      [&_table]:w-full [&_th]:bg-neutral-50 [&_th]:px-3 [&_th]:py-2 [&_th]:text-left [&_th]:text-xs [&_th]:font-semibold [&_th]:text-navy
      [&_td]:px-3 [&_td]:py-2 [&_td]:border-b [&_td]:border-neutral-100 [&_td]:text-sm`,
  },
} as const;

const DangerSubHeader = () => (
  <div className="grid grid-cols-3 text-center text-[10px] font-semibold uppercase tracking-wider border-b border-neutral-100 bg-neutral-50 text-error">
    <span className="py-2">Erreur courante</span>
    <span className="py-2 border-x border-neutral-100">Risque</span>
    <span className="py-2">Correctif</span>
  </div>
);

export function GuideAlert({ section, severity }: GuideAlertProps) {
  const c = CONFIG[severity];
  const html =
    severity === "danger"
      ? normalizeDangerHtml(section.content)
      : section.content;

  return (
    <GuideCard
      title={section.title}
      anchor={section.anchor}
      icon={c.icon}
      label={c.label}
      tone={c.tone}
      sources={section.sources}
      subHeader={severity === "danger" ? <DangerSubHeader /> : undefined}
    >
      <div className={c.proseClass}>
        <HtmlContent html={html} className={c.htmlClass} trackLinks={true} />
      </div>
    </GuideCard>
  );
}
