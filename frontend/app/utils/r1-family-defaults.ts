/**
 * R1 family-aware defaults — differentiated fallbacks per automotive family.
 * Eliminates thin/duplicate content across 221 gammes.
 */

import { elidePieceName, lowerPieceName } from "~/lib/seo-utils";

export type FamilyKey =
  | "freinage"
  | "moteur"
  | "suspension"
  | "transmission"
  | "electrique"
  | "climatisation"
  | "generic";

const FAMILY_MARKERS: Record<Exclude<FamilyKey, "generic">, string[]> = {
  freinage: ["frein", "disque", "plaquette", "etrier", "abs", "tambour"],
  moteur: [
    "moteur",
    "injecteur",
    "distribution",
    "lubrification",
    "turbo",
    "joint de culasse",
    "filtre a huile",
    "pompe a huile",
  ],
  suspension: [
    "suspension",
    "amortisseur",
    "coupelle",
    "ressort",
    "barre stabilisatrice",
    "rotule",
    "bras de suspension",
    "silent bloc",
  ],
  transmission: [
    "embrayage",
    "cardan",
    "boite",
    "transmission",
    "volant moteur",
    "soufflet",
  ],
  electrique: [
    "alternateur",
    "batterie",
    "demarreur",
    "electrique",
    "bougie",
    "bobine",
  ],
  climatisation: [
    "climatisation",
    "compresseur",
    "condenseur",
    "evaporateur",
    "filtre d'habitacle",
    "filtre habitacle",
  ],
};

/** Normalize string for family matching (strip accents, lowercase). */
function norm(s: string): string {
  return s
    .toLowerCase()
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "");
}

/** Infer automotive family from gamme name + famille name. */
export function inferFamilyKey(
  gammeName: string,
  familleName?: string,
): FamilyKey {
  const haystack = norm(`${gammeName} ${familleName || ""}`);
  for (const [family, markers] of Object.entries(FAMILY_MARKERS)) {
    if (markers.some((m) => haystack.includes(norm(m)))) {
      return family as FamilyKey;
    }
  }
  return "generic";
}

/**
 * Pièces, par nom exact, qui affichent le conseil de leur famille. Une pièce
 * absente n'en a aucun : trouver un mot dans son nom ou sa famille ne suffit
 * pas (« frein » donnait un conseil de disque au tambour).
 */
const FAMILY_ADVICE_GAMMES: Record<Exclude<FamilyKey, "generic">, string[]> = {
  freinage: [
    "disque d'embrayage",
    "disque de frein",
    "etrier de frein",
    "kit de freins arriere",
    "plaquette de frein",
    "temoin d'usure",
    "vis de disque",
  ],
  moteur: [
    "arbre a came",
    "bague d'etancheite boite automatique",
    "bagues d'etancheite moteur",
    "bouchon de vidange",
    "capteur de pression turbo",
    "capteur niveau d'huile moteur",
    "carter d'huile",
    "chaine de distribution",
    "courroie de distribution",
    "culbuteur",
    "filtre a huile",
    "gaine de turbo",
    "galet enrouleur de courroie de distribution",
    "galet tendeur de courroie de distribution",
    "injecteur",
    "intercooler",
    "jauge de niveau d'huile",
    "joint carter de distribution",
    "joint chemise de cylindre",
    "joint d'injecteur",
    "joint de boite vitesse",
    "joint de cache culbuteurs",
    "joint de carter d'huile",
    "joint de collecteur",
    "joint de culasse",
    "joint de turbo",
    "joint tige de soupape",
    "kit de chaine de distribution",
    "kit de distribution",
    "maillon de chaine chaine de distribution",
    "moteur electrique de ventilateur",
    "pochette joints moteur",
    "pompe a huile",
    "poussoir de soupape",
    "radiateur d'huile",
    "soupape d'admission",
    "soupape d'echappement",
    "support de boite vitesse",
    "support moteur",
    "turbo",
    "valve de turbo",
    "volant moteur",
  ],
  suspension: [
    "amortisseur",
    "barre stabilisatrice",
    "biellette de barre stabilisatrice",
    "bras de suspension",
    "butee elastique d'amortisseur",
    "kit de butee de suspension",
    "ressort de suspension",
    "sphere de suspension",
  ],
  transmission: [
    "butee d'embrayage",
    "fourchette d'embrayage",
    "guide d'embrayage",
    "kit d'embrayage",
    "mecanisme d'embrayage",
  ],
  electrique: [
    "alternateur",
    "bobine d'allumage",
    "bougie de prechauffage",
    "contacteur demarreur",
    "demarreur",
  ],
  climatisation: [
    "bouteille deshydratante",
    "capteur temperature de climatisation",
    "compresseur de climatisation",
    "condenseur de climatisation",
    "conduite de climatisation",
    "detendeur de climatisation",
    "evaporateur de climatisation",
    "pressostat de climatisation",
  ],
};

