// Tests de scripts/governance/check-instruction-refs.js, sur des dépôts git jetables.
// Lancer : node --test scripts/governance/__tests__/check-instruction-refs.test.mjs
//
// INSTRUCTION_REFS_SCRIPT désigne une autre copie de la garde : c'est ainsi qu'on vérifie que
// chaque cas négatif devient rouge quand le contrôle correspondant est neutralisé.
import { test } from "node:test";
import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const SCRIPT =
  process.env.INSTRUCTION_REFS_SCRIPT ||
  path.join(here, "..", "check-instruction-refs.js");

const SKILL = "---\nname: demo\ndescription: Use when testing.\n---\n# Demo\n";

/** Un dépôt où tout ce qui est cité existe. */
const PROPRE = {
  "CLAUDE.md":
    "# Contrat\n\nLire `docs/guide.md`, puis `npm run lint` et `bash scripts/ok.sh --tout`.\n",
  "AGENTS.md": "# Agents\n\nLes règles sont dans `CLAUDE.md`.\n",
  ".claude/rules/regle.md":
    "Le job `verifier` de `.github/workflows/ci.yml` bloque la fusion.\n",
  ".claude/skills/demo/SKILL.md": SKILL,
  ".github/workflows/ci.yml":
    "name: CI\njobs:\n  verifier:\n    steps:\n      - name: Lint\n        run: npm run lint\n",
  "backend/package.json": '{"name":"@x/backend","scripts":{"dev":"true"}}',
  "docs/guide.md": "guide\n",
  "package.json": '{"name":"x","scripts":{"lint":"true"}}',
  "scripts/ok.sh": "true\n",
};

/** Crée le dépôt, y lance la garde, le supprime. liens : { "chemin": "cible" }. */
function garde(t, fichiers, { args = [], liens = {}, baseline = null } = {}) {
  const racine = fs.mkdtempSync(path.join(os.tmpdir(), "instruction-refs-"));
  t.after(() => fs.rmSync(racine, { recursive: true, force: true }));
  for (const [chemin, contenu] of Object.entries({ ...PROPRE, ...fichiers })) {
    if (contenu === null) continue;
    fs.mkdirSync(path.dirname(path.join(racine, chemin)), { recursive: true });
    fs.writeFileSync(path.join(racine, chemin), contenu);
  }
  for (const [chemin, cible] of Object.entries({
    ".agents/skills": "../.claude/skills",
    ...liens,
  })) {
    fs.mkdirSync(path.dirname(path.join(racine, chemin)), { recursive: true });
    fs.symlinkSync(cible, path.join(racine, chemin));
  }
  for (const a of [
    ["init", "-q"],
    ["add", "-A", "-f"],
  ]) {
    assert.equal(
      spawnSync("git", ["-C", racine, ...a], { encoding: "utf8" }).status,
      0,
    );
  }
  if (baseline) {
    fs.mkdirSync(path.join(racine, "audit/baselines"), { recursive: true });
    fs.writeFileSync(
      path.join(racine, "audit/baselines/instruction-refs-baseline.json"),
      JSON.stringify({ ecarts: baseline }),
    );
  }
  const lancer = (...plus) =>
    spawnSync(process.execPath, [SCRIPT, "--root", racine, ...plus], {
      encoding: "utf8",
    });
  const r = lancer("--json", ...args);
  let json = null;
  try {
    json = JSON.parse(r.stdout);
  } catch {
    // échec de fonctionnement : le test lit r.status et r.stderr
  }
  return { ...r, json, racine, lancer };
}

/** La garde échoue, avec exactement ces écarts nouveaux ("CONTROLE cible"). */
function rouge(r, attendus) {
  assert.equal(r.status, 1, "code " + r.status + "\n" + r.stdout + r.stderr);
  assert.deepEqual(
    r.json.nouveaux.map((e) => e.controle + " " + e.cible).sort(),
    [...attendus].sort(),
  );
}

function vert(r) {
  assert.equal(r.status, 0, r.stdout + r.stderr);
  assert.deepEqual(r.json.nouveaux, []);
}

// --- Témoin positif --------------------------------------------------------------------------

test("un dépôt propre passe, et tous les contrôles y ont mesuré quelque chose", (t) => {
  const r = garde(t, {});
  vert(r);
  for (const [quoi, n] of Object.entries(r.json.mesures))
    assert.ok(n > 0, quoi + " : rien de mesuré");
  assert.deepEqual(r.json.skills, [
    { skill: ".claude/skills/demo/SKILL.md", claude: [""], codex: [""] },
  ]);
});

// --- Cas négatifs : chacun doit faire échouer la garde ---------------------------------------

test("chemin absent", (t) => {
  rouge(garde(t, { "CLAUDE.md": "Lire `docs/absent.md`.\n" }), [
    "CHEMIN docs/absent.md",
  ]);
});

test("chemin absent dans une règle, un skill et un workspace", (t) => {
  const r = garde(t, {
    ".claude/rules/regle.md": "Voir `docs/a.md`.\n",
    ".claude/skills/demo/SKILL.md": SKILL + "Voir `references/b.md`.\n",
    "workspaces/w/CLAUDE.md": "Voir `docs/c.md`.\n",
  });
  rouge(r, ["CHEMIN docs/a.md", "CHEMIN references/b.md", "CHEMIN docs/c.md"]);
});

