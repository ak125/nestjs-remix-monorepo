NEW = r'''// ─── Workflows de la chaîne de fusion : candidat « simulation seule » (mandat merge-governance
// 2026-12-07). Invariant : variable MERGE_ADMISSION_MODE absente, invalide, observation, simulation
// ou même `enforce`, PR armée ou non, événement de PR, de revue ou run rejoué : aucune écriture
// GitHub, aucun jeton d'App, aucun armement ni désarmement. Les étapes shell sont exécutées telles
// quelles avec un `gh` factice qui journalise chaque appel et REFUSE toute écriture (statut 65) ;
// les conditions et permissions sont comparées au texte exact.
const yaml = createRequire(import.meta.url)("js-yaml");
const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const DIR_W = join(ROOT, ".github/workflows");
const lireWf = (n) => yaml.load(readFileSync(join(DIR_W, n), "utf8"));
const workflow = lireWf("merge-circuits.yml");
const relais = lireWf("merge-circuits-relais.yml");
const circuitJob = workflow.jobs.circuit;
const reviewJob = workflow.jobs["claude-review"];
const stepOf = (job, id) => job.steps.find((s) => s.id === id);

const HEAD = "a".repeat(40);
// Valeurs de la variable de dépôt : absente, vide, connues, invalides, et `enforce` lui-même.
const MODES = [undefined, "", "observation", "simulation", "dry-run", "ENFORCE", "enforce ", "enforce"];
const EVENTS = ["pull_request_target", "pull_request_review"];

// Lecture seule autorisée : PR d'un commit, une PR. Tout le reste est inattendu (64) ; une écriture
// est refusée (65). Chaque appel est journalisé avant toute décision.
const GH_FACTICE = `#!/usr/bin/env bash
echo "$*" >> "$GH_LOG"
case " $* " in
  *" -X "* | *" --method "* | *" -f "* | *" -F "* | *" --field "* | *" --raw-field "* | *" --input "*)
    echo "gh factice : écriture refusée : $*" >&2; exit 65 ;;
esac
case "$1 $2" in
  "pr merge" | "pr edit" | "pr comment" | "pr review" | "pr close" | "pr ready" | "label create" | "issue comment" | "issue edit")
    echo "gh factice : écriture refusée : $*" >&2; exit 65 ;;
  "api repos/o/r/commits/"*"/pulls") [ "$GH_API" = "ko" ] && exit 1; cat "$GH_COMMIT_PULLS" ;;
  "api repos/o/r/pulls/7") [ "$GH_API" = "ko" ] && exit 1; cat "$GH_PULL" ;;
  *) echo "gh factice : appel inattendu : $*" >&2; exit 64 ;;
esac
`;
const ECRITURE = /(^|\s)(-X|--method|-f|-F|--field|--raw-field|--input)(\s|$)|^(pr (merge|edit|comment|review|close|ready)|label create|issue (comment|edit))\b/m;

function bac() {
  const dir = mkdtempSync(join(tmpdir(), "merge-circuit-sim-"));
  const f = (name) => join(dir, name);
  writeFileSync(f("gh"), GH_FACTICE);
  chmodSync(f("gh"), 0o755);
  for (const n of ["gh.log", "summary.md"]) writeFileSync(f(n), "");
  return { dir, f };
}

function runStep(step, env, dir) {
  const out = join(dir, `out-${step.id}`);
  writeFileSync(out, "");
  // Même interpréteur que le runner : bash -e -o pipefail. Environnement réduit au strict nécessaire.
  const r = spawnSync("bash", ["--noprofile", "--norc", "-eo", "pipefail", "-c", step.run], {
    env: { ...env, GITHUB_OUTPUT: out },
    encoding: "utf8",
  });
  const outputs = Object.fromEntries(
    readFileSync(out, "utf8").split("\n").filter((l) => l.includes("=")).map((l) => [l.slice(0, l.indexOf("=")), l.slice(l.indexOf("=") + 1)]),
  );
  return { rc: r.status, outputs, log: `${r.stdout}${r.stderr}` };
}

// La variable de dépôt et l'événement sont injectés sous tous leurs noms plausibles : la porte ne
// doit en lire aucun. L'état d'armement est un fichier que seule une écriture changerait.
function envMode(mode, event, armed, dir) {
  const e = { EVENT_NAME: event, GITHUB_EVENT_NAME: event, GITHUB_RUN_ATTEMPT: "1", GH_ARMED: join(dir, "armed") };
  if (mode !== undefined) Object.assign(e, { MODE: mode, ADMISSION_MODE: mode, MERGE_ADMISSION_MODE: mode });
  writeFileSync(join(dir, "armed"), `${armed}\n`);
  return e;
}

// Rejoue le job « 🚦 Circuit de fusion » (sa seule étape) ; renvoie conclusion, journal gh et état d'armement.
function runCircuit(options = {}) {
  const c = { classify: "success", circuit: "faible", verdict: "", mode: undefined, event: "pull_request_target", armed: false, attempt: "1", ...options };
  const { dir, f } = bac();
  try {
    const env = {
      PATH: `${dir}:${process.env.PATH}`, GH_LOG: f("gh.log"), GITHUB_STEP_SUMMARY: f("summary.md"),
      HEAD_SHA: HEAD, CIRCUIT: c.circuit, CLAUDE_VERDICT: c.verdict, CLASSIFY_RESULT: c.classify,
      ...envMode(c.mode, c.event, c.armed, dir), GITHUB_RUN_ATTEMPT: c.attempt,
    };
    const r = runStep(stepOf(circuitJob, "verdict"), env, dir);
    return {
      result: r.rc === 0 ? "success" : "failure",
      gh: readFileSync(f("gh.log"), "utf8"),
      armed: readFileSync(f("armed"), "utf8").trim() === "true",
      log: r.log,
      summary: readFileSync(f("summary.md"), "utf8"),
    };
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

const sansEcriture = (txt) => {
  for (const l of txt.split("\n").filter(Boolean)) assert.doesNotMatch(l, ECRITURE, `appel d'écriture : ${l}`);
};
const permsLecture = (perms, ctx) => {
  for (const [k, v] of Object.entries(perms ?? {})) {
    assert.notEqual(k, "id-token", `${ctx} : id-token`);
    assert.equal(v, "read", `${ctx} : ${k}=${v}`);
  }
};
const runs = (wf) => Object.values(wf.jobs).flatMap((j) => (j.steps ?? []).map((s) => s.run ?? "")).join("\n");
const CMD_ECRITURE = /gh pr (merge|edit|comment|review|close|ready)|gh api[^\n]*\s(-X|--method|-f|-F|--field|--raw-field|--input)\s|--add-label|--remove-label|--disable-auto|--auto(\s|$)/;

test("chaîne de fusion : aucun job d'App, aucun jeton d'écriture, aucune commande d'écriture", () => {
  assert.deepEqual(Object.keys(workflow.jobs), ["classify", "claude-review", "circuit"]);
  assert.deepEqual(Object.keys(relais.jobs), ["decide"]);
  for (const [nom, wf] of [["merge-circuits.yml", workflow], ["merge-circuits-relais.yml", relais],
    ["dependabot-auto-merge.yml", lireWf("dependabot-auto-merge.yml")], ["dependabot-claude-review.yml", lireWf("dependabot-claude-review.yml")]]) {
    permsLecture(wf.permissions, nom);
    for (const [jid, job] of Object.entries(wf.jobs)) {
      permsLecture(job.permissions, `${nom}#${jid}`);
      assert.equal(job.environment, undefined, `${nom}#${jid} : environnement`);
      for (const s of job.steps ?? []) assert.doesNotMatch(s.uses ?? "", /create-github-app-token|create-pull-request/, `${nom}#${jid}`);
    }
    assert.doesNotMatch(runs(wf), CMD_ECRITURE, nom);
    assert.doesNotMatch(JSON.stringify(wf), /ACTIONS_APP_PRIVATE_KEY|SELF_HEAL_TOKEN|HAS_ACTIONS_APP|OWNER_LOGIN/, nom);
  }
  assert.deepEqual(workflow.jobs.classify.permissions, { contents: "read", "pull-requests": "read" });
  assert.deepEqual(circuitJob.permissions, {});
  assert.deepEqual(relais.jobs.decide.permissions, { contents: "read", "pull-requests": "read" });
  // Personne ne consomme une décision du relais : pas de sortie de job.
  assert.equal(relais.jobs.decide.outputs, undefined);
});

test("contre-épreuve : aucune condition sur MERGE_ADMISSION_MODE n'ouvre une action, dans aucun workflow", () => {
  // Les anciennes conditions `vars.MERGE_ADMISSION_MODE != 'enforce'` (et toute autre comparaison) :
  // la liste complète des lignes fautives est rendue en cas d'échec.
  const fautives = [];
  for (const n of readdirSync(DIR_W).filter((x) => /\.ya?ml$/.test(x))) {
    readFileSync(join(DIR_W, n), "utf8").split("\n").forEach((l, i) => {
      if (!l.trim().startsWith("#") && /MERGE_ADMISSION_MODE\s*[!=]=|!=\s*'enforce'|==\s*'enforce'/.test(l)) fautives.push(`${n}:${i + 1}: ${l.trim()}`);
    });
  }
  assert.deepEqual(fautives, []);
  for (const n of readdirSync(DIR_W).filter((x) => /\.ya?ml$/.test(x))) {
    const wf = lireWf(n);
    for (const [jid, job] of Object.entries(wf?.jobs ?? {})) {
      assert.doesNotMatch(String(job.if ?? ""), /MERGE_ADMISSION_MODE|enforce/, `${n}#${jid}`);
      for (const s of job.steps ?? []) {
        assert.doesNotMatch(String(s.if ?? ""), /MERGE_ADMISSION_MODE|enforce/, `${n}#${jid}.${s.id ?? s.name}`);
        // Plus aucun armement ni désarmement automatique, nulle part.
        assert.doesNotMatch(s.run ?? "", /gh pr merge[^\n]*(--auto|--disable-auto)(\s|$)/m, `${n}#${jid}.${s.id ?? s.name}`);
      }
    }
  }
  // Seul le relais lit la variable, pour l'afficher.
  const lecteurs = readdirSync(DIR_W).filter((x) => /\.ya?ml$/.test(x) && /vars\.MERGE_ADMISSION_MODE/.test(readFileSync(join(DIR_W, x), "utf8")));
  assert.deepEqual(lecteurs, ["merge-circuits-relais.yml"]);
  assert.equal(relais.jobs.decide.env.MODE, "${{ vars.MERGE_ADMISSION_MODE }}");
  for (const s of relais.jobs.decide.steps) assert.doesNotMatch(s.run ?? "", /"\$MODE"\s*[!=]?=|\$MODE\s*=/, s.id ?? s.name);
});

test("jetons d'App : jamais dans un workflow déclenché par une PR, une revue ou un run de workflow", () => {
  const EVENEMENTS_PR = ["pull_request", "pull_request_target", "pull_request_review", "pull_request_review_comment", "workflow_run", "issue_comment"];
  const mint = [];
  for (const n of readdirSync(DIR_W).filter((x) => /\.ya?ml$/.test(x))) {
    const wf = lireWf(n);
    const on = typeof wf.on === "string" ? [wf.on] : Array.isArray(wf.on) ? wf.on : Object.keys(wf.on ?? {});
    const app = Object.values(wf.jobs ?? {}).some((j) => j.environment === "app-actions" || (j.steps ?? []).some((s) => /create-github-app-token/.test(s.uses ?? "")));
    if (app) {
      mint.push(n);
      for (const e of on) assert.ok(!EVENEMENTS_PR.includes(e), `${n} : jeton d'App sur ${e}`);
    }
  }
  // Producteurs normaux restants (push main, planification, lancement manuel) : hors chaîne de PR.
  assert.ok(mint.includes("registry-deps-self-heal.yml"));
  assert.ok(!mint.includes("merge-circuits.yml") && !mint.includes("merge-circuits-relais.yml"));
});

test("porte du circuit : nom, jamais sautée, n'appelle ni l'admission ni l'API, ne lit ni mode ni revue humaine", () => {
  assert.equal(circuitJob.name, "🚦 Circuit de fusion");
  assert.deepEqual(circuitJob.needs, ["classify", "claude-review"]);
  assert.equal(circuitJob.if, "${{ !cancelled() }}");
  assert.equal(circuitJob.outputs, undefined);
  assert.deepEqual(circuitJob.steps.map((s) => s.id), ["verdict"]);
  assert.equal(stepOf(circuitJob, "verdict").if, undefined);
  assert.deepEqual(circuitJob.env, {
    HEAD_SHA: "${{ github.event.pull_request.head.sha }}",
    CIRCUIT: "${{ needs.classify.outputs.circuit }}",
    CLAUDE_VERDICT: "${{ needs.claude-review.outputs.verdict }}",
    CLASSIFY_RESULT: "${{ needs.classify.result }}",
  });
  const run = stepOf(circuitJob, "verdict").run;
  assert.doesNotMatch(run, /\bgh\b|--admit|--collect|reviews|MODE|EVENT|OWNER|APPROVED/);
});

test("porte du circuit : faible vert (composante seulement) ; moyen et élevé jamais verts (identité de développement non attestée) ; non calculé rouge", async () => {
  const attendu = [
    [{ circuit: "faible" }, "success"],
    // Moyen : un GO Claude seul ne suffit pas (pas de faux vert face au HOLD de l'admission).
    [{ circuit: "moyen", verdict: "GO" }, "failure"],
    [{ circuit: "moyen", verdict: "HOLD" }, "failure"],
    [{ circuit: "moyen", verdict: "" }, "failure"],
    [{ circuit: "moyen", verdict: "go" }, "failure"],
    // Élevé : un verdict partiel (Claude GO seul) ne suffit pas ; l'owner n'est pas lu.
    [{ circuit: "eleve", verdict: "GO" }, "failure"],
    [{ circuit: "eleve", verdict: "HOLD" }, "failure"],
    [{ circuit: "eleve", verdict: "" }, "failure"],
    [{ circuit: "", verdict: "GO" }, "failure"],
    [{ circuit: "autre", verdict: "GO" }, "failure"],
    ...["failure", "cancelled", "skipped", ""].map((classify) => [{ classify, circuit: "faible", verdict: "GO" }, "failure"]),
  ];
  let n = 0;
  for (const [cas, res] of attendu) {
    for (const mode of MODES) {
      for (const event of EVENTS) {
        for (const armed of [false, true]) {
          for (const attempt of ["1", "2"]) {
            const r = runCircuit({ ...cas, mode, event, armed, attempt });
            const ctx = `${JSON.stringify(cas)} mode=${mode} ${event} armée=${armed} essai=${attempt}`;
            assert.equal(r.result, res, ctx);
            assert.equal(r.gh, "", `${ctx} : aucun appel gh`);
            assert.equal(r.armed, armed, `${ctx} : état d'armement inchangé`);
            n++;
          }
        }
      }
    }
  }
  assert.equal(n, attendu.length * MODES.length * EVENTS.length * 2 * 2);
  assert.match(runCircuit({ circuit: "eleve", verdict: "GO" }).log, /deuxième revue automatique \(autre fournisseur\) indisponible/);
  assert.match(runCircuit({ classify: "failure", circuit: "" }).summary, /Circuit non calculé/);
  // Concordance avec l'admission : même motif, tant que la politique de la base n'a aucun
  // producteur d'attestation de l'identité de développement.
  const { ADMISSION_POLICY: P } = await import("./merge-circuit.mjs");
  assert.equal(P.developmentAttestation, null);
  for (const circuit of ["moyen", "eleve"]) {
    const r = runCircuit({ circuit, verdict: "GO" });
    assert.equal(r.result, "failure", circuit);
    assert.match(r.summary, /identité de développement non attestée .*AUTHOR_PROVENANCE_UNATTESTED/, circuit);
  }
  assert.match(runCircuit({ circuit: "moyen", verdict: "GO" }).summary, /GO de la revue Claude présent, mais identité de développement non attestée/);
  // Faible : succès d'une composante, jamais présenté comme une admission finale.
  const faible = runCircuit({ circuit: "faible" }).summary;
  assert.match(faible, /Composante seulement : les autres contrôles déterministes requis restent obligatoires ; ce statut n'est pas une admission finale\./);
  assert.doesNotMatch(faible, /\badmis\b|admission accordée|verdicts exigés présents/);
});

test("revue Claude : moyen et élevé, nom attendu par la politique, lecture seule, contrôle réussi sur GO seulement", async () => {
  const { ADMISSION_POLICY: P } = await import("./merge-circuit.mjs");
  const claude = P.reviewProviders.find((p) => p.id === "claude-review");
  assert.equal(reviewJob.name, claude.check.name);
  assert.match(reviewJob.if, /needs\.classify\.outputs\.circuit == 'moyen' \|\| needs\.classify\.outputs\.circuit == 'eleve'/);
  assert.deepEqual(reviewJob.permissions, { contents: "read", "pull-requests": "read" });
  const action = stepOf(reviewJob, "review");
  assert.equal(action.with.github_token, "${{ github.token }}");
  assert.match(action.with.claude_args, /--allowedTools "Read,Grep,Glob,Bash\(gh pr view:\*\),Bash\(gh pr diff:\*\)"/);
  assert.match(action.with.claude_args, /--disallowedTools "Edit,Write/);
  const last = reviewJob.steps.at(-1);
  assert.equal(last.if, "always()");
  assert.equal(last.run, 'test "$VERDICT" = "GO"');
  for (const [verdict, rc] of [["GO", 0], ["HOLD", 1], ["", 1], ["go", 1]]) {
    const r = spawnSync("bash", ["--noprofile", "--norc", "-eo", "pipefail", "-c", last.run], { env: { VERDICT: verdict } });
    assert.equal(r.status, rc, `verdict « ${verdict} »`);
  }
  // Les noms de jobs de la politique (selfChecks) existent et ne désignent aucun job d'App.
  assert.deepEqual(P.selfChecks, { [".github/workflows/merge-circuits.yml"]: ["Calcul du circuit"], [".github/workflows/merge-circuits-relais.yml"]: ["Décision du relais (code de main)"] });
  assert.equal(workflow.jobs.classify.name, "Calcul du circuit");
  assert.equal(relais.jobs.decide.name, "Décision du relais (code de main)");
});

// ─── Relais merge-circuits-relais.yml : admission sur preuves relues (code de main), action simulée ───
const pull = (over = {}) => ({
  number: 7, state: "open", draft: false, auto_merge: null,
  head: { sha: HEAD, repo: { full_name: "o/r" } },
  base: { ref: "main", repo: { full_name: "o/r" } },
  ...over,
});
const ARMEE = { merge_method: "squash" };

// Rejoue `pr`, puis `simulation` avec la décision d'admission donnée (DECISION, CIRCUIT).
function runRelais(options = {}) {
  const c = { sha: HEAD, pulls: [pull()], pr: pull(), decision: "HOLD", circuit: "eleve", mode: undefined, api: "ok", ...options };
  const { dir, f } = bac();
  try {
    writeFileSync(f("fixture-pulls.json"), JSON.stringify(c.pulls));
    writeFileSync(f("fixture-pull.json"), JSON.stringify(c.pr));
    const env = {
      PATH: `${dir}:${process.env.PATH}`, RUNNER_TEMP: dir, GH_TOKEN: "lecture", GH_REPO: "o/r", RUN_HEAD_SHA: c.sha,
      GH_COMMIT_PULLS: f("fixture-pulls.json"), GH_PULL: f("fixture-pull.json"), GH_LOG: f("gh.log"), GH_API: c.api,
      GITHUB_STEP_SUMMARY: f("summary.md"), ...envMode(c.mode, "workflow_run", c.pr.auto_merge !== null, dir),
    };
    const found = runStep(stepOf(relais.jobs.decide, "pr"), env, dir);
    let action = "";
    let rc = found.rc;
    if (found.rc === 0 && found.outputs.number) {
      const sim = runStep(stepOf(relais.jobs.decide, "simulation"), { ...env, PR: found.outputs.number, CIRCUIT: c.circuit, DECISION: c.decision }, dir);
      action = sim.outputs.action_simulee ?? "";
      rc = sim.rc;
    }
    const gh = readFileSync(f("gh.log"), "utf8");
    sansEcriture(gh);
    return {
      rc, number: found.outputs.number ?? "", action, gh,
      armed: readFileSync(f("armed"), "utf8").trim() === "true",
      summary: readFileSync(f("summary.md"), "utf8"),
    };
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

test("relais : part à la fin des workflows de preuves, sur main, sans job d'action", () => {
  assert.equal(workflow.name, "🚦 Circuit de fusion");
  assert.deepEqual(relais.on, { workflow_run: { types: ["completed"], workflows: [
    workflow.name, "🚀 Deploy", "🧾 PR Definition-of-Done gate", "🔬 CodeQL Analysis", "🔒 DEV Safety Gates", "R-SEO-09 URL Immutability Gate"] } });
  const names = new Set(readdirSync(DIR_W).filter((n) => /\.ya?ml$/.test(n)).map((n) => lireWf(n)?.name));
  for (const n of relais.on.workflow_run.workflows) assert.ok(names.has(n), `workflow « ${n} » introuvable`);
  assert.notEqual(relais.name, workflow.name);
  const { decide } = relais.jobs;
  assert.notEqual(decide.name, circuitJob.name);
  assert.equal(decide.if, `\${{ contains(fromJSON('["pull_request", "pull_request_target", "pull_request_review"]'), github.event.workflow_run.event) }}`);
  assert.equal(decide.env.RUN_HEAD_SHA, "${{ github.event.workflow_run.head_sha }}");
  assert.deepEqual(decide.steps.filter((s) => (s.uses ?? "").startsWith("actions/checkout@")).map((s) => s.with), [{ "persist-credentials": false }]);
  assert.deepEqual(decide.steps.map((s) => s.id).filter(Boolean), ["pr", "admission", "simulation"]);
  const refs = readFileSync(join(DIR_W, "merge-circuits-relais.yml"), "utf8")
    .split("\n").filter((l) => !l.trim().startsWith("#")).join("\n").match(/github\.event\.workflow_run\.[a-z_.]+/g);
  assert.deepEqual([...new Set(refs)].sort(), ["github.event.workflow_run.event", "github.event.workflow_run.head_sha"]);
});

test("relais : la décision vient de --collect puis --admit (code de main) ; panne de collecte = HOLD, sans écriture", () => {
  const step = stepOf(relais.jobs.decide, "admission");
  assert.match(step.run, /node scripts\/ci\/merge-circuit\.mjs --collect --repo "\$GH_REPO" --pr "\$PR" --head "\$RUN_HEAD_SHA"/);
  assert.match(step.run, /node scripts\/ci\/merge-circuit\.mjs --admit "\$RUNNER_TEMP\/preuves\.json"/);
  const sim = stepOf(relais.jobs.decide, "simulation");
  assert.equal(sim.env.DECISION, "${{ steps.admission.outputs.decision }}");
  assert.equal(sim.env.CIRCUIT, "${{ steps.admission.outputs.circuit }}");
  // Exécution réelle de l'étape : collecte en panne (gh factice : appel inattendu), admission réelle.
  const { dir, f } = bac();
  try {
    const out = f("out");
    writeFileSync(out, "");
    const r = spawnSync("bash", ["--noprofile", "--norc", "-eo", "pipefail", "-c", step.run], {
      cwd: ROOT, encoding: "utf8",
      env: { ...process.env, PATH: `${dir}:${dirname(process.execPath)}:${process.env.PATH}`, GH_TOKEN: "lecture", GH_REPO: "o/r", PR: "7",
        RUN_HEAD_SHA: HEAD, RUNNER_TEMP: dir, GITHUB_OUTPUT: out, GITHUB_STEP_SUMMARY: f("summary.md"), GH_LOG: f("gh.log") },
    });
    assert.equal(r.status, 0, r.stderr);
    assert.match(readFileSync(out, "utf8"), /^decision=HOLD$/m);
    assert.match(readFileSync(f("summary.md"), "utf8"), /INVALID_EVIDENCE/);
    sansEcriture(readFileSync(f("gh.log"), "utf8"));
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});

test("relais : matrice mode × décision × circuit × PR armée ou non × brouillon — action simulée seulement, zéro écriture", () => {
  let n = 0;
  for (const mode of MODES) {
    for (const decision of ["GO", "HOLD", ""]) {
      for (const circuit of ["faible", "moyen", "eleve", ""]) {
        for (const armee of [false, true]) {
          for (const draft of [false, true]) {
            for (const essai of [1, 2]) {
              const r = runRelais({ mode, decision, circuit, pr: pull({ draft, auto_merge: armee ? ARMEE : null }) });
              const ctx = `mode=${mode} ${decision || "absente"} ${circuit || "non calculé"} armée=${armee} brouillon=${draft} essai=${essai}`;
              const attendu = decision === "GO" && !draft && !armee ? "armer" : armee && decision !== "GO" ? "desarmer" : "rien";
              assert.equal(r.rc, 0, ctx);
              assert.equal(r.action, attendu, ctx);
              assert.equal(r.armed, armee, `${ctx} : état d'armement inchangé`);
              assert.deepEqual(r.gh.trim().split("\n"), [`api repos/o/r/commits/${HEAD}/pulls`, "api repos/o/r/pulls/7"], ctx);
              assert.match(r.summary, new RegExp(`Action simulée : ${attendu}\\*\\*`), ctx);
              assert.match(r.summary, /aucun mode n'active d'action/, ctx);
              n++;
            }
          }
        }
      }
    }
  }
  assert.equal(n, MODES.length * 3 * 4 * 2 * 2 * 2);
  assert.match(runRelais({ pr: pull({ auto_merge: ARMEE }) }).summary, /acte de l'owner : désactiver l'auto-fusion de la PR #7\./);
});

test("relais : pannes, délais, PR introuvable ou ambiguë, tête déplacée — échec ou rien, jamais d'écriture", () => {
  const AUTRE = "b".repeat(40);
  const sans = [
    { pulls: [] },
    { pulls: [pull(), pull({ number: 8 })] },
    { pulls: [pull({ state: "closed" })] },
    { pulls: [pull({ base: { ref: "dev", repo: { full_name: "o/r" } } })] },
    { pulls: [pull({ head: { sha: HEAD, repo: { full_name: "ailleurs/r" } } })] },
    { pulls: [pull({ head: { sha: AUTRE, repo: { full_name: "o/r" } } })] },
    { sha: "main" },
    { sha: `${HEAD}\nx` },
    { sha: "" },
  ];
  for (const cas of sans) {
    for (const mode of MODES) {
      const r = runRelais({ decision: "GO", mode, ...cas });
      assert.deepEqual([r.rc, r.number, r.action], [0, "", ""], JSON.stringify({ mode, ...cas }));
    }
  }
  for (const pr of [pull({ state: "closed" }), pull({ head: { sha: AUTRE, repo: { full_name: "o/r" } } }),
    pull({ base: { ref: "dev", repo: { full_name: "o/r" } } }), pull({ head: { sha: HEAD, repo: null } })]) {
    assert.equal(runRelais({ decision: "GO", mode: "enforce", pr }).action, "rien", JSON.stringify(pr));
  }
  // API en panne (ou délai dépassé, qui tue l'étape) : l'étape échoue ; aucun job ne suit, rien n'est écrit.
  const ko = runRelais({ decision: "GO", mode: "enforce", api: "ko" });
  assert.notEqual(ko.rc, 0);
  assert.equal(ko.action, "");
  assert.equal(relais.jobs.decide.timeout_minutes ?? relais.jobs.decide["timeout-minutes"], 10);
});

test("Dependabot : aucun armement ni écriture, dans aucun mode ; la revue Claude ne fait que lire", () => {
  const dam = lireWf("dependabot-auto-merge.yml");
  assert.deepEqual(dam.permissions, { contents: "read", "pull-requests": "read" });
  const classe = dam.jobs["auto-merge"].steps.at(-1);
  assert.equal(classe.if, undefined);
  for (const [UPDATE_TYPE, DEPENDENCY_TYPE, ECOSYSTEM, GROUP, attendu] of [
    ["version-update:semver-patch", "direct:production", "npm_and_yarn", "", "patch"],
    ["version-update:semver-minor", "direct:development", "npm_and_yarn", "", "minor-dev"],
    ["version-update:semver-major", "direct:production", "github_actions", "", "github-actions"],
    ["version-update:semver-minor", "direct:production", "npm_and_yarn", "vite-ecosystem", "minor-groupe"],
    ["version-update:semver-major", "direct:production", "npm_and_yarn", "", "hors-classe"],
  ]) {
    for (const mode of MODES) {
      const { dir, f } = bac();
      try {
        const r = runStep(classe, { PATH: `${dir}:${process.env.PATH}`, GH_LOG: f("gh.log"), GITHUB_STEP_SUMMARY: f("summary.md"),
          UPDATE_TYPE, DEPENDENCY_TYPE, ECOSYSTEM, GROUP, ...envMode(mode, "pull_request_target", false, dir) }, dir);
        assert.equal(r.rc, 0, r.log);
        assert.match(r.log, new RegExp(`classe ${attendu} `));
        assert.equal(readFileSync(f("gh.log"), "utf8"), "");
        assert.equal(readFileSync(f("armed"), "utf8").trim(), "false");
      } finally {
        rmSync(dir, { recursive: true, force: true });
      }
    }
  }
  const dcr = lireWf("dependabot-claude-review.yml");
  assert.deepEqual(dcr.permissions, { contents: "read", "pull-requests": "read" });
  const review = dcr.jobs.review.steps.find((s) => s.name === "Claude review");
  assert.equal(review.with.github_token, "${{ github.token }}");
  assert.match(review.with.claude_args, /--allowedTools "Read,Grep,Glob,Bash\(gh pr view:\*\),Bash\(gh pr diff:\*\),Bash\(grep:\*\)"/);
  assert.match(review.with.claude_args, /--disallowedTools "[^"]*Bash\(gh pr merge:\*\),Bash\(gh pr review:\*\),Bash\(gh pr comment:\*\),Bash\(gh pr edit:\*\),Bash\(gh api:\*\)"/);
  assert.doesNotMatch(review.with.prompt, /gh pr (merge|comment|edit|review)|--approve|--add-label|CLAUDE_REVIEW_DRY_RUN/);
});

test("self-heal : producteur normal hors chaîne de PR, plus aucun armement ; jamais exercé par ce banc", () => {
  const sh = lireWf("registry-deps-self-heal.yml");
  assert.deepEqual(Object.keys(sh.on).sort(), ["push", "schedule", "workflow_dispatch"]);
  assert.deepEqual(sh.on.push.branches, ["main"]);
  assert.doesNotMatch(runs(sh), /gh pr merge/);
  const steps = sh.jobs["self-heal"].steps;
  assert.equal(steps.some((s) => /auto-merge/i.test(s.name ?? "")), false);
  // Ouverture/mise à jour de sa PR par l'App : emploi normal (décrit au rapport), non rejoué ici.
  assert.match(stepOf(sh.jobs["self-heal"], "cpr").uses, /^peter-evans\/create-pull-request@/);
});

'''

R = [
    {"from": "// ─── Workflow merge-circuits.yml : ses étapes shell sont exécutées telles quelles",
     "to": "// ─── Banc d'admission (mandat merge-governance 2026-12-07)",
     "new": NEW},
    ('import { chmodSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";',
     'import { chmodSync, mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";'),
]
