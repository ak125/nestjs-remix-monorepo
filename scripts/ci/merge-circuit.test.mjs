import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { chmodSync, copyFileSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { createRequire } from "node:module";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { test } from "node:test";
import { fileURLToPath } from "node:url";
import { classifyCircuit, parseCodeowners } from "./merge-circuit.mjs";
import {
  carriedApproval, contenuPropre, controleSurMain, corpsIssue, createGit, createGitHub, departementDe, ECRITURES_ISSUES, execute, gather, ownDiffFingerprint, ownerApproval, planTrain,
  renderComment, readChecks, requiredState, sortieEnCours, suivreIssues, trainMessage, writeAllowed,
} from "./merge-train.mjs";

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

function runStep(step, env, dir, cwd = undefined) {
  const out = join(dir, `out-${step.id}`);
  writeFileSync(out, "");
  // Même interpréteur que le runner : bash -e -o pipefail.
  const r = spawnSync("bash", ["--noprofile", "--norc", "-eo", "pipefail", "-c", step.run], {
    env: { ...env, GITHUB_OUTPUT: out },
    encoding: "utf8",
    cwd,
  });
  const outputs = Object.fromEntries(
    readFileSync(out, "utf8").split("\n").filter(Boolean).map((l) => [l.slice(0, l.indexOf("=")), l.slice(l.indexOf("=") + 1)]),
  );
  return { rc: r.status, outputs, log: `${r.stdout}${r.stderr}` };
}

// Accord reporté : valeur posée par le test, ou vraie étape `accord` lancée dans un dépôt Git local.
function accordDe(job, c, env, dir) {
  if (!c.depot) return c.accord;
  const r = runStep(stepOf(job, "accord"), env, dir, c.depot);
  return r.rc === 0 ? r.outputs.accord ?? "" : ""; // continue-on-error : une panne laisse la sortie vide
}

// Rejoue le job « 🚦 Circuit de fusion », puis le job « 🔐 Armement » si sa condition est vraie.
function runCircuit(options = {}) {
  const c = {
    classify: "success", circuit: "faible", verdict: "", draft: "false", event: "pull_request_target",
    app: "true", reviews: [], armed: false, disable: "ok", view: "ok", appDisable: "ok", accord: "", head: HEAD, depot: null, ...options,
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
      PATH: `${dir}:${process.env.PATH}`, GH_TOKEN: "x", GH_REPO: "o/r", PR: "7", HEAD_SHA: c.head,
      IS_DRAFT: c.draft, OWNER_LOGIN: OWNER, CIRCUIT: c.circuit, CLAUDE_VERDICT: c.verdict,
      HAS_ACTIONS_APP: c.app, CLASSIFY_RESULT: c.classify, EVENT_NAME: c.event,
      GH_ARMED: f("armed"), GH_REVIEWS: f("reviews.json"), GH_LOG: f("gh.log"), GH_DISABLE: c.disable, GH_VIEW: c.view,
    };
    const ACCORD = accordDe(circuitJob, c, env, dir);
    const approval = runStep(stepOf(circuitJob, "approval"), { ...env, ACCORD }, dir);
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
  const c = { sha: HEAD, pulls: [pull()], pr: pull(), circuit: "eleve", reviews: [], app: "true", appDisable: "ok", accord: "", depot: null, ...options };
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
      const ACCORD = accordDe(relais.jobs.decide, c, { ...env, PR: found.outputs.number }, dir);
      const decide = runStep(stepOf(relais.jobs.decide, "decide"), { ...env, PR: found.outputs.number, CIRCUIT: c.circuit, ACCORD }, dir);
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
  assert.deepEqual(checkouts.map((s) => s.with), [{ "fetch-depth": 0, filter: "blob:none", "persist-credentials": false }]);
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

// ─── Train de fusion (merge-train.mjs, mandat HY) ───
// Les tests sont dans ce fichier, que ci.yml lance déjà : un fichier à part demanderait une étape
// de workflow de plus (garde ci-test-wiring).
// De vrais dépôts Git locaux, un GitHub simulé en mémoire. Aucun appel réseau.

const gitTrain = (cwd) => {
  const run = (...args) => {
    const r = spawnSync("git", ["-c", "user.name=t", "-c", "user.email=t@t", "-c", "commit.gpgsign=false", "-c", "core.hooksPath=/dev/null", ...args], {
      cwd, encoding: "utf8", env: { ...process.env, GIT_CONFIG_GLOBAL: "/dev/null", GIT_CONFIG_NOSYSTEM: "1" },
    });
    assert.equal(r.status, 0, `git ${args.join(" ")} : ${r.stderr}`);
    return r.stdout.trim();
  };
  return run;
};
const lignes = (n, change = {}) => Array.from({ length: n }, (_, i) => change[i + 1] ?? `ligne ${i + 1}`).join("\n") + "\n";

/** Dépôt : main avec a.txt (60 lignes) et logo.svg déclaré binaire ; branche pr qui change a.txt ligne 10. */
function depot(t) {
  const dir = mkdtempSync(join(tmpdir(), "merge-train-"));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const g = gitTrain(dir);
  const commit = (fichiers, message = "c") => {
    for (const [nom, contenu] of Object.entries(fichiers)) {
      mkdirSync(dirname(join(dir, nom)), { recursive: true });
      writeFileSync(join(dir, nom), contenu);
    }
    g("add", "-A");
    g("commit", "-q", "-m", message);
    return g("rev-parse", "HEAD");
  };
  g("init", "-q", "-b", "main");
  commit({ ".gitattributes": "*.svg binary\n", "a.txt": lignes(60), "autre.txt": "x\n", "logo.svg": "<svg>1</svg>\n", "c.yml": "a:\n  b: 1\n  c: 2\n" });
  g("switch", "-q", "-c", "pr");
  const A = commit({ "a.txt": lignes(60, { 10: "PR" }) });
  return {
    dir, g, commit, A, git: createGit(dir),
    surMain: (fichiers) => { g("switch", "-q", "main"); const sha = commit(fichiers, "main"); g("switch", "-q", "pr"); return sha; },
    fusionnerMain: () => { g("merge", "-q", "--no-ff", "-m", "maj", "main"); return g("rev-parse", "HEAD"); },
    report: (de, vers) => carriedApproval(createGit(dir), de, vers, g("rev-parse", "main")),
  };
}

test("empreinte : une mise à jour par fusion de main seule conserve l'accord", (t) => {
  const d = depot(t);
  d.surMain({ "autre.txt": "y\n" });
  const B = d.fusionnerMain();
  assert.equal(d.report(d.A, B).ok, true);
  // Deux mises à jour de suite : l'accord d'origine vaut encore.
  d.surMain({ "autre.txt": "z\n" });
  const C = d.fusionnerMain();
  const r = d.report(d.A, C);
  assert.equal(r.ok, true);
  assert.match(r.reason, /^2 fusion/);
});

test("empreinte : un commit ajouté par l'auteur annule l'accord, avant ou après la fusion de main", (t) => {
  const d = depot(t);
  const direct = d.commit({ "b.txt": "nouveau\n" });
  assert.match(d.report(d.A, direct).reason, /commit ajouté ou tête réécrite/);
  d.surMain({ "autre.txt": "y\n" });
  assert.equal(d.report(d.A, d.fusionnerMain()).ok, false);
  // Après une fusion de main, un commit vide suffit à annuler.
  const e = depot(t);
  e.surMain({ "autre.txt": "y\n" });
  e.fusionnerMain();
  e.g("commit", "-q", "--allow-empty", "-m", "vide");
  assert.equal(e.report(e.A, e.g("rev-parse", "HEAD")).ok, false);
});

test("empreinte : même diff mais tête réécrite par rebase → accord annulé, alors que l'empreinte est égale", (t) => {
  const d = depot(t);
  d.surMain({ "autre.txt": "y\n" });
  d.g("rebase", "-q", "main");
  const B = d.g("rev-parse", "HEAD");
  const main = d.g("rev-parse", "main");
  assert.equal(ownDiffFingerprint(d.git, d.A, main), ownDiffFingerprint(d.git, B, main));
  assert.match(d.report(d.A, B).reason, /tête réécrite/);
});

test("empreinte : main modifie le même fichier sans conflit → gardé loin des lignes de la PR, annulé à leur contact", (t) => {
  const loin = depot(t);
  loin.surMain({ "a.txt": "en-tête\n" + lignes(60, { 50: "main" }) });
  assert.equal(loin.report(loin.A, loin.fusionnerMain()).ok, true);
  const voisin = depot(t);
  voisin.surMain({ "a.txt": lignes(60, { 12: "main" }) });
  const B = voisin.fusionnerMain();
  assert.match(voisin.report(voisin.A, B).reason, /diff propre de la PR a changé/);
});

test("empreinte : un fichier de workflow ajouté par la PR est dans l'empreinte", (t) => {
  const d = depot(t);
  const avant = d.commit({ ".github/workflows/x.yml": "on: push\n" });
  const main = d.surMain({ "autre.txt": "y\n" });
  assert.equal(d.report(avant, d.fusionnerMain()).ok, true);
  assert.notEqual(ownDiffFingerprint(d.git, d.A, main), ownDiffFingerprint(d.git, avant, main));
  // Ajouté après l'accord : annulé.
  const e = depot(t);
  assert.equal(e.report(e.A, e.commit({ ".github/workflows/x.yml": "on: push\n" })).ok, false);
});

test("fusion retouchée à la main : contenu glissé dans le commit de fusion, accord annulé", (t) => {
  const d = depot(t);
  d.surMain({ "autre.txt": "y\n" });
  d.g("merge", "-q", "--no-ff", "--no-commit", "main");
  const B = d.commit({ "glisse.txt": "ajout\n" }, "maj");
  assert.equal(d.g("rev-list", "--parents", "-n", "1", B).split(" ").length, 3, "c'est bien une fusion");
  assert.match(d.report(d.A, B).reason, /fusion automatique de main/);
  // Conflit résolu à la main : même issue.
  const e = depot(t);
  e.surMain({ "a.txt": lignes(60, { 10: "main" }) });
  assert.throws(() => e.g("merge", "-q", "main"), "la fusion s'arrête sur un conflit");
  const R = e.commit({ "a.txt": lignes(60, { 10: "PR" }) }, "résolu");
  assert.equal(e.g("rev-list", "--parents", "-n", "1", R).split(" ").length, 3, "c'est bien une fusion");
  assert.match(e.report(e.A, R).reason, /fusion automatique de main/);
});

test("fusion d'une autre branche que main : accord annulé", (t) => {
  const d = depot(t);
  d.g("switch", "-q", "-c", "tierce", "main");
  d.commit({ "tiers.txt": "t\n" });
  d.g("switch", "-q", "pr");
  d.g("merge", "-q", "--no-ff", "-m", "tierce", "tierce");
  assert.match(d.report(d.A, d.g("rev-parse", "HEAD")).reason, /autre chose que main/);
});

test("empreinte : voit ce que git patch-id --stable ne voit pas (blancs, SVG déclaré binaire, retour chariot)", (t) => {
  const d = depot(t);
  const main = d.g("rev-parse", "main");
  const patchId = (sha) => spawnSync("bash", ["-c", 'git diff "$1...$2" | git patch-id --stable', "-", main, sha], { cwd: d.dir, encoding: "utf8" }).stdout.split(" ")[0];
  const variante = (fichiers) => { d.g("switch", "-q", "-C", "v", "main"); return d.commit(fichiers); };
  const paires = [
    [{ "c.yml": "a:\n  b: 1\n  c: 3\n" }, { "c.yml": "a:\n  b: 1\nc: 3\n" }],
    [{ "logo.svg": "<svg>2</svg>\n" }, { "logo.svg": "<svg onload='x()'>2</svg>\n" }],
  ];
  for (const [un, deux] of paires) {
    const [x, y] = [variante(un), variante(deux)];
    assert.notEqual(ownDiffFingerprint(d.git, x, main), ownDiffFingerprint(d.git, y, main), JSON.stringify(deux));
  }
  const [x, y] = paires[0].map(variante);
  assert.equal(patchId(x), patchId(y), "patch-id confond deux indentations");
  const [m, n] = [variante({ "r.txt": "a\r@@ un\n" }), variante({ "r.txt": "a\r@@ deux\n" })];
  assert.notEqual(ownDiffFingerprint(d.git, m, main), ownDiffFingerprint(d.git, n, main));
  assert.throws(() => ownDiffFingerprint(d.git, main, main), /vide/);
});

test("lecture impossible : jamais d'accord, et rien n'est déclaré annulé", (t) => {
  const d = depot(t);
  const absent = "c".repeat(40);
  const r = d.report(d.A, absent);
  assert.deepEqual([r.ok, r.unread], [false, true]);
  const a = ownerApproval({ reviews: [{ ...review("APPROVED", d.A), submitted_at: "2026-12-11T10:00:00Z" }], head: absent, owner: OWNER, carry: d.report });
  assert.deepEqual([a.valid, a.cancelled], [false, false]);
  assert.equal(d.report("", d.A).ok, false);
});

test("accord : la règle exacte passe d'abord, le report exige que le dernier avis soit une approbation", () => {
  const B = "b".repeat(40);
  const oui = () => ({ ok: true, reason: "r", fingerprint: "f".repeat(64) });
  const avis = (...reviews) => ownerApproval({ reviews, head: HEAD, owner: OWNER, carry: oui });
  assert.equal(avis(review("APPROVED")).mode, "exact");
  assert.equal(avis(review("APPROVED", B)).mode, "empreinte");
  for (const refus of [
    [], [review("APPROVED", B, "quelqu-un-d-autre")], [review("COMMENTED", B)],
    [review("APPROVED", B), review("DISMISSED", B)], [review("APPROVED", B), review("CHANGES_REQUESTED", B)],
    [review("APPROVED", B), review("CHANGES_REQUESTED")], [review("CHANGES_REQUESTED"), review("APPROVED", B)],
  ]) assert.equal(avis(...refus).valid, false, JSON.stringify(refus));
});

// ─── Sélection ───
const T0 = Date.parse("2026-12-12T12:00:00Z");
const ilYA = (minutes) => new Date(T0 - minutes * 60_000).toISOString();
const candidate = (number, over = {}) => ({
  number, draft: false, base: "main", sameRepo: true, headSha: HEAD, headDate: ilYA(300), armedAt: null, circuit: "eleve",
  approval: { valid: true, at: ilYA(200), mode: "exact" }, checks: { failed: [], missing: [], circuit: "success" }, behind: true, conflict: false, ...over,
});
const plan = (...prs) => planTrain(prs, { now: T0 });

test("sélection : la plus ancienne autorisation d'abord, tous circuits confondus", () => {
  const r = plan(
    candidate(1, { approval: { valid: true, at: ilYA(10) } }),
    candidate(2, { circuit: "faible", approval: null, armedAt: ilYA(90) }),
    candidate(3, { approval: { valid: true, at: ilYA(120) } }),
    candidate(4, { circuit: "moyen", approval: null, armedAt: ilYA(120) }),
  );
  assert.deepEqual(r.file.map((p) => p.number), [3, 4, 2, 1]);
});

test("sélection : brouillon, fork, autre base ou circuit non satisfait ne sont jamais candidats", () => {
  const r = plan(
    candidate(1, { draft: true }), candidate(2, { sameRepo: false }), candidate(3, { base: "dev" }),
    candidate(4, { approval: { valid: false, cancelled: false } }),
    candidate(5, { circuit: "faible", approval: null }),
    candidate(6, { circuit: "moyen", approval: null, armedAt: ilYA(5), checks: { failed: [], missing: [], circuit: "failure" } }),
    candidate(7, { draft: true, approval: { valid: false, cancelled: true } }),
  );
  assert.deepEqual([r.attend, r.file, r.sorties, r.annulees], [null, [], [], []]);
});

test("sélection : une PR en cours bloque toute autre mise à jour, jusqu'au délai", () => {
  const enCours = { behind: false, headDate: ilYA(5), checks: { failed: [], missing: ["ʦ TypeScript"], circuit: "pending" } };
  const r = plan(candidate(1), candidate(2, enCours));
  assert.deepEqual([r.attend.number, r.file], [2, []]);
  const tard = plan(candidate(1), candidate(2, { ...enCours, headDate: ilYA(61) }));
  assert.deepEqual([tard.attend, tard.file.map((p) => p.number), tard.sorties.map((p) => p.motif)], [null, [1], ["delai"]]);
  // Une date de commit dans le futur ne prolonge pas l'attente.
  assert.equal(plan(candidate(2, { ...enCours, headDate: ilYA(-999) })).sorties[0].motif, "delai");
  // Armée, en retard, circuit pas encore rendu sur la tête : on attend aussi.
  const neuve = candidate(3, { circuit: "faible", approval: null, armedAt: ilYA(3), headDate: ilYA(3), checks: { failed: [], missing: [], circuit: "pending" } });
  assert.equal(plan(candidate(1), neuve).attend.number, 3);
});

test("sélection : conflit et contrôle requis en échec sortent du train, la suivante passe", () => {
  const r = plan(
    candidate(1, { conflict: true }), candidate(2, { checks: { failed: ["🧪 Backend Tests"], missing: [], circuit: "failure" } }),
    candidate(3, { checks: { failed: [], missing: [], circuit: "failure" } }),
  );
  assert.deepEqual(r.sorties.map((p) => [p.number, p.motif]), [[1, "conflit"], [2, "controles"]]);
  assert.deepEqual(r.file.map((p) => p.number), [3], "circuit élevé : le check rouge de l'ancienne tête n'exclut pas");
});

test("contrôles requis : dernier run de la même source, de la bonne App ; absent = en attente", () => {
  const requis = [{ context: "A", app_id: 1 }, { context: "B", app_id: 1 }, { context: "🚦 Circuit de fusion", app_id: 1 }];
  const run = (id, name, conclusion, app = 1, status = "completed") => ({ id, runNumber: id, name, conclusion, status, app: { id: app }, workflow: "CI", event: "pull_request" });
  assert.deepEqual(requiredState(requis, [run(2, "A", "success"), run(1, "A", "failure"), run(3, "B", "success", 2)]), { failed: [], missing: ["B"], circuit: "pending" });
  assert.deepEqual(requiredState(requis, [run(1, "A", "cancelled"), run(2, "B", "skipped"), run(3, "🚦 Circuit de fusion", "failure")]), { failed: ["A"], missing: [], circuit: "failure" });
});

test("commentaire : unique, réécrit seulement s'il y a du nouveau, étapes gardées", () => {
  const maj = trainMessage("maj", { headSha: HEAD, newHead: "b".repeat(40) });
  const un = renderComment(maj, undefined, "2026-12-12T10:00:00Z");
  assert.equal(renderComment(maj, un, "2026-12-12T10:15:00Z"), null);
  const deux = renderComment(trainMessage("fusionnee", {}), un, "2026-12-12T10:30:00Z");
  assert.equal(deux.split("\n").filter((l) => l.startsWith("- ")).length, 2);
  assert.match(deux, /^<!-- merge-train -->/);
});

test("écritures : mise à jour de branche et commentaire, rien d'autre", () => {
  assert.ok(writeAllowed("PUT", "repos/o/r/pulls/7/update-branch"));
  assert.ok(writeAllowed("POST", "repos/o/r/issues/7/comments"));
  assert.ok(writeAllowed("PATCH", "repos/o/r/issues/comments/7"));
  for (const [m, p] of [
    ["PUT", "repos/o/r/pulls/7/merge"], ["POST", "repos/o/r/pulls/7/reviews"], ["POST", "graphql"], ["PATCH", "repos/o/r/pulls/7"],
    ["POST", "repos/o/r/merges"], ["PUT", "repos/o/r/branches/main/protection"], ["POST", "repos/o/r/pulls/7/update-branch/../merge"],
  ]) assert.equal(writeAllowed(m, p), false, `${m} ${p}`);
  const source = readFileSync(join(ROOT, "scripts/ci/merge-train.mjs"), "utf8");
  assert.doesNotMatch(source, /pr merge|--auto|enablePullRequestAutoMerge|mergePullRequest|addPullRequestReview|pr review/);
  assert.throws(() => createGitHub({ repo: "o/r", bot: "b" }).updateBranch(7, HEAD), /écriture refusée/);
});

// ─── Le train de bout en bout, sur des PR factices ───
// GitHub simulé : la mise à jour fait une vraie fusion Git ; la fusion n'a lieu que si la PR est à
// jour, armée et verte. Le circuit et l'armement suivent la règle du workflow (accord relu par tête).
function githubSimule(d) {
  const { g } = d;
  const prs = new Map();
  const commentaires = new Map();
  const journal = [];
  let run = 0;
  let id = 0;
  const pr = (n) => prs.get(n);
  const accord = (p) => ownerApproval({ reviews: p.reviews, head: p.headSha, owner: OWNER, carry: (a, b) => carriedApproval(d.git, a, b, g("rev-parse", "main")) });
  const sim = {
    prs, commentaires, journal, accord,
    ouvrir(number, branche, over = {}) {
      prs.set(number, { number, branche, draft: false, base: "main", sameRepo: true, open: true, circuit: "eleve", reviews: [], runs: [], headDate: ilYA(0), armedAt: null, headSha: g("rev-parse", branche), ...over });
    },
    approuver(number, minutes) { pr(number).reviews.push({ ...review("APPROVED", pr(number).headSha), submitted_at: ilYA(minutes) }); },
    /** Contrôles et circuit rendus sur la tête, puis fusion par GitHub si tout le permet. */
    controles(number) {
      const p = pr(number);
      const ok = accord(p).valid;
      p.armedAt = ok && !p.draft ? ilYA(0) : null;
      p.runs = [["🧪 Backend Tests", "success"], ["🚦 Circuit de fusion", ok ? "success" : "failure"]]
        .map(([name, conclusion]) => ({ id: ++run, name, conclusion, status: "completed", app: { id: 1 } }));
      const aJour = d.git.isAncestor(g("rev-parse", "main"), p.headSha);
      if (!p.armedAt || !aJour) return false;
      g("switch", "-q", "main");
      g("merge", "-q", "--squash", p.branche);
      g("commit", "-q", "-m", `PR ${number}`);
      Object.assign(p, { open: false, mergedSha: p.headSha });
      journal.push(`fusion #${number}`);
      return true;
    },
    openPulls: () => [...prs.values()].filter((p) => p.open).map((p) => ({ ...p, reviewed: p.reviews.length > 0 })),
    pull: (n) => ({ ...pr(n) }),
    reviews: (n) => pr(n).reviews,
    circuit: (n) => pr(n).circuit,
    requiredChecks: () => [{ context: "🧪 Backend Tests", app_id: 1 }, { context: "🚦 Circuit de fusion", app_id: 1 }],
    checkRuns: (sha, n) => { assert.equal(pr(n).headSha, sha); return pr(n).runs; },
    /** Sur main : verdict par commit, absent si rien n'a tourné. */
    surMain: new Map(),
    runsDuControle(sha, nom) {
      const conclusion = sim.surMain.get(sha);
      return conclusion ? [{ id: 1, name: nom, status: "completed", conclusion, app: { id: 1 }, html_url: `https://example.test/main/${sha}` }] : [];
    },
    departement: () => ({ numero: 21, preuve: "cité par la PR" }),
    mergedSince: () => [...prs.values()].filter((p) => p.mergedSha).map((p) => p.number),
    comment: (n) => commentaires.get(n) ?? null,
    createComment(n, body) { assert.ok(!commentaires.has(n), "un seul commentaire par PR"); commentaires.set(n, { id: ++id, n, body }); },
    editComment(cid, body) { [...commentaires.values()].find((c) => c.id === cid).body = body; },
    updateBranch(n, head) {
      const p = pr(n);
      assert.equal(p.headSha, head, "tête attendue");
      g("switch", "-q", p.branche);
      g("merge", "-q", "--no-ff", "-m", "maj", "main");
      p.headSha = g("rev-parse", "HEAD");
      p.runs = [];
      journal.push(`mise à jour #${n}`);
    },
    async passage(now = T0, suivi = false) {
      const r = gather({ api: sim, git: d.git, fetch: () => g("rev-parse", "main"), owner: OWNER, now, suivi });
      const e = await execute(r, { api: sim, nowIso: () => new Date(now).toISOString(), sleep: async () => {}, log: () => {} });
      assert.deepEqual(e.erreurs, []);
      return { plan: r, updated: e.updated };
    },
  };
  return sim;
}

test("bout en bout : deux PR approuvées, une en conflit, une modifiée après l'accord, un brouillon", async (t) => {
  const d = depot(t);
  const branche = (nom, fichiers) => { d.g("switch", "-q", "-C", nom, "main"); return d.commit(fichiers); };
  const gh = githubSimule(d);
  branche("conflit", { "autre.txt": "PR\n" });
  branche("une", { "un.txt": "1\n" });
  branche("deux", { "deux.txt": "2\n" });
  branche("modifiee", { "mod.txt": "1\n" });
  branche("brouillon", { "br.txt": "1\n" });
  for (const [n, b] of [[10, "conflit"], [11, "une"], [12, "deux"], [13, "modifiee"], [14, "brouillon"]]) gh.ouvrir(n, b, { draft: n === 14, headDate: ilYA(0) });
  for (const [n, min] of [[10, 50], [11, 40], [12, 30], [13, 45], [14, 55]]) gh.approuver(n, min);
  // main avance : toutes les PR sont en retard. #13 reçoit un commit après l'accord.
  d.surMain({ "autre.txt": "main\n" });
  d.g("switch", "-q", "modifiee");
  gh.prs.get(13).headSha = d.commit({ "mod.txt": "autre chose\n" });
  const brouillon = gh.prs.get(14).headSha;
  for (const n of [10, 11, 12, 13]) assert.equal(gh.controles(n), false);
  assert.equal(gh.prs.get(13).armedAt, null, "jamais armée après modification");

  // Passage 1 : #10 sort (conflit), #13 perd l'accord, #11 est mise à jour. Rien d'autre.
  assert.equal((await gh.passage()).updated, 11);
  assert.match(gh.commentaires.get(10).body, /sortie du train[\s\S]*conflit avec main/);
  assert.match(gh.commentaires.get(13).body, /accord annulé[\s\S]*nouvelle approbation/);
  // Passage 2 pendant les contrôles de #11 : rien d'autre ne bouge, l'accord est dit conservé.
  const p2 = await gh.passage();
  assert.deepEqual([p2.updated, p2.plan.attend.number], [null, 11]);
  assert.match(gh.commentaires.get(11).body, /Accord de l'owner conservé/);
  // Contrôles verts : le circuit arme, GitHub fusionne, main avance ; #12 suit.
  assert.equal(gh.controles(11), true);
  assert.equal((await gh.passage()).updated, 12);
  assert.match(gh.commentaires.get(11).body, /fusionnée/);
  assert.equal(gh.controles(12), true);
  assert.equal((await gh.passage()).updated, null);
  assert.deepEqual(gh.journal, ["mise à jour #11", "fusion #11", "mise à jour #12", "fusion #12"]);
  // Nouvelle approbation sur la tête modifiée : elle reprend le train.
  gh.approuver(13, 1);
  gh.controles(13);
  assert.equal((await gh.passage()).updated, 13);
  assert.equal(gh.controles(13), true);
  assert.equal(gh.prs.get(10).open, true);
  assert.deepEqual([gh.prs.get(14).headSha, gh.commentaires.has(14)], [brouillon, false], "brouillon intact, sans commentaire");
  t.diagnostic(`journal : ${gh.journal.join(" → ")}`);
});

test("bout en bout : un commit poussé sur la tête mise à jour annule l'accord et rien ne fusionne", async (t) => {
  const d = depot(t);
  const gh = githubSimule(d);
  gh.ouvrir(20, "pr");
  gh.approuver(20, 30);
  d.surMain({ "autre.txt": "y\n" });
  gh.controles(20);
  assert.equal((await gh.passage()).updated, 20);
  d.g("switch", "-q", "pr");
  gh.prs.get(20).headSha = d.commit({ "porte.txt": "derrière l'accord\n" });
  assert.equal(gh.controles(20), false);
  assert.equal((await gh.passage()).updated, null);
  assert.match(gh.commentaires.get(20).body, /accord annulé/);
  assert.deepEqual(gh.journal, ["mise à jour #20"]);
});

test("exécution : mise à jour refusée par GitHub → commentaire, PR suivante ; tête déplacée → rien", async () => {
  const dit = [];
  const api = (over) => ({
    comment: () => null, createComment: (n, body) => dit.push([n, body]), pull: () => ({ open: true, draft: false, base: "main", sameRepo: true, headSha: HEAD }), ...over,
  });
  const options = { nowIso: () => "2026-12-12T10:00:00Z", sleep: async () => {}, log: () => {} };
  const file = [{ number: 1, headSha: HEAD }, { number: 2, headSha: HEAD }];
  let tete = HEAD;
  const r = await execute({ messages: [], file }, { ...options, api: api({
    pull: (n) => ({ open: true, draft: false, base: "main", sameRepo: true, headSha: n === 2 ? tete : HEAD }),
    updateBranch: (n) => { if (n === 1) throw new Error("HTTP 403: Resource not accessible by integration"); tete = "b".repeat(40); },
  }) });
  assert.equal(r.updated, 2);
  assert.match(dit[0][1], /GitHub a refusé la mise à jour/);
  for (const change of [{ draft: true }, { headSha: "b".repeat(40) }, { open: false }, { base: "dev" }]) {
    const appels = [];
    const s = await execute({ messages: [], file }, { ...options, api: api({
      pull: () => ({ open: true, draft: false, base: "main", sameRepo: true, headSha: HEAD, ...change }), updateBranch: (n) => appels.push(n),
    }) });
    assert.deepEqual([s.updated, appels], [null, []], JSON.stringify(change));
  }
});

// ─── Train de fusion dans les workflows : accord reporté, puis merge-train.yml ───

test("accord reporté : calculé par le code de la base, avant l'étape d'approbation, une panne vaut refus", () => {
  const ids = circuitJob.steps.map((s) => s.id);
  assert.deepEqual(ids.slice(-5), ["base", "accord", "approval", "arm", "verdict"]);
  const base = stepOf(circuitJob, "base");
  assert.equal(base.if, "needs.classify.outputs.circuit == 'eleve' && github.event.pull_request.base.ref == 'main'");
  assert.deepEqual(base.with, {
    ref: "${{ github.event.pull_request.base.sha }}", "fetch-depth": 0, filter: "blob:none", "persist-credentials": false,
  });
  const accord = stepOf(circuitJob, "accord");
  assert.equal(accord.if, "steps.base.outcome == 'success'");
  assert.equal(accord.run, 'node scripts/ci/merge-train.mjs --accord --pr "$PR" --head "$HEAD_SHA"');
  const relu = stepOf(relais.jobs.decide, "accord");
  assert.equal(relu.if, "steps.circuit.outputs.circuit == 'eleve'");
  assert.equal(relu.run, 'node scripts/ci/merge-train.mjs --accord --pr "$PR" --head "$RUN_HEAD_SHA"');
  for (const s of [base, accord, relu]) assert.equal(s["continue-on-error"], true, s.name);
  for (const s of [stepOf(circuitJob, "approval"), stepOf(relais.jobs.decide, "decide")]) {
    assert.equal(s.env.ACCORD, "${{ steps.accord.outputs.accord }}");
  }
  const relaisIds = relais.jobs.decide.steps.map((s) => s.id).filter(Boolean);
  assert.deepEqual(relaisIds, ["pr", "circuit", "accord", "decide"]);
});

test("accord reporté : seul « true » admet, et seulement en circuit élevé", () => {
  const ancienne = [review("APPROVED", "b".repeat(40))];
  const admis = runCircuit({ circuit: "eleve", reviews: ancienne, accord: "true" });
  assert.deepEqual([admis.result, admis.app, admis.armed], ["success", "success", true]);
  assert.equal(runRelais({ reviews: ancienne, accord: "true" }).action, "armer");
  for (const accord of ["", "false", "True", "1"]) {
    const r = runCircuit({ circuit: "eleve", reviews: ancienne, accord, armed: true });
    assert.deepEqual([r.result, r.armed], ["failure", false], accord);
    assert.equal(runRelais({ reviews: ancienne, accord, pr: pull({ auto_merge: {} }) }).action, "desarmer", accord);
  }
  // Circuit moyen, brouillon ou circuit non calculé : l'accord reporté n'y change rien.
  assert.equal(runCircuit({ circuit: "moyen", verdict: "HOLD", accord: "true" }).result, "failure");
  assert.equal(runCircuit({ classify: "failure", circuit: "eleve", accord: "true" }).result, "failure");
  assert.equal(runCircuit({ circuit: "eleve", accord: "true", draft: "true" }).armed, false);
  assert.equal(runRelais({ accord: "true", circuit: "moyen" }).action, "rien");
  assert.equal(runRelais({ accord: "true", pr: pull({ draft: true }) }).action, "rien");
});

test("de bout en bout : étapes réelles des deux workflows, module réel, dépôt Git réel", (t) => {
  const d = depot(t);
  d.g("remote", "add", "origin", d.dir);
  const juger = (reviews, head) => {
    mkdirSync(join(d.dir, "scripts/ci"), { recursive: true });
    copyFileSync(join(dirname(fileURLToPath(import.meta.url)), "merge-train.mjs"), join(d.dir, "scripts/ci/merge-train.mjs"));
    const tete = pull({ head: { sha: head, repo: { full_name: "o/r" } } });
    const c = runCircuit({ circuit: "eleve", reviews, head, depot: d.dir });
    const r = runRelais({ sha: head, pulls: [tete], pr: tete, reviews, depot: d.dir });
    rmSync(join(d.dir, "scripts"), { recursive: true }); // le module ne doit pas entrer dans un commit de la PR
    return [c.result, c.armed, r.action];
  };
  const accord = review("APPROVED", d.A);
  d.surMain({ "autre.txt": "y\n" });
  const B = d.fusionnerMain();
  assert.deepEqual(juger([accord], B), ["success", true, "armer"], "mise à jour seule");
  // L'owner retire son accord, ou demande des changements, après la mise à jour.
  assert.deepEqual(juger([accord, review("CHANGES_REQUESTED", B)], B), ["failure", false, "rien"], "changements demandés");
  assert.deepEqual(juger([review("DISMISSED", d.A)], B), ["failure", false, "rien"], "accord retiré");
  assert.deepEqual(juger([review("APPROVED", d.A, "quelqu-un-d-autre")], B), ["failure", false, "rien"], "autre compte");
  // Un commit de plus après la mise à jour : nouvel accord nécessaire, et il suffit.
  const C = d.commit({ "b.txt": "ajout\n" });
  assert.deepEqual(juger([accord], C), ["failure", false, "rien"], "commit ajouté");
  assert.deepEqual(juger([accord, review("APPROVED", C)], C), ["success", true, "armer"], "nouvel accord");
});

const train = yaml.load(readFileSync(join(ROOT, ".github/workflows/merge-train.yml"), "utf8"));

test("merge-train.yml : déclencheurs, un passage à la fois, clé dans le seul job d'action", () => {
  assert.deepEqual(train.on, {
    push: { branches: ["main"] },
    workflow_run: { workflows: [workflow.name], types: ["completed"] },
    schedule: [{ cron: "*/15 * * * *" }],
  });
  assert.deepEqual(train.concurrency, { group: "merge-train", "cancel-in-progress": false });
  assert.deepEqual(train.permissions, { contents: "read" });
  const { plan, act } = train.jobs;
  assert.deepEqual(Object.keys(train.jobs), ["plan", "act"]);
  assert.equal(plan.if, undefined); // un run vide prendrait la place d'un passage utile
  assert.equal(plan.environment, undefined);
  assert.deepEqual(plan.permissions, { contents: "read", "pull-requests": "read", checks: "read" });
  assert.equal(act.needs, "plan");
  assert.equal(act.if, "${{ needs.plan.outputs.agir == 'true' && vars.ACTIONS_APP_ID != '' }}");
  assert.equal(act.environment, "app-actions");
  assert.deepEqual(act.permissions, { contents: "read" });
  for (const job of [plan, act]) {
    const [checkout] = job.steps;
    assert.equal(checkout.with.ref, "main");
    assert.equal(checkout.with["persist-credentials"], false);
    assert.notEqual(job.name, circuitJob.name);
  }
  assert.equal(plan.env.OWNER_LOGIN, OWNER);
  assert.equal(stepOf(act, "execute").env.OWNER_LOGIN, OWNER);
  assert.ok(!JSON.stringify(plan).includes("secrets."));
  // Ni approbation, ni armement, ni fusion ; rien du run déclencheur n'est repris.
  const texte = JSON.stringify(train);
  for (const interdit of ["pr merge", "--auto", "gh api", "pr review", "/reviews", "github.event"]) assert.ok(!texte.includes(interdit), interdit);
});

test("merge-train.yml : le plan passe du premier job au second sans être interprété par le shell", (t) => {
  const dir = mkdtempSync(join(tmpdir(), "merge-train-act-"));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  writeFileSync(join(dir, "node"), '#!/usr/bin/env bash\necho "$*" > "$RUNNER_TEMP/appel"\n');
  chmodSync(join(dir, "node"), 0o755);
  const PLAN = JSON.stringify({ messages: [{ texte: "$(touch intrus) `id` \"x\" 'y' %s\\n" }], file: [] });
  const r = runStep(stepOf(train.jobs.act, "execute"), { PATH: `${dir}:${process.env.PATH}`, RUNNER_TEMP: dir, PLAN }, dir, dir);
  assert.equal(r.rc, 0, r.log);
  assert.equal(readFileSync(join(dir, "plan.json"), "utf8"), PLAN);
  assert.equal(readFileSync(join(dir, "appel"), "utf8").trim(), `scripts/ci/merge-train.mjs --execute --plan-file ${join(dir, "plan.json")}`);
});

test("CODEOWNERS : le module qui porte la règle d'accord est une zone de l'owner", () => {
  const zones = parseCodeowners(readFileSync(join(ROOT, ".github/CODEOWNERS"), "utf8"));
  const moyen = [{ glob: "scripts/ci/**", domain: "D12", owner: "x", sourceConfidence: "high", risk: "medium" }];
  for (const f of ["merge-train.mjs", "merge-circuit.mjs"]) {
    assert.equal(classifyCircuit([`scripts/ci/${f}`], moyen, zones).circuit, "eleve", f);
  }
});

const circuitName = "🚦 Circuit de fusion";
const check = (id, conclusion, event = "pull_request_target", workflow = "w1", app = 1) => ({
  id, runNumber: id, name: circuitName, app: { id: app }, workflow, event,
  status: conclusion ? "completed" : "in_progress", conclusion,
});
const gate = (runs, app_id = 1) => requiredState([{ context: circuitName, app_id }], runs).circuit;

test("train : une revue verte ne remplace pas un contrôle initial rouge", () => {
  const target = check(1, "failure");
  const review = check(2, "success", "pull_request_review");
  for (const runs of [[target, review], [review, target]]) {
    assert.equal(gate(runs), "failure");
    assert.equal(gate([...runs, check(3, null)]), "pending");
    assert.equal(gate([...runs, check(3, "success")]), "success");
  }
});

test("train : workflow, application et absence d’identité ne sont pas interchangeables", () => {
  const fail = check(1, "failure");
  const other = check(2, "success", "pull_request_target", "w1", 2);
  assert.equal(gate([fail, check(2, "success", "pull_request_target", "w2")]), "failure");
  assert.equal(gate([fail, other], null), "failure");
  assert.equal(gate([other]), "pending");
  assert.equal(gate([check(1, "failure", null, null), check(2, "success", null, null)]), "failure");
  assert.equal(gate([fail, check(3, "success"), check(2, "failure")]), "success");
});

test("train : le circuit exige un succès explicite, les autres gardes acceptent skipped et neutral", () => {
  for (const state of ["skipped", "neutral", "inconnu", "stale", "cancelled"]) {
    assert.equal(gate([check(1, state)]), "failure");
    const result = requiredState([{ context: "test" }], [{ ...check(1, state), name: "test" }]);
    assert.deepEqual(result.failed, ["skipped", "neutral"].includes(state) ? [] : ["test"]);
  }
  assert.equal(gate([check(1, null), check(2, "success", "pull_request_review")]), "pending");
});

test("train : un statut classique ne remplace pas un contrôle ni une application imposée", () => {
  const status = { name: "test", status: "completed", conclusion: "failure", classic: true };
  const run = { ...check(5, "success"), name: "test" };
  const state = (app_id, entries) => requiredState([{ context: "test", app_id }], entries);
  assert.deepEqual(state(null, [status, run]).failed, ["test"]);
  assert.deepEqual(state(1, [status, run]).failed, []);
  assert.deepEqual(state(1, [status]).missing, ["test"]);
  assert.deepEqual(state(null, [{ ...status, status: "pending" }, run]).missing, ["test"]);
  assert.equal(gate([{ ...status, name: circuitName, conclusion: "success" }], null), "pending");
});

test("train : lecture GitHub liée au commit et à toutes les pages de contrôles", () => {
  const a = { __typename: "CheckRun", name: circuitName, databaseId: 101, status: "COMPLETED",
    conclusion: "FAILURE", checkSuite: { matchingPullRequests: linkTo(1), app: { databaseId: 1 },
      workflowRun: { event: "pull_request_target", runNumber: 7, workflow: { id: "W" } } } };
  const b = { ...a, databaseId: 102, conclusion: "SUCCESS",
    checkSuite: { ...a.checkSuite, workflowRun: { ...a.checkSuite.workflowRun, event: "pull_request_review" } } };
  const page = (nodes, hasNextPage, totalCount = 2, oid = HEAD) => ({ data: { repository: { object: {
    oid, associatedPullRequests: linkTo(1), statusCheckRollup: { contexts: { nodes, totalCount, pageInfo: { hasNextPage, endCursor: "end" } } },
  } } } });
  const read = pages => readChecks(HEAD, pages, 1);
  const first = page([a], true);
  const last = page([b], false);
  assert.equal(gate(read([first, last])), "failure");
  const green = { ...a, databaseId: 103, conclusion: "SUCCESS" };
  assert.equal(gate(read([first, page([green], false)])), "failure");
  // Même avec des contrôles verts, errors rend la réponse inexploitable.
  for (const errors of [{ message: "partial" }, [], null]) {
    assert.throws(() => read([{ ...page([green, b], false), errors }]));
  }
  const later = { ...green, checkSuite: { ...a.checkSuite,
    workflowRun: { ...a.checkSuite.workflowRun, runNumber: 8 } } };
  assert.equal(gate(read([page([a, later], false)])), "success");
  for (const position of [0, 1]) {
    const pages = [page([a], true), page([later], false)];
    pages[position].data.repository.object.associatedPullRequests = linkTo(2);
    assert.equal(gate(read(pages)), "failure");
  }
  const status = { __typename: "StatusContext", context: circuitName, state: "ERROR" };
  const both = read([page([status, b], false)]);
  assert.equal(gate(both, null), "failure");
  assert.equal(gate(both, 1), "success");
  assert.deepEqual(read([{ data: { repository: { object: { oid: HEAD, statusCheckRollup: null } } } }]), []);
  for (const bad of [[], [first], [last], [first, page([a], false)], [first, page([b], false, 3)],
    [page([a, b], false, 2, "0".repeat(40))], [page([null, b], false)],
    [page([{}, b], false)], [{ ...page([a, b], false), errors: [{ message: "partial" }] }]]) {
    assert.throws(() => read(bad));
  }
});

test("train : vraie requête GraphQL de contrôles, SHA, pagination et identité de la source", async (t) => {
  const dir = mkdtempSync(join(tmpdir(), "train-checks-"));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const gh = join(dir, "gh");
  const response = JSON.stringify([{ data: { repository: { object: { oid: HEAD, statusCheckRollup: null } } } }]);
  writeFileSync(gh, '#!/bin/sh\nprintf "%s\\0" "$@" > "$0.args"\necho \'' + response + "'\n");
  chmodSync(gh, 0o755);
  const previous = process.env.PATH;
  try {
    process.env.PATH = dir + ":" + previous;
    const api = createGitHub({ repo: "o/r", bot: "b" });
    assert.throws(() => api.checkRuns("main"));
    assert.deepEqual(api.checkRuns(HEAD, 1), []);
  } finally {
    process.env.PATH = previous;
  }
  const args = readFileSync(gh + ".args", "utf8").split("\0");
  assert.deepEqual(args.slice(0, 4), ["api", "graphql", "--paginate", "--slurp"]);
  for (const field of ["repoOwner=o", "name=r", "sha=" + HEAD]) assert.ok(args.includes(field));
  const query = args.find((arg) => arg.startsWith("query=")).slice(6);
  const { format } = createRequire(import.meta.url)("prettier");
  const parse = (text) => format(text, { parser: "graphql" });
  const parsed = await parse(query);
  assert.match(parsed, /object\(oid:\s*\$sha\)/);
  assert.match(parsed, /after:\s*\$endCursor/);
  assert.match(parsed, /pageInfo\s*\{\s*hasNextPage\s+endCursor\s*\}/);
  assert.match(parsed, /workflowRun\s*\{\s*event\s+runNumber\s+workflow\s*\{\s*id/);
  for (const source of ["associatedPullRequests", "matchingPullRequests"])
    assert.match(parsed, new RegExp(source + String.raw`\(first:\s*1\)\s*\{\s*totalCount\s+nodes\s*\{\s*number`));
  assert.match(parsed, /on StatusContext\b/);
  await assert.rejects(parse(query + "}"), SyntaxError);
  await assert.rejects(parse(query.trimEnd().slice(0, -1)), SyntaxError);
});

test("train : deux tâches homonymes de la même exécution restent visibles", () => {
  for (const [state, expected] of [["failure", "failure"], [null, "pending"]]) {
    const first = check(10, state);
    const second = { ...check(11, "success"), runNumber: 10 };
    for (const runs of [[first, second], [second, first]]) {
      assert.equal(gate(runs), expected);
      const ordinary = requiredState([{ context: "tests" }], runs.map(r => ({ ...r, name: "tests" })));
      assert.deepEqual(ordinary[expected === "failure" ? "failed" : "missing"], ["tests"]);
      const next = check(12, "success");
      for (const all of [[...runs, next], [next, ...runs]]) {
        assert.equal(gate(all), expected);
        const results = requiredState([{ context: "tests" }], all.map(r => ({ ...r, name: "tests" })));
        assert.deepEqual(results[expected === "failure" ? "failed" : "missing"], ["tests"]);
      }
    }
  }
});

test("train : une relance tardive ne supplante pas une exécution plus récente", () => {
  const late = { ...check(20, "success"), runNumber: 5 };
  const recent = check(10, "failure");
  for (const runs of [[recent, late], [late, recent]]) {
    assert.equal(gate(runs), "failure");
    assert.equal(gate([...runs, check(15, "success")]), "success");
    assert.equal(gate([...runs, check(15, "success"), { ...late, id: 21, conclusion: "failure" }]), "failure");
  }
});

test("train : aucun remplacement si le numéro de l’exécution est absent ou invalide", () => {
  for (const runNumber of [undefined, 0, -1, "1", 1.1, Number.MAX_SAFE_INTEGER + 1]) {
    const fail = check(1, "failure");
    const ok = check(2, "success");
    assert.equal(gate([{ ...fail, runNumber }, ok]), "failure");
    assert.equal(gate([fail, { ...ok, runNumber }]), "failure");
  }
});

test("train : les homonymes ne rendent ambiguë que leur propre source", () => {
  const fail = check(1, "failure");
  const good = check(2, "success");
  const twin = { ...check(3, "success"), runNumber: 2 };
  assert.equal(gate([fail, good, twin]), "failure");
  assert.equal(gate([good, twin, check(4, "success")]), "success");
  for (const source of [{ workflow: "autre" }, { event: "autre" }, { app: { id: 2 } }, { name: "autre" }]) {
    assert.equal(gate([fail, good, { ...twin, ...source }]), "success");
  }
});

const linkTo = (number) => ({ totalCount: 1, nodes: [{ number }] });
const checkPage = (nodes, pr = 1) => ({ data: { repository: { object: {
  oid: HEAD, associatedPullRequests: linkTo(pr),
  statusCheckRollup: { contexts: { nodes, totalCount: nodes.length, pageInfo: { hasNextPage: false } } },
} } } });
const taskFor = (pr, databaseId, conclusion) => ({
  __typename: "CheckRun", databaseId, name: circuitName, status: "COMPLETED", conclusion,
  checkSuite: { app: { databaseId: 1 }, matchingPullRequests: linkTo(pr),
    workflowRun: { event: "pull_request", runNumber: databaseId, workflow: { id: "W" } } },
});

test("train : un autre numéro de PR ne peut remplacer un échec sur le même commit", () => {
  const a = taskFor(1, 101, "FAILURE");
  const b = taskFor(2, 102, "SUCCESS");
  for (const nodes of [[a, b], [b, a]]) {
    assert.equal(gate(readChecks(HEAD, [checkPage(nodes)], 1)), "failure");
    assert.equal(gate(readChecks(HEAD, [checkPage(nodes, 2)], 2)), "failure");
  }
  assert.equal(gate(readChecks(HEAD, [checkPage([a, taskFor(1, 102, "SUCCESS")])], 1)), "success");
});

test("train : association unique exigée sur la suite et le commit, avec ou sans workflow", () => {
  for (const workflow of [true, false]) {
    for (const link of [undefined, null, {}, linkTo(2), linkTo("1"), { totalCount: 2, nodes: [{ number: 1 }] },
      { totalCount: 1, nodes: [{ number: 1 }, { number: 1 }] }]) {
      for (const side of ["suite", "commit"]) {
        const a = taskFor(1, 101, "SUCCESS");
        const page = checkPage([a]);
        if (!workflow) delete a.checkSuite.workflowRun;
        if (side === "suite") a.checkSuite.matchingPullRequests = link;
        else page.data.repository.object.associatedPullRequests = link;
        assert.equal(gate(readChecks(HEAD, [page], 1)), "pending");
        a.conclusion = "FAILURE";
        assert.equal(gate(readChecks(HEAD, [page], 1)), "failure");
      }
    }
  }
  for (const number of [undefined, -1, 0, "1", 1.2]) assert.throws(() => readChecks(HEAD, [checkPage([])], number));
});

test("train : un statut classique sur une tête partagée ne valide pas une obligation", () => {
  const a = { __typename: "StatusContext", context: "test", state: "SUCCESS" };
  const state = () => requiredState([{ context: "test" }], readChecks(HEAD, [checkPage([a], 2)], 1));
  assert.deepEqual(state().missing, ["test"]);
  a.state = "ERROR";
  assert.deepEqual(state().failed, ["test"]);
});

test("train : deux PR ouvertes sur une tête commune restent hors de la file, même avec une page ambiguë", () => {
  const prs = [1, 2, 3].map(number => ({ number, base: "main", sameRepo: true, armedAt: new Date(T0).toISOString(),
    headSha: number === 3 ? "b".repeat(40) : "a".repeat(40) }));
  const api = { openPulls: () => prs, requiredChecks: () => [{ context: circuitName }], circuit: () => "moyen",
    checkRuns: (sha, number) => {
      assert.equal(number, 3);
      assert.equal(sha, "b".repeat(40));
      return [check(3, "success")];
    }, comment: n => { assert.equal(n, 3); return null; }, mergedSince: () => [] };
  const plan = () => gather({ api, git: { isAncestor: () => false, mergeTree: () => HEAD },
    fetch: () => HEAD, owner: OWNER, now: T0 });
  for (const draft of [false, true]) {
    prs[1].draft = draft;
    assert.deepEqual(plan().file.map(p => p.number), [3]);
    prs.reverse();
    assert.deepEqual(plan().file.map(p => p.number), [3]);
    prs.reverse();
  }
});

test("train : une tâche active ne disparaît pas devant un succès ultérieur de sa source", () => {
  for (const status of ["queued", "in_progress", "waiting", "requested", "pending"]) {
    const active = { ...check(10, null), status };
    const green = check(11, "success");
    for (const runs of [[active, green], [green, active]]) {
      assert.equal(gate(runs), "pending");
      assert.deepEqual(requiredState([{ context: "test" }],
        runs.map(r => ({ ...r, name: "test" }))).missing, ["test"]);
      assert.equal(gate([...runs, check(12, "failure")]), "failure");
    }
  }
  assert.equal(gate([check(10, "failure"), check(11, "success")]), "success");
});

const guard = (runs) => requiredState([{ context: "test", app_id: 1 }],
  runs.map(run => ({ ...run, name: "test" })));
for (const state of ["skipped", "neutral"]) {
  for (const reverse of [false, true]) {
    test(`train : ${state} ne résout pas un échec antérieur (ordre inverse ${reverse})`, () => {
      const read = (...runs) => guard(reverse ? runs.reverse() : runs);
      const failure = check(2, "failure");
      const ignored = check(3, state);
      assert.deepEqual(read(ignored).failed, []);
      assert.deepEqual(read(failure, ignored).failed, ["test"]);
      assert.deepEqual(read(check(1, "success"), failure, ignored).failed, ["test"]);
      assert.deepEqual(read(failure, ignored, check(4, "success", "pull_request_review")).failed, ["test"]);
      assert.deepEqual(read(failure, ignored, check(4, "success")).failed, []);
      assert.deepEqual(read(failure, check(3, "success"), check(4, state)).failed, []);
    });
  }
}

// ─── Mandat KC : défaut venu de main, reprise unique, PR bloquée signalée ───

const TEST_REQUIS = "🧪 Backend Tests";
const surMain = (etat, nouveau = true, at = ilYA(10)) => ({
  nom: TEST_REQUIS, url: "https://example.test/journal", at: ilYA(60), main: { etat, sha: etat === "inconnu" ? null : "c".repeat(40), url: null, at, nouveau },
});
const rouge = (number, over = {}) => candidate(number, {
  checks: { failed: [TEST_REQUIS], missing: [], circuit: "success" }, propre: "d".repeat(40), relancee: false, controles: [surMain("vert")], ...over,
});

test("défaut venu de main : la PR est mise à jour au lieu de sortir, à son rang", () => {
  const r = plan(candidate(1, { approval: { valid: true, at: ilYA(300) } }), rouge(2));
  assert.deepEqual([r.file.map((p) => [p.number, p.relance ?? null]), r.sorties], [[[1, null], [2, "d".repeat(40)]], []]);
});

test("défaut venu de main : dans tout autre cas, la PR sort comme avant", () => {
  const cas = {
    "déjà reprise": { relancee: true },
    "contenu illisible": { relancee: true, propre: null },
    "à jour avec main": { behind: false },
    "main rouge": { controles: [surMain("rouge")] },
    "main inconnu": { controles: [surMain("inconnu")] },
    "vert de main déjà dans la PR": { controles: [surMain("vert", false)] },
    "un contrôle sur deux seulement": { checks: { failed: [TEST_REQUIS, "⬣ ESLint"], missing: [], circuit: "success" }, controles: [surMain("vert"), surMain("rouge")] },
    "diagnostic absent": { controles: undefined, relancee: undefined },
  };
  for (const [nom, over] of Object.entries(cas)) {
    const r = plan(rouge(1, over));
    assert.deepEqual([r.file, r.sorties.map((p) => p.motif)], [[], ["controles"]], nom);
  }
  assert.deepEqual(plan(rouge(1, { conflict: true })).sorties.map((p) => p.motif), ["conflit"]);
  // Sans accord valable, rien : la reprise n'ouvre aucun droit.
  const sans = plan(rouge(1, { approval: { valid: false, cancelled: false } }), rouge(2, { circuit: "moyen", approval: null }));
  assert.deepEqual([sans.file, sans.sorties], [[], []]);
});

test("état sur main : dernier verdict net, de la bonne App ; un run en cours ou annulé ne dit rien", () => {
  const controle = { context: "A", app_id: 1 };
  const run = (conclusion, over = {}) => ({ name: "A", app: { id: 1 }, status: conclusion ? "completed" : "in_progress", conclusion, html_url: "u", completed_at: "d", ...over });
  const lire = (parCommit, connus = []) => controleSurMain({ controle, commits: Object.keys(parCommit), runsDe: (sha) => parCommit[sha], contenu: (sha) => connus.includes(sha) });
  assert.deepEqual(lire({ m3: [run(null)], m2: [run("cancelled")], m1: [run("success")] }), { etat: "vert", sha: "m1", url: "u", at: "d", nouveau: true });
  assert.equal(lire({ m2: [run("success")], m1: [run("failure")] }, ["m2"]).nouveau, false);
  assert.deepEqual([lire({ m2: [run("failure")], m1: [run("success")] }).etat, lire({ m1: [run("success"), run("failure")] }).etat], ["rouge", "rouge"]);
  assert.equal(lire({ m2: [run("success"), run(null)], m1: [run("failure")] }).etat, "rouge");
  for (const rien of [[], [run("skipped")], [run("success", { app: { id: 2 } })], [run("success", { name: "B" })]]) assert.equal(lire({ m1: rien }).etat, "inconnu");
});

test("message de sortie : dit d'où vient l'échec, qui agit, et où lire le journal", () => {
  const dire = (over) => trainMessage("sortie", { ...rouge(1, over), motif: "controles", detail: TEST_REQUIS });
  const main = dire({ controles: [surMain("rouge")] });
  assert.match(main.texte, /\[🧪 Backend Tests\]\(https:\/\/example\.test\/journal\).*échoue aussi sur main.*vient de main.*mettra la PR à jour seul/);
  assert.match(dire({ controles: [surMain("rouge")], relancee: true }).texte, /déjà repris ce contenu une fois/);
  const pr = dire({ controles: [surMain("vert", false)] });
  assert.match(pr.texte, /vert sur main.*à chercher dans la PR.*nouvelle approbation de l'owner/);
  assert.match(dire({ controles: [surMain("inconnu")] }).texte, /non établi.*Geste attendu/);
  // Cas réel #2346 : le vert de main datait d'avant l'avis de sécurité, il n'accuse pas la PR.
  const ancien = dire({ controles: [surMain("vert", false, ilYA(2 * 24 * 60))] });
  assert.match(ancien.texte, /Rien ne dit encore.*relancer ce contrôle sur main/);
  assert.equal(dire({ controles: [surMain("vert", false, null)] }).cle, ancien.cle, "date absente : pas d'accusation");
  // La cause change : l'étape est réécrite. Même cause : rien n'est ajouté.
  assert.notEqual(main.cle, pr.cle);
  assert.equal(renderComment(main, renderComment(main, null, ilYA(0)), ilYA(0)), null);
});

test("de bout en bout : main casse puis guérit ; une seule reprise par contenu, l'accord reste celui de l'owner", async (t) => {
  const d = depot(t);
  const gh = githubSimule(d);
  d.g("switch", "-q", "main");
  d.g("switch", "-q", "-c", "une");
  const A = d.commit({ "un.txt": "1\n" });
  gh.ouvrir(21, "une");
  gh.approuver(21, 30);
  const echouer = () => { gh.prs.get(21).runs = [["🧪 Backend Tests", "failure"], ["🚦 Circuit de fusion", "success"]]
    .map(([name, conclusion], i) => ({ id: i + 1, name, conclusion, status: "completed", app: { id: 1 }, url: "https://example.test/pr" })); };
  echouer();
  gh.surMain.set(d.surMain({ "autre.txt": "casse\n" }), "failure");
  // main échoue aussi : sortie, cause dite, rien n'est mis à jour.
  const p1 = await gh.passage();
  assert.deepEqual([p1.updated, p1.plan.sorties], [null, undefined]);
  assert.match(gh.commentaires.get(21).body, /example\.test\/pr[\s\S]*vient de main/);
  // main est corrigé : reprise, notée dans le commentaire.
  const vert = d.surMain({ "autre.txt": "corrige\n" });
  gh.surMain.set(vert, "success");
  assert.equal((await gh.passage()).updated, 21);
  assert.match(gh.commentaires.get(21).body, new RegExp(`merge-train:relances=${A} -->`));
  assert.equal(gh.accord(gh.prs.get(21)).mode, "empreinte", "accord reporté par la règle existante");
  assert.equal(contenuPropre(d.git, gh.prs.get(21).headSha, d.g("rev-parse", "main")), A);
  // Toujours rouge, main avance encore : pas de seconde reprise du même contenu.
  echouer();
  gh.surMain.set(d.surMain({ "autre.txt": "suite\n" }), "success");
  assert.equal((await gh.passage()).updated, null);
  assert.match(gh.commentaires.get(21).body, /n'a pas suffi/);
  assert.match(gh.commentaires.get(21).body, new RegExp(`relances=${A}`));
  // Un commit de l'auteur perd l'accord ; approuvé de nouveau, il a droit à sa reprise.
  d.g("switch", "-q", "une");
  gh.prs.get(21).headSha = d.commit({ "un.txt": "2\n" });
  echouer();
  assert.equal((await gh.passage()).updated, null);
  gh.approuver(21, 1);
  assert.equal((await gh.passage()).updated, 21);
  assert.deepEqual(gh.journal, ["mise à jour #21", "mise à jour #21"]);
});

test("reprise : sans trace écrite, aucune mise à jour", async () => {
  const p = { ...rouge(1), relance: "d".repeat(40) };
  let maj = 0; // compté : une assertion levée dans updateBranch serait prise pour un refus de GitHub
  const api = { comment: () => null, createComment() { throw new Error("403"); }, pull: () => ({ ...p, open: true, headSha: maj ? "e".repeat(40) : p.headSha }), updateBranch() { maj += 1; } };
  const r = await execute({ messages: [], file: [p] }, { api, nowIso: () => ilYA(0), sleep: async () => {}, log: () => {} });
  assert.deepEqual([r.updated, maj], [null, 0]);
  assert.match(r.erreurs[0], /commentaire non écrit : 403/);
});

test("sortie depuis plus de 24 h : relevée avec sa date d'origine, pas avant, ni après un retour dans le train", async (t) => {
  const d = depot(t);
  const gh = githubSimule(d);
  const H = 3_600_000;
  d.g("switch", "-q", "main");
  d.g("switch", "-q", "-c", "une");
  d.commit({ "autre.txt": "PR\n" });
  gh.ouvrir(31, "une");
  gh.approuver(31, 30);
  d.surMain({ "autre.txt": "main\n" });
  assert.deepEqual((await gh.passage(T0, true)).plan.bloquees, []); // sortie au premier passage (conflit)
  assert.deepEqual((await gh.passage(T0 + 23 * H, true)).plan.bloquees, []);
  const [b] = (await gh.passage(T0 + 24 * H, true)).plan.bloquees;
  assert.deepEqual([b.number, b.depuis, b.departement.numero], [31, "2026-12-12T12:00:00Z", 21]);
  assert.match(b.texte, /^Sortie du train sur .*conflit avec main/);
  assert.deepEqual((await gh.passage(T0 + 24 * H)).plan.bloquees, [], "fin d'un circuit : pas de relevé");
  // Accord annulé par un nouveau contenu : la PR attend l'owner, elle n'est plus sortie du train.
  d.g("switch", "-q", "une");
  gh.prs.get(31).headSha = d.commit({ "un.txt": "1\n" });
  assert.deepEqual((await gh.passage(T0 + 25 * H, true)).plan.bloquees, []);
});

test("sortie depuis plus de 24 h : une nouvelle tête pas encore rejugée n'est pas relevée", async (t) => {
  const d = depot(t);
  const gh = githubSimule(d);
  const H = 3_600_000;
  d.g("switch", "-q", "main");
  d.g("switch", "-q", "-c", "une");
  d.commit({ "autre.txt": "PR\n" });
  gh.ouvrir(32, "une", { circuit: "faible", armedAt: ilYA(30) });
  d.surMain({ "autre.txt": "main\n" });
  await gh.passage(T0, true);
  // GitHub désarme : même tête, le motif écrit vaut toujours.
  gh.prs.get(32).armedAt = null;
  assert.deepEqual((await gh.passage(T0 + 24 * H, true)).plan.bloquees.map((b) => b.number), [32]);
  d.g("switch", "-q", "une");
  gh.prs.get(32).headSha = d.commit({ "un.txt": "1\n" });
  assert.deepEqual((await gh.passage(T0 + 25 * H, true)).plan.bloquees, []);
});

test("sortie en cours : première des sorties consécutives ; une autre étape remet à zéro", () => {
  const etape = (body, etat, over, quand) => renderComment(trainMessage(etat, { ...rouge(1), motif: "conflit", detail: "", newHead: HEAD, ...over }), body, quand);
  const un = etape(null, "sortie", {}, "2026-12-01T08:00:00Z");
  const deux = etape(un, "sortie", { motif: "controles", controles: [surMain("rouge")] }, "2026-12-02T09:30:00Z");
  assert.equal(sortieEnCours(deux).depuis, "2026-12-01T08:00:00Z");
  assert.match(sortieEnCours(deux).texte, /échoue aussi sur main/);
  const repris = etape(deux, "maj", {}, "2026-12-02T10:00:00Z");
  assert.deepEqual([sortieEnCours(repris), sortieEnCours(null)], [null, null]);
  assert.equal(sortieEnCours(etape(repris, "sortie", {}, "2026-12-03T10:00:00Z")).depuis, "2026-12-03T10:00:00Z");
});

const bloquee = (number, over = {}) => ({ number, depuis: "2026-12-11T10:00:00Z", texte: "Sortie du train sur `aaaaaaaa` : motif.", departement: { numero: 21, preuve: "cité par la PR" }, ...over });
function issuesSimulees(prs) {
  const issues = [];
  const ecrits = [];
  const api = {
    issues: () => issues.map((i) => ({ ...i })), labels: () => ["bug", "dept:21-runtime", "dept:02-governance"], pull: (n) => prs[n],
    createIssue(i) { ecrits.push("créée"); issues.push({ number: 900 + issues.length, pr: Number(/pr=(\d+)/.exec(i.body)[1]), open: true, ...i }); },
    editIssue(n, c) { ecrits.push(c.state ?? "réécrite"); const i = issues.find((x) => x.number === n); Object.assign(i, c, c.state ? { open: c.state === "open" } : {}); },
  };
  return { issues, ecrits, passer: (...bloquees) => suivreIssues({ bloquees }, { api, log: () => {} }) };
}

test("issue : une seule par PR, label du département, réécrite seulement s'il y a du nouveau", () => {
  const s = issuesSimulees({ 41: { open: true } });
  for (let i = 0; i < 3; i += 1) assert.deepEqual(s.passer(bloquee(41)).erreurs, []);
  assert.deepEqual([s.ecrits, s.issues[0].labels], [["créée"], ["dept:21-runtime"]]);
  assert.match(s.issues[0].body, /PR #41 est hors du train de fusion depuis le 2026-12-11 10:00 UTC[\s\S]*Motif, journal et geste attendu : Sortie/);
  assert.ok(!/@/.test(s.issues[0].body), "aucune mention");
  s.passer(bloquee(41, { texte: "Sortie du train sur `bbbbbbbb` : autre motif." }));
  assert.deepEqual([s.ecrits, s.issues.length], [["créée", "réécrite"], 1]);
  // Fermée à la main : elle ne rouvre que sur un motif nouveau.
  Object.assign(s.issues[0], { open: false });
  s.passer(bloquee(41, { texte: "Sortie du train sur `bbbbbbbb` : autre motif." }));
  assert.equal(s.issues[0].open, false);
  s.passer(bloquee(41));
  assert.deepEqual([s.issues[0].open, s.issues.length], [true, 1]);
  // Label introuvable : jamais créé, dit dans l'issue.
  assert.match(corpsIssue(bloquee(1, { departement: { numero: 9, preuve: "x" } }), undefined), /Département : 9, label introuvable/);
});

test("issue : fermée quand la PR fusionne, laissée ouverte tant que la PR l'est", () => {
  const prs = { 41: { open: true }, 42: { open: true } };
  const s = issuesSimulees(prs);
  s.passer(bloquee(41), bloquee(42));
  s.passer();
  assert.deepEqual(s.issues.map((i) => i.open), [true, true]);
  prs[41] = { open: false, merged: true };
  prs[42] = { open: false, merged: false };
  s.passer(bloquee(41)); // plan calculé juste avant la fusion
  assert.deepEqual(s.issues.map((i) => [i.open, i.state_reason]), [[false, "completed"], [false, "not_planned"]]);
  const avant = s.ecrits.length;
  s.passer();
  assert.equal(s.ecrits.length, avant);
});

test("issue : la panne d'une PR n'empêche pas les autres", () => {
  const s = issuesSimulees({ 42: { open: true } });
  const r = s.passer(bloquee(41), bloquee(42));
  assert.equal(r.erreurs.length, 1);
  assert.deepEqual(s.issues.map((i) => i.pr), [42]);
});

test("département : cité par la PR, sinon module ou fichier de la carte, sinon domaine ; à égalité, le train trie", () => {
  const carte = [
    { business_number: 2, repo_domains: ["D15"] }, { business_number: 12, repo_domains: ["D11", "D13"], functions: [{ covers: [{ module: "suppliers" }], evidence: [{ path: "scripts/x.mjs" }] }] },
    { business_number: 13, repo_domains: ["D11"] }, { business_number: 16, repo_domains: ["D11"] }, { business_number: 21, repo_domains: ["D13"] }, { business_number: 7, repo_domains: ["D3"] },
  ];
  const domaines = { "seo.ts": "D3", "achat.ts": "D11", "infra.yml": "D13" };
  const de = (fichiers, texte = "") => departementDe({ texte, fichiers, ownership: [], carte, trouver: (f) => (domaines[f] ? { domain: domaines[f] } : null) }).numero;
  assert.equal(de(["seo.ts"], "Département porteur : 02 Gouvernance"), 2);
  assert.equal(de(["seo.ts"], "label dept:12-supplier"), 12);
  assert.equal(de(["seo.ts"], "dept:02 puis dept:12"), 7, "deux départements cités : les fichiers décident");
  assert.equal(de(["seo.ts"], "département : 99"), 7, "numéro inconnu");
  assert.deepEqual([de(["backend/src/modules/suppliers/a.ts"]), de(["scripts/x.mjs"]), de(["seo.ts"])], [12, 12, 7]);
  assert.equal(de(["infra.yml"]), 21, "à voix égales, le plus spécialisé");
  assert.deepEqual([de(["achat.ts"]), de(["inconnu"]), de([])], [21, 21, 21]);
  const { preuve } = departementDe({ texte: "", fichiers: ["achat.ts"], ownership: [], carte, trouver: () => ({ domain: "D11" }) });
  assert.match(preuve, /à trier/);
});

test("département : les deux registres réels donnent un département connu et un label de la bonne forme", () => {
  const lire = (f) => yaml.load(readFileSync(join(ROOT, ".spec/00-canon", f), "utf8"));
  const { findOwnershipMatch } = createRequire(import.meta.url)("../registry/check-new-files.js");
  const de = (...fichiers) => departementDe({
    texte: "", fichiers, ownership: lire("repository-registry/ownership.yaml").entries,
    carte: lire("ai-registry/agent-operating-map.yaml").departments, trouver: findOwnershipMatch,
  });
  assert.equal(de("backend/src/modules/suppliers/suppliers.service.ts").numero, 12);
  assert.equal(de("backend/src/modules/seo/seo.module.ts").numero, 7);
});

test("écritures séparées : le train ne touche pas aux issues, le suivi ne touche ni aux branches ni aux commentaires", (t) => {
  const R = "repos/o/r";
  const interditsAuSuivi = [["PUT", `${R}/pulls/7/update-branch`], ["POST", `${R}/issues/7/comments`], ["PATCH", `${R}/issues/comments/7`], ["PATCH", `${R}/pulls/7`], ["POST", `${R}/issues/7/labels`], ["DELETE", `${R}/issues/7`], ["POST", "graphql"]];
  for (const [m, p] of interditsAuSuivi) assert.equal(writeAllowed(m, p, ECRITURES_ISSUES), false, p);
  for (const [m, p] of [["POST", `${R}/issues`], ["PATCH", `${R}/issues/7`]]) {
    assert.deepEqual([writeAllowed(m, p), writeAllowed(m, p, ECRITURES_ISSUES)], [false, true], p);
  }
  // Une PR est aussi une issue pour GitHub : seules les issues du train, lues par l'API, sont modifiables.
  const dir = mkdtempSync(join(tmpdir(), "train-issues-"));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const issue = (number, login, over = {}) => ({ number, state: "open", user: { login }, body: `<!-- merge-train-issue:pr=${number - 800} -->\nx`, ...over });
  const page = [issue(841, "github-actions[bot]"), issue(842, "quelqu-un"), issue(843, "github-actions[bot]", { pull_request: {} }), issue(844, "github-actions[bot]", { body: "autre issue" })];
  writeFileSync(join(dir, "gh"), `#!/bin/sh\necho "$*" >> "$0.appels"\ncat <<'FIN'\n${JSON.stringify([page])}\nFIN\n`);
  chmodSync(join(dir, "gh"), 0o755);
  const previous = process.env.PATH;
  try {
    process.env.PATH = `${dir}:${previous}`;
    const api = createGitHub({ repo: "o/r", bot: "b", readOnly: false, ecritures: ECRITURES_ISSUES });
    assert.throws(() => api.editIssue(841, {}), /n'est pas une issue du train/);
    assert.deepEqual(api.issues().map((i) => [i.number, i.pr]), [[841, 41]]);
    for (const n of [842, 843, 844, 7]) assert.throws(() => api.editIssue(n, {}), /n'est pas une issue du train/);
    assert.throws(() => api.updateBranch(7, HEAD), /refusée/);
    assert.throws(() => createGitHub({ repo: "o/r", bot: "b", readOnly: false }).createIssue({}), /refusée/);
    api.editIssue(841, { state: "closed" });
  } finally {
    process.env.PATH = previous;
  }
  const appels = readFileSync(join(dir, "gh.appels"), "utf8").trim().split("\n");
  assert.equal(appels.filter((a) => /PATCH|POST|PUT/.test(a)).length, 1);
});
