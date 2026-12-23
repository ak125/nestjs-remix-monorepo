/**
 * Preuve des refus de mise-en-ligne.mjs (mandat LM) : vrai dépôt Git jetable, doublure de l'API.
 * Les deux jobs lancent --controler : chaque refus est rejoué avec essai=true et essai=false.
 *
 * Run: node --test scripts/ci/mise-en-ligne.test.mjs
 */
import { after, describe, test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync, spawn } from "node:child_process";
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { createServer } from "node:http";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import yaml from "js-yaml";
import {
  ciblesAnnulees,
  controler,
  depot,
  lireAccord,
  nomDuTag,
  poser,
  resume,
  verifierDepart,
} from "./mise-en-ligne.mjs";
import { REQUIRED_JOBS } from "./prod-preprod-evidence.mjs";

const ICI = dirname(fileURLToPath(import.meta.url));
const SCRIPT = join(ICI, "mise-en-ligne.mjs");
const MAINTENANT = new Date("2026-12-23T17:45:30Z");
const dossiers = [];
after(() => dossiers.forEach((d) => rmSync(d, { recursive: true, force: true })));

// ---------------------------------------------------------------- dépôt jetable

let horloge = Date.parse("2026-12-01T08:00:00Z");
function nouveauDepot() {
  const dir = mkdtempSync(join(tmpdir(), "mise-en-ligne-"));
  dossiers.push(dir);
  const git = (...args) => {
    horloge += 60000;
    const date = new Date(horloge).toISOString();
    return execFileSync("git", args, {
      cwd: dir,
      encoding: "utf8",
      env: {
        PATH: process.env.PATH,
        HOME: dir,
        GIT_CONFIG_NOSYSTEM: "1",
        GIT_AUTHOR_NAME: "t",
        GIT_AUTHOR_EMAIL: "t@example.invalid",
        GIT_COMMITTER_NAME: "t",
        GIT_COMMITTER_EMAIL: "t@example.invalid",
        GIT_AUTHOR_DATE: date,
        GIT_COMMITTER_DATE: date,
      },
    }).trim();
  };
  git("init", "-q", "-b", "main");
  const d = {
    dir,
    git,
    commit(message) {
      git("commit", "-q", "--allow-empty", "-m", message);
      return git("rev-parse", "HEAD");
    },
    tag: (nom, sha) => git("tag", "-a", nom, sha, "-m", nom),
    publier: () => git("update-ref", "refs/remotes/origin/main", "main"),
  };
  d.commit("chore: départ (#1)");
  d.ancien = d.commit("feat: ancien (#2)");
  d.tag("v2026.12.01-ancien-aaaaaaa", d.ancien);
  d.enLigne = d.commit("fix: panier (#3)");
  d.tag("v2026.12.10-panier-bbbbbbb", d.enLigne);
  d.contact = d.commit("feat: contact (#4)");
  d.cible = d.commit("feat: années (#5)");
  d.publier();
  return d;
}

// ---------------------------------------------------------------- doublure de l'API

function doublure(d, reglages = {}) {
  const etat = {
    runs: [
      run("v2026.12.10-panier-bbbbbbb", d.enLigne, "2026-12-10T10:00:00Z"),
      run("v2026.12.01-ancien-aaaaaaa", d.ancien, "2026-12-01T10:00:00Z"),
    ],
    jobs: {},
    refs: {},
    ecritures: [],
    jetons: new Set(),
    ...reglages,
  };
  const ok = (json, statut = 200) => new Response(JSON.stringify(json), { status: statut });
  etat.fetch = async (url, { method = "GET", body, headers } = {}) => {
    const { pathname, searchParams } = new URL(url);
    const chemin = pathname.replace("/repos/o/r/", "");
    if (method !== "GET") {
      etat.ecritures.push(`${method} ${chemin}`);
      etat.jetons.add(headers.Authorization);
    }
    const panne = etat.panne?.(method, chemin, etat);
    if (panne) return panne;
    if (chemin === "actions/workflows/release-prod.yml/runs") return ok({ workflow_runs: etat.runs });
    if (/^commits\/[0-9a-f]{40}\/check-runs$/.test(chemin)) {
      const id = 1 + REQUIRED_JOBS.findIndex(({ name }) => name === searchParams.get("check_name"));
      return ok({ total_count: 1, check_runs: [{ id, app: { slug: "github-actions" } }] });
    }
    const job = /^actions\/jobs\/(\d+)$/.exec(chemin);
    if (job) return ok({ run_id: 900, check_run_url: `https://x/check-runs/${job[1]}` });
    if (chemin === "actions/runs/900") {
      return ok({
        id: 900,
        head_sha: etat.shaTeste ?? d.cible,
        path: ".github/workflows/ci.yml",
        event: "push",
        head_branch: "main",
        created_at: "2026-12-23T10:00:00Z",
        html_url: "https://github.com/o/r/actions/runs/900",
      });
    }
    if (chemin === "actions/runs/900/jobs") {
      return ok({
        jobs: REQUIRED_JOBS.map(({ key, name }) => ({ name, status: "completed", conclusion: "success", ...etat.jobs[key] })),
      });
    }
    if (method === "POST" && chemin === "git/tags") {
      etat.objet = JSON.parse(body);
      return ok({ sha: "f".repeat(40), object: { sha: etat.objet.object } }, 201);
    }
    if (method === "POST" && chemin === "git/refs") {
      const { ref, sha } = JSON.parse(body);
      etat.refs[ref.replace("refs/tags/", "")] = { object: { type: "tag", sha } };
      return ok({}, 201);
    }
    const ref = /^git\/ref\/tags\/(.+)$/.exec(chemin);
    if (ref) return etat.refs[ref[1]] ? ok(etat.refs[ref[1]]) : ok({}, 404);
    return ok({}, 500);
  };
  return etat;
}

