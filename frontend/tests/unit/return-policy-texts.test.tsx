import { readdirSync, readFileSync } from "node:fs";
import { relative, resolve } from "node:path";

import { cleanup, render } from "@testing-library/react";
import { type ReactElement } from "react";
import { afterEach, describe, expect, it, vi } from "vitest";

import { TrustPage } from "~/components/ecommerce/TrustPage";
import {
  FooterTrustRowV2,
  ProductTrustRowV2,
} from "~/components/expert/TrustRowV2";
import { buildFaqFallback } from "~/components/home/constants";
import WhyAutomecanikSection from "~/components/home/WhyAutomecanikSection";
import { R1TrustStrip } from "~/components/pieces/R1TrustStrip";
import { FrictionReducer } from "~/components/trust/FrictionReducer";
import { TrustSection } from "~/components/vehicle/r8/sections/TrustSection";
import { loader as legalLoader } from "~/routes/legal.$pageKey";
import { type ReturnPolicyResult } from "~/utils/remix-application-port";
import {
  returnFaqAnswer,
  returnFeesWording,
  returnWindowLabel,
} from "~/utils/return-policy-wording";

/**
 * Les textes publics sur les retours lisent la politique servie par le backend
 * (`useReturnPolicy()`) : délai de 14 jours (décision du 24/12/2026), frais à la
 * charge du client sauf pièce défectueuse ou erreur de notre part, remboursement
 * par le moyen de paiement d'origine. Aucun ne dit que le retour est gratuit ;
 * sans politique lue, aucun délai n'est affiché.
 */
const policy = vi.hoisted(() => ({
  current: null as unknown,
}));

vi.mock("~/hooks/useRootData", () => ({
  useReturnPolicy: () => policy.current,
}));
vi.mock("~/server/remix-api.server", () => ({
  getRemixApplicationPort: () => ({
    getReturnPolicy: async () => {
      if (!policy.current) throw new Error("politique indisponible");
      return policy.current;
    },
  }),
}));

afterEach(() => {
  cleanup();
  policy.current = null;
});

const SERVED: ReturnPolicyResult = {
  country: "FR",
  returnWindowDays: 14,
  returnShipmentDays: 14,
  refundDays: 14,
  returnMethod: "by_mail",
  returnFeesPaidBy: "customer",
  returnFeesWaivedFor: ["item_defect", "seller_error"],
  refundMethod: "original_payment_method",
};

const PHRASE_FINALE =
  "Vous disposez de 14 jours calendaires après réception pour changer d'avis, sans donner de motif. " +
  "Vérifiez la pièce avant de la monter : vous pouvez ouvrir la boîte. " +
  "Si la pièce revient montée, abîmée ou incomplète, nous la contrôlons et nous déduisons du remboursement " +
  "la valeur qu'elle a perdue, jusqu'au prix entier si elle n'a plus aucune valeur. " +
  "Cette déduction ne s'applique pas à une pièce défectueuse ni à une erreur de notre part. " +
  "Frais de renvoi à votre charge, sauf pièce défectueuse ou erreur de notre part. " +
  "Renvoyez la pièce dans les 14 jours après nous avoir prévenus. " +
  "Nous vous remboursons dans les 14 jours après votre demande, livraison standard comprise. " +
  "Nous pouvons attendre d'avoir reçu la pièce ou la preuve de son envoi. " +
  "Le remboursement est effectué par le moyen de paiement utilisé lors de la commande.";

