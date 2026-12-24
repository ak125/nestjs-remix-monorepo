/** Regression du contrat SQL : tnc_code contient le pays, tnc_cnit les identifiants.
 * Les agregats melangent les origines : ne pas qualifier tous les numeros de CNIT. */

import { act, fireEvent, render, screen } from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";

import { transformRpcToLoaderData } from "~/components/vehicle/r8/r8-transform";
import { type R8Content } from "~/components/vehicle/r8/r8.types";
import VehicleDetailPage from "~/routes/constructeurs.$brand.$model.$type";

const PARAMS = {
  brand: "renault-140",
  model: "clio-iii-140004",
  type: "1-5-dci-34189.html",
};

/** Payload RPC R8 minimal, forme `build_vehicle_page_payload`. */
function makeRpc(
  overrides: { mine_codes?: string[]; cnit_codes?: string[] | null } = {},
) {
  return {
    vehicle: {
      marque_id: 140,
      marque_alias: "renault",
      marque_name: "RENAULT",
      modele_id: 140004,
      modele_alias: "clio-iii",
      modele_name: "Clio III",
      type_id: 34189,
      type_alias: "1-5-dci",
      type_name: "1.5 dCi",
      type_power_ps: "90",
      type_body: "Berline",
      type_fuel: "Diesel",
      type_month_from: "06",
      type_year_from: "2005",
      type_month_to: null,
      type_year_to: null,
    },
    motor_codes: ["K9K 766"],
    mine_codes: ["D", "F"],
    cnit_codes: ["M10RENVP000A123", "3333161"],
    catalog: { families: [] },
    popular_parts: [],
    seo_validation: { is_indexable: true },
    ...overrides,
  };
}

function renderRoute(rpc: ReturnType<typeof makeRpc>) {
  return renderLoaderData(transformRpcToLoaderData(rpc, PARAMS));
}

/** Rend la route avec un LoaderData fourni tel quel (sans passer par le transform). */
function renderLoaderData(loaderData: unknown) {
  const Stub = createRoutesStub([
    {
      path: "/",
      Component: VehicleDetailPage,
      HydrateFallback: () => null,
      loader: () => loaderData,
    },
  ]);
  return render(<Stub initialEntries={["/"]} />);
}

/** Cellule de valeur de la ligne « Références d’identification » (null si la ligne est absente). */
function identificationCell(): HTMLElement | null {
  const label = screen.queryByText("Références d’identification");
  if (!label) return null;
  const row = label.closest("tr");
  return (row?.querySelectorAll("td")[1] as HTMLElement | undefined) ?? null;
}

function faqJsonLd(container: HTMLElement):
  | {
      mainEntity: Array<{ name: string; acceptedAnswer: { text: string } }>;
    }
  | undefined {
  const scripts = Array.from(
    container.querySelectorAll('script[type="application/ld+json"]'),
  ).map((s) => JSON.parse(s.textContent || "{}"));
  const faq = scripts.find((s) => s["@type"] === "FAQPage");
  return faq;
}

const clipboardDescriptor = Object.getOwnPropertyDescriptor(
  navigator,
  "clipboard",
);
afterEach(() => {
  vi.restoreAllMocks();
  if (clipboardDescriptor)
    Object.defineProperty(navigator, "clipboard", clipboardDescriptor);
  else Reflect.deleteProperty(navigator, "clipboard");
});

describe("R8 transform — `mine_codes` (tnc_code = pays D/F) n'est plus propagé", () => {
  it("ne produit ni `mine_codes` ni `mine_codes_formatted` ; `cnit_codes_formatted` inchangé", () => {
    const data = transformRpcToLoaderData(makeRpc(), PARAMS);
    expect(data.vehicle).not.toHaveProperty("mine_codes");
    expect(data.vehicle).not.toHaveProperty("mine_codes_formatted");
    expect(data.vehicle.cnit_codes).toEqual(["M10RENVP000A123", "3333161"]);
    expect(data.vehicle.cnit_codes_formatted).toBe("M10RENVP000A123, 3333161");
  });
});

