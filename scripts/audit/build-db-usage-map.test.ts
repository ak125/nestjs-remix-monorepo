/**
 * scripts/audit/build-db-usage-map.test.ts — premier test de ce générateur.
 *
 * Il n'en avait aucun, seul de `scripts/audit/` dans ce cas, parce qu'il n'avait
 * aucun seam : `main()` était appelé nu, donc l'importer réécrivait
 * `audit/db-usage-map.json`. Le premier test ci-dessous vérifie précisément que
 * ce n'est plus vrai — sans quoi aucun des suivants ne serait fiable.
 *
 * DISCIPLINE D'ASSERTION. Aucune égalité sur un cardinal de corpus. `HEAD` bouge
 * (deux fois pendant la seule séance d'analyse de ce correctif) : figer
 * « exactement N call-sites » ferait rougir la garde au premier `Array.from`
 * légitime ajouté au dépôt. On assure des INVARIANTS et des SENTINELLES.
 *
 * ANTI-OVERCLAIM. Chaque cas de régression prouve d'abord, via un oracle qui
 * reproduit la RÈGLE LEGACY, que l'ancien scanner acceptait bien le fantôme.
 * Sans cela le test serait vert sans exercer la régression.
 */
import { test, describe } from "node:test";
import assert from "node:assert/strict";
import * as fs from "node:fs";
import * as path from "node:path";
import * as crypto from "node:crypto";
import * as ts from "typescript";

const {
  scanCallSites,
  scanMigrations,
  classifyCallSite,
} = require("./build-db-usage-map.js");

const REPO_ROOT = path.join(__dirname, "..", "..");
const ARTIFACT = path.join(REPO_ROOT, "audit", "db-usage-map.json");

/** Classe le premier appel `.from()` / `.rpc()` trouvé dans un extrait. */
function classifySnippet(code: string): { kind: string; reason: string } | null {
  const sf = ts.createSourceFile("t.ts", code, ts.ScriptTarget.Latest, true);
  let out: { kind: string; reason: string } | null = null;
  const visit = (n: ts.Node) => {
    if (
      !out &&
      ts.isCallExpression(n) &&
      ts.isPropertyAccessExpression(n.expression) &&
      ts.isIdentifier(n.expression.name) &&
      (n.expression.name.text === "from" || n.expression.name.text === "rpc")
    ) {
      out = classifyCallSite(ts, n, n.expression.name.text);
      return;
    }
    ts.forEachChild(n, visit);
  };
  visit(sf);
  return out;
}

/** Oracle de la RÈGLE LEGACY : tout `.from()`/`.rpc()` à argument littéral était accepté. */
function legacyWouldRecord(code: string): string | null {
  const sf = ts.createSourceFile("t.ts", code, ts.ScriptTarget.Latest, true);
  let name: string | null = null;
  const visit = (n: ts.Node) => {
    if (
      !name &&
      ts.isCallExpression(n) &&
      ts.isPropertyAccessExpression(n.expression) &&
      ts.isIdentifier(n.expression.name) &&
      (n.expression.name.text === "from" || n.expression.name.text === "rpc")
    ) {
      const a = n.arguments[0];
      if (a && (ts.isStringLiteral(a) || ts.isNoSubstitutionTemplateLiteral(a))) {
        name = a.text;
        return;
      }
    }
    ts.forEachChild(n, visit);
  };
  visit(sf);
  return name;
}

describe("seam — importer le module ne doit rien écrire", () => {
  test("audit/db-usage-map.json est inchangé après require()", () => {
    const sha = () =>
      crypto.createHash("sha256").update(fs.readFileSync(ARTIFACT)).digest("hex");
    const before = sha();
    delete require.cache[require.resolve("./build-db-usage-map.js")];
    require("./build-db-usage-map.js");
    assert.equal(before, sha(), "le require a réécrit l'artefact : le seam est absent");
  });
});

describe("récepteur — cas NÉGATIFS (fantômes)", () => {
  test("Buffer.from(<base64>) — le fantôme historique", () => {
    // copie de backend/src/modules/cart/controllers/cart-recovery.controller.ts:8
    const code =
      "const PIXEL = Buffer.from('R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7', 'base64');";
    assert.equal(
      legacyWouldRecord(code),
      "R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7",
      "précondition : l'ancienne règle enregistrait bien ce nom",
    );
    assert.deepEqual(classifySnippet(code), {
      kind: "NOT_DB",
      reason: "js-builtin-static-from",
      recvText: "Buffer",
    });
  });

  test("bucket Storage — ce qu'une simple liste noire de globaux NE voit pas", () => {
    const code = "await this.supabase.storage.from('uploads').upload(p, f.buffer);";
    assert.equal(legacyWouldRecord(code), "uploads", "précondition");
    const r = classifySnippet(code)!;
    assert.equal(r.kind, "NOT_DB");
    assert.equal(r.reason, "supabase-storage-bucket");
  });

  test("Array et TypedArray, au-delà des seuls cas présents aujourd'hui", () => {
    for (const recv of ["Array", "Uint8Array", "Float64Array", "Object"]) {
      const r = classifySnippet(`const x = ${recv}.from('abc');`)!;
      assert.equal(r.kind, "NOT_DB", `${recv}.from doit être rejeté`);
      assert.equal(r.reason, "js-builtin-static-from");
    }
  });
});

describe("récepteur — cas POSITIFS (ne jamais perdre)", () => {
  const CASES: Array<[string, string]> = [
    [
      "accès indexé, zone STOP paiement",
      "await this.paymentDataService['supabase'].from('__paybox_gate_log').insert(row);",
    ],
    [
      "accès indexé, zone image interdite",
      "this.searchService['client'].from('pieces_media_img').select('*');",
    ],
    [
      "parenthèse + cast as any (ce que le TypeChecker perdait)",
      "(this.dataService as any).supabase.from('__diag_maintenance_operation').select('*');",
    ],
    [
      "identifiant nu court, tunnel de commande",
      "await sb.from('___xtr_order').update({ ord_is_pay: '1' });",
    ],
  ];
  for (const [label, code] of CASES) {
    test(`DB — ${label}`, () => {
      const r = classifySnippet(code)!;
      assert.equal(r.kind, "DB", `${label} doit rester un appel DB`);
    });
  }

  test("les 5 verbes du vocabulaire minimal, un par un", () => {
    for (const verb of ["select", "insert", "update", "upsert", "delete"]) {
      const r = classifySnippet(`this.supabase.from('t').${verb}('*');`)!;
      assert.equal(r.kind, "DB");
      assert.equal(r.reason, `postgrest-chain:${verb}`);
    }
  });

  test("`.rpc()` NON chaîné reste DB — 14 des 15 appels réels sont dans ce cas", () => {
    const r = classifySnippet(
      "const { data } = await this.supabase.rpc('mark_order_paid_atomic', { p: 1 });",
    )!;
    assert.equal(r.kind, "DB", "appliquer le chaînage à .rpc() détruirait 14/14 noms de RPC");
    assert.equal(r.reason, "rpc-call");
  });
});

describe("indécidable — visible, jamais jeté", () => {
  test("un objet local homonyme part en UNRESOLVED, pas en DB ni en silence", () => {
    const r = classifySnippet(
      "const emitter = { from: (s: string) => s }; emitter.from('not_a_table');",
    )!;
    assert.equal(r.kind, "UNRESOLVED");
  });

  test("le motif latent `const q = sb.from('t'); q.select()` est UNRESOLVED", () => {
    // 0 occurrence mesurée aujourd'hui, mais forme légale. Si elle apparaît, elle
    // doit devenir visible — et NON disparaître silencieusement de l'inventaire.
    const r = classifySnippet("const q = sb.from('t');")!;
    assert.equal(r.kind, "UNRESOLVED", "sans ce filet, la règle de chaînage serait un drop silencieux");
  });
});

