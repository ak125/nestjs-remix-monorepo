import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { chmodSync, copyFileSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { createRequire } from "node:module";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { test } from "node:test";
import { fileURLToPath } from "node:url";
import { bumpUpdateTypes, classifyCircuit, classifyDependabot, parseCodeowners } from "./merge-circuit.mjs";
import {
  carriedApproval, createGit, createGitHub, execute, gather, ownDiffFingerprint, ownerApproval, planTrain, renderComment, requiredState, trainMessage, writeAllowed,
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

// ─── PR Dependabot (décision 332) : seul le motif « non classé » peut descendre au circuit moyen ───
const PR_BOT = { login: "dependabot[bot]", headRepo: "o/r", baseRepo: "o/r", headSha: "c".repeat(40), headRef: "dependabot/npm_and_yarn/x" };
const push = (type, actor = "dependabot[bot]", after = PR_BOT.headSha) => ({ type, actor, after });
const PUSHES = [push("force_push"), push("branch_creation", undefined, "b".repeat(40))];
const bump = (...types) => ({
  login: "dependabot[bot]", committer: "web-flow", verified: true, parents: 1,
  message: `build(deps): Bump x\n\n---\nupdated-dependencies:\n${types
    .map((t, i) => `- dependency-name: "@x/p${i}"\n  dependency-type: direct:production\n${t ? `  update-type: version-update:semver-${t}\n` : ""}`)
    .join("")}...\n\nSigned-off-by: dependabot[bot] <support@github.com>`,
});
const PIN = "backend/content/automecanik-wiki";
const NPM = ["frontend/package.json", "package-lock.json"];
const dependabot = (paths, commits, pr = PR_BOT, pushes = PUSHES) => classifyDependabot(classifyCircuit(paths, entries, codeowners), pr, commits, pushes).circuit;

test("Dependabot : types de montée lus dans le commit, illisible = null", () => {
  assert.deepEqual(bumpUpdateTypes(bump("minor", "patch").message), ["version-update:semver-minor", "version-update:semver-patch"]);
  assert.deepEqual(bumpUpdateTypes(bump("").message), [null]);
  for (const m of ["", "build(deps): Bump x", "---\nupdated-dependencies:\n...\n", "---\nupdated-dependencies:\n- [\n...\n"]) assert.equal(bumpUpdateTypes(m), null, m);
});

test("Dependabot : montée npm mineure ou corrective, et pin du WIKI seul → circuit moyen", () => {
  assert.equal(dependabot(NPM, [bump("minor", "patch")]), "moyen");
  assert.equal(dependabot([PIN], [bump("")]), "moyen");
  const maj = { login: "automecanik-actions[bot]", committer: "web-flow", verified: true, parents: 2, message: "Merge branch 'main'" };
  assert.equal(dependabot(NPM, [bump("patch"), maj]), "moyen", "mise à jour par le train");
});

test("Dependabot : majeure, type illisible, chemin étranger ou zone réservée → circuit élevé", () => {
  for (const types of [["major"], ["patch", "major"], [""]]) assert.equal(dependabot(NPM, [bump(...types)]), "eleve", types.join());
  for (const path of [".github/CODEOWNERS", "scripts/ci/prod-x.sh", "backend/supabase/migrations/a.sql", "backend/src/modules/payments/package.json", "backend/Dockerfile", "x/package.json"]) {
    assert.equal(dependabot([...NPM, path], [bump("patch")]), "eleve", path);
  }
  assert.equal(dependabot([PIN, "docs/a.md"], [bump("")]), "eleve", "le pin du WIKI bouge seul");
  assert.equal(dependabot([], [bump("patch")]), "eleve");
  // Un manifeste npm placé en zone CODEOWNERS ou en risque high y reste.
  for (const code of ["CODEOWNERS_ZONE", "RISK_HIGH"]) {
    const reserve = { circuit: "eleve", reasons: [{ circuit: "eleve", code, path: "package-lock.json" }] };
    assert.deepEqual(classifyDependabot(reserve, PR_BOT, [bump("patch")], PUSHES), reserve, code);
  }
});

test("Dependabot : une poussée étrangère sur la branche, même un squash signé à son nom → circuit élevé", () => {
  const ok = [bump("patch")];
  const main = push("push", "automecanik-actions[bot]");
  assert.equal(dependabot(NPM, ok, PR_BOT, [main, ...PUSHES]), "moyen", "mise à jour par le train");
  for (const pushes of [
    [], // activité illisible ou vide
    [push("pr_merge", "quelqu-un"), ...PUSHES], // squash d'une PR Dependabot dans cette branche
    [push("force_push"), push("push", "quelqu-un"), PUSHES[1]],
    [push("force_push"), push("branch_creation", "quelqu-un")],
    [push("force_push")], // création de la branche non vue
    [push("force_push", undefined, "d".repeat(40)), PUSHES[1]], // la tête de la PR n'est pas la dernière poussée
  ]) {
    assert.equal(dependabot(NPM, ok, PR_BOT, pushes), "eleve", JSON.stringify(pushes));
    assert.equal(dependabot([PIN], ok, PR_BOT, pushes), "eleve");
  }
  // Une branche de même nom, supprimée avant la création de celle-ci, ne compte pas.
  assert.equal(dependabot(NPM, ok, PR_BOT, [...PUSHES, push("branch_deletion", "quelqu-un")]), "moyen");
  assert.equal(dependabot(NPM, ok, { ...PR_BOT, headSha: undefined }, [push("push", undefined, undefined), PUSHES[1]]), "eleve");
});

test("Dependabot : provenance incomplète → le classement par chemin reste", () => {
  const ok = bump("patch");
  const humain = { ...ok, login: "quelqu-un" };
  for (const commits of [[], [humain], [ok, humain], [{ ...ok, verified: false }], [{ ...ok, committer: "dependabot[bot]" }], [ok, { ...humain, parents: 2 }]]) {
    assert.equal(dependabot(NPM, commits), "eleve", JSON.stringify(commits));
    assert.equal(dependabot([PIN], commits), "eleve");
  }
  assert.equal(dependabot(NPM, [ok], { ...PR_BOT, login: "quelqu-un" }), "eleve");
  assert.equal(dependabot(NPM, [ok], { ...PR_BOT, headRepo: "fork/r" }), "eleve");
  assert.equal(dependabot(NPM, [ok], { ...PR_BOT, headRepo: null, baseRepo: null }), "eleve");
});

test("ligne de commande : sans AUTONOMOUS_MERGE_ENABLED=true, une PR Dependabot garde son circuit", () => {
  const dir = mkdtempSync(join(tmpdir(), "merge-circuit-cli-"));
  try {
    const log = join(dir, "gh.log");
    writeFileSync(join(dir, "gh"), `#!/usr/bin/env bash
echo "$*" >> "$GH_LOG"
case "$*" in
  *"/pulls/7/files "*) printf 'frontend/package.json\\t\\npackage-lock.json\\t\\n' ;;
  *"/pulls/7/commits "*) cat "$GH_COMMITS" ;;
  *"/pulls/7 "*) cat "$GH_PR" ;;
  *"/activity?ref=refs%2Fheads%2Fdependabot%2Fnpm_and_yarn%2Fx&per_page=100 "*) cat "$GH_PUSHES" ;;
  *) exit 64 ;;
esac
`);
    chmodSync(join(dir, "gh"), 0o755);
    writeFileSync(join(dir, "commits"), `${JSON.stringify(bump("patch"))}\n`);
    writeFileSync(join(dir, "pr"), `${JSON.stringify(PR_BOT)}\n`);
    writeFileSync(join(dir, "pushes"), PUSHES.map((p) => `${JSON.stringify(p)}\n`).join(""));
    const run = (flag) => {
      writeFileSync(log, "");
      const env = { ...process.env, PATH: `${dir}:${process.env.PATH}`, GH_LOG: log, GH_COMMITS: join(dir, "commits"), GH_PR: join(dir, "pr"), GH_PUSHES: join(dir, "pushes") };
      delete env.AUTONOMOUS_MERGE_ENABLED;
      if (flag !== undefined) env.AUTONOMOUS_MERGE_ENABLED = flag;
      const r = spawnSync(process.execPath, [join(dirname(fileURLToPath(import.meta.url)), "merge-circuit.mjs"), "--pr", "7"], { env, encoding: "utf8" });
      assert.equal(r.status, 0, r.stderr);
      return [JSON.parse(r.stdout).circuit, readFileSync(log, "utf8").trim().split("\n").length];
    };
    for (const flag of [undefined, "", "false", "1", "TRUE"]) assert.deepEqual(run(flag), ["eleve", 1], String(flag));
    assert.deepEqual(run("true"), ["moyen", 4]);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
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

test("contrôles requis : dernier run de chaque nom, de la bonne App ; absent = en attente", () => {
  const requis = [{ context: "A", app_id: 1 }, { context: "B", app_id: 1 }, { context: "🚦 Circuit de fusion", app_id: 1 }];
  const run = (id, name, conclusion, app = 1, status = "completed") => ({ id, name, conclusion, status, app: { id: app } });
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
    checkRuns: (sha) => [...prs.values()].find((p) => p.headSha === sha).runs,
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
    async passage() {
      const r = gather({ api: sim, git: d.git, fetch: () => g("rev-parse", "main"), owner: OWNER, now: T0 });
      const e = await execute(r, { api: sim, nowIso: () => new Date(T0).toISOString(), sleep: async () => {}, log: () => {} });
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