/** Trois questions communes, aucune tirée des identifiants du catalogue. */
function expectCommonFaqOnly(container: HTMLElement) {
  const section = container.querySelector('[data-section="S_FAQ"]');
  expect(section?.querySelectorAll("details")).toHaveLength(3);
  expect(section?.textContent).not.toMatch(
    /M10RENVP000A123|3333161|CNIT|mine/i,
  );
}

describe("R8 route — rendu réel : seuls les numéros `tnc_cnit` sont affichés", () => {
  it("ligne « Références d’identification » = numéros du catalogue, sans préfixe « D, F / »", async () => {
    renderRoute(makeRpc());
    await screen.findByText("Références d’identification");
    const cell = identificationCell();
    expect(cell?.textContent).toBe("M10RENVP000A123, 3333161");
    expect(cell?.textContent).not.toMatch(/\bD\b|\bF\b/);
  });

  it("codes, références et lien d'assistance visibles sans clic dans la fiche", async () => {
    const { container } = renderRoute(makeRpc());
    await screen.findByText("Références d’identification");
    expect(identificationCell()?.closest("details")).toBeNull();
    const help = [...container.querySelectorAll("#fiche a")].find(
      (a) => a.textContent === "Contacter notre assistance",
    );
    expect(help?.getAttribute("href")).toBe("/contact");
    expect(help?.closest("details")).toBeNull();
  });

  it("les identifiants du catalogue ne créent pas une FAQ éditoriale", async () => {
    const { container } = renderRoute(makeRpc());
    await screen.findByText("Références d’identification");
    expect(identificationCell()?.textContent).toBe("M10RENVP000A123, 3333161");
    expectCommonFaqOnly(container);
    expect(faqJsonLd(container)).toBeUndefined();
  });

  it("bouton « Copier » : copie les numéros du catalogue", async () => {
    const writeText = vi.fn().mockResolvedValue(undefined);
    Object.defineProperty(navigator, "clipboard", {
      value: { writeText },
      configurable: true,
    });
    renderRoute(makeRpc());
    await screen.findByText("Références d’identification");
    const button = identificationCell()?.querySelector("button");
    expect(button).toBeTruthy();
    await act(async () => {
      fireEvent.click(button!);
    });
    expect(writeText).toHaveBeenCalledWith("M10RENVP000A123, 3333161");
  });

  it("page « D seul » : les numéros restent affichés, le code pays « D » disparaît", async () => {
    renderRoute(makeRpc({ mine_codes: ["D"], cnit_codes: ["0603AAA"] }));
    await screen.findByText("Références d’identification");
    expect(identificationCell()?.textContent).toBe("0603AAA");
  });

  it.each([
    { label: "tableau vide", codes: [] },
    { label: "null", codes: null },
    { label: "absent", codes: undefined },
  ])(
    "sans identifiants ($label), n’affiche ni ligne ni question malgré le pays",
    async ({ codes }) => {
      const { container } = renderRoute(
        makeRpc({ mine_codes: ["F"], cnit_codes: codes }),
      );
      await screen.findByRole("heading", { level: 1 });
      expect(screen.queryByText("Références d’identification")).toBeNull();
      expect(screen.queryByText("Type mine / CNIT")).toBeNull();
      expectCommonFaqOnly(container);
      expect(faqJsonLd(container)).toBeUndefined();
    },
  );
});