test("cas réel : resync-pr.sh, supprimé de main, encore cité par une consigne", (t) => {
  const r = garde(t, {
    ".claude/skills/demo/SKILL.md":
      SKILL + "Mettre la branche à jour avec `resync-pr.sh` avant la revue.\n",
  });
  rouge(r, ["CHEMIN resync-pr.sh"]);
  assert.equal(r.json.nouveaux[0].ligne, 6);
});

test("script npm absent du package.json concerné", (t) => {
  const r = garde(t, {
    "CLAUDE.md":
      "`npm run absent`, `npm run dev -w @x/backend`, `npm run lint --workspace=@x/backend`, `npm run x -w @x/rien`\n",
  });
  rouge(r, [
    "COMMANDE absent (package.json)",
    "COMMANDE lint (backend/package.json)",
    "COMMANDE x (@x/rien)",
  ]);
});

test("script lu dans le package.json du dossier où la commande s'exécute", (t) => {
  const bloc =
    "```bash\n(cd backend && npm run dev)\nnpm run lint\ncd backend\nnpm run lint\n```\n";
  rouge(garde(t, { "CLAUDE.md": bloc }), [
    "COMMANDE lint (backend/package.json)",
  ]);
});

test("pnpm : script absent, sous-commande interne non signalée", (t) => {
  rouge(garde(t, { "CLAUDE.md": "`pnpm install` puis `pnpm run rien`\n" }), [
    "COMMANDE rien (package.json)",
  ]);
});

test("fichier lancé absent, pour chaque interpréteur", (t) => {
  const bloc =
    "```bash\nnode scripts/a.js\nbash scripts/b.sh --x\nsh c.sh\nnpx --no-install tsx --test scripts/d.ts scripts/ok.sh\nFOO=1 python3 -u scripts/e.py\n```\n";
  rouge(garde(t, { "CLAUDE.md": bloc }), [
    "LANCE scripts/a.js",
    "LANCE scripts/b.sh",
    "LANCE c.sh",
    "LANCE scripts/d.ts",
    "LANCE scripts/e.py",
  ]);
});

test("workflow absent, par chemin ou par nom de fichier", (t) => {
  const r = garde(t, {
    "CLAUDE.md": "`.github/workflows/absent.yml`, `vieux.yml` et `ci.yml`\n",
  });
  rouge(r, ["WORKFLOW .github/workflows/absent.yml", "WORKFLOW vieux.yml"]);
});

test("étape attribuée à un workflow qui ne la contient pas", (t) => {
  const r = garde(t, {
    "CLAUDE.md":
      "L'étape `Signer` de `ci.yml`.\n\nVoir `ci.yml` (job `publier`).\n\nLe job `fantome` bloque.\n\nL'étape `Lint` du workflow `ci.yml`.\n",
  });
  rouge(r, [
    "ETAPE Signer @ .github/workflows/ci.yml",
    "ETAPE publier @ .github/workflows/ci.yml",
    "ETAPE fantome @ .github/workflows/",
  ]);
});

const REGLES =
  "# Contrat\n\nVérifier le checkout, la branche et le périmètre avant toute modification. Préserver les changements des autres sessions. Ne jamais fusionner, ne jamais armer la fusion automatique, demander un accord nominatif pour le paiement.\n";

test("AGENTS.md qui recopie CLAUDE.md, même en y renvoyant", (t) => {
  const r = garde(t, {
    "CLAUDE.md": REGLES,
    "AGENTS.md": REGLES.replace("# Contrat", "# Agents, d'après CLAUDE.md"),
  });
  rouge(r, ["COPIE recopie"]);
});

test("AGENTS.md sans renvoi à CLAUDE.md, à la racine et dans un workspace", (t) => {
  const r = garde(t, {
    "AGENTS.md": "# Agents\n\nFaire au mieux.\n",
    "workspaces/w/CLAUDE.md": "# W\n",
    "workspaces/w/AGENTS.md": "# W, agents\n",
  });
  rouge(r, ["COPIE renvoi", "COPIE renvoi"]);
});

test("skill invisible depuis la racine", (t) => {
  const r = garde(
    t,
    { "workspaces/w/.claude/skills/cache/SKILL.md": SKILL },
    { liens: { "workspaces/w/.agents/skills": "../.claude/skills" } },
  );
  rouge(r, ["SKILL racine"]);
  const vu = r.json.skills.find((s) => s.skill.startsWith("workspaces/"));
  assert.deepEqual([vu.claude, vu.codex], [["workspaces/w"], ["workspaces/w"]]);
});

test("skill rangé trop profond : découvert de nulle part", (t) => {
  const r = garde(t, { ".claude/skills/groupe/cache/SKILL.md": SKILL });
  rouge(r, ["SKILL racine"]);
  assert.match(
    r.json.nouveaux[0].message,
    /Claude Code : nulle part ; Codex : nulle part/,
  );
});

