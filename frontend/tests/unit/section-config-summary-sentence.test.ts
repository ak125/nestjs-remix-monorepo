import { readFileSync } from "node:fs";
import { resolve } from "node:path";

import { describe, it, expect } from "vitest";

import { extractSummaryPoints } from "~/components/blog/conseil/section-blocks";
import { type GammeConseil } from "~/components/blog/conseil/section-config";

/**
 * Regression guard for the Sentry PROD crash on WebKit before Safari 16.4
 * (iOS < 16.4): `SyntaxError: Invalid regular expression: invalid group
 * specifier name`.
 *
 * Root cause: `firstSentence()` split on `/(?<=[.!?])\s+/`. Regex **lookbehind**
 * `(?<=…)` / `(?<!…)` is unsupported in JavaScriptCore until Safari 16.4, so the
 * literal throws when evaluated. `firstSentence` is reached via
 * `extractSummaryPoints` during render of the blog "conseils" route (bundled in
 * the `TableOfContents-*.js` chunk), crashing the component on affected iOS.
 *
 * Node/V8 supports lookbehind, so this Node test cannot reproduce the *throw* —
 * it locks in (1) the lookbehind-free source and (2) behaviour preservation of
 * the sentence extraction, which is what the rewrite must not regress. Sibling
 * precedent: `array-at-polyfill.test.ts` (same Sentry / old-WebKit class).
 */

const conseil = (sectionType: string, content: string): GammeConseil => ({
  title: `Section ${sectionType}`,
  content,
  sectionType,
  order: 1,
  qualityScore: null,
  sources: [],
});

