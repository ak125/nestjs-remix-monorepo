/**
 * Page conseil (R3) : étapes séparées par montage. Le choix est commun à la
 * page, et un montage que la fiche ne décrit pas n'emprunte jamais en silence
 * les étapes d'un autre.
 */
import { existsSync } from "node:fs";
import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it } from "vitest";
import { ConseilSections } from "~/components/blog/conseil/ConseilSections";
import { parseMountings } from "~/components/blog/conseil/section-blocks";
import { type GammeConseil } from "~/components/blog/conseil/section-config";
import {
  mountingDrawing,
  stepDrawings,
} from "~/components/guide/step-drawings";

afterEach(cleanup);

const mounting = (name: string, step: string) =>
  `<section data-mounting data-hint="Aide ${name}"><h3>${name}</h3><ol><li><strong>Titre</strong> : ${step}</li></ol></section>`;
const section = (sectionType: string, content: string): GammeConseil => ({
  title: sectionType,
  content,
  sectionType,
  order: null,
  qualityScore: null,
  sources: [],
});
const show = (...sections: GammeConseil[]) =>
  render(
    <MemoryRouter>
      <ConseilSections sections={sections} />
    </MemoryRouter>,
  );
const visible = (text: string) => !screen.getByText(text).closest("[hidden]");

describe("étapes par montage", () => {
  it("le choix fait à la dépose vaut pour la pose", () => {
    show(
      section(
        "S4_DEPOSE",
        mounting("Vissé", "dépose V") + mounting("Cartouche", "dépose C"),
      ),
      section(
        "S4_REPOSE",
        mounting("Vissé", "pose V") +
          mounting("Cartouche", "pose C") +
          "<aside><p>Prudence.</p></aside><section data-checklist><ul><li>Joint</li><li>Niveau</li></ul></section>",
      ),
    );
    expect(screen.getAllByText("Même choix qu’au démontage")).toHaveLength(1);
    expect([visible("dépose V"), visible("pose C")]).toEqual([true, false]);

    fireEvent.click(screen.getAllByRole("radio", { name: /Cartouche/ })[0]);

    expect([visible("dépose V"), visible("dépose C")]).toEqual([false, true]);
    expect([visible("pose V"), visible("pose C")]).toEqual([false, true]);
    expect(screen.getByText("Prudence.")).toBeTruthy();
    expect(screen.getByText("Avant la remise en service")).toBeTruthy();
    expect(screen.getAllByRole("checkbox")).toHaveLength(2);
  });

  it("un seul montage sourcé : nommé, sans choix, et l'autre est dit absent", () => {
    show(
      section(
        "S4_DEPOSE",
        mounting("Vissé", "dépose V") + mounting("Cartouche", "dépose C"),
      ),
      section("S4_REPOSE", mounting("Vissé", "pose V")),
    );
    expect(screen.getByText(/Montage décrit/).textContent).toContain("Vissé");
    expect(screen.queryByText(/ne décrit pas cette étape/)).toBeNull();
    expect(screen.getAllByRole("radio")).toHaveLength(2);

    fireEvent.click(screen.getByRole("radio", { name: /Cartouche/ }));
    expect(screen.getByText(/ne décrit pas cette étape/)).toBeTruthy();
  });

  it("sans séparation dans la fiche : ni choix, ni liste, ni encart ajoutés", () => {
    show(section("S4_REPOSE", "<ol><li>Visser.</li><li>Contrôler.</li></ol>"));
    expect(screen.queryByRole("radio")).toBeNull();
    expect(screen.queryByRole("checkbox")).toBeNull();
    expect(parseMountings("<ol><li>Visser.</li></ol>")).toBeNull();
  });
});

