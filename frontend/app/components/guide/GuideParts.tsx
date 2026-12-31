/**
 * GuideParts — Dedicated S7 "Pièces complémentaires" component.
 * Une carte par pièce ; si la fiche explique pourquoi la contrôler, une ligne
 * par pièce avec cette explication. Le texte autour de la liste est conservé.
 */

import { ArrowRight, ArrowUpRight, Package } from "lucide-react";
import { Link } from "react-router";
import {
  parsePartGroups,
  type PartLine,
} from "~/components/blog/conseil/section-blocks";
import { type GammeConseil } from "~/components/blog/conseil/section-config";
import { buildGammeUrl } from "~/utils/url-builder.utils";
import {
  IconBadge,
  ItemProse,
  ITEM_TITLE,
  Notice,
  Prose,
  sectionCard,
  topicIcon,
} from "./GuideBlocks";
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

/** Noms seuls : une carte par pièce. */
function PartCards({ parts }: { parts: PartLine[] }) {
  return (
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
  );
}

/** Pièces expliquées : une ligne par pièce, dans l'ordre de la fiche. */
function PartRows({ parts }: { parts: PartLine[] }) {
  return (
    <ul className="divide-y divide-neutral-100 rounded-xl border border-neutral-100 bg-white px-4">
      {parts.map((part, index) => (
        <li key={index} className="flex gap-3 py-4">
          <IconBadge icon={topicIcon(part.name, Package)} />
          <div className="min-w-0 flex-1">
            {part.name && (
              <p className={`${ITEM_TITLE} first-letter:uppercase`}>
                {part.href ? (
                  <Link
                    to={part.href}
                    prefetch="intent"
                    className="inline-block min-h-6 text-secondary underline underline-offset-2 first-letter:uppercase hover:text-navy"
                  >
                    {part.name}
                  </Link>
                ) : (
                  part.name
                )}
              </p>
            )}
            {part.hint && (
              <p className="text-sm font-semibold text-neutral-600 first-letter:uppercase">
                {part.hint}
              </p>
            )}
            {part.html && <ItemProse html={part.html} />}
          </div>
        </li>
      ))}
    </ul>
  );
}

export function GuideParts({
  section,
  pgAlias,
  pgId,
  showCatalogue = true,
}: GuidePartsProps) {
  const { warning, groups, after } = parsePartGroups(section.content);
  const gammeUrl = buildGammeUrl(pgAlias, pgId);

  return (
    <GuideCard {...sectionCard(section)}>
      {warning && (
        <div className="mb-4">
          <Notice html={warning} />
        </div>
      )}
      {groups.length > 0 ? (
        <div className="space-y-4">
          {groups.map(({ before, parts }, index) => (
            <div key={index} className="space-y-4">
              <Prose html={before} />
              {parts.some((part) => part.html || part.hint || !part.name) ? (
                <PartRows parts={parts} />
              ) : (
                <PartCards parts={parts} />
              )}
            </div>
          ))}
          <Prose html={after} />
        </div>
      ) : warning ? null : (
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
