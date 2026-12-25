import React, { useState, memo } from "react";
import { Link } from "react-router";
import {
  hasR1SelectionClaim,
  sanitizeForR1Router,
  toShippingDelay,
} from "~/utils/r1-copy-gate";

interface CatalogueItem {
  name: string;
  link: string;
  image: string;
  description: string;
  meta_description: string;
}

interface CatalogueSectionProps {
  catalogueMameFamille?: {
    title: string;
    items: CatalogueItem[];
  };
  /** Nombre max de produits affichés (SEO: éviter dilution, défaut 15) */
  maxItems?: number;
  /** Intro cross-sell générée par R1 pipeline */
  intro?: string | null;
}

// ── Badge urgence par keyword gamme ──
const URGENCY_MAP: Record<string, { label: string; color: string }> = {
  frein: { label: "Sécurité", color: "bg-red-100 text-red-700" },
  plaquette: { label: "Sécurité", color: "bg-red-100 text-red-700" },
  amortisseur: { label: "Sécurité", color: "bg-red-100 text-red-700" },
  rotule: { label: "Sécurité", color: "bg-red-100 text-red-700" },
  étrier: { label: "Sécurité", color: "bg-red-100 text-red-700" },
  bras: { label: "Sécurité", color: "bg-red-100 text-red-700" },
  filtre: { label: "Entretien", color: "bg-green-100 text-green-700" },
  huile: { label: "Entretien", color: "bg-green-100 text-green-700" },
  bougie: { label: "Entretien", color: "bg-green-100 text-green-700" },
  courroie: { label: "Entretien", color: "bg-green-100 text-green-700" },
  turbo: { label: "Panne fréquente", color: "bg-amber-100 text-amber-700" },
  démarreur: { label: "Panne fréquente", color: "bg-amber-100 text-amber-700" },
  alternateur: {
    label: "Panne fréquente",
    color: "bg-amber-100 text-amber-700",
  },
  pompe: { label: "Panne fréquente", color: "bg-amber-100 text-amber-700" },
};

function getUrgencyBadge(
  name: string,
): { label: string; color: string } | null {
  const lower = name.toLowerCase();
  for (const [keyword, badge] of Object.entries(URGENCY_MAP)) {
    if (lower.includes(keyword)) return badge;
  }
  return null;
}

// ── Micro-description fallback si pas de description DB ──
const MICRO_DESC_MAP: Record<string, string> = {
  frein: "disques, plaquettes, étriers",
  filtre: "huile, air, carburant, habitacle",
  distribution: "courroie, kit complet, galet tendeur",
  embrayage: "kit complet, butée, volant moteur",
  amortisseur: "avant, arrière, kit complet",
  suspension: "bras, rotule, silent-bloc",
  direction: "rotule, barre, crémaillère",
  turbo: "turbo complet, joints, conduits",
  refroidissement: "radiateur, pompe à eau, thermostat",
};

function getMicroDescription(name: string): string | null {
  const lower = name.toLowerCase();
  for (const [keyword, desc] of Object.entries(MICRO_DESC_MAP)) {
    if (lower.includes(keyword)) return desc;
  }
  return null;
}

// Ancres R1-safe (compatibilité & routing uniquement)
const R1_ANCHORS = [
  "Voir les références",
  "Trouver la pièce compatible",
  "Sélectionner par véhicule",
  "Voir les prix",
];