describe("intégration — sur le dépôt réel", () => {
  const cs = scanCallSites(ts);
  const mig = scanMigrations();

  test("les fantômes de récepteur ne sont plus des tables", () => {
    for (const ghost of [
      "R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7",
      "uploads",
    ]) {
      assert.ok(!cs.tableUses.has(ghost), `${ghost} ne doit plus être une table`);
    }
  });

  test("les fantômes SQL ne sont plus attestés par une migration", () => {
    for (const ghost of [
      "sont",
      "_acc_eligible",
      "_disp_eligible",
      "_disp_quarantine_eligible",
      "_gamme_disp_eligible",
    ]) {
      assert.ok(!mig.tablesInMig.has(ghost), `${ghost} ne doit plus être une table de migration`);
    }
  });

  test("les objets effacés par un rollback commenté sont revenus", () => {
    for (const t of [
      "__seo_r8_fingerprints",
      "__seo_r8_keyword_plan",
      "__seo_r8_similarity_index",
      "__seo_entity_sources",
    ]) {
      assert.ok(mig.tablesInMig.has(t), `${t} est créée par une migration et doit être attestée`);
    }
    for (const fn of [
      "__rls_lock_internal_table",
      "__rls_reconcile_internal_tables",
      "refresh_seo_projection_mvs",
    ]) {
      assert.ok(mig.rpcInMig.has(fn), `${fn} est créée par une migration et doit être attestée`);
    }
  });

  test("sentinelles de non-perte — usage préservé", () => {
    for (const t of [
      "__paybox_gate_log",
      "pieces_media_img",
      "___xtr_order",
      "pieces",
      "pieces_price",
      "__diag_maintenance_operation",
    ]) {
      assert.ok(cs.tableUses.has(t), `${t} a perdu son call-site — sur-correction`);
    }
    assert.ok(cs.rpcUses.has("mark_order_paid_atomic"));
  });

  test("bornes de population — inégalités, jamais des cardinaux figés", () => {
    assert.ok(cs.tableUses.size >= 195, `tableUses=${cs.tableUses.size}, effondrement suspect`);
    assert.ok(cs.rpcUses.size >= 14, `rpcUses=${cs.rpcUses.size}, effondrement suspect`);
    assert.ok(mig.tablesInMig.size >= 185, `tablesInMig=${mig.tablesInMig.size}`);
  });

  test("inventaire des raisons d'exclusion CLOS", () => {
    const reasons = new Set(cs.dropped.map((d: any) => d.reason));
    for (const r of reasons) {
      assert.ok(
        ["js-builtin-static-from", "supabase-storage-bucket"].includes(r as string),
        `raison d'exclusion inconnue : ${r} — toute exclusion doit être nommée`,
      );
    }
  });

  test("aucun call-site non résolu aujourd'hui", () => {
    assert.equal(
      cs.unresolved.length,
      0,
      "un UNRESOLVED n'est PAS un seuil à assouplir : soit le récepteur est un " +
        "client DB et la règle de chaînage doit couvrir sa forme, soit il ne l'est " +
        "pas et sa raison d'exclusion doit être nommée. Citer le call-site dans la PR.\n" +
        JSON.stringify(cs.unresolved, null, 2),
    );
  });
});

/* ────────────────────────────────────────────────────────────────────────────
 * RÉSOLUTION DES CONSTANTES — `.from(<constante>)`
 *
 * 771 call-sites passent une constante au lieu d'un littéral. Le scan ne les
 * nomme pas, donc des tables vivantes portent `used_by = 0` et basculent en
 * candidates orphelines.
 *
 * HIÉRARCHIE D'ERREUR, écrite ici parce qu'elle gouverne chaque assertion :
 * un faux « utilisée » est PLUS GRAVE qu'un faux « orpheline ». Une table qui
 * reste à tort dans la liste sera relue avant toute suppression ; une table qui
 * en sort à tort ne sera plus jamais questionnée. Donc, au moindre doute, on
 * REFUSE de résoudre — et un refus est nommé, jamais silencieux.
 *
 * PÉRIMÈTRE V1, testé et non tacite : l'univers de résolution est le corpus
 * déjà scanné (`git ls-files backend/src`). Aucun spécificateur nu (`@repo/*`)
 * n'est franchi. Le test correspondant tombera le jour où ce saut arrivera —
 * c'est voulu : il matérialise la décision au lieu de la laisser implicite.
 * ──────────────────────────────────────────────────────────────────────────── */

const {
  describeDynamicArg,
  collectFileSymbols,
  resolveRelativeSpecifier,
  resolveRootBinding,
  RESOLUTION_REFUSAL_REASONS,
} = require("./build-db-usage-map.js");

/** Parse un extrait et rend le SourceFile + le premier argument de `.from()`. */
function firstFromArg(code: string, file = "backend/src/a.ts") {
  const sf = ts.createSourceFile(file, code, ts.ScriptTarget.Latest, true);
  let arg: ts.Node | null = null;
  const visit = (n: ts.Node) => {
    if (
      !arg &&
      ts.isCallExpression(n) &&
      ts.isPropertyAccessExpression(n.expression) &&
      ts.isIdentifier(n.expression.name) &&
      n.expression.name.text === "from" &&
      n.arguments[0]
    ) {
      arg = n.arguments[0];
    }
    ts.forEachChild(n, visit);
  };
  visit(sf);
  return { sf, arg: arg as unknown as ts.Node };
}

/** Construit la table de symboles d'un corpus synthétique {chemin: source}. */
function symbolsOf(corpus: Record<string, string>) {
  const byFile = new Map<string, any>();
  for (const [f, code] of Object.entries(corpus)) {
    const sf = ts.createSourceFile(f, code, ts.ScriptTarget.Latest, true);
    byFile.set(f, collectFileSymbols(ts, sf));
  }
  return { byFile, corpus: new Set(Object.keys(corpus)) };
}

/** Résout le premier `.from(<x>)` du fichier `entry` dans ce corpus. */
function resolveIn(corpus: Record<string, string>, entry: string) {
  const { byFile, corpus: corpusSet } = symbolsOf(corpus);
  const { arg } = firstFromArg(corpus[entry], entry);
  const desc = describeDynamicArg(ts, arg);
  return resolveRootBinding(ts, arg, desc, entry, byFile, corpusSet);
}

describe("résolution — description syntaxique de l'argument", () => {
  test("OBJ.CLE rend la racine ET la clé, jamais l'objet seul", () => {
    const { arg } = firstFromArg(`sb.from(TABLES.fingerprints).select('*')`);
    assert.deepEqual(describeDynamicArg(ts, arg), {
      form: "OBJ.KEY",
      root: "TABLES",
      key: "fingerprints",
    });
  });

  test("this.CHAMP est une forme distincte", () => {
    const { arg } = firstFromArg(`class S { m(){ this.sb.from(this.TABLE).select('*'); } }`);
    assert.deepEqual(describeDynamicArg(ts, arg), {
      form: "THIS_FIELD", root: "this", key: "TABLE",
    });
  });

  test("un identifiant simple est une forme distincte", () => {
    const { arg } = firstFromArg(`sb.from(TABLE).select('*')`);
    assert.deepEqual(describeDynamicArg(ts, arg), { form: "IDENT", root: "TABLE", key: null });
  });

  test("l'accès indexé OBJ['x'] n'est PAS traité en v1 — forme refusée, pas devinée", () => {
    const { arg } = firstFromArg(`sb.from(TABLES['fingerprints']).select('*')`);
    const d = describeDynamicArg(ts, arg);
    assert.equal(d.form, "UNSUPPORTED");
  });

  test("une clé calculée OBJ[v] est refusée — c'est la porte du faux « utilisée »", () => {
    const { arg } = firstFromArg(`sb.from(TABLES[k]).select('*')`);
    assert.equal(describeDynamicArg(ts, arg).form, "UNSUPPORTED");
  });
});