// --- Ce qui ne doit jamais être signalé ------------------------------------------------------

test("une phrase de prose sans accents graves n'est jamais signalée", (t) => {
  vert(
    garde(t, {
      "CLAUDE.md":
        "Lire docs/absent.md, lancer npm run absent, bash scripts/absent.sh et resync-pr.sh.\nLe job fantome de .github/workflows/absent.yml. [lien](docs/absent.md)\n",
    }),
  );
});

test("URL, chemins hors dépôt, motifs et autres dépôts ne sont pas signalés", (t) => {
  const cites = [
    "https://exemple.test/docs/absent.md",
    "/home/x/docs/absent.sh",
    "~/docs/absent.sh",
    "C:\\docs\\absent.ps1",
    "docs/*.md",
    "docs/<nom>.md",
    "docs/$X/a.md",
    "docs/{slug}.md",
    "/api/docs/absent",
    "origin/main",
    "application/json",
    "if/else",
    "@x/backend",
    "automecanik-wiki/_scripts/absent.py",
    "bash /tmp/absent.sh",
    "node -e 1",
    "npm run <script>",
    "cd /ailleurs && npm run absent",
  ];
  vert(garde(t, { "CLAUDE.md": cites.map((c) => "- `" + c + "`\n").join("") }));
});

test("chemins résolus : depuis le workspace, abrégés, dépliés, avec ligne ou ancre", (t) => {
  vert(
    garde(t, {
      "workspaces/w/CLAUDE.md": "`notes/a.md` `../../docs/guide.md`\n",
      "workspaces/w/notes/a.md": "a\n",
      "CLAUDE.md":
        "`w/notes/a.md` `docs/guide.md:12-14` `docs/guide.md#x` `{docs,docs}/guide.md` `docs/` `ok.sh` `/opt/automecanik/app/docs/guide.md`\n",
    }),
  );
  rouge(
    garde(t, {
      "CLAUDE.md":
        "`docs/{guide,autre}.md` `/opt/automecanik/app/docs/non.md`\n",
    }),
    ["CHEMIN docs/autre.md", "CHEMIN docs/non.md"],
  );
});

test("chemin ignoré par .gitignore : compté non mesurable, sans écart", (t) => {
  const r = garde(t, {
    ".gitignore": "docs/local/\n",
    "CLAUDE.md": "`docs/local/x.md`\n",
  });
  vert(r);
  assert.deepEqual(r.json.nonMesurables, ["CLAUDE.md : docs/local/x.md"]);
});

// --- Citation d'un autre dépôt ---------------------------------------------------------------

const ailleurs = (r) =>
  r.json.autresDepots.map((a) => [a.ligne, a.cible, a.depot, a.marque]);

test("autre dépôt nommé dans le chemin, sur la ligne ou dans le titre : listé à part, jamais mesuré", (t) => {
  const temoin = garde(t, {}).json.mesures;
  const r = garde(t, {
    ".claude/skills/demo/SKILL.md":
      SKILL +
      "Voir `automecanik-wiki/_scripts/a.py` et `ak125/governance-vault/ledger/b.md`.\n" +
      "\nAllowlist de `ak125/automecanik-raw` : `manifests/c.yaml`.\n" +
      "\n## Collecte (dépôt automecanik-raw)\n\nLire `_scripts/d.py`.\n" +
      "\n```bash\n# commentaire, pas un titre\npython3 _scripts/e.py\n```\n",
  });
  vert(r);
  assert.deepEqual(ailleurs(r), [
    [6, "automecanik-wiki/_scripts/a.py", "automecanik-wiki", "dans le chemin"],
    [
      6,
      "ak125/governance-vault/ledger/b.md",
      "governance-vault",
      "dans le chemin",
    ],
    [8, "manifests/c.yaml", "automecanik-raw", "sur la ligne"],
    [12, "_scripts/d.py", "automecanik-raw", "dans le titre"],
    [16, "_scripts/e.py", "automecanik-raw", "dans le titre"],
  ]);
  assert.deepEqual(r.json.mesures, temoin, "une citation exemptée est mesurée");
  assert.deepEqual(r.json.nonMesurables, []);
  assert.match(
    r.lancer().stdout,
    /Autre dépôt : non mesuré \(5\)[\s\S]*manifests\/c\.yaml : automecanik-raw, nommé sur la ligne[\s\S]*autre dépôt, non mesuré : 5/,
  );
});

test("même chemin sans marque : signalé, même si une autre ligne ou une autre section le marque", (t) => {
  rouge(garde(t, { "CLAUDE.md": "Allowlist RAW (`manifests/c.yaml`).\n" }), [
    "CHEMIN manifests/c.yaml",
  ]);
  const r = garde(t, {
    "CLAUDE.md":
      "## ak125/automecanik-raw\n\n`manifests/c.yaml`\n\n## Suite\n\nDans automecanik-raw,\nlire `manifests/c.yaml`.\n",
  });
  rouge(r, ["CHEMIN manifests/c.yaml"]);
  assert.equal(r.json.nouveaux[0].ligne, 8);
});

