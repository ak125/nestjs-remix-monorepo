import { Fragment } from "react";
import { SECTION_LABELS } from "~/components/blog/conseil/section-config";

/** Auteur d'une photo, tel que renseigné en base (miroir de backend/src/common/utils/image-credit.util.ts). */
export interface ImageCredit {
  auteur: string;
  /** Titre de l'œuvre : sans lui, le lien porte le nom de l'auteur. */
  titre?: string;
  source: string;
  licence: string;
  lien_licence: string;
  retouchee: boolean;
  /** Où la photo s'affiche. */
  emplacements?: ImagePlace[];
}

interface ImagePlace {
  page: "gamme" | "conseils";
  /** Page gamme : emplacement de la photo ; conseils : type de section. */
  section: string;
  legende?: string;
}

/** Auteurs à citer pour les photos d'une gamme (GET /api/support/legal/photo-credits). */
export interface GammePhotoCredits {
  pgId: number;
  gamme: string;
  credits: ImageCredit[];
}

const LINK =
  "underline underline-offset-2 hover:text-navy focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-secondary";

/** Un auteur et sa licence, avec toutes ses sources. */
function groupByAuthor(credits: ImageCredit[]) {
  const groups = new Map<string, ImageCredit[]>();
  for (const credit of credits) {
    const key = `${credit.auteur} ${credit.lien_licence}`;
    const group = groups.get(key) ?? [];
    // Une même source peut servir à plusieurs photos : un seul lien.
    if (group.some(({ source }) => source === credit.source)) continue;
    groups.set(key, [...group, credit]);
  }
  return [...groups.values()];
}

const PAGES = { gamme: "page gamme", conseils: "guide" };
const PLACES: Record<ImagePlace["page"], Record<string, string>> = {
  gamme: {
    HERO: "image d'ouverture",
    // Anciens noms de HERO, comme dans r1-image-normalizer.ts.
    HERO_PRODUCT: "image d'ouverture",
    HERO_EDITORIAL: "image d'ouverture",
    TYPES: "photo des types",
    OG: "aperçu de partage",
  },
  conseils: {
    HERO: "image d'ouverture",
    ...SECTION_LABELS,
    // Même surtitre pour les deux sur la page.
    S4_DEPOSE: "démontage",
    S4_REPOSE: "remontage",
    META: "aperçu de partage",
  },
};

/** « (page gamme : image d'ouverture ; guide : remontage) », avec les surtitres de la page. */
function placesText(places: ImagePlace[] = []): string {
  const pages = (["gamme", "conseils"] as const).flatMap((page) => {
    const order = Object.keys(PLACES[page]);
    const names = places
      .filter((place) => place.page === page)
      .sort((a, b) => order.indexOf(a.section) - order.indexOf(b.section))
      .flatMap(({ section, legende }) => {
        const name = PLACES[page][section];
        if (!name) return [];
        return legende
          ? `${name} «\u{a0}${legende.replace(/\.$/, "")}\u{a0}»`
          : name;
      });
    if (names.length === 0) return [];
    return `${PAGES[page]}\u{a0}: ${[...new Set(names)].join(", ")}`;
  });
  return pages.length > 0 ? ` (${pages.join("\u{a0}; ")})` : "";
}

/** Chaque titre renvoie à sa source ; sans titre, l'auteur, ou un lien numéroté par source. */
function Author({ sources }: { sources: ImageCredit[] }) {
  const { auteur, source, titre, emplacements } = sources[0];
  if (sources.length === 1 && !titre)
    return (
      <>
        <a href={source} className={LINK}>
          {auteur}
        </a>
        {placesText(emplacements)}
      </>
    );
  const untitled = sources.filter(({ titre }) => !titre);
  return (
    <>
      {auteur}
      {sources.map(
        ({ source, titre, emplacements }) =>
          titre && (
            <Fragment key={source}>
              , «&nbsp;
              <a href={source} className={LINK}>
                {titre}
              </a>
              &nbsp;»{placesText(emplacements)}
            </Fragment>
          ),
      )}
      {untitled.length > 0 &&
        (untitled.length > 1 ? ", sources " : ", source ")}
      {untitled.map(({ source, emplacements }, rank) => (
        <span key={source}>
          {rank > 0 && ", "}
          <a
            href={source}
            className={LINK}
            aria-label={`${auteur}, source ${rank + 1}`}
          >
            {rank + 1}
          </a>
          {placesText(emplacements)}
        </span>
      ))}
    </>
  );
}

/** `rel="license"` affirme la licence exacte : seulement vers son texte, pas vers une page d'aide. */
function License({ credit }: { credit: ImageCredit }) {
  const isLicenseText =
    /^https:\/\/creativecommons\.org\/(?:licenses|publicdomain)\//.test(
      credit.lien_licence,
    );
  return (
    <a
      href={credit.lien_licence}
      rel={isLicenseText ? "license" : undefined}
      className={LINK}
    >
      {credit.licence}
    </a>
  );
}

const isVideo = ({ source }: ImageCredit) =>
  /^https:\/\/(?:www\.|m\.)?(?:youtube\.com|youtu\.be)\//.test(source);

/** Une phrase par licence : les auteurs, puis ce que la licence impose de dire. */
function Sentences({ credits }: { credits: ImageCredit[] }) {
  const groups = new Map<string, ImageCredit[]>();
  // Les images de vidéos d'abord, sous leur propre nom.
  for (const credit of [
    ...credits.filter(isVideo),
    ...credits.filter((credit) => !isVideo(credit)),
  ]) {
    const key = `${isVideo(credit)} ${credit.lien_licence}`;
    groups.set(key, [...(groups.get(key) ?? []), credit]);
  }
  return [...groups.entries()].map(([key, group]) => {
    const [first] = group;
    const authors = groupByAuthor(group);
    const photos = authors.flat().length;
    const shareAlike = first.retouchee && /\/by-sa\//i.test(first.lien_licence);
    return (
      <Fragment key={key}>
        {" "}
        {isVideo(first) && (
          <>
            Extraits vidéo {first.retouchee ? "retouchés" : "sans retouche"},
            YouTube (<License credit={first} />
            )&nbsp;:{" "}
          </>
        )}
        {authors.map((sources, index) => (
          <Fragment key={sources[0].auteur}>
            {index > 0 && "\u{a0}; "}
            <Author sources={sources} />
          </Fragment>
        ))}
        {!isVideo(first) && (
          <>
            {" "}
            (<License credit={first} />)
          </>
        )}
        {shareAlike &&
          `, ${photos > 1 ? "publiées" : "publiée"} sous la même licence`}
        .
      </Fragment>
    );
  });
}

/**
 * Crédit des photos affichées sur la page. Rien à citer : rien.
 * Photos retouchées et photos sans retouche ne sont jamais dans la même phrase.
 */
export function ImageCredits({
  credits = [],
  className = "",
}: {
  credits?: ImageCredit[];
  className?: string;
}) {
  if (credits.length === 0) return null;
  const retouched = credits.filter((credit) => credit.retouchee);
  const untouched = credits.filter((credit) => !credit.retouchee);
  return (
    <div className={`text-xs leading-relaxed text-neutral-600 ${className}`}>
      {retouched.length > 0 && (
        <p>
          Photos retouchées.
          <Sentences credits={retouched} />
        </p>
      )}
      {untouched.length > 0 && (
        <p>
          Photos sans retouche.
          <Sentences credits={untouched} />
        </p>
      )}
    </div>
  );
}