describe("résolution — même fichier", () => {
  test("const de premier niveau, objet littéral : la clé accédée est résolue", () => {
    const r = resolveIn(
      { "backend/src/a.ts": `const T = { fp: '__seo_r8_fingerprints', qa: '__seo_r8_qa_reviews' } as const;\nsb.from(T.fp).select('*');` },
      "backend/src/a.ts",
    );
    assert.equal(r.table, "__seo_r8_fingerprints");
  });

  test("SEULE la clé accédée est créditée — jamais les autres clés de l'objet", () => {
    const { byFile } = symbolsOf({
      "backend/src/a.ts": `const T = { fp: '__seo_r8_fingerprints', qa: '__seo_r8_qa_reviews' } as const;\nsb.from(T.fp).select('*');`,
    });
    const syms = byFile.get("backend/src/a.ts");
    // L'objet est connu en entier (c'est nécessaire pour indexer la clé)…
    assert.equal(syms.objects.get("T").get("qa"), "__seo_r8_qa_reviews");
    // …mais la résolution d'un call-site sur `fp` ne rend QUE `fp`.
    const r = resolveIn(
      { "backend/src/a.ts": `const T = { fp: '__seo_r8_fingerprints', qa: '__seo_r8_qa_reviews' } as const;\nsb.from(T.fp).select('*');` },
      "backend/src/a.ts",
    );
    assert.equal(r.table, "__seo_r8_fingerprints");
    assert.notEqual(r.table, "__seo_r8_qa_reviews");
  });

  test("une clé absente de l'objet est un refus nommé, pas un null silencieux", () => {
    const r = resolveIn(
      { "backend/src/a.ts": `const T = { fp: 'x' } as const;\nsb.from(T.absente).select('*');` },
      "backend/src/a.ts",
    );
    assert.equal(r.table, null);
    assert.equal(r.refusal, "key-not-in-object");
  });

  test("const local à valeur littérale", () => {
    const r = resolveIn(
      { "backend/src/a.ts": `const TABLE = '__claims';\nsb.from(TABLE).select('*');` },
      "backend/src/a.ts",
    );
    assert.equal(r.table, "__claims");
  });

  test("const à initialiseur NON littéral : refus nommé", () => {
    const r = resolveIn(
      { "backend/src/a.ts": `const TABLE = MAP[k];\nsb.from(TABLE).select('*');` },
      "backend/src/a.ts",
    );
    assert.equal(r.table, null);
    assert.equal(r.refusal, "binding-not-literal");
  });

  test("un paramètre de fonction n'est jamais résolu", () => {
    const r = resolveIn(
      { "backend/src/a.ts": `function q(table: string){ return sb.from(table).select('*'); }` },
      "backend/src/a.ts",
    );
    assert.equal(r.table, null);
    assert.equal(r.refusal, "binding-not-found");
  });
});

describe("résolution — champ de classe, la frontière stricte", () => {
  test("private readonly, jamais réaffecté : résolu", () => {
    const r = resolveIn(
      { "backend/src/a.ts": `class S { private readonly TABLE = '__claims'; m(){ return this.sb.from(this.TABLE).select('*'); } }` },
      "backend/src/a.ts",
    );
    assert.equal(r.table, "__claims");
  });

  test("protected est REFUSÉ — redéclarable en sous-classe", () => {
    const r = resolveIn(
      { "backend/src/a.ts": `class S { protected readonly TABLE = '__claims'; m(){ return this.sb.from(this.TABLE).select('*'); } }` },
      "backend/src/a.ts",
    );
    assert.equal(r.table, null);
    assert.equal(r.refusal, "class-field-not-private-readonly");
  });

  test("public est REFUSÉ pour la même raison", () => {
    const r = resolveIn(
      { "backend/src/a.ts": `class S { readonly TABLE = '__claims'; m(){ return this.sb.from(this.TABLE).select('*'); } }` },
      "backend/src/a.ts",
    );
    assert.equal(r.table, null);
    assert.equal(r.refusal, "class-field-not-private-readonly");
  });

  test("private readonly mais RÉAFFECTÉ ailleurs dans la classe : refusé", () => {
    const r = resolveIn(
      { "backend/src/a.ts": `class S { private readonly TABLE = '__claims'; init(){ (this as any).TABLE = '__autre'; } m(){ return this.sb.from(this.TABLE).select('*'); } }` },
      "backend/src/a.ts",
    );
    assert.equal(r.table, null);
    assert.equal(r.refusal, "class-field-reassigned");
  });

  test("deux classes du même fichier, même nom de champ, valeurs différentes : refus", () => {
    const r = resolveIn(
      { "backend/src/a.ts": `class A { private readonly TABLE = '__un'; }\nclass B { private readonly TABLE = '__deux'; m(){ return this.sb.from(this.TABLE).select('*'); } }` },
      "backend/src/a.ts",
    );
    assert.equal(r.table, null);
    assert.equal(r.refusal, "ambiguous-class-field");
  });
});

describe("résolution — traversée d'import, bornée au corpus scanné", () => {
  const CONSTS = `export const R8_TABLES = { fingerprints: '__seo_r8_fingerprints', keywordPlan: '__seo_r8_keyword_plan' } as const;`;

  test("import relatif vers un fichier DU corpus : résolu", () => {
    const r = resolveIn(
      {
        "backend/src/config/c.ts": CONSTS,
        "backend/src/mod/s.ts": `import { R8_TABLES } from '../config/c';\nsb.from(R8_TABLES.fingerprints).select('*');`,
      },
      "backend/src/mod/s.ts",
    );
    assert.equal(r.table, "__seo_r8_fingerprints");
  });

  test("import relatif vers un fichier ABSENT du corpus : refus nommé", () => {
    const r = resolveIn(
      { "backend/src/mod/s.ts": `import { R8_TABLES } from '../config/absent';\nsb.from(R8_TABLES.fingerprints).select('*');` },
      "backend/src/mod/s.ts",
    );
    assert.equal(r.table, null);
    assert.equal(r.refusal, "import-outside-scanned-corpus");
  });

  test("PÉRIMÈTRE V1 — un spécificateur nu @repo/* n'est PAS franchi", () => {
    const r = resolveIn(
      { "backend/src/mod/s.ts": `import { TABLES } from '@repo/database-types';\nsb.from(TABLES.pieces).select('*');` },
      "backend/src/mod/s.ts",
    );
    assert.equal(r.table, null);
    assert.equal(
      r.refusal,
      "import-outside-scanned-corpus",
      "le jour où le saut workspace arrivera, ce test tombera — c'est le signal, pas un bug",
    );
  });

  test("la traversée est à UN saut : un ré-export n'est pas suivi", () => {
    const r = resolveIn(
      {
        "backend/src/config/c.ts": CONSTS,
        "backend/src/config/index.ts": `export { R8_TABLES } from './c';`,
        "backend/src/mod/s.ts": `import { R8_TABLES } from '../config/index';\nsb.from(R8_TABLES.fingerprints).select('*');`,
      },
      "backend/src/mod/s.ts",
    );
    assert.equal(r.table, null, "un baril de ré-export n'est pas traversé en v1");
    assert.equal(r.refusal, "binding-not-found");
  });

  test("résolution de spécificateur : seuls les chemins DU corpus sont rendus", () => {
    const corpus = new Set(["backend/src/config/c.ts", "backend/src/mod/s.ts"]);
    assert.equal(resolveRelativeSpecifier("backend/src/mod/s.ts", "../config/c", corpus), "backend/src/config/c.ts");
    assert.equal(resolveRelativeSpecifier("backend/src/mod/s.ts", "../config/nope", corpus), null);
    assert.equal(resolveRelativeSpecifier("backend/src/mod/s.ts", "@repo/database-types", corpus), null);
  });
});