describe("R8 route seule — un LoaderData qui porterait encore `mine_codes_formatted` n'est pas rendu", () => {
  /**
   * LoaderData « legacy » injecté directement dans la route : il réintroduit
   * `mine_codes` / `mine_codes_formatted` (retirés du type `VehicleData`) pour
   * vérifier que la route elle-même ne les lit plus, indépendamment du transform.
   */
  function legacyLoaderData(vehicleOverrides: Record<string, unknown>) {
    const data = transformRpcToLoaderData(makeRpc(), PARAMS);
    return {
      ...data,
      vehicle: {
        ...data.vehicle,
        mine_codes: ["D", "F"],
        mine_codes_formatted: "D, F",
        ...vehicleOverrides,
      },
    };
  }

  it("cellule et bouton « Copier » = numéros du catalogue, sans FAQ inventée", async () => {
    const writeText = vi.fn().mockResolvedValue(undefined);
    Object.defineProperty(navigator, "clipboard", {
      value: { writeText },
      configurable: true,
    });
    const { container } = renderLoaderData(legacyLoaderData({}));
    await screen.findByText("Références d’identification");
    const cell = identificationCell();
    expect(cell?.textContent).toBe("M10RENVP000A123, 3333161");

    expect(faqJsonLd(container)).toBeUndefined();

    await act(async () => {
      fireEvent.click(cell!.querySelector("button")!);
    });
    expect(writeText).toHaveBeenCalledWith("M10RENVP000A123, 3333161");
  });

  it("`mine_codes_formatted` seul (aucun numéro CNIT) : ni ligne ni question d’identification", async () => {
    const { container } = renderLoaderData(
      legacyLoaderData({
        mine_codes: ["F"],
        mine_codes_formatted: "F",
        cnit_codes: [],
        cnit_codes_formatted: "",
      }),
    );
    await screen.findByRole("heading", { level: 1 });
    expect(screen.queryByText("Références d’identification")).toBeNull();
    expect(screen.queryByText("Type mine / CNIT")).toBeNull();
    // Les questions communes restent ; aucune n'est tirée du code mine.
    expect(
      container.querySelectorAll('[data-section="S_FAQ"] details'),
    ).toHaveLength(3);
    expect(faqJsonLd(container)).toBeUndefined();
  });
});

const REVIEWED = { reviewed_by: "relecteur", reviewed_at: "2026-12-24" };

/** Format produit par R8VehicleEnricherService : introduction, puis **question** et réponse. */
function dedicatedFaq(
  renderedText: string,
  review: { reviewed_by?: string; reviewed_at?: string } = REVIEWED,
): R8Content {
  return {
    h1: "Pièces pour Renault Clio III 1.5 dCi",
    metaTitle: "Pièces Renault Clio III",
    metaDescription: "Catalogue Renault Clio III",
    seoDecision: "INDEX",
    diversityScore: 1,
    blocks: [
      {
        id: "dedicated-faq",
        type: "dedicated_faq",
        title: "Questions fréquentes",
        renderedText,
        specificityWeight: 1,
        ...review,
      },
    ],
  };
}

function renderWithFaq(r8Content: R8Content | null | undefined) {
  return renderLoaderData({
    ...transformRpcToLoaderData(makeRpc(), PARAMS),
    r8Content,
  });
}

const EDITORIAL_PAIRS = [
  {
    question: "Quel code moteur figure dans ce catalogue ?",
    answer: "Le catalogue associe le code K9K 766 à cette motorisation.",
  },
  {
    question: "Quelles références d’identification sont disponibles ?",
    answer:
      "Les références sont M10RENVP000A123 et 3333161. Elles proviennent du catalogue véhicule.",
  },
  {
    question: "Où se trouve la plaque constructeur ?",
    answer: "Dans le compartiment moteur.",
  },
];

const EDITORIAL_TEXT = `Introduction éditoriale de cette motorisation.
Cette introduction ne doit pas devenir une question.

**${EDITORIAL_PAIRS[0].question}**
${EDITORIAL_PAIRS[0].answer}

**${EDITORIAL_PAIRS[1].question}**
Les références sont M10RENVP000A123 et 3333161.
Elles proviennent du catalogue véhicule.

**${EDITORIAL_PAIRS[2].question}**
${EDITORIAL_PAIRS[2].answer}`;

/** Texte du générateur d'un ancien contenu R8, avec trois paires bien formées. */
const OLD_TEXT = `FAQ dédiée à la motorisation.

**Quelle est la différence entre la 86 ch et la 106 ch ?**
Même code moteur mais turbo différent.

**Quand changer la courroie de distribution ?**
90 000 km ou 5 ans.

**Quels délais de livraison ?**
Livraison standard 24-48h.`;