test("dépôt hors liste ou mention vague : signalé", (t) => {
  rouge(
    garde(t, {
      "CLAUDE.md":
        "Dans `ak125/automecanik-inconnu` : `manifests/a.yaml`.\n\nDans un autre dépôt, côté wiki : `manifests/b.yaml`.\n\nSkill governance-vault-ops : `manifests/c.yaml`.\n\n`automecanik-inconnu/manifests/d.yaml`\n\nDans tiers/automecanik-raw : `manifests/e.yaml`.\n",
    }),
    [
      "CHEMIN manifests/a.yaml",
      "CHEMIN manifests/b.yaml",
      "CHEMIN manifests/c.yaml",
      "CHEMIN automecanik-inconnu/manifests/d.yaml",
      "CHEMIN manifests/e.yaml",
    ],
  );
});

test("un chemin préfixé ne marque que lui-même, pas ses voisins de ligne", (t) => {
  rouge(
    garde(t, {
      "CLAUDE.md":
        "| `vieux/script.py` | copie vers `automecanik-wiki/exports/a.md` |\n",
    }),
    ["CHEMIN vieux/script.py"],
  );
});

test("la marque de ligne ne couvre pas ce qui peut être d'ici : dossier connu, nom seul, chemin relatif", (t) => {
  rouge(
    garde(t, {
      ".claude/skills/demo/references/ok.md": "ok\n",
      ".claude/skills/demo/SKILL.md":
        SKILL +
        "Vers ak125/automecanik-wiki : `docs/absent.md`, `resync-pr.sh`, `./local/a.md`, `references/b.md`, `.github/workflows/c.yml`, `d.yml`, `bash scripts/e.sh`.\n",
    }),
    [
      "CHEMIN docs/absent.md",
      "CHEMIN resync-pr.sh",
      "CHEMIN ./local/a.md",
      "CHEMIN references/b.md",
      "WORKFLOW .github/workflows/c.yml",
      "WORKFLOW d.yml",
      "LANCE scripts/e.sh",
    ],
  );
});

test("absence dite par la phrase : exemptée, mais seulement pour la chose dont elle parle", (t) => {
  vert(
    garde(t, {
      "CLAUDE.md":
        "`docs/a.md` et `docs/b.md` n'existent plus.\n\nIl n'existe pas de `docs/c.md`.\n\nAncien `vieux.yml`, retiré.\n",
    }),
  );
  rouge(
    garde(t, {
      "CLAUDE.md":
        "`docs/a.md` n'existe plus, lire `docs/b.md`.\n\n`docs/c.md` fait foi. Le reste n'existe plus.\n",
    }),
    ["CHEMIN docs/b.md", "CHEMIN docs/c.md"],
  );
});

// --- Ligne de base ---------------------------------------------------------------------------

const ABSENT = {
  controle: "CHEMIN",
  fichier: "CLAUDE.md",
  cible: "docs/absent.md",
};

test("un écart gelé est listé sans échec ; un écart nouveau échoue à côté de lui", (t) => {
  const gele = garde(
    t,
    { "CLAUDE.md": "\n\n`docs/absent.md`\n" },
    { baseline: [ABSENT] },
  );
  vert(gele);
  assert.equal(gele.json.anciens.length, 1);
  assert.match(
    gele.lancer().stdout,
    /gelés par la ligne de base \(1\)[\s\S]*docs\/absent\.md/,
  );
  rouge(
    garde(
      t,
      { "CLAUDE.md": "`docs/absent.md` `docs/neuf.md`\n" },
      { baseline: [ABSENT] },
    ),
    ["CHEMIN docs/neuf.md"],
  );
});

test("la ligne de base vaut pour un fichier donné, pas pour la même cible ailleurs", (t) => {
  rouge(
    garde(
      t,
      { "AGENTS.md": "`CLAUDE.md` `docs/absent.md`\n" },
      { baseline: [ABSENT] },
    ),
    ["CHEMIN docs/absent.md"],
  );
});

test("la ligne de base refuse deux entrées pour la même identité", (t) => {
  const r = garde(
    t,
    { "CLAUDE.md": "`docs/absent.md`" },
    {
      baseline: [ABSENT, { ...ABSENT, ligne: 42 }],
    },
  );
  assert.equal(r.status, 2);
  assert.match(r.stderr, /doublon.*docs\/absent\.md/i);
  const autre = { ...ABSENT, fichier: "AGENTS.md" };
  vert(garde(t, {}, { baseline: [ABSENT, autre] }));
});

test("une entrée sans écart correspondant est signalée à retirer, sans échec", (t) => {
  const r = garde(t, {}, { baseline: [ABSENT] });
  vert(r);
  assert.deepEqual(r.json.resorbes, [ABSENT]);
});

test("--write-baseline gèle l'existant, et la garde passe ensuite", (t) => {
  const r = garde(t, { "CLAUDE.md": "`docs/absent.md`\n" });
  rouge(r, ["CHEMIN docs/absent.md"]);
  const fichier = path.join(
    r.racine,
    "audit/baselines/instruction-refs-baseline.json",
  );
  assert.equal(r.lancer("--write-baseline").status, 0);
  const premier = fs.readFileSync(fichier);
  assert.equal(r.lancer("--write-baseline").status, 0);
  assert.deepEqual(fs.readFileSync(fichier), premier);
  assert.equal(r.lancer().status, 0);
});

