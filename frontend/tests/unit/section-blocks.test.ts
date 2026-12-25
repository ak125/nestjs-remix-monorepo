import { describe, expect, it } from "vitest";
import {
  cleanImport,
  parseList,
  parsePartGroups,
  parseTable,
  keepPunctuation,
  prepareSections,
} from "~/components/blog/conseil/section-blocks";

const section = (sectionType: string, html: string, title = "Titre") => ({
  sectionType,
  html,
  title,
});

describe("cleanImport", () => {
  it("retire les marques d'import sans toucher aux attributs ni au texte", () => {
    expect(
      cleanImport(
        '<a title="## Titre" href="#ref">## Vérifier</a> ### Attention',
      ),
    ).toBe('<a title="## Titre" href="#ref">Vérifier</a> Attention');
  });

  it("rétablit une élision sans modifier un mot isolé", () => {
    expect(cleanImport("filtre d habitacle, le voyant s allume")).toBe(
      "filtre d’habitacle, le voyant s’allume",
    );
    expect(cleanImport("vitamine d et joint")).toBe("vitamine d et joint");
  });

  it("signale une liste numérotée, jamais une liste à puces", () => {
    expect(parseList("<ol><li>A</li><li>B</li></ol>")?.ordered).toBe(true);
    expect(parseList("<b>1.</b> A<br><b>2.</b> B")?.ordered).toBe(true);
    expect(parseList("<ul><li>A</li></ul>")?.ordered).toBe(false);
    expect(parseList("- A<br>- B")?.ordered).toBe(false);
  });

  it("retire les émojis et garde les signes de texte", () => {
    expect(cleanImport("✅ Après remontage ⚠️ marque® → fin")).toBe(
      "Après remontage marque® → fin",
    );
  });

  it("écarte un extrait coupé", () => {
    expect(
      cleanImport("Texte complet. ### Autre extrait dont la suite est..."),
    ).toBe("Texte complet. ");
  });
});

describe("parseList", () => {
  it.each([
    ["liste HTML", "Avant<ul><li>A</li><li>B</li></ul><p>Après</p>"],
    ["tirets", "Avant<br>- A<br>- B<p>Après</p>"],
    ["numéros", "Avant<br><b>1.</b> A<br><b>2.</b> B<p>Après</p>"],
  ])("lit la forme « %s » avec le texte autour", (_, html) => {
    const list = parseList(html);
    expect(list?.before).toBe("Avant");
    expect(list?.items.map((item) => item.html)).toEqual(["A", "B"]);
    expect(list?.after).toBe("<p>Après</p>");
  });

  it("sépare l'intitulé, l'explication et le bon geste", () => {
    expect(
      parseList(
        "<ul><li><strong>A</strong> — B → C</li><li>Usage : ville</li></ul>",
      )?.items,
    ).toEqual([
      { title: "A", html: "B", fix: "C" },
      { title: "Usage", html: "ville" },
    ]);
  });

  it("laisse entière une ligne à plusieurs flèches", () => {
    expect(parseList("<ul><li>A → B → C</li></ul>")?.items).toEqual([
      { title: undefined, html: "A → B → C" },
    ]);
  });

  it("refuse une forme inconnue plutôt que de perdre du texte", () => {
    expect(parseList("<p>Un paragraphe.</p>")).toBeNull();
    expect(parseList("<ul><li>A<ul><li>B</li></ul></li></ul>")).toBeNull();
    expect(parseList("- A<br>Autre phrase<br>- B")).toBeNull();
  });
});

describe("parseTable", () => {
  const table = (head: string[], ...rows: string[][]) =>
    "<table><tr>" +
    head.map((h) => `<th>${h}</th>`).join("") +
    "</tr>" +
    rows
      .map((row) => "<tr>" + row.map((c) => `<td>${c}</td>`).join("") + "</tr>")
      .join("") +
    "</table>";

  it("garde tous les contrôles, y compris une question", () => {
    const head = ["Symptôme", "Cause probable", "Action"];
    expect(
      parseTable(
        table(
          head,
          ["Témoin allumé", "A", "Observer : Témoin allumé"],
          ["Bruit", "B", "temoin allume"],
          ["Fuite", "C", "Un contrôle ?"],
          ["Voyant", "D", "Contrôle documenté"],
          ["Odeur", "E", ""],
        ),
      )?.items.map((item) => item.fix),
    ).toEqual([
      "Observer : Témoin allumé",
      "temoin allume",
      "Un contrôle ?",
      "Contrôle documenté",
      undefined,
    ]);
  });

  it("refuse un tableau aux entêtes inconnus", () => {
    expect(parseTable(table(["A", "B", "C"], ["1", "2", "3"]))).toBeNull();
  });
});

