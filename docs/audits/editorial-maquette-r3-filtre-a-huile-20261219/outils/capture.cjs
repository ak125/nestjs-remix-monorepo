// Captures et relevé de la page conseil R3 (mandat KE), d'après l'outil de la maquette R1 (#2210).
// Usage, depuis la racine du dépôt (les modules viennent de ses node_modules) :
//   node docs/audits/editorial-maquette-r3-filtre-a-huile-20261219/outils/capture.cjs \
//     <baseUrl> <label> <dossierSortie> <alias[,alias…]> [dossierPng]
// GET seulement : toute requête d'écriture et tout domaine de mesure d'audience sont bloqués.
// Aucune interaction autre que le défilement, sauf avec OUVRIR_VEHICULES=1 : un appui sur le
// bouton « Voir les véhicules » (mobile), pour capturer la liste ouverte.
// LARGEURS=390,1440 limite les largeurs capturées.
const path = require("node:path");
const fs = require("node:fs");
const crypto = require("node:crypto");
const root = process.cwd();
const { chromium } = require(path.join(root, "node_modules/playwright"));
const sharp = require(path.join(root, "node_modules/sharp"));

const [, , base, label, outDir, aliases, pngDir] = process.argv;
if (!base || !label || !outDir || !aliases) {
  console.error("usage: capture.cjs <baseUrl> <label> <outDir> <alias,alias> [pngDir]");
  process.exit(2);
}
const VIEWPORTS = [
  { name: "390", width: 390, height: 844, mobile: true, png: true },
  { name: "1280", width: 1280, height: 800, mobile: false, png: false },
  { name: "1440", width: 1440, height: 900, mobile: false, png: true },
];
const LARGEURS = (process.env.LARGEURS || "").split(",").filter(Boolean);
const OUVRIR = process.env.OUVRIR_VEHICULES === "1";
const SEGMENT = 4000; // px CSS par tranche : une capture d'un seul tenant se dégrade au-delà de 16 384 px
const sha = (s) => crypto.createHash("sha256").update(s).digest("hex").slice(0, 16);
const sortKeys = (v) =>
  Array.isArray(v)
    ? v.map(sortKeys)
    : v && typeof v === "object"
      ? Object.fromEntries(Object.keys(v).sort().map((k) => [k, sortKeys(v[k])]))
      : v;

async function fullPagePng(page, vp, dsf, file) {
  const { w, h } = await page.evaluate(() => ({
    w: document.documentElement.clientWidth,
    h: Math.max(document.body.scrollHeight, document.documentElement.scrollHeight),
  }));
  const parts = [];
  for (let y = 0; y < h; y += SEGMENT) {
    const height = Math.min(SEGMENT, h - y);
    const buf = await page.screenshot({
      fullPage: true,
      clip: { x: 0, y, width: w, height },
      type: "png",
    });
    parts.push({ input: buf, left: 0, top: Math.round(y * dsf) });
  }
  await sharp({
    create: {
      width: Math.round(w * dsf),
      height: Math.round(h * dsf),
      channels: 3,
      background: "#ffffff",
    },
    limitInputPixels: false,
  })
    .composite(parts)
    .png({ compressionLevel: 9 })
    .toFile(file);
  return { width: Math.round(w * dsf), height: Math.round(h * dsf), cssHeight: h };
}