test("contrôle impossible : code 2, jamais un succès", (t) => {
  assert.equal(garde(t, {}, { args: ["--inconnue"] }).status, 2);
  assert.equal(garde(t, {}, { baseline: "illisible" }).status, 2);
  const vide = fs.mkdtempSync(path.join(os.tmpdir(), "instruction-refs-"));
  t.after(() => fs.rmSync(vide, { recursive: true, force: true }));
  assert.equal(
    spawnSync(process.execPath, [SCRIPT, "--root", vide], { encoding: "utf8" })
      .status,
    2,
  );
});

// Nouveaux diagnostics consultatifs. Les gardes bloquantes gardent leur périmètre.
test("un alias interne est unique, un lien rompu est signalé", (t) => {
  const valide = garde(t, {});
  vert(valide);
  assert.deepEqual(valide.json.avis, []);
  const casse = garde(t, {}, { liens: { ".agents/skills": "../absent" } });
  vert(casse);
  assert.deepEqual(
    casse.json.avis.map((a) => a.controle),
    ["LIEN"],
  );
});

test("deux sources homonymes restent distinctes, même à contenu égal", (t) => {
  const r = garde(t, { "workspaces/x/.claude/skills/demo/SKILL.md": SKILL });
  assert.equal(r.json.avis.filter((a) => a.controle === "HOMONYME").length, 1);
  assert.equal(r.json.nouveaux.length, 1); // visibilité antérieure inchangée
});

test("règle de workspace et script de hook absents, sans nouvelle exemption", (t) => {
  const r = garde(t, {
    "workspaces/x/.claude/rules/x.md": "Lire `scripts/introuvable.sh`.",
    "workspaces/x/.claude/settings.json": JSON.stringify({
      hooks: {
        Stop: [
          {
            hooks: [
              {
                type: "command",
                command:
                  "bash /opt/automecanik/app/scripts/claude-hooks/absent.sh",
              },
            ],
          },
        ],
      },
    }),
  });
  vert(r);
  assert.deepEqual(r.json.avis.map((a) => a.controle).sort(), [
    "CHEMIN",
    "HOOK",
  ]);
});

// Les deux formes des réglages : racine du dépôt, et workspace (deux dossiers plus haut).
const reglagesPreToolUse = (...commandes) =>
  JSON.stringify({
    hooks: {
      PreToolUse: commandes.map((command) => ({
        hooks: [{ type: "command", command }],
      })),
    },
  });

test("commande à racine portable : script absent signalé, script suivi accepté", (t) => {
  const commande = (script, remontee = "") =>
    `r=/opt/automecanik/app; [ -d "$r" ] || r="\${CLAUDE_PROJECT_DIR:?}"${remontee}; bash "$r"/scripts/claude-hooks/${script}`;
  const r = garde(t, {
    "scripts/claude-hooks/present.sh": "exit 0\n",
    ".claude/settings.json": reglagesPreToolUse(
      commande("present.sh"),
      commande("absent-racine.sh"),
    ),
    "workspaces/x/.claude/settings.json": reglagesPreToolUse(
      commande("present.sh", "/../.."),
      commande("absent-workspace.sh", "/../.."),
    ),
  });
  vert(r);
  const hooks = r.json.avis.filter((a) => a.controle === "HOOK");
  assert.deepEqual(hooks.map((a) => [a.fichier, a.cible]).sort(), [
    [".claude/settings.json", "scripts/claude-hooks/absent-racine.sh"],
    [
      "workspaces/x/.claude/settings.json",
      "scripts/claude-hooks/absent-workspace.sh",
    ],
  ]);
});

test("préfixe autre que les deux formes des réglages : commande non reconnue, aucun avis HOOK", (t) => {
  const r = garde(t, {
    ".claude/settings.json": reglagesPreToolUse(
      'r=/opt/automecanik/app; :; bash "$r"/scripts/claude-hooks/absent.sh',
    ),
  });
  vert(r);
  assert.deepEqual(
    r.json.avis.filter((a) => a.controle === "HOOK"),
    [],
  );
});

test("même commande trois fois, une proposition stable, périmètres séparés", (t) => {
  const h = { type: "command", command: "echo fixture" };
  const groupe = { matcher: "Write", hooks: [h] };
  const r = garde(t, {
    ".claude/settings.json": JSON.stringify({
      hooks: {
        PostToolUse: [groupe, groupe, groupe, { ...groupe, matcher: "Edit" }],
        Stop: [groupe],
      },
    }),
    "workspaces/x/.claude/settings.json": JSON.stringify({
      hooks: { PostToolUse: [groupe] },
    }),
  });
  vert(r);
  assert.equal(r.json.avis.length, 1);
  assert.equal(r.json.avis[0].occurrences, 3);
  assert.match(r.json.avis[0].message, /Improvement Check/);
  assert.equal(r.lancer("--json").stdout, r.stdout);
});