describe("keepPunctuation", () => {
  it("garde « ? » et « ! » avec le mot qui précède, pas dans une adresse", () => {
    expect(keepPunctuation('<a href="/a ?b=1">Pourquoi ?</a> Oui ! a?b')).toBe(
      '<a href="/a ?b=1">Pourquoi\u{a0}?</a> Oui\u{a0}! a?b',
    );
  });

  it("lie « ; » et « : » au mot qui précède, hors des balises", () => {
    expect(
      keepPunctuation(
        '<p style="color : red">Avant : clé ;\n<b>Fin</b> : 12:30, a:b</p>',
      ),
    ).toBe(
      '<p style="color : red">Avant\u{a0}: clé\u{a0};\n<b>Fin</b>\u{a0}: 12:30, a:b</p>',
    );
  });
});

describe("prepareSections", () => {
  it("range et numérote les sections, sans les vides", () => {
    expect(
      prepareSections([
        section("S1", "<p>A</p>"),
        section("S2", "<p> </p>"),
        section("S3", "<p>B</p>"),
        section("S2_DIAG", "<p>C</p>"),
      ]).map(({ sectionType, number }) => [sectionType, number]),
    ).toEqual([
      ["S1", 1],
      ["S2_DIAG", 2],
      ["S3", 3],
    ]);
  });

  it("n'affiche pas une procédure dont une étape importée est coupée", () => {
    expect(
      prepareSections([
        section(
          "S4_DEPOSE",
          "<b>1.</b> Texte dont la suite...<br><b>2.</b> Étape complète.",
        ),
        section("S4_REPOSE", "<b>1.</b> Étape complète."),
      ]).map((s) => s.sectionType),
    ).toEqual(["S4_REPOSE"]);
  });

  it("n'affiche pas « Pièces à contrôler » sans aucune pièce, et la numérotation suit", () => {
    const shown = (html: string) =>
      prepareSections([
        section("S6", "<p>A</p>"),
        section("S7", html),
        section("S8", "<p>B</p>"),
      ]).map(({ sectionType, number }) => [sectionType, number]);

    expect(shown("<h3>Quel est le prix ?</h3><p>50 €</p>")).toEqual([
      ["S6", 1],
      ["S8", 2],
    ]);
    for (const part of [
      "<ul><li><strong>Batterie</strong> : à contrôler.</li></ul>",
      '<a href="/pieces/batterie-1.html">batterie</a>',
      '<span data-gamme-link="unresolved">calculateur moteur</span>',
    ])
      expect(shown(part)).toContainEqual(["S7", 2]);
  });

  it("donne le nom de son type et une ancre à une section sans titre", () => {
    expect(prepareSections([section("S6", "<p>A</p>", "")])[0]).toMatchObject({
      title: "Après l'intervention",
      anchor: "apres-l-intervention",
    });
  });

  it("affiche la FAQ telle que reçue, au seul espace insécable près", () => {
    const html = "<details><summary>## Q ?</summary><p>l huile</p></details>";
    expect(prepareSections([section("S8", html)])[0].html).toBe(
      html.replace(" ?", "\u{a0}?"),
    );
  });
});

