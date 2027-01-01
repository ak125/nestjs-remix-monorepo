import { createHash } from "node:crypto";
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { expect, test, type Page } from "@playwright/test";

/**
 * Relevé des pages d'un lot (visual-gate.yml, moment « avant » ou « apres ») : captures pleine
 * page et constats comparés ensuite par scripts/ci/pages-lot.mjs. Aucun oracle figé ici : un lot
 * de contenu change la page exprès, on cherche ce qui s'est abîmé. Sans LOT_PAGES, aucun test.
 */
const PAGES: string[] = JSON.parse(process.env.LOT_PAGES || "[]");
const SORTIE = join(
  dirname(fileURLToPath(import.meta.url)),
  "test-results",
  "pages-lot",
);

async function toutCharger(page: Page) {
  await page.evaluate(async () => {
    for (let y = 0; y < document.documentElement.scrollHeight; y += 600) {
      window.scrollTo(0, y);
      await new Promise((r) => setTimeout(r, 60));
    }
    window.scrollTo(0, 0);
    await document.fonts.ready;
    const fin = Date.now() + 10_000;
    while (
      Date.now() < fin &&
      [...document.images].some((i) => i.currentSrc && !i.complete)
    ) {
      await new Promise((r) => setTimeout(r, 200));
    }
  });
}

const constater = (page: Page) =>
  page.evaluate(async () => {
    // Taille réelle du fichier : naturalWidth est corrigé par srcset, donc trompeur.
    const fichier = async (src: string) => {
      const i = new Image();
      i.src = src;
      try {
        await i.decode();
      } catch {
        return null;
      }
      let empreinte = "";
      try {
        const c = document.createElement("canvas");
        c.width = 9;
        c.height = 8;
        const g = c.getContext("2d")!;
        g.drawImage(i, 0, 0, 9, 8);
        const d = g.getImageData(0, 0, 9, 8).data;
        const gris = Array.from(
          { length: 72 },
          (_, k) => d[k * 4] * 3 + d[k * 4 + 1] * 6 + d[k * 4 + 2],
        );
        let bits = "";
        for (let y = 0; y < 8; y++)
          for (let x = 0; x < 8; x++)
            bits += gris[y * 9 + x] > gris[y * 9 + x + 1] ? "1" : "0";
        empreinte = bits
          .match(/.{4}/g)!
          .map((b) => parseInt(b, 2).toString(16))
          .join("");
      } catch {
        // Image d'un autre domaine : comparée par son adresse seulement.
      }
      return { largeur: i.naturalWidth, empreinte };
    };
    const images: {
      src: string;
      alt: string;
      affichee: number;
      reelle: number | null;
      empreinte: string;
      contenu: boolean;
      cassee: boolean;
      floue: boolean;
    }[] = [];
    for (const i of document.images) {
      const r = i.getBoundingClientRect();
      if (!i.currentSrc || r.width === 0 || i.currentSrc.startsWith("data:"))
        continue;
      const vecteur = /\.svg(\?|$)/i.test(i.currentSrc);
      const f = vecteur ? null : await fichier(i.currentSrc);
      const u = new URL(i.currentSrc);
      images.push({
        src: u.pathname + u.search,
        alt: i.alt,
        affichee: Math.round(r.width),
        reelle: f?.largeur ?? null,
        empreinte: f?.empreinte ?? "",
        contenu: !vecteur && r.width >= 200 && Boolean(i.closest("main")),
        cassee: !vecteur && !f,
        floue: Boolean(f && r.width >= 80 && f.largeur < Math.floor(r.width)),
      });
    }
    const principal = document.querySelector("main") ?? document.body;
    const texte = (principal.innerText || "").replace(/\s+/g, " ").trim();
    return {
      adresse: location.pathname,
      titre: document.title,
      h1: document.querySelector("h1")?.textContent?.trim() ?? "",
      canonique:
        document
          .querySelector<HTMLLinkElement>('link[rel="canonical"]')
          ?.getAttribute("href") ?? "",
      noindex: /noindex/i.test(
        document.querySelector<HTMLMetaElement>('meta[name="robots"]')
          ?.content ?? "",
      ),
      sections: principal.querySelectorAll("h2").length,
      texte: texte.length,
      contenu: texte,
      debordement: Math.max(
        0,
        document.documentElement.scrollWidth -
          document.documentElement.clientWidth,
      ),
      images,
    };
  });

for (const [n, url] of PAGES.entries()) {
  test(`relevé ${url}`, async ({ page }, info) => {
    test.setTimeout(120_000);
    const reponse = await page.goto(url, { waitUntil: "load" });
    expect(reponse, `aucune réponse pour ${url}`).toBeTruthy();
    // 404 et 410 : page cachée, relevable. Tout autre refus rendrait le relevé trompeur.
    expect([200, 404, 410], `réponse inattendue sur ${url}`).toContain(
      reponse!.status(),
    );
    await toutCharger(page);
    const { contenu, ...constat } = await constater(page);
    const robots = reponse!.headers()["x-robots-tag"] ?? "";
    // Change dès qu'un texte ou une image change : prouve que l'après n'est pas une ancienne copie.
    const version = createHash("sha256")
      .update(
        JSON.stringify([
          constat.titre,
          contenu,
          constat.images.map((i) => i.src),
        ]),
      )
      .digest("hex");
    mkdirSync(SORTIE, { recursive: true });
    const nom = `${String(n + 1).padStart(2, "0")}-${info.project.name}`;
    await page.screenshot({
      path: join(SORTIE, `${nom}.jpg`),
      type: "jpeg",
      quality: 80,
      fullPage: true,
      animations: "disabled",
    });
    writeFileSync(
      join(SORTIE, `${nom}.json`),
      JSON.stringify({
        url,
        vue: info.project.name,
        version,
        ...constat,
        noindex: constat.noindex || /noindex/i.test(robots),
        statut: reponse!.status(),
      }),
    );
  });
}