describe("résolution — l'inventaire des refus est CLOS", () => {
  test("RESOLUTION_REFUSAL_REASONS est exporté par le générateur, pas ré-énuméré côté test", () => {
    assert.ok(Array.isArray(RESOLUTION_REFUSAL_REASONS) || RESOLUTION_REFUSAL_REASONS instanceof Set);
  });

  test("toute raison produite par les cas ci-dessus appartient à l'inventaire", () => {
    const set = new Set(RESOLUTION_REFUSAL_REASONS);
    const cas: Record<string, string> = {
      "backend/src/k.ts": `const T = { a: 'x' } as const;\nsb.from(T.b).select('*');`,
      "backend/src/l.ts": `const T = MAP[k];\nsb.from(T).select('*');`,
      "backend/src/m.ts": `function q(t: string){ return sb.from(t).select('*'); }`,
      "backend/src/n.ts": `class S { readonly T = 'x'; m(){ return this.sb.from(this.T).select('*'); } }`,
      "backend/src/o.ts": `import { X } from '@repo/database-types';\nsb.from(X.y).select('*');`,
    };
    for (const [f, code] of Object.entries(cas)) {
      const r = resolveIn({ [f]: code }, f);
      assert.equal(r.table, null, `${f} ne doit pas résoudre`);
      assert.ok(set.has(r.refusal), `raison hors inventaire : ${r.refusal} (${f})`);
    }
  });
});

describe("résolution — sentinelles sur le dépôt réel", () => {
  const art = () => JSON.parse(fs.readFileSync(ARTIFACT, "utf8"));

  test("les 2 tables R8 sans aucun call-site RESTENT candidates", () => {
    const a = art();
    const cand = new Set(a.candidate_orphan_tables.map((c: any) => c.name));
    for (const t of ["__seo_r8_engine_family_stats", "__seo_r8_keyword_plan"]) {
      assert.equal(a.tables[t].used_by_count, 0, `${t} ne doit gagner aucun usage`);
      assert.ok(
        cand.has(t),
        `${t} doit RESTER candidate : R8_TABLES la déclare mais AUCUN call-site ne l'accède. ` +
          `La blanchir au motif que R8 est un chantier actif produirait le faux « utilisée », ` +
          `dont on ne revient pas — une table qui sort d'une liste de revue à tort n'y est jamais réexaminée.`,
      );
    }
  });

  test("les tables R8 réellement accédées ont quitté la liste, avec leur preuve dans l'artefact", () => {
    const a = art();
    const cand = new Set(a.candidate_orphan_tables.map((c: any) => c.name));
    const resolus = new Set(
      a.dynamic_from_callsites.filter((d: any) => d.resolved_table).map((d: any) => d.resolved_table),
    );
    for (const t of [
      "__seo_r8_fingerprints", "__seo_r8_page_versions",
      "__seo_r8_qa_reviews", "__seo_r8_regeneration_queue", "__seo_r8_similarity_index",
    ]) {
      assert.ok(!cand.has(t), `${t} devrait être sortie de la liste`);
      assert.ok(resolus.has(t), `${t} doit être TRAÇABLE : au moins un call-site résolu la nomme`);
      assert.ok(a.tables[t].used_by_count >= 1, `${t} doit porter un usage`);
    }
  });

  test("traçabilité — toute table résolue pointe un fichier suivi et une ligne contenant `.from(`", () => {
    const a = art();
    const vus = new Map<string, any>();
    for (const d of a.dynamic_from_callsites) if (d.resolved_table && !vus.has(d.resolved_table)) vus.set(d.resolved_table, d);
    assert.ok(vus.size > 0, "au moins une résolution attendue");
    for (const [t, d] of vus) {
      const f = path.join(REPO_ROOT, d.file);
      assert.ok(fs.existsSync(f), `${t} : ${d.file} introuvable`);
      // `lineOf()` enregistre le début de la CallExpression, pas le token `.from`.
      // Sur une chaîne multi-ligne (`await this.supabase\n  .from(X)`), la ligne
      // pointe donc le récepteur. Propriété PRÉEXISTANTE, partagée avec
      // `dropped_call_sites` ; la corriger déplacerait des numéros de ligne hors
      // du périmètre de cette PR. On assure donc que l'appel est atteignable
      // depuis la ligne enregistrée, ce qui suffit à prouver la traçabilité et
      // rougit toujours si le numéro devient faux.
      const lignes = fs.readFileSync(f, "utf8").split("\n");
      const fenetre = lignes.slice(d.line - 1, d.line + 3).join("\n");
      assert.ok(
        fenetre.includes(".from("),
        `${t} : aucun '.from(' dans ${d.file}:${d.line}..${d.line + 3} — « ${(lignes[d.line - 1] ?? "").trim()} »`,
      );
    }
  });

  test("anti-sur-attribution — aucune collection itérée n'est créditée", () => {
    const a = art();
    // Sondage aveugle enveloppé dans un catch, liste de health-check, table de
    // zones : ce sont des ÉNUMÉRATIONS de noms, jamais des preuves d'usage.
    for (const t of [
      "piece_marques", "marques", "brands", "fabricants", "piece_brands", "equipmentiers",
      "___xtr_delivery_ape_france", "___xtr_delivery_ape_corse", "___META_TAGS_ARIANE",
    ]) {
      assert.equal(a.tables[t], undefined, `${t} ne doit pas entrer dans l'inventaire par une itération`);
    }
  });

  test("aucune clé de .tables ne porte de majuscule — garde de forme contre l'itération", () => {
    const mauvaises = Object.keys(art().tables).filter((k) => /[A-Z]/.test(k));
    assert.deepEqual(mauvaises, [], "un nom à majuscule trahit une valeur récoltée hors d'un vrai call-site");
  });

  test("tout refus publié appartient à l'inventaire clos", () => {
    const set = new Set(RESOLUTION_REFUSAL_REASONS);
    const a = art();
    for (const d of [...a.dynamic_from_callsites, ...a.dynamic_rpc_callsites]) {
      if (d.resolved_table) { assert.equal(d.refusal, null); continue; }
      assert.ok(set.has(d.refusal), `raison hors inventaire : ${d.refusal} (${d.file}:${d.line})`);
    }
  });

  test("PÉRIMÈTRE V1 — les sites passant par @repo/* sont tous refusés, jamais résolus", () => {
    const a = art();
    const horsCorpus = a.dynamic_from_callsites.filter((d: any) => d.refusal === "import-outside-scanned-corpus");
    assert.ok(horsCorpus.length > 0, "le corpus contient des imports de workspace : ils doivent apparaître comme refusés");
    for (const d of horsCorpus) assert.equal(d.resolved_table, null);
  });
});