/** 3 compat errors, plus the family one for the parts it applies to. */
export function getDefaultCompatErrors(
  gammeName: string,
  familyKey: FamilyKey,
): string[] {
  const familySpecific: Record<Exclude<FamilyKey, "generic">, string> = {
    freinage: `Ignorer l'épaisseur minimale ou le diamètre du disque pour votre montage`,
    moteur: `Ne pas vérifier le code moteur exact gravé sur le bloc`,
    suspension: `Confondre les versions sport et confort (hauteurs différentes)`,
    transmission: `Ignorer le type de volant moteur (simple masse vs bi-masse)`,
    electrique: `Ne pas vérifier l'ampérage et la puissance requis par le véhicule`,
    climatisation: `Omettre de vérifier le type de réfrigérant (R134a vs R1234yf)`,
  };

  const familyAdvice =
    familyKey !== "generic" &&
    FAMILY_ADVICE_GAMMES[familyKey].includes(norm(gammeName).trim())
      ? [familySpecific[familyKey]]
      : [];

  return [
    `Confondre deux motorisations proches (vérifiez la motorisation exacte)`,
    ...familyAdvice,
    `Se fier uniquement au modèle sans vérifier le type exact ${elidePieceName("de", lowerPieceName(gammeName))}`,
    `Commander sans comparer la référence OE du constructeur`,
  ];
}

interface SafeRow {
  element: string;
  howToCheck: string;
}

const COMMON_ROWS: SafeRow[] = [
  {
    element: "Montage / version véhicule",
    howToCheck: "Sélectionner son véhicule — le filtre adapte automatiquement",
  },
  {
    element: "Référence OE constructeur",
    howToCheck: "Comparer avec la fiche produit avant commande",
  },
];

const FAMILY_ROWS: Record<FamilyKey, SafeRow[]> = {
  freinage: [
    {
      element: "Diamètre et épaisseur du disque",
      howToCheck:
        "Vérifier les cotes sur la fiche produit vs préconisation constructeur",
    },
    {
      element: "Montage par paire (essieu)",
      howToCheck: "Toujours remplacer les 2 côtés du même essieu simultanément",
    },
  ],
  moteur: [
    {
      element: "Code moteur exact",
      howToCheck: "Vérifier sur le bloc moteur ou via le VIN",
    },
    {
      element: "Version Euro / norme antipollution",
      howToCheck: "Vérifier la date de première immatriculation",
    },
  ],
  suspension: [
    {
      element: "Hauteur et course d'amortissement",
      howToCheck: "Comparer les cotes avec le montage d'origine",
    },
    {
      element: "Version sport ou confort",
      howToCheck: "Vérifier la configuration d'origine du véhicule",
    },
  ],
  transmission: [
    {
      element: "Type de volant moteur",
      howToCheck: "Vérifier si bi-masse ou simple masse avant commande",
    },
    {
      element: "Kit complet ou pièce seule",
      howToCheck: "Vérifier si le kit inclut butée et guide",
    },
  ],
  electrique: [
    {
      element: "Ampérage et puissance",
      howToCheck: "Vérifier les caractéristiques électriques du véhicule",
    },
    {
      element: "Connectique et fixation",
      howToCheck: "Comparer le nombre de broches et le type de fixation",
    },
  ],
  climatisation: [
    {
      element: "Type de réfrigérant",
      howToCheck: "Vérifier R134a ou R1234yf selon le véhicule",
    },
    {
      element: "Raccords et fixations",
      howToCheck: "Comparer le type de raccords avec le montage d'origine",
    },
  ],
  generic: [
    {
      element: "Échange standard (si applicable)",
      howToCheck: "Vérifier la mention + conditions de garantie",
    },
    {
      element: "Conditions de retour",
      howToCheck: "Consulter la politique retour avant montage",
    },
  ],
};

/** Ligne de famille sans rapport avec la pièce, par nom exact de la pièce. */
const OFF_TOPIC_ROW: Record<string, string> = {
  "serrure de capot-moteur": "Code moteur exact",
  "cable de boite vitesse": "Type de volant moteur",
  "rotule de direction": "Version sport ou confort",
  "palier d'arbre de transmission": "Type de volant moteur",
  "rotule de suspension": "Version sport ou confort",
  "mecatronique boite automatique": "Type de volant moteur",
};

/** 2 common rows + the family ones, minus the row off topic for this part. */
export function getDefaultSafeTableRows(
  familyKey: FamilyKey,
  gammeName: string,
): SafeRow[] {
  const offTopic = OFF_TOPIC_ROW[norm(gammeName).trim()];
  return [...COMMON_ROWS, ...FAMILY_ROWS[familyKey]].filter(
    (row) => row.element !== offTopic,
  );
}