describe("dessins", () => {
  it("choisis par les mots, jamais deux fois le même, fichiers présents", () => {
    const found = stepDrawings(
      [
        "Préparer le joint",
        "Desserrer le frein",
        "Engager le filtre",
        "Respecter le serrage",
        "Serrer le frein de stationnement",
        "Contrôler le serrage",
        "Placer les joints du couvercle",
        "Installer la cartouche",
        "Serrer au couple",
      ].map((text) => ({ text })),
    );
    expect(found.map((f) => f?.split("/").pop())).toEqual([
      "preparer-joint.svg",
      undefined,
      "engager-piece-vissee.svg",
      "consigne-serrage.svg",
      undefined,
      undefined,
      "placer-joints.svg",
      "inserer-cartouche.svg",
      "serrer-au-couple.svg",
    ]);
    const files = [
      ...found,
      mountingDrawing("Filtre vissé"),
      mountingDrawing("Cartouche"),
    ].filter((f): f is string => !!f);
    expect(files.filter((f) => !existsSync(`public${f}`))).toEqual([]);
    expect(mountingDrawing("Étrier flottant")).toBeUndefined();
  });

  it("cherche le geste dans le texte quand le titre pose une condition", () => {
    expect(
      stepDrawings([
        { title: "Pour un filtre vissé", text: "Enduire le joint d'huile" },
        { title: "Desserrer le filtre", text: "Récupérer l'huile" },
      ]).map((f) => f?.split("/").pop()),
    ).toEqual(["preparer-joint.svg", "cle-desserrer.svg"]);
  });

  it("ne dessine ni un geste interdit, ni un geste lu hors du titre", () => {
    expect(
      stepDrawings([
        { text: "Ne pas huiler le joint" },
        { title: "Desserrer la vis", text: "Couple de serrage à noter" },
      ]),
    ).toEqual([undefined, undefined]);
  });
});

describe("photos selon le montage", () => {
  const photo = (alt: string) => ({
    src: `https://exemple.test/${encodeURIComponent(alt)}.webp`,
    alt,
    aspectRatio: "4:3" as const,
    loading: "lazy" as const,
  });
  const VISSE = "Main posée sur un filtre à huile vissé";
  const JOINT = "Joint d'un filtre à huile vissé neuf";
  const CARTOUCHE = "Cartouche de filtre à huile dans son couvercle";
  const JAUGE = "Main essuyant une jauge d'huile";
  const steps = mounting("Filtre vissé", "a") + mounting("Cartouche", "b");
  const shown = (container: HTMLElement) =>
    [...container.querySelectorAll("figure img")].map((i) =>
      i.getAttribute("alt"),
    );
  const pick = (name: string) =>
    fireEvent.click(
      screen.getAllByRole("radio", { name: new RegExp(name) })[0],
    );

  it("n'affiche que les photos du montage choisi, et celles qui valent pour tous", () => {
    const { container } = show(
      { ...section("S4_DEPOSE", steps), image: photo(VISSE) },
      {
        ...section("S4_REPOSE", steps),
        image: photo(VISSE),
        moreImages: [photo(JOINT), photo(CARTOUCHE)],
      },
      { ...section("S6", steps), image: photo(JAUGE) },
    );
    expect(shown(container)).toEqual([VISSE, VISSE, JOINT, JAUGE]);
    pick("Cartouche");
    // Dépose : aucune photo de cartouche, donc aucune photo.
    expect(shown(container)).toEqual([CARTOUCHE, JAUGE]);
    pick("Filtre vissé");
    expect(shown(container)).toEqual([VISSE, VISSE, JOINT, JAUGE]);
  });

  it("garde une photo qui montre les deux montages", () => {
    const both = "Filtre à huile vissé et cartouche côte à côte";
    const { container } = show({
      ...section("S4_DEPOSE", steps),
      image: photo(both),
    });
    pick("Cartouche");
    expect(shown(container)).toEqual([both]);
  });

  it("ne retire rien d'une section sans montage", () => {
    const { container } = show({
      ...section("S4_DEPOSE", "<ol><li>Un</li><li>Deux</li></ol>"),
      image: photo(VISSE),
      moreImages: [photo(CARTOUCHE)],
    });
    expect(shown(container)).toEqual([VISSE, CARTOUCHE]);
  });
});
