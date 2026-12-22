import { describe, expect, it } from "vitest";
import { extractEditorialBlocks } from "~/utils/editorial-parser";
import { sanitizeForR1Router } from "~/utils/r1-copy-gate";
import { sanitizeEditorialHtml } from "~/utils/sanitize-editorial-html";

describe("R1 oriente vers les résultats véhicule", () => {
  it.each(["Filtre à huile", "Disque de frein", "Plaquettes de frein"])(
    "garde les conseils et les liens de %s",
    (name) => {
      const source =
        "<h2>Choisir " +
        name +
        '</h2><p>Pièces <strong>100&nbsp;%</strong> compatibles</p><ul><li>Compatibilité constructeur vérifiée</li><li>Vérifier le montage</li></ul><p><a href="/conseils" onclick="danger()">Guide</a></p>';
      const [html] = extractEditorialBlocks(source).chooseSection;
      expect(html).toContain(name);
      expect(html).toContain("Vérifier le montage");
      expect(html).toContain('href="/conseils"');
      expect(html).not.toMatch(/100|constructeur vérifiée|onclick/);
      expect(sanitizeEditorialHtml(source)).toContain("100");
    },
  );
  it.each([
    "100% compatibles",
    "Compatibilité vérifiée",
    "Le sélecteur affiche instantanément les pièces",
    "Le code moteur figure en case D.2",
    "Filtres vérifiés compatibles",
  ])("écarte la promesse %s", (claim) => {
    expect(sanitizeForR1Router(claim)).toBeNull();
  });
  it("garde les trois familles annoncées, sans les gestes d'atelier", () => {
    const [html] = extractEditorialBlocks(
      "<h2>Types de filtre à huile</h2><p>Ne confondez pas les trois familles principales :</p><ul>" +
        "<li><strong>Filtre vissable (spin-on)</strong> — boîtier métallique intégral qui se visse sur le bloc moteur. Remplacement simple : dévisser l'ancien, graisser le joint du neuf, visser à la main + ¾ de tour. Courant sur les moteurs anciens</li>" +
        "<li><strong>Filtre cartouche (élément filtrant)</strong> — média filtrant remplaçable dans un boîtier plastique ou alu fixe. Nécessite l'ouverture du couvercle et le remplacement du joint torique. Moteurs récents</li>" +
        "<li><strong>Filtre centrifuge</strong> — utilisé en complément sur certains moteurs industriels</li></ul>",
    ).chooseSection;
    expect(html.match(/<li>.*?<\/li>/g)).toEqual([
      "<li><strong>Filtre vissable (spin-on)</strong> — boîtier métallique intégral qui se visse sur le bloc moteur.</li>",
      "<li><strong>Filtre cartouche (élément filtrant)</strong> — média filtrant remplaçable dans un boîtier plastique ou alu fixe.</li>",
      "<li><strong>Filtre centrifuge</strong> — utilisé en complément sur certains moteurs industriels</li>",
    ]);
  });
  it.each([
    ["Disques ventilés", "deux pistes séparées par des ailettes."],
    ["Disque plein", "une seule piste de frottement."],
    ["Filtres vissables", "boîtier et élément <em>en un seul bloc</em>."],
  ])(
    "garde la définition de « %s », au singulier comme au pluriel",
    (label, def) => {
      const kept = "<li><strong>" + label + "</strong> — " + def + "</li>";
      const source = kept.replace(
        "</li>",
        ' Déposer la <a href="/x">roue</a>. Puis contrôler.</li>',
      );
      const [html] = extractEditorialBlocks(
        "<h2>Types de pièces</h2><ul>" + source + "</ul>",
      ).chooseSection;
      expect(html).toContain("<ul>" + kept + "</ul>");
    },
  );
  it.each([
    "Un conseil utile. Dévisser la fixation.",
    "<strong>Montage.</strong> Dévisser la fixation.",
    "<strong>Montage</strong> — dévisser la fixation. Nettoyer.",
    "<strong>Offre</strong> — pièces 100 % compatibles. Livrées vite.",
    "<strong>Kit</strong> — deux pièces.<ul><li>Dévisser</li></ul>",
  ])(
    "écarte toujours l'élément entier sans définition préalable : %s",
    (item) => {
      const [html] = extractEditorialBlocks(
        "<h2>Types de pièces</h2><ul><li>" + item + "</li><li>Témoin</li></ul>",
      ).chooseSection;
      expect(html).toContain("<ul><li>Témoin</li></ul>");
    },
  );
  it("conserve les réserves de montage", () => {
    const note = "La compatibilité dépend du montage.";
    expect(sanitizeForR1Router(note)).toBe(note);
  });
});
