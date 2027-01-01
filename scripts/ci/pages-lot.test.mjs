// node --test scripts/ci/pages-lot.test.mjs
import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import {
  chmodSync,
  existsSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";
import { fileURLToPath } from "node:url";
import {
  clesCopies,
  comparer,
  doublons,
  empreinteLot,
  incomplet,
  lireDeclaration,
} from "./pages-lot.mjs";
import {
  actif,
  avantDe,
  classer,
  dangerDe,
  DEPUIS,
  dettes,
  etatsLus,
  gammesDe,
  garder,
  garderEcriture,
  lireLot,
  lireSuivi,
  preparer,
  verifierPiece,
} from "./pages-lot-garde.mjs";

const R1 = "/pieces/plaquette-de-frein-402.html",
  R3 = "/blog-pieces-auto/conseils/plaquette-de-frein";
const r3 = (n) => `/blog-pieces-auto/conseils/gamme-${n} (gamme ${n})`;
const corps = (...lignes) =>
  `## Summary\n- /hors-section\n\n## Pages avant et après\n\n${lignes.map((l) => `- ${l}`).join("\n")}\n\n## Changes\n- /autre\n`;
const lu = (...l) => lireDeclaration(corps(...l));

// ── Déclaration ────────────────────────────────────────────────────────────
test("déclaration : seules les pages de la section comptent", () => {
  const d = lu(R1, `\`${R3}\` (cachée)`);
  assert.deepEqual(d.pages, [
    { url: R1, etat: "change", gamme: "402" },
    { url: R3, etat: "cachee" },
  ]);
  assert.deepEqual(d.erreurs, []);
  assert.equal(lireDeclaration("## Summary\nrien"), null);
  assert.equal(
    lireDeclaration("<!--\n## Pages avant et après\n- /\n-->"),
    null,
  );
  // Une note jamais refermée cache la suite, comme à l'affichage ; une note recollée n'en crée pas.
  for (const corps of ["<!-- x\n", "<!-- a <!-- b\n", "<!-- x -->\n<!--\n"])
    assert.equal(
      lireDeclaration(`${corps}## Pages avant et après\n- /`),
      null,
      corps,
    );
  assert.equal(
    lireDeclaration("<!<!-- x -->--\n## Pages avant et après\n- /").pages
      .length,
    1,
  );
  assert.equal(lu(`${R1} <!-- a <!-- b -->`).pages.length, 1);
});
test("déclaration : aucune ligne ne se perd en silence", () => {
  for (const l of [
    `${R1} (R3)`,
    `${R1} et ${R3}`,
    `Page : ${R1}`,
    "Correction de danger : oui",
    "Retrait prévu : bloc en double",
    `Retrait prévu sur ${R3}, images : bloc en double`,
    "/admin/x",
    "/api/x",
    "/recherche?q=x",
    "//evil.tld/x",
    "/pieces/../admin",
    "/pieces/a-1.html;rm",
    "https://evil.tld/",
  ])
    assert.equal(lu(R1.replace("402", "403"), l).erreurs.length, 1, l);
  assert.equal(lu(R1, R1).erreurs.length, 1);
});
test("déclaration : la gamme d'une page se lit dans l'adresse, ou s'écrit", () => {
  assert.deepEqual(lu(`${R3} (gamme 402, cachée)`, `${R3}-2 (gamme 7)`).pages, [
    { url: R3, etat: "cachee", gamme: "402" },
    { url: `${R3}-2`, etat: "change", gamme: "7" },
  ]);
  assert.match(
    lu(`${R1} (gamme 7)`).erreurs.join(),
    /pas la page de la gamme 7/,
  );
  assert.equal(lu(`${R3} (gamme x)`).erreurs.length, 1);
});
test("déclaration : un retrait vise une page et un élément", () => {
  const d = lu(R1, `Retrait prévu sur ${R1}, images : photo en double`);
  assert.deepEqual(d.erreurs, []);
  assert.deepEqual(d.retraits, [
    { url: R1, element: "images", motif: "photo en double" },
  ]);
});
test("empreinte : pages, retraits et octets du SQL", () => {
  const m = [{ id: "a", blob: "1" }];
  const e = [
    empreinteLot(lu(R1), m),
    empreinteLot(lu(R1, R3), m),
    empreinteLot(lu(`${R1} (cachée)`), m),
    empreinteLot(lu(R1, `Retrait prévu sur ${R1}, texte : doublon`), m),
    empreinteLot(lu(R1), [{ id: "a", blob: "2" }]),
  ];
  assert.equal(new Set(e).size, 5);
  assert.equal(
    e[0],
    empreinteLot(lu(R1, "Hors affichage : simple commentaire"), m),
  );
});

// ── Migrations ─────────────────────────────────────────────────────────────
test("migration : contenu, autre ou ambigu", () => {
  for (const [attendu, id, sql] of [
    ["contenu", "20261231_seo_r3_x", "select 1"],
    ["contenu", "20261231120000_seo_reference_x", "select 1"],
    ["contenu", "20270101_lot", 'UPDATE public."__seo_gamme_conseil" SET a=1'],
    ["contenu", "20270101_lot", "insert into __seo_marque values (1)"],
    ["contenu", "20251231_fix", "delete from __seo_item_switch"],
    ["contenu", "20270101_x", "update __seo_family_gamme_car_switch set a=1"],
    ["contenu", "20270101_x", "copy __blog_advice from stdin"],
    ["autre", "20270101_x", "-- update __blog_advice set a=1\nselect 1"],
    ["autre", "20270101_x", "insert into __seo_gsc_daily values (1)"],
    ["autre", "20270101_x", "insert into __seo_r8_snapshot_store values (1)"],
    ["autre", "20270101_x", "create trigger t execute function f()"],
    ["ambigu", "20270101_x", "insert into __seo_table_inconnue values (1)"],
    ["ambigu", "20270101_x", "select public.rebuild_gamme_cache(1)"],
    ["ambigu", "20270101_x", "refresh materialized view mv_x"],
    ["ambigu", "20270101_x", "execute format('update %I set a=1', t)"],
  ])
    assert.equal(classer(id, sql), attendu, sql);
});
test("migration : la liste des gammes est écrite, jamais déduite", () => {
  const g = (sql) => {
    const { gammes, oubliees } = gammesDe(sql);
    return [gammes.join(), oubliees.join()];
  };
  const W = "UPDATE __seo_gamme SET a=1 WHERE ";
  const L = "-- Gammes écrites : 1, 2\n";
  for (const [sql, ...attendu] of [
    [`${L}${W}sg_pg_id::text IN ('1', 2)`, "1,2", ""],
    [`${L}${W}sg_pg_id = 3`, "1,2", "3"],
    [`${W}sg_pg_id = 1`, "", "1"],
    // Un calcul, une négation ou un résultat comparé ne dit pas quelle gamme est écrite.
    [`-- Gammes écrites : 2\n${W}sg_pg_id::int = 1::int + 1`, "2", ""],
    [`-- Gammes écrites : 12\n${W}sg_pg_id::text = '1' || '2'`, "12", ""],
    [`${L}${W}NOT ( sg_pg_id = 3 ) OR 1 + sg_pg_id = 4`, "1,2", ""],
    [`${L}${W}(sg_pg_id = 3) IS FALSE`, "1,2", ""],
    [`${L}${W}(sg_pg_id = 3) = false`, "1,2", ""],
    [
      `${L}${W}(sg.sg_pg_id::int = 3::int AND b = 'x') OR "sg_pg_id" IN (1, '4')`,
      "1,2",
      "3,4",
    ],
    // Une mention au passage n'est pas la liste ; un texte publié non plus.
    [`-- Scope : gamme 1, 1 ligne(s)\n${W}sg_pg_id = 1`, "", "1"],
    [`${W}sg_pg_id = 1 AND t = '\n-- Gammes écrites : 1\n'`, "", "1"],
    [
      `${L}DO $x$ BEGIN ${W}sg_pg_id = '1' AND t = $t$<p>pg_id = 7</p>$t$; END $x$`,
      "1,2",
      "",
    ],
  ])
    assert.deepEqual(g(sql), attendu, sql);
});
test("garde : une condition lue à moitié ne passe jamais sans la liste", async () => {
  const m = async (sql) =>
    (
      await juger(
        monde({
          lots: { 1: { ...lotSimple(1), sql: { x: sql, "x.down": "y" } } },
          releves: [[1, "avant", 5]],
        }),
        1,
      )
    ).join();
  const W = "UPDATE __seo_gamme_conseil SET a=1 WHERE sgc_pg_id::int = 1";
  for (const suite of [
    "",
    " OR sgc_pg_id::int = 1::int + 1",
    " OR sgc_pg_id::text = '1' || '2'",
    " OR NOT ( sgc_pg_id::int = 1 )",
    " OR (sgc_pg_id::int = 1) IS FALSE",
    " OR sgc_pg_id = ANY(ARRAY[1,2])",
    " OR sgc_id = 99",
  ])
    assert.match(await m(`-- gamme 1\n${W}${suite}`), /Gammes écrites/, suite);
  assert.equal(await m(`-- Gammes écrites : 1\n${W}`), "");
  assert.match(await m(`-- Gammes écrites : 1, 2\n${W}`), /pour la gamme 2/);
});

// ── Comparaison ────────────────────────────────────────────────────────────
const img = (n, x = {}) => ({
  src: `/img/${n}.webp`,
  contenu: true,
  cassee: false,
  floue: false,
  empreinte: n.repeat(16),
  ...x,
});
const vue = (url, x = {}) => ({
  statut: 200,
  adresse: url,
  h1: "Plaquettes",
  canonique: url,
  noindex: false,
  sections: 8,
  texte: 5000,
  debordement: 0,
  images: [img("1"), img("a")],
  ...x,
});
const releve = (version, x = {}, lcp = 3000, second = null, url = R1) => ({
  pages: [
    { url, version, vues: { mobile: vue(url, x), desktop: vue(url, x) } },
  ],
  vitesse: {
    [url]: { "largest-contentful-paint": [lcp - 100, lcp, lcp + 100] },
  },
  ...(second && {
    vitesse2: { [url]: { "largest-contentful-paint": [second] } },
  }),
});
const D = lu(R1);
const verdict = (x, lcp, second, d = D) =>
  comparer(releve("a"), releve("b", x, lcp, second), d).verdict;

test("comparaison : une page saine et changée passe", () => {
  assert.equal(verdict(), "ok");
});
test("comparaison : chaque dégradation est un refus", () => {
  for (const [nom, x] of Object.entries({
    statut: { statut: 404 },
    redirection: { adresse: "/" },
    noindex: { noindex: true },
    canonique: { canonique: "/x" },
    titre: { h1: "" },
    sections: { sections: 7 },
    texte: { texte: 4000 },
    "image perdue": { images: [img("1")] },
    "image cassée": { images: [img("1"), img("a", { cassee: true })] },
    "image floue": { images: [img("1"), img("a", { floue: true })] },
    "image répétée": { images: [img("1"), img("a"), img("1")] },
    débordement: { debordement: 40 },
  }))
    assert.equal(verdict(x), "refus", nom);
});
test("comparaison : un retrait prévu ne couvre que sa page et son élément", () => {
  const d = lu(R1, `Retrait prévu sur ${R1}, images : photo en double`);
  assert.equal(verdict({ images: [img("1")] }, 3000, null, d), "ok");
  assert.equal(verdict({ sections: 7 }, 3000, null, d), "refus");
});
test("comparaison : vitesse, refus seulement après la seconde série", () => {
  assert.equal(verdict({}, 3149), "ok");
  assert.equal(verdict({}, 3151), "a-confirmer");
  assert.equal(verdict({}, 3151, 3200), "refus");
  assert.equal(verdict({}, 3151, 3000), "ok");
  const sans = releve("b");
  sans.vitesse = {};
  assert.equal(comparer(releve("a"), sans, D).verdict, "refus");
});
test("comparaison : cinq pages servies, toutes chronométrées", () => {
  const urls = [1, 2, 3, 4, 5].map(
    (n) => `/blog-pieces-auto/conseils/gamme-${n}`,
  );
  const cinq = (version, lcp5) => {
    const r = urls.map((url, i) =>
      releve(version, { images: [] }, i === 4 ? lcp5 : 3000, null, url),
    );
    return {
      pages: r.flatMap((x) => x.pages),
      vitesse: Object.assign({}, ...r.map((x) => x.vitesse)),
    };
  };
  const avant = cinq("a", 3000);
  assert.equal(comparer(avant, cinq("b", 3000), lu(...urls)).verdict, "ok");
  const lent = comparer(avant, cinq("b", 3200), lu(...urls));
  assert.equal(lent.verdict, "a-confirmer");
  assert.match(JSON.stringify(lent.lentes), /gamme-5/);
  const oubli = cinq("b", 3000);
  delete oubli.vitesse[urls[4]];
  assert.equal(comparer(avant, oubli, lu(...urls)).verdict, "refus");
});
test("comparaison : chaque page déclarée doit avoir changé", () => {
  const deux = (v1, v2) => ({
    pages: [
      ...releve(v1).pages,
      ...releve(v2, { images: [] }, 3000, null, R3).pages,
    ],
    vitesse: {
      ...releve(v1).vitesse,
      ...releve(v2, {}, 3000, null, R3).vitesse,
    },
  });
  assert.equal(
    comparer(deux("a", "b"), deux("c", "b"), lu(R1, R3)).verdict,
    "perime",
  );
  assert.equal(
    comparer(deux("a", "b"), deux("c", "d"), lu(R1, R3)).verdict,
    "ok",
  );
  assert.equal(
    comparer(
      deux("a", "b"),
      deux("c", "b"),
      lu(R1, `${R3} (sans changement visible)`),
    ).verdict,
    "ok",
  );
});
test("comparaison : retour en arrière prouvé, différent d'une ancienne page", () => {
  const a = releve("a");
  assert.equal(comparer(a, releve("a"), D, "origine").verdict, "ok");
  assert.equal(comparer(a, releve("b"), D, "origine").verdict, "perime");
  assert.equal(comparer(a, releve("a"), D, "change").verdict, "perime");
});
test("comparaison : sans relevé d'avant, chaque page est jugée seule", () => {
  assert.equal(comparer(null, releve("b"), D).verdict, "ok");
  for (const x of [
    { statut: 404 },
    { noindex: true },
    { h1: "" },
    { debordement: 40 },
    { images: [img("1", { floue: true })] },
    { images: [img("1"), img("1")] },
  ])
    assert.equal(comparer(null, releve("b", x), D).verdict, "refus");
});
test("doublons : même fichier ou même image recadrée de près", () => {
  const r = releve("a", {
    images: [img("1"), img("a", { empreinte: "1".repeat(15) + "0" })],
  });
  assert.equal(doublons(r).length, 2);
});

// ── Copies Redis ───────────────────────────────────────────────────────────
const ici = (p) => fileURLToPath(new URL(`../../${p}`, import.meta.url));
test("copies : les clés suivent le code du site", () => {
  const lire = (p) => readFileSync(ici(`backend/src/${p}`), "utf8");
  const gamme = lire("modules/gamme-rest/services/gamme-rpc.service.ts");
  for (const k of [
    "`gamme:rpc:v2:${pgId}`",
    "`gamme:rpc:v2:stale:${pgId}`",
    "`gamme:resp:v2:${segment}:${pgId}`",
    "`gamme:brands:v2:${pgId}`",
  ])
    assert.ok(gamme.includes(k), k);
  assert.ok(
    lire("modules/blog/services/r3-guide.service.ts").includes(
      "'r3-guide:v5:'",
    ),
  );
  assert.ok(
    lire("modules/catalog/services/gamme-price-preview.service.ts").includes(
      "`gamme:price-preview:${pgId}`",
    ),
  );
  assert.match(
    lire("modules/seo/services/r6-guide-link-policy.service.ts"),
    /CACHE_SEGMENTS = \['r6c0', 'r6c1'\]/,
  );
  assert.match(
    lire("modules/seo/services/r4-consolidation-policy.service.ts"),
    /CACHE_SUFFIXES = \['', '\.r4c1'\]/,
  );
  assert.equal(clesCopies(R1).length, 8);
  assert.equal(clesCopies(R3).length, 4);
});
test("copies : seules les clés du lot sont effacées, et une panne arrête le relevé", () => {
  const t = mkdtempSync(join(tmpdir(), "redis-"));
  // Faux Redis : un fichier par clé.
  writeFileSync(
    join(t, "docker"),
    `#!/usr/bin/env bash
[ "$1 $2 $3 $4" = "exec redis-preprod redis-cli --raw" ] || exit 9
[ -z "$PANNE" ] || { echo "NOAUTH Authentication required."; exit 0; }
g=$5; shift 5; n=0
for k in "$@"; do if [ -f "$BASE/$k" ]; then n=$((n+1)); [ "$g" != DEL ] || rm "$BASE/$k"; fi; done
echo $n
`,
  );
  chmodSync(join(t, "docker"), 0o755);
  const base = join(t, "base");
  mkdirSync(base);
  const etrangere = [
    "gamme:rpc:v2:4020",
    "r3-guide:v5:r6c0:disque",
    "panier:gamme:1",
  ];
  for (const k of [...clesCopies(R1), ...etrangere])
    writeFileSync(join(base, k), "");
  writeFileSync(join(t, "lot.json"), JSON.stringify({ declaration: lu(R1) }));
  writeFileSync(join(t, "releve.json"), JSON.stringify(releve("a")));
  const lancer = (geste, env = {}) =>
    spawnSync(
      process.execPath,
      [
        ici("scripts/ci/pages-lot.mjs"),
        "copies",
        join(t, "lot.json"),
        geste,
        join(t, "releve.json"),
      ],
      {
        env: {
          ...process.env,
          PATH: `${t}:${process.env.PATH}`,
          BASE: base,
          ...env,
        },
        encoding: "utf8",
      },
    );
  assert.equal(lancer("vider").status, 0);
  assert.ok(clesCopies(R1).every((k) => !existsSync(join(base, k))));
  assert.ok(etrangere.every((k) => existsSync(join(base, k))));
  // Aucune copie recréée après la visite : ce n'est pas le Redis de cette page.
  assert.equal(lancer("revues").status, 1);
  writeFileSync(join(base, clesCopies(R1)[0]), "");
  assert.equal(lancer("revues").status, 0);
  assert.equal(lancer("vider", { PANNE: "1" }).status, 1);
});

// ── Faux GitHub ────────────────────────────────────────────────────────────
const H = 3600e3,
  T0 = Date.parse("2027-01-10T00:00:00Z"),
  iso = (h) => new Date(T0 + h * H).toISOString();
const MIG = "backend/supabase/migrations/";
const conseil = (n) =>
  `-- Gammes écrites : ${n}\nUPDATE __seo_gamme_conseil SET a=1 WHERE sgc_pg_id = '${n}'`;

// Comme Git : même contenu, même empreinte.
const blob = (t) => createHash("sha1").update(t).digest("hex");

/** Monde d'essai : `lots`, `ecritures` [lot, id, début, issue], `releves` [lot, moment, début, verdict]. */
function monde({ lots, ecritures = [], releves = [] }) {
  const src = {
    pr: async (n) => ({
      number: n,
      body: lots[n].corps,
      head: { sha: `t${n}` },
      merged_at: lots[n].ouverte ? null : iso(0),
    }),
    fichiers: async (n) =>
      [
        ...Object.keys(lots[n].sql).map((nom) => ({
          filename: `${MIG}${nom}.sql`,
          sha: blob(lots[n].sql[nom]),
        })),
        ...(lots[n].autres ?? ["audit/x.json"]).map((filename) => ({
          filename,
          sha: "x",
        })),
      ].map((f) => ({ status: "added", ...f })),
    avis: async (n) => lots[n].avis ?? [],
    ecart: async () => ({ status: "ahead", files: lots.ecart ?? [] }),
    sql: (nom, b) =>
      Object.values(lots)
        .flatMap((l) => Object.values(l.sql ?? {}))
        .find((t) => blob(t) === b),
    ecritures: async () =>
      ecritures.map(([lot, ids, h, issue = "success", x = {}], i) => ({
        id: 1000 + i,
        head_branch: "main",
        run_attempt: 1,
        display_title: `${x.lecture ? "État" : "Écriture"} en base · lot ${lot} · ${ids}`,
        status: issue === "encours" ? "in_progress" : "completed",
        conclusion:
          issue === "encours" ? null : issue === "refusee" ? "failure" : issue,
        created_at: iso(h),
        updated_at: iso(h + 0.1),
        issue,
      })),
    taches: async (id) => {
      if (id >= 1000)
        return [
          {
            name: "🗄️ Mini migration engine",
            conclusion:
              ecritures[id - 1000][3] === "refusee" ? "skipped" : "failure",
          },
          ...["registre", "solde"].flatMap((k) => {
            const v = ecritures[id - 1000][4]?.[k];
            const nom = k === "solde" ? "Lots précédents soldés" : "Registre";
            return v ? [{ name: `${nom} · ${v}`, conclusion: "success" }] : [];
          }),
        ];
      const [lot, moment, , v = "ok", x = {}] = releves[id];
      const l = await lireLot(lot, src);
      return [
        { name: "🖼️ Visual Regression", conclusion: "success" },
        {
          name: `Preuve ${moment} · lot ${lot} · ${x.empreinte ?? empreinteLot(l.declaration, l.migrations)} · ${v}`,
          conclusion: "success",
          ...x.tache,
        },
      ];
    },
    releves: async () =>
      releves.map(([lot, moment, h, v = "ok", x = {}], i) => ({
        id: i,
        head_branch: "main",
        run_attempt: 1,
        display_title: `Pages ${moment} · lot ${lot}`,
        status: "completed",
        conclusion: v === "ok" ? "success" : "failure",
        created_at: iso(h),
        ...x,
      })),
    artefacts: async (id) => {
      const [lot, moment, , v = "ok", x = {}] = releves[id];
      const l = await lireLot(lot, src);
      if (x.piece === null) return [];
      return [
        {
          id: 50 + id,
          expired: false,
          name: `pages-${moment}-${lot}-${x.empreinte ?? empreinteLot(l.declaration, l.migrations)}-${v}`,
          ...x.piece,
        },
      ];
    },
  };
  return src;
}
const lotSimple = (n, x = {}) => ({
  corps: corps(r3(n)),
  sql: {
    [`20270101_seo_r3_gamme_${n}`]: conseil(n),
    [`20270101_seo_r3_gamme_${n}.down`]: `-- retour\nUPDATE __seo_gamme_conseil SET a=0 WHERE sgc_pg_id = '${n}'`,
  },
  ...x,
});
const id = (n) => `20270101_seo_r3_gamme_${n}`;
const juger = async (src, n, h = 10) =>
  garder(await lireLot(n, src), await lireSuivi(src, null), src, T0 + h * H);
const APPROUVE = (x = {}) => ({
  user: {
    login: (process.env.GITHUB_REPOSITORY ?? "").split("/")[0] || "ak125",
  },
  state: "APPROVED",
  commit_id: "t1",
  body: "Correction de danger : circuit resté sous pression\nAvis de Codex : VERDICT-CODEX-groupe-35",
  ...x,
});

test("garde : pas de relevé d'avant, pas de fusion", async () => {
  const lots = { 1: lotSimple(1) };
  assert.match((await juger(monde({ lots }), 1)).join(), /introuvable/);
  assert.deepEqual(
    await juger(monde({ lots, releves: [[1, "avant", 5]] }), 1),
    [],
  );
  assert.match(
    (await juger(monde({ lots, releves: [[1, "avant", 5]] }), 1, 78)).join(),
    /72 heures/,
  );
});
test("garde : une preuve qui ne correspond pas exactement ne compte pas", async () => {
  const lots = { 1: lotSimple(1) };
  for (const [nom, r] of Object.entries({
    "autre SQL ou autres pages": [
      1,
      "avant",
      5,
      "ok",
      { empreinte: "0".repeat(12) },
    ],
    expirée: [1, "avant", 5, "ok", { piece: { expired: true } }],
    absente: [1, "avant", 5, "ok", { piece: null }],
    "jamais rejugée": [
      1,
      "avant",
      5,
      "ok",
      { tache: { conclusion: "failure" } },
    ],
    annulée: [1, "avant", 5, "ok", { conclusion: "cancelled" }],
    "lancée d'une branche": [1, "avant", 5, "ok", { head_branch: "x" }],
    relancée: [1, "avant", 5, "ok", { run_attempt: 2 }],
    "pièce d'un autre lot": [
      1,
      "avant",
      5,
      "ok",
      { piece: { name: "pages-avant-2-000000000000-ok" } },
    ],
    "titre approchant": [
      1,
      "avant",
      5,
      "ok",
      { display_title: "Pages avant · lot 1 bis" },
    ],
  }))
    assert.match(
      (await juger(monde({ lots, releves: [r] }), 1)).join(),
      /introuvable/,
      nom,
    );
});
test("garde : déclaration trop courte, retour absent, SQL illisible", async () => {
  const sans = lotSimple(1);
  delete sans.sql[`${id(1)}.down`];
  const deux = lotSimple(1);
  deux.sql["20270101_seo_r3_gamme_9"] = conseil(9);
  deux.sql["20270101_seo_r3_gamme_9.down"] = "x";
  const flou = { corps: "", sql: { "20270101_x": "execute format('%s', q)" } };
  const m = async (l) => (await juger(monde({ lots: { 1: l } }), 1)).join();
  assert.match(await m(sans), /\.down\.sql absent/);
  assert.match(await m(deux), /pas de page R3 déclarée pour la gamme 9/);
  assert.match(await m(flou), /illisible/);
  assert.match(await m({ ...lotSimple(1), corps: "rien" }), /absente du corps/);
  assert.equal(
    await m({
      ...flou,
      corps: corps("Hors affichage : tables de suivi seulement"),
    }),
    "",
  );
  assert.equal(await m({ corps: "", sql: { "20270101_x": "select 1" } }), "");
});

test("garde : chaque gamme écrite a sa page, une page de plus n'en remplace pas une autre", async () => {
  const m = async (lignes, sql, nom = "20270101_lot") =>
    (
      await juger(
        monde({
          lots: {
            1: {
              corps: corps(...lignes),
              sql: { [nom]: sql, [`${nom}.down`]: "x" },
            },
          },
          releves: [[1, "avant", 5]],
        }),
        1,
      )
    ).join();
  const deux =
    "-- Gammes écrites : 1, 2\nUPDATE __seo_gamme SET a=1 WHERE sg_pg_id IN (1,2)";
  const un = "/pieces/first-1.html";
  assert.match(await m([un, "/pieces/autre-3.html"], deux), /pour la gamme 2/);
  assert.equal(await m([un, "/pieces/second-2.html"], deux), "");
  // Une R1 ne couvre pas un SQL de R3.
  const r3Sql =
    "-- Gammes écrites : 1\nUPDATE __seo_gamme_conseil SET a=1 WHERE sgc_pg_id='1'";
  assert.match(await m([un], r3Sql, "20270101_seo_r3_x"), /pas de page R3/);
  assert.equal(await m([un, r3(1)], r3Sql, "20270101_seo_r3_x"), "");
  const flou = "INSERT INTO __seo_gamme VALUES (1, 'x')";
  assert.match(await m([un], flou), /liste des gammes absente/);
  assert.equal(await m([un], `-- Gammes écrites : 1\n${flou}`), "");
  assert.equal(
    await m(
      ["/legal/retours"],
      "UPDATE ___legal_pages SET a=1 WHERE k='retours'",
    ),
    "",
  );
});

const PUBLIEE = "20261231_seo_r3_volant_moteur_gaz";
const base = () => ({ 1: lotSimple(1), 2: lotSimple(2) });
const A1 = [1, "avant", 0],
  A2 = [2, "avant", 5];
test("garde : le lot suivant attend le relevé d'après", async () => {
  const j = (x) =>
    juger(
      monde({
        lots: base(),
        ecritures: [[1, id(1), 1]],
        releves: [A1, A2],
        ...x,
      }),
      2,
    );
  assert.match((await j({})).join(), /#1 attend : son relevé d'après manque/);
  assert.deepEqual(await j({ releves: [A1, A2, [1, "apres", 2]] }), []);
  assert.match(
    (await j({ releves: [A1, A2, [1, "apres", 0.5]] })).join(),
    /#1/,
  );
  assert.match(
    (await j({ releves: [A1, A2, [1, "apres", 2, "perime"]] })).join(),
    /manque/,
  );
  // Un refus reste un refus : un relevé vert ensuite, sans rien changer, ne l'efface pas.
  assert.match(
    (
      await j({ releves: [A1, A2, [1, "apres", 2, "refus"], [1, "apres", 3]] })
    ).join(),
    /dégradées/,
  );
  assert.deepEqual(
    await j({ releves: [A1, A2, [1, "apres", 2, "perime"], [1, "apres", 3]] }),
    [],
  );
  assert.deepEqual(await j({ ecritures: [[1, id(1), 1, "refusee"]] }), []);
  assert.match(
    (await j({ ecritures: [[1, id(1), 1, "encours"]] })).join(),
    /#1/,
  );
  assert.match(
    (await j({ ecritures: [[1, id(1), 1, "failure"]] })).join(),
    /#1/,
  );
});
test("solde : une preuve absente, expirée trop tôt ou d'autres pages ne solde rien", async () => {
  const j = (x, h) =>
    juger(
      monde({
        lots: base(),
        ecritures: [[1, id(1), 1]],
        releves: [A1, [2, "avant", h ? h - 1 : 5], [1, "apres", 2, "ok", x]],
      }),
      2,
      h,
    );
  assert.deepEqual(await j({}), []);
  for (const x of [
    { piece: null },
    { piece: { expired: true } },
    { empreinte: "0".repeat(12) },
    { tache: { conclusion: "failure" } },
    { tache: { name: "autre" } },
    { piece: { name: "pages-apres-1-000000000000-ok" } },
  ])
    assert.match((await j(x)).join(), /#1 attend/, JSON.stringify(x));
  // GitHub a effacé la pièce après 90 jours : le verdict vérifié reste, le lot ne se rouvre pas.
  assert.deepEqual(await j({ piece: { expired: true } }, 24 * 92), []);
  assert.deepEqual(await j({ piece: null }, 24 * 92), []);
});
test("solde : une dette ne s'efface que sur une attestation de ce démarrage", async () => {
  const j = async (solde, ...plus) => {
    const src = monde({
      lots: { ...base(), 3: lotSimple(3) },
      ecritures: [[1, id(1), 1], [3, id(3), 3, "success", { solde }], ...plus],
      releves: [A1, [1, "apres", 2, "refus"], [3, "avant", 2], [3, "apres", 4]],
    });
    return [...(await dettes(await lireSuivi(src, null), src)).keys()];
  };
  // Pendant la préparation rien ne bloque : un succès suivant ne prouve rien sur le lot 1.
  assert.deepEqual(await j(null), [1]);
  assert.deepEqual(await j("2020-01-01T00:00:00Z"), [1]);
  assert.deepEqual(await j(`${DEPUIS}`), []);
  // Attestée avant la dette, l'écriture ne la couvre pas.
  assert.deepEqual(await j(`${DEPUIS}`, [1, id(1), 5]), [1]);
});
test("écriture échouée : le registre tranche, sinon l'état reste inconnu et le lot dû", async () => {
  const essai = async (...ecritures) => {
    const src = monde({
      lots: base(),
      ecritures,
      releves: [A1, A2, [1, "apres", 9]],
    });
    const etat = await preparer("1", "apres", src).then(
      (l) => l.attendu,
      (e) => e.message,
    );
    return [etat, (await juger(src, 2)).join()];
  };
  const rate = (registre) => [1, id(1), 1, "failure", { registre }];
  const lecture = (h, registre) => [
    1,
    id(1),
    h,
    "success",
    { lecture: true, registre },
  ];
  for (const e of [
    [rate()],
    [rate("inconnue")],
    [rate("ecrite,rien")],
    [rate(), lecture(0.5, "rien")],
  ])
    assert.match((await essai(...e))[0], /état en base inconnu/);
  // Prouvé par le registre : rien n'est écrit, rien n'est dû ; ou tout est écrit, l'après est dû.
  assert.deepEqual(await essai(rate("rien")), [
    "ce lot n'a pas encore été écrit",
    "",
  ]);
  assert.deepEqual(await essai(rate(), lecture(3, "rien")), [
    "ce lot n'a pas encore été écrit",
    "",
  ]);
  assert.equal((await essai(rate("ecrite")))[0], "change");
  assert.equal((await essai(rate(), lecture(3, "ecrite")))[0], "change");
  assert.equal((await essai(rate(), [1, id(1), 3]))[0], "change");
  const sansApres = monde({ lots: base(), ecritures: [rate()], releves: [A2] });
  assert.match((await juger(sansApres, 2)).join(), /#1 attend/);
});
test("registre : tableau du moteur réduit à l'état de chaque migration", () => {
  const t =
    "ID  STATUS  APPLIED_AT\na  applied  x\nb  pending  —\nc  failed  —\nd  drift  x\ne  applying  —\n";
  const sql = (texte) => () => texte;
  assert.deepEqual(
    etatsLus(t, "a,b,c,d,e,absente", sql("update x set a='commit'")),
    ["ecrite", "rien", "inconnue", "ecrite", "inconnue", "inconnue"],
  );
  assert.deepEqual(etatsLus(t, "b", sql("update x set a=1; COMMIT;")), [
    "inconnue",
  ]);
  const etat = (texte) => etatsLus(t, "b", sql(texte))[0];
  for (const fin of [
    "COMMIT",
    "END",
    "END TRANSACTION",
    "end work",
    "/* x */ END",
    "ABORT",
    "/* note /* interne */ fin */ END TRANSACTION",
    '/* " */ select "a\'b"; END',
    "select 'texte jamais fermé",
    "/* note non terminée",
    "/* note /* interne */",
    "select $été$non terminé",
    "select $A$bonjour$a$;",
    'select "nom jamais fermé',
    "-- note\rEND",
  ])
    assert.equal(etat(`update x set a=1;\n${fin};`), "inconnue", fin);
  for (const texte of [
    "create temp table t (a int) on commit drop; update x set a=1;",
    "DO $x$ BEGIN update x set a=1; END; $x$;",
    "DO $$ BEGIN IF a THEN b; END IF; END $$;",
    "update x set a = 'fin; END; COMMIT;'; -- ; END;",
    "update x set a = case when b then 1 else 2 end;",
    "update x set a=1; /* note /* ; END; */ ; COMMIT; */ select 1;",
    "update x set \"a'b\"=1; -- l'apostrophe",
    "select $été$oui$été$, $A$ $a$ END; $A$; /* /* a */ fin du fichier */",
    'select "x; END;";',
  ])
    assert.equal(etat(texte), "rien", texte);
  assert.deepEqual(etatsLus("", "a", sql("")), ["inconnue"]);
});

test("deux écritures dans une PR : l'après attend la dernière", async () => {
  const l = lotSimple(1);
  l.corps = corps(r3(1), "/pieces/gamme-1-1.html");
  l.sql["20270101_seo_r1_gamme_1"] = conseil(1);
  l.sql["20270101_seo_r1_gamme_1.down"] = "x";
  const lots = { 1: l, 2: lotSimple(2) };
  const un = [1, id(1), 1],
    deux = [1, "20270101_seo_r1_gamme_1", 80];
  await assert.rejects(
    preparer("1", "apres", monde({ lots, ecritures: [un], releves: [A1] })),
    /reste à écrire : 20270101_seo_r1_gamme_1/,
  );
  // La seconde écriture garde le relevé pris avant la première, même vieux.
  assert.deepEqual(
    await juger(monde({ lots, ecritures: [un], releves: [A1] }), 1, 80),
    [],
  );
  const src = monde({ lots, ecritures: [un, deux], releves: [A1] });
  assert.equal((await preparer("1", "apres", src)).attendu, "change");
  const suivi = await lireSuivi(
    monde({ lots, ecritures: [un, deux], releves: [A1, [1, "apres", 2]] }),
    null,
  );
  assert.equal((await dettes(suivi, src)).size, 1);
  await assert.rejects(preparer("1", "avant", src), /trop tard/);
});
test("refus, puis retour exact : prouvé, puis soldé", async () => {
  const retour = {
    corps: corps("Retour arrière du lot : #1"),
    sql: { "20270102_seo_r3_retour": lotSimple(1).sql[`${id(1)}.down`] },
  };
  const lots = { ...base(), 3: retour };
  const ecritures = [[1, id(1), 1]];
  const releves = [A1, A2, [1, "apres", 2, "refus"]];
  assert.deepEqual(await juger(monde({ lots, ecritures, releves }), 3), []);
  for (const [nom, x] of Object.entries({
    "autre texte": { sql: { a: "UPDATE __seo_gamme_conseil SET a=2" } },
    "espaces dans un texte": {
      sql: { a: `${lotSimple(1).sql[`${id(1)}.down`]} ` },
    },
    "changement en plus": {
      sql: { ...retour.sql, b: "UPDATE __blog_advice SET a=2" },
    },
    "fichier étranger": { autres: ["frontend/app/root.tsx"] },
  }))
    assert.match(
      (
        await juger(
          monde({
            lots: { ...lots, 3: { ...retour, ...x } },
            ecritures,
            releves,
          }),
          3,
        )
      ).join(),
      /inverse exact/,
      nom,
    );
  assert.match(
    (await juger(monde({ lots, releves }), 3)).join(),
    /jamais été écrit/,
  );
  const apresRetour = [...ecritures, [3, "20270102_seo_r3_retour", 3]];
  const src = monde({ lots, ecritures: apresRetour, releves });
  assert.equal((await preparer("1", "apres", src)).attendu, "origine");
  assert.match(
    (await juger(src, 2)).join(),
    /#1 attend : son relevé d'après manque/,
  );
  assert.deepEqual(
    await juger(
      monde({
        lots,
        ecritures: apresRetour,
        releves: [...releves, [1, "apres", 4]],
      }),
      2,
    ),
    [],
  );
});
test("danger : décidé par l'approbation de Marwane sur ce SQL, jamais par la PR", async () => {
  const essai = async (avis, x = {}) => {
    const src = monde({
      lots: { 1: lotSimple(1, { avis: [avis], ...x }), ecart: x.ecart },
    });
    return dangerDe(await lireLot(1, src), src);
  };
  assert.ok(await essai(APPROUVE()));
  assert.ok(await essai(APPROUVE({ commit_id: "ancien" })));
  for (const [nom, d] of Object.entries({
    "autre personne": essai(
      APPROUVE({ user: { login: "automecanik-agents[bot]" } }),
    ),
    "approbation retirée": essai(APPROUVE({ state: "DISMISSED" })),
    commentaire: essai(APPROUVE({ state: "COMMENTED" })),
    "sans avis de Codex": essai(
      APPROUVE({ body: "Correction de danger : circuit sous pression" }),
    ),
    "approbation simple": essai(APPROUVE({ body: "" })),
    "SQL changé depuis": essai(APPROUVE({ commit_id: "ancien" }), {
      ecart: [{ filename: `${MIG}${id(1)}.sql` }],
    }),
    "autre chose dans la PR": essai(APPROUVE(), {
      autres: ["backend/src/main.ts"],
    }),
  }))
    assert.equal(await d, null, nom);
});
test("danger : passe devant un lot refusé, sans le solder, et ne s'annule pas", async () => {
  const lots = { ...base(), 1: lotSimple(1, { avis: [APPROUVE()] }) };
  const refuse = {
    ecritures: [[2, id(2), 1]],
    releves: [
      [2, "avant", 0],
      [2, "apres", 2, "refus"],
      [1, "avant", 5],
    ],
  };
  const src = monde({ lots, ...refuse });
  assert.deepEqual(await juger(src, 1), []);
  assert.equal((await dettes(await lireSuivi(src, null), src)).size, 1);
  const retour = {
    corps: corps("Retour arrière du lot : #1"),
    sql: { r: lotSimple(1).sql[`${id(1)}.down`] },
  };
  assert.match(
    (
      await juger(
        monde({ lots: { ...lots, 3: retour }, ecritures: [[1, id(1), 6]] }),
        3,
      )
    ).join(),
    /rétablirait la consigne dangereuse/,
  );
});
test("danger en panne : sans relevé d'avant, seulement si l'approbation le dit ; rattrapage dû", async () => {
  const lots = (body) => ({
    1: lotSimple(1, { avis: [APPROUVE({ body })] }),
    2: lotSimple(2),
  });
  const { body } = APPROUVE();
  assert.match(
    (await juger(monde({ lots: lots(body) }), 1)).join(),
    /introuvable/,
  );
  const panne = lots(`${body}\nAvant impossible : PREPROD arrêtée`);
  assert.deepEqual(await juger(monde({ lots: panne }), 1), []);
  const src = monde({ lots: panne, ecritures: [[1, id(1), 1]], releves: [A2] });
  assert.equal((await preparer("1", "apres", src)).avant, null);
  assert.match((await juger(src, 2)).join(), /#1 attend/);
});
test("danger en panne : un relevé d'avant trop vieux n'arrête pas, et ne sert plus de référence", async () => {
  const { body } = APPROUVE();
  const lots = (b) => ({ 1: lotSimple(1, { avis: [APPROUVE({ body: b })] }) });
  const panne = lots(`${body}\nAvant impossible : PREPROD arrêtée`);
  const releves = [A1];
  assert.match(
    (await juger(monde({ lots: lots(body), releves }), 1, 80)).join(),
    /72 heures/,
  );
  assert.deepEqual(await juger(monde({ lots: panne, releves }), 1, 80), []);
  const apres = (lots) =>
    preparer(
      "1",
      "apres",
      monde({ lots, ecritures: [[1, id(1), 80]], releves }),
      T0 + 81 * H,
    );
  assert.equal((await apres(panne)).avant, null);
});
test("retour partiel : ni état d'origine, ni solde", async () => {
  const l = lotSimple(1);
  l.sql["20270101_seo_r3_bis"] = `${conseil(1)} AND b=1`;
  l.sql["20270101_seo_r3_bis.down"] = "UPDATE __seo_gamme_conseil SET b=0";
  const retour = {
    corps: corps("Retour arrière du lot : #1"),
    sql: { ra: l.sql[`${id(1)}.down`], rb: l.sql["20270101_seo_r3_bis.down"] },
  };
  const un = [1, `${id(1)},20270101_seo_r3_bis`, 1];
  const apres = (...ecritures) =>
    preparer(
      "1",
      "apres",
      monde({
        lots: { 1: l, 3: retour },
        ecritures: [un, ...ecritures],
        releves: [A1],
      }),
    );
  assert.equal((await apres()).attendu, "change");
  await assert.rejects(
    apres([3, "ra", 3]),
    /retour incomplet, encore en base : 20270101_seo_r3_bis/,
  );
  await assert.rejects(
    apres([3, "ra", 3], [3, "rb", 4, "failure"]),
    /état en base inconnu/,
  );
  const rien = [3, "rb", 4, "failure", { registre: "rien" }];
  await assert.rejects(apres([3, "ra", 3], rien), /retour incomplet/);
  assert.equal((await apres([3, "ra", 3], [3, "rb", 4])).attendu, "origine");
  // Lot récrit après son retour : c'est de nouveau un changement.
  assert.equal((await apres([3, "ra,rb", 3], [1, un[1], 5])).attendu, "change");
  // Un retour qui oublie une migration écrite n'est pas un retour.
  const court = { ...retour, sql: { ra: retour.sql.ra } };
  assert.match(
    (
      await juger(monde({ lots: { 1: l, 3: court }, ecritures: [un] }), 3)
    ).join(),
    /inverse exact/,
  );
});
test("copie lente : l'après attend deux heures quand elle ne se vide pas", async () => {
  const l = {
    corps: corps("/diagnostic-auto/bruit-frein"),
    sql: {
      "20270101_seo_x": "UPDATE __seo_observable SET a=1",
      "20270101_y": "UPDATE __seo_marque SET a='bruit-frein'",
      "20270101_y.down": "x",
    },
  };
  const g = (h) =>
    preparer(
      "1",
      "apres",
      monde({
        lots: { 1: l },
        ecritures: [[1, "20270101_seo_x,20270101_y", 1]],
        releves: [A1],
      }),
      T0 + h * H,
    );
  await assert.rejects(
    g(2),
    /garde une copie 2 h : relever après 2027-01-10T03:06/,
  );
  assert.equal((await g(4)).attendu, "change");
});
test("preuve : la pièce est relue et rejugée, son nom ne suffit pas", () => {
  const declaration = lu(R1);
  const attendu = {
    numero: 1,
    moment: "apres",
    empreinte: "a".repeat(12),
    declaration,
    attendu: "change",
  };
  const lot = {
    numero: 1,
    moment: "apres",
    empreinte: "a".repeat(12),
    declaration,
  };
  const plein = (r) => {
    const t = r.vitesse[R1]["largest-contentful-paint"];
    const cinq = [t[0], t[0], t[1], t[2], t[2]];
    const cles = ["first-contentful-paint", "largest-contentful-paint"];
    cles.push("total-blocking-time", "cumulative-layout-shift");
    r.vitesse[R1] = Object.fromEntries(cles.map((k) => [k, cinq]));
    return { ...r, site: "c".repeat(40) };
  };
  const v = (x = {}, nom = "ok", l = {}) =>
    verifierPiece({
      piece: { name: `pages-apres-1-${"a".repeat(12)}-${nom}` },
      releve: { ...plein(releve("b", x)), lot: { ...lot, ...l } },
      avant: plein(releve("a")),
      attendu,
    });
  assert.equal(v(), null);
  assert.equal(v({ sections: 7 }, "refus"), null);
  assert.match(v({ sections: 7 }), /annoncé ok, verdict recalculé refus/);
  assert.match(v({}, "ok", { numero: 2 }), /ne correspond pas à son nom/);
  assert.match(v({}, "ok", { declaration: lu(R3) }), /ne correspond pas/);
  // Une enveloppe juste ne suffit pas : chaque page, ses deux vues, la version servie et ses mesures.
  const d = { ...attendu, moment: "avant", avant: null };
  for (const [nom, casser] of Object.entries({
    rien: () => {},
    "pages vides": (r) => (r.pages = []),
    "autre page": (r) => (r.pages[0].url = R3),
    "vue absente": (r) => delete r.pages[0].vues.desktop,
    "constats vides": (r) =>
      (r.pages[0].vues.mobile = { statut: 200, adresse: R1 }),
    "erreur 500": (r) => (r.pages[0].vues.mobile.statut = 500),
    "statut absent": (r) => delete r.pages[0].vues.mobile.statut,
    "version du site": (r) => (r.site = "main"),
    "sans vitesse": (r) => delete r.vitesse,
    "un passage perdu": (r) =>
      (r.vitesse[R1] = {
        ...r.vitesse[R1],
        "total-blocking-time": [1, 2, 3, 4],
      }),
  })) {
    const r = structuredClone(plein(releve("a")));
    casser(r);
    const motif = verifierPiece({
      piece: { name: `pages-avant-1-${"a".repeat(12)}-ok` },
      releve: { ...r, lot: { ...lot, moment: "avant" } },
      avant: null,
      attendu: d,
    });
    if (nom === "rien") assert.equal(motif, null);
    else assert.match(motif, /relevé incomplet/, nom);
    assert.equal(incomplet(r, declaration) === null, nom === "rien");
  }
});
test("registre : du lancement à l'état relu, selon les cases cochées", async () => {
  const moteur = readFileSync(
    ici(".github/workflows/apply-supabase-migrations.yml"),
    "utf8",
  );
  const [, condition] = moteur.match(
    /État de ces migrations au registre\n(?: +#.*\n)* +if: \$\{\{ (.*) \}\}\n +id: registre/,
  );
  const lit = (x) =>
    Boolean(
      new Function("inputs", "cancelled", `return ${condition}`)(
        {
          lot: "1",
          status_only: false,
          dry_run: true,
          baseline_only: false,
          ...x,
        },
        () => false,
      ),
    );
  // dry_run est coché par défaut : une lecture du registre garde quand même sa preuve.
  assert.equal(lit({ status_only: true }), true);
  assert.equal(lit({ status_only: true, dry_run: false }), true);
  assert.equal(lit({ dry_run: false }), true);
  assert.equal(lit({}), false);
  assert.equal(lit({ status_only: true, lot: "" }), false);
  assert.equal(lit({ dry_run: false, baseline_only: true }), false);
  const t = mkdtempSync(join(tmpdir(), "registre-"));
  const relu = async (tableau) => {
    writeFileSync(join(t, "tableau"), tableau);
    writeFileSync(join(t, "sortie"), "");
    const r = spawnSync(
      process.execPath,
      [ici("scripts/ci/pages-lot-garde.mjs"), "registre", join(t, "tableau")],
      {
        cwd: ici("."),
        env: { ...process.env, IDS: PUBLIEE, GITHUB_OUTPUT: join(t, "sortie") },
      },
    );
    assert.equal(r.status, 0);
    const registre = readFileSync(join(t, "sortie"), "utf8").match(
      /^etats=(.*)$/m,
    )[1];
    const lots = { 1: lotSimple(1) };
    const src = monde({
      lots,
      ecritures: [
        [1, id(1), 1, "failure"],
        [1, id(1), 3, "success", { lecture: true, registre }],
      ],
      releves: [A1],
    });
    return preparer("1", "apres", src).then(
      (l) => l.attendu,
      (e) => e.message,
    );
  };
  assert.equal(await relu(`${PUBLIEE}  applied  x\n`), "change");
  assert.match(await relu(`${PUBLIEE}  pending  —\n`), /pas encore été écrit/);
  assert.match(await relu("connexion refusée\n"), /état en base inconnu/);
});
test("page cachée : 404 ou 410 des deux côtés, jamais une erreur", () => {
  const declaration = lu(`${R1} (cachée)`);
  const r = (statut) => ({ ...releve("a", { statut }), site: "c".repeat(40) });
  for (const statut of [404, 410])
    assert.equal(incomplet(r(statut), declaration), null);
  for (const statut of [500, 503, 403, 200, undefined])
    assert.match(incomplet(r(statut), declaration), /répond/);
});
test("démarrage : rien n'est refusé avant l'instant fixé", () => {
  const t = Date.parse("2027-01-02T09:30:00Z");
  assert.equal(actif(null), false);
  assert.equal(actif("2027-01-02T09:30:00Z", t - 1), false);
  assert.equal(actif("2027-01-02T09:30:00Z", t), true);
  assert.ok(
    DEPUIS === null || /^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ$/.test(DEPUIS),
  );
});
test("droits : la décision ne peut rien écrire, l'écriture ne décide rien", () => {
  const lire = (f) => readFileSync(ici(`.github/workflows/${f}.yml`), "utf8");
  const [decision, commentaire] = lire("pr-dod-gate").split("\n  commentaire:");
  assert.doesNotMatch(decision, /: write/);
  assert.match(decision, /ref: main/);
  assert.doesNotMatch(commentaire, /checkout@|run:/);
  const moteur = lire("apply-supabase-migrations");
  assert.match(moteur, /ARGS\+=\("--status" "--no-bootstrap"\)/);
  // La lecture du registre marche avec dry_run laissé par défaut ; un essai à blanc seul ne lit rien.
  assert.match(
    moteur,
    /inputs\.lot && \(inputs\.status_only \|\| !inputs\.dry_run\) && !inputs\.baseline_only \}\}\n +id: registre/,
  );
  assert.equal(moteur.match(/secrets\.DATABASE_URL/g).length, 2);
  assert.match(
    lire("visual-gate"),
    /workflow_dispatch' && github\.ref == 'refs\/heads\/main'/,
  );
  assert.match(lire("apply-supabase-migrations"), /environment: base-ecriture/);
  assert.match(
    lire("migration-ledger-freshness"),
    /environment: base-ecriture/,
  );
});
test("danger dégradé : une suite saine, sur les mêmes pages, le solde", async () => {
  const suite = lotSimple(1);
  suite.corps = corps(r3(1), "Suite du lot : #1");
  const lots = { ...base(), 1: lotSimple(1, { avis: [APPROUVE()] }), 4: suite };
  const ecritures = [[1, id(1), 1]];
  const releves = [A1, A2, [1, "apres", 2, "refus"], [4, "avant", 3]];
  assert.deepEqual(await juger(monde({ lots, ecritures, releves }), 4), []);
  const src = monde({
    lots,
    ecritures: [...ecritures, [4, id(1), 4]],
    releves,
  });
  // La suite se compare à l'état d'avant le lot réparé, pas à l'état abîmé.
  assert.equal((await preparer("4", "apres", src)).avant, 50);
  assert.equal((await juger(src, 2)).length, 2);
  assert.deepEqual(
    await juger(
      monde({
        lots,
        ecritures: [...ecritures, [4, id(1), 4]],
        releves: [...releves, [4, "apres", 5]],
      }),
      2,
    ),
    [],
  );
});
test("avant : jamais pris après la première écriture", async () => {
  const src = monde({
    lots: base(),
    ecritures: [[1, id(1), 1]],
    releves: [[1, "avant", 2]],
  });
  assert.equal(await avantDe(1, null, await lireSuivi(src, null), src), null);
});
test("écriture : lot, migrations et titre doivent concorder", async () => {
  const src = monde({ lots: base(), releves: [A1] });
  const g = (lot, ids, titre = `Écriture en base · lot ${lot} · ${ids}`) =>
    garderEcriture({ lot, ids, titre }, src);
  assert.match((await g("1", id(1))).join(), /72 heures|^$/);
  assert.match((await g("1", "")).join(), /nommer/);
  assert.match((await g("1", id(2))).join(), /ne vient pas de la PR/);
  assert.match((await g("1", id(1), "coupé")).join(), /titre/);
  assert.match((await g("", "inconnue")).join(), /indiquer le numéro/);
});
