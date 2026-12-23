// Mise en ligne depuis GitHub Actions (mise-en-ligne.yml), sans le PC de l'owner (mandat LM).
//
//   node scripts/ci/mise-en-ligne.mjs --controler   lecture seule : refuse, ou prépare le tag
//   node scripts/ci/mise-en-ligne.mjs --poser       seule écriture : le tag annoté (jeton de l'App)
//   node scripts/ci/mise-en-ligne.mjs --verifier    lecture seule : release-prod.yml est parti
//
// Ce script ne déploie rien : release-prod.yml part du tag, avec ses propres contrôles et son
// retour arrière. Il ne relance jamais release-prod.yml.
// Un refus, une lecture en échec ou un doute donnent le même résultat : sortie 1, rien n'est posé.
// La preuve de préproduction est celle de release-prod.yml (prod-preprod-evidence.mjs), importée.
import { execFileSync } from "node:child_process";
import { appendFileSync } from "node:fs";
import { resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { checkPreprodEvidence } from "./prod-preprod-evidence.mjs";

export const OWNER = "ak125";
export const RELEASE_WORKFLOW = "release-prod.yml";
const MAIN = "refs/remotes/origin/main";
const SHA = /^[0-9a-f]{40}$/;
const SLUG = /^[a-z0-9]+(?:-[a-z0-9]+)*$/;
const TAG = /^v\d{4}\.\d{2}\.\d{2}-[a-z0-9-]+-[0-9a-f]{7}$/;
const ACCORD = /^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2})(?::(\d{2}))?Z$/;
const JOUR_MS = 24 * 60 * 60 * 1000;

export class Refus extends Error {}
const refuser = (message) => {
  throw new Refus(message);
};
const court = (sha) => sha.slice(0, 9);
// Valeur saisie ou lue, rendue sur une ligne : ni commande de workflow, ni saut de ligne.
const cite = (valeur) => JSON.stringify(String(valeur ?? "")).slice(0, 120);

// ---------------------------------------------------------------- entrées

export function lireAccord(texte, maintenant) {
  const m = ACCORD.exec(texte ?? "");
  if (!m) {
    refuser(
      `accord_du illisible : ${cite(texte)}. Format attendu, en heure UTC : 2026-12-23T17:45Z`,
    );
  }
  const [annee, mois, jour, heure, minute, seconde] = m.slice(1).map((n) => Number(n ?? 0));
  const instant = Date.UTC(annee, mois - 1, jour, heure, minute, seconde);
  const iso = new Date(instant).toISOString().slice(0, 19);
  // Date.UTC reporte un 30 février sur mars : la date relue doit être celle saisie.
  if (iso !== `${texte.slice(0, 16)}:${m[6] ?? "00"}`) {
    refuser(`accord_du illisible : ${cite(texte)} n'est pas une date du calendrier`);
  }
  if (instant > maintenant.getTime()) refuser(`accord_du est dans le futur : ${texte}`);
  if (maintenant.getTime() - instant > JOUR_MS) {
    refuser(`accord_du a plus de 24 heures : ${texte}. Redemander l'accord.`);
  }
  return `${iso}Z`;
}

export function lireDemande(env, maintenant) {
  if (env.GITHUB_EVENT_NAME !== "workflow_dispatch") {
    refuser(`déclencheur refusé : ${cite(env.GITHUB_EVENT_NAME)}`);
  }
  if (env.GITHUB_REF !== "refs/heads/main") {
    refuser(`à lancer depuis main, pas depuis ${cite(env.GITHUB_REF)}`);
  }
  // GITHUB_ACTOR garde l'auteur du premier lancement ; GITHUB_TRIGGERING_ACTOR est celui d'une relance.
  for (const nom of ["GITHUB_ACTOR", "GITHUB_TRIGGERING_ACTOR"]) {
    if (env[nom] !== OWNER) refuser(`acteur refusé (${nom}) : ${cite(env[nom])}`);
  }
  if (env.ESSAI !== "true" && env.ESSAI !== "false") {
    refuser(`essai doit valoir true ou false : ${cite(env.ESSAI)}`);
  }
  const essai = env.ESSAI === "true";
  // Une relance rejouerait un accord déjà utilisé, sans nouveau geste sur le formulaire.
  if (!essai && env.GITHUB_RUN_ATTEMPT !== "1") {
    refuser("relance d'une mise en ligne refusée : lancer un nouveau run");
  }
  if (!SHA.test(env.COMMIT ?? "")) {
    refuser(`commit : SHA complet attendu (40 caractères), reçu ${cite(env.COMMIT)}`);
  }
  if (!SLUG.test(env.SLUG ?? "") || env.SLUG.length > 60) {
    refuser(
      `slug invalide : ${cite(env.SLUG)} (minuscules, chiffres et tirets, 60 caractères au plus)`,
    );
  }
  return { commit: env.COMMIT, slug: env.SLUG, essai, accord: lireAccord(env.ACCORD_DU, maintenant) };
}

