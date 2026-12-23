import { createHash } from "node:crypto";
import entries from "./blog-editorial.json";
import { blogTitle } from "./blog-title";

type Section = keyof typeof entries;
type Review = {
  source: string;
  revision: string;
  title: string;
  description: string;
  missingPhoto?: string;
};
const reviewed: Record<Section, Record<string, Review>> = entries;
function lookup(section: Section, alias: string | null | undefined) {
  const table = reviewed[section];
  return alias && Object.prototype.hasOwnProperty.call(table, alias)
    ? table[alias]
    : undefined;
}

export function cardCopy(
  section: Section,
  alias: string | null | undefined,
  title: string,
) {
  const item = lookup(section, alias);
  return item && item.source === title
    ? { title: item.title, excerpt: item.description }
    : { title: blogTitle(title, section) };
}

const catalog = "/img/uploads/articles/gammes-produits/catalogue/";
const otherPhotos: Record<string, string> = {
  "verin-de-coffre": "verin-de-hayon",
  "phares-antibrouillard": "projecteur-antibrouillard",
};

// Médias vérifiés par gamme le 15/12/2026. Le fichier produit est
// un exemple de la famille, pas une preuve de compatibilité.
const productPhotos: Record<string, { obsolete: string; src: string }> = {
  "verin-vitre-arriere": {
    obsolete: "verin-vitre-arriere.webp",
    src: "/img/rack-images/350/ADA105825_1.JPG",
  },
  "trepied-arbre-de-commande": {
    obsolete: "trepied-arbre-de-commande.webp",
    src: "/img/uploads/articles/gammes-produits/catalogue/tripode.webp",
  },
  "serrure-de-porte": {
    obsolete: "serrure-de-porte.webp",
    src: "/img/rack-images/101/17016_1.JPG",
  },
  "joint-de-boite-vitesse": {
    obsolete: "joint-boite-automatique.webp",
    src: "/img/rack-images/10/061011.JPG",
  },
  "kit-de-butee-de-suspension": {
    obsolete: "kit-butee-suspension.webp",
    src: "/img/rack-images/101/14116_1.JPG",
  },
  "kit-de-poussoir-culbuteur": {
    obsolete: "kit-poussoir-de-culbuteur.webp",
    src: "/img/rack-images/101/177551_1.JPG",
  },
  "interrupteur-verrouilage-des-portes": {
    obsolete: "no.webp",
    src: "/img/rack-images/101/46501_1.JPG",
  },
  "guide-d-embrayage": {
    obsolete: "guide-d-embrayage.webp",
    src: "/img/rack-images/260/5950011.JPG",
  },
  "capteur-de-pression-turbo": {
    obsolete: "capteur-de-pression-turbo.webp",
    src: "/img/rack-images/440/T827A01A.JPG",
  },
  "capteur-pression-et-temperature-d-huile": {
    obsolete: "capteur-pression-temperature-huile.webp",
    src: "/img/rack-images/101/08662_1.JPG",
  },
  "capteur-impulsion": {
    obsolete: "capteur-impulsion.webp",
    src: "/img/rack-images/215/CS0320.JPG",
  },
  "bague-d-etancheite-cardan": {
    obsolete: "bague-d-etancheite-cardan.webp",
    src: "/img/rack-images/140/82019150_001.JPG",
  },
  "palier-d-arbre-de-transmission": {
    obsolete: "palier-central-d-arbre-de-transmission.webp",
    src: "/img/rack-images/101/02011_1.JPG",
  },
  batterie: {
    obsolete: "batterie.webp",
    src: "/img/rack-images/440/U540L03BA.JPG",
  },
};

// Seules les anciennes adresses vérifiées sont remplacées. Une photo plus
// récente ou un visuel éditorial reste prioritaire.
export function guidePhoto(alias: string, src: string | null | undefined) {
  const file = lookup("guide", alias)?.missingPhoto;
  if (file && src === catalog + file) return catalog + alias + ".webp";
  const photo = Object.prototype.hasOwnProperty.call(productPhotos, alias)
    ? productPhotos[alias]
    : undefined;
  if (photo && (!src || src === catalog + photo.obsolete)) return photo.src;
  const other = otherPhotos[alias];
  if (other && src === catalog + alias + ".webp")
    return catalog + other + ".webp";
  return src === catalog + "no.webp" ? null : (src ?? null);
}

type BlogPage = {
  pg_alias: string;
  title: string;
  metaTitle?: string | null;
  metaDescription?: string | null;
  featuredImage?: string | null;
};
// Le titre de pièce sert aussi dans les phrases du guide. Garder ce nom
// court et donner au H1 son propre champ. Toute révision de la source
// (titre, titre SEO ou description) désactive la proposition correspondante.
export function editorialPage<T extends BlogPage>(section: Section, page: T) {
  const item = lookup(section, page.pg_alias);
  const match =
    item &&
    createHash("sha256")
      .update([page.title, page.metaTitle, page.metaDescription].join("\n"))
      .digest("hex")
      .slice(0, 24) === item.revision;
  const image =
    section === "guide"
      ? guidePhoto(page.pg_alias, page.featuredImage)
      : page.featuredImage;
  return {
    ...page,
    ...(section === "guide" ? { featuredImage: image } : {}),
    heading: match ? item.title : page.title,
    // L’alias du guide n’est une destination de conseil que si ce conseil
    // figure lui aussi dans le répertoire vérifié.
    adviceTitle:
      section === "guide" ? lookup("advice", page.pg_alias)?.title : undefined,
    ...(match
      ? {
          metaTitle: item.title,
          metaDescription: item.description,
          ...(section === "guide"
            ? { heroSubtitle: item.description }
            : { excerpt: item.description }),
        }
      : {}),
  };
}