describe("R8 FAQ — trois questions relues du véhicule, sinon les communes", () => {
  it.each<[string, R8Content | null | undefined]>([
    ["contenu absent", undefined],
    ["contenu null", null],
    ["aucun bloc", { ...dedicatedFaq(""), blocks: [] }],
    [
      "autre type de bloc",
      {
        ...dedicatedFaq(EDITORIAL_TEXT),
        blocks: dedicatedFaq(EDITORIAL_TEXT).blocks.map((b) => ({
          ...b,
          type: "maintenance_context",
          title: "Contexte d’entretien",
        })),
      },
    ],
    ["FAQ vide", dedicatedFaq("")],
    ["ancien texte non relu", dedicatedFaq(OLD_TEXT, {})],
    ["relecteur sans date", dedicatedFaq(OLD_TEXT, { reviewed_by: "x" })],
    [
      "date de relecture invalide",
      dedicatedFaq(OLD_TEXT, { reviewed_by: "x", reviewed_at: "oui" }),
    ],
    [
      "relecteur vide",
      dedicatedFaq(OLD_TEXT, { ...REVIEWED, reviewed_by: " " }),
    ],
    [
      "deux paires relues",
      dedicatedFaq(
        "**Question un ?**\nRéponse.\n\n**Question deux ?**\nRéponse.",
      ),
    ],
    [
      "quatre paires relues",
      dedicatedFaq(`${EDITORIAL_TEXT}\n\n**Question quatre ?**\nRéponse.`),
    ],
    [
      "réponse coupée par un paragraphe libre",
      dedicatedFaq(`${EDITORIAL_TEXT}\n\nSuite de la réponse.`),
    ],
    [
      "texte non structuré",
      dedicatedFaq("Introduction\nSuite\n\nContexte\nSuite du contexte"),
    ],
    ["une seule paire", dedicatedFaq("**Question unique ?**\nRéponse dédiée.")],
    [
      "introduction et une seule paire",
      dedicatedFaq(
        "Introduction\nSuite de l’introduction\n\n**Question unique ?**\nRéponse dédiée.",
      ),
    ],
    [
      "questions sans réponses",
      dedicatedFaq("**Question un ?**\n\n**Question deux ?**"),
    ],
    [
      "questions vides",
      dedicatedFaq("** **\nRéponse un.\n\n****\nRéponse deux."),
    ],
  ])(
    "%s : les trois questions communes seules, sans FAQPage",
    async (_name, content) => {
      const { container } = renderWithFaq(content);
      await screen.findByRole("heading", { level: 1 });
      const section = container.querySelector('[data-section="S_FAQ"]');
      expect(section?.querySelectorAll("details")).toHaveLength(3);
      for (const { question } of EDITORIAL_PAIRS)
        expect(section?.textContent).not.toContain(question);
      expect(section?.textContent).not.toMatch(
        /Question unique|Question un|106 ch|courroie|24-48h/,
      );
      expect(section?.textContent).toContain("numéro d’identification");
      expect(faqJsonLd(container)).toBeUndefined();
      expect(identificationCell()?.textContent).toBe(
        "M10RENVP000A123, 3333161",
      );
    },
  );

  it.each(["LF", "CRLF"])(
    "%s : trois questions relues remplacent les communes, sans FAQPage",
    async (lineEnding) => {
      const text =
        lineEnding === "CRLF"
          ? EDITORIAL_TEXT.replace(/\n/g, "\r\n")
          : EDITORIAL_TEXT;
      const { container } = renderWithFaq(dedicatedFaq(text));
      await screen.findByRole("heading", { name: "Questions fréquentes" });
      const section = container.querySelector<HTMLElement>(
        '[data-section="S_FAQ"]',
      );
      expect(section).not.toBeNull();
      expect(faqJsonLd(container)).toBeUndefined();
      const volets = [...section!.querySelectorAll("details")];
      expect(volets).toHaveLength(3);
      EDITORIAL_PAIRS.forEach(({ question, answer }, i) => {
        expect(volets[i].querySelector("summary")?.textContent).toBe(question);
        expect(volets[i].querySelector("p")?.textContent).toBe(answer);
      });
      expect(section?.textContent).not.toContain("Introduction éditoriale");
      expect(section?.textContent).not.toContain("100% compatibles");
    },
  );
});