describe("titres servis", () => {
  // Seule preuve du genre quand le titre dit « du » : le texte de la page.
  const shown = (type: string, title: string, text = "") =>
    prepareSections([
      section(
        type,
        // « Pièces à contrôler » (S7) n'est affichée qu'avec une pièce.
        `<p>Une <a href="/pieces/batterie-1.html">pièce</a> ${text}</p>`,
        title,
      ),
    ])[0].title;
  const bougie = "ou une bougie de préchauffage";

  it.each([
    ["S2", "Quand changer les plaquettes de frein"],
    ["S3", "Comment choisir vos plaquettes de frein"],
    ["S6", "Vérifications après remplacement des plaquettes de frein"],
    ["S5", "Erreurs à éviter avec les plaquettes de frein"],
    [
      "S_GARAGE",
      "Quand confier le remplacement des plaquettes de frein à un professionnel",
    ],
    ["S2_DIAG", "Diagnostic rapide des balais d'essuie-glace"],
    ["S7", "Pièces à contrôler et à remplacer avec les balais d'essuie-glace"],
    ["S8", "Questions fréquentes sur les balais d'essuie-glace"],
    ["S2", "Quand changer les bras de suspension"],
    ["S2", "Quand changer les fap"],
    ["S2_DIAG", "Diagnostic rapide du filtre à air"],
    [
      "S_GARAGE",
      "Quand confier le remplacement du démarreur à un professionnel",
    ],
    ["S4_DEPOSE", "Démontage d'un contacteur des feux de recul"],
    ["S5", "Erreurs fréquentes lors du remplacement des amortisseurs"],
  ])("%s garde un titre correct : %s", (type, title) => {
    expect(shown(type, title, bougie)).toBe(title);
  });

  it.each([
    ["S2", "Quand changer les démarreur", "Quand changer les démarreurs"],
    [
      "S3",
      "Comment choisir vos filtre à air",
      "Comment choisir vos filtres à air",
    ],
    [
      "S7",
      "Pièces à contrôler et à remplacer avec les bougie d'allumage",
      "Pièces à contrôler et à remplacer avec les bougies d'allumage",
    ],
    [
      "S_GARAGE",
      "Quand confier le remplacement du amortisseur à un professionnel",
      "Quand confier le remplacement de l'amortisseur à un professionnel",
    ],
    [
      "S2_DIAG",
      "Diagnostic rapide du bougie de préchauffage",
      "Diagnostic rapide de la bougie de préchauffage",
    ],
    ["S4_REPOSE", "Remontage dune poulie", "Remontage d'une poulie"],
    ["S1", "Rôle d'un une butée d'embrayage", "Rôle d'une butée d'embrayage"],
  ])("%s corrige l'accord connu : %s", (type, title, expected) => {
    expect(shown(type, title, bougie)).toBe(expected);
  });

  it.each([
    [
      "S2",
      "Quand changer les bougie de préchauffage",
      "Bougie de préchauffage\u{a0}: quand prévoir le remplacement\u{a0}?",
    ],
    [
      "S_GARAGE",
      "Quand confier le remplacement des vanne egr à un professionnel",
      "Vanne EGR\u{a0}: quand faire appel à un professionnel\u{a0}?",
    ],
    [
      "S4_DEPOSE",
      "Diagnostic des capteur abs",
      "Capteur ABS\u{a0}: diagnostic",
    ],
    ["S2", "Quand changer les", "Quand prévoir le remplacement\u{a0}?"],
  ])(
    "%s nomme la pièce sans accord quand il n'est pas connu : %s",
    (type, title, expected) => {
      expect(shown(type, title, bougie)).toBe(expected);
    },
  );

  it("garde « du » quand la page ne donne pas le genre", () => {
    const title = "Diagnostic rapide du bougie de préchauffage";
    expect(shown("S2_DIAG", title)).toBe(title);
  });

  it("l'ancre suit le titre affiché, et reste celle reçue sans correction", () => {
    const [kept, fixed] = prepareSections([
      {
        ...section("S2", "<p>A</p>", "Quand changer les plaquettes de frein"),
        anchor: "recue",
      },
      {
        ...section("S3", "<p>B</p>", "Comment choisir vos démarreur"),
        anchor: "comment-choisir-vos-demarreur",
      },
    ]);
    expect(kept.anchor).toBe("recue");
    expect(fixed).toMatchObject({
      title: "Comment choisir vos démarreurs",
      anchor: "comment-choisir-vos-demarreurs",
    });
  });
});

describe("textes très longs", () => {
  const LONG = 50_000;

  it("retire le deux-points final d'un titre et les espaces qui le précèdent", () => {
    const titles = ["Rotule :", "Rotule&nbsp;:", "Rotule &nbsp; : ", "Rotule"];
    for (const title of titles)
      expect(parseList(`- <b>${title}</b> : un jeu`)?.items[0].title).toBe(
        "Rotule",
      );
  });

  it("retire un titre coupé et les sauts de ligne finaux", () => {
    expect(cleanImport("Texte. ## Titre de la suite sur...")).toBe("Texte. ");
    expect(cleanImport("Texte suivi de points...")).toBe(
      "Texte suivi de points...",
    );
    expect(cleanImport("<br>Texte<br> <br/> ")).toBe("Texte");
  });

  it.each([
    ["espaces", " ".repeat(LONG)],
    ["tabulations", "\t".repeat(LONG)],
    ["espaces insécables", "&nbsp;".repeat(LONG)],
    ["points", ".".repeat(LONG)],
    ["sauts de ligne", "<br>".repeat(LONG)],
  ])("traite une longue suite (%s) en moins d'une seconde", (_, run) => {
    const start = performance.now();
    parseList(`- <b>a${run}b</b> : c`);
    cleanImport(`<b>1.</b> a${run}b`);
    expect(performance.now() - start).toBeLessThan(1000);
  });
});

