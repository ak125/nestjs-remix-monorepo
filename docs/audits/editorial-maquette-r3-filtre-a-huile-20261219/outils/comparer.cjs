// Compare les relevés « avant » et « après » de capture.cjs, critère par critère (maquette-r3.md, §1).
// Usage : node docs/audits/editorial-maquette-r3-filtre-a-huile-20261219/outils/comparer.cjs \
//   <dossierRelevés> <alias[,alias…]> [labelAvant=avant] [labelAprès=apres]
// Code de sortie 1 si un invariant A.1 à A.7, A.9 ou A.10 est rompu. A.8 (liens) et B (ordre) sont listés.
// A.4 (critère F.4) : un H3 ajouté est admis s'il est masqué à l'écran ; il est listé.
const fs = require("node:fs");
const path = require("node:path");

const [, , dir, aliases, la = "avant", lb = "apres"] = process.argv;
if (!dir || !aliases) {
  console.error("usage: comparer.cjs <dossier> <alias,alias> [avant] [apres]");
  process.exit(2);
}
const load = (label, alias) =>
  JSON.parse(fs.readFileSync(path.join(dir, `${label}-${alias}-releve.json`), "utf8"));
const bag = (items) => {
  const m = new Map();
  for (const i of items) m.set(i, (m.get(i) || 0) + 1);
  return m;
};
// différence de multi-ensembles : ce que « a » a en plus de « b »
const minus = (a, b) => {
  const out = [];
  for (const [k, n] of a) {
    const d = n - (b.get(k) || 0);
    for (let i = 0; i < d; i++) out.push(k);
  }
  return out;
};
const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);

let broken = 0;
const result = {};
for (const alias of aliases.split(",")) {
  const A = load(la, alias);
  const B = load(lb, alias);
  result[alias] = {};
  for (const vp of Object.keys(A.viewports)) {
    const a = A.viewports[vp];
    const b = B.viewports[vp];
    const lines = [];
    const check = (id, ok, detail) => {
      if (!ok) broken++;
      lines.push({ id, ok, detail: ok ? undefined : detail });
    };
    check("A.1 HTTP 200", a.status === 200 && b.status === 200, `${a.status} → ${b.status}`);
    check(
      "A.2 title, description, canonical, robots, og",
      same(
        [a.title, a.description, a.canonical, a.robots, a.og],
        [b.title, b.description, b.canonical, b.robots, b.og],
      ),
      { avant: [a.title, a.description, a.canonical, a.robots], apres: [b.title, b.description, b.canonical, b.robots] },
    );
    check("A.3 H1", same(a.h1, b.h1), { avant: a.h1, apres: b.h1 });
    const ha = bag(a.headings.filter((h) => h.tag !== "H1").map((h) => `${h.tag} ${h.text}`));
    const hb = bag(b.headings.filter((h) => h.tag !== "H1").map((h) => `${h.tag} ${h.text}`));
    const masques = bag(
      b.headings.filter((h) => h.tag === "H3" && !h.shown).map((h) => `${h.tag} ${h.text}`),
    );
    const ajoutes = minus(hb, ha);
    const ajoutesAffiches = minus(bag(ajoutes), masques);
    check("A.4 ensemble des H2 et H3", !minus(ha, hb).length && !ajoutesAffiches.length, {
      retirés: minus(ha, hb),
      "ajoutés et affichés": ajoutesAffiches,
    });
    const ia = bag(a.sections.map((s) => s.id).concat(a.ids.filter((i) => i === "diagnostic-rapide")));
    const ib = bag(b.sections.map((s) => s.id).concat(b.ids.filter((i) => i === "diagnostic-rapide")));
    check("A.5 ancres des sections", !minus(ia, ib).length && !minus(ib, ia).length, {
      retirées: minus(ia, ib),
      ajoutées: minus(ib, ia),
    });
    const ja = bag(a.jsonld.map((j) => `${j.type} ${j.sha}`));
    const jb = bag(b.jsonld.map((j) => `${j.type} ${j.sha}`));
    check("A.6 JSON-LD", !minus(ja, jb).length && !minus(jb, ja).length, {
      retirés: minus(ja, jb),
      ajoutés: minus(jb, ja),
    });
    const ta = Object.fromEntries(a.sections.map((s) => [s.id, s]));
    const diffText = b.sections
      .filter((s) => ta[s.id] && ta[s.id].textSha !== s.textSha)
      .map((s) => `${s.id} (${ta[s.id].chars} → ${s.chars} caractères)`);
    check("A.7 texte de chaque section", diffText.length === 0, diffText);
    const key = (l) => `${l.href} | ${l.text}`;
    const lka = bag(a.links.map(key));
    const lkb = bag(b.links.map(key));
    const ea = bag(a.errors);
    const eb = bag(b.errors);
    check("A.9 erreurs console et réponses ≥ 400 nouvelles", minus(eb, ea).length === 0, minus(eb, ea));
    if (vp === "390")
      check("A.10 pas de défilement horizontal à 390 px", b.scrollWidth <= b.clientWidth, `${b.scrollWidth} > ${b.clientWidth}`);
    const order = (v) => [...v.sections].sort((x, y) => x.top - y.top).map((s) => s.id);
    const landmarks = (v) =>
      v.headings
        .filter((h) => h.shown && h.tag !== "H1")
        .sort((x, y) => x.top - y.top)
        .map((h) => `${h.top} ${h.tag} ${h.text.slice(0, 60)}`);
    result[alias][vp] = {
      invariants: lines,
      "A.4 H3 ajoutés, masqués à l'écran": ajoutes,
      "A.8 liens retirés": minus(lka, lkb),
      "A.8 liens ajoutés": minus(lkb, lka),
      "B ordre avant": order(a),
      "B ordre après": order(b),
      "B titres visibles après (position en px)": landmarks(b),
      hauteur: `${a.scrollHeight} → ${b.scrollHeight} px`,
      nœuds: `${a.domNodes} → ${b.domNodes}`,
    };
    const ko = lines.filter((l) => !l.ok).map((l) => l.id);
    console.log(
      `${alias} ${vp}px : ${lines.length - ko.length}/${lines.length} invariants tenus${ko.length ? " — ROMPUS : " + ko.join(" ; ") : ""} ; liens −${minus(lka, lkb).length} +${minus(lkb, lka).length} ; hauteur ${a.scrollHeight} → ${b.scrollHeight}`,
    );
  }
}
fs.writeFileSync(path.join(dir, `comparaison-${la}-${lb}.json`), JSON.stringify(result, null, 2));
process.exit(broken ? 1 : 0);
