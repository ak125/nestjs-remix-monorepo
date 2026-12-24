import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";

import GammeErrors from "~/components/gamme/GammeErrors";

const rendu = (errors: string[]) =>
  renderToStaticMarkup(<GammeErrors errors={errors} h2Override=" " />);

describe("GammeErrors : grille sans case vide", () => {
  it("trois conseils : trois colonnes", () => {
    expect(rendu(["a", "b", "c"])).toContain("lg:grid-cols-3");
  });

  it("quatre conseils : deux colonnes", () => {
    expect(rendu(["a", "b", "c", "d"])).toContain("lg:grid-cols-2");
  });
});
