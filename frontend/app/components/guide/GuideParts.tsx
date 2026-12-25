/**
 * GuideParts — Dedicated S7 "Pièces complémentaires" component.
 * Parses the parts list from HTML and renders as visual link cards.
 */

import { ArrowRight, ArrowUpRight, Package } from "lucide-react";
import { Link } from "react-router";
import { parseParts } from "~/components/blog/conseil/section-blocks";
import { type GammeConseil } from "~/components/blog/conseil/section-config";
import { buildGammeUrl } from "~/utils/url-builder.utils";
import { IconBadge, sectionCard, topicIcon } from "./GuideBlocks";
import { GuideCard } from "./GuideCard";

interface GuidePartsProps {
  section: GammeConseil;
  pgAlias?: string;
  pgId?: number;
  showCatalogue?: boolean;
}

const PART_CARD =
  "flex h-full min-h-16 items-center gap-3 rounded-xl border border-neutral-100 bg-white px-4 py-3";

function PartLabel({ name }: { name: string }) {
  return (
    <>
      <IconBadge icon={topicIcon(name, Package)} />
      <span className="flex-1 font-heading font-bold text-navy first-letter:uppercase">
        {name}
      </span>
    </>
  );
}

export function GuideParts({
  section,
  pgAlias,
  pgId,
  showCatalogue = true,
}: GuidePartsProps) {
  const parts = parseParts(section.content);
  const gammeUrl = buildGammeUrl(pgAlias, pgId);

  return (
    <GuideCard {...sectionCard(section)}>
      {parts.length > 0 ? (
        <ul className="grid gap-3 sm:grid-cols-2 xl:grid-cols-3">
          {parts.map((part) => (
            <li key={part.href ?? `name:${part.name}`}>
              {part.href ? (
                <Link
                  to={part.href}
                  prefetch="intent"
                  className={`group ${PART_CARD} no-underline transition-colors hover:border-secondary hover:bg-navy-50 focus-visible:ring-2 focus-visible:ring-secondary motion-reduce:transition-none`}
                >
                  <PartLabel name={part.name} />
                  <ArrowUpRight
                    aria-hidden="true"
                    className="size-4 shrink-0 text-secondary"
                  />
                </Link>
              ) : (
                <div className={PART_CARD}>
                  <PartLabel name={part.name} />
                </div>
              )}
            </li>
          ))}
        </ul>
      ) : (
        <p className="text-neutral-600">
          {section.content.trim()
            ? "Les références associées restent à vérifier pour votre véhicule."
            : "Aucune pièce complémentaire répertoriée."}
        </p>
      )}
      {showCatalogue && gammeUrl && (
        <div className="mt-4 pt-3 border-t border-neutral-200">
          <Link
            to={gammeUrl}
            prefetch="intent"
            className="inline-flex min-h-11 items-center gap-1.5 text-sm text-cta-700 hover:text-cta-800 font-medium underline underline-offset-2 transition-colors motion-reduce:transition-none"
          >
            Voir toutes les pièces compatibles
            <ArrowRight className="w-4 h-4" />
          </Link>
        </div>
      )}
    </GuideCard>
  );
}
