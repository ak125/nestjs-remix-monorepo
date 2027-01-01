/** « Visuel généré par IA » : texte visible, relié à l'image, seulement quand la base le dit. */
import { cleanup, render, screen } from "@testing-library/react";
import { type ReactElement } from "react";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";

import { ConseilSections } from "~/components/blog/conseil/ConseilSections";
import { GuideReading } from "~/components/blog/conseil/GuideReading";
import GammeHero from "~/components/gamme/GammeHero";
import { R1SlotImage } from "~/components/pieces/R1SlotImage";
import { type AiMention } from "~/types/r1-images.types";

vi.mock("~/components/vehicle/VehicleSelector", () => ({
  default: () => null,
}));
afterEach(cleanup);

const GENEREE = "Visuel généré par IA";
const MODIFIEE = "Photo modifiée par IA";
const src = "https://exemple.test/a.webp";
const hero = (props: object) => (
  <GammeHero
    gammeName="Plaquette"
    breadcrumbs={[]}
    kpis={{ motorisationsCount: 0, modelsCount: 0, equipCount: 0 }}
    {...props}
  />
);
const section = (step?: number) => (aiMention?: AiMention) => (
  <ConseilSections
    sections={[
      {
        title: "Dépose",
        content: "<ol><li>Un.</li><li>Deux.</li><li>Trois.</li></ol>",
        sectionType: "S4_DEPOSE",
        order: null,
        qualityScore: null,
        sources: [],
        image: {
          src,
          alt: "Plaquette",
          aspectRatio: "4:3",
          loading: "lazy",
          aiMention,
          ...(step && { step }),
        },
      },
    ]}
  />
);

const PLACES: [string, (aiMention?: AiMention) => ReactElement][] = [
  [
    "grand titre de la R1",
    (ai) =>
      hero({
        r1HeroPath: "a.webp",
        r1HeroAlt: "Plaquette",
        r1HeroAiMention: ai,
      }),
  ],
  [
    "bloc de la R1",
    (ai) => <R1SlotImage path="a.webp" alt="Plaquette" aiMention={ai} />,
  ],
  [
    "ouverture de la R3",
    (ai) => (
      <GuideReading
        title="Guide"
        photo={{ src, alt: "Plaquette", aiMention: ai }}
        badges={[]}
        chapters={[]}
      />
    ),
  ],
  ["section de la R3", section()],
  ["étape de la R3", section(2)],
];

describe.each(PLACES)("%s", (_place, view) => {
  it.each([
    ["generee", GENEREE],
    ["modifiee", MODIFIEE],
  ] as const)(
    "image %s : « %s », visible et reliée à l'image",
    (kind, text) => {
      render(<MemoryRouter>{view(kind)}</MemoryRouter>);
      const mention = screen.getByText(text);
      const image = screen.getByAltText("Plaquette");
      expect(mention.closest("details, [hidden], .sr-only")).toBeNull();
      expect(image.getAttribute("aria-describedby")).toBe(mention.id);
    },
  );

  it("autre image : aucune mention", () => {
    render(<MemoryRouter>{view()}</MemoryRouter>);
    expect(screen.queryByText(/par IA/)).toBeNull();
    expect(
      screen.getByAltText("Plaquette").hasAttribute("aria-describedby"),
    ).toBe(false);
  });
});

it("ouverture de la R3 : la ligne suit le cadre, jamais posée sur l'image", () => {
  render(<MemoryRouter>{PLACES[2][1]("generee")}</MemoryRouter>);
  const cadre = screen.getByAltText("Plaquette").closest("header");
  expect(cadre?.contains(screen.getByText(GENEREE))).toBe(false);
  expect(cadre?.nextElementSibling?.textContent).toBe(GENEREE);
});

it("grand titre sans photo choisie : l'image du catalogue ne porte pas la mention", () => {
  render(
    <MemoryRouter>
      {hero({ pgPic: "b.webp", r1HeroAiMention: "generee" })}
    </MemoryRouter>,
  );
  expect(screen.queryByText(GENEREE)).toBeNull();
});
