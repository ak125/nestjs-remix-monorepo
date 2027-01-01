/**
 * R1SlotImage — Composant image responsive pour les slots R1.
 * Utilise ImageOptimizer (même pipeline AVIF/WebP que tout le site).
 */
import { useId, useState } from "react";
import { AiImageMention } from "~/components/content/AiImageMention";
import { type AiMention } from "~/types/r1-images.types";
import { ImageOptimizer } from "~/utils/image-optimizer";

// Classes statiques — Tailwind JIT les détecte au build
const ASPECT_CLASSES: Record<string, string> = {
  "4:3": "aspect-[4/3]",
  "4/3": "aspect-[4/3]",
  "16:9": "aspect-[16/9]",
  "16/9": "aspect-[16/9]",
  "1200:630": "aspect-[1200/630]",
  "1200/630": "aspect-[1200/630]",
};

interface R1SlotImageProps {
  path: string;
  alt: string;
  caption?: string | null;
  /** Mention d'IA à écrire sous l'image ; absente = aucune. */
  aiMention?: AiMention | null;
  /** Fallback alt si alt est vide : caption → fallbackAlt → "Image" */
  fallbackAlt?: string;
  aspect?: string;
  className?: string;
  loading?: "lazy" | "eager";
  widths?: number[];
  quality?: number;
  sizes?: string;
}

export function R1SlotImage({
  path,
  alt,
  caption,
  aiMention,
  fallbackAlt,
  aspect = "4/3",
  className = "",
  loading = "lazy",
  widths = [400, 640],
  quality = 85,
  sizes = "(max-width: 640px) 100vw, 640px",
}: R1SlotImageProps) {
  const mentionId = useId();
  const [failedPath, setFailedPath] = useState<string>();

  if (!path || failedPath === path) return null;

  // Fallback alt chain: alt → caption → fallbackAlt → "Image"
  const resolvedAlt = alt || caption || fallbackAlt || "Image";

  const imgSet = ImageOptimizer.getPictureImageSet(path, {
    widths,
    quality,
    sizes,
  });

  const aspectClass = ASPECT_CLASSES[aspect] ?? "aspect-[4/3]";

  return (
    <figure className={className}>
      <picture>
        <source srcSet={imgSet.avifSrcSet} sizes={sizes} type="image/avif" />
        <source srcSet={imgSet.webpSrcSet} sizes={sizes} type="image/webp" />
        <img
          ref={(image) => {
            // Une réponse en erreur peut précéder l’hydratation et donc onError.
            if (image?.complete && image.naturalWidth === 0)
              setFailedPath(path);
          }}
          src={imgSet.fallbackSrc}
          alt={resolvedAlt}
          aria-describedby={aiMention ? mentionId : undefined}
          loading={loading}
          decoding="async"
          onError={() => setFailedPath(path)}
          className={`w-full rounded-xl object-contain ${aspectClass}`}
        />
      </picture>
      {(caption || aiMention) && (
        <figcaption className="text-xs text-neutral-600 mt-1.5 text-center">
          {caption}
          {aiMention && <AiImageMention id={mentionId} kind={aiMention} />}
        </figcaption>
      )}
    </figure>
  );
}
