/**
 * Page conseil (R3) : une photo qui porte un numéro d'étape s'affiche dans
 * cette étape ; les autres restent sous le texte, comme avant.
 */
import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it } from "vitest";
import { ConseilSections } from "~/components/blog/conseil/ConseilSections";
import { type GammeConseilImage } from "~/components/blog/conseil/section-config";

afterEach(cleanup);

const photo = (alt: string, step?: number): GammeConseilImage => ({
  src: `https://exemple.test/${encodeURIComponent(alt)}.webp`,
  alt,
  caption: `Légende ${alt}`,
  aspectRatio: "4:3",
  loading: "lazy",
  ...(step && { step }),
});

const show = (content: string, ...photos: GammeConseilImage[]) =>
  render(
    <MemoryRouter>
      <ConseilSections
        sections={[
          {
            title: "Dépose",
            content,
            sectionType: "S4_DEPOSE",
            order: null,
            qualityScore: null,
            sources: [],
            image: photos[0],
            moreImages: photos.slice(1),
          },
        ]}
      />
    </MemoryRouter>,
  ).container;

/** Pour chaque photo affichée : numéro affiché de son étape, ou null sous le texte. */
const places = (container: HTMLElement) =>
  [...container.querySelectorAll("figure img")]
    .filter((img) => !img.closest("[hidden]"))
    .map((img) => [
      img.getAttribute("alt"),
      img.closest("li")?.querySelector("span")?.textContent ?? null,
    ]);

const STEPS =
  "<p>En atelier.</p><ol><li><b>Lever.</b> Un.</li><li><b>Sortir.</b> Deux.</li><li><b>Retirer.</b> Trois.</li><li><b>Ranger.</b> Quatre.</li></ol>";

describe("photos des étapes", () => {
  it("chaque photo numérotée dans son étape, avec sa légende, une seule fois", () => {
    const container = show(STEPS, photo("b", 2), photo("libre"), photo("d", 4));
    expect(places(container)).toEqual([
      ["b", "2"],
      ["d", "4"],
      ["libre", null],
    ]);
    expect(screen.getByText("Légende b").closest("li")).not.toBeNull();
  });

  it("plusieurs photos pour une étape : l'ordre reçu est gardé", () => {
    expect(places(show(STEPS, photo("x", 2), photo("y", 2)))).toEqual([
      ["x", "2"],
      ["y", "2"],
    ]);
  });

  it("sans numéro : même affichage qu'une photo non placée", () => {
    const container = show(STEPS, photo("a"), photo("b"));
    expect(places(container)).toEqual([
      ["a", null],
      ["b", null],
    ]);
  });

  it("numéro sans étape correspondante : la photo reste sous le texte", () => {
    expect(places(show(STEPS, photo("a", 9)))).toEqual([["a", null]]);
    cleanup();
    // Deux listes : la section n'est pas lue étape par étape.
    const two = "<ol><li>Un</li></ol><p>Note</p><ol><li>Deux</li></ol>";
    expect(places(show(two, photo("a", 1)))).toEqual([["a", null]]);
  });

  it("montages : la photo suit le montage choisi et son étape", () => {
    const mounting = (name: string, last: string) =>
      `<section data-mounting><h3>${name}</h3><ol><li><strong>Ouvrir</strong> : a</li><li><strong>${last}</strong> : b</li></ol></section>`;
    const container = show(
      mounting("Filtre vissé", "Dévisser") + mounting("Cartouche", "Extraire"),
      photo("Filtre vissé en main", 2),
      photo("Cartouche sortie", 2),
    );
    expect(places(container)).toEqual([["Filtre vissé en main", "2"]]);
    expect(screen.getByText("Dévisser").closest("[hidden]")).toBeNull();
    fireEvent.click(screen.getByRole("radio", { name: /Cartouche/ }));
    expect(places(container)).toEqual([["Cartouche sortie", "2"]]);
  });
});
