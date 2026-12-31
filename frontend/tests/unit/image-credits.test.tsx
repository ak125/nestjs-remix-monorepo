import { cleanup, render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it } from "vitest";
import {
  ImageCredits,
  type ImageCredit,
} from "~/components/content/ImageCredits";
import { ImageCreditsLink } from "~/components/content/ImageCreditsLink";
import { PhotoCreditsSection } from "~/components/content/PhotoCreditsSection";
import { type R1ImageItem, type R1ImagesBySlot } from "~/types/r1-images.types";
import { hasShownR1ImageCredits } from "~/utils/r1-builders";

afterEach(cleanup);

const BY_SA = "https://creativecommons.org/licenses/by-sa/4.0/";

const photo = (auteur: string, id = "1", more: Partial<ImageCredit> = {}) => ({
  auteur,
  source: `https://exemple.test/${id}`,
  licence: "CC BY 4.0",
  lien_licence: "https://creativecommons.org/licenses/by/4.0/",
  retouchee: true,
  ...more,
});
const video = (auteur: string, id: string, more: Partial<ImageCredit> = {}) =>
  photo(auteur, id, {
    source: `https://www.youtube.com/watch?v=${id}`,
    licence: "CC BY",
    ...more,
  });
const shared = (auteur: string, id = "1", more: Partial<ImageCredit> = {}) =>
  photo(auteur, id, { licence: "CC BY-SA 4.0", lien_licence: BY_SA, ...more });

const text = (credits?: ImageCredit[]) => {
  const { container } = render(<ImageCredits credits={credits} />);
  return container.textContent?.replace(/\u{a0}/gu, " ");
};
const href = (name: string) =>
  screen.getByRole("link", { name }).getAttribute("href");

describe("crédit des photos", () => {
  it("n'affiche rien sans auteur à citer", () => {
    expect(text([])).toBe("");
    expect(text()).toBe("");
  });

  it("vidéos et photo sous licence partagée : une seule phrase d'ouverture", () => {
    expect(
      text([
        shared("Trois"),
        video("Un", "a"),
        shared("Trois"),
        video("Deux", "b"),
      ]),
    ).toBe(
      "Photos retouchées. Images de vidéos YouTube (CC BY) : Un ; Deux. Trois (CC BY-SA 4.0), publiée sous la même licence.",
    );
    expect(href("Un")).toBe("https://www.youtube.com/watch?v=a");
    expect(href("Deux")).toBe("https://www.youtube.com/watch?v=b");
    expect(href("Trois")).toBe("https://exemple.test/1");
    expect(href("CC BY")).toBe("https://creativecommons.org/licenses/by/4.0/");
    expect(href("CC BY-SA 4.0")).toBe(BY_SA);
  });

  it("accorde au pluriel plusieurs photos sous licence partagée", () => {
    expect(text([shared("Un"), shared("Deux", "2")])).toBe(
      "Photos retouchées. Un ; Deux (CC BY-SA 4.0), publiées sous la même licence.",
    );
    cleanup();
    expect(text([shared("Un"), shared("Un", "2")])).toBe(
      "Photos retouchées. Un, sources 1, 2 (CC BY-SA 4.0), publiées sous la même licence.",
    );
  });

  it("titre connu : le titre porte le lien, un lien par vidéo", () => {
    expect(
      text([
        video("Un", "a", { titre: "Changer un démarreur" }),
        video("Un", "b", { titre: "Tester un démarreur" }),
        video("Un", "a", { titre: "Changer un démarreur" }),
        video("Deux", "c", { titre: "Démonter un pignon" }),
      ]),
    ).toBe(
      "Photos retouchées. Images de vidéos YouTube (CC BY) : Un, « Changer un démarreur », « Tester un démarreur » ; Deux, « Démonter un pignon ».",
    );
    expect(href("Changer un démarreur")).toBe(
      "https://www.youtube.com/watch?v=a",
    );
    expect(href("Tester un démarreur")).toBe(
      "https://www.youtube.com/watch?v=b",
    );
    expect(screen.queryByRole("link", { name: "Un" })).toBeNull();
  });

  it("un titre sur deux : la source sans titre garde son lien", () => {
    expect(text([photo("Un", "1", { titre: "Titre" }), photo("Un", "2")])).toBe(
      "Photos retouchées. Un, « Titre », source 1 (CC BY 4.0).",
    );
    expect(href("Un, source 1")).toBe("https://exemple.test/2");
  });

  it("version de licence non établie : lien sans rel=license", () => {
    const aide = "https://support.google.com/youtube/answer/2797468";
    text([video("Un", "a", { lien_licence: aide }), photo("Deux")]);
    const rel = (name: string) =>
      screen.getByRole("link", { name }).getAttribute("rel");
    expect(rel("CC BY")).toBeNull();
    expect(rel("CC BY 4.0")).toBe("license");
  });

  it("sépare deux versions de la licence partagée", () => {
    const v3 = {
      licence: "CC BY-SA 3.0",
      lien_licence: "https://creativecommons.org/licenses/by-sa/3.0/",
    };
    expect(
      text([shared("Un"), shared("Deux", "2", v3), shared("Trois", "3", v3)]),
    ).toBe(
      "Photos retouchées. Un (CC BY-SA 4.0), publiée sous la même licence. Deux ; Trois (CC BY-SA 3.0), publiées sous la même licence.",
    );
  });

  it("ne parle pas de licence partagée pour une autre licence", () => {
    expect(text([photo("Un")])).toBe("Photos retouchées. Un (CC BY 4.0).");
  });

  it("ne dit jamais retouchée une photo qui ne l'est pas", () => {
    const untouched = { retouchee: false };
    expect(text([shared("Un", "1", untouched)])).toBe(
      "Photos sans retouche. Un (CC BY-SA 4.0).",
    );
    cleanup();
    const { container } = render(
      <ImageCredits
        credits={[
          video("Un", "a"),
          video("Un", "b", untouched),
          photo("Deux", "2", untouched),
        ]}
      />,
    );
    expect(
      [...container.querySelectorAll("p")].map((line) =>
        line.textContent?.replace(/\u{a0}/gu, " "),
      ),
    ).toEqual([
      "Photos retouchées. Images de vidéos YouTube (CC BY) : Un.",
      "Photos sans retouche. Images de vidéos YouTube (CC BY) : Un. Deux (CC BY 4.0).",
    ]);
  });
});

