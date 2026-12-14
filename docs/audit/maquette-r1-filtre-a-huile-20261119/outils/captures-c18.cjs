// Complément n° 18 au mandat DS : captures avant / après du sélecteur (points 2 et 3), de la bande de
// réassurance et des cartes (point 6) et du bouton « Lancer le diagnostic » (point 7), R1 et accueil.
// L'accueil a besoin du contexte NestJS : on y arrive par le lien « Accueil » de la R1, et ses données
// (/_.data) sont lues en GET sur le DEV. Toute autre origine que <base> est coupée.
// Usage : WT=<worktree> node captures-c18.cjs <base> <avant|apres> <dossier> > relevé.json
const path = require("node:path");
const WT = process.env.WT || path.resolve(__dirname, "../../../..");
const DEV = process.env.DEV || "http://127.0.0.1:3000";
const { chromium } = require(path.join(WT, "node_modules/playwright"));
const [, , BASE, LABEL, OUT] = process.argv;
const R1 = "/pieces/filtre-a-huile-7.html";
const CHOIX = [["marque", "140"], ["ann", "2008"], ["mod", "140004"], ["motorisation", "19052"]];
const VALIDER = "Voir les pièces compatibles|Rechercher des pièces";

(async () => {
  const nav = await chromium.launch();
  const rel = [];
  for (const [w, h] of [[390, 844], [1440, 900]]) {
    for (const pageNom of ["r1", "accueil"]) {
      const ctx = await nav.newContext({ viewport: { width: w, height: h }, hasTouch: w < 500, isMobile: w < 500, locale: "fr-FR" });
      await ctx.route("**/*", async (r) => {
        const u = new URL(r.request().url());
        if (u.origin === BASE && u.pathname === "/_.data") return r.fulfill({ response: await r.fetch({ url: `${DEV}/_.data${u.search}`, method: "GET" }) });
        if (u.origin === BASE || ["data:", "blob:"].includes(u.protocol)) return r.continue();
        return r.abort();
      });
      const p = await ctx.newPage();
      const cap = (nom) => p.screenshot({ path: path.join(OUT, `${LABEL}-${pageNom}-${nom}-${w}.png`) });
      await p.goto(BASE + R1, { waitUntil: "load", timeout: 120000 });
      await p.waitForTimeout(2500);
      const l = { page: pageNom, largeur: w };
      if (pageNom === "accueil") {
        await p.evaluate(() => [...document.querySelectorAll('a[href="/"]')][0].click());
        await p.waitForURL((u) => u.pathname === "/", { timeout: 60000 });
        await p.waitForTimeout(3000);
      }
      // Même recherche pour les deux variantes : « Marque » (mobile) et « Sélectionner la marque » (ordinateur).
      const champ = async (mot) => {
        for (const s of await p.locator("select:visible").all()) if (((await s.getAttribute("aria-label")) || "").toLowerCase().includes(mot)) return s;
        throw new Error("champ introuvable : " + mot);
      };
      const depart = p.url();
      // La navigation éventuelle est retenue le temps de la capture.
      await p.route(/-19052\.html\.data|-19052\.data|type.*19052.*\.data/, async (r) => { await new Promise((f) => setTimeout(f, 3000)); await r.fallback(); });
      await (await champ("marque")).focus();
      for (const [mot, v] of CHOIX) {
        const s = await champ(mot);
        for (let i = 0; i < 60 && !(await s.evaluate((e, x) => !e.disabled && [...e.options].some((o) => o.value === x), v)); i++) await p.waitForTimeout(250);
        if (mot === "motorisation") {
          l.options = await s.evaluate((e) => [...e.options].filter((o) => o.value).map((o) => `${o.value} ${o.textContent.trim()}`));
          await cap("1-avant-choix");
        }
        await s.selectOption(v);
      }
      await p.waitForTimeout(900);
      const mot = await champ("motorisation").catch(() => null);
      l.affiche = mot && (await mot.evaluate((e) => e.options[e.selectedIndex]?.textContent.trim()));
      const b = p.getByRole("button", { name: new RegExp(VALIDER) }).filter({ visible: true }).first();
      l.bouton = (await b.count()) ? await b.evaluate((e) => ({ texte: e.textContent.trim(), inactif: e.disabled, couleur: getComputedStyle(e).color, fond: getComputedStyle(e).backgroundColor, hauteur: e.getBoundingClientRect().height })) : null;
      await cap("2-choix");
      await p.waitForTimeout(5000);
      l.urlApresChoixSansBouton = new URL(p.url()).pathname;
      if (p.url() === depart && l.bouton) {
        await b.click();
        await p.waitForURL((u) => u.pathname.includes("19052"), { timeout: 60000 });
        l.urlApresBouton = new URL(p.url()).pathname;
      }
      if (pageNom === "r1") {
        await p.goto(BASE + R1, { waitUntil: "load", timeout: 120000 });
        await p.waitForTimeout(2000);
        const zone = async (loc, nom) => { await loc.scrollIntoViewIfNeeded(); await p.waitForTimeout(700); await loc.evaluate((e) => e.scrollIntoView({ block: "center" })); await p.waitForTimeout(500); await cap(nom); };
        await zone(p.getByText("Retours 30 jours").filter({ visible: true }).first(), "3-reassurance");
        await zone(p.getByRole("link", { name: "Lancer le diagnostic" }).filter({ visible: true }).first(), "4-diagnostic");
        await zone(p.locator('a[data-link-type="catalogue-famille"]').first(), "5-cartes");
        l.delai = await p.evaluate(() => (document.body.innerText.match(/[^\n]*24\s*(?:-|–|à)\s*48[^\n]*/g) || []).map((t) => t.slice(0, 240)));
        const d = p.getByRole("link", { name: "Lancer le diagnostic" }).filter({ visible: true }).first();
        l.diagnostic = await d.evaluate((e) => ({ couleur: getComputedStyle(e).color, fond: getComputedStyle(e).backgroundColor }));
      }
      rel.push(l);
      await ctx.close();
    }
  }
  console.log(JSON.stringify(rel, null, 1));
  await nav.close();
})().catch((e) => { console.error(e); process.exit(1); });
