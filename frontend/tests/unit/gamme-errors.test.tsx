import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";

import GammeErrors from "~/components/gamme/GammeErrors";

const rendu = (errors: string[], editorial?: string[]) =>
  renderToStaticMarkup(<GammeErrors errors={errors} editorial={editorial} />);

describe("GammeErrors : grille sans case vide", () => {
  it("trois conseils : trois colonnes", () => {
    expect(rendu(["a", "b", "c"])).toContain("lg:grid-cols-3");
  });

  it("quatre conseils : deux colonnes", () => {
    expect(rendu(["a", "b", "c", "d"])).toContain("lg:grid-cols-2");
  });
});

describe("GammeErrors : titre visible", () => {
  it("un seul titre « Erreurs à éviter », de niveau 3 sous « Bien choisir »", () => {
    const html = rendu(["a", "b", "c"]);
    expect(html.match(/Erreurs à éviter/g)).toHaveLength(1);
    expect(html).toMatch(/<h3[^>]*>Erreurs à éviter<\/h3>/);
    expect(html).not.toContain("<h2");
  });

  it("le texte éditorial de la gamme se lit sous ce titre", () => {
    const html = rendu(["a"], ["<p>Toujours remplacer par paire.</p>"]);
    expect(html.indexOf("Toujours remplacer par paire.")).toBeGreaterThan(
      html.indexOf("Erreurs à éviter</h3>"),
    );
  });
});
