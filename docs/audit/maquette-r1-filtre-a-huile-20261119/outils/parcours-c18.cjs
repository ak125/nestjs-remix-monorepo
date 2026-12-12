// Complément n° 18 au mandat DS : parcours réel à 390 px R1 -> sélecteur mobile -> bouton -> R2, pour un type donné.
// Navigateur : Chromium headless, écran tactile, 390 x 844, échelle 1. Les listes sont des <select> natifs : l'outil
// touche le champ (tap), puis choisit l'option par sa valeur, comme le fait le sélecteur du téléphone.
// Réseau : seul <base> (proxy privé en lecture seule) et les images du catalogue sont joints ; toute autre
// origine est coupée. Les écritures émises par la page sont relevées (le proxy ne les transmet pas au DEV).
// Usage : WT=<worktree> node parcours-c18.cjs <base> <type_id> <autre_type_id> <dossier des captures> > <type_id>-parcours.json
const path = require("node:path");
const WT = process.env.WT || path.resolve(__dirname, "../../../..");
const { chromium } = require(path.join(WT, "node_modules/playwright"));
const [, , BASE, TYPE, AUTRE, OUT] = process.argv;
const R1 = "/pieces/filtre-a-huile-7.html";
const CLIO = { marque: "140", annee: "2008", modele: "140004" };
// Fluence Z.E. (électrique) : aucun filtre à huile au catalogue.
const SANS = { marque: "140", annee: "2015", modele: "140016", type: "9245" };
const URL_R2 = (t) => `/pieces/filtre-a-huile-7/renault-140/clio-iii-140004/1-5-dci-${t}.html`;

