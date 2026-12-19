import { stripHtmlForMeta } from "./seo-clean.utils";

// Garder les résumés rédigés. Le texte standard répète la même consigne
// sur toutes les pièces, alors que le premier paragraphe en décrit le rôle.
export function guideExcerpt(excerpt: string, content?: string) {
  if (
    !excerpt?.startsWith("Guide d'achat ") ||
    !excerpt.endsWith(
      ". Identifier, commander et vérifier la bonne pièce pour votre véhicule.",
    )
  )
    return excerpt;
  const intro =
    typeof content === "string" ? content.match(/<p>(.*?)<\/p>/is)?.[1] : null;
  if (!intro) return "";
  const text = stripHtmlForMeta(intro, 240);
  const first = text.match(/^.*?[.!?](?=\s)/s)?.[0] ?? text;
  const subject = excerpt
    .slice("Guide d'achat ".length)
    .split(". Identifier,")[0];
  const prefix = subject + " : ";
  if (!first.startsWith(prefix)) return first;
  const description = first.slice(prefix.length);
  return description.charAt(0).toUpperCase() + description.slice(1);
}

// La base conserve le texte d'origine. Seuls les gabarits datés connus sont
// concernés. Ne jamais supprimer une année de véhicule ni un titre rédigé.
const adviceSuffix = /\s*:\s*guide complet \[2026\]$/iu;
const guideSuffix = /\s*:\s*(?:guide d['’])?achat(?: complet)? \[2026\]$/iu;

// Libellés relus sur les titres sources, par formulation exacte. Une nouvelle
// rédaction en amont prime toujours sur ces anciennes formulations.
const wording = new Map([
  [
    "Symptômes support moteur et boîte vitesse hs",
    "Quels symptômes indiquent un support moteur ou de boîte usé ?",
  ],
  [
    "Symptômes butée d'embrayage hs",
    "Comment reconnaître une butée d’embrayage usée ?",
  ],
  [
    "Symptômes du boîtier papillon défectueux",
    "Quels signes indiquent un défaut du boîtier papillon ?",
  ],
  [
    "Changement du câble d'embrayage hs",
    "Remplacer un câble d’embrayage défectueux",
  ],
  [
    "Changer un kit d'embrayage et volant moteur",
    "Remplacer le kit d’embrayage et le volant moteur",
  ],
  [
    "Changer un galet tendeur d'accessoires",
    "Comment changer le galet tendeur de la courroie d’accessoires ?",
  ],
  ["Changer un disque de frein", "Remplacement d’un disque de frein"],
  ["Changer votre alternateur", "Comment changer un alternateur ?"],
  [
    "Changer votre filtre de boîte auto",
    "Changer le filtre d’une boîte automatique",
  ],
  [
    "Abs, asr, esp : système de freinage et de sécurité automobile",
    "Freinage et sécurité automobile avec l’ABS, l’ASR et l’ESP",
  ],
  [
    "Système ABS : Agrégat de freinage (Bloc-hydraulique ABS)",
    "Le bloc hydraulique du système ABS",
  ],
  ["Quand changer vos amortisseurs", "Quand changer les amortisseurs ?"],
]);

const guideLabels = new Map([
  ["Alternateur", "Quel alternateur choisir pour sa voiture ?"],
  ["Poulie d'alternateur", "Choisir une poulie d’alternateur"],
  ["Kit d'embrayage", "Choisir un kit d’embrayage adapté à sa voiture"],
  ["Filtre à huile", "Quel filtre à huile choisir ?"],
  ["Support moteur", "Quel support moteur choisir ?"],
  ["Injecteur", "Quel injecteur convient à votre moteur ?"],
  ["Boîtier papillon", "Comment choisir un boîtier papillon ?"],
]);
export function blogTitle(title: string, type: "advice" | "guide") {
  if (
    type === "guide" &&
    title ===
      "Guide achat de pièce auto:pièces de rechange, pièces d’origine, pièces équipementier"
  )
    return "Pièce d’origine ou d’équipementier, que choisir ?";
  const base = title
    .replace(type === "advice" ? adviceSuffix : guideSuffix, "")
    .trim();
  if (!base || base === title.trim()) return title;
  // La rubrique et les badges donnent déjà le contexte d'achat.
  if (type === "guide") return guideLabels.get(base.replace(/’/g, "'")) ?? base;
  return wording.get(base) ?? base;
}

// Formulations exactes observées dans les réponses R3 et R6. Une modification
// éditoriale ultérieure de la source désactive automatiquement la substitution.
const detailTitles = {
  advice: new Map([
    [
      "Alternateur : Guide Symptomes Choix et Remplacement",
      "Comment reconnaître et remplacer un alternateur défectueux ?",
    ],
    [
      "Injecteur : Guide Symptomes Choix et Remplacement",
      "Comment reconnaître et remplacer un injecteur défectueux ?",
    ],
    [
      "Cremaillere de direction : role, choix et remplacement",
      "À quoi sert la crémaillère de direction et quand la remplacer ?",
    ],
    [
      "Arbre a came : symptomes, remplacement et prix | Guide",
      "Quand remplacer un arbre à cames usé ?",
    ],
    [
      "Butée d embrayage : symptômes",
      "Quels sont les symptômes d’une butée d’embrayage usée ?",
    ],
    [
      "Boîtier préchauffage diesel : symptômes",
      "Comment reconnaître un boîtier de préchauffage défectueux ?",
    ],
    [
      "Cable de frein a main : symptomes",
      "Comment reconnaître un câble de frein à main usé ?",
    ],
    [
      "Compresseur clim : symptomes, remplacement, OE ou adaptable",
      "Quand remplacer le compresseur de climatisation ?",
    ],
    [
      "Etrier de frein grippe : symptomes, reparation, prix",
      "Comment reconnaître et réparer un étrier de frein grippé ?",
    ],
    [
      "Galet Tendeur Courroie : Guide Symptomes et Choix",
      "Comment changer le galet tendeur de la courroie d’accessoires ?",
    ],
    [
      "Bobine d allumage : rate moteur, diagnostic et remplacement",
      "Ratés moteur et remplacement de la bobine d’allumage",
    ],
    [
      "Rotule de direction : symptomes, diagnostic et remplacement",
      "Comment reconnaître et remplacer une rotule de direction usée ?",
    ],
    [
      "Support moteur HS : bruits, vibrations et remplacement [Guide complet]",
      "Quels bruits et vibrations indiquent un support moteur usé ?",
    ],
    [
      "Bougie de prechauffage : symptomes",
      "Quels signes indiquent une bougie de préchauffage défectueuse ?",
    ],
  ]),
  guide: new Map([
    [
      "Comment choisir son alternateur ? Guide achat | AutoMecanik",
      "Quel alternateur choisir pour sa voiture ?",
    ],
    [
      "Choisir son boitier papillon : guide achat | AutoMecanik",
      "Comment choisir un boîtier papillon ?",
    ],
    [
      "Bien choisir injecteur : guide achat | AutoMecanik",
      "Quel injecteur convient à votre moteur ?",
    ],
    [
      "Bien choisir kit d'embrayage : guide achat | AutoMecanik",
      "Choisir un kit d’embrayage adapté à sa voiture",
    ],
    [
      "Choisir son support moteur : guide achat | AutoMecanik",
      "Quel support moteur choisir ?",
    ],
  ]),
};

export function blogPageTitle(title: string, type: "advice" | "guide") {
  const reviewed = detailTitles[type].get(title);
  if (reviewed) return reviewed;
  const label = blogTitle(title, type);
  if (
    type !== "guide" ||
    label === title ||
    !guideSuffix.test(title) ||
    guideLabels.has(title.replace(guideSuffix, "").trim().replace(/’/g, "'"))
  )
    return label;
  return label + " – Conseils d’achat";
}