function preCommit(t) {
  // Isoler le branchement réel sans exécuter lint-staged ni les autres outils du monorepo.
  const hook = fs.readFileSync(
    path.resolve(here, "../../../.husky/pre-commit"),
    "utf8",
  );
  const bloc = hook.match(
    /^bash scripts\/governance\/check-skills\.sh --staged \|\| \{\n[^}]+\}/gm,
  );
  assert.equal(bloc?.length, 1);
  const r = garde(t, {
    "scripts/governance/check-skills.sh": fs.readFileSync(
      path.resolve(here, "../check-skills.sh"),
    ),
    "scripts/governance/check-instruction-refs.js": fs.readFileSync(SCRIPT),
  });
  const git = (...args) => {
    const run = spawnSync("git", ["-C", r.racine, ...args], {
      encoding: "utf8",
      env: {
        ...process.env,
        GIT_CONFIG_NOSYSTEM: "1",
        GIT_CONFIG_GLOBAL: "/dev/null",
      },
    });
    assert.equal(run.status, 0, run.stderr);
    return run.stdout + run.stderr;
  };
  const commit = () =>
    git(
      "-c",
      "user.name=Fixture",
      "-c",
      "user.email=fixture@example.invalid",
      "commit",
      "-qm",
      "test: consignes",
    );
  commit();
  fs.writeFileSync(
    path.join(r.racine, ".git/hooks/pre-commit"),
    "#!/bin/sh\n" + bloc[0] + "\n",
    { mode: 0o755 },
  );
  const changer = (fichier, contenu) => {
    fs.writeFileSync(path.join(r.racine, fichier), contenu);
    git("add", "--", fichier);
    return commit();
  };
  const verifier = (fichier, casse, motif, valide = PROPRE[fichier]) => {
    const erreur = changer(fichier, casse);
    assert.equal(erreur.match(/check-skills —/g)?.length, 1, erreur);
    assert.match(erreur, motif);
    assert.match(erreur, /Avis consignes \(code 1\)/);
    const ok = changer(fichier, valide);
    assert.match(ok, /1\/1 contrôles ok/);
    assert.doesNotMatch(ok, /ÉCHEC|frontmatter|test de hook/);
  };
  return { ...r, git, commit, changer, verifier };
}

test("pré-commit : règle cassée, correction, puis aucun contrôle hors sujet", (t) => {
  const { changer, verifier } = preCommit(t);
  verifier(
    ".claude/rules/regle.md",
    "Lire `scripts/manquant.sh`.",
    /manquant\.sh/,
  );
  assert.doesNotMatch(
    changer("docs/guide.md", "Guide"),
    /check-skills|Avis consignes/,
  );
});

test("pré-commit : scripts npm cités à la racine et dans un paquet", (t) => {
  const { changer, verifier } = preCommit(t);
  verifier("package.json", '{"name":"x"}', /lint.*package\.json/);
  changer(".claude/rules/regle.md", "Lancer `npm run dev -w @x/backend`.");
  verifier(
    "backend/package.json",
    '{"name":"@x/backend"}',
    /dev.*backend\/package\.json/,
  );
});

test("pré-commit : job renommé dans un workflow autre que ci.yml", (t) => {
  const { changer, verifier } = preCommit(t);
  const fichier = ".github/workflows/verification.yaml";
  const workflow = PROPRE[".github/workflows/ci.yml"];
  changer(fichier, workflow);
  changer(
    ".claude/rules/regle.md",
    "Le job `verifier` de `verification.yaml`.",
  );
  verifier(
    fichier,
    workflow.replace("verifier", "renomme"),
    /verifier.*verification\.yaml/,
    workflow,
  );
});

test("pré-commit : une modification isolée du gel des écarts déclenche la garde", (t) => {
  const { racine, changer } = preCommit(t);
  const fichier = "audit/baselines/instruction-refs-baseline.json";
  fs.mkdirSync(path.join(racine, path.dirname(fichier)), { recursive: true });
  const erreur = changer(fichier, "{");
  assert.match(erreur, /Avis consignes \(code 1\)/);
  assert.match(changer(fichier, '{"ecarts":[]}'), /1\/1 contrôles ok/);
});

test("pré-commit : règle accentuée et commande retirée sans modifier la consigne", (t) => {
  const { changer, git, commit } = preCommit(t);
  const fichier = ".claude/rules/références.md";
  assert.match(changer(fichier, "Lire `scripts/absent.sh`."), /absent\.sh/);
  assert.match(changer(fichier, "Lire `scripts/ok.sh`."), /1\/1 contrôles ok/);
  git("mv", "scripts/ok.sh", "scripts/autre.sh");
  const renomme = commit();
  assert.match(renomme, /scripts\/ok\.sh/);
  assert.equal(renomme.match(/check-skills —/g)?.length, 1);
});

test("override cassé et configuration illisible restent consultatifs", (t) => {
  const r = garde(t, {
    "AGENTS.override.md": "Lire `scripts/manquant.sh`.",
    ".claude/settings.json": "{",
  });
  vert(r);
  assert.deepEqual(r.json.avis.map((a) => a.controle).sort(), [
    "CHEMIN",
    "CONFIG",
  ]);
});

