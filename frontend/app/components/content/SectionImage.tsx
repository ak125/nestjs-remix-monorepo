/**
 * SectionImage — Image inline pour sections de contenu.
 *
 * Composant reutilisable qui place une image dans une section
 * avec 4 modes de placement : left (float), right (float), full, center.
 *
 * Accepte n'importe quelle URL : pg_img, Supabase Storage, static asset.
 * Utilise ResponsiveImage pour le chargement (SSR-safe, fallback, srcSet).
 *
 * Responsive : mobile (< 640px) → toutes les images passent en full-width.
 * Desktop (>= 640px) → placement configure.
 *
 * @see frontend/app/config/visual-intent.ts (getSectionImageConfig)
 * @see frontend/app/components/heroes/_hero.contract.md
 */

import { useId, useState } from "react";
import { AiImageMention } from "~/components/content/AiImageMention";
import { ResponsiveImage } from "~/components/ui/ResponsiveImage";
import {
  type ImagePlacement,
  type ImageSize,
  IMAGE_SIZES,
} from "~/config/visual-intent";
import { cn } from "~/lib/utils";
import { type AiMention } from "~/types/r1-images.types";

interface SectionImageProps {
  /** URL de l'image (pg_img, Supabase Storage, static asset) */
  src: string;
  /** Texte alternatif (obligatoire pour accessibilite) */
  alt: string;
  /** Position dans la section (desktop seulement, mobile = full-width) */
  placement: ImagePlacement;
  /** Taille : sm (160px), md (240px), lg (400px) */
  size: ImageSize;
  /** Legende optionnelle sous l'image */
  caption?: string;
  /** Mention d'IA à écrire sous l'image ; absente = aucune. */
  aiMention?: AiMention | null;
  /** Chargement immediat (pour images above-fold) */
  priority?: boolean;
  /** Une légende technique ne doit jamais décrire une photo générique de repli. */
  hideOnError?: boolean;
  /** Proportions annoncées (pleine largeur) : réserve la place avant le chargement. */
  aspectRatio?: "16:9" | "4:3";
  /** Classes CSS additionnelles */
  className?: string;
}

// Classes par placement — mobile-first: full-width par defaut, placement desktop via sm:
const PLACEMENT_CLASSES: Record<ImagePlacement, string> = {
  left: "w-full my-3 sm:float-left sm:w-auto sm:mr-4 sm:mb-3 sm:my-0",
  right: "w-full my-3 sm:float-right sm:w-auto sm:ml-4 sm:mb-3 sm:my-0",
  full: "w-full my-4",
  center: "w-full my-3 sm:w-auto sm:mx-auto sm:my-4 sm:block",
};

// Max-width par taille (desktop seulement via sm:)
const SIZE_CLASSES: Record<ImageSize, string> = {
  sm: "sm:max-w-[160px]",
  md: "sm:max-w-[240px]",
  lg: "sm:max-w-[400px]",
};

// Srcset widths pour images responsives
const SRCSET_WIDTHS = [160, 320, 480];
// Pleine largeur : jusqu'à 711 px de large (400 px de haut en 16:9), écrans denses compris
const FULL_SRCSET_WIDTHS = [480, 800, 1200, 1440];

const EXPECTED_RATIOS = { "16:9": 16 / 9, "4:3": 4 / 3 };

export function SectionImage({
  src,
  alt,
  placement,
  size,
  caption,
  aiMention,
  priority = false,
  hideOnError = false,
  aspectRatio,
  className,
}: SectionImageProps) {
  const mentionId = useId();
  const [failedSrc, setFailedSrc] = useState<string>();
  if (hideOnError && (!src || failedSrc === src)) return null;

  const widthPx = IMAGE_SIZES[size];
  const isFull = placement === "full";
  const expectedRatio =
    isFull && aspectRatio ? EXPECTED_RATIOS[aspectRatio] : undefined;

  return (
    <figure
      className={cn(
        PLACEMENT_CLASSES[placement],
        !isFull && SIZE_CLASSES[size],
        className,
      )}
    >
      <ResponsiveImage
        key={src}
        onError={hideOnError ? () => setFailedSrc(src) : undefined}
        src={src}
        alt={alt}
        aria-describedby={aiMention ? mentionId : undefined}
        className={cn(
          "rounded-lg object-contain",
          // Le cadre épouse la photo : ses coins arrondis sont ceux de l'image.
          isFull ? "mx-auto max-h-[400px] max-w-full" : "w-full",
          expectedRatio &&
            "[--photo-h:400px] w-[min(100%,calc(var(--photo-h)*var(--photo-ratio)))]",
        )}
        expectedRatio={expectedRatio}
        loading={priority ? "eager" : "lazy"}
        showPlaceholder
        fallback="/images/pieces/default.png"
        widths={isFull ? FULL_SRCSET_WIDTHS : SRCSET_WIDTHS}
        sizes={`(max-width: 640px) 100vw, ${isFull ? 720 : widthPx}px`}
      />
      {(caption || aiMention) && (
        <figcaption className="mt-1.5 text-xs text-gray-500 text-center leading-tight">
          {caption}
          {aiMention && <AiImageMention id={mentionId} kind={aiMention} />}
        </figcaption>
      )}
    </figure>
  );
}

/**
 * Wrapper qui ajoute un clearfix apres le contenu
 * quand SectionImage est en mode float (left/right).
 *
 * Usage :
 * <SectionWithImage>
 *   <SectionImage placement="left" ... />
 *   <p>Texte qui wrap autour de l'image</p>
 * </SectionWithImage>
 */
export function SectionWithImage({
  children,
  className,
}: {
  children: React.ReactNode;
  className?: string;
}) {
  return (
    <div
      className={cn(
        "after:content-[''] after:table after:clear-both",
        className,
      )}
    >
      {children}
    </div>
  );
}