(async () => {
  const nav = await chromium.launch();
  const ctx = await nav.newContext({ viewport: { width: 390, height: 844 }, hasTouch: true, isMobile: true, deviceScaleFactor: 1, locale: "fr-FR" });
  const rel = { type: TYPE, base: BASE, debut: new Date().toISOString(), ecritures: [], originesCoupees: {}, erreursPage: [], etapes: {} };
  await ctx.route("**/*", (r) => {
    const u = new URL(r.request().url());
    if (u.origin === BASE || u.protocol === "data:" || u.protocol === "blob:" || u.hostname.endsWith(".supabase.co") && r.request().resourceType() === "image") return r.continue();
    rel.originesCoupees[u.host] = (rel.originesCoupees[u.host] || 0) + 1;
    return r.abort();
  });
  const p = await ctx.newPage();
  p.on("request", (q) => { if (!["GET", "HEAD"].includes(q.method())) rel.ecritures.push(`${q.method()} ${new URL(q.url()).pathname}`); });
  p.on("pageerror", (e) => rel.erreursPage.push(String(e).slice(0, 300)));
  const champ = (n) => p.locator(`select[aria-label="${n}"]:visible`).first();
  const cap = (nom) => p.screenshot({ path: path.join(OUT, `${TYPE}-${nom}-390.png`) });
  const lib = (n) => champ(n).evaluate((s) => s.options[s.selectedIndex]?.textContent.trim());
  const choisir = async (n, v) => {
    await champ(n).scrollIntoViewIfNeeded();
    await p.waitForFunction(([l, val]) => [...document.querySelectorAll(`select[aria-label="${l}"]`)].some((s) => s.offsetParent && !s.disabled && [...s.options].some((o) => o.value === val)), [n, v], { timeout: 30000 });
    await champ(n).tap();
    await champ(n).selectOption(v);
  };
  const jusquauModele = async (c) => {
    await champ("Marque").scrollIntoViewIfNeeded();
    await champ("Marque").tap(); // charge les marques au premier contact
    await choisir("Marque", c.marque);
    await choisir("Année", c.annee);
    await choisir("Modèle", c.modele);
    await p.waitForFunction(() => [...document.querySelectorAll('select[aria-label="Motorisation"]')].some((s) => s.offsetParent && !s.disabled && s.options.length > 1), null, { timeout: 30000 });
  };
  const options = () => champ("Motorisation").evaluate((s) => [...s.options].filter((o) => o.value).map((o) => ({ type_id: o.value, libelle: o.textContent.trim() })));
  const r2 = async () => p.evaluate(() => {
    const t = (s) => document.querySelector(s)?.textContent.replace(/\s+/g, " ").trim() ?? null;
    return {
      url: location.pathname, titre: document.title, h1: t("h1"),
      canonical: document.querySelector('link[rel="canonical"]')?.href ?? null,
      robots: document.querySelector('meta[name="robots"]')?.content ?? null,
      filAriane: [...document.querySelectorAll('nav[aria-label*="riane"] li, nav[aria-label="Breadcrumb"] li')].map((e) => e.textContent.trim()).filter(Boolean),
      debordementHorizontal: document.documentElement.scrollWidth - innerWidth,
      texte: document.body.innerText,
    };
  });
  const bouton = () => p.getByRole("button", { name: "Rechercher des pièces" }).filter({ visible: true }).first();
  // Le choix ne doit rien envoyer : URL relevée 3 s après, puis le bouton de validation est touché.
  const choisirMoteur = async (t, nom) => {
    const depart = new URL(p.url()).pathname;
    const inactifAvant = await bouton().isDisabled();
    await champ("Motorisation").tap();
    await champ("Motorisation").selectOption(t);
    await p.waitForTimeout(900);
    const affiche = { marque: await lib("Marque"), annee: await lib("Année"), modele: await lib("Modèle"), motorisation: await lib("Motorisation") };
    await p.waitForTimeout(3000);
    affiche.boutonInactifAvantChoix = inactifAvant;
    affiche.restePageApresChoix = new URL(p.url()).pathname === depart;
    await cap(nom);
    await bouton().tap();
    await p.waitForURL((u) => u.pathname.includes(`-${t}.html`), { timeout: 60000 });
    await p.waitForTimeout(2500);
    return affiche;
  };

  // 1. R1 -> choix -> R2
  await p.goto(BASE + R1, { waitUntil: "load", timeout: 120000 });
  await p.waitForTimeout(2500);
  rel.build = await p.evaluate(() => [...document.querySelectorAll("link[href],script[src]")].map((e) => e.href || e.src).find((u) => /manifest-/.test(u))?.split("/").pop());
  await jusquauModele(CLIO);
  const opts = await options();
  await cap("1-selecteur-r1");
  const affiche = await choisirMoteur(TYPE, "2-choix");
  await cap("3-r2");
  const a = await r2();
  await p.screenshot({ path: path.join(OUT, `${TYPE}-3-r2-complet-390.png`), fullPage: true });
  rel.etapes.arrivee = { options: opts, affiche, urlAttendue: URL_R2(TYPE), ...a };

  // 2. Retour arrière, puis changement de motorisation
  await p.goBack({ waitUntil: "load" });
  await p.waitForTimeout(2500);
  const retour = { url: new URL(p.url()).pathname, h1: await p.locator("h1").first().innerText(), champs: { marque: await lib("Marque"), annee: await lib("Année"), modele: await lib("Modèle"), motorisation: await lib("Motorisation") } };
  await champ("Marque").scrollIntoViewIfNeeded();
  await cap("4-retour");
  await jusquauModele(CLIO);
  const aff2 = await choisirMoteur(AUTRE, "5-changement");
  await cap("6-r2-autre");
  const b = await r2();
  rel.etapes.retour = retour;
  rel.etapes.changement = { vers: AUTRE, affiche: aff2, urlAttendue: URL_R2(AUTRE), url: b.url, h1: b.h1, titre: b.titre, texte: b.texte };

  // 3. Absence de résultat : véhicule électrique
  await p.goto(BASE + R1, { waitUntil: "load" });
  await p.waitForTimeout(2000);
  await jusquauModele(SANS);
  const aff3 = await choisirMoteur(SANS.type, "7-sans-resultat-choix");
  await cap("8-sans-resultat");
  const c = await r2();
  rel.etapes.sansResultat = { affiche: aff3, url: c.url, h1: c.h1, robots: c.robots, texte: c.texte.slice(0, 2500) };

  // 4. Erreur : la liste des motorisations ne répond pas (coupée dans le navigateur, pas sur le serveur)
  await p.goto(BASE + R1, { waitUntil: "load" });
  await p.waitForTimeout(2000);
  await p.route(/\/api\/vehicles\/models\/\d+\/types/, (r) => r.abort());
  await champ("Marque").tap();
  await choisir("Marque", CLIO.marque);
  await choisir("Année", CLIO.annee);
  await choisir("Modèle", CLIO.modele);
  await p.waitForTimeout(2500);
  rel.etapes.erreur = { alerte: await p.locator('[role="alert"]:visible').allInnerTexts(), motorisations: (await options()).length, url: new URL(p.url()).pathname };
  await cap("9-erreur");

  rel.fin = new Date().toISOString();
  console.log(JSON.stringify(rel, null, 1));
  await nav.close();
})().catch((e) => { console.error(e); process.exit(1); });
