#!/usr/bin/env node
// Train de fusion (mandat HY) : met à jour avec main, une PR à la fois, les PR que leur circuit
// autorise déjà à fusionner, et dit si l'accord de l'owner vaut encore après cette mise à jour.
//
//   node scripts/ci/merge-train.mjs --accord --pr <n> --head <sha>   accord de l'owner sur cette tête
//   node scripts/ci/merge-train.mjs --plan                          plan du passage, lecture seule
//   node scripts/ci/merge-train.mjs --execute --plan-file <f>       applique le plan (workflow seul)
//
// Ce script ne fusionne rien, n'arme rien et n'approuve rien. Ses seules écritures sont la mise à
// jour d'une branche de PR avec main et un commentaire par PR (voir ECRITURES). L'armement reste au
// workflow des circuits, la fusion à GitHub quand les contrôles requis sont verts.
// Le circuit d'une PR vient de merge-circuit.mjs, les contrôles requis de la protection de main :
// rien n'est recopié ici. Aucun état n'est gardé entre deux passages : tout est relu.
//
// Accord reporté d'une tête A (approuvée) à une tête B. Il faut les deux :
//   1. B ne s'obtient de A que par des fusions de main, et chacune a exactement l'arbre que Git
//      calcule seul : une retouche glissée dans le commit de fusion est vue ;
//   2. l'empreinte du diff propre de la PR est la même pour A et pour B.
// Toute lecture impossible vaut accord non reporté.
import { spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import { appendFileSync, readFileSync, realpathSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const HERE = dirname(fileURLToPath(import.meta.url));
const CHECK_CIRCUIT = "🚦 Circuit de fusion";
// Un passage complet des contrôles prend 6 à 8 minutes (relevé du 2026-12-11).
const MAX_WAIT_MINUTES = 60;
const MAX_MAIN_MERGES = 50;
const SHA = /^[0-9a-f]{40}$/;
const MARQUEUR = "<!-- merge-train -->";

// ─── Git : objets seulement, jamais l'arbre de travail, configuration de la machine ignorée ───

export function createGit(cwd) {
  const env = {
    ...process.env, GIT_CONFIG_NOSYSTEM: "1", GIT_CONFIG_GLOBAL: "/dev/null",
    GIT_TERMINAL_PROMPT: "0", GIT_NO_REPLACE_OBJECTS: "1", LC_ALL: "C",
  };
  const run = (args, ok = [0]) => {
    const r = spawnSync("git", args, { cwd, env, maxBuffer: 1 << 29 });
    if (r.error) throw r.error;
    if (!ok.includes(r.status)) throw new Error(`git ${args[0]} : code ${r.status} : ${String(r.stderr).trim().slice(0, 300)}`);
    return { status: r.status, out: r.stdout };
  };
  const text = (args, ok) => run(args, ok).out.toString("utf8").trim();
  return {
    run, text,
    isAncestor: (a, b) => run(["merge-base", "--is-ancestor", a, b], [0, 1]).status === 0,
    parents: (c) => text(["rev-list", "--parents", "-n", "1", c]).split(" ").slice(1),
    // Arbre de la fusion automatique, ou null en cas de conflit.
    mergeTree: (a, b) => {
      const r = run(["merge-tree", "--write-tree", "--no-messages", a, b], [0, 1]);
      return r.status === 0 ? r.out.toString("utf8").trim() : null;
    },
  };
}

/**
 * Empreinte du diff propre de la PR : base de fusion avec main → tête.
 * On garde tout ce que la PR change (chemins, modes, lignes, blancs, octets des fichiers déclarés
 * binaires) et les trois lignes de contexte. On retire ce que main déplace sans toucher à la PR :
 * numéros de ligne et identifiants de blobs. git patch-id --stable ignore les blancs et ne voit
 * pas le contenu des fichiers marqués "binary" dans .gitattributes (les SVG, par exemple).
 */
export function ownDiffFingerprint(git, head, main) {
  const bases = git.text(["merge-base", "--all", main, head]).split("\n").filter(Boolean);
  if (bases.length !== 1) throw new Error(`${bases.length} bases de fusion avec main : il en faut une`);
  const diff = git.run([
    "diff-tree", "-r", "-p", "--text", "--full-index", "--no-renames", "--no-ext-diff", "--no-textconv",
    "--no-color", "--diff-algorithm=myers", "--no-indent-heuristic", "-U3", "--inter-hunk-context=0",
    "--ignore-submodules=none", "--submodule=short", "--src-prefix=a/", "--dst-prefix=b/", bases[0], head,
  ]).out;
  if (diff.length === 0) throw new Error("diff propre vide");
  // Une ligne de contenu commence toujours par "+", "-", " " ou "\" : ces deux en-têtes sont sans équivoque.
  // Fin de ligne écrite en toutes lettres : avec le drapeau m, un retour chariot suivi de « @@ » passerait pour un en-tête.
  const stable = diff.toString("latin1")
    .replace(/(^|\n)index [0-9a-f]+\.\.[0-9a-f]+/g, "$1index")
    .replace(/(^|\n)@@ [^\n]*/g, "$1@@");
  return createHash("sha256").update(stable, "latin1").digest("hex");
}

/** L'accord donné sur la tête "from" vaut-il pour la tête "to" ? → { ok, reason, fingerprint, unread } */
export function carriedApproval(git, from, to, main) {
  const non = (reason) => ({ ok: false, reason, fingerprint: null });
  try {
    if (!SHA.test(from) || !SHA.test(to)) return non("tête illisible");
    let merges = 0;
    for (let c = to; c !== from; merges += 1) {
      const court = c.slice(0, 8);
      if (merges >= MAX_MAIN_MERGES) return non(`plus de ${MAX_MAIN_MERGES} fusions depuis la tête approuvée`);
      const parents = git.parents(c);
      // Tête réécrite (rebase, amend) : on remonte sur un commit ordinaire sans croiser la tête approuvée.
      if (parents.length !== 2) return non(`${court} n'est pas une fusion de main (commit ajouté ou tête réécrite)`);
      const [prev, merged] = parents;
      if (!git.isAncestor(merged, main)) return non(`${court} fusionne autre chose que main`);
      if (git.mergeTree(prev, merged) !== git.text(["rev-parse", `${c}^{tree}`])) {
        return non(`${court} ne correspond pas à la fusion automatique de main (conflit résolu ou contenu ajouté à la main)`);
      }
      c = prev;
    }
    const avant = ownDiffFingerprint(git, from, main);
    const apres = ownDiffFingerprint(git, to, main);
    if (avant !== apres) return non("le diff propre de la PR a changé : main a modifié les mêmes lignes ou leurs voisines");
    return { ok: true, reason: `${merges} fusion(s) de main, diff propre identique`, fingerprint: apres };
  } catch (e) {
    return { ...non(`vérification impossible (${e.message})`), unread: true };
  }
}

// ─── Accord de l'owner ───

const DECISIVE = new Set(["APPROVED", "CHANGES_REQUESTED", "DISMISSED"]);

/**
 * → { valid, mode: "exact"|"empreinte"|null, at, from, reason, cancelled }
 * "exact" est la règle des circuits, inchangée. "empreinte" ne sert que si l'owner n'a rien dit sur
 * cette tête et que son dernier avis, toutes têtes confondues, est une approbation.
 */
export function ownerApproval({ reviews, head, owner, carry }) {
  const avis = reviews.filter((r) => r.user?.login === owner && DECISIVE.has(r.state));
  const rien = (reason, cancelled = false, from = null) => ({ valid: false, mode: null, at: null, from, reason, cancelled });
  const surTete = avis.filter((r) => r.commit_id === head).at(-1);
  if (surTete) {
    if (surTete.state !== "APPROVED") return rien("dernier avis de l'owner sur cette tête : pas une approbation");
    return { valid: true, mode: "exact", at: surTete.submitted_at, from: head, reason: "approbation sur la tête exacte", cancelled: false };
  }
  const dernier = avis.at(-1);
  if (!dernier) return rien("aucune revue de l'owner");
  if (dernier.state !== "APPROVED") return rien("dernier avis de l'owner : pas une approbation");
  const r = carry(dernier.commit_id, head);
  // Lecture impossible : pas d'accord, mais rien n'est déclaré annulé ; le passage suivant relit.
  if (!r.ok) return rien(r.reason, !r.unread, dernier.commit_id);
  return { valid: true, mode: "empreinte", at: dernier.submitted_at, from: dernier.commit_id, reason: r.reason, fingerprint: r.fingerprint, cancelled: false };
}

// ─── Sélection : fonctions pures ───

// Une relance ne supplante que le même contrôle de la même source.
// Sans identité de workflow complète, conserver chaque résultat.
function currentChecks(runs) {
  const groups = new Map();
  const current = [];
  for (const run of runs) {
    if (run.ambiguous || run.classic || !run.workflow || !run.event || !run.app?.id ||
        !Number.isSafeInteger(run.runNumber) || run.runNumber <= 0) {
      current.push(run);
      continue;
    }
    const key = JSON.stringify([run.name, run.app.id, run.workflow, run.event]);
    if (!groups.has(key)) groups.set(key, []);
    groups.get(key).push(run);
  }
  for (const group of groups.values()) {
    // Deux tâches de même nom dans une exécution rendent toute correspondance
    // incertaine avec les autres exécutions de cette source.
    if (new Set(group.map(r => r.runNumber)).size < group.length) {
      current.push(...group);
      continue;
    }
    // Une relance tardive reste visible si les deux ordres divergent.
    // Seule la copie du groupe est triée, jamais les données de l’appelant.
    let newest = 0;
    let newestSuccess = 0;
    for (const run of group.sort((a, b) => b.id - a.id)) {
      // Un succès ultérieur ne termine pas une tâche encore active.
      // Hors circuit, un contrôle neutre ou ignoré peut suffire seul.
      // Seul un succès de cette source résout un échec précédent.
      if (run.status === "completed") {
        const success = run.conclusion === "success";
        const failure = !success && !["skipped", "neutral"].includes(run.conclusion);
        const supersededBy = failure && run.name !== CHECK_CIRCUIT ? newestSuccess : newest;
        if (success) newestSuccess = Math.max(newestSuccess, run.runNumber);
        if (run.runNumber < supersededBy) continue;
      }
      newest = Math.max(newest, run.runNumber);
      current.push(run);
    }
  }
  return current;
}

/** Contrôles requis sur une tête : { failed[], missing[], circuit: "success"|"failure"|"pending" } */
export function requiredState(required, runs) {
  const current = currentChecks(runs);
  const etat = (rule) => {
    const circuit = rule.context === CHECK_CIRCUIT;
    const matches = current.filter((r) => r.name === rule.context &&
      (rule.app_id == null || (!r.classic && r.app?.id === rule.app_id)));
    let pending = !matches.length || (circuit && !matches.some((r) => !r.classic));
    for (const run of matches) {
      if (run.status !== "completed") pending = true;
      else if (run.conclusion !== "success" &&
        (circuit || run.classic || !["skipped", "neutral"].includes(run.conclusion))) return "failure";
      else if (run.ambiguous) pending = true;
    }
    return pending ? "pending" : "success";
  };
  const autres = required.filter((c) => c.context !== CHECK_CIRCUIT);
  return {
    failed: autres.filter((c) => etat(c) === "failure").map((c) => c.context),
    missing: autres.filter((c) => etat(c) === "pending").map((c) => c.context),
    circuit: etat(required.find((c) => c.context === CHECK_CIRCUIT) ?? { context: CHECK_CIRCUIT }),
  };
}

/** Date de l'autorisation déjà donnée par le circuit, ou null. Élevé : accord de l'owner. Autres : fusion armée. */
function authorizedAt(pr) {
  if (pr.circuit === "eleve") return pr.approval.valid ? pr.approval.at : null;
  return pr.armedAt && pr.checks.circuit !== "failure" ? pr.armedAt : null;
}

/** → { attend, file[], sorties[], annulees[] }. "attend" non nul : une PR est en cours, rien d'autre n'est mis à jour. */
export function planTrain(prs, { now, maxWaitMinutes = MAX_WAIT_MINUTES }) {
  const admises = prs.filter((p) => !p.draft && p.base === "main" && p.sameRepo);
  const annulees = admises.filter((p) => p.circuit === "eleve" && p.approval.cancelled);
  const autorisees = admises.map((p) => ({ ...p, at: authorizedAt(p) })).filter((p) => p.at)
    .sort((a, b) => Date.parse(a.at) - Date.parse(b.at) || a.number - b.number);
  const enCours = [];
  const file = [];
  const sorties = [];
  for (const p of autorisees) {
    const sortir = (motif, detail) => sorties.push({ ...p, motif, detail });
    // La date d'un commit est déclarée par son auteur : dans le futur, elle ne compte pas.
    const tete = Date.parse(p.headDate);
    const depuis = Math.max(tete <= now ? tete : 0, Date.parse(p.at));
    const tropLong = now - depuis > maxWaitMinutes * 60_000;
    if (p.checks.failed.length) sortir("controles", p.checks.failed.join(", "));
    else if (p.behind && p.conflict) sortir("conflit", "");
    else if (!p.behind) tropLong ? sortir("delai", p.checks.missing.join(", ")) : enCours.push(p);
    else if (p.checks.missing.length && tropLong) sortir("delai", p.checks.missing.join(", "));
    // Faible et moyen : sur une tête neuve, le circuit n'a pas encore rendu son avis.
    else if (p.circuit !== "eleve" && p.checks.circuit === "pending") tropLong ? sortir("delai", CHECK_CIRCUIT) : enCours.push(p);
    else file.push(p);
  }
  return { attend: enCours[0] ?? null, file: enCours.length ? [] : file, sorties, annulees };
}

// ─── Commentaire unique par PR ───

const court = (sha) => "`" + sha.slice(0, 8) + "`";
const MOTIFS = {
  conflit: () => "conflit avec main. Rien n'a été forcé : résoudre le conflit sur la branche. En circuit élevé, une nouvelle approbation sera demandée.",
  controles: (d) => `contrôles requis en échec ou annulés : ${d}. Corriger, ou relancer ces contrôles.`,
  delai: (d) => `toujours pas fusionnée après ${MAX_WAIT_MINUTES} minutes. ${d ? `Contrôles sans résultat : ${d}.` : "Contrôles rendus, mais fusion non armée ou refusée par GitHub. En circuit élevé, une nouvelle approbation relance le circuit."}`,
  refus: (d) => `GitHub a refusé la mise à jour : ${d}`,
  retrait: () => "elle n'est plus autorisée à fusionner par son circuit.",
};

/** Message d'un état du train : { cle, titre, texte }. La clé change quand il y a du nouveau à dire. */
export function trainMessage(etat, p) {
  switch (etat) {
    case "maj":
      return { cle: `maj:${p.newHead}`, titre: "mise à jour avec main", texte: `Sélectionnée, puis mise à jour avec main : ${court(p.headSha)} → ${p.newHead ? court(p.newHead) : "tête en attente"}. Contrôles en attente.` };
    case "attente":
      return { cle: `attente:${p.headSha}`, titre: "en cours", texte: p.approval?.mode === "empreinte"
        ? `Accord de l'owner conservé de ${court(p.approval.from)} à ${court(p.headSha)} : ${p.approval.reason} (empreinte \`${p.approval.fingerprint.slice(0, 16)}\`). Fusion dès que les contrôles requis sont verts.`
        : `À jour avec main sur ${court(p.headSha)}. Fusion dès que les contrôles requis sont verts.` };
    case "annulee":
      return { cle: `annulee:${p.headSha}`, titre: "accord annulé", texte: `L'accord de l'owner donné sur ${court(p.approval.from)} ne vaut pas pour ${court(p.headSha)} : ${p.approval.reason}. Une nouvelle approbation est nécessaire.` };
    case "sortie":
      return { cle: `sortie:${p.motif}:${p.headSha}`, titre: "sortie du train", texte: `Sortie du train sur ${court(p.headSha)} : ${MOTIFS[p.motif](p.detail)}` };
    case "fusionnee":
      return { cle: "fusionnee", titre: "fusionnée", texte: "Fusionnée dans main." };
    default:
      throw new Error(`état inconnu : ${etat}`);
  }
}

const CLE = /<!-- merge-train:cle=(\S+) -->/;
const commentKey = (body) => CLE.exec(body ?? "")?.[1] ?? null;

/** Corps du commentaire ; les étapes déjà écrites sont gardées (dix dernières). Null : rien de nouveau. */
export function renderComment(message, previous, nowIso) {
  if (commentKey(previous) === message.cle) return null;
  const etapes = (previous ?? "").split("\n").filter((l) => l.startsWith("- "));
  etapes.push(`- ${nowIso.slice(0, 16).replace("T", " ")} UTC : ${message.texte}`);
  return [
    MARQUEUR, `<!-- merge-train:cle=${message.cle} -->`, `**Train de fusion : ${message.titre}**`, "",
    ...etapes.slice(-10), "",
    "Le train met la branche à jour avec main. Il n'approuve rien et ne fusionne rien : les circuits décident.",
  ].join("\n");
}

// ─── GitHub ───

// Seules écritures possibles. Tout autre appel non GET est refusé avant de partir.
const ECRITURES = [
  ["PUT", /^repos\/[^/]+\/[^/]+\/pulls\/\d+\/update-branch$/],
  ["POST", /^repos\/[^/]+\/[^/]+\/issues\/\d+\/comments$/],
  ["PATCH", /^repos\/[^/]+\/[^/]+\/issues\/comments\/\d+$/],
];
export const writeAllowed = (method, path) => ECRITURES.some(([m, re]) => m === method && re.test(path));

const OPEN_PULLS = `query($repoOwner:String!,$name:String!,$owner:String!,$endCursor:String){repository(owner:$repoOwner,name:$name){pullRequests(states:OPEN,first:50,after:$endCursor){pageInfo{hasNextPage endCursor} nodes{number isDraft baseRefName headRefOid isCrossRepository autoMergeRequest{enabledAt} reviews(author:$owner){totalCount} commits(last:1){nodes{commit{committedDate}}}}}}}`;

// Lecture bornée aux contextes du commit demandé. Un nom de workflow n'est pas un identifiant.
const CHECKS = `query($repoOwner:String!, $name:String!, $sha:GitObjectID!, $endCursor:String) {
  repository(owner:$repoOwner, name:$name) {
    object(oid:$sha) {
      ... on Commit {
        oid
        associatedPullRequests(first:1) { totalCount nodes { number } }
        statusCheckRollup {
          contexts(first:100, after:$endCursor) {
            totalCount
            pageInfo { hasNextPage endCursor }
            nodes {
              __typename
              ... on CheckRun {
                databaseId name status conclusion
                checkSuite {
                  app { databaseId }
                  matchingPullRequests(first:1) { totalCount nodes { number } }
                  workflowRun { event runNumber workflow { id } }
                }
              }
              ... on StatusContext { context state }
            }
          }
        }
      }
    }
  }
}`;

// Un même SHA peut servir plusieurs PR. Une association absente, multiple
// ou contradictoire ne prouve ni un succès ni le remplacement d'un échec.
function onlyPR(link, number) {
  return link?.totalCount === 1 && Array.isArray(link.nodes) &&
    link.nodes.length === 1 && link.nodes[0]?.number === number;
}

export function readChecks(sha, pages, number) {
  const invalid = () => { throw new Error("contrôles GitHub incomplets ou incohérents"); };
  if (!Number.isSafeInteger(number) || number <= 0 || !SHA.test(sha) || !Array.isArray(pages) || !pages.length) invalid();
  const ids = new Set();
  const cursors = new Set();
  const runs = [];
  let total;
  let unique = true;
  for (const [i, page] of pages.entries()) {
    const commit = page.data?.repository?.object;
    if (Object.hasOwn(page, "errors") || commit?.oid !== sha) invalid();
    if (!onlyPR(commit.associatedPullRequests, number)) unique = false;
    if (commit.statusCheckRollup === null && pages.length === 1) return [];
    const ctx = commit.statusCheckRollup?.contexts;
    const next = i + 1 < pages.length;
    if (!Number.isSafeInteger(ctx?.totalCount) || !Array.isArray(ctx.nodes) ||
      ctx.pageInfo?.hasNextPage !== next || (i && ctx.totalCount !== total)) invalid();
    total = ctx.totalCount;
    const cursor = ctx.pageInfo.endCursor;
    if (next && (!ctx.nodes.length || !cursor || cursors.has(cursor))) invalid();
    cursors.add(cursor);
    for (const node of ctx.nodes) {
      if (node?.__typename === "StatusContext") {
        if (!node.context || !node.state) invalid();
        const pending = ["EXPECTED", "PENDING"].includes(node.state);
        runs.push({ classic: true, name: node.context, status: pending ? "pending" : "completed",
          conclusion: node.state.toLowerCase() });
        continue;
      }
      const id = node?.databaseId;
      if (node?.__typename !== "CheckRun" || !node.name || !node.status ||
        !Number.isSafeInteger(id) || id <= 0 || ids.has(id)) invalid();
      ids.add(id);
      const workflow = node.checkSuite?.workflowRun;
      runs.push({ id, ambiguous: !onlyPR(node.checkSuite?.matchingPullRequests, number), name: node.name, status: node.status.toLowerCase(),
        conclusion: node.conclusion?.toLowerCase(), app: { id: node.checkSuite?.app?.databaseId },
        event: workflow?.event, runNumber: workflow?.runNumber, workflow: workflow?.workflow?.id });
    }
  }
  if (runs.length !== total) invalid();
  // Une ambiguïté sur une seule page vaut pour l'ensemble du commit.
  if (!unique) for (const run of runs) run.ambiguous = true;
  return runs;
}

export function createGitHub({ repo, bot, readOnly = true }) {
  const gh = (args, input) => {
    const r = spawnSync("gh", args, { encoding: "utf8", input, maxBuffer: 1 << 28 });
    if (r.error) throw r.error;
    if (r.status !== 0) throw new Error(`${r.stderr} ${r.stdout}`.trim().replace(/\s+/g, " ").slice(0, 400));
    return r.stdout;
  };
  const get = (path) => JSON.parse(gh(["api", path]));
  const list = (path) => JSON.parse(gh(["api", "--paginate", "--slurp", path])).flat();
  const write = (method, path, body) => {
    if (readOnly || !writeAllowed(method, path)) throw new Error(`écriture refusée : ${method} ${path}`);
    return gh(["api", "-X", method, path, "--input", "-"], JSON.stringify(body));
  };
  const R = `repos/${repo}`;
  return {
    openPulls(owner) {
      const [repoOwner, name] = repo.split("/");
      const pages = JSON.parse(gh(["api", "graphql", "--paginate", "--slurp", "-f", `query=${OPEN_PULLS}`, "-f", `repoOwner=${repoOwner}`, "-f", `owner=${owner}`, "-f", `name=${name}`]));
      return pages.flatMap((p) => p.data.repository.pullRequests.nodes).map((n) => ({
        number: n.number, draft: n.isDraft, base: n.baseRefName, headSha: n.headRefOid, sameRepo: !n.isCrossRepository,
        armedAt: n.autoMergeRequest?.enabledAt ?? null, reviewed: n.reviews.totalCount > 0, headDate: n.commits.nodes[0].commit.committedDate,
      }));
    },
    pull(n) {
      const p = get(`${R}/pulls/${n}`);
      return { open: p.state === "open", draft: p.draft, base: p.base.ref, headSha: p.head.sha, sameRepo: p.head.repo?.full_name === repo };
    },
    reviews: (n) => list(`${R}/pulls/${n}/reviews?per_page=100`),
    circuit(n) {
      const r = spawnSync(process.execPath, [join(HERE, "merge-circuit.mjs"), "--pr", String(n)], { encoding: "utf8" });
      if (r.status !== 0) throw new Error(`circuit de la PR ${n} illisible : ${r.stderr.slice(0, 300)}`);
      return JSON.parse(r.stdout).circuit;
    },
    requiredChecks() {
      const checks = get(`${R}/branches/main`).protection?.required_status_checks?.checks ?? [];
      if (!checks.some((c) => c.context === CHECK_CIRCUIT)) throw new Error(`contrôles requis de main illisibles, ou sans « ${CHECK_CIRCUIT} »`);
      return checks;
    },
    checkRuns(sha, number) {
      if (!SHA.test(sha)) throw new Error("tête de PR invalide");
      const [repoOwner, name] = repo.split("/");
      return readChecks(sha, JSON.parse(gh(["api", "graphql", "--paginate", "--slurp",
        "-f", `query=${CHECKS}`, "-f", `repoOwner=${repoOwner}`, "-f", `name=${name}`, "-f", `sha=${sha}`])), number);
    },
    // PR fusionnées depuis "since" : sert seulement à clore leur commentaire.
    mergedSince: (since) => get(`${R}/pulls?state=closed&base=main&sort=updated&direction=desc&per_page=50`)
      .filter((p) => p.merged_at && Date.parse(p.merged_at) >= since).map((p) => p.number),
    comment: (n) => list(`${R}/issues/${n}/comments?per_page=100`)
      .filter((c) => c.user?.login === bot && c.body.startsWith(MARQUEUR)).map((c) => ({ id: c.id, body: c.body })).at(-1) ?? null,
    updateBranch: (n, head) => write("PUT", `${R}/pulls/${n}/update-branch`, { expected_head_sha: head }),
    createComment: (n, body) => write("POST", `${R}/issues/${n}/comments`, { body }),
    editComment: (id, body) => write("PATCH", `${R}/issues/comments/${id}`, { body }),
  };
}

// ─── Passage ───

const ACTIFS = /^(maj|attente):/;

/** Relit GitHub et Git, puis rend le plan. "fetch(prs)" apporte les têtes et main ; "git" travaille sur les objets. */
export function gather({ api, git, fetch, owner, now, maxWaitMinutes }) {
  const open = api.openPulls(owner);
  // Inclure aussi les brouillons et les autres bases dans la recherche
  // des têtes partagées, avant tout filtrage des candidats.
  const heads = new Set();
  const shared = new Set();
  for (const p of open) {
    if (heads.has(p.headSha)) shared.add(p.headSha);
    heads.add(p.headSha);
  }
  const candidates = open.filter((p) => !p.draft && p.base === "main" && p.sameRepo);
  const main = fetch(candidates);
  const required = api.requiredChecks();
  // Une ambiguïté ne signifie pas que le propriétaire a retiré son accord.
  const prs = candidates.filter(p => !shared.has(p.headSha)).map((p) => {
    // Ni armée ni revue par l'owner : aucune autorisation possible, inutile de dépenser des appels.
    if (!p.armedAt && !p.reviewed) return { ...p, circuit: null, approval: null };
    const circuit = api.circuit(p.number);
    const approval = circuit === "eleve"
      ? ownerApproval({ reviews: api.reviews(p.number), head: p.headSha, owner, carry: (a, b) => carriedApproval(git, a, b, main) })
      : null;
    const pr = { ...p, circuit, approval, checks: requiredState(required, api.checkRuns(p.headSha, p.number)), behind: !git.isAncestor(main, p.headSha) };
    pr.conflict = pr.behind && authorizedAt(pr) !== null && git.mergeTree(p.headSha, main) === null;
    return pr;
  });
  const plan = planTrain(prs, { now, maxWaitMinutes });
  const messages = [
    ...plan.sorties.map((p) => ["sortie", p]),
    ...plan.annulees.map((p) => ["annulee", p]),
  ].map(([etat, p]) => ({ number: p.number, ...trainMessage(etat, p) }));
  // Le reste ne se dit que sur une PR où le train a déjà écrit.
  const dites = new Set(messages.map((m) => m.number));
  const dansLeTrain = new Set([...plan.file, plan.attend].filter(Boolean).map((p) => p.number));
  for (const p of prs.filter((x) => !dites.has(x.number) && x.number !== plan.attend?.number && !dansLeTrain.has(x.number))) {
    if (ACTIFS.test(commentKey(api.comment(p.number)?.body) ?? "") && authorizedAt(p) === null) {
      messages.push({ number: p.number, ...trainMessage("sortie", { ...p, motif: "retrait" }) });
    }
  }
  if (plan.attend && api.comment(plan.attend.number)) {
    messages.push({ number: plan.attend.number, ...trainMessage("attente", plan.attend) });
  }
  for (const number of api.mergedSince(now - 2 * 3_600_000)) {
    if (api.comment(number)) messages.push({ number, ...trainMessage("fusionnee", {}) });
  }
  return {
    main, messages, examinees: prs.length,
    attend: plan.attend && { number: plan.attend.number, headSha: plan.attend.headSha },
    file: plan.file.map((p) => ({ number: p.number, headSha: p.headSha, circuit: p.circuit, at: p.at })),
  };
}

/** Applique le plan : commentaires, puis une seule mise à jour. Une PR refusée sort du train, la suivante est essayée. */
export async function execute(plan, { api, nowIso, sleep, log }) {
  const erreurs = [];
  const dire = (number, message) => {
    try {
      const ancien = api.comment(number);
      const body = renderComment(message, ancien?.body, nowIso());
      if (body === null) return;
      if (ancien) api.editComment(ancien.id, body);
      else api.createComment(number, body);
      log(`#${number} : ${message.titre}`);
    } catch (e) {
      erreurs.push(`#${number} : commentaire non écrit : ${e.message}`);
    }
  };
  for (const { number, ...message } of plan.messages) dire(number, message);
  for (const p of plan.file) {
    const avant = api.pull(p.number);
    if (!avant.open || avant.draft || avant.base !== "main" || !avant.sameRepo || avant.headSha !== p.headSha) {
      log(`#${p.number} : a changé depuis le plan, laissée au prochain passage`);
      return { updated: null, erreurs };
    }
    try {
      api.updateBranch(p.number, p.headSha);
    } catch (e) {
      const conflit = /merge conflict/i.test(e.message);
      dire(p.number, trainMessage("sortie", { ...p, motif: conflit ? "conflit" : "refus", detail: e.message }));
      continue;
    }
    // La mise à jour est asynchrone (202) : attendre la nouvelle tête, une minute au plus.
    let newHead = null;
    for (let i = 0; i < 12 && !newHead; i += 1) {
      await sleep(5_000);
      const tete = api.pull(p.number).headSha;
      if (tete !== p.headSha) newHead = tete;
    }
    if (!newHead) erreurs.push(`#${p.number} : mise à jour acceptée, nouvelle tête non vue après une minute`);
    dire(p.number, trainMessage("maj", { ...p, newHead }));
    return { updated: p.number, erreurs };
  }
  return { updated: null, erreurs };
}

// ─── Ligne de commande ───

const REF_MAIN = "refs/merge-train/main";

/** Apporte main et les têtes de PR, demandées par leur SHA : pas de décalage avec refs/pull. Rend le SHA de main. */
function fetchHeads(git, prs) {
  git.run(["fetch", "-q", "--no-tags", "origin", `+refs/heads/main:${REF_MAIN}`, ...prs.map((p) => `+${p.headSha}:refs/merge-train/${p.number}`)]);
  return git.text(["rev-parse", REF_MAIN]);
}

const ecrire = (fichier, texte) => { if (fichier) appendFileSync(fichier, texte); };

function summary(plan) {
  return [
    "### Train de fusion", "",
    `main : ${court(plan.main)} ; PR examinées : ${plan.examinees}`, "",
    plan.attend ? `PR en cours : #${plan.attend.number} (${court(plan.attend.headSha)}). Aucune autre mise à jour.`
      : plan.file.length ? `À mettre à jour : #${plan.file[0].number}. Ensuite : ${plan.file.slice(1).map((p) => `#${p.number}`).join(", ") || "aucune"}.`
        : "Aucune PR autorisée et en retard sur main.",
    "", ...plan.messages.map((m) => `- #${m.number} : ${m.titre}. ${m.texte}`), "",
  ].join("\n");
}

async function main(argv) {
  const valeur = (nom) => { const i = argv.indexOf(nom); return i === -1 ? null : argv[i + 1] ?? null; };
  const env = process.env;
  const repo = env.GH_REPO;
  const owner = env.OWNER_LOGIN;
  if (!repo || !owner) throw new Error("GH_REPO et OWNER_LOGIN sont requis");
  const bot = env.TRAIN_BOT ?? "automecanik-actions[bot]";

  if (argv.includes("--accord")) {
    const number = Number(valeur("--pr"));
    const head = valeur("--head") ?? "";
    if (!Number.isInteger(number) || !SHA.test(head)) throw new Error("--pr <n> --head <sha> attendus");
    const git = createGit(process.cwd());
    const api = createGitHub({ repo, bot });
    const tip = fetchHeads(git, [{ number, headSha: head }]);
    const a = ownerApproval({ reviews: api.reviews(number), head, owner, carry: (x, y) => carriedApproval(git, x, y, tip) });
    console.log(`Accord de ${owner} sur ${head} : ${a.valid ? `valable (${a.mode})` : "non valable"} : ${a.reason}.`);
    ecrire(env.GITHUB_OUTPUT, `accord=${a.valid}\n`);
    return;
  }
  if (argv.includes("--plan")) {
    const git = createGit(process.cwd());
    const plan = gather({ api: createGitHub({ repo, bot }), git, fetch: (prs) => fetchHeads(git, prs), owner, now: Date.now() });
    ecrire(env.GITHUB_STEP_SUMMARY, summary(plan));
    ecrire(env.GITHUB_OUTPUT, `plan=${JSON.stringify(plan)}\nagir=${plan.file.length > 0 || plan.messages.length > 0}\n`);
    console.log(JSON.stringify(plan, null, 2));
    return;
  }
  if (argv.includes("--execute")) {
    if (env.GITHUB_ACTIONS !== "true") throw new Error("--execute est réservé au workflow merge-train.yml");
    const plan = JSON.parse(readFileSync(valeur("--plan-file"), "utf8"));
    const api = createGitHub({ repo, bot, readOnly: false });
    const r = await execute(plan, {
      api, nowIso: () => new Date().toISOString(), log: (l) => { console.log(l); ecrire(env.GITHUB_STEP_SUMMARY, `- ${l}\n`); },
      sleep: (ms) => new Promise((ok) => { setTimeout(ok, ms); }),
    });
    for (const e of r.erreurs) console.log(`::error::${e}`);
    if (r.erreurs.length) process.exitCode = 1;
    return;
  }
  throw new Error("usage : merge-train.mjs --accord --pr <n> --head <sha> | --plan | --execute --plan-file <f>");
}

if (process.argv[1] && realpathSync(process.argv[1]) === fileURLToPath(import.meta.url)) {
  main(process.argv.slice(2)).catch((e) => { console.error(`::error::train de fusion : ${e.message}`); process.exitCode = 1; });
}