test("nom déclaré : alias de dossier et variante réellement distincte", (t) => {
  const r = garde(t, {
    "workspaces/x/.claude/skills/autre/SKILL.md": SKILL,
    "workspaces/y/.claude/skills/demo/SKILL.md": SKILL.replace(
      "name: demo",
      "name: variante",
    ),
  });
  const avis = r.json.avis.filter((a) => a.controle === "HOMONYME");
  assert.equal(avis.length, 1);
  assert.match(avis[0].fichier, /workspaces\/x/);
  assert.doesNotMatch(avis[0].fichier, /workspaces\/y/);
});

test("un workspace avec contrat et skills locaux signale une seule fois son lien absent", (t) => {
  const r = garde(t, {
    "workspaces/x/AGENTS.md": "# X\n",
    "workspaces/x/.claude/skills/a/SKILL.md": SKILL.replace("demo", "a"),
    "workspaces/x/.claude/skills/b/SKILL.md": SKILL.replace("demo", "b"),
  });
  rouge(r, ["SKILL racine", "SKILL racine"]);
  assert.deepEqual(
    r.json.avis.filter((a) => a.controle === "LIEN").map((a) => a.cible),
    ["workspaces/x/.agents/skills"],
  );
});

test("un dossier Codex partiel signale le seul skill local inaccessible malgré le gel racine", (t) => {
  const a = "workspaces/x/.claude/skills/a/SKILL.md";
  const b = "workspaces/x/.claude/skills/b/SKILL.md";
  const r = garde(
    t,
    {
      "workspaces/x/AGENTS.override.md": "# X\n",
      [a]: SKILL.replace("demo", "a"),
      [b]: SKILL.replace("demo", "b"),
    },
    {
      liens: { "workspaces/x/.agents/skills/a": "../../.claude/skills/a" },
      baseline: [a, b].map((fichier) => ({
        controle: "SKILL",
        fichier,
        cible: "racine",
      })),
    },
  );
  assert.equal(r.status, 0);
  assert.deepEqual(
    r.json.avis.map(({ controle, fichier, cible }) => [
      controle,
      fichier,
      cible,
    ]),
    [["LIEN", b, "workspaces/x/.agents/skills/b/SKILL.md"]],
  );
});

test("un alias de dossier cassé produit un seul avis pour tous les skills du workspace", (t) => {
  const r = garde(
    t,
    {
      "workspaces/x/AGENTS.md": "# X\n",
      "workspaces/x/.claude/skills/a/SKILL.md": SKILL.replace("demo", "a"),
      "workspaces/x/.claude/skills/b/SKILL.md": SKILL.replace("demo", "b"),
    },
    { liens: { "workspaces/x/.agents/skills": "../absent" } },
  );
  rouge(r, ["SKILL racine", "SKILL racine"]);
  assert.deepEqual(
    r.json.avis.map((a) => a.fichier),
    ["workspaces/x/.agents/skills"],
  );
});

const carte = ".claude/knowledge/workspaces.md";
const locaux = {
  [carte]: "| `workspaces/w/` | Équipe locale |\n",
  "workspaces/w/AGENTS.md": "Lire CLAUDE.md.\n",
  "workspaces/w/CLAUDE.md": "Règles de l’équipe.\n",
  "workspaces/w/.claude/skills/local/SKILL.md": SKILL.replace("demo", "local"),
};
const aliasLocal = "workspaces/w/.agents/skills";
const liensLocaux = { [aliasLocal]: "../.claude/skills" };

test("skill du workspace déclaré visible des deux outils, sans copie racine", (t) => {
  const r = garde(t, locaux, { liens: liensLocaux });
  vert(r);
  assert.deepEqual(r.json.avis, []);
  assert.deepEqual(r.json.skills[1].codex, ["workspaces/w"]);
  assert.deepEqual(r.json.skills[1].claude, ["workspaces/w"]);
});

test("la carte et les deux contrats sont nécessaires au démarrage local", (t) => {
  for (const f of ["workspaces/w/AGENTS.md", "workspaces/w/CLAUDE.md"]) {
    rouge(garde(t, { ...locaux, [f]: null }, { liens: liensLocaux }), [
      "SKILL workspaces/w",
    ]);
  }
  rouge(
    garde(
      t,
      { ...locaux, [carte]: "| `workspaces/ww/` | voisin |" },
      {
        liens: liensLocaux,
      },
    ),
    ["SKILL racine"],
  );
  vert(
    garde(
      t,
      {
        ...locaux,
        "workspaces/w/AGENTS.md": null,
        "workspaces/w/AGENTS.override.md": "Lire CLAUDE.md.\n",
      },
      { liens: liensLocaux },
    ),
  );
});

test("un lien absent, cassé ou vers la racine ne remplace pas la source locale", (t) => {
  for (const liens of [
    {},
    { [aliasLocal]: "../absent" },
    { [aliasLocal]: "../../../.claude/skills" },
    { ".claude/skills/local": "../../workspaces/w/.claude/skills/local" },
  ]) {
    const r = garde(t, locaux, { liens });
    rouge(r, ["SKILL workspaces/w"]);
    assert.equal(r.lancer("--skills").status, 1);
  }
});