function run(tag, sha, debut, reste = {}) {
  return {
    id: 1,
    event: "push",
    head_branch: tag,
    head_sha: sha,
    status: "completed",
    conclusion: "success",
    run_started_at: debut,
    html_url: `https://github.com/o/r/actions/runs/${tag}`,
    ...reste,
  };
}

const environnement = (d, reste = {}) => ({
  GITHUB_EVENT_NAME: "workflow_dispatch",
  GITHUB_REF: "refs/heads/main",
  GITHUB_ACTOR: "ak125",
  GITHUB_TRIGGERING_ACTOR: "ak125",
  GITHUB_RUN_ATTEMPT: "1",
  GITHUB_RUN_ID: "77",
  GITHUB_API_URL: "https://api.invalid",
  GITHUB_REPOSITORY: "o/r",
  GITHUB_TOKEN: "jeton-lecture",
  COMMIT: d.cible,
  SLUG: "contact-annees",
  ACCORD_DU: "2026-12-23T17:30Z",
  ESSAI: "true",
  ...reste,
});

const lancer = (d, etat, env = {}) =>
  controler({
    env: environnement(d, env),
    maintenant: MAINTENANT,
    git: depot(d.dir),
    fetchRequest: etat.fetch,
  });

// Un refus vaut pour les deux jobs (essai=true, puis essai=false) et n'écrit rien.
async function refuse(motif, { d = nouveauDepot(), etat = doublure(d), env = {} } = {}) {
  for (const ESSAI of ["true", "false"]) {
    await assert.rejects(lancer(d, etat, { ESSAI, ...env }), motif, `essai=${ESSAI}`);
  }
  assert.deepEqual(etat.ecritures, []);
}

// ---------------------------------------------------------------- cas admis

describe("contrôles : cas admis", () => {
  test("tag prévu, liste depuis le tag en ligne, commits postérieurs listés sans bloquer", async () => {
    const d = nouveauDepot();
    d.commit("docs: suite <b>x</b> (#6)");
    d.publier();
    const etat = doublure(d);
    const plan = await lancer(d, etat);
    assert.equal(plan.tag, `v2026.12.23-contact-annees-${d.cible.slice(0, 7)}`);
    assert.equal(plan.reference.tag, "v2026.12.10-panier-bbbbbbb");
    assert.deepEqual(plan.contenu.map((c) => c.sujet), ["feat: années (#5)", "feat: contact (#4)"]);
    assert.deepEqual(plan.apres.map((c) => c.sujet), ["docs: suite <b>x</b> (#6)"]);
    const texte = resume(plan);
    assert.match(texte, /Essai à blanc/);
    assert.match(texte, /2 commit\(s\) depuis v2026\.12\.10-panier/);
    assert.match(texte, /non compris : 1/);
    assert.doesNotMatch(texte, /<b>/);
    assert.deepEqual(etat.ecritures, []);
  });

  test("date du tag : celle de Paris, pas celle d'UTC", () => {
    const sha = "a".repeat(40);
    assert.equal(nomDuTag("x", sha, new Date("2026-12-23T22:59:59Z")), "v2026.12.23-x-aaaaaaa");
    assert.equal(nomDuTag("x", sha, new Date("2026-12-23T23:00:00Z")), "v2026.12.24-x-aaaaaaa");
    assert.equal(nomDuTag("x", sha, new Date("2026-07-01T22:00:00Z")), "v2026.07.02-x-aaaaaaa");
  });
});

// ---------------------------------------------------------------- refus

