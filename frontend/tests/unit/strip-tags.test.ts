/**
 * stripTags — titre principal de la page gamme R1, rendu comme texte (complément n° 16 au mandat DS).
 * Le H1 ne doit pas changer : même sortie que l'ancien `replace(/<[^>]*>/g, "")`, fragments compris.
 */
import { describe, expect, it } from "vitest";

import { stripTags } from "~/utils/seo-clean.utils";

const ancien = (html: string) => html.replace(/<[^>]*>/g, "");

describe("stripTags", () => {
  it.each([
    "Filtre à huile",
    "Filtre à huile <b>pas cher</b> pour votre véhicule",
    '<h1 class="x">Plaquette de frein &amp; disque</h1>',
    "  Pression < 5 bars  ",
    "Filtre <<b>script>à huile",
    "<scr<b>ipt>Filtre</scr</b>ipt>",
    "",
  ])("rend le même titre qu'avant, sans balise restante : %j", (titre) => {
    expect(stripTags(titre)).toBe(ancien(titre));
    expect(stripTags(titre)).not.toMatch(/<[^>]*>/);
  });
});