test("un lien présent sur disque mais absent de Git ne vaut pas pour la CI", (t) => {
  const r = garde(t, locaux, { liens: liensLocaux });
  vert(r);
  assert.equal(
    spawnSync("git", ["-C", r.racine, "rm", "--cached", aliasLocal]).status,
    0,
  );
  assert.equal(r.lancer().status, 1);
});

test("pré-commit : un changement de la carte seule déclenche la garde une fois", (t) => {
  const { racine, changer } = preCommit(t);
  fs.mkdirSync(path.join(racine, path.dirname(carte)), { recursive: true });
  const sortie = changer(carte, locaux[carte]);
  assert.equal(sortie.match(/check-skills —/g)?.length, 1);
  assert.match(sortie, /1\/1 contrôles ok/);
});

test("check-skills conserve le diagnostic central et le code sans recopier le journal", (t) => {
  const script = "scripts/governance/check-skills.sh";
  const { racine } = garde(t, {
    ".claude/skills/demo/SKILL.md": null,
    [script]: fs.readFileSync(path.resolve(here, "../check-skills.sh")),
    "scripts/governance/check-instruction-refs.js": [
      'console.log("début de la vérification");',
      "for (let i = 0; i < 800; i++) {",
      '  if (i === 400) console.log("x".repeat(500) + " ERROR src/demo.ts:42 " + "x".repeat(500));',
      '  else if (i % 10 === 1) console.log("[avis CHEMIN] docs/" + i + ".md introuvable");',
      '  else console.log(i % 3 ? "WARN " + i : "ok " + i);',
      "}",
      'console.warn("[avis CHEMIN] docs/guide.md");',
      'console.log("fin unique");',
      "process.exitCode = 17;",
    ].join("\n"),
  });
  for (const conserver of ["0", "1"]) {
    const run = spawnSync("bash", [script, "--staged"], {
      cwd: racine,
      encoding: "utf8",
      env: {
        ...process.env,
        TMPDIR: racine,
        CHECK_SKILLS_KEEP_FAILURES: conserver,
      },
    });
    assert.equal(run.status, 1, run.stderr);
    assert.match(run.stdout, /ÉCHEC rc=17[^\n]*\n    \| début/);
    assert.doesNotMatch(run.stdout, /\\n/);
    assert.match(run.stdout, /ERROR src\/demo\.ts:42/);
    assert.match(run.stdout, /\[avis CHEMIN\] docs\/guide\.md/);
    assert.match(run.stdout, /lignes omises/);
    assert.equal(run.stdout.match(/fin unique/g)?.length, 1);
    assert.ok(run.stdout.length < 5000);
    const dossiers = fs
      .readdirSync(racine)
      .filter((n) => n.startsWith("check-skills."));
    assert.equal(dossiers.length, Number(conserver));
    if (dossiers.length) {
      const dossier = path.join(racine, dossiers[0]);
      assert.ok(run.stdout.includes(dossier));
      assert.equal(fs.statSync(dossier).mode & 0o077, 0);
      assert.match(
        fs.readFileSync(path.join(dossier, "refs.txt"), "utf8"),
        /ok 300\n/,
      );
    }
  }
});

test("check-skills garde le détail du premier hook si le suivant réussit", (t) => {
  const script = "scripts/governance/check-skills.sh";
  const { racine } = garde(t, {
    [script]: fs.readFileSync(path.resolve(here, "../check-skills.sh")),
    "scripts/claude-hooks/a.test.sh": "echo 'ERROR premier hook'; exit 8",
    "scripts/claude-hooks/b.test.sh": "echo '  ok second hook'",
    // Isoler les hooks des cinq contrôles Node du dépôt.
    node: "#!/bin/sh\necho ok\n",
  });
  fs.chmodSync(path.join(racine, "node"), 0o700);
  fs.mkdirSync(path.join(racine, "node_modules"), { recursive: true });
  const run = spawnSync("bash", [script, "a.test.sh", "b.test.sh"], {
    cwd: racine,
    encoding: "utf8",
    env: {
      ...process.env,
      PATH: [racine, process.env.PATH].join(path.delimiter),
      TMPDIR: racine,
      CHECK_SKILLS_KEEP_FAILURES: "1",
    },
  });
  assert.equal(run.status, 1, run.stderr);
  assert.match(run.stdout, /6\/7 contrôles ok/);
  assert.match(run.stdout, /rc=8\] test de hook a/);
  assert.match(run.stdout, /rc=0\] test de hook b/);
  const dir = fs.readdirSync(racine).find((n) => n.startsWith("check-skills."));
  assert.ok(dir);
  const dossier = path.join(racine, dir);
  const details = fs
    .readdirSync(dossier)
    .filter((n) => n.startsWith("hook"))
    .map((n) => fs.readFileSync(path.join(dossier, n), "utf8"));
  assert.deepEqual(details.sort(), ["  ok second hook\n", "ERROR premier hook\n"]);
});
