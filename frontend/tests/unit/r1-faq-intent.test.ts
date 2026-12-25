import { describe, expect, it } from "vitest";
import {
  extractEditorialBlocks,
  mergeFaqBlocks,
} from "~/utils/editorial-parser";
import { selectComplementaryFaq } from "~/utils/r1-faq-merge";
import { sanitizeEditorialHtml } from "~/utils/sanitize-editorial-html";
import { SHIPPING_DELAY } from "~/utils/shipping-delay";

const qa = (question: string) => ({
  question,
  answer: "Réponse de test assez longue pour la validation.",
});
const filter = qa("Quel est le prix d’un filtre à huile pour vidange ?");
const cost = qa("Combien coûte un filtre à huile ?");
const service = qa("Quel est le prix du remplacement d’un filtre à huile ?");
const input = {
  gammeId: 7,
  questions: [cost, filter, service],
  sections: [],
  checks: [],
};

describe("R1, une réponse par intention", () => {
  it("ne confond pas remplacement et prix de la pièce", () => {
    expect(
      selectComplementaryFaq({
        ...input,
        priceTitle: "Quel est le prix d’un filtre à huile ?",
      }),
    ).toEqual([service]);
    expect(selectComplementaryFaq(input)).toEqual([cost, service]);
  });
  it("ne transpose pas un rapprochement du filtre à une autre gamme", () => {
    expect(selectComplementaryFaq({ ...input, gammeId: 82 })).toEqual(
      input.questions,
    );
  });
  it("reconnaît les questions de prix du disque, y compris la ponctuation", () => {
    const a = qa("Combien coûte un disque de frein ?");
    const b = qa("Quel est le prix d'un disque de frein avant ?");
    expect(
      selectComplementaryFaq({
        ...input,
        gammeId: 82,
        questions: [a, b],
        priceTitle: "Quel est le prix d’un disque de frein ?",
      }),
    ).toEqual([b]);
  });
  it("préserve les distinctions de puissance malgré le même début de question", () => {
    const a = qa("Quel filtre à huile pour Renault Clio III 1.5 dCi 86 ch ?");
    const b = qa("Quel filtre à huile pour Renault Clio III 1.5 dCi 106 ch ?");
    const questions = mergeFaqBlocks(
      ["<h3>" + a.question + "</h3><p>" + a.answer + "</p>"],
      [b, a],
    );
    expect(selectComplementaryFaq({ ...input, questions })).toEqual([a, b]);
  });
  it("garde les références et cylindrées distinctes", () => {
    const questions = ["1.5", "15", "1,5", "1.6"].map((v) =>
      qa("Quel filtre pour le moteur " + v + " dCi ?"),
    );
    expect(selectComplementaryFaq({ ...input, questions })).toEqual([
      questions[0],
      questions[1],
      questions[3],
    ]);
  });
  it("vérifie la présence de la réponse et du repère", () => {
    const t = qa("Quels sont les différents types de filtres à huile ?");
    const base = {
      ...input,
      questions: [t],
      sections: ["<h3>" + t.question + "</h3><p>&nbsp;</p>"],
    };
    expect(selectComplementaryFaq(base)).toEqual([t]);
    expect(
      selectComplementaryFaq({
        ...base,
        checks: [
          { element: "Type de filtre", howToCheck: "Vissant ou cartouche" },
        ],
      }),
    ).toEqual([]);
    expect(
      selectComplementaryFaq({
        ...base,
        sections: ["<h3>" + t.question + "</h3><p>Vissant ou cartouche.</p>"],
      }),
    ).toEqual([]);
  });
  it("ne laisse pas une réponse invalide occuper la place d’une bonne réponse", () => {
    expect(
      selectComplementaryFaq({
        ...input,
        questions: [{ ...cost, answer: "Bref" }, filter],
      }),
    ).toEqual([filter]);
  });
  it("déduplique les deux paires de questions Google", () => {
    const questions = [
      "Quelle est la meilleure marque de filtre à huile pour auto ?",
      "Quelle est la meilleure marque de filtre à huile pour voiture ?",
      "Le filtre à huile et le filtre à carburant sont-ils identiques ?",
      "Les filtres à carburant et les filtres à huile sont-ils identiques ?",
    ].map(qa);
    expect(selectComplementaryFaq({ ...input, questions })).toEqual([
      {
        ...questions[0],
        question: "Comment choisir la marque de son filtre à huile ?",
      },
      questions[2],
    ]);
  });
});

