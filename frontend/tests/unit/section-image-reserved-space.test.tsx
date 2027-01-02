import { fireEvent, render, screen } from "@testing-library/react";
import { renderToString } from "react-dom/server";
import { describe, expect, it } from "vitest";
import { SectionImage } from "~/components/content/SectionImage";

const photo = (props: Partial<Parameters<typeof SectionImage>[0]> = {}) => (
  <SectionImage
    src="/photo.webp"
    alt="Cardan"
    placement="full"
    size="lg"
    aspectRatio="4:3"
    {...props}
  />
);
const ratio = () =>
  Number(screen.getByAltText("Cardan").style.getPropertyValue("--photo-ratio"));

describe("place d'une photo avant son chargement", () => {
  it("est réservée dès le HTML du serveur", () => {
    expect(renderToString(photo())).toMatch(
      /aspect-ratio:auto 1\.33\d*;--photo-ratio:1\.33/,
    );
  });

  it("prend les vraies proportions de la photo une fois arrivée", () => {
    render(photo());
    expect(ratio()).toBeCloseTo(4 / 3);
    const img = screen.getByAltText("Cardan");
    Object.defineProperty(img, "naturalWidth", { value: 960 });
    Object.defineProperty(img, "naturalHeight", { value: 640 });
    fireEvent.load(img);
    expect(ratio()).toBeCloseTo(1.5);
  });

  it.each([
    ["sans proportions annoncées", { aspectRatio: undefined }],
    ["hors pleine largeur", { placement: "left" as const }],
  ])("reste comme avant %s", (_cas, props) => {
    render(photo(props));
    const img = screen.getByAltText("Cardan");
    expect(img.getAttribute("style")).toBeNull();
    expect(img.className).not.toContain("--photo-h");
  });
});