export function nomDuTag(slug, commit, maintenant) {
  const parts = Object.fromEntries(
    new Intl.DateTimeFormat("en-CA", {
      timeZone: "Europe/Paris",
      year: "numeric",
      month: "2-digit",
      day: "2-digit",
    })
      .formatToParts(maintenant)
      .map(({ type, value }) => [type, value]),
  );
  return `v${parts.year}.${parts.month}.${parts.day}-${slug}-${commit.slice(0, 7)}`;
}

// ---------------------------------------------------------------- git (lecture)

export function depot(cwd = process.cwd()) {
  // GIT_NO_LAZY_FETCH : sur un clone partiel, un objet absent est une erreur, pas un appel réseau.
  const git = (...args) =>
    execFileSync("git", args, {
      cwd,
      encoding: "utf8",
      maxBuffer: 256 * 1024 * 1024,
      stdio: ["ignore", "pipe", "pipe"],
      env: { ...process.env, GIT_NO_LAZY_FETCH: "1", LC_ALL: "C" },
    });
  const lignes = (...args) => git(...args).split("\n").filter(Boolean);
  const commits = (plage, ...options) =>
    git("log", "-z", "--format=%H%x1f%s%x1f%b", ...options, plage, "--")
      .split("\0")
      .filter(Boolean)
      .map((entree) => {
        const [sha, sujet, corps] = entree.split("\x1f");
        return { sha, sujet, corps };
      });
  return {
    complet: () => git("rev-parse", "--is-shallow-repository").trim() === "false",
    // null si la référence n'existe pas ; toute autre erreur git remonte.
    commitDe(ref) {
      try {
        return git("rev-parse", "--verify", "--quiet", `${ref}^{commit}`).trim();
      } catch (erreur) {
        if (erreur.status === 1) return null;
        throw erreur;
      }
    },
    estAncetre(ancien, recent) {
      try {
        git("merge-base", "--is-ancestor", ancien, recent);
        return true;
      } catch (erreur) {
        if (erreur.status === 1) return false;
        throw erreur;
      }
    },
    tagsQuiContiennent: (sha) => lignes("tag", "--list", "v*", "--contains", sha),
    tagsSur: (sha) => lignes("tag", "--list", "v*", "--points-at", sha),
    dernierTagPose: () => lignes("tag", "--list", "v*", "--sort=-creatordate")[0] ?? null,
    commits,
    fichiersDeWorkflow: (de, a) =>
      lignes("diff", "--name-only", "--no-renames", de, a, "--", ".github/workflows"),
  };
}

// ---------------------------------------------------------------- API GitHub

export function api({ apiUrl, repository, token }, fetchRequest = fetch) {
  for (const [nom, valeur] of Object.entries({ apiUrl, repository, token })) {
    if (!valeur) refuser(`variable requise absente : ${nom}`);
  }
  return async (methode, chemin, corps) => {
    const reponse = await fetchRequest(`${apiUrl}/repos/${repository}/${chemin}`, {
      method: methode,
      headers: {
        Accept: "application/vnd.github+json",
        Authorization: `Bearer ${token}`,
        "X-GitHub-Api-Version": "2022-11-28",
      },
      ...(corps ? { body: JSON.stringify(corps) } : {}),
      signal: AbortSignal.timeout(15000),
    });
    const texte = await reponse.text();
    let json = null;
    try {
      json = JSON.parse(texte);
    } catch {
      // Corps vide ou non JSON : le statut suffit à décider.
    }
    return { statut: reponse.status, json };
  };
}