describe("R1, question de choix de marque", () => {
  const title = "Comment choisir la marque de son filtre à huile ?";
  const sources = [
    "Quelle est la meilleure marque de filtre à huile pour auto ?",
    "Quelle est la meilleure marque de filtre à huile pour voiture ?",
  ];
  const questions = sources.map(qa);
  it("conserve la source et la réponse et ne dédouble pas le titre client", () => {
    expect(
      selectComplementaryFaq({
        ...input,
        questions: [...questions, qa(title)],
      }),
    ).toEqual([{ ...questions[0], question: title }]);
    expect(questions.map((q) => q.question)).toEqual(sources);
  });
  it("ne répète pas le conseil avant les marques et dans la FAQ", () => {
    expect(
      selectComplementaryFaq({
        ...input,
        questions: [...questions, qa(title), service],
        brandTitle: title,
      }),
    ).toEqual([service]);
    expect(
      selectComplementaryFaq({
        ...input,
        questions,
        sections: ["<h3>" + title + "</h3><p>Explication</p>"],
      }),
    ).toEqual([]);
  });
  it("préserve une demande précise et ne transpose pas le texte à une autre gamme", () => {
    const more = qa(
      "Quelle est la meilleure marque de filtre à huile pour Clio III ?",
    );
    expect(
      selectComplementaryFaq({
        ...input,
        questions: [more],
        brandTitle: title,
      }),
    ).toEqual([more]);
    expect(
      selectComplementaryFaq({ ...input, gammeId: 82, questions }),
    ).toEqual(questions);
  });
});

