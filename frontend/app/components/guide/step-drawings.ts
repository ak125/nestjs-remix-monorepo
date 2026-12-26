/**
 * Dessins des étapes, des montages, des contrôles et des erreurs, choisis par les mots du texte affiché :
 * aucun nom ni numéro de gamme. Sans correspondance, l'étape garde son numéro
 * seul. Dessins de la maquette R3-13.
 */

const drawing = (name: string) => `/images/etapes/${name}.svg`;

const MOUNTINGS: [RegExp, string][] = [
  [/filtre.*viss|viss.*filtre/i, "montage-visse"],
  [/cartouche/i, "montage-cartouche"],
];

/**
 * L'ordre compte : la première règle vérifiée l'emporte. Le verbe et l'objet
 * doivent se suivre de près : « colliers de serrage » n'est pas un serrage.
 */
const STEPS: [RegExp, string][] = [
  [/nettoy|essuy|chiffon/i, "nettoyer"],
  [/au couple|couple de serrage|dynamom|\bN[·.]?m\b/i, "serrer-au-couple"],
  [
    /(?:contrôl|inspect|vérifi)\S* (?:l.état du |le )?(?:boîtier|couvercle)\b(?! d)/i,
    "controler-boitier",
  ],
  [/joints? du couvercle/i, "placer-joints"],
  [/(?:huile[rz]|lubrifi|endui|prépar)\S* .{0,20}joint/i, "preparer-joint"],
  [
    /(?:contrôl|vérifi|retrouv|repér)\S* .{0,30}\bjoint|ancien joint/i,
    "controler-joint",
  ],
  [/(?:récup|recueill|vidang)\S* .{0,20}huile/i, "recuperer-liquide"],
  [/(?:install|insér|plac|engag)\S* .{0,12}cartouche/i, "inserer-cartouche"],
  [/(?:^|\s)desserr\S* .{0,12}filtre|clé à filtre/i, "cle-desserrer"],
  [
    /(?:^|\s)(?:visse[rz]|engage[rz]) (?:le|un) filtre/i,
    "engager-piece-vissee",
  ],
  [/(?:respect|suiv|appliqu)\S* .{0,30}serrage/i, "consigne-serrage"],
];

/** Contrôles et symptômes : sujet nommé dans le titre. */
const TOPICS: [RegExp, string][] = [
  [/pression d.huile/i, "temoin-pression-huile"],
  [/niveau d.huile(?! (?:de bo[iî]te|atf))/i, "niveau-huile"],
  [/fuite.*filtre/i, "fuite-filtre"],
  [/huile (?:sombre|noire)/i, "huile-sombre"],
  [
    /(?:programme|carnet|rappel) d.entretien|noter l.intervention/i,
    "programme-entretien",
  ],
];

/** Erreurs à éviter, puis les sujets ci-dessus. */
const ERRORS: [RegExp, string][] = [
  [/joint.*gorge|gorge.*joint/i, "joint-gorge"],
  [
    /ancien\S* .{0,15}(?:joint|bague d.étanch)|(?:joint|bague d.étanch\S*) .{0,20}(?:collée?|restée?)(?!\S)/i,
    "joint-double",
  ],
  [/(?:boîtier|couvercle).*cartouche/i, "piece-boitier"],
  [/arrêter une fuite/i, "fuite-couvercle"],
  [/(?:choisir|reconnaître) le filtre/i, "controler-filtre"],
  [/(?:^|\s)serrer (?!le frein)/i, "cle-serrage"],
  ...TOPICS,
];

/** Début de l'étape : une remarque placée plus loin ne choisit pas le dessin. */
const START = 90;

/** Un geste interdit (« ne pas huiler ») ne se dessine pas. */
const FORBIDDEN = /(?:^|\s)(?:ne |n['’]|jamais |sans )/i;

const find = (rules: [RegExp, string][], text: string) => {
  const said = text.slice(0, START).split(FORBIDDEN)[0];
  return rules.find(([words]) => words.test(said))?.[1];
};

/** Titre qui pose une condition, sans dire le geste. */
const CONDITION = /^(?:pour|si|sur|avec|selon) /i;

export function mountingDrawing(name: string) {
  const found = find(MOUNTINGS, name);
  return found && drawing(found);
}

/** Jamais deux fois le même dessin dans une suite. */
function once(found: (string | undefined)[]) {
  return found.map((name, index) =>
    name && found.indexOf(name) === index ? drawing(name) : undefined,
  );
}

/**
 * Un dessin au plus par étape. Le titre décide ; s'il pose seulement une
 * condition, le début du texte.
 */
export const stepDrawings = (steps: { title?: string; text: string }[]) =>
  once(
    steps.map(({ title, text }) =>
      find(STEPS, title && !CONDITION.test(title) ? title : text),
    ),
  );

export const topicDrawings = (titles: (string | undefined)[]) =>
  once(titles.map((title) => (title ? find(TOPICS, title) : undefined)));

export const errorDrawings = (titles: (string | undefined)[]) =>
  once(titles.map((title) => (title ? find(ERRORS, title) : undefined)));