async function lireRuns(appel) {
  const { statut, json } = await appel(
    "GET",
    `actions/workflows/${RELEASE_WORKFLOW}/runs?per_page=100`,
  );
  if (statut !== 200 || !Array.isArray(json?.workflow_runs)) {
    refuser(`runs de ${RELEASE_WORKFLOW} illisibles (HTTP ${statut})`);
  }
  return json.workflow_runs;
}

// ---------------------------------------------------------------- référence en PROD

// Dernière version en ligne = le run de release-prod.yml en succès démarré le plus récemment :
// un run qui échoue remet l'image précédente, et une remise en ligne d'un ancien tag est un run
// de plus sur ce tag. Les tags essayés après elle comptent aussi : leur retour arrière a pu échouer.
export function referenceEnLigne(runs) {
  if (runs.length === 0) refuser(`aucun run de ${RELEASE_WORKFLOW} : liste douteuse`);
  for (const run of runs) {
    if (run.status !== "completed") {
      refuser(`une mise en PROD est en cours : ${cite(run.head_branch)} (${cite(run.status)})`);
    }
    if (Number.isNaN(Date.parse(run.run_started_at))) {
      refuser(`run ${cite(run.id)} de ${RELEASE_WORKFLOW} sans date de départ lisible`);
    }
  }
  const recents = [...runs].sort(
    (a, b) => Date.parse(b.run_started_at) - Date.parse(a.run_started_at),
  );
  const rang = recents.findIndex((run) => run.conclusion === "success");
  if (rang < 0) refuser(`aucune mise en ligne réussie parmi les ${runs.length} derniers runs`);
  // Un run lancé sur une branche est refusé par release-prod.yml avant tout déploiement.
  const essayes = recents.slice(0, rang).filter((run) => /^v[^/]*$/.test(run.head_branch ?? ""));
  return { enLigne: recents[rang], essayes };
}

function verifierDescendance(git, commit, runs) {
  const { enLigne, essayes } = referenceEnLigne(runs);
  for (const run of [enLigne, ...essayes]) {
    const tag = run.head_branch;
    const sha = git.commitDe(`refs/tags/${tag}`);
    if (!sha || sha !== run.head_sha) {
      refuser(`le tag ${cite(tag)} ne correspond pas à son run ${RELEASE_WORKFLOW} (absent ou déplacé)`);
    }
    if (!git.estAncetre(sha, commit)) {
      refuser(
        `${court(commit)} ne descend pas de ${tag} : il retirerait des corrections déjà mises en ligne`,
      );
    }
  }
  // Témoin d'une liste de runs périmée : le dernier tag posé doit y figurer.
  const dernier = git.dernierTagPose();
  if (!runs.some((run) => run.head_branch === dernier)) {
    refuser(`le dernier tag posé, ${cite(dernier)}, n'a aucun run ${RELEASE_WORKFLOW} visible`);
  }
  return { tag: enLigne.head_branch, sha: enLigne.head_sha, essayes: essayes.map((r) => r.head_branch) };
}

// ---------------------------------------------------------------- annulations (revert)