describe("lien « Crédits photos »", () => {
  const link = (shown?: boolean) =>
    render(
      <MemoryRouter>
        <ImageCreditsLink pgId={7} shown={shown} />
      </MemoryRouter>,
    ).container;

  it("mène à la gamme dans les mentions légales, sans nommer personne", () => {
    expect(link(true).textContent).toBe("Crédits photos");
    expect(href("Crédits photos")).toBe("/mentions-legales#credits-photos-7");
  });

  it("n'apparaît pas sans auteur à citer", () => {
    expect(link(false).textContent).toBe("");
    expect(link().textContent).toBe("");
  });

  it("page R1 : ne compte que les photos affichées", () => {
    const image = (slot: string, credited?: boolean) =>
      ({
        slot,
        path: "p",
        alt: "a",
        caption: null,
        aspect: "4:3",
        credited,
      }) as R1ImageItem;
    const hors = {
      OG: image("OG", true),
      BOX: image("BOX", true),
      PRICE: image("PRICE", true),
    };
    expect(hasShownR1ImageCredits(hors as R1ImagesBySlot)).toBe(false);
    expect(
      hasShownR1ImageCredits({
        ...hors,
        HERO: image("HERO", false),
        TYPES: image("TYPES", true),
      } as R1ImagesBySlot),
    ).toBe(true);
    expect(hasShownR1ImageCredits(undefined)).toBe(false);
  });
});

describe("section « Crédits photos » des mentions légales", () => {
  it("une entrée par gamme, à l'ancre visée par le lien", () => {
    const { container } = render(
      <PhotoCreditsSection
        gammes={[
          { pgId: 7, gamme: "Filtre à huile", credits: [shared("Un")] },
          { pgId: 8, gamme: "Filtre à air", credits: [video("Deux", "b")] },
        ]}
      />,
    );
    const entry = container.querySelector("#credits-photos-7");
    expect(entry?.textContent?.replace(/\u{a0}/gu, " ")).toBe(
      "Filtre à huilePhotos retouchées. Un (CC BY-SA 4.0), publiée sous la même licence.",
    );
    expect(container.querySelector("#credits-photos-8")).not.toBeNull();
  });

  it("dit d'abord que les photos sont retouchées, sans aval des auteurs", () => {
    const { container } = render(
      <PhotoCreditsSection
        gammes={[{ pgId: 7, gamme: "Filtre à huile", credits: [shared("Un")] }]}
      />,
    );
    expect(
      container.querySelector("h2 + p")?.textContent?.replace(/\s+/gu, " "),
    ).toBe(
      "Les photos de nos guides et de nos pages gamme viennent des auteurs cités ci-dessous. Elles ont été retouchées : recadrage, lumière, détourage, marques et textes effacés. Leurs auteurs n'ont pas validé ces retouches et ne recommandent pas AutoMecanik.",
    );
  });

  it("domaine public : nommé avec son fichier d'origine, hors des vidéos", () => {
    const fichier = "https://commons.wikimedia.org/wiki/File:Un.jpg";
    const { container } = render(
      <PhotoCreditsSection
        gammes={[
          {
            pgId: 7,
            gamme: "Filtre à huile",
            credits: [
              photo("Un", "1", {
                source: fichier,
                licence: "domaine public",
                lien_licence: fichier,
              }),
              video("Deux", "b"),
            ],
          },
        ]}
      />,
    );
    expect(
      container
        .querySelector("#credits-photos-7 p")
        ?.textContent?.replace(/\u{a0}/gu, " "),
    ).toBe(
      "Photos retouchées. Images de vidéos YouTube (CC BY) : Deux. Un (domaine public).",
    );
    expect(href("domaine public")).toBe(fichier);
  });

  it("dit qu'une lecture a échoué, et se tait si personne n'est à citer", () => {
    const { container, rerender } = render(
      <PhotoCreditsSection gammes={null} />,
    );
    expect(container.textContent).toContain("ne peuvent pas être affichés");
    rerender(<PhotoCreditsSection gammes={[]} />);
    expect(container.textContent).toBe("");
  });
});
