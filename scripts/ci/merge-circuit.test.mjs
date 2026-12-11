import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { chmodSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { createRequire } from "node:module";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { test } from "node:test";
import { fileURLToPath } from "node:url";
import { classifyCircuit, parseCodeowners } from "./merge-circuit.mjs";

const entries = [
  { glob: "docs/**", domain: "D12", owner: "x", sourceConfidence: "high", risk: "low" },
  { glob: "backend/src/modules/seo/**", domain: "D3", owner: "x", sourceConfidence: "high", risk: "medium" },
  { glob: "backend/src/modules/payments/**", domain: "D7", owner: "x", sourceConfidence: "high", risk: "critical" },
  { glob: "backend/src/modules/pricing/**", domain: "D7", owner: "x", sourceConfidence: "high", risk: "high" },
  { glob: "backend/supabase/migrations/*seo_event_log*", domain: "D3", owner: "x", sourceConfidence: "high", risk: "low" },
  { glob: "tmp/**", domain: "UNKNOWN", owner: "__unassigned__", sourceConfidence: "low", risk: "low" },
];
const codeowners = parseCodeowners(`
# commentaire
/backend/supabase/migrations/   @owner
/scripts/ci/prod-*              @owner
/.github/CODEOWNERS             @owner
`);

test("CODEOWNERS : dossier, préfixe et fichier ancrés deviennent des globs", () => {
  assert.deepEqual(
    codeowners.map((c) => c.glob),
    ["backend/supabase/migrations/**", "scripts/ci/prod-*", ".github/CODEOWNERS"],
  );
});

test("tout en risque faible → circuit faible", () => {
  assert.equal(classifyCircuit(["docs/a.md", "docs/b.md"], entries, codeowners).circuit, "faible");
});

test("un chemin moyen relève toute la PR au circuit moyen", () => {
  assert.equal(classifyCircuit(["docs/a.md", "backend/src/modules/seo/x.ts"], entries, codeowners).circuit, "moyen");
});

test("risque élevé ou critique → circuit élevé", () => {
  assert.equal(classifyCircuit(["backend/src/modules/pricing/p.ts"], entries, codeowners).circuit, "eleve");
  assert.equal(classifyCircuit(["backend/src/modules/payments/p.ts"], entries, codeowners).circuit, "eleve");
});

test("une zone CODEOWNERS l'emporte sur un risque faible de la classification", () => {
  const v = classifyCircuit(["backend/supabase/migrations/20261116_seo_event_log_x.sql"], entries, codeowners);
  assert.equal(v.circuit, "eleve");
  assert.equal(v.reasons[0].code, "CODEOWNERS_ZONE");
  assert.equal(classifyCircuit(["scripts/ci/prod-rollback.sh"], entries, codeowners).circuit, "eleve");
});

test("tout doute vaut le circuit élevé : non classé, domaine inconnu, aucune modification", () => {
  assert.equal(classifyCircuit(["nowhere/x.ts"], entries, codeowners).reasons[0].code, "UNCLASSIFIED");
  assert.equal(classifyCircuit(["tmp/x.ts"], entries, codeowners).circuit, "eleve");
  assert.equal(classifyCircuit([], entries, codeowners).circuit, "eleve");
});

// ─── Workflow merge-circuits.yml : ses étapes shell sont exécutées telles quelles, avec un `gh`
// factice. Les conditions `if:` sont comparées au texte exact, puis rejouées ici (mandat BH).
const yaml = createRequire(import.meta.url)("js-yaml");
const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const workflow = yaml.load(readFileSync(join(ROOT, ".github/workflows/merge-circuits.yml"), "utf8"));
const circuitJob = workflow.jobs.circuit;
const armJob = workflow.jobs.arm;
const stepOf = (job, id) => job.steps.find((s) => s.id === id);

const HEAD = "a".repeat(40);
const OWNER = circuitJob.env.OWNER_LOGIN;
const review = (state, sha = HEAD, login = OWNER) => ({ state, commit_id: sha, user: { login } });

// État d'armement dans $GH_ARMED (true/false), revues dans $GH_REVIEWS, pannes par GH_DISABLE/GH_VIEW=ko.
const GH_FACTICE = `#!/usr/bin/env bash
echo "$*" >> "$GH_LOG"
case "$1 $2" in
  "pr merge")
    case " $* " in
      *" --disable-auto "*) [ "$GH_DISABLE" = "ko" ] && exit 1; echo false > "$GH_ARMED" ;;
      *" --auto "*" --match-head-commit "*) echo true > "$GH_ARMED" ;;
      *) exit 64 ;;
    esac ;;
  "pr view") [ "$GH_VIEW" = "ko" ] && exit 1; cat "$GH_ARMED" ;;
  "api --paginate") cat "$GH_REVIEWS" ;;
  "api repos/o/r/commits/"*"/pulls") cat "$GH_COMMIT_PULLS" ;;
  "api repos/o/r/pulls/7") cat "$GH_PULL" ;;
  *) echo "gh factice : appel inattendu : $*" >&2; exit 64 ;;
esac
`;

function runStep(step, env, dir) {
  const out = join(dir, `out-${step.id}`);
  writeFileSync(out, "");
  // Même interpréteur que le runner : bash -e -o pipefail.
  const r = spawnSync("bash", ["--noprofile", "--norc", "-eo", "pipefail", "-c", step.run], {
    env: { ...env, GITHUB_OUTPUT: out },
    encoding: "utf8",
  });
  const outputs = Object.fromEntries(
    readFileSync(out, "utf8").split("\n").filter(Boolean).map((l) => [l.slice(0, l.indexOf("=")), l.slice(l.indexOf("=") + 1)]),
  );
  return { rc: r.status, outputs, log: `${r.stdout}${r.stderr}` };
}

// Rejoue le job « 🚦 Circuit de fusion », puis le job « 🔐 Armement » si sa condition est vraie.
function runCircuit(options = {}) {
  const c = {
    classify: "success", circuit: "faible", verdict: "", draft: "false", event: "pull_request_target",
    app: "true", reviews: [], armed: false, disable: "ok", view: "ok", appDisable: "ok", ...options,
  };
  const dir = mkdtempSync(join(tmpdir(), "merge-circuit-"));
  try {
    const f = (name) => join(dir, name);
    writeFileSync(f("gh"), GH_FACTICE);
    chmodSync(f("gh"), 0o755);
    writeFileSync(f("armed"), `${c.armed}\n`);
    writeFileSync(f("reviews.json"), JSON.stringify(c.reviews));
    writeFileSync(f("gh.log"), "");
    const env = {
      PATH: `${dir}:${process.env.PATH}`, GH_TOKEN: "x", GH_REPO: "o/r", PR: "7", HEAD_SHA: HEAD,
      IS_DRAFT: c.draft, OWNER_LOGIN: OWNER, CIRCUIT: c.circuit, CLAUDE_VERDICT: c.verdict,
      HAS_ACTIONS_APP: c.app, CLASSIFY_RESULT: c.classify, EVENT_NAME: c.event,
      GH_ARMED: f("armed"), GH_REVIEWS: f("reviews.json"), GH_LOG: f("gh.log"), GH_DISABLE: c.disable, GH_VIEW: c.view,
    };
    const approval = runStep(stepOf(circuitJob, "approval"), env, dir);
    const ok = approval.outputs.ok ?? "";
    const arm = runStep(stepOf(circuitJob, "arm"), { ...env, OK: ok }, dir); // if: !cancelled()
    const stepsOk = approval.rc === 0 && arm.rc === 0;
    const verdict = stepsOk ? runStep(stepOf(circuitJob, "verdict"), { ...env, OK: ok }, dir) : null;
    const result = stepsOk && verdict.rc === 0 ? "success" : "failure";
    const armer = arm.outputs.armer === "true";
    const desarmer = arm.outputs.desarmer === "true";
    assert.ok(!(armer && desarmer), "armer et desarmer ne sont jamais vrais ensemble");

    let app = "skipped";
    if (c.event === "pull_request_target" && ((result === "success" && armer) || desarmer)) {
      const appEnv = {
        ...env, ARMER: String(result === "success" && armer), DESARMER: String(desarmer),
        GH_DISABLE: c.appDisable, GH_VIEW: "ok",
      };
      const ran = [];
      if (appEnv.ARMER === "true" && appEnv.DESARMER !== "true") ran.push(runStep(stepOf(armJob, "armer"), appEnv, dir));
      if (appEnv.DESARMER === "true") ran.push(runStep(stepOf(armJob, "desarmer"), appEnv, dir));
      app = ran.every((r) => r.rc === 0) ? "success" : "failure";
    }
    return {
      result, armer, desarmer, app,
      armed: readFileSync(f("armed"), "utf8").trim() === "true",
      log: `${approval.log}${arm.log}`,
    };
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

test("workflow : le job du circuit garde son nom, n'est jamais sauté et lit le résultat du calcul", () => {
  assert.equal(circuitJob.name, "🚦 Circuit de fusion");
  assert.deepEqual(circuitJob.needs, ["classify", "claude-review"]);
  assert.equal(circuitJob.if, "${{ !cancelled() }}");
  assert.equal(circuitJob.env.CLASSIFY_RESULT, "${{ needs.classify.result }}");
  assert.equal(circuitJob.env.EVENT_NAME, "${{ github.event_name }}");
  assert.deepEqual(circuitJob.outputs, {
    armer: "${{ steps.arm.outputs.armer }}",
    desarmer: "${{ steps.arm.outputs.desarmer }}",
  });
  assert.equal(stepOf(circuitJob, "arm").if, "${{ !cancelled() }}");
  assert.equal(stepOf(circuitJob, "verdict").if, undefined);
  assert.deepEqual(circuitJob.steps.slice(-3).map((s) => s.id), ["approval", "arm", "verdict"]);
});

test("workflow : l'App n'agit que sur pull_request_target, dans l'environnement app-actions", () => {
  assert.equal(armJob.environment, "app-actions");
  assert.deepEqual(armJob.permissions, {});
  assert.equal(armJob.needs, "circuit");
  assert.equal(
    armJob.if,
    "${{ !cancelled() && github.event_name == 'pull_request_target' && ((needs.circuit.result == 'success' && needs.circuit.outputs.armer == 'true') || needs.circuit.outputs.desarmer == 'true') }}",
  );
  assert.equal(armJob.env.ARMER, "${{ needs.circuit.result == 'success' && needs.circuit.outputs.armer == 'true' }}");
  assert.equal(armJob.env.DESARMER, "${{ needs.circuit.outputs.desarmer == 'true' }}");
  assert.equal(stepOf(armJob, "armer").if, "env.ARMER == 'true' && env.DESARMER != 'true'");
  assert.equal(stepOf(armJob, "desarmer").if, "env.DESARMER == 'true'");
});

test("circuit non calculé : le job échoue et désarme, quel que soit le résultat du calcul", () => {
  for (const classify of ["failure", "cancelled", "skipped", ""]) {
    for (const event of ["pull_request_target", "pull_request_review"]) {
      const r = runCircuit({ classify, circuit: "", event, armed: true });
      assert.deepEqual(
        { result: r.result, armer: r.armer, desarmer: r.desarmer, app: r.app, armed: r.armed },
        { result: "failure", armer: false, desarmer: false, app: "skipped", armed: false },
        `${classify || "absent"} / ${event}`,
      );
      assert.match(r.log, /Circuit non calculé/);
    }
  }
  // Un circuit resté d'un calcul en échec n'est pas repris.
  assert.equal(runCircuit({ classify: "failure", circuit: "faible" }).result, "failure");
  // Calcul réussi, circuit vide ou inconnu : même issue.
  for (const circuit of ["", "autre"]) {
    const r = runCircuit({ circuit, armed: true });
    assert.deepEqual([r.result, r.armer, r.armed], ["failure", false, false], `circuit « ${circuit} »`);
  }
});

test("désarmement vérifié : s'il n'est pas constaté, l'App désarme ou le job le dit", () => {
  // pull_request_target : la main passe à l'App, qui désarme et relit.
  for (const panne of [{ disable: "ko" }, { view: "ko" }]) {
    const r = runCircuit({ classify: "failure", circuit: "", armed: true, ...panne });
    assert.deepEqual([r.result, r.desarmer, r.app], ["failure", true, "success"], JSON.stringify(panne));
  }
  assert.equal(runCircuit({ classify: "failure", circuit: "", armed: true, disable: "ko" }).armed, false);
  // L'App échoue aussi : son job échoue, rien n'est dit désarmé.
  const ko = runCircuit({ circuit: "moyen", verdict: "HOLD", armed: true, disable: "ko", appDisable: "ko" });
  assert.deepEqual([ko.result, ko.app, ko.armed], ["failure", "failure", true]);
  // pull_request_review : l'App n'agit pas ; le job échoue en nommant le geste.
  const rev = runCircuit({ circuit: "moyen", verdict: "HOLD", event: "pull_request_review", armed: true, disable: "ko" });
  assert.deepEqual([rev.result, rev.desarmer, rev.app, rev.armed], ["failure", true, "skipped", true]);
  assert.match(rev.log, /désarmer à la main/);
});

test("circuit faible : admis, armé par l'App sur pull_request_target seulement", () => {
  const r = runCircuit({ circuit: "faible" });
  assert.deepEqual([r.result, r.armer, r.app, r.armed], ["success", true, "success", true]);
  const rev = runCircuit({ circuit: "faible", event: "pull_request_review" });
  assert.deepEqual([rev.result, rev.app, rev.armed], ["success", "skipped", false]);
  const draft = runCircuit({ circuit: "faible", draft: "true", armed: true });
  assert.deepEqual([draft.result, draft.armer, draft.armed], ["success", false, false]);
  const sansApp = runCircuit({ circuit: "faible", app: "false" });
  assert.deepEqual([sansApp.result, sansApp.armer, sansApp.app, sansApp.armed], ["success", false, "skipped", false]);
});

test("circuit moyen : seul le verdict GO de ce run admet", () => {
  const go = runCircuit({ circuit: "moyen", verdict: "GO" });
  assert.deepEqual([go.result, go.armer, go.armed], ["success", true, true]);
  for (const verdict of ["HOLD", "", "go"]) {
    const r = runCircuit({ circuit: "moyen", verdict, armed: true });
    assert.deepEqual([r.result, r.armer, r.armed], ["failure", false, false], `verdict « ${verdict} »`);
  }
});

test("circuit élevé : la dernière revue de l'owner sur la tête exacte décide", () => {
  const AUTRE = "b".repeat(40);
  const refus = [
    [],
    [review("APPROVED", AUTRE)],
    [review("APPROVED", HEAD, "quelqu-un-d-autre")],
    [review("COMMENTED")],
    [review("APPROVED"), review("CHANGES_REQUESTED")],
    [review("APPROVED"), review("DISMISSED")],
  ];
  for (const reviews of refus) {
    const r = runCircuit({ circuit: "eleve", reviews, armed: true });
    assert.deepEqual([r.result, r.armer, r.armed], ["failure", false, false], JSON.stringify(reviews));
  }
  for (const reviews of [[review("APPROVED")], [review("CHANGES_REQUESTED"), review("APPROVED"), review("COMMENTED")]]) {
    assert.equal(runCircuit({ circuit: "eleve", reviews }).result, "success", JSON.stringify(reviews));
  }
});

test("circuit élevé approuvé sur la tête : l'App arme, sur pull_request_target seulement", () => {
  const reviews = [review("APPROVED")];
  const cible = runCircuit({ circuit: "eleve", reviews });
  assert.deepEqual([cible.result, cible.armer, cible.app, cible.armed], ["success", true, "success", true]);
  // La revue arrive par pull_request_review : le check passe, rien n'est armé par cet événement.
  const revue = runCircuit({ circuit: "eleve", reviews, event: "pull_request_review" });
  assert.deepEqual([revue.result, revue.armer, revue.app, revue.armed], ["success", true, "skipped", false]);
  assert.match(revue.log, /ne peut pas armer/);
  // Brouillon ou App absente : check vert, rien d'armé.
  const draft = runCircuit({ circuit: "eleve", reviews, draft: "true", armed: true });
  assert.deepEqual([draft.result, draft.armer, draft.armed], ["success", false, false]);
  const sansApp = runCircuit({ circuit: "eleve", reviews, app: "false" });
  assert.deepEqual([sansApp.result, sansApp.armer, sansApp.armed], ["success", false, false]);
});

test("circuit élevé : une tête nouvelle invalide l'approbation et désarme", () => {
  // La PR était armée sur la tête approuvée ; la tête de l'événement est une autre.
  const reviews = [review("APPROVED", "b".repeat(40))];
  for (const event of ["pull_request_target", "pull_request_review"]) {
    const r = runCircuit({ circuit: "eleve", reviews, event, armed: true });
    assert.deepEqual([r.result, r.armer, r.armed], ["failure", false, false], event);
  }
  // Désarmement non constaté avec le jeton du workflow : l'App désarme.
  const r = runCircuit({ circuit: "eleve", reviews, armed: true, disable: "ko" });
  assert.deepEqual([r.result, r.desarmer, r.app, r.armed], ["failure", true, "success", false]);
});

// ─── Relais merge-circuits-relais.yml (circuit élevé, après la revue de l'owner) ───
const relais = yaml.load(readFileSync(join(ROOT, ".github/workflows/merge-circuits-relais.yml"), "utf8"));
const pull = (over = {}) => ({
  number: 7, state: "open", draft: false, auto_merge: null,
  head: { sha: HEAD, repo: { full_name: "o/r" } },
  base: { ref: "main", repo: { full_name: "o/r" } },
  ...over,
});

// Rejoue les étapes `pr` et `decide` du job de décision, puis le job d'action si sa condition est vraie.
function runRelais(options = {}) {
  const c = { sha: HEAD, pulls: [pull()], pr: pull(), circuit: "eleve", reviews: [], app: "true", appDisable: "ok", ...options };
  // Ce dossier sert aussi de RUNNER_TEMP : les fichiers donnés au gh factice (fixture-*) ne portent
  // pas le nom de ceux qu'écrivent les étapes.
  const dir = mkdtempSync(join(tmpdir(), "merge-circuit-relais-"));
  try {
    const f = (name) => join(dir, name);
    writeFileSync(f("gh"), GH_FACTICE);
    chmodSync(f("gh"), 0o755);
    writeFileSync(f("armed"), `${c.pr.auto_merge !== null}\n`);
    writeFileSync(f("fixture-reviews.json"), JSON.stringify(c.reviews));
    writeFileSync(f("fixture-pulls.json"), JSON.stringify(c.pulls));
    writeFileSync(f("fixture-pull.json"), JSON.stringify(c.pr));
    writeFileSync(f("gh.log"), "");
    const env = {
      PATH: `${dir}:${process.env.PATH}`, RUNNER_TEMP: dir, GH_TOKEN: "x", GH_REPO: "o/r", RUN_HEAD_SHA: c.sha,
      OWNER_LOGIN: relais.jobs.decide.env.OWNER_LOGIN, HAS_ACTIONS_APP: c.app,
      GH_ARMED: f("armed"), GH_REVIEWS: f("fixture-reviews.json"), GH_COMMIT_PULLS: f("fixture-pulls.json"), GH_PULL: f("fixture-pull.json"),
      GH_LOG: f("gh.log"), GH_DISABLE: c.appDisable, GH_VIEW: "ok",
    };
    const found = runStep(stepOf(relais.jobs.decide, "pr"), env, dir);
    assert.equal(found.rc, 0, found.log);
    let action = "";
    if (found.outputs.number) {
      const decide = runStep(stepOf(relais.jobs.decide, "decide"), { ...env, PR: found.outputs.number, CIRCUIT: c.circuit }, dir);
      assert.equal(decide.rc, 0, decide.log);
      action = decide.outputs.action;
    }
    let app = "skipped";
    if (action === "armer" || action === "desarmer") {
      const r = runStep(stepOf(relais.jobs.act, action), { ...env, PR: found.outputs.number, HEAD_SHA: found.outputs.head, ACTION: action }, dir);
      app = r.rc === 0 ? "success" : "failure";
    }
    return { number: found.outputs.number ?? "", action, app, armed: readFileSync(f("armed"), "utf8").trim() === "true" };
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

test("relais : part à la fin d'un run de revue, sur main, et garde la clé dans le seul job d'action", () => {
  assert.equal(workflow.name, "🚦 Circuit de fusion");
  assert.deepEqual(relais.on, { workflow_run: { workflows: [workflow.name], types: ["completed"] } });
  assert.notEqual(relais.name, workflow.name);
  const { decide, act } = relais.jobs;
  assert.equal(decide.if, "${{ github.event.workflow_run.event == 'pull_request_review' }}");
  assert.deepEqual(decide.permissions, { contents: "read", "pull-requests": "read" });
  assert.equal(decide.environment, undefined);
  assert.equal(decide.env.RUN_HEAD_SHA, "${{ github.event.workflow_run.head_sha }}");
  // Le code exécuté est celui de main : checkout par défaut, sans référence ni dépôt choisis.
  const checkouts = decide.steps.filter((s) => (s.uses ?? "").startsWith("actions/checkout@"));
  assert.deepEqual(checkouts.map((s) => s.with), [{ "persist-credentials": false }]);
  assert.equal(act.environment, "app-actions");
  assert.deepEqual(act.permissions, {});
  assert.equal(act.if, "${{ needs.decide.outputs.action == 'armer' || needs.decide.outputs.action == 'desarmer' }}");
  assert.equal(stepOf(act, "armer").if, "env.ACTION == 'armer'");
  assert.equal(stepOf(act, "desarmer").if, "env.ACTION == 'desarmer'");
  // Aucun job du relais ne porte le nom du contrôle.
  for (const job of Object.values(relais.jobs)) assert.notEqual(job.name, circuitJob.name);
  // Rien d'autre que le SHA de tête n'est repris du run déclencheur.
  const refs = readFileSync(join(ROOT, ".github/workflows/merge-circuits-relais.yml"), "utf8")
    .split("\n").filter((l) => !l.trim().startsWith("#")).join("\n").match(/github\.event\.workflow_run\.[a-z_.]+/g);
  assert.deepEqual([...new Set(refs)].sort(), ["github.event.workflow_run.event", "github.event.workflow_run.head_sha"]);
});

test("relais : la règle d'approbation est la même que dans le workflow du circuit", () => {
  const regle = [
    "add | map(select(.commit_id == $sha and .user.login == $who",
    'and (.state == "APPROVED" or .state == "CHANGES_REQUESTED" or .state == "DISMISSED")))',
    '| last | (.state // "") == "APPROVED"',
  ];
  for (const ligne of regle) {
    assert.ok(stepOf(circuitJob, "approval").run.includes(ligne), `circuit : ${ligne}`);
    assert.ok(stepOf(relais.jobs.decide, "decide").run.includes(ligne), `relais : ${ligne}`);
  }
  assert.equal(relais.jobs.decide.env.OWNER_LOGIN, OWNER);
});

test("relais : n'arme qu'une PR du dépôt, en circuit élevé, approuvée par l'owner sur la tête exacte", () => {
  const ok = runRelais({ reviews: [review("APPROVED")] });
  assert.deepEqual(ok, { number: "7", action: "armer", app: "success", armed: true });
  const AUTRE = "b".repeat(40);
  const rien = [
    { reviews: [] },
    { reviews: [review("APPROVED", AUTRE)] },
    { reviews: [review("APPROVED", HEAD, "quelqu-un-d-autre")] },
    { reviews: [review("APPROVED"), review("CHANGES_REQUESTED")] },
    { reviews: [review("APPROVED"), review("DISMISSED")] },
    { reviews: [review("APPROVED")], circuit: "faible" },
    { reviews: [review("APPROVED")], circuit: "moyen" },
    { reviews: [review("APPROVED")], circuit: "" },
    { reviews: [review("APPROVED")], pr: pull({ draft: true }) },
    { reviews: [review("APPROVED")], app: "false" },
    // Entre la recherche et la décision : fermée, tête déplacée, autre base, branche hors du dépôt.
    { reviews: [review("APPROVED")], pr: pull({ state: "closed" }) },
    { reviews: [review("APPROVED")], pr: pull({ head: { sha: AUTRE, repo: { full_name: "o/r" } } }) },
    { reviews: [review("APPROVED")], pr: pull({ base: { ref: "dev", repo: { full_name: "o/r" } } }) },
    { reviews: [review("APPROVED")], pr: pull({ head: { sha: HEAD, repo: { full_name: "ailleurs/r" } } }) },
    { reviews: [review("APPROVED")], pr: pull({ head: { sha: HEAD, repo: null } }) },
  ];
  for (const cas of rien) {
    const r = runRelais(cas);
    assert.deepEqual([r.action, r.app, r.armed], ["rien", "skipped", false], JSON.stringify(cas));
  }
});

test("relais : sans PR unique du dépôt sur ce SHA, aucune décision n'est prise", () => {
  const reviews = [review("APPROVED")];
  const sans = [
    { pulls: [] },
    { pulls: [pull(), pull({ number: 8 })] },
    { pulls: [pull({ state: "closed" })] },
    { pulls: [pull({ base: { ref: "dev", repo: { full_name: "o/r" } } })] },
    { pulls: [pull({ head: { sha: HEAD, repo: { full_name: "ailleurs/r" } } })] },
    { pulls: [pull({ head: { sha: "b".repeat(40), repo: { full_name: "o/r" } } })] },
    { sha: "main" },
    { sha: `${HEAD}\nx` },
    { sha: "" },
  ];
  for (const cas of sans) {
    const r = runRelais({ reviews, ...cas });
    assert.deepEqual(r, { number: "", action: "", app: "skipped", armed: false }, JSON.stringify(cas));
  }
});

test("relais : approbation retirée sur une PR armée → l'App désarme et relit", () => {
  const armee = pull({ auto_merge: { merge_method: "squash" } });
  const r = runRelais({ pr: armee, reviews: [review("APPROVED"), review("DISMISSED")] });
  assert.deepEqual([r.action, r.app, r.armed], ["desarmer", "success", false]);
  const brouillon = runRelais({ pr: pull({ draft: true, auto_merge: {} }), reviews: [review("APPROVED")] });
  assert.deepEqual([brouillon.action, brouillon.armed], ["desarmer", false]);
  const ko = runRelais({ pr: armee, reviews: [], appDisable: "ko" });
  assert.deepEqual([ko.action, ko.app, ko.armed], ["desarmer", "failure", true]);
  // Déjà armée et toujours approuvée : rien.
  const deja = runRelais({ pr: armee, reviews: [review("APPROVED")] });
  assert.deepEqual([deja.action, deja.app, deja.armed], ["rien", "skipped", true]);
});

// ─── Banc d'admission (mandat merge-governance 2026-12-07). Fixtures inertes : aucune donnée réelle,
// aucun jeton, aucun appel réseau ; le seul `gh` exécuté est un factice qui refuse toute écriture.
// Fournisseurs « sim-* » = données SIMULÉES, injectées par `ctx.policy` (banc seul ; la ligne de
// commande n'expose aucun moyen de changer la politique). La politique réelle n'a qu'un fournisseur
// disponible (Claude) et aucun producteur d'attestation de développement.
const A_REPO = "o/r";
const A_PR = 7;
const A_HEAD = "1".repeat(40);
const A_BASE = "2".repeat(40);
const A_NEW_HEAD = "3".repeat(40);
const A_NEW_BASE = "4".repeat(40);
const aEntries = [
  { glob: "docs/**", domain: "D12", owner: "x", sourceConfidence: "high", risk: "low" },
  { glob: "frontend/app/components/**", domain: "D2", owner: "x", sourceConfidence: "high", risk: "medium" },
  { glob: "backend/src/modules/seo/**", domain: "D3", owner: "x", sourceConfidence: "high", risk: "medium" },
  { glob: "backend/src/auth/**", domain: "D9", owner: "x", sourceConfidence: "high", risk: "high" },
  { glob: "backend/src/modules/pricing/**", domain: "D7", owner: "x", sourceConfidence: "high", risk: "high" },
];
const aCtx = (policy) => ({ ownershipEntries: aEntries, codeownerGlobs: [], ...(policy ? { policy } : {}) });
const FILES = { faible: ["docs/a.md"], moyen: ["frontend/app/components/b.tsx"], eleve: ["backend/src/auth/c.ts"] };

const { ADMISSION_POLICY, evaluateAdmission, policyDigest } = await import("./merge-circuit.mjs");
const CLAUDE = ADMISSION_POLICY.reviewProviders.find((p) => p.id === "claude-review");
const SIM_B = { id: "sim-reviewer-b", family: "sim-family-b", principal: "sim:reviewer-b",
  check: { name: "🧪 Revue simulée B", path: ".github/workflows/sim-review-b.yml", events: ["pull_request_target"] } };
const SIM_ATTEST = { check: { name: "🧪 Attestation de développement simulée", path: ".github/workflows/sim-dev-attestation.yml", events: ["pull_request_target"] } };
const HUMAN_DEV = { principal: "sim:dev-humain", family: "humain" };
const SIM = (() => {
  const p = structuredClone(ADMISSION_POLICY);
  p.version = "sim-2026-12-07";
  p.reviewProviders = [structuredClone(CLAUDE), SIM_B, structuredClone(ADMISSION_POLICY.reviewProviders.find((x) => x.available === false))];
  p.developmentAttestation = SIM_ATTEST;
  return p;
})();

// Variante simulée à un seul fournisseur (Claude), avec attestation : panne de ce fournisseur = aucune revue.
const SIM1 = (() => {
  const p = structuredClone(SIM);
  p.reviewProviders = p.reviewProviders.filter((x) => x.id !== SIM_B.id);
  return p;
})();

let aId = 1000;
/** Une exécution de contrôle : producteur (chemin, événement), tête du run, PR liées. */
function aCheck(name, path, event, conclusion = "success", o = {}) {
  return {
    id: o.id ?? aId++, name, status: o.status ?? "completed", conclusion: o.status && o.status !== "completed" ? null : conclusion,
    head_sha: o.head ?? A_HEAD, app: o.app ?? "github-actions",
    run: o.run === null ? null : { id: aId++, path, event, head_sha: o.runHead ?? o.head ?? A_HEAD, pull_requests: o.prs ?? [{ number: A_PR }] },
    ...(o.attestation ? { attestation: o.attestation } : {}),
  };
}
const fromSpec = (s, conclusion, o) => aCheck(s.name, s.path, s.events[0], conclusion, o);

/** Preuves complètes et vertes d'un circuit ; `author` = attestation simulée (null = aucune). */
function aEvidence(circuit, o = {}) {
  const policy = o.policy ?? SIM;
  const files = o.files ?? FILES[circuit];
  const checks = policy.requiredChecks.map((s) => fromSpec(s));
  for (const rc of policy.riskControls) {
    if (files.some((f) => rc.globs.some((g) => f.startsWith(g.replace("/**", "/"))))) checks.push(...rc.checks.map((s) => fromSpec(s)));
  }
  if (circuit !== "faible") {
    for (const p of policy.reviewProviders.filter((x) => x.check)) checks.push(fromSpec(p.check));
    const author = o.author === undefined ? HUMAN_DEV : o.author;
    if (policy.developmentAttestation && author) checks.push(fromSpec(policy.developmentAttestation.check, "success", { attestation: author }));
  }
  return {
    repo: A_REPO, expected_head_sha: A_HEAD, base_head_sha: A_BASE, policy_version: policy.version,
    pr: { number: A_PR, state: "open", draft: false, base_ref: "main", base_repo: A_REPO, base_sha: A_BASE, head_sha: A_HEAD,
      head_repo: A_REPO, author: "automecanik-actions[bot]", changed_files: files.length, mergeable: true, mergeable_state: "clean",
      labels: [`circuit:${circuit}`] },
    files: files.map((filename) => ({ filename, previous_filename: null })),
    check_runs: checks, reviews: [],
  };
}
const admit = (ev, policy = SIM) => evaluateAdmission(ev, aCtx(policy));
const codes = (d) => d.holds.map((h) => h.code);
const without = (ev, name) => ({ ...ev, check_runs: ev.check_runs.filter((c) => c.name !== name) });
const replace = (ev, name, c) => ({ ...ev, check_runs: [...ev.check_runs.filter((x) => x.name !== name), c] });
const assertHold = (d, ...expected) => {
  assert.equal(d.decision, "HOLD", JSON.stringify(d.holds));
  for (const e of expected) assert.ok(codes(d).includes(e), `${e} attendu dans ${codes(d).join(",")}`);
};

test("admission 1a — GO par circuit : faible (politique réelle), moyen et élevé (fournisseurs simulés, sans owner)", () => {
  const faible = admit(aEvidence("faible", { policy: ADMISSION_POLICY }), ADMISSION_POLICY);
  assert.equal(faible.decision, "GO", JSON.stringify(faible.holds));
  assert.equal(faible.simulated, false);
  const moyen = admit(aEvidence("moyen"));
  assert.equal(moyen.decision, "GO", JSON.stringify(moyen.holds));
  assert.equal(moyen.reviewers.length, 1);
  const eleve = admit(aEvidence("eleve"));
  assert.equal(eleve.decision, "GO", JSON.stringify(eleve.holds));
  assert.equal(eleve.simulated, true);
  assert.deepEqual(eleve.reviewers.map((r) => r.id), ["claude-review", "sim-reviewer-b"]);
  assert.deepEqual(eleve.author_provenance, HUMAN_DEV);
  assert.equal(eleve.opened_by, "automecanik-actions[bot]");
  assert.deepEqual(eleve.ignored.filter((i) => i.code === "PROVIDER_UNAVAILABLE").map((i) => i.detail.split(" ")[0]), ["codex-controleur"]);
  assert.ok(!eleve.holds.length && !evaluateAdmission.toString().includes("OWNER_APPROVAL"), "aucune approbation de l'owner exigée");
});

test("admission 1b — observation réelle : moyen et élevé restent HOLD (provenance non attestée, Codex sans transport)", () => {
  const moyen = admit(aEvidence("moyen", { policy: ADMISSION_POLICY }), ADMISSION_POLICY);
  assertHold(moyen, "AUTHOR_PROVENANCE_UNATTESTED");
  const eleve = admit(aEvidence("eleve", { policy: ADMISSION_POLICY }), ADMISSION_POLICY);
  assertHold(eleve, "AUTHOR_PROVENANCE_UNATTESTED", "REVIEWS_INSUFFICIENT", "PROVIDER_UNAVAILABLE");
  assert.match(eleve.holds.find((h) => h.code === "PROVIDER_UNAVAILABLE").detail, /^codex-controleur : .*aucun transport authentifié/);
  assert.equal(ADMISSION_POLICY.developmentAttestation, null);
  assert.equal(ADMISSION_POLICY.reviewProviders.filter((p) => p.available !== false).length, 1);
});

test("admission 1c — élevé : refus si un fournisseur manque, si seul l'owner approuve", () => {
  const ev = aEvidence("eleve");
  assertHold(admit(without(ev, SIM_B.check.name)), "REVIEWS_INSUFFICIENT", "REVIEW_MISSING");
  const ownerOnly = { ...without(without(ev, SIM_B.check.name), CLAUDE.check.name),
    reviews: [{ user: "ak125", state: "APPROVED", commit_id: A_HEAD }] };
  const d = admit(ownerOnly);
  assertHold(d, "REVIEWS_INSUFFICIENT");
  assert.ok(d.ignored.some((i) => i.code === "HUMAN_REVIEW_NOT_COUNTED" && i.detail.startsWith("ak125")));
  // L'approbation de l'owner ne remplace pas non plus un seul fournisseur manquant.
  assertHold(admit({ ...without(ev, SIM_B.check.name), reviews: ownerOnly.reviews }), "REVIEWS_INSUFFICIENT");
  // Une demande de changements de l'owner sur la tête reste un refus, même avec deux revues GO.
  assertHold(admit({ ...ev, reviews: [{ user: "ak125", state: "CHANGES_REQUESTED", commit_id: A_HEAD }] }), "OWNER_CHANGES_REQUESTED");
  // Le veto survit à un nouveau commit : seule une approbation ou un rejet ultérieur de l'owner le lève.
  const old = "9".repeat(40);
  assertHold(admit({ ...ev, reviews: [{ user: "ak125", state: "CHANGES_REQUESTED", commit_id: old }] }), "OWNER_CHANGES_REQUESTED");
  assert.equal(admit({ ...ev, reviews: [{ user: "ak125", state: "CHANGES_REQUESTED", commit_id: old },
    { user: "ak125", state: "COMMENTED", commit_id: A_HEAD }] }).holds.some((h) => h.code === "OWNER_CHANGES_REQUESTED"), true);
  for (const lift of ["APPROVED", "DISMISSED"]) {
    assert.equal(admit({ ...ev, reviews: [{ user: "ak125", state: "CHANGES_REQUESTED", commit_id: old },
      { user: "ak125", state: lift, commit_id: A_HEAD }] }).decision, "GO", lift);
  }
});

test("admission identités — même famille ou même principal que l'auteur, ou fournisseurs non distincts : refus", () => {
  // Auteur effectif = Claude (famille anthropic-claude) : la revue Claude est une auto-revue, exclue.
  const selfClaude = admit(aEvidence("eleve", { author: { principal: "sim:claude-code-cli", family: "anthropic-claude" } }));
  assertHold(selfClaude, "REVIEWS_INSUFFICIENT", "SELF_REVIEW_EXCLUDED");
  // Auteur effectif = principal d'exécution du fournisseur B.
  assertHold(admit(aEvidence("eleve", { author: { principal: SIM_B.principal, family: "autre" } })), "SELF_REVIEW_EXCLUDED");
  // Moyen : la seule revue disponible est celle de l'auteur → refus (aucune auto-revue).
  const p = structuredClone(SIM);
  p.reviewProviders = [structuredClone(CLAUDE)];
  assertHold(admit(aEvidence("moyen", { policy: p, author: { principal: "x", family: "anthropic-claude" } }), p), "SELF_REVIEW_EXCLUDED");
  // Deux fournisseurs de même famille, ou de même principal d'exécution : une seule revue distincte.
  for (const clash of [{ family: CLAUDE.family }, { principal: CLAUDE.principal }]) {
    const q = structuredClone(SIM);
    Object.assign(q.reviewProviders[1], clash);
    assertHold(admit(aEvidence("eleve", { policy: q }), q), "REVIEWS_INSUFFICIENT", "REVIEWER_NOT_DISTINCT");
  }
  // Attestation absente ou mal formée : HOLD, jamais le compte qui ouvre la PR à la place.
  assertHold(admit(aEvidence("eleve", { author: null })), "AUTHOR_PROVENANCE_MISSING");
  const bad = replace(aEvidence("eleve"), SIM_ATTEST.check.name, fromSpec(SIM_ATTEST.check, "success", { attestation: { principal: "" } }));
  assertHold(admit(bad), "AUTHOR_PROVENANCE_INVALID");
});

test("admission 2 — panne ou délai de l'IA : absente, en cours, expirée, annulée = HOLD", () => {
  const ev = aEvidence("moyen", { policy: SIM1 });
  const a = (e) => admit(e, SIM1);
  assert.equal(a(ev).decision, "GO", JSON.stringify(a(ev).holds));
  assertHold(a(without(ev, CLAUDE.check.name)), "REVIEW_MISSING", "REVIEWS_INSUFFICIENT");
  assertHold(a(replace(ev, CLAUDE.check.name, fromSpec(CLAUDE.check, null, { status: "in_progress" }))), "REVIEW_PENDING");
  for (const c of ["timed_out", "cancelled", "failure", "skipped", "neutral", "action_required"]) {
    assertHold(a(replace(ev, CLAUDE.check.name, fromSpec(CLAUDE.check, c))), "REVIEW_NOT_GO");
  }
  // Élevé : la panne d'un des deux fournisseurs suffit au HOLD.
  assertHold(admit(replace(aEvidence("eleve"), CLAUDE.check.name, fromSpec(CLAUDE.check, "timed_out"))), "REVIEWS_INSUFFICIENT", "REVIEW_NOT_GO");
});

test("admission 3 — nouveau commit, nouvelle base, preuve liée à une autre PR ou à une autre tête", () => {
  const ev = aEvidence("eleve");
  assertHold(admit({ ...ev, pr: { ...ev.pr, head_sha: A_NEW_HEAD } }), "STALE_HEAD");
  assertHold(admit({ ...ev, base_head_sha: A_NEW_BASE }), "STALE_BASE");
  // Verdict produit sur l'ancienne tête (run de l'événement précédent) : ne vaut pas pour celle-ci.
  const old = replace(ev, CLAUDE.check.name, fromSpec(CLAUDE.check, "success", { runHead: A_NEW_HEAD }));
  assertHold(admit(old), "REVIEW_MISSING");
  assertHold(admit(replace(ev, "ʦ TypeScript", aCheck("ʦ TypeScript", ".github/workflows/ci.yml", "pull_request", "success", { head: A_NEW_HEAD }))), "CHECK_HEAD_MISMATCH", "CI_MISSING");
  // Run lié à une autre PR (même tête poussée sur deux PR) : non lié, donc pas une preuve.
  assertHold(admit(replace(ev, SIM_B.check.name, fromSpec(SIM_B.check, "success", { prs: [{ number: 8 }] }))), "RUN_NOT_BOUND", "REVIEWS_INSUFFICIENT");
  assertHold(admit(replace(ev, "🔒 Core Build Only", aCheck("🔒 Core Build Only", ".github/workflows/ci.yml", "pull_request", "success", { prs: [] }))), "RUN_NOT_BOUND", "CI_MISSING");
});

test("admission 4 — faux verdict : producteur non fiable, homonyme contradictoire, run inconnu", () => {
  const ev = aEvidence("moyen", { policy: SIM1 });
  const admit = (e) => evaluateAdmission(e, aCtx(SIM1));
  // Même nom de job, produit par un workflow de la PR (événement pull_request) : jamais une preuve.
  const forged = replace(ev, CLAUDE.check.name, aCheck(CLAUDE.check.name, CLAUDE.check.path, "pull_request"));
  assertHold(admit(forged), "REVIEW_MISSING", "CONTRADICTORY_EVIDENCE");
  // Autre App ou autre chemin de workflow, ou run illisible.
  assertHold(admit(replace(ev, CLAUDE.check.name, fromSpec(CLAUDE.check, "success", { app: "autre-app" }))), "REVIEW_MISSING");
  assertHold(admit(replace(ev, CLAUDE.check.name, aCheck(CLAUDE.check.name, ".github/workflows/x.yml", "pull_request_target"))), "REVIEW_MISSING");
  assertHold(admit(replace(ev, CLAUDE.check.name, fromSpec(CLAUDE.check, "success", { run: null }))), "REVIEW_MISSING");
  // Verdict fiable GO, mais un homonyme d'un autre producteur échoue : contradiction = HOLD.
  assertHold(admit({ ...ev, check_runs: [...ev.check_runs, aCheck(CLAUDE.check.name, ".github/workflows/x.yml", "pull_request", "failure")] }), "CONTRADICTORY_EVIDENCE");
  // Un homonyme sauté n'affirme rien : consigné, pas contradictoire.
  const skipped = admit({ ...ev, check_runs: [...ev.check_runs, aCheck(CLAUDE.check.name, CLAUDE.check.path, "pull_request_review", "skipped")] });
  assert.equal(skipped.decision, "GO", JSON.stringify(skipped.holds));
  assert.ok(skipped.ignored.some((i) => i.code === "UNTRUSTED_PRODUCER"));
});

test("admission 5 — classement indépendant : sans étiquette, GO ; étiquette double, falsifiée ou contradictoire = HOLD", () => {
  const ev = aEvidence("moyen");
  // Aucune étiquette n'est exigée : le circuit est recalculé avec la classification de la base.
  const sans = admit({ ...ev, pr: { ...ev.pr, labels: [] } });
  assert.equal(sans.decision, "GO", JSON.stringify(sans.holds));
  assert.equal(sans.circuit, "moyen");
  for (const labels of [["circuit:faible"], ["circuit:eleve"], ["circuit:autre"], ["circuit:moyen", "circuit:faible"], ["circuit:moyen", "circuit:moyen"]]) {
    assertHold(admit({ ...ev, pr: { ...ev.pr, labels } }), "CLASSIFICATION_MISMATCH");
  }
  // Même tête, classification de la base devenue plus stricte : l'étiquette moyen ne suffit plus.
  const stricter = { ownershipEntries: aEntries.map((e) => (e.glob === "frontend/app/components/**" ? { ...e, risk: "high" } : e)), codeownerGlobs: [], policy: SIM };
  assertHold(evaluateAdmission(ev, stricter), "CLASSIFICATION_MISMATCH");
});

test("admission 6 — contournement par données inertes : étiquette d'échappement, attestation injectée, champs ajoutés", () => {
  const ev = aEvidence("eleve");
  for (const l of ADMISSION_POLICY.overrideLabels) assertHold(admit({ ...ev, pr: { ...ev.pr, labels: [...ev.pr.labels, l] } }), "OVERRIDE_LABEL");
  // Attestation posée sur un autre contrôle (ou par la PR) : ignorée ; politique réelle → non attestée.
  const injected = aEvidence("eleve", { policy: ADMISSION_POLICY });
  injected.check_runs = injected.check_runs.map((c) => (c.name === "ʦ TypeScript" ? { ...c, attestation: HUMAN_DEV } : c));
  const d = admit(injected, ADMISSION_POLICY);
  assertHold(d, "AUTHOR_PROVENANCE_UNATTESTED");
  assert.equal(d.author_provenance, "non attestée");
  assert.ok(d.ignored.some((i) => i.code === "UNTRUSTED_ATTESTATION"));
  // Champs de politique ou de fournisseurs ajoutés aux preuves : sans effet sur la décision.
  const extra = { ...aEvidence("eleve", { policy: ADMISSION_POLICY }), policy: SIM, reviewProviders: SIM.reviewProviders, developmentAttestation: SIM_ATTEST };
  const e = admit(extra, ADMISSION_POLICY);
  assertHold(e, "AUTHOR_PROVENANCE_UNATTESTED", "REVIEWS_INSUFFICIENT");
  assert.equal(e.simulated, false);
  // Version de politique différente de celle de la base, preuves mal formées : HOLD.
  assertHold(admit({ ...ev, policy_version: "autre" }), "POLICY_MISMATCH");
  for (const broken of [null, {}, { ...ev, check_runs: "x" }, { ...ev, pr: { ...ev.pr, base_sha: undefined } }]) {
    assertHold(admit(broken), "INVALID_EVIDENCE");
  }
  // La politique réelle est figée : un import ne peut pas la modifier.
  assert.throws(() => { ADMISSION_POLICY.reviewProviders.push(SIM_B); });
  assert.throws(() => { ADMISSION_POLICY.developmentAttestation = SIM_ATTEST; });
});

test("admission 7 — conflit, fusionnabilité inconnue, retard sur la base, PR non ouverte, brouillon, fork", () => {
  const ev = aEvidence("faible", { policy: ADMISSION_POLICY });
  const a = (pr) => admit({ ...ev, pr: { ...ev.pr, ...pr } }, ADMISSION_POLICY);
  assertHold(a({ mergeable: false, mergeable_state: "dirty" }), "CONFLICT");
  assertHold(a({ mergeable: null, mergeable_state: "unknown" }), "MERGEABILITY_UNKNOWN");
  assertHold(a({ mergeable_state: "behind" }), "BEHIND_BASE");
  assertHold(a({ state: "closed" }), "NOT_OPEN");
  assertHold(a({ draft: true }), "DRAFT");
  assertHold(a({ head_repo: "fork/r" }), "FORK");
  assertHold(a({ base_ref: "autre" }), "BASE_NOT_MAIN");
  assertHold(admit({ ...ev, files: [] }, ADMISSION_POLICY), "INCOMPLETE_FILES");
});

test("admission 8 — chacun des 15 contextes requis : absent, sauté, neutre, en cours, en échec = HOLD (porte comprise)", () => {
  assert.equal(ADMISSION_POLICY.requiredChecks.length, 15);
  assert.ok(ADMISSION_POLICY.requiredChecks.some((c) => c.name === "🚦 Circuit de fusion" && c.events.includes("pull_request_target")));
  const ev = aEvidence("faible", { policy: ADMISSION_POLICY });
  for (const spec of ADMISSION_POLICY.requiredChecks) {
    const gate = spec.name === "🚦 Circuit de fusion";
    const [missing, pending, failed] = gate ? ["GATE_MISSING", "GATE_PENDING", "GATE_NOT_SUCCESS"] : ["CI_MISSING", "CI_INCOMPLETE", "CI_NOT_SUCCESS"];
    const a = (c) => admit(c === null ? without(ev, spec.name) : replace(ev, spec.name, c), ADMISSION_POLICY);
    assertHold(a(null), missing);
    assertHold(a(fromSpec(spec, null, { status: "queued" })), pending);
    for (const c of ["skipped", "neutral", "failure", "cancelled", "timed_out", "stale"]) assertHold(a(fromSpec(spec, c)), failed);
    // Une exécution plus récente en échec l'emporte sur un succès antérieur.
    const later = admit({ ...ev, check_runs: [...ev.check_runs, fromSpec(spec, "failure", { id: 999999 })] }, ADMISSION_POLICY);
    assertHold(later, failed);
  }
  // Toute autre exécution : en échec = HOLD ; sautée = admise (job filtré par chemin).
  const other = (c) => admit({ ...ev, check_runs: [...ev.check_runs, aCheck("deps.json == fresh(manifests)", ".github/workflows/deps.yml", "pull_request", c)] }, ADMISSION_POLICY);
  assertHold(other("failure"), "CHECK_FAILED");
  assert.equal(other("skipped").decision, "GO");
});

test("admission 9 — contrôle de risque absent, substitut de matrice ou autre job refusés", () => {
  const ev = aEvidence("moyen", { files: ["backend/src/modules/seo/s.ts"] });
  assert.equal(admit(ev).decision, "GO", JSON.stringify(admit(ev).holds));
  assertHold(admit(without(ev, "url-immutability")), "RISK_CHECK_MISSING");
  assertHold(admit(replace(ev, "url-immutability", aCheck("url-immutability", ".github/workflows/seo-url-immutability.yml", "pull_request", "skipped"))), "RISK_CHECK_NOT_SUCCESS");
  // CodeQL : une autre variante de la matrice, ou le contrôle d'une autre App, ne remplace pas le nom attendu.
  const codeql = "🔬 CodeQL Scan (javascript-typescript)";
  const base = without(aEvidence("faible", { policy: ADMISSION_POLICY }), codeql);
  for (const sub of [aCheck("🔬 CodeQL Scan (python)", ".github/workflows/codeql.yml", "pull_request"),
    aCheck("🔬 CodeQL Scan", ".github/workflows/codeql.yml", "pull_request"),
    aCheck("CodeQL", "", "", "success", { app: "github-advanced-security", run: null })]) {
    assertHold(admit({ ...base, check_runs: [...base.check_runs, sub] }, ADMISSION_POLICY), "CI_MISSING");
  }
});

test("admission 10 — PR qui change le mécanisme ou touche une zone STOP : jamais admise", () => {
  for (const f of [".github/workflows/merge-circuits.yml", "scripts/ci/merge-circuit.mjs", ".spec/00-canon/repository-registry/ownership.yaml",
    ".claude/governance/journal-des-principes.md", ".claude/settings.json", "scripts/claude-hooks/x.sh", ".github/workflows/dependabot-auto-merge.yml",
    // Définition des contrôles requis : un « success » obtenu en affaiblissant la garde ne vaut rien.
    "scripts/lint/check-definer-anon-surface.sh", "scripts/audit/check-revoked-secrets-ratchet.ts", "scripts/governance/validate-agent-operating-map.js",
    ".gitleaks.toml", ".ast-grep/rules/x.yml", "package.json", "backend/package.json", "frontend/eslint.config.js",
    "backend/jest.config.js", "frontend/vitest.config.ts", "backend/tsconfig.json", "turbo.json"]) {
    const ev = aEvidence("eleve", { files: [f] });
    assertHold(admit(ev), "MECHANISM_CHANGE");
  }
  for (const f of ["backend/src/modules/pricing/p.ts", "backend/src/modules/payments/x.ts", "backend/supabase/migrations/x.sql", "Dockerfile"]) {
    assertHold(admit(aEvidence("eleve", { files: [f] })), "STOP_ZONE");
  }
});

test("admission — empreinte de la politique : réelle ≠ simulée, la simulation est marquée", () => {
  assert.notEqual(policyDigest(), policyDigest(SIM));
  assert.equal(admit(aEvidence("eleve")).policy_sha256, policyDigest(SIM));
  assert.equal(admit(aEvidence("faible", { policy: ADMISSION_POLICY }), ADMISSION_POLICY).policy_sha256, policyDigest());
});

// ─── Points d'entrée : --collect (gh factice, GET seuls) puis --admit, sur la classification réelle
// de la base. Le factice refuse et journalise toute écriture ; le journal prouve zéro mutation.
const GH_LECTURE_SEULE = `#!/usr/bin/env node
const fs = require("node:fs");
const a = process.argv.slice(2);
fs.appendFileSync(process.env.GH_LOG, JSON.stringify(a) + "\\n");
const write = a[0] !== "api" || a.some((x) => /^(-X|--method|-f|-F|--field|--raw-field|--input)$/.test(x) || /^--method=/.test(x));
if (write) { fs.appendFileSync(process.env.GH_LOG, "REFUS\\n"); process.exit(64); }
const path = a.find((x) => x.startsWith("repos/"));
const fx = JSON.parse(fs.readFileSync(process.env.GH_FIXTURE, "utf8"));
const key = Object.keys(fx).find((k) => path.split("?")[0] === k);
if (!key) { process.stderr.write("chemin inattendu " + path); process.exit(65); }
for (const l of fx[key]) console.log(JSON.stringify(l));
`;

test("points d'entrée --collect puis --admit : zéro appel en écriture, GO faible réel, HOLD élevé réel", () => {
  const dir = mkdtempSync(join(tmpdir(), "merge-admission-"));
  try {
    writeFileSync(join(dir, "gh"), GH_LECTURE_SEULE);
    chmodSync(join(dir, "gh"), 0o755);
    const script = join(ROOT, "scripts/ci/merge-circuit.mjs");
    const run = (args, env = {}) => spawnSync(process.execPath, [script, ...args], {
      encoding: "utf8", env: { ...process.env, PATH: `${dir}:${dirname(process.execPath)}:${process.env.PATH}`, GH_LOG: join(dir, "gh.log"), ...env },
    });
    // `foreign` : nom d'un contrôle dont `details_url` désigne le run d'un autre contrôle.
    const scenario = (file, circuit, foreign) => {
      const ev = aEvidence(circuit, { policy: ADMISSION_POLICY, files: [file] });
      const other = ev.check_runs.find((c) => c.name !== foreign).run.id;
      const fixture = {
        [`repos/${A_REPO}/pulls/${A_PR}`]: [ev.pr],
        [`repos/${A_REPO}/git/ref/heads/main`]: [{ sha: A_BASE }],
        [`repos/${A_REPO}/pulls/${A_PR}/files`]: ev.files,
        [`repos/${A_REPO}/commits/${A_HEAD}/check-runs`]: ev.check_runs.map(({ run, attestation, ...c }) => ({ ...c,
          details_url: `https://x/actions/runs/${c.name === foreign ? other : run.id}/job/${c.id}` })),
        [`repos/${A_REPO}/pulls/${A_PR}/reviews`]: [],
      };
      // Chaque run ne compte que les jobs de son propre contrôle (identifiant de job = identifiant de contrôle).
      for (const c of ev.check_runs) {
        fixture[`repos/${A_REPO}/actions/runs/${c.run.id}`] = [c.run];
        fixture[`repos/${A_REPO}/actions/runs/${c.run.id}/jobs`] = [{ id: c.id }];
      }
      const tag = `${circuit}-${foreign ? "etranger" : "lie"}`;
      writeFileSync(join(dir, `fx-${tag}.json`), JSON.stringify(fixture));
      const col = run(["--collect", "--repo", A_REPO, "--pr", String(A_PR), "--head", A_HEAD], { GH_FIXTURE: join(dir, `fx-${tag}.json`) });
      assert.equal(col.status, 0, col.stderr);
      const collected = JSON.parse(col.stdout);
      // Un contrôle dont l'identifiant n'est pas un job du run désigné n'y est pas rattaché.
      for (const c of collected.check_runs) assert.equal(c.run === null, c.name === foreign, c.name);
      // Aucune attestation n'est lue par le collecteur, même si l'API en portait.
      assert.ok(collected.check_runs.every((c) => c.attestation === undefined));
      // Une politique glissée dans le fichier de preuves est sans effet.
      writeFileSync(join(dir, `ev-${tag}.json`), JSON.stringify({ ...collected, policy: SIM }));
      const adm = run(["--admit", join(dir, `ev-${tag}.json`)]);
      assert.equal(adm.status, 0, adm.stderr);
      return JSON.parse(adm.stdout);
    };
    const faible = scenario("docs/audit/x.md", "faible");
    assert.equal(faible.decision, "GO", JSON.stringify(faible.holds));
    assert.equal(faible.simulated, false);
    // Chemin non classé de la base réelle → élevé : HOLD en observation réelle, sans owner possible.
    const eleve = scenario("docs/x.md", "eleve");
    assertHold(eleve, "AUTHOR_PROVENANCE_UNATTESTED", "REVIEWS_INSUFFICIENT", "PROVIDER_UNAVAILABLE");
    assert.equal(eleve.circuit, "eleve");
    // `details_url` d'un contrôle requis désigne le run d'un autre contrôle : preuve non rattachée, HOLD.
    const etranger = scenario("docs/audit/x.md", "faible", "🔒 DEV Safety (Blocking)");
    assertHold(etranger, "CI_MISSING");
    // Preuves illisibles : HOLD, statut 0.
    writeFileSync(join(dir, "vide.json"), "{");
    const vide = JSON.parse(run(["--admit", join(dir, "vide.json")]).stdout);
    assert.deepEqual([vide.decision, vide.holds[0].code], ["HOLD", "INVALID_EVIDENCE"]);
    // Journal du gh factice : uniquement des GET « api » ; aucun refus consigné.
    const log = readFileSync(join(dir, "gh.log"), "utf8").trim().split("\n");
    assert.ok(log.length >= 10);
    assert.ok(!log.includes("REFUS"), "aucune tentative d'écriture");
    for (const l of log) {
      const a = JSON.parse(l);
      assert.equal(a[0], "api");
      assert.ok(!a.some((x) => /^(-X|--method|-f|-F|--field|--raw-field|--input)/.test(x)), l);
    }
    // Le factice refuse réellement une écriture (contrôle du contrôle).
    const w = spawnSync(join(dir, "gh"), ["pr", "merge", "7", "--auto"], { env: { ...process.env, GH_LOG: join(dir, "w.log") } });
    assert.equal(w.status, 64);
    // Aucune option de ligne de commande ne change la politique.
    const src = readFileSync(script, "utf8");
    assert.ok(!/--policy|POLICY_FILE|process\.env\.[A-Z_]*POLICY/.test(src));
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});