const sansNumero = (titre) => titre.replace(/(?:\s*\(#\d+\))+$/, "").trim();
const TITRE_GENERE = /^(Revert|Reapply)\s+"(.*)"$/i;
const TITRE_LIBRE =
  /^(?:\w+(?:\([^)]*\))?!?:\s*)?(?:revert|reapply|annul|rollback|roll back|retour arri[èe]re)/i;

// Commits visés par un message d'annulation. null = annulation sans cible reconnue.
export function ciblesAnnulees({ sujet, corps = "" }) {
  const cibles = [];
  const texte = `${sujet}\n${corps}`;
  for (const m of texte.matchAll(/this\s+reverts\s+commits?\s+([0-9a-f]*)/gi)) {
    if (m[1].length < 7) return null;
    cibles.push({ type: "sha", valeur: m[1].toLowerCase() });
  }
  for (const m of texte.matchAll(/\b(?:reverts?|annule)\s+(?:[\w.-]+\/[\w.-]+)?#(\d+)/gi)) {
    cibles.push({ type: "pr", valeur: m[1] });
  }
  const titre = TITRE_GENERE.exec(sansNumero(sujet));
  if (titre) {
    // git nomme « Reapply "X" » l'annulation de « Revert "X" ».
    const vise = titre[1].toLowerCase() === "reapply" ? `Revert "${titre[2]}"` : titre[2];
    cibles.push({ type: "titre", valeur: sansNumero(vise) });
  }
  if (cibles.length === 0 && TITRE_LIBRE.test(sujet)) return null;
  return cibles;
}

function designe({ type, valeur }, commit) {
  if (type === "sha") return commit.sha.startsWith(valeur);
  if (type === "pr") {
    return (
      commit.sujet.endsWith(`(#${valeur})`) ||
      commit.sujet.startsWith(`Merge pull request #${valeur} `)
    );
  }
  const coupe = /(?:…|\.\.\.)$/.exec(valeur);
  const sujet = sansNumero(commit.sujet);
  return coupe ? sujet.startsWith(valeur.slice(0, coupe.index)) : sujet === valeur;
}

// Refuse si un commit postérieur annule un commit de la mise en ligne. Une cible hors de la mise
// en ligne n'est écartée que si elle est retrouvée ailleurs dans main : sinon c'est un doute.
export function refuserAnnulations({ posterieurs, inclus, main }) {
  for (const commit of posterieurs) {
    const nom = `${court(commit.sha)} ${cite(commit.sujet)}`;
    const cibles = ciblesAnnulees(commit);
    if (cibles === null) {
      refuser(`${nom} ressemble à une annulation, sans dire laquelle : doute, rien n'est mis en ligne`);
    }
    for (const cible of cibles) {
      const touche = inclus.find((c) => designe(cible, c));
      if (touche) {
        refuser(`${nom}, arrivé après, annule ${court(touche.sha)} ${cite(touche.sujet)}, compris dans la mise en ligne`);
      }
    }
    for (const cible of cibles) {
      if (!main.some((c) => designe(cible, c))) {
        refuser(`${nom} annule ${cite(cible.valeur)}, introuvable dans main : doute, rien n'est mis en ligne`);
      }
    }
  }
}

// ---------------------------------------------------------------- contrôles

export async function controler({ env, maintenant, git, fetchRequest = fetch }) {
  const demande = lireDemande(env, maintenant);
  const { commit } = demande;

  if (!git.complet()) refuser("historique Git incomplet");
  if (!git.commitDe(MAIN)) refuser("main illisible");
  if (!git.commitDe(commit)) refuser(`${commit} n'existe pas dans le dépôt`);
  if (!git.estAncetre(commit, MAIN)) refuser(`${court(commit)} n'est pas sur main`);
  const poses = git.tagsSur(commit);
  if (poses.length) refuser(`${court(commit)} est déjà tagué : ${poses.join(", ")}`);
  const contenants = git.tagsQuiContiennent(commit);
  if (contenants.length) {
    refuser(`${court(commit)} est déjà contenu dans ${contenants.slice(-3).join(", ")}`);
  }
  const tag = nomDuTag(demande.slug, commit, maintenant);
  if (git.commitDe(`refs/tags/${tag}`)) refuser(`le tag ${tag} existe déjà`);

  const acces = {
    apiUrl: env.GITHUB_API_URL,
    repository: env.GITHUB_REPOSITORY,
    token: env.GITHUB_TOKEN,
  };
  const reference = verifierDescendance(git, commit, await lireRuns(api(acces, fetchRequest)));

  const posterieurs = git.commits(`${commit}..${MAIN}`);
  refuserAnnulations({
    posterieurs,
    inclus: git.commits(`${reference.sha}..${commit}`),
    main: git.commits(MAIN),
  });

  const preuve = await checkPreprodEvidence({ ...acces, sha: commit }, fetchRequest);
  if (!preuve.run) refuser(`aucun run ci.yml (push sur main) pour ${court(commit)}`);
  if (!preuve.ok) {
    refuser(
      `préproduction pas entièrement verte : ${preuve.rows.map(({ name, state }) => `${name} = ${state}`).join(" ; ")}`,
    );
  }

  return {
    ...demande,
    tag,
    reference,
    preuve: preuve.run.html_url,
    contenu: git.commits(`${reference.sha}..${commit}`, "--first-parent"),
    apres: git.commits(`${commit}..${MAIN}`, "--first-parent"),
    workflows: git.fichiersDeWorkflow(reference.sha, commit),
  };
}

// Les titres de commits sont du texte libre : rendus inertes en Markdown et en HTML.
const inerte = (texte) =>
  texte.replace(/[&<>]/g, (c) => `&#${c.charCodeAt(0)};`).replace(/[\\`*_[\]|~@]/g, "\\$&");
const liste = (commits) =>
  commits.map(({ sha, sujet }) => `- ${court(sha)} ${inerte(sujet)}`).join("\n") || "- aucun";

export function resume(plan) {
  const lignes = [
    `## ${plan.essai ? "Essai à blanc : rien ne sera posé" : "Mise en ligne demandée"}`,
    "",
    `- Tag prévu : **${plan.tag}**`,
    `- Commit : ${plan.commit}`,
    `- Accord du : ${plan.accord} (heure déclarée au lancement)`,
    `- En ligne aujourd'hui : ${plan.reference.tag}`,
    `- Préproduction verte : ${plan.preuve}`,
  ];
  if (plan.reference.essayes.length) {
    lignes.push(
      `- ⚠️ Mise en ligne non aboutie depuis : ${plan.reference.essayes.join(", ")}. Son contenu est compté ci-dessous.`,
    );
  }
  if (plan.workflows.length) {
    lignes.push(
      `- ⚠️ ${plan.workflows.length} fichier(s) de workflow modifié(s) : GitHub peut refuser le tag à l'App, qui n'a pas la permission Workflows.`,
    );
  }
  lignes.push(
    "",
    `### Ce qui part en ligne : ${plan.contenu.length} commit(s) depuis ${plan.reference.tag}`,
    "",
    liste(plan.contenu),
    "",
    `### Arrivés sur main après ce commit, non compris : ${plan.apres.length}`,
    "",
    liste(plan.apres),
    "",
  );
  return lignes.join("\n");
}

// ---------------------------------------------------------------- pose du tag

const attendre = (ms) => new Promise((fin) => setTimeout(fin, ms));

export async function poser({ env, maintenant, fetchRequest = fetch, pause = attendre }) {
  const { commit, slug, accord, essai } = lireDemande(env, maintenant);
  if (essai) refuser("essai à blanc : aucune écriture");
  const tag = env.TAG ?? "";
  if (!TAG.test(tag) || !tag.endsWith(`-${slug}-${commit.slice(0, 7)}`)) {
    refuser(`tag inattendu : ${cite(tag)}`);
  }
  const appel = api(
    { apiUrl: env.GITHUB_API_URL, repository: env.GITHUB_REPOSITORY, token: env.APP_TOKEN },
    fetchRequest,
  );
  const lireTag = () => appel("GET", `git/ref/tags/${tag}`);

  const avant = await lireTag();
  if (avant.statut !== 404) refuser(`le tag ${tag} existe déjà ou est illisible (HTTP ${avant.statut})`);

  const objet = await appel("POST", "git/tags", {
    tag,
    message: `PROD : ${slug}\n\nAccord du ${accord}. Run ${env.GITHUB_RUN_ID}.\n`,
    object: commit,
    type: "commit",
    // Date explicite : l'ordre des tags se lit sur elle.
    tagger: {
      name: "automecanik-actions[bot]",
      email: "automecanik-actions[bot]@users.noreply.github.com",
      date: `${maintenant.toISOString().slice(0, 19)}Z`,
    },
  });
  if (objet.statut !== 201 || objet.json?.object?.sha !== commit || !SHA.test(objet.json?.sha ?? "")) {
    refuser(`objet tag refusé par GitHub (HTTP ${objet.statut}) : rien n'est posé`);
  }

  // Sans permission Workflows, GitHub peut répondre 500, 502 ou 422 par intermittence sur un dépôt
  // à nombreux workflows (community/discussions/121875). La référence est relue après chaque essai :
  // un essai de plus seulement si elle est absente.
  for (let essaiNo = 1; ; essaiNo += 1) {
    let statut;
    try {
      ({ statut } = await appel("POST", "git/refs", { ref: `refs/tags/${tag}`, sha: objet.json.sha }));
    } catch (erreur) {
      statut = erreur.name;
    }
    // 201 : posé. Une relecture immédiate peut être en retard et répondre 404 à tort.
    if (statut === 201) return { tag, commit };
    const lu = await lireTag().catch((erreur) => ({ statut: erreur.name }));
    if (lu.statut === 200 && lu.json?.object?.type === "tag" && lu.json.object.sha === objet.json.sha) {
      return { tag, commit };
    }
    if (lu.statut !== 404) {
      refuser(`état du tag ${tag} inconnu (${lu.statut}) : regarder la page des tags avant tout nouvel essai`);
    }
    const passager = statut === 422 || typeof statut !== "number" || statut >= 500;
    if (!passager || essaiNo === 3) {
      refuser(
        `tag refusé par GitHub (${statut}) : rien n'est posé. L'App n'a pas la permission Workflows, cause possible`,
      );
    }
    await pause(5000 * essaiNo);
  }
}

// Le tag posé par l'App doit avoir déclenché release-prod.yml. Ne relance rien.
export async function verifierDepart({ env, fetchRequest = fetch, pause = attendre, essais = 18 }) {
  const { TAG: tag, COMMIT: commit } = env;
  const appel = api(
    { apiUrl: env.GITHUB_API_URL, repository: env.GITHUB_REPOSITORY, token: env.GITHUB_TOKEN },
    fetchRequest,
  );
  for (let i = 0; i < essais; i += 1) {
    if (i > 0) await pause(10000);
    let runs = [];
    try {
      runs = await lireRuns(appel);
    } catch {
      // Lecture en échec : essai suivant ; sans aucune lecture probante, la fin est un échec.
    }
    const run = runs.find(
      (r) => r.event === "push" && r.head_branch === tag && r.head_sha === commit,
    );
    if (run) return run.html_url;
  }
  return refuser(
    `le tag ${tag} est posé, mais aucun run ${RELEASE_WORKFLOW} n'est visible : regarder l'onglet Actions, ne pas relancer ce workflow`,
  );
}

// ---------------------------------------------------------------- ligne de commande

async function main() {
  const { env } = process;
  const publier = (texte) => {
    console.log(texte);
    if (env.GITHUB_STEP_SUMMARY) appendFileSync(env.GITHUB_STEP_SUMMARY, `${texte}\n`);
  };
  const mode = process.argv[2];
  try {
    if (mode === "--controler") {
      const plan = await controler({ env, maintenant: new Date(), git: depot() });
      publier(resume(plan));
      // Seule la chaîne exacte « true » ouvre le job de pose.
      if (env.GITHUB_OUTPUT) appendFileSync(env.GITHUB_OUTPUT, `tag=${plan.tag}\nposer=${!plan.essai}\n`);
    } else if (mode === "--poser") {
      const { tag, commit } = await poser({ env, maintenant: new Date() });
      publier(`Tag posé : **${tag}** sur ${commit}`);
    } else if (mode === "--verifier") {
      publier(`Mise en ligne partie : ${await verifierDepart({ env })}`);
    } else {
      refuser("usage : --controler | --poser | --verifier");
    }
  } catch (erreur) {
    const motif =
      erreur instanceof Refus ? erreur.message : `lecture en échec, arrêt : ${cite(erreur.message)}`;
    publier(`❌ Arrêt : ${motif}`);
    process.exitCode = 1;
  }
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) await main();
