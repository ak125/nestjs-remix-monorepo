/**
 * GuideReading — haut du guide R3 : titre, accès au diagnostic, image de la
 * gamme et raccourcis vers les sections réellement présentes.
 */

import {
  Activity,
  ArrowRight,
  CalendarClock,
  ChevronDown,
  HelpCircle,
  ListChecks,
  ScanLine,
  Wrench,
} from "lucide-react";
import { useId, useState } from "react";
import { Link } from "react-router";

import { AiImageMention } from "~/components/content/AiImageMention";
import { type AiMention } from "~/types/r1-images.types";
import { ImageOptimizer } from "~/utils/image-optimizer";
import { type HeroBadge } from "./section-config";

interface GuideReadingProps {
  title: string;
  description?: string;
  /** Image du catalogue : pièce détourée, sur fond blanc */
  image?: string | null;
  /** Photo du haut de page (emplacement HERO) : remplit le cadre */
  photo?: {
    src: string;
    alt: string;
    caption?: string;
    aiMention?: AiMention;
  } | null;
  badges: HeroBadge[];
  chapters: { title: string; anchor: string; sectionType: string | null }[];
  /** Page catalogue de la pièce : lien secondaire */
  catalogueHref?: string;
}

/** Versions allégées de l'image du haut ; une adresse hors du stockage est servie telle quelle. */
export function heroImageSources(src: string) {
  if (!src.startsWith("/img/") && !src.includes("/storage/v1/object/public/"))
    return { src };
  return {
    src: ImageOptimizer.getOptimizedUrl(src, { width: 800 }),
    srcSet: ImageOptimizer.getResponsiveSrcSet(src, [480, 800, 1200]),
    sizes: "(max-width: 767px) 100vw, 640px",
  };
}

const SHORTCUTS = [
  { type: "S2", label: "Quand le prévoir", icon: CalendarClock },
  { type: "S3", label: "Choisir la pièce", icon: ScanLine },
  { type: "S4_REPOSE", label: "Suivre le remontage", icon: Wrench },
  { type: "S6", label: "Contrôler après le remontage", icon: ListChecks },
  { type: "S8", label: "Lire les réponses", icon: HelpCircle },
];

export function GuideReading({
  title,
  description,
  image,
  photo,
  badges,
  chapters,
  catalogueHref,
}: GuideReadingProps) {
  const src = photo?.src ?? image;
  const mentionId = useId();
  const [failed, setFailed] = useState(false);
  const anchorOf = (type: string) =>
    chapters.find((c) => c.sectionType === type && c.title.trim())?.anchor;
  const diagnostic = anchorOf("S2_DIAG");
  const shortcuts = SHORTCUTS.flatMap((shortcut) => {
    const anchor = anchorOf(shortcut.type);
    return anchor ? [{ ...shortcut, anchor }] : [];
  }).slice(0, 4);

  return (
    <>
      <header className="relative overflow-hidden rounded-3xl bg-gradient-to-r from-cta-300 to-cta-400 text-navy md:flex md:min-h-80">
        <div
          className={`px-5 py-6 sm:px-10 md:flex md:flex-col md:justify-center md:py-10 ${src && !failed ? "md:w-[54%]" : ""}`}
        >
          <p className="flex items-center gap-3 text-xs font-semibold uppercase tracking-widest">
            <span aria-hidden="true" className="h-0.5 w-7 bg-navy" />
            Guide pratique
          </p>
          <h1 className="mt-3 font-heading text-3xl font-extrabold leading-tight tracking-tight sm:text-4xl lg:text-5xl">
            {title}
          </h1>
          {description && (
            <p className="mt-3 max-w-md text-base leading-relaxed">
              {description}
            </p>
          )}
          {badges.length > 0 && (
            <ul className="mt-3 flex flex-wrap gap-x-4 gap-y-1 text-sm font-medium">
              {badges.map((badge) => (
                <li key={badge.label}>
                  {badge.label}&nbsp;: {badge.value}
                </li>
              ))}
            </ul>
          )}
          {(diagnostic || catalogueHref) && (
            <div className="mt-5 flex flex-wrap items-center gap-x-5 gap-y-2">
              {diagnostic && (
                <a
                  href={"#" + diagnostic}
                  className="inline-flex min-h-12 w-fit items-center gap-3 rounded-xl bg-navy px-5 font-semibold text-white transition-colors hover:bg-navy-light focus-visible:ring-2 focus-visible:ring-navy focus-visible:ring-offset-2 motion-reduce:transition-none"
                >
                  <Activity
                    aria-hidden="true"
                    className="size-5 text-cta-light"
                  />
                  Diagnostic rapide
                  <ChevronDown aria-hidden="true" className="size-4" />
                </a>
              )}
              {catalogueHref && (
                <Link
                  to={catalogueHref}
                  className="no-style inline-flex min-h-11 items-center gap-2 rounded-lg font-semibold text-navy underline underline-offset-4 hover:decoration-2 focus-visible:ring-2 focus-visible:ring-navy focus-visible:ring-offset-2"
                >
                  Voir les pièces compatibles
                  <ArrowRight aria-hidden="true" className="size-4" />
                </Link>
              )}
            </div>
          )}
        </div>
        {src && !failed && (
          <div
            className={`flex h-48 items-center justify-center sm:h-64 md:absolute md:inset-y-0 md:right-0 md:h-auto md:w-1/2 md:[clip-path:polygon(10%_0,100%_0,100%_100%,0_100%)] ${photo ? "" : "bg-white p-4 md:pl-[8%]"}`}
          >
            <img
              width="400"
              height="240"
              {...heroImageSources(src)}
              // Une image introuvable peut échouer avant l'hydratation, sans onError.
              ref={(img) => {
                if (img?.complete && img.naturalWidth === 0) setFailed(true);
              }}
              onError={() => setFailed(true)}
              alt={photo?.alt ?? ""}
              aria-describedby={photo?.aiMention ? mentionId : undefined}
              fetchPriority="high"
              className={`h-full w-full ${photo ? "object-cover" : "object-contain"}`}
            />
            {photo?.caption && (
              <p className="absolute bottom-2 right-2 rounded bg-navy/80 px-2 py-1 text-xs text-white">
                {photo.caption}
              </p>
            )}
          </div>
        )}
      </header>
      {/* Sous l'image, hors du cadre arrondi : ni recadrée, ni posée sur la photo. */}
      {photo?.aiMention && !failed && (
        <p className="mt-1.5 px-2 text-right text-xs text-neutral-600">
          <AiImageMention id={mentionId} kind={photo.aiMention} />
        </p>
      )}
      {shortcuts.length > 1 && (
        <nav
          aria-label="Accès rapides"
          className="mt-3 rounded-2xl border border-neutral-100 bg-white px-2 py-2 sm:mt-4"
        >
          <ul className="grid grid-cols-2 lg:flex lg:divide-x lg:divide-neutral-100">
            {shortcuts.map(({ type, label, icon: Icon, anchor }) => (
              <li key={type} className="lg:flex-1">
                <a
                  href={"#" + anchor}
                  className="flex min-h-11 items-center gap-2 rounded-lg px-2 py-1 text-sm font-semibold text-navy hover:bg-neutral-50 focus-visible:ring-2 focus-visible:ring-secondary lg:justify-center"
                >
                  <Icon
                    aria-hidden="true"
                    className="size-5 shrink-0 text-cta-700"
                  />
                  {label}
                </a>
              </li>
            ))}
          </ul>
        </nav>
      )}
    </>
  );
}
