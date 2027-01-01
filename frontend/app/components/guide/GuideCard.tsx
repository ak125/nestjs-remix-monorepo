/**
 * GuideCard — Primitive base for all Guide section components.
 * Provides the shared shell: header (label + h2) + body + optional sources badge.
 *
 * Deux apparences :
 *  - sans `tone` : en-tête en dégradé et icône choisis par l'appelant (guides d'achat R6) ;
 *  - `tone="navy"` : page conseil R3, en-tête uni avec le rang de la section,
 *    son surtitre et une action facultative à droite.
 */

import { type LucideIcon, FileText } from "lucide-react";
import { type ReactNode } from "react";
import {
  type GammeConseilImage,
  slugifyTitle,
} from "~/components/blog/conseil/section-config";
import { SectionImage } from "~/components/content/SectionImage";

interface GuideCardBaseProps {
  title: string;
  anchor?: string;
  bodyBg?: string;
  subHeader?: ReactNode;
  sources?: string[];
  children: ReactNode;
}

interface GuideCardGradientProps extends GuideCardBaseProps {
  tone?: undefined;
  icon: LucideIcon;
  label: string;
  gradient: string;
  border: string;
  labelColor?: string;
  shadow?: "md" | "lg" | "xl";
}

interface GuideCardToneProps extends GuideCardBaseProps {
  tone: "navy";
  label?: string;
  number?: number;
  action?: ReactNode;
  /** Image approuvée de la section, dans la carte, sous le texte */
  image?: GammeConseilImage | null;
  moreImages?: GammeConseilImage[];
}

type GuideCardProps = GuideCardGradientProps | GuideCardToneProps;

export function GuideCard(props: GuideCardProps) {
  const { title, anchor, label, subHeader, sources, children } = props;
  const bodyBg = props.bodyBg ?? "bg-white";
  const id = anchor ?? slugifyTitle(title);

  if (props.tone) {
    // Plusieurs photos : même hauteur dans la rangée, entières, donc de largeurs différentes ;
    // une par ligne sur téléphone. La hauteur suit la largeur de la carte (cqw) : deux photos
    // jusqu'à 3:2 tiennent côte à côte, et leur place est réservée avant le chargement.
    const photos = [props.image, ...(props.moreImages ?? [])].filter(
      (image) => !!image,
    );
    return (
      <section
        id={id}
        className="mb-4 scroll-mt-24 overflow-hidden rounded-2xl border border-neutral-100 bg-white sm:mb-6"
      >
        <div className="flex items-center gap-3 bg-navy px-4 py-4 text-white sm:gap-4 sm:px-8">
          {props.number && (
            <span
              aria-hidden="true"
              className="flex size-9 shrink-0 items-center justify-center rounded-lg bg-white/15 font-mono text-sm"
            >
              {String(props.number).padStart(2, "0")}
            </span>
          )}
          <div className="min-w-0 flex-1">
            {label && label !== title && (
              <p className="mb-0.5 text-xs font-medium uppercase tracking-widest text-white/75">
                {label}
              </p>
            )}
            <h2 className="font-heading text-xl font-bold leading-tight first-letter:uppercase sm:text-2xl">
              {title}
            </h2>
          </div>
          {props.action}
        </div>
        {subHeader}
        <div className={`${bodyBg} px-4 py-5 sm:px-8 sm:py-7`}>
          {children}
          {photos.length > 0 && (
            <div
              className={`mt-6 grid items-start gap-4${photos.length > 1 ? " @container sm:flex sm:flex-wrap sm:justify-center sm:[&_img]:h-[32cqw] sm:[&_img]:w-auto sm:[&_img]:max-w-none" : ""}`}
            >
              {photos.map((image) => (
                <SectionImage
                  key={image.src}
                  hideOnError
                  src={image.src}
                  alt={image.alt}
                  caption={image.caption}
                  aiMention={image.aiMention}
                  aspectRatio={image.aspectRatio}
                  placement="full"
                  size="lg"
                  priority={image.loading === "eager"}
                  className={
                    photos.length > 1
                      ? "my-0 sm:w-min sm:min-w-[32cqw]"
                      : "my-0"
                  }
                />
              ))}
            </div>
          )}
        </div>
      </section>
    );
  }

  const Icon = props.icon;
  return (
    <div id={id} className="mb-8">
      <div
        className={`rounded-xl border-2 ${props.border} overflow-hidden shadow-${props.shadow ?? "lg"}`}
      >
        <div
          className={`flex items-center gap-3 px-5 py-4 bg-gradient-to-r ${props.gradient} text-white`}
        >
          <div className="p-1.5 bg-white/20 rounded-lg">
            <Icon className="w-6 h-6" />
          </div>
          <div>
            {label && (
              <div
                className={`text-xs font-semibold uppercase tracking-widest ${props.labelColor ?? "text-white/70"} mb-0.5`}
              >
                {label}
              </div>
            )}
            <h2 className="text-xl font-bold leading-tight">{title}</h2>
          </div>
        </div>
        {subHeader}
        <div className={`${bodyBg} px-6 py-5`}>{children}</div>
        {sources && sources.length > 0 && (
          <div className="px-6 pb-4 -mt-2">
            <div className="pt-2 border-t border-gray-100 flex items-center gap-1.5 text-xs text-gray-400">
              <FileText className="w-3 h-3" />
              Sources&nbsp;: {sources.join(" · ")}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