describe("parsePartGroups", () => {
  const text = (html: string) => JSON.stringify(parsePartGroups(html));

  it("garde l'introduction, chaque ligne et son explication, avec ou sans lien", () => {
    expect(
      parsePartGroups(
        '<p>À vérifier :</p><ul><li><strong><a href="/pieces/durite-1.html">Durite</a></strong> — si elle fuit.</li>\n<li><strong>Collier</strong> : usage unique.</li><li>Joint <em>neuf</em></li></ul><p>Fin.</p>',
      ),
    ).toEqual({
      groups: [
        {
          before: "<p>À vérifier :</p>",
          parts: [
            {
              name: "Durite",
              href: "/pieces/durite-1.html",
              html: "si elle fuit.",
            },
            { name: "Collier", html: "usage unique." },
            { name: "", html: "Joint <em>neuf</em>" },
          ],
        },
      ],
      after: "<p>Fin.</p>",
    });
  });

  it("garde les titres de chaque groupe", () => {
    const { groups } = parsePartGroups(
      "<p>À remplacer :</p><ul><li><b>Joint</b></li></ul><p>À contrôler :</p><ul><li><b>Durite</b></li></ul>",
    );
    expect(groups.map(({ before }) => before)).toEqual([
      "<p>À remplacer :</p>",
      "<p>À contrôler :</p>",
    ]);
  });

  it("lit une pièce par sous-titre, et écarte une question", () => {
    expect(
      parsePartGroups(
        "<p>Avec la pièce :</p><h3>Flexible — inspection au démontage</h3><p>Craquelures.</p><h3>Quel est le prix ?</h3><p>50 €</p>",
      ).groups,
    ).toEqual([
      {
        before: "<p>Avec la pièce :</p>",
        parts: [
          {
            name: "Flexible",
            hint: "inspection au démontage",
            html: "<p>Craquelures.</p>",
          },
        ],
      },
    ]);
  });

  it("garde la première pièce dans la liste et la note finale après elle", () => {
    expect(
      parsePartGroups(
        "<h3>Disque</h3><p>Mesurez-le.</p><h3>Flexible</h3><p>Craquelures.</p><p><em>Conseil : contrôlez tout.</em></p>",
      ),
    ).toEqual({
      groups: [
        {
          before: "",
          parts: [
            { name: "Disque", html: "<p>Mesurez-le.</p>" },
            { name: "Flexible", html: "<p>Craquelures.</p>" },
          ],
        },
      ],
      after: "<p><em>Conseil : contrôlez tout.</em></p>",
    });
  });

  it("lit la liste placée après un bloc de questions, sans reprendre ce bloc", () => {
    const html =
      '<div itemscope itemtype="https://schema.org/FAQPage"><div><h3>Quel est le prix ?</h3><div><p>50 €</p></div></div></div><hr>' +
      '- <b><a href="/pieces/joint-1.html"><a href="/pieces/joint-1.html"><b>Joint</b></a></a></b>.<br>- <b>Vis</b>.<p>Voir la fiche.</p>';
    expect(parsePartGroups(html)).toEqual({
      groups: [
        {
          before: "",
          parts: [
            { name: "Joint", href: "/pieces/joint-1.html" },
            { name: "Vis" },
          ],
        },
      ],
      after: "<p>Voir la fiche.</p>",
    });
    expect(text(html)).not.toContain("50 €");
  });

  it("retire un lien vers une page non servie, pas son texte", () => {
    const shown = text(
      '<ul><li><b>Joint</b> : voir <a href="/pieces/durite">la durite</a>.</li></ul>',
    );
    expect(shown).toContain("voir la durite.");
    expect(shown).not.toContain("href");
  });

  it("ne lit pas un tableau comme une liste de pièces", () => {
    expect(
      parsePartGroups("<table><tr><td><b>Erreur</b></td></tr></table>").groups,
    ).toEqual([]);
  });
});