(async () => {
  fs.mkdirSync(outDir, { recursive: true });
  if (pngDir) fs.mkdirSync(pngDir, { recursive: true });
  const browser = await chromium.launch();
  for (const alias of aliases.split(",")) {
    const urlPath = "/blog-pieces-auto/conseils/" + alias;
    const report = { path: urlPath, label, at: new Date().toISOString(), viewports: {} };
    for (const vp of VIEWPORTS.filter((v) => !LARGEURS.length || LARGEURS.includes(v.name))) {
      const dsf = vp.mobile ? 2 : 1;
      const ctx = await browser.newContext({
        viewport: { width: vp.width, height: vp.height },
        deviceScaleFactor: dsf,
        isMobile: vp.mobile,
        hasTouch: vp.mobile,
        userAgent: vp.mobile
          ? "Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0 Mobile Safari/537.36 mandat-ke-capture"
          : "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0 Safari/537.36 mandat-ke-capture",
      });
      const blocked = [];
      await ctx.route("**/*", (route) => {
        const r = route.request();
        const u = r.url();
        if (
          !["GET", "HEAD"].includes(r.method()) ||
          /google-analytics|googletagmanager|doubleclick|clarity\.ms|facebook|hotjar/.test(u)
        ) {
          blocked.push(`${r.method()} ${u.slice(0, 120)}`);
          return route.abort("blockedbyclient");
        }
        return route.continue();
      });
      const page = await ctx.newPage();
      const errors = [];
      page.on(
        "console",
        (m) =>
          m.type() === "error" &&
          !/ERR_BLOCKED_BY_CLIENT/.test(m.text()) &&
          errors.push(m.text().slice(0, 300)),
      );
      page.on(
        "response",
        (r) => r.status() >= 400 && errors.push(`HTTP ${r.status()} ${r.url().slice(0, 200)}`),
      );
      page.on("pageerror", (e) => errors.push("pageerror: " + String(e).slice(0, 300)));
      const resp = await page.goto(base + urlPath, { waitUntil: "networkidle", timeout: 60000 });
      await page.waitForTimeout(800);
      const stem = path.join(outDir, `${label}-${alias}-${vp.name}`);
      // bouton « Voir les véhicules » : état au chargement, puis appui si demandé
      const bouton = page.locator("summary", { hasText: "Voir les véhicules" });
      let vehicules = { bouton: "absent" };
      if (await bouton.count()) {
        const box = await bouton.first().boundingBox();
        vehicules = {
          bouton: box ? "affiché" : "masqué",
          hauteurBouton: box ? Math.round(box.height) : null,
          ouvertAuChargement: await bouton
            .first()
            .evaluate((el) => el.parentElement.hasAttribute("open")),
        };
        if (OUVRIR && box) {
          const requetes = [];
          const noter = (r) => requetes.push(`${r.resourceType()} ${r.url().slice(0, 120)}`);
          page.on("request", noter);
          await bouton.first().click();
          await page.waitForTimeout(1500);
          page.off("request", noter);
          vehicules.requetesApresAppui = requetes;
        }
      }
      await sharp(await page.screenshot({ type: "png" }))
        .webp({ quality: 76 })
        .toFile(stem + "-ecran1.webp");
      // défilement progressif : déclenche les blocs et images différés. Pas courts et pauses
      // longues (un bloc différé par IntersectionObserver ne se monte pas sur un passage bref),
      // repris tant que la hauteur de la page change.
      await page.evaluate(async () => {
        let last = 0;
        for (let pass = 0; pass < 4; pass++) {
          for (let y = 0; y < document.body.scrollHeight; y += 400) {
            window.scrollTo(0, y);
            await new Promise((r) => setTimeout(r, 250));
          }
          const h = document.body.scrollHeight;
          if (h === last) break;
          last = h;
        }
        window.scrollTo(0, 0);
      });
      // capture seulement : rendre les sections .cv-auto (content-visibility) hors écran
      // et remettre dans le flux les barres collantes : la capture par segments les peindrait
      // au milieu de la page (l'écran 1, pris plus haut, garde le rendu réel)
      await page.addStyleTag({
        content:
          ".cv-auto{content-visibility:visible!important}" +
          '[class~="sticky"],[class~="lg:sticky"]{position:static!important}',
      });
      await page.waitForLoadState("networkidle").catch(() => {});
      await page.waitForTimeout(800);

      const tmp = stem + "-page.png";
      const dims = await fullPagePng(page, vp, dsf, tmp);
      // pleine page pour le dépôt : WebP à 1x, plafonné à 16 000 px de haut
      const scale = Math.min(vp.width / dims.width, 16000 / dims.height);
      await sharp(tmp, { limitInputPixels: false })
        .resize(Math.round(dims.width * scale), Math.round(dims.height * scale))
        .webp({ quality: 72 })
        .toFile(stem + "-page.webp");
      if (pngDir && vp.png) {
        fs.copyFileSync(tmp, path.join(pngDir, `r3-${alias}-${label}-${vp.name}.png`));
      }
      fs.unlinkSync(tmp);

      const dom = await page.evaluate(() => {
        const clean = (s) => (s || "").replace(/\s+/g, " ").trim();
        const topOf = (el) => Math.round(el.getBoundingClientRect().top + window.scrollY);
        const shown = (el) => {
          const r = el.getBoundingClientRect();
          return r.width > 0 && r.height > 0 && getComputedStyle(el).visibility !== "hidden";
        };
        const meta = (sel) => document.querySelector(sel)?.getAttribute("content") ?? null;
        const main = document.querySelector("main") || document.body;
        const scope = [...main.querySelectorAll("*")].filter(
          (el) => !el.closest("header, footer"),
        );
        const headings = scope
          .filter((el) => /^H[1-3]$/.test(el.tagName))
          .map((el) => ({
            tag: el.tagName,
            text: clean(el.textContent),
            id: el.closest("[id]")?.id ?? null,
            top: topOf(el),
            shown: shown(el),
          }));
        const sections = scope
          .filter((el) => el.id && el.querySelector("h2"))
          .filter((el) => !el.querySelector("[id] h2") || el.querySelectorAll("h2").length === 1)
          .map((el) => ({
            id: el.id,
            h2: clean(el.querySelector("h2").textContent),
            text: clean(el.textContent),
            top: topOf(el),
            height: Math.round(el.getBoundingClientRect().height),
          }));
        const links = scope
          .filter((el) => el.tagName === "A" && el.getAttribute("href"))
          .map((el) => ({
            href: el.getAttribute("href"),
            text: clean(el.textContent).slice(0, 80),
            top: topOf(el),
            shown: shown(el),
          }));
        return {
          title: document.title,
          description: meta('meta[name="description"]'),
          robots: meta('meta[name="robots"]'),
          canonical: document.querySelector('link[rel="canonical"]')?.getAttribute("href") ?? null,
          og: Object.fromEntries(
            [...document.querySelectorAll('meta[property^="og:"]')].map((m) => [
              m.getAttribute("property"),
              m.getAttribute("content"),
            ]),
          ),
          h1: [...document.querySelectorAll("h1")].map((h) => clean(h.textContent)),
          headings,
          sections,
          links,
          ids: scope.filter((el) => el.id).map((el) => el.id),
          jsonld: [...document.querySelectorAll('script[type="application/ld+json"]')].map(
            (s) => s.textContent,
          ),
          scrollHeight: document.body.scrollHeight,
          scrollWidth: document.documentElement.scrollWidth,
          clientWidth: document.documentElement.clientWidth,
          domNodes: document.querySelectorAll("*").length,
        };
      });
      dom.sections = dom.sections.map((s) => ({
        id: s.id,
        h2: s.h2,
        textSha: sha(s.text),
        chars: s.text.length,
        top: s.top,
        height: s.height,
      }));
      dom.jsonld = dom.jsonld.map((t) => {
        try {
          const j = sortKeys(JSON.parse(t));
          return { type: j["@type"] ?? null, sha: sha(JSON.stringify(j)) };
        } catch {
          return { type: "illisible", sha: sha(t) };
        }
      });
      report.viewports[vp.name] = {
        status: resp.status(),
        errors,
        blockedRequests: blocked,
        vehicules,
        ...dom,
      };
      await ctx.close();
      console.log(
        `${label} ${alias} ${vp.name}px status=${resp.status()} h=${dom.scrollHeight} w=${dom.scrollWidth} erreurs=${errors.length} bloquées=${blocked.length}`,
      );
    }
    fs.writeFileSync(
      path.join(outDir, `${label}-${alias}-releve.json`),
      JSON.stringify(report, null, 2),
    );
  }
  await browser.close();
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
