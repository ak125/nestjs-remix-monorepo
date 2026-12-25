/**
 * MiniDiagnosticTable — section S2_DIAG. Un tableau symptôme/cause/action
 * s'affiche tel que reçu, aucune colonne ni aucun contrôle masqué ; sur
 * téléphone le symptôme passe au-dessus de ses deux colonnes, sans couper les
 * mots. Une liste s'affiche un symptôme par ligne.
 */

import { Search } from "lucide-react";
import { parseList } from "~/components/blog/conseil/section-blocks";
import {
  type GammeConseil,
  slugifyTitle,
} from "~/components/blog/conseil/section-config";
import { HtmlContent } from "~/components/seo/HtmlContent";
import { sectionCard, SymptomRows } from "./GuideBlocks";
import { GuideCard } from "./GuideCard";

/**
 * Ancre stable ADR-027 : cible des 301 R5 (get_r5_redirect_target →
 * /blog-pieces-auto/conseils/<alias>#diagnostic-rapide). L'id de la carte reste
 * l'ancre serveur (TOC), dérivée du H2 et donc variable selon la gamme.
 */
const DIAGNOSTIC_RAPIDE_ANCHOR = "diagnostic-rapide";

/** Trois colonnes ne tiennent pas sur téléphone : le symptôme prend toute la largeur. */
const PHONE_TABLE =
  "max-sm:[&_table]:block max-sm:[&_thead]:block max-sm:[&_tbody]:block max-sm:[&_tr]:grid max-sm:[&_tr]:grid-cols-2 max-sm:[&_tr>:first-child]:col-span-2 max-sm:[&_tr>*]:px-3 max-sm:[&_tr>*]:min-w-0 max-sm:[&_tr>:not(:first-child)]:border-t-0 max-sm:[&_tr>:not(:first-child)]:pt-0";

interface MiniDiagnosticTableProps {
  section: GammeConseil;
}

export function MiniDiagnosticTable({ section }: MiniDiagnosticTableProps) {
  const cardAnchor = section.anchor ?? slugifyTitle(section.title);
  const list = parseList(section.content);
  const card = (
    <GuideCard {...sectionCard(section)} anchor={cardAnchor}>
      {list ? (
        <SymptomRows list={list} icon={Search} />
      ) : (
        <div className="overflow-x-auto [overflow-wrap:normal]">
          <HtmlContent
            html={section.content}
            className={`w-full text-sm [&_table]:w-full [&_table]:border-collapse [&_th]:bg-muted [&_th]:px-4 [&_th]:py-3 [&_th]:text-left [&_th]:font-semibold [&_th]:text-foreground [&_th]:text-xs [&_th]:uppercase [&_th]:tracking-wide [&_td]:px-4 [&_td]:py-3 [&_td]:border-t [&_td]:border-gray-100 [&_td]:align-top [&_td]:text-gray-700 [&_tr:hover_td]:bg-muted/40 ${PHONE_TABLE}`}
            trackLinks={false}
          />
        </div>
      )}
    </GuideCard>
  );

  // Titre déjà slugifié en « diagnostic-rapide » : la carte porte l'ancre, pas de doublon d'id.
  if (cardAnchor === DIAGNOSTIC_RAPIDE_ANCHOR) return card;
  return (
    <div id={DIAGNOSTIC_RAPIDE_ANCHOR} className="scroll-mt-24">
      {card}
    </div>
  );
}