describe("résolution — déterminisme, prouvé et non déduit", () => {
  test("le scan ne lit JAMAIS sous node_modules/ ni sous un dist/", () => {
    const vrai = fs.readFileSync;
    const lus: string[] = [];
    (fs as any).readFileSync = function (p: any, ...rest: any[]) {
      if (typeof p === "string") lus.push(p);
      return vrai.apply(fs, [p, ...rest] as any);
    };
    try { scanCallSites(ts); } finally { (fs as any).readFileSync = vrai; }
    const interdits = lus.filter((p) => /(^|\/)node_modules\//.test(p) || /(^|\/)dist\//.test(p));
    assert.deepEqual(
      interdits.slice(0, 5), [],
      "lire sous node_modules/ ou dist/ rendrait la sortie dépendante d'un build local — " +
        "c'est le défaut déjà payé par le builder L1 des fichiers",
    );
  });

  test("la sortie ne dépend pas de l'ordre d'entrée des fichiers", () => {
    const empreinte = (cs: any) =>
      JSON.stringify(
        cs.dynamicFrom
          .slice()
          .sort((a: any, b: any) => (a.file < b.file ? -1 : a.file > b.file ? 1 : a.line - b.line))
          .map((d: any) => `${d.file}:${d.line}:${d.form}:${d.resolved_table}:${d.refusal}`),
      );
    const a = scanCallSites(ts);
    const b = scanCallSites(ts);
    assert.equal(empreinte(a), empreinte(b), "deux scans doivent rendre la même sortie");
    assert.equal(
      [...a.tableUses.keys()].sort().join("|"),
      [...b.tableUses.keys()].sort().join("|"),
    );
  });
});

/* ────────────────────────────────────────────────────────────────────────────
 * PARTITIONS — une partition n'a pas de cycle de vie propre
 *
 * `CREATE TABLE x PARTITION OF y` ne crée pas un objet supprimable isolément :
 * c'est du stockage attaché à un parent. Aucun code ne l'adressera jamais par
 * son nom — il interroge le parent. Son `used_by = 0` est donc ATTENDU et ne
 * porte aucun signal.
 *
 * Les laisser dans `candidate_orphan_tables` ne rend pas la liste plus prudente,
 * seulement plus longue : on y lisait « 3 partitions de pieces_price_history »
 * là où le seul objet décidable est le parent. Et une liste longue se lit mal —
 * c'est ainsi qu'un vrai signal se perd.
 *
 * DÉTECTION STRUCTURELLE, jamais lexicale. Le motif de nom (`_pYYYYMMDD`,
 * `_YYYY_MM`) attrapait 24 des 27 partitions réelles : trois lui échappaient.
 * On lit donc la DDL, sur la vue à commentaires dépouillés.
 * ──────────────────────────────────────────────────────────────────────────── */

describe("partitions — détection structurelle, jamais par le nom", () => {
  const art = () => JSON.parse(fs.readFileSync(ARTIFACT, "utf8"));

  test("une partition porte son parent et sort de la liste de revue", () => {
    const a = art();
    const cand = new Set(a.candidate_orphan_tables.map((c: any) => c.name));
    const parts = Object.entries(a.tables).filter(([, t]: any) => t.partition_of);
    assert.ok(parts.length > 0, "le dépôt déclare des partitions — elles doivent être reconnues");
    for (const [name, t] of parts as any) {
      assert.ok(!cand.has(name), `${name} est une partition de ${t.partition_of} : pas un candidat`);
      assert.ok(a.tables[t.partition_of], `le parent ${t.partition_of} doit exister dans l'inventaire`);
    }
  });

  test("les partitions restent DANS l'inventaire — jamais omises", () => {
    const a = art();
    for (const n of ["__seo_gsc_daily_2026_04", "__seo_ga4_daily_2026_04"]) {
      assert.ok(a.tables[n], `${n} doit rester listée : une absence est plus grave qu'un faux positif`);
      assert.equal(typeof a.tables[n].partition_of, "string");
    }
  });

  test("SENTINELLE — les parents réellement inutilisés RESTENT candidats", () => {
    const a = art();
    const cand = new Set(a.candidate_orphan_tables.map((c: any) => c.name));
    // Zone STOP prix : ces deux parents ont used_by = 0 et une migration. Ce sont
    // les vrais signaux que le bruit des partitions masquait. Les perdre en
    // nettoyant la liste serait exactement l'inverse du but.
    for (const p of ["pieces_price_history", "pricing_decision_snapshot"]) {
      assert.equal(a.tables[p].used_by_count, 0);
      assert.equal(a.tables[p].partition_of, null, `${p} est un PARENT, pas une partition`);
      assert.ok(cand.has(p), `${p} doit RESTER candidat — c'est le signal, pas le bruit`);
    }
  });

  test("les parents utilisés ne deviennent pas candidats par effet de bord", () => {
    const a = art();
    const cand = new Set(a.candidate_orphan_tables.map((c: any) => c.name));
    for (const p of ["__seo_gsc_daily", "__seo_ga4_daily", "__seo_cwv_daily", "__seo_crux_field_history"]) {
      assert.ok(a.tables[p].used_by_count > 0, `${p} doit conserver son usage`);
      assert.ok(!cand.has(p));
    }
  });

  test("une table ordinaire garde partition_of null et reste candidate si inutilisée", () => {
    const a = art();
    const cand = a.candidate_orphan_tables.map((c: any) => c.name);
    assert.ok(cand.length > 0);
    for (const n of cand) assert.equal(a.tables[n].partition_of, null);
  });

  test("un PARTITION OF en COMMENTAIRE ne déclare rien", () => {
    // Le lexer partagé dépouille les commentaires : la doc de rollback ne doit
    // pas fabriquer une partition, comme elle ne fabriquait plus un DROP.
    const { maskComments } = require("../registry/lib/sql-lex.js");
    const sql = `-- CREATE TABLE faux_p2026_01 PARTITION OF faux;\nCREATE TABLE vrai_p2026_01 PARTITION OF vrai;`;
    const masked = maskComments(sql);
    assert.ok(!/faux_p2026_01/.test(masked.replace(/\n.*vrai.*/s, "")), "la ligne commentée doit être blanchie");
    assert.ok(/vrai_p2026_01/.test(masked));
  });
});

describe("récepteur local — une API homonyme ne prouve pas un client DB", () => {
  const ambiguous = [
    ["rpc local", "const local = { rpc: () => null }; local.rpc('not_a_function');"],
    ["from chaîné local", "const local = { from: () => ({ select: () => [] }) }; local.from('not_a_table').select('*');"],
    ["objet direct", "({ rpc: () => null }).rpc('not_a_function');"],
    ["cast et alias const", "const local = { rpc: () => null }; const alias = (local as any); alias!.rpc('not_a_function');"],
    ["capture lexicale de l'alias", "const local = {}; const alias = local; { const local = createClient(); alias.rpc('not_a_function'); }"],
    ["fermeture", "const local = {}; function run() { local.rpc('not_a_function'); }"],
    ["wrapper potentiellement DB", "const local = { rpc: client.rpc.bind(client) }; local.rpc('maybe_real');"],
    ["objet mutable réaffecté", "let local = {}; local = createClient(); local.rpc('maybe_real');"],
  ];
  for (const [label, code] of ambiguous) {
    test(label, () => {
      const result = classifySnippet(code)!;
      assert.equal(result.kind, "UNRESOLVED", "un objet local ne doit pas créditer un usage DB");
      assert.equal(result.reason, "local-object-receiver", "l'ambiguïté doit être nommée");
    });
  }

  const shadowed = [
    ["paramètre", "const client = {}; function run(client: SupabaseClient) { client.rpc('real'); }"],
    ["paramètre déstructuré", "const client = {}; function run({client}: Context) { client.rpc('real'); }"],
    ["variable de bloc", "const client = {}; { const client = createClient(); client.rpc('real'); }"],
    ["liaison catch", "const client = {}; try {} catch (client) { client.rpc('real'); }"],
    ["liaison de boucle", "const client = {}; for (const client of clients) { client.rpc('real'); }"],
    ["var remontée dans la fonction", "const client = {}; function run() { if (ready) { var client = createClient(); } client.rpc('real'); }"],
    ["nom de fonction expression", "const client = {}; const run = function client() { client.rpc('real'); };"],
  ];
  for (const [label, code] of shadowed) {
    test(`ne confond pas une liaison masquée — ${label}`, () => {
      assert.equal(classifySnippet(code)!.kind, "DB");
    });
  }

  test("un client construit localement reste accepté", () => {
    assert.equal(classifySnippet("const client = createClient(url, key); client.from('real').select('*');")!.kind, "DB");
  });

  test("les cycles d'alias ne bouclent pas", () => {
    assert.equal(classifySnippet("const a = b; const b = a; a.rpc('unknown');")!.kind, "DB");
  });

  test("projection : ambiguïtés motivées, sans usage ni orphelinat indu", () => {
    const { execFileSync } = require("node:child_process");
    const { tmpdir } = require("node:os");
    const root = fs.mkdtempSync(path.join(tmpdir(), "db-receiver-test-"));
    try {
      for (const dir of ["scripts/audit", "scripts/registry/lib", "backend/src", "backend/supabase/migrations"]) {
        fs.mkdirSync(path.join(root, dir), { recursive: true });
      }
      for (const file of ["scripts/audit/build-db-usage-map.js", "scripts/registry/lib/sql-lex.js"]) {
        fs.copyFileSync(path.join(REPO_ROOT, file), path.join(root, file));
      }
      fs.writeFileSync(path.join(root, "backend/src/fixture.ts"), `
        const local = { from: () => ({ select: () => [] }), rpc: () => null };
        local.from('local_table').select('*');
        local.rpc('local_rpc');
        local.rpc('table_only');
        local.from('function_only').select('*');
      `);
      fs.writeFileSync(path.join(root, "backend/supabase/migrations/001_fixture.sql"), `
        CREATE TABLE local_table (id int);
        CREATE TABLE table_only (id int);
        CREATE FUNCTION local_rpc() RETURNS void LANGUAGE sql AS $$ SELECT 1 $$;
        CREATE FUNCTION function_only() RETURNS void LANGUAGE sql AS $$ SELECT 1 $$;
      `);
      execFileSync("git", ["init", "--quiet", root]);
      execFileSync("git", ["-C", root, "add", "backend/src/fixture.ts"]);
      const outputPath = path.join(root, "audit/db-usage-map.json");
      const run = () => execFileSync(process.execPath, ["scripts/audit/build-db-usage-map.js", "--quiet"], {
        cwd: root,
        env: {
          ...process.env,
          NODE_PATH: [path.dirname(path.dirname(require.resolve("typescript/package.json"))), process.env.NODE_PATH]
            .filter(Boolean).join(path.delimiter),
        },
      });
      run();
      const output = JSON.parse(fs.readFileSync(outputPath, "utf8"));
      assert.equal(output.summary.unresolved_callsites, 4);
      assert.equal(output.summary.tables_with_callsites, 0);
      assert.equal(output.summary.rpc_with_callsites, 0);
      assert.deepEqual(output.unresolved_callsites.map((entry: { reason: string }) => entry.reason),
        Array(4).fill("local-object-receiver"));
      assert.deepEqual(output.candidate_orphan_tables.map((entry: { name: string }) => entry.name), ["table_only"]);
      assert.deepEqual(output.candidate_orphan_rpc.map((entry: { name: string }) => entry.name), ["function_only"]);
      const first = fs.readFileSync(outputPath, "utf8");
      run();
      assert.equal(fs.readFileSync(outputPath, "utf8"), first, "la projection doit rester déterministe");
    } finally {
      fs.rmSync(root, { recursive: true, force: true });
    }
  });
});

/* ────────────────────────────────────────────────────────────────────────────
 * WRAPPER `callRpc` — `this.callRpc('<fn>', …)` du service de base Supabase
 *
 * Le scan ne reconnaissait que `.from()` / `.rpc()`. Une RPC appelée seulement
 * via le wrapper gouverné `callRpc` (RpcGate) restait candidate orpheline :
 * `supplier_price_condition_put`, appelée par supplier-card.repository.ts.
 *
 * `callRpc` n'est pas un nom propre à Supabase : l'appel n'est crédité que si
 * la provenance du wrapper est PROUVÉE (définition, import, héritage direct).
 * Homonyme local, provenance non établie, `this` rebindé : UNRESOLVED nommé,
 * jamais crédité. Argument non littéral : dynamique publié, jamais crédité.
 * ──────────────────────────────────────────────────────────────────────────── */

const {
  RPC_WRAPPER,
  BACKEND_PATH_ALIASES,
  CALLRPC_UNRESOLVED_REASONS,
  proveRpcWrapper,
  classifyCallRpcSite,
} = require("./build-db-usage-map.js");

const WRAPPER_SRC = `export abstract class SupabaseBaseService {
  protected readonly supabase: SupabaseClient;
  protected async callRpc<T>(rpcName: string, params: Record<string, unknown>) {
    return this.supabase.rpc(rpcName, params);
  }
}`;

/** Classe le premier `.callRpc(…)` de `entry`, dans un corpus synthétique. */
function classifyCallRpcIn(corpus: Record<string, string>, entry: string) {
  const { byFile: symbols, corpus: corpusSet } = symbolsOf(corpus);
  const wrapperSrc = corpus[RPC_WRAPPER.file];
  const wrapperProven = wrapperSrc !== undefined
    && proveRpcWrapper(ts, ts.createSourceFile(RPC_WRAPPER.file, wrapperSrc, ts.ScriptTarget.Latest, true));
  const sf = ts.createSourceFile(entry, corpus[entry], ts.ScriptTarget.Latest, true);
  let out: { kind: string; reason: string } | null = null;
  const visit = (n: ts.Node) => {
    if (!out && ts.isCallExpression(n) && ts.isPropertyAccessExpression(n.expression)
        && ts.isIdentifier(n.expression.name) && n.expression.name.text === "callRpc") {
      out = classifyCallRpcSite(ts, n, entry, symbols.get(entry), corpusSet, wrapperProven);
      return;
    }
    ts.forEachChild(n, visit);
  };
  visit(sf);
  return out as unknown as { kind: string; reason: string };
}

const withWrapper = (files: Record<string, string>) => ({ [RPC_WRAPPER.file]: WRAPPER_SRC, ...files });
const REPO_FILE = "backend/src/modules/m/repo.ts";

describe("callRpc — preuve du wrapper, pas présomption", () => {
  test("ANTI-OVERCLAIM : la règle legacy ignorait `this.callRpc('x')`", () => {
    assert.equal(legacyWouldRecord("class A { m(){ this.callRpc('supplier_price_condition_put', {}); } }"), null,
      "sans cela le témoin positif ci-dessous ne prouverait aucune régression");
  });

  test("le wrapper RÉEL transmet son 1er paramètre à un `.rpc()` DB", () => {
    const src = fs.readFileSync(path.join(REPO_ROOT, RPC_WRAPPER.file), "utf8");
    assert.equal(proveRpcWrapper(ts, ts.createSourceFile(RPC_WRAPPER.file, src, ts.ScriptTarget.Latest, true)), true);
  });

  test("un wrapper qui ne transmet pas son paramètre au client canonique n'est PAS prouvé", () => {
    const wrap = (body: string, field = "protected readonly supabase: SupabaseClient; protected readonly autreClient: SupabaseClient;") =>
      `export abstract class SupabaseBaseService { ${field} protected async callRpc(rpcName: string, params: any) { ${body} } }`;
    const prove = (src: string) => proveRpcWrapper(ts, ts.createSourceFile(RPC_WRAPPER.file, src, ts.ScriptTarget.Latest, true));
    // Témoin positif du même gabarit : l'échec des cas suivants est attribuable à leur seule variation.
    assert.equal(prove(wrap("return this.supabase.rpc(rpcName, params);")), true);
    for (const body of [
      "return this.supabase.rpc('fixed_name', params);",
      "const local = { rpc: (n: string) => n }; return local.rpc(rpcName);",
      "return this.supabase.from(rpcName).select('*');",
      // Contrôle 02 : classé DB par classifyCallSite, mais client non canonique.
      "return this.autreClient.rpc(rpcName, params);",
      "return client.rpc(rpcName, params);",
    ]) {
      assert.equal(prove(wrap(body)), false, body);
    }
    assert.equal(classifySnippet("this.autreClient.rpc(rpcName, params);")!.kind, "DB",
      "ANTI-OVERCLAIM : la seule règle DB aurait prouvé ce wrapper");
    assert.equal(prove(wrap("return this.supabase.rpc(rpcName, params);", "")), false,
      "sans champ `supabase` déclaré par la classe, le client n'est pas établi");
  });

  test("BACKEND_PATH_ALIASES est le miroir exact de backend/tsconfig.json", () => {
    const cfg = ts.parseConfigFileTextToJson("tsconfig.json",
      fs.readFileSync(path.join(REPO_ROOT, "backend/tsconfig.json"), "utf8")).config;
    for (const [alias, target] of Object.entries(BACKEND_PATH_ALIASES as Record<string, string>)) {
      const mapped = cfg.compilerOptions.paths[`${alias}*`];
      assert.deepEqual(mapped, [`./${target.replace(/^backend\//, "")}*`], `alias ${alias} désaligné`);
    }
  });
});

describe("callRpc — appel RÉEL reconnu", () => {
  for (const [label, imp] of [
    ["import relatif", "import { SupabaseBaseService } from '../../database/services/supabase-base.service';"],
    ["alias @database/*", "import { SupabaseBaseService } from '@database/services/supabase-base.service';"],
    ["import renommé", "import { SupabaseBaseService as Base } from '@database/services/supabase-base.service';"],
  ] as const) {
    test(`DB — ${label}`, () => {
      const base = label === "import renommé" ? "Base" : "SupabaseBaseService";
      const r = classifyCallRpcIn(withWrapper({
        [REPO_FILE]: `${imp}\nexport class R extends ${base} { async put(){ return this.callRpc('supplier_price_condition_put', {}); } }`,
      }), REPO_FILE);
      assert.deepEqual([r.kind, r.reason], ["DB", "callrpc-supabase-base"]);
    });
  }

  test("DB — fonction fléchée et constructeur gardent le `this` de la classe", () => {
    const r = classifyCallRpcIn(withWrapper({
      [REPO_FILE]: `import { SupabaseBaseService } from '@database/services/supabase-base.service';
        export class R extends SupabaseBaseService { constructor(){ super(); const f = () => this.callRpc('x', {}); } }`,
    }), REPO_FILE);
    assert.equal(r.kind, "DB");
  });
});

describe("callRpc — témoins ambigus ou sans preuve : UNRESOLVED, jamais crédités", () => {
  const IMP = "import { SupabaseBaseService } from '@database/services/supabase-base.service';";
  for (const [label, src, reason, wrapper] of [
    ["homonyme local — méthode propre", `${IMP}\nclass R extends SupabaseBaseService { callRpc(n: string){ return n; } m(){ this.callRpc('x', {}); } }`, "callrpc-local-homonym", true],
    ["homonyme local — propriété fléchée", `class R { callRpc = (n: string) => n; m(){ this.callRpc('x', {}); } }`, "callrpc-local-homonym", true],
    ["homonyme local — override nommé 'callRpc'", `${IMP}\nclass R extends SupabaseBaseService { 'callRpc'(n: string){ return n; } m(){ this.callRpc('x', {}); } }`, "callrpc-local-homonym", true],
    ["homonyme local — override calculé ['callRpc']", `${IMP}\nclass R extends SupabaseBaseService { ['callRpc'](n: string){ return n; } m(){ this.callRpc('x', {}); } }`, "callrpc-local-homonym", true],
    ["homonyme local — nom calculé indécidable [KEY]", `${IMP}\nconst KEY = pick();\nclass R extends SupabaseBaseService { [KEY](n: string){ return n; } m(){ this.callRpc('x', {}); } }`, "callrpc-local-homonym", true],
    ["homonyme local — réaffectation ['callRpc'] dans le fichier", `${IMP}\nclass R extends SupabaseBaseService { m(){ this.callRpc('x', {}); } }\n(r as any)['callRpc'] = fake;`, "callrpc-local-homonym", true],
    ["homonyme local — réaffectation dans le fichier", `${IMP}\nclass R extends SupabaseBaseService { m(){ this.callRpc('x', {}); } }\n(r as any).callRpc = fake;`, "callrpc-local-homonym", true],
    ["provenance — classe locale homonyme", `class SupabaseBaseService {}\nclass R extends SupabaseBaseService { m(){ this.callRpc('x', {}); } }`, "callrpc-provenance-unproven", true],
    ["provenance — même nom importé d'ailleurs", `import { SupabaseBaseService } from './other';\nclass R extends SupabaseBaseService { m(){ this.callRpc('x', {}); } }`, "callrpc-provenance-unproven", true],
    ["provenance — héritage indirect non suivi", `${IMP}\nclass Mid extends SupabaseBaseService {}\nclass R extends Mid { m(){ this.callRpc('x', {}); } }`, "callrpc-provenance-unproven", true],
    ["provenance — aucune clause extends", `class R { m(){ this.callRpc('x', {}); } }`, "callrpc-provenance-unproven", true],
    ["récepteur autre que this", `${IMP}\nclass R extends SupabaseBaseService { m(repo: any){ repo.callRpc('x', {}); } }`, "callrpc-receiver-not-this", true],
    ["this rebindé — function", `${IMP}\nclass R extends SupabaseBaseService { m(){ return function(this: any){ this.callRpc('x', {}); }; } }`, "callrpc-this-rebound", true],
    ["this rebindé — méthode d'objet littéral", `${IMP}\nclass R extends SupabaseBaseService { m(){ return { run(){ this.callRpc('x', {}); } }; } }`, "callrpc-this-rebound", true],
    ["wrapper non prouvé", `${IMP}\nclass R extends SupabaseBaseService { m(){ this.callRpc('x', {}); } }`, "callrpc-wrapper-unproven", false],
  ] as const) {
    test(`${label} → ${reason}`, () => {
      const corpus = wrapper ? withWrapper({ [REPO_FILE]: src }) : { [REPO_FILE]: src };
      const r = classifyCallRpcIn(corpus, REPO_FILE);
      assert.deepEqual([r.kind, r.reason], ["UNRESOLVED", reason]);
      assert.ok((CALLRPC_UNRESOLVED_REASONS as readonly string[]).includes(r.reason), "raison hors inventaire clos");
    });
  }

  test("projection : appel réel crédité, homonyme et provenance non établie bloqués, dynamique non crédité", () => {
    const { execFileSync } = require("node:child_process");
    const { tmpdir } = require("node:os");
    const root = fs.mkdtempSync(path.join(tmpdir(), "db-callrpc-test-"));
    try {
      for (const dir of ["scripts/audit", "scripts/registry/lib", "backend/src/database/services", "backend/src/m", "backend/supabase/migrations"]) {
        fs.mkdirSync(path.join(root, dir), { recursive: true });
      }
      for (const file of ["scripts/audit/build-db-usage-map.js", "scripts/registry/lib/sql-lex.js"]) {
        fs.copyFileSync(path.join(REPO_ROOT, file), path.join(root, file));
      }
      const files: Record<string, string> = {
        [RPC_WRAPPER.file]: WRAPPER_SRC,
        "backend/src/m/a-proven.ts": `import { SupabaseBaseService } from '@database/services/supabase-base.service';
          export class A extends SupabaseBaseService {
            m(){ this.callRpc('real_fn', {}); const n = 'dyn_fn'; this.callRpc(n, {}); }
          }`,
        "backend/src/m/b-homonym.ts": `class B { callRpc(n: string){ return n; } m(){ this.callRpc('homonym_fn', {}); } }`,
        "backend/src/m/c-unproven.ts": `class SupabaseBaseService {}
          class C extends SupabaseBaseService { m(){ this.callRpc('unproven_fn', {}); } }`,
      };
      for (const [f, src] of Object.entries(files)) fs.writeFileSync(path.join(root, f), src);
      fs.writeFileSync(path.join(root, "backend/supabase/migrations/001_fixture.sql"), ["real_fn", "dyn_fn", "homonym_fn", "unproven_fn", "function_only"]
        .map((f) => `CREATE FUNCTION ${f}() RETURNS void LANGUAGE sql AS $$ SELECT 1 $$;`).join("\n"));
      execFileSync("git", ["init", "--quiet", root]);
      execFileSync("git", ["-C", root, "add", ...Object.keys(files)]);
      const outputPath = path.join(root, "audit/db-usage-map.json");
      const run = () => execFileSync(process.execPath, ["scripts/audit/build-db-usage-map.js", "--quiet"], {
        cwd: root,
        env: {
          ...process.env,
          NODE_PATH: [path.dirname(path.dirname(require.resolve("typescript/package.json"))), process.env.NODE_PATH]
            .filter(Boolean).join(path.delimiter),
        },
      });
      run();
      const output = JSON.parse(fs.readFileSync(outputPath, "utf8"));
      assert.deepEqual(output.rpc.real_fn.called_by, ["backend/src/m/a-proven.ts"], "l'appel réel doit être crédité");
      assert.equal(output.summary.rpc_with_callsites, 1, "seul l'appel prouvé crédite une RPC");
      for (const f of ["dyn_fn", "homonym_fn", "unproven_fn", "function_only"]) {
        assert.deepEqual(output.rpc[f].called_by, [], `${f} ne doit être crédité par aucun call-site`);
      }
      assert.deepEqual(output.unresolved_callsites.map((u: { file: string; reason: string; name: string }) => [u.file, u.reason, u.name]), [
        ["backend/src/m/b-homonym.ts", "callrpc-local-homonym", "homonym_fn"],
        ["backend/src/m/c-unproven.ts", "callrpc-provenance-unproven", "unproven_fn"],
      ]);
      assert.deepEqual(output.candidate_orphan_rpc.map((e: { name: string }) => e.name), ["dyn_fn", "function_only"],
        "non crédité ≠ déclaré orphelin : un nom non résolu ne peut pas l'être, un dynamique reste à revoir");
      assert.ok(output.dynamic_rpc_callsites.some((d: { file: string }) => d.file === "backend/src/m/a-proven.ts"),
        "l'argument dynamique doit rester publié");
      const first = fs.readFileSync(outputPath, "utf8");
      run();
      assert.equal(fs.readFileSync(outputPath, "utf8"), first, "la projection doit rester déterministe");
    } finally {
      fs.rmSync(root, { recursive: true, force: true });
    }
  });
});

describe("callRpc — sur le dépôt réel", () => {
  const cs = scanCallSites(ts);
  const SUPPLIER = "backend/src/modules/supplier-truth/supplier-card.repository.ts";

  test("supplier_price_condition_put est crédité à son appel gouverné réel", () => {
    assert.deepEqual([...(cs.rpcUses.get("supplier_price_condition_put") || [])], [SUPPLIER]);
    const src = fs.readFileSync(path.join(REPO_ROOT, SUPPLIER), "utf8");
    assert.match(src, /this\.callRpc<[\s\S]*?>\(\s*'supplier_price_condition_put'/, "le crédit doit pointer l'appel réel");
  });

  // Oracle indépendant, sans seuil de taille de corpus : chaque appel
  // `<x>.callRpc(<arg>)` relève d'UNE catégorie, au bon fichier:ligne —
  //   incertain explicite : publié dans unresolved_callsites (raison du
  //     répertoire fermé, nom = littéral ou null), jamais crédité à ce fichier
  //     par cet appel (un homonyme correct reste vert) ;
  //   confirmé littéral : crédité à son fichier ;
  //   confirmé dynamique : publié dans dynamic_rpc_callsites, non crédité.
  // Réciproque : toute incertitude `callRpc` publiée correspond à un appel.
  // Homonyme, jugé ici sans les fonctions du générateur : la classe englobante
  // déclare un membre `callRpc` (identifiant, chaîne, calculé littéral ou
  // indécidable), ou le fichier réaffecte `['callRpc'] =`, ou le récepteur
  // n'est pas `this` ⇒ l'appel doit être incertain, jamais confirmé.
  // Non-vacuité : la sentinelle fournisseur doit être vue ET confirmée.
  test("oracle indépendant : chaque `callRpc` du corpus est confirmé ou incertain explicite, au bon site", () => {
    const { execFileSync } = require("node:child_process");
    const files = execFileSync("git", ["ls-files", "backend/src"], { cwd: REPO_ROOT, encoding: "utf8" })
      .split("\n").filter((f: string) => /\.tsx?$/.test(f) && !/\.spec\.ts$|\.e2e-spec\.ts$/.test(f));
    const key = (f: string, l: number) => `${f}:${l}`;
    const dyn = new Set(cs.dynamicRpc.map((d: { file: string; line: number }) => key(d.file, d.line)));
    const unr = new Map<string, { reason: string; name: string | null }>();
    for (const u of cs.unresolved.filter((x: { method: string }) => x.method === RPC_WRAPPER.method)) {
      unr.set(key(u.file, u.line), u);
    }
    const seen = new Set<string>();
    const confirmedPairs = new Set<string>();
    const uncertainLiterals: Array<{ f: string; k: string; name: string }> = [];
    let sentinel: "absent" | "confirmed" | "uncertain" = "absent";
    const declaresCallRpc = (m: ts.ClassElement) => {
      const n = m.name;
      if (!n) return false;
      if (ts.isIdentifier(n) || ts.isStringLiteral(n) || ts.isNoSubstitutionTemplateLiteral(n)) return n.text === RPC_WRAPPER.method;
      if (ts.isComputedPropertyName(n)) {
        const e = n.expression;
        return !(ts.isStringLiteral(e) || ts.isNoSubstitutionTemplateLiteral(e)) || e.text === RPC_WRAPPER.method;
      }
      return false;
    };
    const mustBeUncertain = (n: ts.CallExpression, reassigns: boolean) => {
      const recv = (n.expression as ts.PropertyAccessExpression).expression;
      if (recv.kind !== ts.SyntaxKind.ThisKeyword || reassigns) return true;
      for (let p: ts.Node | undefined = n.parent; p; p = p.parent) {
        if (ts.isClassDeclaration(p) || ts.isClassExpression(p)) return p.members.some(declaresCallRpc);
      }
      return false;
    };
    for (const f of files) {
      const src = fs.readFileSync(path.join(REPO_ROOT, f), "utf8");
      if (!src.includes(RPC_WRAPPER.method)) continue;
      const sf = ts.createSourceFile(f, src, ts.ScriptTarget.Latest, true, f.endsWith(".tsx") ? ts.ScriptKind.TSX : ts.ScriptKind.TS);
      const reassigns = /\[\s*(['"`])callRpc\1\s*\]\s*=(?!=)/.test(src);
      const visit = (n: ts.Node) => {
        if (ts.isCallExpression(n) && ts.isPropertyAccessExpression(n.expression) && ts.isIdentifier(n.expression.name)
            && n.expression.name.text === RPC_WRAPPER.method && n.arguments[0]) {
          const a = n.arguments[0];
          const lit = ts.isStringLiteral(a) || ts.isNoSubstitutionTemplateLiteral(a) ? a.text : null;
          const k = key(f, sf.getLineAndCharacterOfPosition(n.getStart(sf)).line + 1);
          seen.add(k);
          const u = unr.get(k);
          assert.ok(u || !mustBeUncertain(n, reassigns), `${k} : homonyme ou récepteur non canonique confirmé`);
          if (u) {
            assert.ok(CALLRPC_UNRESOLVED_REASONS.includes(u.reason), `${k} : raison hors répertoire « ${u.reason} »`);
            assert.equal(u.name, lit, `${k} : nom publié ≠ argument`);
            assert.ok(!dyn.has(k), `${k} : incertain ET dynamique`);
            if (lit !== null) uncertainLiterals.push({ f, k, name: lit });
            if (f === SUPPLIER && lit === "supplier_price_condition_put") sentinel = "uncertain";
          } else if (lit !== null) {
            assert.ok(cs.rpcUses.get(lit)?.has(f), `${k} : ${lit} confirmé mais non crédité`);
            confirmedPairs.add(`${f}|${lit}`);
            if (f === SUPPLIER && lit === "supplier_price_condition_put") sentinel = "confirmed";
          } else {
            assert.ok(dyn.has(k), `${k} : dynamique non publié`);
          }
        }
        ts.forEachChild(n, visit);
      };
      visit(sf);
    }
    for (const { f, k, name } of uncertainLiterals) {
      assert.ok(confirmedPairs.has(`${f}|${name}`) || !cs.rpcUses.get(name)?.has(f),
        `${k} : ${name} incertain (homonyme ou provenance) mais crédité à ${f}`);
    }
    for (const k of unr.keys()) assert.ok(seen.has(k), `${k} : incertitude callRpc publiée sans appel correspondant`);
    assert.equal(sentinel, "confirmed", "sentinelle fournisseur : supplier_price_condition_put doit être vu et confirmé");
  });

  test("projection versionnée : supplier_price_condition_put n'est plus candidate orpheline", () => {
    const art = JSON.parse(fs.readFileSync(ARTIFACT, "utf8"));
    assert.ok(art.rpc.supplier_price_condition_put.called_by.includes(SUPPLIER));
    assert.ok(!art.candidate_orphan_rpc.some((e: { name: string }) => e.name === "supplier_price_condition_put"));
  });
});
