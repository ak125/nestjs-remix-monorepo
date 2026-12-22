import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import CatalogueSection from "~/components/home/CatalogueSection";
import { HOME_GAMMES_PREVIEW } from "~/components/home/constants";
import {
  mapBelowFoldData,
  mapBlogArticles,
  mapFamiliesFromSplit,
  mapFamiliesToCatalog,
} from "~/utils/homepage-rpc.mapper";

// Complément KO-2 : une carte de famille annonçait « 5 gammes », en montrait 3,
// puis « +1 autres ». La carte comptait sur 4 gammes d'aperçu quand le chargeur
// en envoie 3, et le nombre annoncé ne venait pas de la liste que la carte ouvre.
// Même chaîne que la route : réponse de getHomepageFamilies →
// mapFamiliesFromSplit → mapFamiliesToCatalog → CatalogueSection.
const gamme = (pg_id: number, family: string) => ({
  pg_id,
  pg_name: `${family} gamme ${pg_id}`,
  pg_alias: `${family.toLowerCase()}-gamme-${pg_id}`,
  pg_img: `${family.toLowerCase()}-${pg_id}.webp`,
});
const family = (mf_id: number, mf_name: string, size: number, extra = {}) => ({
  mf_id,
  mf_name,
  gammes: Array.from({ length: size }, (_, i) =>
    gamme(mf_id * 100 + i, mf_name),
  ),
  ...extra,
});
// Tailles réelles relevées sur DEV : 17, 5, 4, 3, 2 et 1 gammes.
const SIZES: Array<[string, number]> = [
  ["Freinage", 17],
  ["Filtres", 5],
  ["Electrique", 4],
  ["Amortisseur", 3],
  ["Support", 2],
  ["Turbo", 1],
];
const RAW = {
  catalog: {
    families: SIZES.map(([name, size], i) => family(i + 1, name, size)),
  },
};

const card = (name: string) => {
  const title = screen.getByRole("heading", { level: 3, name });
  const root = title.closest("div.group") as HTMLElement | null;
  if (!root) throw new Error(`carte « ${name} » introuvable`);
  return root;
};
const linksOf = (name: string) => card(name).querySelectorAll("a");
const moreOf = (name: string) => card(name).querySelector("button");
const announced = (name: string) => {
  const chip = [...card(name).querySelectorAll("span")].find((s) =>
    /^\d+ gammes?$/.test(s.textContent ?? ""),
  );
  if (!chip) throw new Error(`compteur de « ${name} » introuvable`);
  return chip.textContent;
};

const renderCatalogue = (raw: unknown = RAW) =>
  render(
    <MemoryRouter>
      <CatalogueSection
        families={mapFamiliesToCatalog(mapFamiliesFromSplit(raw))}
      />
    </MemoryRouter>,
  );

const fetchSpy = vi.fn();

beforeEach(() => {
  fetchSpy.mockReset();
  vi.stubGlobal(
    "IntersectionObserver",
    class {
      observe() {}
      unobserve() {}
      disconnect() {}
    },
  );
  vi.stubGlobal("fetch", fetchSpy);
});

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe("compteurs des cartes de famille de l'accueil (KO-2)", () => {
  it.each(SIZES)(
    "« %s », %i gammes : aperçu + « +N » = nombre annoncé",
    (name, size) => {
      renderCatalogue();
      const shown = linksOf(name).length;
      const hidden = size - shown;
      expect(shown).toBe(Math.min(size, HOME_GAMMES_PREVIEW));
      expect(announced(name)).toBe(size > 1 ? `${size} gammes` : "1 gamme");
      if (hidden === 0) {
        expect(moreOf(name)).toBeNull();
      } else {
        expect(moreOf(name)?.textContent).toBe(
          hidden > 1 ? `+${hidden} autres gammes` : "+1 autre gamme",
        );
      }
    },
  );

  it.each(SIZES.filter(([, size]) => size > HOME_GAMMES_PREVIEW))(
    "« %s » dépliée montre ses %i gammes, sans requête, puis revient à l'aperçu",
    (name, size) => {
      renderCatalogue();
      fireEvent.click(moreOf(name)!);
      expect(linksOf(name)).toHaveLength(size);
      expect(
        new Set([...linksOf(name)].map((a) => a.getAttribute("href"))).size,
      ).toBe(size);
      expect(moreOf(name)?.textContent).toBe("Voir moins");
      expect(moreOf(name)?.getAttribute("aria-expanded")).toBe("true");
      expect(fetchSpy).not.toHaveBeenCalled();

      fireEvent.click(moreOf(name)!);
      expect(linksOf(name)).toHaveLength(HOME_GAMMES_PREVIEW);
      expect(announced(name)).toBe(`${size} gammes`);
    },
  );

  it("n'annonce pas un total que la carte ne peut pas montrer", () => {
    // Le total transmis (9) dépasse la liste reçue (5) : la carte annonce 5.
    renderCatalogue({
      catalog: { families: [family(1, "Filtres", 5, { gammes_count: 9 })] },
    });
    expect(announced("Filtres")).toBe("5 gammes");
    expect(moreOf("Filtres")?.textContent).toBe("+2 autres gammes");
  });
});

describe("photo des conseils de l'accueil (KO-2)", () => {
  const article = (pg_alias: string) => ({
    ba_id: 1,
    ba_title: `Conseil ${pg_alias}`,
    ba_alias: `conseil-${pg_alias}`,
    pg_alias,
    pg_name: pg_alias,
  });
  const fifth = RAW.catalog.families[1].gammes[4]; // 5e gamme de « Filtres »

  it("trouve l'image d'une gamme placée après l'aperçu de sa famille", () => {
    const { blogArticles } = mapBelowFoldData(
      { blog_articles: [article(fifth.pg_alias)] },
      RAW,
    );
    expect(mapBlogArticles(blogArticles)[0].img).toBe(
      `/img/uploads/articles/gammes-produits/catalogue/${fifth.pg_img}`,
    );
  });

  it("laisse l'article sans image quand la gamme n'en a pas", () => {
    const { blogArticles } = mapBelowFoldData(
      { blog_articles: [article("gamme-inconnue")] },
      RAW,
    );
    expect(mapBlogArticles(blogArticles)[0].img).toBeUndefined();
    // Sans réponse des familles, l'article reste affichable, sans image.
    expect(
      mapBlogArticles(
        mapBelowFoldData({ blog_articles: [article(fifth.pg_alias)] })
          .blogArticles,
      )[0].img,
    ).toBeUndefined();
  });
});