const CatalogueSection = memo(function CatalogueSection({
  catalogueMameFamille,
  maxItems = 15,
  intro,
}: CatalogueSectionProps) {
  // Use array instead of Set to avoid React hydration issues
  const [expandedDescriptions, setExpandedDescriptions] = useState<number[]>(
    [],
  );

  if (!catalogueMameFamille?.items || catalogueMameFamille.items.length === 0) {
    return null;
  }

  // 🔧 Dédupliquer les items par nom (éviter doublons de la BDD)
  const uniqueItems = catalogueMameFamille.items
    .filter(
      (item, index, self) =>
        index === self.findIndex((t) => t.name === item.name),
    )
    .slice(0, maxItems);

  const toggleDescription = (index: number, e: React.MouseEvent) => {
    e.preventDefault();
    e.stopPropagation();
    setExpandedDescriptions((prev) =>
      prev.includes(index) ? prev.filter((i) => i !== index) : [...prev, index],
    );
  };

  // Truncate description to ~120 chars
  const truncateText = (text: string, maxLength: number = 120): string => {
    if (!text || text.length <= maxLength) return text;
    return text.substring(0, maxLength).replace(/\s+\S*$/, "") + "...";
  };

  return (
    <section className="bg-white rounded-xl shadow-lg mb-6 md:mb-8 overflow-hidden">
      {/* Pas de bande sans texte : elle restait vide au-dessus des fiches. */}
      {intro?.trim() && !/^\s*[{[]/.test(intro) && (
        <div className="bg-gradient-to-r from-semantic-action to-semantic-action/90 p-4 md:p-6">
          <p className="text-white/80 text-sm mt-2">{intro}</p>
        </div>
      )}

      <div className="p-3 md:p-4">
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-3 md:gap-4">
          {uniqueItems.map((item, index) => {
            const isExpanded = expandedDescriptions.includes(index);
            // R1 : filtrer les descriptions contenant du vocabulaire diagnostic
            const safeDescription = sanitizeForR1Router(item.description);
            const hasDescription =
              safeDescription && safeDescription.length > 0;
            const displayDescription = isExpanded
              ? safeDescription
              : truncateText(safeDescription || "");
            const needsTruncation =
              hasDescription && (safeDescription?.length ?? 0) > 120;
            // Ancres neutres, en rotation
            const anchorText = R1_ANCHORS[index % R1_ANCHORS.length];
            const linkTitle = `${anchorText} - ${item.meta_description || item.name}`;

            return (
              <Link
                key={index}
                to={item.link}
                className="group bg-neutral-50 rounded-lg p-3 md:p-4 hover:bg-white hover:shadow-md border border-neutral-200 hover:border-semantic-action transition-all duration-200 hover:-translate-y-1"
                title={
                  hasR1SelectionClaim(linkTitle)
                    ? item.name
                    : toShippingDelay(linkTitle)
                }
                data-seo-link="true"
                data-link-type="catalogue-famille"
              >
                <div className="flex flex-col h-full">
                  <div className="flex items-start gap-3 mb-2">
                    <div className="relative shrink-0">
                      <img
                        src={item.image}
                        alt={`${item.name} — ${catalogueMameFamille.title}`}
                        width={80}
                        height={80}
                        className="w-16 h-16 md:w-20 md:h-20 object-contain rounded group-hover:scale-105 transition-transform duration-200"
                        loading="lazy"
                        decoding="async"
                        onError={(e) => {
                          const fallback = "/images/default-piece.svg";
                          // A failed fallback must not issue another request.
                          if (
                            e.currentTarget.getAttribute("src") !== fallback
                          ) {
                            e.currentTarget.src = fallback;
                          }
                        }}
                      />
                    </div>

                    <div className="flex-1 min-w-0">
                      <div className="flex items-center gap-1.5 mb-1">
                        <h3 className="font-semibold text-sm md:text-base text-neutral-900 group-hover:text-semantic-action transition-colors line-clamp-2 leading-tight">
                          {item.name}
                        </h3>
                        {(() => {
                          const badge = getUrgencyBadge(item.name);
                          return badge ? (
                            <span
                              className={`text-[10px] font-medium px-1.5 py-0.5 rounded-full whitespace-nowrap shrink-0 ${badge.color}`}
                            >
                              {badge.label}
                            </span>
                          ) : null;
                        })()}
                      </div>
                      {/* Micro-description fallback si pas de description DB */}
                      {!item.description &&
                        (() => {
                          const micro = getMicroDescription(item.name);
                          return micro ? (
                            <p className="text-[11px] text-neutral-500 mb-1">
                              {micro}
                            </p>
                          ) : null;
                        })()}

                      {/* Ancre SEO variée */}
                      <div className="flex items-center text-xs text-cta-700 font-medium group-hover:text-cta-800">
                        {anchorText}
                        <svg
                          className="w-3 h-3 ml-0.5 group-hover:translate-x-0.5 transition-transform"
                          fill="none"
                          stroke="currentColor"
                          viewBox="0 0 24 24"
                        >
                          <path
                            strokeLinecap="round"
                            strokeLinejoin="round"
                            strokeWidth={2}
                            d="M9 5l7 7-7 7"
                          />
                        </svg>
                      </div>
                    </div>
                  </div>

                  {/* Description SEO riche */}
                  {hasDescription && (
                    <div className="mt-auto pt-2 border-t border-neutral-100">
                      <p className="text-xs md:text-sm text-neutral-600 leading-relaxed">
                        {displayDescription}
                      </p>
                      {needsTruncation && (
                        <button
                          onClick={(e) => toggleDescription(index, e)}
                          className="inline-flex items-center min-h-6 text-xs text-cta-700 hover:text-cta-800 mt-1 font-medium"
                        >
                          {isExpanded ? "Voir moins" : "Lire plus"}
                        </button>
                      )}
                    </div>
                  )}
                </div>
              </Link>
            );
          })}
        </div>
      </div>
    </section>
  );
});

export default CatalogueSection;
