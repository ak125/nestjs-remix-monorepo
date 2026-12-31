import { fireEvent, render } from "@testing-library/react";
import { expect, it } from "vitest";
import { R1SlotImage } from "~/components/pieces/R1SlotImage";
import { SectionImage } from "~/components/content/SectionImage";

it.each(["R1", "R3"])(
  "%s conserve le texte et réaffiche la nouvelle source après erreur",
  (role) => {
    const article = (src: string) => (
      <article>
        <p>Garder cette consigne.</p>
        {role === "R1" ? (
          <R1SlotImage path={src} alt="Détail" caption="Repère" />
        ) : (
          <SectionImage
            src={src}
            alt="Détail"
            caption="Repère"
            placement="full"
            size="lg"
            priority
            hideOnError
          />
        )}
      </article>
    );
    const view = render(article("uploads/absente.webp"));
    fireEvent.error(view.getByAltText("Détail"));
    expect(view.queryByRole("figure")).toBeNull();
    expect(view.queryByText("Repère")).toBeNull();
    expect(view.getByText("Garder cette consigne.")).toBeTruthy();
    view.rerender(article("uploads/nouvelle.webp"));
    expect(view.getByAltText("Détail")).toBeTruthy();
    expect(view.getByText("Repère")).toBeTruthy();
  },
);

it("photo de la R1 : double de la largeur affichée pour les écrans denses", () => {
  const { container } = render(
    <R1SlotImage path="uploads/types.jpg" alt="Types" />,
  );
  for (const source of container.querySelectorAll("source"))
    expect(source.getAttribute("srcset")).toContain(" 1280w");
});