const ANCIENNES_CONDITIONS =
  /emballage d['’]origine|non montée|aucun remboursement/i;

const RETOUR_GRATUIT = /retours?\s+gratuits?|retours?[^.]{0,40}gratuit/i;

const SATISFAIT = /satisfaite?s? ou rembours/i;
const SANS_MOTIF = "Sans donner de motif";

describe("formulations de la politique de retour", () => {
  it("écrivent le délai et les frais servis", () => {
    expect(returnWindowLabel(SERVED)).toBe("Retours 14 jours");
    expect(returnWindowLabel({ ...SERVED, returnWindowDays: 45 })).toBe(
      "Retours 45 jours",
    );
    expect(returnFeesWording(SERVED)).toBe(
      "Frais de renvoi à votre charge, sauf pièce défectueuse ou erreur de notre part",
    );
  });

  it("la réponse de FAQ est celle du backend (FaqService), mot pour mot", () => {
    // Même texte que `returnFaqAnswer()` de
    // backend/src/modules/cart/config/return-policy.config.ts (testé côté backend).
    expect(returnFaqAnswer(SERVED)).toBe(PHRASE_FINALE);
  });

  it("chaque délai suit sa propre valeur", () => {
    const answer = returnFaqAnswer({
      ...SERVED,
      returnWindowDays: 45,
      returnShipmentDays: 46,
      refundDays: 47,
    });
    expect(answer).toContain("45 jours calendaires après réception");
    expect(answer).toContain("dans les 46 jours après nous avoir prévenus");
    expect(answer).toContain("dans les 47 jours après votre demande");
  });
});

describe("FAQ de repli", () => {
  it("répond sur les retours depuis la politique servie", () => {
    const faq = buildFaqFallback(null, SERVED).find((f) =>
      f.q.includes("retourner"),
    );
    expect(faq?.a).toBe(returnFaqAnswer(SERVED));
    expect(faq?.a).not.toMatch(/gratuit/i);
  });

  it("omet la question sur les retours quand la politique est inconnue", () => {
    const faq = buildFaqFallback(null, null);
    expect(faq.some((f) => f.q.includes("retourner"))).toBe(false);
    expect(faq.every((f) => f.a.length > 0)).toBe(true);
  });
});

describe("composants de réassurance", () => {
  const cases: Array<[string, () => ReactElement]> = [
    ["TrustPage", () => <TrustPage showSections={{ security: true }} />],
    ["FooterTrustRowV2", () => <FooterTrustRowV2 />],
    ["FrictionReducer", () => <FrictionReducer type="return" />],
    ["R1TrustStrip", () => <R1TrustStrip />],
    ["TrustSection", () => <TrustSection />],
  ];

  it.each(cases)("%s : délai servi, retour jamais gratuit", (_name, ui) => {
    policy.current = SERVED;
    const { container } = render(ui());
    expect(container.textContent).toContain("Retours 14 jours");
    expect(container.textContent).not.toMatch(RETOUR_GRATUIT);
  });

  it.each(cases)("%s : suit la politique servie", (_name, ui) => {
    policy.current = { ...SERVED, returnWindowDays: 45 };
    const { container } = render(ui());
    expect(container.textContent).toContain("Retours 45 jours");
  });

  it.each(cases)("%s : aucun délai sans politique", (_name, ui) => {
    policy.current = null;
    const { container } = render(ui());
    expect(container.textContent).not.toMatch(/Retours?\s+\d+\s*(jours|j)\b/i);
    expect(container.textContent).not.toMatch(/\b(14|30|45) jours/);
  });

  it("ProductTrustRowV2 : délai servi, aucun délai sans politique", () => {
    policy.current = SERVED;
    const { container, rerender } = render(<ProductTrustRowV2 />);
    expect(container.textContent).toContain("Retour 14j");
    policy.current = null;
    rerender(<ProductTrustRowV2 className="sans-politique" />);
    expect(container.textContent).not.toMatch(/Retour \d+j/);
  });

  // « Sans donner de motif » remplace « Satisfait ou remboursé » (décision du
  // 24/12/2026) : juste sous le délai de retour, et jamais sans lui.
  it.each<[string, () => ReactElement, string]>([
    ["R1TrustStrip", () => <R1TrustStrip />, "Retours 14 jours"],
    ["TrustSection", () => <TrustSection />, "Retours 14 jours"],
    ["ProductTrustRowV2", () => <ProductTrustRowV2 />, "Retour 14j"],
  ])("%s : « Sans donner de motif » suit le délai", (_name, ui, delai) => {
    policy.current = SERVED;
    const servi = render(ui()).container.textContent;
    expect(servi).toContain(`${delai}${SANS_MOTIF}`);
    expect(servi).not.toMatch(SATISFAIT);
    cleanup();
    policy.current = null;
    const sansPolitique = render(ui()).container.textContent;
    expect(sansPolitique).not.toContain(SANS_MOTIF);
    expect(sansPolitique).not.toMatch(SATISFAIT);
  });

  it("WhyAutomecanikSection : délai servi, plus de condition « non montée »", () => {
    policy.current = SERVED;
    // La section observe son entrée à l'écran ; jsdom n'a pas cet objet.
    vi.stubGlobal(
      "IntersectionObserver",
      vi.fn(function () {
        return { observe: vi.fn(), unobserve: vi.fn(), disconnect: vi.fn() };
      }),
    );
    const { container } = render(<WhyAutomecanikSection />);
    vi.unstubAllGlobals();
    expect(container.textContent).toContain("Retours 14 jours");
    expect(container.textContent).not.toMatch(ANCIENNES_CONDITIONS);
  });
});

describe("CGV de secours (`/legal/cgv`, base injoignable)", () => {
  const cgv = async () => {
    vi.stubGlobal("fetch", vi.fn().mockRejectedValue(new Error("hors ligne")));
    const { page } = await legalLoader({
      params: { pageKey: "cgv" },
      context: {},
    } as unknown as Parameters<typeof legalLoader>[0]);
    return page.content;
  };

  afterEach(() => vi.unstubAllGlobals());

  it("portent la phrase finale et le droit de rétractation", async () => {
    policy.current = SERVED;
    const content = await cgv();
    expect(content).toContain("Droit de rétractation");
    expect(content.replace(/<\/p>\s*<p>/g, " ")).toContain(PHRASE_FINALE);
    expect(content).not.toMatch(ANCIENNES_CONDITIONS);
  });

  it("sans politique : le droit reste écrit, sans délai", async () => {
    policy.current = null;
    const content = await cgv();
    expect(content).toContain("Droit de rétractation");
    expect(content).not.toMatch(/\d+ jours/);
  });
});

describe("plus aucun délai de retour écrit en dur", () => {
  // Tout le code servi, frontend et backend : le délai vient de la politique
  // (`return-policy.config.ts`), jamais d'un texte. Les commentaires et les
  // tests sont ignorés ; `public/` n'est pas du code.
  const ROOT = resolve(__dirname, "../../..");
  const DELAI = String.raw`(?:\d+|trente|quatorze)[\s-]*(?:jours?|j)\b`;
  const SUJET = String.raw`(?:retour(?:s|n\w+)?|rétractation|satisfait ou remboursé)`;
  const EN_DUR = [
    new RegExp(String.raw`\b${SUJET}\b[^.;<>{}]{0,60}?\b${DELAI}`, "i"),
    new RegExp(String.raw`\b${DELAI}[^.;<>{}]{0,80}?\b${SUJET}\b`, "i"),
    /\b(?:returnDays|returnWindowDays|merchantReturnDays)\b["']?\s*[:=]\s*\{?\s*\d/,
  ];
  // La source unique, seul endroit où le nombre est écrit.
  const SOURCE = "backend/src/modules/cart/config/return-policy.config.ts";

  const sources = (dir: string): string[] =>
    readdirSync(resolve(ROOT, dir), { recursive: true, withFileTypes: true })
      .filter(
        (entry) =>
          entry.isFile() &&
          /\.(tsx?|json|hbs|html)$/.test(entry.name) &&
          !/\.(test|spec|d)\.tsx?$/.test(entry.name),
      )
      .map((entry) => relative(ROOT, resolve(entry.parentPath, entry.name)));

  const sansCommentaires = (code: string) =>
    code.replace(/\/\*[\s\S]*?\*\//g, "").replace(/^\s*\/\/.*$/gm, "");

  const ecarts = (code: string) =>
    sansCommentaires(code)
      .split("\n")
      .filter((line) => EN_DUR.some((pattern) => pattern.test(line)));

  it("la recherche reconnaît les anciens textes", () => {
    for (const ancien of [
      "'paiement sécurisé, retours acceptés 30 jours.',",
      "<p>Vous disposez de 30 jours à compter de la réception pour nous retourner un produit</p>",
      "Retours gratuits sous 30 jours",
      "<span>Retours 30j</span>",
      "droit de rétractation de 14 jours ouvrés",
      "  returnDays = 30,",
      "merchantReturnDays: 14,",
    ]) {
      expect(ecarts(ancien), ancien).toHaveLength(1);
    }
  });

  it.each(["frontend/app", "backend/src"])("%s", (dir) => {
    const files = sources(dir).filter((path) => path !== SOURCE);
    expect(files.length).toBeGreaterThan(100);
    const trouves = files.flatMap((path) =>
      ecarts(readFileSync(resolve(ROOT, path), "utf-8")).map(
        (line) => `${path} : ${line.trim().slice(0, 160)}`,
      ),
    );
    expect(trouves).toEqual([]);
  });

  // Ancien délai de 30 jours : le texte est lu comme le client le lit, balises et
  // espaces insécables compris, même quand la phrase est coupée sur deux lignes.
  const RETOUR = String.raw`(?:retour(?:s|n\w+)?|renvo(?:i|y)\w*|rétract\w+|satisfait ou remboursé|returns?)`;
  const TRENTE = String.raw`(?<![\w.,])(?:30|trente|thirty)[\s-]*(?:jours?|j|days?)(?!\w)`;
  const ANCIEN_DELAI = new RegExp(
    String.raw`(?<!\w)${RETOUR}(?!\w)[^.;{}]{0,60}?${TRENTE}|${TRENTE}[^.;{}]{0,60}?(?<!\w)${RETOUR}(?!\w)`,
    "gi",
  );
  // Autre règle : la consigne se rend dans les 30 jours, et elle seule.
  const CONSIGNE = /ancienne pièce|consigne/i;
  const anciensDelais = (code: string) =>
    [
      ...sansCommentaires(code)
        .replace(/^\s*--.*$/gm, "")
        .replace(/<\/?[a-z][^<>]*>/gi, " ")
        .replace(/&nbsp;|&#160;|&#8239;|\\u(?:00a0|202f)|\{" "\}/gi, " ")
        .replace(/\s+/g, " ")
        .matchAll(ANCIEN_DELAI),
    ]
      .map(([texte]) => texte)
      .filter((texte) => !CONSIGNE.test(texte));

  it("l'ancien délai est reconnu, même coupé par une balise ou une espace", () => {
    const insecable = String.fromCharCode(160);
    for (const ancien of [
      "une politique de retour flexible de 30 jours.",
      "Retours sous 30 jours pour toute pièce non montée.",
      "Vous bénéficiez de 30 jours pour retourner une pièce non montée.",
      "Retours 30 jours.",
      "<p>Retours sous <strong>30</strong>\n jours</p>",
      "Retours 30&nbsp;jours",
      `Retours sous 30${insecable}jours`,
      "trente jours pour nous renvoyer la pièce",
      "30-day returns",
    ]) {
      expect(anciensDelais(ancien), ancien).toHaveLength(1);
    }
    for (const permis of [
      "Retours sous 14 jours.",
      "Consigne remboursée en entier si l'ancienne pièce nous revient dans les 30 jours après la réception.",
      "un remboursement dans un délai de 30 jours",
    ]) {
      expect(anciensDelais(permis), permis).toEqual([]);
    }
  });

  it("aucun texte affiché ne promet encore 30 jours de retour", () => {
    const files = [
      ...["frontend/app", "frontend/public", "backend/src"].flatMap(sources),
      ...sources("packages").filter(
        (path) => !/(?:^|\/)(?:node_modules|dist)\//.test(path),
      ),
      "backend/scripts/create_legal_pages_table.sql",
    ];
    expect(files).toContain("frontend/public/index.html");
    const trouves = files.flatMap((path) =>
      anciensDelais(readFileSync(resolve(ROOT, path), "utf-8")).map(
        (texte) => `${path} : ${texte}`,
      ),
    );
    expect(trouves).toEqual([]);
  });

  it("« Satisfait ou remboursé » n'est plus rendu par aucune page", () => {
    const lire = (path: string) =>
      sansCommentaires(readFileSync(resolve(ROOT, path), "utf-8"));
    const files = ["frontend/app", "backend/src"].flatMap(sources);
    expect(files.filter((path) => SATISFAIT.test(lire(path))).sort()).toEqual([
      // Liste des formules refusées dans les textes SEO.
      "backend/src/modules/seo/utils/seo-field-gate.ts",
    ]);
  });
});