describe("contrôles : refus sur la demande", () => {
  for (const [nom, motif, env] of [
    ["acteur", /acteur refusé \(GITHUB_ACTOR\)/, { GITHUB_ACTOR: "autre" }],
    ["auteur de la relance", /acteur refusé \(GITHUB_TRIGGERING_ACTOR\)/, { GITHUB_TRIGGERING_ACTOR: "autre" }],
    ["autre branche", /à lancer depuis main/, { GITHUB_REF: "refs/heads/fix/x" }],
    ["tag au lieu de main", /à lancer depuis main/, { GITHUB_REF: "refs/tags/main" }],
    ["autre déclencheur", /déclencheur refusé/, { GITHUB_EVENT_NAME: "push" }],
    ["SHA court", /SHA complet attendu/, { COMMIT: "e448ceda3" }],
    ["SHA absent", /SHA complet attendu/, { COMMIT: "" }],
    ["nom de branche au lieu du SHA", /SHA complet attendu/, { COMMIT: "main" }],
    ["SHA inconnu", /n'existe pas dans le dépôt/, { COMMIT: "0".repeat(40) }],
    ["slug avec majuscule", /slug invalide/, { SLUG: "Contact" }],
    ["slug avec commande", /slug invalide/, { SLUG: "x$(id)" }],
    ["slug avec saut de ligne", /slug invalide/, { SLUG: "x\ny" }],
    ["slug vide", /slug invalide/, { SLUG: "" }],
    ["slug de 61 caractères", /slug invalide/, { SLUG: "a".repeat(61) }],
    ["accord absent", /accord_du illisible/, { ACCORD_DU: "" }],
    ["accord futur", /dans le futur/, { ACCORD_DU: "2026-12-23T17:46Z" }],
    ["accord ancien", /plus de 24 heures/, { ACCORD_DU: "2026-12-22T17:45Z" }],
  ]) {
    test(nom, () => refuse(motif, { env }));
  }

  test("essai ni true ni false", async () => {
    const d = nouveauDepot();
    for (const ESSAI of ["", "False", "0", undefined]) {
      await assert.rejects(lancer(d, doublure(d), { ESSAI }), /essai doit valoir/);
    }
  });

  test("relance : refusée pour une mise en ligne, permise pour un essai", async () => {
    const d = nouveauDepot();
    await assert.rejects(lancer(d, doublure(d), { ESSAI: "false", GITHUB_RUN_ATTEMPT: "2" }), /relance/);
    await lancer(d, doublure(d), { ESSAI: "true", GITHUB_RUN_ATTEMPT: "2" });
  });
});

describe("accord_du : format et limites", () => {
  const lire = (texte) => lireAccord(texte, new Date("2026-12-23T17:45:00Z"));
  test("limites admises : maintenant, et exactement 24 heures", () => {
    assert.equal(lire("2026-12-23T17:45Z"), "2026-12-23T17:45:00Z");
    assert.equal(lire("2026-12-22T17:45Z"), "2026-12-22T17:45:00Z");
    assert.equal(lire("2026-12-22T17:45:01Z"), "2026-12-22T17:45:01Z");
  });
  test("une seconde de trop, des deux côtés", () => {
    assert.throws(() => lire("2026-12-23T17:45:01Z"), /futur/);
    assert.throws(() => lire("2026-12-22T17:44:59Z"), /24 heures/);
  });
  test("illisible : sans Z, autre fuseau, espace, date impossible, heure impossible", () => {
    for (const texte of [
      undefined,
      "hier",
      "2026-12-23T17:45",
      "2026-12-23T18:45+01:00",
      " 2026-12-23T17:45Z",
      "2026-12-23 17:45Z",
      "2026-02-30T10:00Z",
      "2026-12-23T24:00Z",
      "2026-12-23T17:60Z",
    ]) {
      assert.throws(() => lire(texte), /illisible/, String(texte));
    }
  });
});

describe("contrôles : refus sur Git", () => {
  test("commit hors de main", async () => {
    const d = nouveauDepot();
    d.git("checkout", "-q", "-b", "autre");
    const COMMIT = d.commit("feat: ailleurs");
    await refuse(/n'est pas sur main/, { d, env: { COMMIT } });
  });
  test("commit déjà tagué", async () => {
    const d = nouveauDepot();
    await refuse(/est déjà tagué : v2026\.12\.10-panier/, { d, env: { COMMIT: d.enLigne } });
  });
  test("commit contenu dans le dernier tag, sans être tagué", async () => {
    const d = nouveauDepot();
    const suite = d.commit("feat: suite (#6)");
    d.publier();
    d.tag("v2026.12.20-suite-ccccccc", suite);
    await refuse(/est déjà contenu dans v2026\.12\.20-suite/, { d });
  });
  test("tag du même nom déjà présent ailleurs", async () => {
    const d = nouveauDepot();
    d.tag(`v2026.12.23-contact-annees-${d.cible.slice(0, 7)}`, d.ancien);
    await refuse(/existe déjà/, { d });
  });
  test("clone sans historique complet", async () => {
    const d = nouveauDepot();
    const dir = mkdtempSync(join(tmpdir(), "mise-en-ligne-"));
    dossiers.push(dir);
    execFileSync("git", ["clone", "-q", "--depth", "1", `file://${d.dir}`, dir]);
    await refuse(/historique Git incomplet/, { d: { ...d, dir }, etat: doublure(d) });
  });
});

describe("contrôles : descendance du dernier tag mis en ligne", () => {
  // Correctif posé hors de main, déjà en ligne : le commit de main ne le contient pas.
  function avecCorrectif(conclusion) {
    const d = nouveauDepot();
    d.git("checkout", "-q", "-b", "correctif", d.enLigne);
    const sha = d.commit("fix: urgence");
    d.tag("v2026.12.15-urgence-ddddddd", sha);
    d.git("checkout", "-q", "main");
    const etat = doublure(d);
    etat.runs.unshift(run("v2026.12.15-urgence-ddddddd", sha, "2026-12-15T10:00:00Z", { conclusion }));
    return { d, etat };
  }
  test("ne descend pas du dernier tag en ligne", () =>
    refuse(/ne descend pas de v2026\.12\.15-urgence/, avecCorrectif("success")));
  test("ne descend pas d'un tag dont la mise en ligne a échoué ensuite", () =>
    refuse(/ne descend pas de v2026\.12\.15-urgence/, avecCorrectif("failure")));

  test("mise en ligne échouée puis revenue en arrière : la liste repart du dernier succès", async () => {
    const d = nouveauDepot();
    d.tag("v2026.12.20-contact-eeeeeee", d.contact);
    const etat = doublure(d);
    etat.runs.unshift(run("v2026.12.20-contact-eeeeeee", d.contact, "2026-12-20T10:00:00Z", { conclusion: "failure" }));
    const plan = await lancer(d, etat);
    assert.equal(plan.reference.tag, "v2026.12.10-panier-bbbbbbb");
    assert.deepEqual(plan.contenu.map((c) => c.sujet), ["feat: années (#5)", "feat: contact (#4)"]);
    assert.match(resume(plan), /non aboutie depuis : v2026\.12\.20-contact-eeeeeee/);
  });

  test("ancien tag remis en ligne après coup : c'est lui la référence", async () => {
    const d = nouveauDepot();
    const etat = doublure(d);
    etat.runs.push(run("v2026.12.01-ancien-aaaaaaa", d.ancien, "2026-12-12T10:00:00Z", { event: "workflow_dispatch" }));
    const plan = await lancer(d, etat);
    assert.equal(plan.reference.tag, "v2026.12.01-ancien-aaaaaaa");
    assert.equal(plan.contenu.length, 3);
  });

  test("run refusé sur une branche : ignoré", async () => {
    const d = nouveauDepot();
    const etat = doublure(d);
    etat.runs.unshift(run("main", d.cible, "2026-12-21T10:00:00Z", { conclusion: "failure" }));
    assert.equal((await lancer(d, etat)).reference.tag, "v2026.12.10-panier-bbbbbbb");
  });

  const avecRuns = (modifier) => {
    const d = nouveauDepot();
    const etat = doublure(d);
    etat.runs = modifier(etat.runs, d);
    return { d, etat };
  };
  test("aucun run", () => refuse(/liste douteuse/, avecRuns(() => [])));
  test("aucun succès", () =>
    refuse(/aucune mise en ligne réussie/, avecRuns((runs) => runs.map((r) => ({ ...r, conclusion: "failure" })))));
  test("tag déplacé depuis son run", () =>
    refuse(/absent ou déplacé/, avecRuns((runs, d) => [{ ...runs[0], head_sha: d.contact }, runs[1]])));
  test("tag du run absent du dépôt", () =>
    refuse(/absent ou déplacé/, avecRuns((runs) => [{ ...runs[0], head_branch: "v9-perdu" }, runs[1]])));
  test("dernier tag posé sans run visible : liste périmée", () =>
    refuse(/n'a aucun run release-prod\.yml visible/, avecRuns((runs) => [runs[1]])));
  test("date de départ illisible", () =>
    refuse(/sans date de départ/, avecRuns((runs) => [{ ...runs[0], run_started_at: null }, runs[1]])));

  for (const status of ["queued", "in_progress", "waiting", "pending", "requested"]) {
    test(`mise en PROD en cours : ${status}`, () =>
      refuse(/une mise en PROD est en cours/, avecRuns((runs) => [{ ...runs[0], status, conclusion: null }, runs[1]])));
  }
});

describe("contrôles : préproduction et lectures", () => {
  for (const { key } of REQUIRED_JOBS) {
    test(`${key} en échec`, () => {
      const d = nouveauDepot();
      return refuse(/pas entièrement verte/, { d, etat: doublure(d, { jobs: { [key]: { conclusion: "failure" } } }) });
    });
  }
  test("job sauté, job en cours", async () => {
    const d = nouveauDepot();
    await refuse(/= skipped/, { d, etat: doublure(d, { jobs: { lighthouse: { conclusion: "skipped" } } }) });
    await refuse(/= in_progress/, { d, etat: doublure(d, { jobs: { lighthouse: { status: "in_progress" } } }) });
  });
  test("aucun run ci.yml pour ce commit", () => {
    const d = nouveauDepot();
    return refuse(/aucun run ci\.yml/, { d, etat: doublure(d, { shaTeste: d.contact }) });
  });
  test("API en erreur sur les runs, puis sur la preuve", async () => {
    const d = nouveauDepot();
    const panne = (motif) => (_m, chemin) => (chemin.includes(motif) ? new Response("", { status: 503 }) : null);
    await refuse(/illisibles \(HTTP 503\)/, { d, etat: doublure(d, { panne: panne("release-prod.yml") }) });
    await refuse(/GitHub API 503/, { d, etat: doublure(d, { panne: panne("check-runs") }) });
  });
});

// ---------------------------------------------------------------- annulations

describe("annulation arrivée après le commit accepté", () => {
  const apres = (message) => {
    const d = nouveauDepot();
    d.commit(typeof message === "function" ? message(d) : message);
    d.publier();
    return { d, etat: doublure(d) };
  };
  const annule = /annule [0-9a-f]{9} "feat: contact \(#4\)", compris dans la mise en ligne/;
  const doute = /doute, rien n'est mis en ligne/;

  test("SHA cité, complet", () =>
    refuse(annule, apres((d) => `fix: retour\n\nThis reverts commit ${d.contact}.`)));
  test("SHA cité, abrégé", () =>
    refuse(annule, apres((d) => `fix: retour\n\nThis reverts commit ${d.contact.slice(0, 7)}.`)));
  test("SHA cité, sur la ligne suivante", () =>
    refuse(annule, apres((d) => `fix: retour\n\nThis reverts commit\n${d.contact}.`)));
  test("titre de squash GitHub, avec et sans numéro", async () => {
    await refuse(annule, apres('Revert "feat: contact (#4)" (#7)'));
    await refuse(annule, apres('Revert "feat: contact" (#7)'));
  });
  test("titre coupé par GitHub", () => refuse(annule, apres('Revert "feat: cont…" (#7)')));
  test("numéro de PR cité", async () => {
    await refuse(annule, apres("fix: retour (#7)\n\nReverts ak125/nestjs-remix-monorepo#4"));
    await refuse(annule, apres("revert(contact): retour (annule #4) (#7)"));
  });
  test("limites : premier et dernier commit compris", async () => {
    await refuse(annule, apres((d) => `x\n\nThis reverts commit ${d.contact}.`));
    await refuse(/"feat: années \(#5\)", compris/, apres((d) => `x\n\nThis reverts commit ${d.cible}.`));
  });
  test("annulation du commit déjà en ligne ou plus ancien : ne concerne pas la mise en ligne", async () => {
    for (const { d, etat } of [
      apres((x) => `Revert "fix: panier (#3)" (#7)\n\nThis reverts commit ${x.enLigne}.`),
      apres('Revert "feat: ancien (#2)" (#7)'),
    ]) {
      await lancer(d, etat);
    }
  });
  test("annulation d'un commit lui-même postérieur : ne bloque pas", async () => {
    const d = nouveauDepot();
    const suite = d.commit("feat: suite (#6)");
    d.commit(`Revert "feat: suite (#6)" (#7)\n\nThis reverts commit ${suite}.`);
    d.publier();
    await lancer(d, doublure(d));
  });
  test("une seule cible comprise parmi plusieurs suffit", () =>
    refuse(annule, apres((d) => `x\n\nThis reverts commit ${d.ancien}.\nThis reverts commit ${d.contact}.`)));
  test("annulation comprise, annulée ensuite (Reapply)", async () => {
    const d = nouveauDepot();
    d.cible = d.commit('Revert "feat: contact (#4)" (#6)');
    d.commit('Reapply "feat: contact (#4)" (#7)');
    d.publier();
    await refuse(/compris dans la mise en ligne/, { d });
  });
  test("annulation déjà comprise dans la mise en ligne : admise", async () => {
    const d = nouveauDepot();
    d.cible = d.commit('Revert "feat: contact (#4)" (#6)');
    d.publier();
    await lancer(d, doublure(d));
  });
  test("doute : cible inconnue, absente ou trop courte", async () => {
    await refuse(doute, apres(`x\n\nThis reverts commit ${"1".repeat(40)}.`));
    await refuse(doute, apres("x\n\nThis reverts commit abc12."));
    await refuse(doute, apres('Revert "feat: jamais vu" (#7)'));
    await refuse(doute, apres("x\n\nReverts #999"));
    await refuse(doute, apres("revert(seo): remove guards"));
    await refuse(doute, apres("fix(db): revert vague 5"));
    await refuse(doute, apres("fix: annule le changement du panier"));
  });
  test("titres ordinaires : aucune cible", () => {
    for (const sujet of ["fix: panier", "feat(x): reversement", "docs: guide de retour", "fix(orders): changes reverted by lint-staged"]) {
      assert.deepEqual(ciblesAnnulees({ sujet, corps: "" }), []);
    }
  });
});

// ---------------------------------------------------------------- pose

describe("pose du tag", () => {
  const tagDe = (d) => `v2026.12.23-contact-annees-${d.cible.slice(0, 7)}`;
  const envPose = (d, reste = {}) =>
    environnement(d, { ESSAI: "false", APP_TOKEN: "jeton-app", TAG: tagDe(d), ...reste });
  const pose = (d, etat, reste) =>
    poser({ env: envPose(d, reste), maintenant: MAINTENANT, fetchRequest: etat.fetch, pause: async () => {} });

  test("tag annoté posé avec le jeton de l'App, deux écritures", async () => {
    const d = nouveauDepot();
    const etat = doublure(d);
    assert.deepEqual(await pose(d, etat), { tag: tagDe(d), commit: d.cible });
    assert.deepEqual(etat.ecritures, ["POST git/tags", "POST git/refs"]);
    assert.deepEqual([...etat.jetons], ["Bearer jeton-app"]);
    assert.equal(etat.objet.object, d.cible);
    assert.equal(etat.objet.tagger.date, "2026-12-23T17:45:30Z");
    assert.match(etat.objet.message, /^PROD : contact-annees\n\nAccord du 2026-12-23T17:30:00Z\. Run 77\.\n$/);
  });

  test("refus sans aucune écriture", async () => {
    const d = nouveauDepot();
    for (const [motif, reste, reglages] of [
      [/essai à blanc/, { ESSAI: "true" }],
      [/essai doit valoir/, { ESSAI: "" }],
      [/acteur refusé/, { GITHUB_TRIGGERING_ACTOR: "autre" }],
      [/à lancer depuis main/, { GITHUB_REF: "refs/heads/x" }],
      [/relance/, { GITHUB_RUN_ATTEMPT: "2" }],
      [/24 heures/, { ACCORD_DU: "2026-12-22T17:45Z" }],
      [/tag inattendu/, { TAG: "" }],
      [/tag inattendu/, { TAG: "v2026.12.23-autre-1234567" }],
      [/variable requise absente : token/, { APP_TOKEN: "" }],
      [/existe déjà/, {}, { refs: { [tagDe(d)]: { object: {} } } }],
      [/HTTP 503/, {}, { panne: () => new Response("", { status: 503 }) }],
    ]) {
      const etat = doublure(d, reglages);
      await assert.rejects(pose(d, etat, reste), motif);
      assert.deepEqual(etat.ecritures, [], String(motif));
    }
  });

  const surRefs = (reponse) => (m, chemin, etat) => (m === "POST" && chemin === "git/refs" ? reponse(etat) : null);
  const nbRefs = (etat) => etat.ecritures.filter((e) => e === "POST git/refs").length;

  test("403 : arrêt au premier refus", async () => {
    const d = nouveauDepot();
    const etat = doublure(d, { panne: surRefs(() => new Response("{}", { status: 403 })) });
    await assert.rejects(pose(d, etat), /tag refusé par GitHub \(403\) : rien n'est posé/);
    assert.equal(nbRefs(etat), 1);
  });
  test("502 passager, tag absent : nouvel essai", async () => {
    const d = nouveauDepot();
    const etat = doublure(d, { panne: surRefs((e) => (nbRefs(e) === 1 ? new Response("", { status: 502 }) : null)) });
    await pose(d, etat);
    assert.equal(nbRefs(etat), 2);
  });
  test("502 alors que le tag est posé : reconnu, pas de second essai", async () => {
    const d = nouveauDepot();
    const etat = doublure(d, {
      panne: surRefs((e) => {
        e.refs[tagDe(d)] = { object: { type: "tag", sha: "f".repeat(40) } };
        return new Response("", { status: 502 });
      }),
    });
    await pose(d, etat);
    assert.equal(nbRefs(etat), 1);
  });
  test("panne durable : trois essais au plus", async () => {
    const d = nouveauDepot();
    const etat = doublure(d, { panne: surRefs(() => new Response("", { status: 500 })) });
    await assert.rejects(pose(d, etat), /rien n'est posé/);
    assert.equal(nbRefs(etat), 3);
  });
  test("relecture impossible après la pose : état inconnu, arrêt", async () => {
    const d = nouveauDepot();
    const etat = doublure(d, {
      panne: (m, chemin, e) => {
        if (chemin === "git/refs") return new Response("", { status: 502 });
        return chemin.startsWith("git/ref/") && nbRefs(e) > 0 ? new Response("", { status: 500 }) : null;
      },
    });
    await assert.rejects(pose(d, etat), /inconnu \(500\)/);
    assert.equal(nbRefs(etat), 1);
  });
  test("réseau coupé pendant et après la pose : état inconnu, jamais « rien n'est posé »", async () => {
    const d = nouveauDepot();
    const etat = doublure(d, {
      panne: (m, chemin, e) => {
        if (nbRefs(e) > 0) throw new TypeError("fetch failed");
        return null;
      },
    });
    await assert.rejects(pose(d, etat), /inconnu \(TypeError\)/);
    assert.equal(nbRefs(etat), 1);
  });
  test("201 puis relecture en retard : posé", async () => {
    const d = nouveauDepot();
    const etat = doublure(d, {
      panne: (m, chemin) => (chemin.startsWith("git/ref/") ? new Response("{}", { status: 404 }) : null),
    });
    assert.equal((await pose(d, etat)).tag, tagDe(d));
    assert.equal(nbRefs(etat), 1);
  });
  test("objet tag refusé : aucune référence demandée", async () => {
    const d = nouveauDepot();
    const etat = doublure(d, { panne: (m, c) => (c === "git/tags" ? new Response("{}", { status: 403 }) : null) });
    await assert.rejects(pose(d, etat), /objet tag refusé/);
    assert.equal(nbRefs(etat), 0);
  });
});

describe("départ de release-prod.yml", () => {
  const verifier = (d, etat) => {
    let pauses = 0;
    return verifierDepart({
      env: { ...environnement(d), TAG: "v-neuf" },
      fetchRequest: etat.fetch,
      essais: 3,
      pause: async () => {
        pauses += 1;
        etat.apresPause?.(pauses);
      },
    });
  };
  test("run trouvé après une attente, lien rendu", async () => {
    const d = nouveauDepot();
    const etat = doublure(d);
    etat.apresPause = (n) => n === 2 && etat.runs.unshift(run("v-neuf", d.cible, "2026-12-23T17:46:00Z", { status: "queued" }));
    assert.equal(await verifier(d, etat), "https://github.com/o/r/actions/runs/v-neuf");
    assert.deepEqual(etat.ecritures, []);
  });
  test("run d'un autre commit, d'un autre tag ou d'un autre événement : pas une preuve", async () => {
    const d = nouveauDepot();
    const etat = doublure(d);
    etat.runs.unshift(
      run("v-neuf", d.contact, "2026-12-23T17:46:00Z"),
      run("v-autre", d.cible, "2026-12-23T17:46:00Z"),
      run("v-neuf", d.cible, "2026-12-23T17:46:00Z", { event: "workflow_dispatch" }),
    );
    await assert.rejects(verifier(d, etat), /est posé, mais aucun run/);
    assert.deepEqual(etat.ecritures, []);
  });
  test("lecture toujours en échec : arrêt", async () => {
    const d = nouveauDepot();
    await assert.rejects(verifier(d, doublure(d, { panne: () => new Response("", { status: 500 }) })), /aucun run/);
  });
});

// ---------------------------------------------------------------- commande réelle

describe("commande, comme dans le workflow", () => {
  async function commande(mode, d, etat, env) {
    const serveur = createServer(async (req, res) => {
      const morceaux = [];
      for await (const m of req) morceaux.push(m);
      const reponse = await etat.fetch(`http://x${req.url}`, {
        method: req.method,
        body: Buffer.concat(morceaux).toString(),
        headers: { Authorization: req.headers.authorization },
      });
      res.writeHead(reponse.status).end(await reponse.text());
    });
    await new Promise((fin) => serveur.listen(0, "127.0.0.1", fin));
    const sortie = join(d.dir, "sortie");
    const recap = join(d.dir, "resume");
    for (const f of [sortie, recap]) writeFileSync(f, "");
    try {
      const enfant = spawn(process.execPath, [SCRIPT, mode], {
        cwd: d.dir,
        stdio: "ignore",
        env: {
          PATH: process.env.PATH,
          ...environnement(d, { ACCORD_DU: `${new Date().toISOString().slice(0, 16)}Z`, ...env }),
          GITHUB_API_URL: `http://127.0.0.1:${serveur.address().port}`,
          GITHUB_OUTPUT: sortie,
          GITHUB_STEP_SUMMARY: recap,
        },
      });
      const code = await new Promise((fin) => enfant.on("close", fin));
      return { code, sortie: readFileSync(sortie, "utf8"), recap: readFileSync(recap, "utf8") };
    } finally {
      serveur.close();
    }
  }

  test("essai : contrôles verts, résumé écrit, job de pose fermé, aucune écriture", async () => {
    const d = nouveauDepot();
    const etat = doublure(d);
    const r = await commande("--controler", d, etat, {});
    assert.equal(r.code, 0);
    assert.match(r.sortie, /^poser=false$/m);
    assert.match(r.recap, /Essai à blanc[\s\S]*feat: contact/);
    assert.deepEqual(etat.ecritures, []);
  });
  test("essai=false : contrôles, pose, départ", async () => {
    const d = nouveauDepot();
    const etat = doublure(d);
    const r = await commande("--controler", d, etat, { ESSAI: "false" });
    assert.match(r.sortie, /^poser=true$/m);
    const TAG = /^tag=(.+)$/m.exec(r.sortie)[1];
    assert.deepEqual(etat.ecritures, []);
    assert.equal((await commande("--poser", d, etat, { ESSAI: "false", TAG, APP_TOKEN: "app" })).code, 0);
    assert.deepEqual(etat.ecritures, ["POST git/tags", "POST git/refs"]);
    etat.runs.unshift(run(TAG, d.cible, new Date().toISOString(), { status: "queued" }));
    const depart = await commande("--verifier", d, etat, { TAG });
    assert.equal(depart.code, 0);
    assert.match(depart.recap, /Mise en ligne partie : https:/);
    assert.equal(etat.ecritures.length, 2);
  });
  test("refus : sortie 1, motif au résumé, aucune sortie de job", async () => {
    const d = nouveauDepot();
    const etat = doublure(d);
    const r = await commande("--controler", d, etat, { ESSAI: "false", GITHUB_ACTOR: "autre" });
    assert.equal(r.code, 1);
    assert.equal(r.sortie, "");
    assert.match(r.recap, /❌ Arrêt : acteur refusé/);
  });
});

// ---------------------------------------------------------------- workflow

describe("mise-en-ligne.yml", () => {
  const doc = yaml.load(readFileSync(join(ICI, "../../.github/workflows/mise-en-ligne.yml"), "utf8"));
  const { controle, pose } = doc.jobs;
  const etapes = [...controle.steps, ...pose.steps];

  test("déclenchement manuel seul, essai coché par défaut", () => {
    assert.deepEqual(Object.keys(doc.on), ["workflow_dispatch"]);
    const { inputs } = doc.on.workflow_dispatch;
    assert.equal(inputs.essai.type, "boolean");
    assert.equal(inputs.essai.default, true);
    for (const nom of ["commit", "slug", "accord_du"]) assert.equal(inputs[nom].required, true);
  });
  test("aucune expression dans un script shell", () => {
    for (const { run: commande } of etapes) if (commande) assert.doesNotMatch(commande, /\$\{\{/);
  });
  test("jetons du dépôt en lecture seule ; une permission d'écriture, sur le jeton de l'App", () => {
    assert.deepEqual(doc.permissions, {});
    for (const job of [controle, pose]) {
      assert.deepEqual(job.permissions, { contents: "read", actions: "read", checks: "read" });
    }
    const app = etapes.filter((e) => e.uses?.startsWith("actions/create-github-app-token@"));
    assert.equal(app.length, 1);
    const permissions = Object.entries(app[0].with).filter(([cle]) => cle.startsWith("permission-"));
    assert.deepEqual(permissions, [["permission-contents", "write"]]);
    assert.ok(!JSON.stringify(controle).includes("secrets."));
    assert.equal(controle.environment, undefined);
  });
  test("job de pose ouvert par la seule sortie du contrôle, contrôles refaits avant la clé", () => {
    assert.equal(pose.if, "${{ needs.controle.outputs.poser == 'true' }}");
    assert.equal(pose.needs, "controle");
    const rang = (motif) => pose.steps.findIndex((e) => `${e.run ?? ""}${e.uses ?? ""}`.includes(motif));
    assert.ok(rang("--controler") > 0);
    assert.ok(rang("--controler") < rang("create-github-app-token"));
    assert.ok(rang("create-github-app-token") < rang("--poser"));
    assert.ok(rang("--poser") < rang("--verifier"));
  });
  test("runs en file, jamais annulés", () => {
    assert.deepEqual(doc.concurrency, { group: "mise-en-ligne", "cancel-in-progress": false, queue: "max" });
  });
});