describe("R1, archives FAQ du filtre puis du disque", () => {
  const shipping = "Combien de temps pour la livraison d'un filtre à huile ?";
  const comparison = "Qu'est-ce qui fait varier le prix d'un disque de frein ?";
  const title = "<h2>Questions fréquentes sur les pièces ?</h2>";
  const pair = (
    question: string,
    answer = "Réponse de l’archive à ne pas republier.",
  ) =>
    "<details><summary>" +
    question +
    "</summary><p>" +
    answer +
    "</p></details>";
  const parse = (html: string) =>
    mergeFaqBlocks(extractEditorialBlocks(title + html).faqSection, []);
  const visible = (gammeId: number, html: string) =>
    selectComplementaryFaq({ ...input, gammeId, questions: parse(html) });

  it("écarte les paires non qualifiées et les réponses de l’autre gamme, même dans une autre source", () => {
    expect(visible(7, pair("Quel format convient à ma voiture ?"))).toEqual([]);
    expect(
      selectComplementaryFaq({
        ...input,
        gammeId: 82,
        questions: [qa(shipping)],
      }),
    ).toEqual([]);
    expect(
      selectComplementaryFaq({
        ...input,
        questions: parse(pair(comparison)),
      }),
    ).toEqual([]);
    expect(
      selectComplementaryFaq({
        ...input,
        questions: [
          {
            question: "Où acheter un filtre ?",
            answer: "22 450 références en stock sur le site.",
          },
        ],
      }),
    ).toEqual([]);
  });
  it("sépare les six intentions et ne publie que le délai d’expédition sur le filtre", () => {
    const html = [
      "Combien coûte un filtre à huile ?",
      "Quel est le prix d’un filtre à huile ?",
      "Quel filtre à huile pour ma voiture ?",
      "Où acheter un filtre à huile ?",
      shipping,
      "Quel est le prix d’un filtre à huile diesel ?",
    ]
      .map((q) =>
        pair(q, "Livraison 24-48h avant 15h, 100 % compatible, 5 € en stock."),
      )
      .join("");
    expect(parse(html)).toHaveLength(6);
    const rows = visible(7, html);
    expect(rows).toHaveLength(1);
    expect(rows[0].answer).toContain(SHIPPING_DELAY);
    expect(rows[0].answer).toContain("transport");
    expect(rows[0].answer).not.toMatch(/15h|€|compatible|livraison/i);
    expect(visible(82, html)).toEqual([]);
  });
  it("disque : affiche la réponse de la base, sans procédure, prix ni délai", () => {
    const type = "Disque plein ou ventilé : lequel choisir ?";
    const html =
      pair("Faut-il changer les disques et les plaquettes ensemble ?") +
      pair(type) +
      pair("Combien de temps durent les disques ?", "La durée de vie varie.") +
      pair("Quelle différence entre un disque à 30 € et un à 100 € ?") +
      pair("Peut-on changer ses disques soi-même ?", "Prévoyez un rodage.") +
      pair("Quel budget prévoir ?", "Entre 30 et 100 € selon la marque.") +
      pair("Quand suis-je servi ?", "Livraison sous 24 à 48h en France.");
    expect(parse(html)).toHaveLength(7);
    const answer = "Réponse de l’archive à ne pas republier.";
    expect(visible(82, html)).toEqual([{ question: type, answer }]);
    // Les volets des autres gammes ne sont pas relus.
    expect(visible(7, html)).toEqual([]);
    expect(visible(8, html)).toEqual([]);
  });
  it.each([
    comparison,
    "Pourquoi deux disques n’ont-ils pas le même prix ?",
    "D’où viennent les écarts de prix ?",
  ])(
    "disque : garde la question « %s » et sa réponse, sans texte du code",
    (q) => {
      const answer = "Le véhicule, l’essieu, les dimensions et la marque.";
      expect(visible(82, pair(q, answer))).toEqual([{ question: q, answer }]);
    },
  );
  it("conserve h3, dt et summary distincts, sans titre de rubrique ni lien voisin", () => {
    const html =
      '<h3>Quelle pièce choisir ?</h3><p>Première réponse avec <b>accent</b>.</p><dl><dt>Quelle version choisir ?</dt><dd>Version du constructeur &amp; année.</dd></dl><details open onclick="bad()"><summary>Quelle <em>finition</em> choisir ?</summary><p>Une <strong>finition</strong> différente.</p><p>Suite distincte.</p></details><a href="/diagnostic">Lien extérieur</a>';
    expect(parse(html).map((q) => [q.question, q.answer])).toEqual([
      ["Quelle pièce choisir ?", "Première réponse avec accent."],
      ["Quelle version choisir ?", "Version du constructeur & année."],
      [
        "Quelle finition choisir ?",
        "Une finition différente. Suite distincte.",
      ],
    ]);
    expect(sanitizeEditorialHtml(html)).not.toMatch(
      /<details|<summary|onclick/,
    );
  });
  it("refuse les paires invalides, les titres de rubrique et les valeurs injectées", () => {
    const html =
      "<details><p>Sans résumé ni rubrique utilisable.</p></details>" +
      pair(shipping, "Bref") +
      pair("Questions fréquentes ?") +
      pair(shipping, pair(shipping)) +
      "<details><summary>" +
      shipping +
      "</summary><summary>Autre ?</summary><p>Association de texte ambiguë.</p></details>" +
      pair(shipping, "<script>alerte()</script><img src=x onerror=bad()>");
    expect(visible(7, html)).toEqual([]);
    expect(parse(html)).toHaveLength(1);
    expect(
      visible(
        7,
        "<h3>FAQ sur les filtres ?</h3><p>Aucune question propre à cette gamme.</p>",
      ),
    ).toEqual([]);
  });
  it("ne mélange pas le contenu des rubriques et ne laisse pas fuiter les attributs", () => {
    const blocks = extractEditorialBlocks(
      "<h2>Bien choisir</h2>" +
        pair(shipping) +
        title +
        pair(comparison) +
        "<h2>Entretien</h2>" +
        pair(shipping),
    );
    expect(
      mergeFaqBlocks(blocks.faqSection, []).map((v) => v.question),
    ).toEqual([comparison]);
    expect(
      visible(
        7,
        pair(
          shipping,
          '<a href="javascript:bad()" onclick="test()">Texte assez long et sain.</a>',
        ),
      ),
    ).toEqual(visible(7, pair(shipping)));
  });
  it("n'affiche une question qu'une fois et respecte le bloc déjà visible", () => {
    const [item] = visible(82, pair(comparison));
    const questions = [...parse(pair(comparison) + pair(comparison)), item];
    expect(
      selectComplementaryFaq({ ...input, gammeId: 82, questions }),
    ).toEqual([item]);
    expect(
      selectComplementaryFaq({
        ...input,
        gammeId: 82,
        questions,
        sections: ["<h3>" + comparison + "</h3><p>Réponse déjà présente.</p>"],
      }),
    ).toEqual([]);
  });
  it("n’utilise pas une réponse ancienne pour masquer celle de la gamme", () => {
    const q = "Comment retrouver ma référence ?";
    const questions = mergeFaqBlocks(
      [
        pair(q),
        "<h3>" + q + "</h3><p>Livraison en 24 h, expédition avant 15h.</p>",
      ],
      [qa(q)],
    );
    expect(selectComplementaryFaq({ ...input, questions })).toEqual([qa(q)]);
    expect(
      selectComplementaryFaq({
        ...input,
        questions: [
          qa("Questions fréquentes ?"),
          qa("Comment changer ses disques ?"),
          qa("Quel couple de serrage appliquer ?"),
        ],
      }),
    ).toEqual([]);
  });
});
