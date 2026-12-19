/**
 * MiniDiagnosticTable — "Diagnostic rapide" (S2_DIAG).
 * Renders a pre-formatted HTML table (Symptôme / Cause / Action). Cellules resserrées
 * sur mobile pour que les trois colonnes tiennent dans la largeur de l'écran.
 */

import { Stethoscope } from "lucide-react";
import {
  type GammeConseil,
  slugifyTitle,
} from "~/components/blog/conseil/section-config";
import { HtmlContent } from "~/components/seo/HtmlContent";
import { GuideCard } from "./GuideCard";

/**
 * Ancre stable ADR-027 : cible des 301 R5 (get_r5_redirect_target →
 * /blog-pieces-auto/conseils/<alias>#diagnostic-rapide). L'id de la carte reste
 * l'ancre serveur (TOC), dérivée du H2 et donc variable selon la gamme.
 */
const DIAGNOSTIC_RAPIDE_ANCHOR = "diagnostic-rapide";

interface MiniDiagnosticTableProps {
  section: GammeConseil;
}

export function MiniDiagnosticTable({ section }: MiniDiagnosticTableProps) {
  const cardAnchor = section.anchor ?? slugifyTitle(section.title);
  const card = (
    <GuideCard
      title={section.title}
      anchor={cardAnchor}
      icon={Stethoscope}
      label="Diagnostic rapide"
      tone="navy"
      sources={section.sources}
    >
      <div className="overflow-x-auto">
        <HtmlContent
          html={section.content}
          className="w-full text-xs sm:text-sm [&_table]:w-full [&_table]:border-collapse [&_th]:bg-neutral-50 [&_th]:px-2 [&_th]:py-2 sm:[&_th]:px-4 sm:[&_th]:py-3 [&_th]:text-left [&_th]:font-semibold [&_th]:text-navy [&_th]:text-[11px] sm:[&_th]:text-xs [&_th]:uppercase sm:[&_th]:tracking-wide [&_td]:px-2 [&_td]:py-2 sm:[&_td]:px-4 sm:[&_td]:py-3 [&_td]:border-t [&_td]:border-neutral-100 [&_td]:align-top [&_td]:text-neutral-600 [&_tr:hover_td]:bg-neutral-50"
          trackLinks={false}
        />
      </div>
    </GuideCard>
  );

  // Titre déjà slugifié en « diagnostic-rapide » : la carte porte l'ancre, pas de doublon d'id.
  if (cardAnchor === DIAGNOSTIC_RAPIDE_ANCHOR) return card;
  return <div id={DIAGNOSTIC_RAPIDE_ANCHOR}>{card}</div>;
}