describe("section-config — iOS <16.4 lookbehind regex compat", () => {
  it.each(["section-config.tsx", "section-blocks.ts"])(
    "%s uses no regex lookbehind (would crash WebKit < 16.4)",
    (file) => {
      // vitest runs with cwd = frontend/ (see vitest.config.ts include glob).
      const src = readFileSync(
        resolve(process.cwd(), "app/components/blog/conseil", file),
        "utf8",
      );
      expect(src).not.toMatch(/\(\?<[=!]/);
    },
  );

  it("extracts the first sentence of each section", () => {
    const points = extractSummaryPoints([
      conseil(
        "S1",
        "<p>Le support moteur amortit les vibrations du bloc. Il relie le moteur au châssis.</p>",
      ),
      conseil(
        "S2",
        "<p>Un support usé provoque des à-coups au démarrage. Changez-le vite.</p>",
      ),
      conseil(
        "S3",
        "<p>Le remplacement nécessite un cric et des chandelles. Comptez trente minutes.</p>",
      ),
    ]);

    expect(points).toHaveLength(3);
    expect(points[0].text).toBe(
      "Le support moteur amortit les vibrations du bloc.",
    );
    expect(points[1].text).toBe(
      "Un support usé provoque des à-coups au démarrage.",
    );
    expect(points[2].text).toBe(
      "Le remplacement nécessite un cric et des chandelles.",
    );
  });

  it("skips a short leading sentence and returns the next long one", () => {
    // Proves the split still happens (not returning the whole text): the first
    // sentence is < 30 chars, so the second (≥ 30) must be selected.
    const points = extractSummaryPoints([
      conseil(
        "S1",
        "<p>Bref. Le support en caoutchouc se dégrade avec la chaleur du moteur.</p>",
      ),
      conseil(
        "S2",
        "<p>Voilà ! Un support hydraulique fuit son huile en vieillissant sûrement.</p>",
      ),
      conseil(
        "S3",
        "<p>Attention. Serrez les vis au couple préconisé par le constructeur ici.</p>",
      ),
    ]);

    expect(points).toHaveLength(3);
    expect(points[0].text).toBe(
      "Le support en caoutchouc se dégrade avec la chaleur du moteur.",
    );
    expect(points[1].text).toBe(
      "Un support hydraulique fuit son huile en vieillissant sûrement.",
    );
  });

  it("prend une ligne entière d'une liste, sans coller les suivantes", () => {
    const points = extractSummaryPoints([
      conseil(
        "S3",
        "Pour choisir les plaquettes de frein de votre véhicule :<br>- Essieu : avant ou arrière, selon le véhicule<br>- Usage : ville ou route",
      ),
      conseil(
        "S5",
        "<h3>Un sous-titre assez long pour être une phrase</h3><ul><li>Commander pour le mauvais essieu</li><li>Oublier le rodage</li></ul>",
      ),
      conseil(
        "S_GARAGE",
        "- La difficulté de remplacement est élevée<br>Un garagiste dispose de l'outillage.",
      ),
    ]);

    expect(points.map((p) => p.text)).toEqual([
      "Essieu : avant ou arrière, selon le véhicule",
      "Commander pour le mauvais essieu",
      "La difficulté de remplacement est élevée",
    ]);
  });
});

describe("extractSummaryPoints — libellé du point S5", () => {
  const labelOf = (html: string) =>
    extractSummaryPoints([
      conseil(
        "S1",
        "<p>Le support relie le moteur au châssis du véhicule.</p>",
      ),
      conseil("S2", "<p>Un support usé provoque des à-coups au démarrage.</p>"),
      conseil("S5", html),
    ])[2]?.label;

  it.each([
    [
      "liste",
      "<ul><li>Commander pour le mauvais essieu (avant ≠ arrière)</li><li>Oublier le rodage</li></ul>",
    ],
    [
      "titre en gras",
      "<p>Lisez ceci.</p><ul><li><strong>Ne pas graisser la gaine</strong> — un câble neuf y durcira vite.</li></ul>",
    ],
    [
      "tableau",
      "<table><tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr><tr><td>Réutiliser l'ancien joint de collecteur</td><td>Fuite</td><td>Monter un joint neuf</td></tr></table>",
    ],
  ])("« Erreur à éviter » pour l'erreur elle-même (%s)", (_, html) => {
    expect(labelOf(html)).toBe("Erreur à éviter");
  });

  it.each([
    [
      "phrase générale avant la liste",
      "<p>Le support absorbe les vibrations entre le moteur et le châssis.</p><ul><li>Oublier le rodage</li></ul>",
    ],
    [
      "conseil dans la liste",
      "- Ne jamais démarrer le moteur sans amorcer le turbo neuf<br>- Oublier le filtre",
    ],
    [
      "impératif dans la liste",
      "- Vérifiez toujours la référence avant la commande<br>- Oublier le filtre",
    ],
    ["paragraphe seul", "<p>Commander pour le mauvais essieu du véhicule.</p>"],
    [
      "risque lu à la place d'une erreur trop courte",
      "<table><tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr><tr><td>Oublier le rodage</td><td>Le freinage reste faible pendant plusieurs trajets</td><td>Roder les disques</td></tr></table>",
    ],
  ])("« Points de vigilance » sinon (%s)", (_, html) => {
    expect(labelOf(html)).toBe("Points de vigilance");
  });
});

describe("extractSummaryPoints — phrases qui renvoient à une liste absente", () => {
  const filler = [
    conseil("S1", "<p>Le support relie le moteur au châssis du véhicule.</p>"),
    conseil("S2", "<p>Un support usé provoque des à-coups au démarrage.</p>"),
    conseil("S3", "<p>La référence dépend du moteur et de la boîte.</p>"),
  ];
  const last = (type: string, html: string) =>
    extractSummaryPoints([...filler, conseil(type, html)])[3];

  it.each([
    "Après la pose, ces vérifications techniques sont indispensables.",
    "Le remplacement semble simple mais concentre plusieurs pièges techniques.",
    "Après remplacement, effectuer les vérifications suivantes avant de rouler.",
    "Avant d'acheter la pièce, voici les erreurs les plus courantes à éviter.",
    "Erreurs fréquentes à éviter avec le galet enrouleur",
  ])("prend la phrase utile suivante : %s", (hollow) => {
    expect(
      last(
        "S6",
        `<p>${hollow}</p><ul><li>Pédale ferme avant de rouler, moteur tournant</li></ul>`,
      )?.text,
    ).toBe("Pédale ferme avant de rouler, moteur tournant");
  });

  it("écarte le paragraphe d'annonce entier : sa suite dépend de la phrase retirée", () => {
    expect(
      last(
        "S5",
        "<p>Ces erreurs sont fréquentes au remplacement. Certaines mettent en cause la sécurité du freinage.</p><ul><li>Monter une pièce sans purger le circuit de frein</li></ul>",
      ),
    ).toEqual({
      label: "Erreur à éviter",
      text: "Monter une pièce sans purger le circuit de frein",
    });
  });

  it("ne coupe pas une phrase au point d'une unité ou d'un nombre", () => {
    const text =
      "Choisir un filtre qui retient les particules PM2.5 sur un moteur 1.5 dCi";
    expect(last("S6", `<p>${text}. Contrôler le jeu.</p>`)?.text).toBe(
      `${text}.`,
    );
  });

  it("omet le point quand la section n'a pas d'autre phrase utile", () => {
    expect(
      last(
        "S_GARAGE",
        "Nous vous recommandons un professionnel :<br>- Plusieurs causes possibles de défaillance (5 identifiées) nécessitent un diagnostic professionnel<br>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires.",
      ),
    ).toBeUndefined();
  });

  it.each([
    "20 à 30 N·m",
    "8 à 12 N.m",
    "(175-280 Nm selon modèle)",
    "25 N m",
    "25\u{a0}Nm",
    "9 newtons-mètres",
    "1 newton-mètre",
  ])("ne reprend jamais un couple de serrage : %s", (torque) => {
    const line = `Vérifier le serrage au couple constructeur, ${torque}.`;
    expect(
      last(
        "S6",
        `<ul><li>${line} Un serrage insuffisant provoque une fuite de compression.</li><li>Contrôler que le voyant est éteint après le démarrage</li></ul>`,
      )?.text,
    ).toBe("Contrôler que le voyant est éteint après le démarrage");
    expect(last("S6", `<p>${line}</p>`)).toBeUndefined();
  });

  it("ne reprend pas un couple pris dans une suite de phrases courtes", () => {
    expect(
      last("S6", "<p>Serrer l'écrou. Couple : 25 Nm. Contrôler le jeu.</p>"),
    ).toBeUndefined();
  });

  it("rien sous trois points", () => {
    expect(
      extractSummaryPoints([
        ...filler.slice(0, 2),
        conseil(
          "S6",
          "<p>Effectuez ces vérifications dans l'ordre indiqué.</p>",
        ),
      ]),
    ).toEqual([]);
  });

  it.each([
    "Les vérifications portent sur la fréquence de clignotement et l'étanchéité.",
    "Le remplacement exige des vérifications précises : le calculateur doit reconnaître le filtre.",
    "Mélanger différentes huiles ATF : c'est l'erreur la plus grave.",
    "Erreurs fréquentes en atelier amateur : laisser l'étrier pendre par le flexible.",
    "Contrôle visuel à chaque révision ou entretien périodique",
    "Le cardan transmet le couple moteur à la roue pendant le braquage.",
    "Vérifier une épaisseur de 2 mm et une pression de 3 bar tous les 100 km.",
  ])("garde une phrase qui se suffit : %s", (sentence) => {
    expect(last("S6", `<p>${sentence}</p>`)?.text).toBe(sentence);
  });
});

describe("extractSummaryPoints — phrases entières", () => {
  const point = (content: string) =>
    extractSummaryPoints(
      [
        ["S1", "<p>Première phrase assez longue pour le résumé.</p>"],
        ["S2", "<p>Deuxième phrase assez longue pour le résumé.</p>"],
        ["S3", "<p>Troisième phrase assez longue pour le résumé.</p>"],
        ["S_GARAGE", content],
      ].map(([sectionType, html], order) => ({
        title: sectionType,
        content: html,
        sectionType,
        order,
        qualityScore: null,
        sources: [],
        anchor: sectionType,
      })),
    )[3]?.text;

  it.each([
    [
      "condition",
      "<p>Confiez l'intervention à un professionnel si :</p><ul><li>le piston ne rentre pas dans l'étrier</li></ul>",
      "Confiez l'intervention à un professionnel si\u{a0}: le piston ne rentre pas dans l'étrier",
    ],
    [
      "sous-titre avec condition",
      "<h3>Contrôles (moteur tournant)</h3><p>Vérifiez le niveau dans le réservoir.</p>",
      "Contrôles (moteur tournant)\u{a0}: Vérifiez le niveau dans le réservoir.",
    ],
    [
      "tiret",
      "<p>Ne changer qu'un seul côté — le freinage devient inégal.</p>",
      "Ne changer qu'un seul côté",
    ],
    [
      "flèche",
      "<p>Ne changer qu'un seul côté → remplacer les deux.</p>",
      "Ne changer qu'un seul côté",
    ],
  ])(
    "garde le début et coupe au tiret ou à la flèche (%s)",
    (_, html, text) => {
      expect(point(html)).toBe(text);
    },
  );

  it.each([
    [
      "étrier",
      "<p>Voici ce qu'il faut vérifier avant de commander :</p><ul><li><b>Véhicule</b> : l'étrier doit être prévu pour la marque et le modèle de votre voiture.</li></ul>",
      "Véhicule : l'étrier doit être prévu pour la marque et le modèle de votre voiture.",
    ],
    [
      "témoin d'usure",
      "<p>Voici ce qu'il faut vérifier avant de commander :</p><ul><li><b>Véhicule</b> : le témoin doit être prévu pour la marque, le modèle et la motorisation de votre voiture.</li></ul>",
      "Véhicule : le témoin doit être prévu pour la marque, le modèle et la motorisation de votre voiture.",
    ],
  ])(
    "ne colle pas l'annonce devant une ligne qui a son titre (%s)",
    (_, html, text) => {
      expect(point(html)).toBe(text);
    },
  );

  it.each([
    [
      "liste simple",
      "<p>Avant de commander, relevez :</p><ul><li>la référence gravée sur l'ancienne pièce.</li></ul>",
      "Avant de commander, relevez\u{a0}: la référence gravée sur l'ancienne pièce.",
    ],
    [
      "condition",
      "<p>Contrôle visuel moteur arrêté :</p><ul><li>Courroie : cherchez les fissures et les flancs usés.</li></ul>",
      "Contrôle visuel moteur arrêté\u{a0}: Courroie : cherchez les fissures et les flancs usés.",
    ],
    [
      "interdiction",
      "<p>Ne faites jamais ceci :</p><ul><li>Purge : rouvrir la vis pendant que la pédale remonte.</li></ul>",
      "Ne faites jamais ceci\u{a0}: Purge : rouvrir la vis pendant que la pédale remonte.",
    ],
  ])("garde l'annonce dont la ligne dépend (%s)", (_, html, text) => {
    expect(point(html)).toBe(text);
  });

  it.each([
    [
      "condition trop longue",
      `<p>Confiez l'intervention à un professionnel si :</p><ul><li>${"le piston ne rentre pas ".repeat(9)}</li><li>le disque est fissuré sur un bord</li></ul>`,
    ],
    [
      "incise entre deux tirets",
      "<p>Le filtre — papier ou coton — retient les poussières fines.</p>",
    ],
    [
      "restriction après le tiret",
      "<p>Le nettoyage du filtre suffit — sauf si le papier est percé.</p>",
    ],
  ])("n'affiche pas une phrase qui ne tient pas entière (%s)", (_, html) => {
    expect(point(html)).toBeUndefined();
  });
});
