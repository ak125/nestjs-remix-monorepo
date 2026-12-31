import { cleanup, render } from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";

import GammeHero from "~/components/gamme/GammeHero";
import { meta } from "~/routes/pieces.$slug";
import { IMAGE_CONFIG } from "~/utils/image-optimizer";

vi.mock("~/components/vehicle/VehicleSelector", () => ({
  default: () => null,
}));
afterEach(cleanup);

const HERO = "articles/gammes-produits/r1/filtre-a-huile.webp";
const PG_PIC =
  "/img/uploads/articles/gammes-produits/catalogue/disque-de-frein.webp";

/** Préchargements d'image que la route place dans l'en-tête. */
const preloads = (pg_pic: string, heroPath?: string) =>
  (
    meta({
      loaderData: {
        status: 200,
        content: { pg_name: "Filtre à huile", pg_pic },
        r1Images: heroPath ? { HERO: { path: heroPath } } : undefined,
      },
      location: { pathname: "/pieces/filtre-a-huile-7.html" },
    } as unknown as Parameters<typeof meta>[0]) as Record<string, string>[]
  ).filter((tag) => tag.rel === "preload" && tag.as === "image");

const shownSource = (pgPic: string, heroPath?: string) =>
  render(
    <MemoryRouter>
      <GammeHero
        gammeName="Filtre à huile"
        pgPic={pgPic}
        r1HeroPath={heroPath}
        breadcrumbs={[]}
        kpis={{ motorisationsCount: 0, modelsCount: 0, equipCount: 0 }}
      />
    </MemoryRouter>,
  ).container.querySelector("picture source");

describe("préchargement de la photo du haut", () => {
  it.each([
    ["photo R1", PG_PIC, HERO],
    ["photo du catalogue", PG_PIC, undefined],
  ])("%s : l'adresse préchargée est celle affichée", (_cas, pgPic, hero) => {
    const [preload, ...others] = preloads(pgPic, hero);
    const source = shownSource(pgPic, hero);
    expect(others).toEqual([]);
    expect(preload.imageSrcSet).toContain(hero ?? "disque-de-frein.webp");
    expect(preload.imageSrcSet).toBe(source?.getAttribute("srcset"));
    expect(preload.imageSizes).toBe(source?.getAttribute("sizes"));
    expect(preload.type).toBe(source?.getAttribute("type"));
  });

  it("téléphone à écran dense : une version de 1080 px existe", () => {
    expect(shownSource(PG_PIC, HERO)?.getAttribute("srcset")).toContain(
      " 1080w",
    );
  });

  it.each([IMAGE_CONFIG.DEFAULT_IMAGE, ""])(
    "gamme sans photo (%s) : aucun préchargement",
    (pgPic) => {
      expect(preloads(pgPic)).toEqual([]);
    },
  );
});
