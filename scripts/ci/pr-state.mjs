// Lecture seule. Le train reste seul juge de l'admission. Aucun checkout, fetch ou armement.
import { execFileSync, spawnSync } from "node:child_process";
import { mkdtempSync, rmSync } from "node:fs";
import { isDeepStrictEqual } from "node:util";
import { tmpdir } from "node:os";
import { delimiter, resolve } from "node:path";
import { setTimeout as sleep } from "node:timers/promises";
import {
  carriedApproval,
  ownerApproval,
  requiredState,
} from "./merge-train.mjs";

import yaml from "js-yaml";
import { classifyCircuit, parseCodeowners } from "./merge-circuit.mjs";

const [, , repo, wait, interval, format, ...targets] = process.argv;
const [owner, name] = repo.split("/");
// Seuls les messages constants produits ici sont destinés au diagnostic.
// Les erreurs natives peuvent inclure des extraits de réponse ou des chemins.
class DiagnosticError extends Error {}

const circuitCheck = "🚦 Circuit de fusion";
const sha = /^[0-9a-f]{40}$/;
const fields = `
  number
  title
  state
  isDraft
  isCrossRepository
  headRefOid
  baseRefName
  baseRef {
    target { oid }
  }
  mergeable
  mergeStateStatus
  reviewDecision
  autoMergeRequest { enabledAt }
  changedFiles
  files(first: 100) {
    totalCount
    nodes { path changeType }
  }
  labels(first: 50) {
    totalCount
    nodes { name }
  }
  reviews(author: $owner, first: 100) {
    totalCount
    nodes {
      state
      author { login }
      submittedAt
      commit { oid }
    }
  }
  commits(last: 1) {
    nodes {
      commit {
        oid
        associatedPullRequests(first: 1) {
          totalCount
          nodes { number }
        }
        statusCheckRollup {
          contexts(first: 100) {
            totalCount
            nodes {
              __typename
              ... on CheckRun {
                databaseId
                name
                conclusion
                status
                checkSuite {
                  app { databaseId }
                  matchingPullRequests(first: 1) {
                    totalCount
                    nodes { number }
                  }
                  workflowRun {
                    event
                    runNumber
                    workflow { id }
                  }
                }
              }
              ... on StatusContext {
                context
                state
                createdAt
              }
            }
          }
        }
      }
    }
  }
`;

// Budget monotone partagé entre pages, protections, pauses et comparaisons.
let deadline = Infinity;
const remaining = () => Math.floor(deadline - performance.now());

function timeLimit() {
  const timeout = Math.min(60_000, remaining());
  if (timeout <= 0) throw new DiagnosticError("délai de lecture épuisé");
  return { timeout, killSignal: "SIGKILL" };
}

function api(...args) {
  const raw = execFileSync("gh", ["api", ...args], {
    ...timeLimit(),
    env: { ...process.env, GH_PROMPT_DISABLED: "1" },
    encoding: "utf8",
    maxBuffer: 32 << 20,
    stdio: ["ignore", "pipe", "ignore"],
  });
  const response = JSON.parse(raw);
  // Une réponse GraphQL sans erreur omet errors. Refuser aussi une valeur
  // mal formée, même lorsque data contient tous les champs attendus.
  if (args[0] === "graphql" && Object.hasOwn(response, "errors"))
    throw new DiagnosticError("réponse GraphQL partielle ou invalide");
  return response;
}

// Une fermeture et une réouverture peuvent laisser le total inchangé.
// Relire toutes les identités dans une même réponse légère avec les
// curseurs observés, sans réinterroger les contrôles ni prolonger le délai.
function confirmPages(pages, canonical, count, chunk) {
  const variables = ["$owner:String!", "$name:String!"];
  const args = ["-f", "owner=" + owner, "-f", "name=" + name];
  const fields = pages.map((page, i) => {
    if (i) {
      variables.push("$after" + i + ":String!");
      args.push("-f", "after" + i + "=" + pages[i - 1].pageInfo.endCursor);
    }
    const after = i ? ",after:$after" + i : "";
    return `page${i}:pullRequests(states:OPEN,first:${chunk}${after}){
      totalCount pageInfo { hasNextPage endCursor }
      nodes { number state headRefOid baseRefName baseRef { target { oid } } isDraft }
    }`;
  });
  const query = `query(${variables.join(",")}) {
    repository(owner:$owner,name:$name){nameWithOwner ${fields.join("\n")}}
  }`;
  const response = api("graphql", "-f", "query=" + query, ...args);
  const repo = response.data?.repository;
  if (
    repo?.nameWithOwner !== canonical ||
    Object.keys(repo).length !== pages.length + 1 ||
    pages.some(({ nodes, pageInfo }, i) => {
      const current = repo["page" + i];
      return (
        current?.totalCount !== count ||
        current.pageInfo?.hasNextPage !== pageInfo.hasNextPage ||
        current.pageInfo.endCursor !== pageInfo.endCursor ||
        !Array.isArray(current.nodes) ||
        current.nodes.length !== nodes.length ||
        nodes.some((pr, j) => {
          const seen = current.nodes[j];
          return (
            seen?.number !== pr.number ||
            seen.state !== "OPEN" ||
            seen.headRefOid !== pr.headRefOid ||
            seen.baseRefName !== pr.baseRefName ||
            seen.baseRef?.target?.oid !== pr.baseRef?.target?.oid ||
            seen.isDraft !== pr.isDraft
          );
        })
      );
    })
  )
    throw new DiagnosticError("file modifiée pendant la lecture");
}

const chunk = 8;
// Même sélection à la lecture et à la confirmation des identités.
const identityFields =
  "number state isDraft headRefOid baseRefName baseRef { target { oid } }";
function identity(p) {
  const { number, state, isDraft, headRefOid, baseRefName } = p;
  return {
    number,
    state,
    isDraft,
    headRefOid,
    baseRefName,
    base: p.baseRef?.target?.oid,
  };
}

function read(ids, confirm = null) {
  if (
    !/^[a-z0-9_.-]+\/[a-z0-9_.-]+$/i.test(repo) ||
    ids.some((id) => !/^[1-9][0-9]*$/.test(id))
  )
    throw new DiagnosticError("arguments invalides");
  const rows = [];
  // Les associations de suites rendent les pages de 15 trop lourdes
  // pour GitHub (HTTP 504 observé). Même plafond en lecture ciblée.
  const all = ids.length === 0;
  // Garder la pagination pour la découverte. Confirmer les preuves dans
  // une seule réponse, même au-delà de huit PR. Si le serveur ne peut
  // pas la produire, ne jamais reconstruire un accord avec plusieurs lots.
  if (confirm && (all || !confirm.size || confirm.size > chunk))
    throw new DiagnosticError("confirmation non bornée");
  const size = confirm ? ids.length : chunk;
  const fragment = confirm
    ? `fragment Evidence on PullRequest {${fields}}`
    : "";
  const cursors = new Set();
  const pages = [];
  let count, canonical, after;
  for (let i = 0; all || i < ids.length; i += size) {
    const selection = all
      ? `pullRequests(states:OPEN,first:${chunk},after:$endCursor){totalCount pageInfo{hasNextPage endCursor} nodes{${fields}}}`
      : ids
          .slice(i, i + size)
          .map(
            (n) =>
              `p${n}:pullRequest(number:${n}){${!confirm ? fields : confirm.has(Number(n)) ? "...Evidence" : identityFields}}`,
          )
          .join("\n");
    const operation = confirm ? "query ConfirmTargets" : "query";
    const query = `${operation}($owner:String!,$name:String!${all ? ",$endCursor:String" : ""}){
      repository(owner:$owner,name:$name){nameWithOwner ${selection}}}${fragment}`;
    const page = api(
      "graphql",
      ...(after ? ["-f", "endCursor=" + after] : []),
      "-f",
      "query=" + query,
      "-f",
      "owner=" + owner,
      "-f",
      "name=" + name,
    );
    const r = page.data.repository;
    // GitHub accepte une graphie différente dans la requête. Le moteur
    // compare les logins strictement, comme sur la branche de référence.
    canonical ??= r?.nameWithOwner;
    if (
      typeof canonical !== "string" ||
      canonical.toLowerCase() !== repo.toLowerCase() ||
      canonical !== r?.nameWithOwner
    )
      throw new DiagnosticError("dépôt inattendu");
    if (!all) {
      const requested = ids.slice(i, i + size);
      if (Object.keys(r).length !== requested.length + 1)
        throw new DiagnosticError("réponse ciblée incohérente");
      for (const n of requested) {
        const pr = r["p" + n];
        if (!Number.isSafeInteger(pr?.number) || String(pr.number) !== n)
          throw new DiagnosticError("numéro de PR inattendu");
        rows.push(pr);
      }
    } else {
      const { totalCount, pageInfo, nodes } = r.pullRequests;
      count ??= totalCount;
      if (!Number.isSafeInteger(count) || count < 0 || count !== totalCount)
        throw new DiagnosticError("file modifiée pendant la lecture");
      const more = pageInfo?.hasNextPage;
      const cursor = pageInfo?.endCursor;
      const received = rows.length + (Array.isArray(nodes) ? nodes.length : 0);
      const expectMore = received < count;
      if (
        typeof more !== "boolean" ||
        !Array.isArray(nodes) ||
        nodes.length > chunk ||
        received > count ||
        more !== expectMore ||
        (count > 0 && nodes.length === 0) ||
        nodes.some(
          (p) =>
            p.state !== "OPEN" ||
            !Number.isSafeInteger(p.number) ||
            p.number <= 0,
        ) ||
        (nodes.length &&
          (typeof cursor !== "string" || !cursor || cursors.has(cursor)))
      )
        throw new DiagnosticError("pagination GitHub incohérente");
      rows.push(...nodes);
      pages.push({ nodes, pageInfo });
      if (!more) break;
      cursors.add(cursor);
      after = cursor;
    }
  }
  if (
    rows.length !== (all ? count : ids.length) ||
    new Set(rows.map((r) => r.number)).size !== rows.length
  )
    throw new DiagnosticError("file incomplète");
  return {
    prs: rows,
    canonicalOwner: canonical.split("/")[0],
    confirmQueue: all
      ? () => confirmPages(pages, canonical, count, chunk)
      : null,
  };
}

function gitEnvironment() {
  return {
    ...Object.fromEntries(
      Object.entries(process.env).filter(([key]) => !key.startsWith("GIT_")),
    ),
    GIT_CONFIG_NOSYSTEM: "1",
    GIT_ALLOW_PROTOCOL: "",
    GIT_ATTR_NOSYSTEM: "1",
    GIT_CONFIG_GLOBAL: "/dev/null",
    GIT_TERMINAL_PROMPT: "0",
    GIT_NO_REPLACE_OBJECTS: "1",
    GIT_NO_LAZY_FETCH: "1",
    LC_ALL: "C",
  };
}

// Adaptateur borné pour carriedApproval. La décision et le calcul de
// l'empreinte restent ceux du train. L'environnement est privé à ces appels.
// Même avec un statut nul, Git peut diagnostiquer sur stderr un magasin
// d’objets illisible. Ne jamais publier ce diagnostic ni déduire une absence.
function readObject(args, env, maxBuffer, input) {
  const result = spawnSync(
    "git",
    ["--no-replace-objects", "cat-file", ...args],
    {
      ...timeLimit(),
      env,
      input,
      encoding: "utf8",
      stdio: [input === undefined ? "ignore" : "pipe", "pipe", "pipe"],
      maxBuffer,
    },
  );
  if (result.error) throw result.error;
  if (result.status !== 0 || result.stderr !== "")
    throw new DiagnosticError("lecture d’objet Git impossible");
  return result.stdout;
}

function commitAvailable(oid, env) {
  const type = readObject(
    ["--batch-check=%(objecttype)"],
    env,
    1024,
    oid + "\n",
  ).trim();
  if (type === oid + " missing") return false;
  if (type !== "commit") throw new DiagnosticError("base Git invalide");
  return true;
}

function carry(from, head, main) {
  let dir;
  const env = gitEnvironment();
  let expired = false;
  let failed = false;
  function run(args, allowed = [0]) {
    if (remaining() <= 0) {
      expired = true;
      throw new DiagnosticError("délai Git épuisé");
    }
    const r = spawnSync("git", args, {
      env,
      ...timeLimit(),
      maxBuffer: 1 << 29,
      stdio: ["ignore", "pipe", "pipe"],
    });
    if (r.error?.code === "ETIMEDOUT") expired = true;
    if (r.error || !allowed.includes(r.status) || r.stderr.length > 0) {
      failed = true;
      throw new DiagnosticError("lecture Git impossible");
    }
    return { status: r.status, out: r.stdout };
  }
  const text = (args) => run(args).out.toString("utf8").trim();
  const git = {
    run,
    text,
    parents: (c) =>
      text(["rev-list", "--parents", "-n", "1", c]).split(" ").slice(1),
    isAncestor: (a, b) =>
      run(["merge-base", "--is-ancestor", a, b], [0, 1]).status === 0,
    mergeTree(a, b) {
      const r = run(
        ["merge-tree", "--write-tree", "--no-messages", a, b],
        [0, 1],
      );
      return r.status === 0 ? r.out.toString("utf8").trim() : null;
    },
  };
  let result;
  try {
    // À la frontière d’un clone superficiel, rev-list tronque les parents
    // et merge-base peut nier une ascendance réelle. Ne pas invalider un
    // accord sur cette base. Aucun téléchargement depuis le diagnostic.
    const shallow = text(["rev-parse", "--is-shallow-repository"]);
    if (!["true", "false"].includes(shallow))
      throw new DiagnosticError("état Git inconnu");
    if (shallow === "true")
      return { ok: false, unread: true, reason: "historique Git incomplet" };
    const objects = text([
      "rev-parse",
      "--path-format=absolute",
      "--git-path",
      "objects",
    ]);
    // Ouvrir uniquement les objets du dépôt de confiance. merge-tree
    // ne doit pas hériter de pilotes, d’attributs privés ou de modèles.
    if (!objects || objects.includes(delimiter) || objects.includes("\n"))
      throw new DiagnosticError("chemin des objets ambigu");
    dir = mkdtempSync(resolve(tmpdir(), "pr-state-"));
    env.HOME = dir;
    env.XDG_CONFIG_HOME = dir;
    env.GIT_DIR = dir;
    run([
      "init",
      "--quiet",
      "--bare",
      "--template=",
      "--object-format=sha1",
      dir,
    ]);
    env.GIT_ALTERNATE_OBJECT_DIRECTORIES = objects;
    if (!commitAvailable(head, env) || !commitAvailable(from, env))
      return { ok: false, unread: true, reason: "objets Git indisponibles" };
    result = carriedApproval(git, from, head, main);
  } catch (error) {
    if (expired || error?.code === "ETIMEDOUT" || remaining() <= 0)
      throw new DiagnosticError("délai Git épuisé");
    throw new DiagnosticError(
      "initialisation ou lecture Git du report impossible",
    );
  } finally {
    if (dir) rmSync(dir, { recursive: true, force: true });
  }
  // Le moteur traite une erreur git comme une preuve manquante.
  // Distinguer un dépassement du délai d'un objet absent.
  if (expired || remaining() <= 0)
    throw new DiagnosticError("délai Git épuisé");
  if (failed) throw new DiagnosticError("comparaison Git du report impossible");
  // Le moteur peut incorporer une erreur native dans son motif.
  if (result.unread)
    return { ok: false, unread: true, reason: "report Git non vérifiable" };
  return result;
}

function complete(connection) {
  if (
    !Array.isArray(connection?.nodes) ||
    connection.totalCount !== connection.nodes.length
  )
    throw new DiagnosticError("liste absente ou tronquée");
  return connection.nodes;
}

// Une seule association est probante. Le compteur détecte une deuxième
// PR même si la requête ne ramène que le premier numéro.
function onlyPR(link, number) {
  return (
    link?.totalCount === 1 &&
    Array.isArray(link.nodes) &&
    link.nodes.length === 1 &&
    link.nodes[0]?.number === number
  );
}

// Enums GraphQL CheckStatusState et CheckConclusionState. Une valeur
// inconnue interdit le remplacement, même par une exécution plus récente.
const checkStates = new Set([
  "REQUESTED",
  "QUEUED",
  "IN_PROGRESS",
  "COMPLETED",
  "WAITING",
  "PENDING",
]);
const checkConclusions = new Set([
  "ACTION_REQUIRED",
  "TIMED_OUT",
  "CANCELLED",
  "FAILURE",
  "SUCCESS",
  "NEUTRAL",
  "SKIPPED",
  "STARTUP_FAILURE",
  "STALE",
]);

// Les ID GraphQL sont opaques. Ne pas inventer un préfixe GitHub.
// L’absence de workflow est permise, une identité malformée ne l’est pas.
function checkIdentity(suite) {
  const app = suite?.app?.databaseId;
  const event = suite?.workflowRun?.event;
  const workflow = suite?.workflowRun?.workflow?.id;
  const number = suite?.workflowRun?.runNumber;
  for (const token of [workflow, event]) {
    if (
      token != null &&
      (typeof token !== "string" || !token || /[\s\p{Cc}\p{Cf}]/u.test(token))
    )
      throw new DiagnosticError("identité de workflow illisible");
  }
  for (const id of [app, number]) {
    if (id != null && (!Number.isSafeInteger(id) || id <= 0))
      throw new DiagnosticError("identité numérique de contrôle illisible");
  }
  return { app, event, workflow, number };
}

function checks(contexts, required, numberPR, associated) {
  const unique = onlyPR(associated, numberPR);
  // Une revue verte ne remplace pas un échec de pull_request_target.
  const groups = new Map();
  const runs = [];
  const runIds = new Set();
  let failures = 0;
  for (const c of contexts) {
    const run = c.__typename === "CheckRun";
    const name = run ? c.name : c.context;
    if (typeof name !== "string" || !name.trim())
      throw new DiagnosticError("nom de contrôle illisible");
    // Valider avant de regrouper les remplacements. NEUTRAL et SKIPPED
    // sont des conclusions de CheckRun, jamais des états de StatusContext.
    if (
      !run &&
      (c.__typename !== "StatusContext" ||
        !validInstant(c.createdAt) ||
        !["EXPECTED", "PENDING", "ERROR", "FAILURE", "SUCCESS"].includes(
          c.state,
        ))
    )
      throw new DiagnosticError("statut classique illisible");
    const suite = run ? c.checkSuite : null;
    const { app, event, workflow, number } = checkIdentity(suite);
    const ambiguous =
      run && (!unique || !onlyPR(suite?.matchingPullRequests, numberPR));
    // Sans identité complète, conserver chaque tâche individuellement.
    const distinct =
      run && (ambiguous || !workflow || !event || !app || !number);
    const key = JSON.stringify([
      c.__typename,
      event,
      app,
      workflow,
      distinct ? c.databaseId : null,
      name,
    ]);
    const id = run ? c.databaseId : Date.parse(c.createdAt);
    if (!Number.isSafeInteger(id))
      throw new DiagnosticError("contrôle illisible");
    if (run) {
      // Un job en cours peut déjà avoir une conclusion connue. Il reste
      // en attente. Seul un job non terminé peut avoir une conclusion nulle.
      if (
        id <= 0 ||
        runIds.has(id) ||
        !checkStates.has(c.status) ||
        (c.conclusion === null
          ? c.status === "COMPLETED"
          : !checkConclusions.has(c.conclusion))
      )
        throw new DiagnosticError("contrôle incohérent");
      runIds.add(id);
      runs.push({
        id,
        name: c.name,
        app: { id: app },
        workflow,
        event,
        runNumber: number,
        status: c.status.toLowerCase(),
        conclusion: c.conclusion?.toLowerCase(),
      });
    }
    const status =
      run && c.status !== "COMPLETED"
        ? "PENDING"
        : run
          ? c.conclusion
          : c.state;
    const result =
      name === circuitCheck && ["NEUTRAL", "SKIPPED"].includes(status)
        ? "failed"
        : ["EXPECTED", "PENDING"].includes(status)
          ? "pending"
          : ["SUCCESS", "NEUTRAL", "SKIPPED"].includes(status)
            ? "ok"
            : "failed";
    // Un succès d’une autre PR ne prouve rien ici. Un échec encore
    // visible sur le commit reste bloquant, sans présumer son remplacement.
    const state = ambiguous && result === "ok" ? "pending" : result;
    if (state === "failed") failures++;
    if (!groups.has(key)) groups.set(key, []);
    groups.get(key).push({
      id,
      order: run && !distinct ? number : id,
      name,
      state,
      status,
      event,
      app,
      run,
    });
  }
  // Si une exécution présente deux homonymes, aucun identifiant ne
  // rattache le succès suivant à une tâche précise. Garder le groupe
  // entier, indépendamment de l’ordre de réception des contextes.
  const selected = [...groups.values()].flatMap((group) => {
    if (group[0].run && new Set(group.map((c) => c.order)).size < group.length)
      return group;
    // Hors ambiguïté, numéro et identifiant doivent progresser ensemble.
    // Pour les statuts classiques les deux ordres sont la date de création.
    return group.filter(
      (item) =>
        // Une tâche encore active peut échouer après le succès suivant.
        (item.run && item.state === "pending") ||
        !group.some(
          (other) =>
            other.order > item.order &&
            other.id > item.id &&
            // Ni une relance ni une tâche ignorée ne résolvent un échec.
            (item.state !== "failed" ||
              (other.status === "SUCCESS" && other.state === "ok")),
        ),
    );
  });
  const red = selected.filter((c) => c.state === "failed");
  const pending = selected
    .filter((c) => c.state === "pending")
    .map((c) => c.name);
  // Le moteur reçoit tous les CheckRun, sans regroupement préalable.
  // Le diagnostic peut ajouter des blocages, jamais en supprimer.
  const train = requiredState(required, runs);
  const failed = new Set(train.failed);
  const missing = new Set(train.missing);
  if (train.circuit === "failure") failed.add(circuitCheck);
  if (train.circuit === "pending") missing.add(circuitCheck);
  const blocking = [];
  // Un statut classique ou une autre application peut porter le même nom.
  const matched = new Set();
  for (const rule of required) {
    // Un statut classique ne prouve jamais l'identité d'une application.
    // Si la source est libre, statut et check homonymes doivent tous deux réussir.
    const matches = selected.filter(
      (x) =>
        x.name === rule.context &&
        (rule.app_id === null || (x.run && x.app === rule.app_id)),
    );
    if (matches.some((x) => x.state === "failed")) failed.add(rule.context);
    if (
      !matches.some((x) => x.run) ||
      matches.some((x) => x.state === "pending")
    )
      missing.add(rule.context);
    for (const x of matches) {
      matched.add(x);
      if (x.state !== "ok" && x.event)
        blocking.push({
          name: x.name,
          event: x.event,
          id: x.id,
          state: x.state,
        });
    }
  }
  return {
    circuit: failed.has(circuitCheck)
      ? "failure"
      : missing.has(circuitCheck)
        ? "pending"
        : "success",
    blocking,
    failed: [...failed],
    optional: red.filter((c) => !matched.has(c)).map((c) => c.name),
    pending,
    missing: [...missing].filter((n) => !failed.has(n) && !pending.includes(n)),
    replaced: failures - red.length,
    total: selected.length,
    required: required.length,
    dod: selected.filter((c) => c.name.includes("DoD")).map((c) => c.status),
  };
}

// Le train lit les règles de main. Ne jamais charger les règles de la PR
// ou de l’arbre de travail pour réduire le niveau de revue.
function readRules(main, canonicalOwner) {
  // Seule l’absence confirmée du commit de base permet de rendre
  // ATTENDRE. Une erreur Git, un blob manquant ou un YAML invalide
  // dans une base disponible constituent une erreur de lecture.
  if (!commitAvailable(main, gitEnvironment())) return undefined;
  const blob = (path) =>
    readObject(["blob", main + ":" + path], gitEnvironment(), 8 << 20);
  const { entries } = yaml.load(
    blob(".spec/00-canon/repository-registry/ownership.yaml"),
  );
  const zones = parseCodeowners(blob(".github/CODEOWNERS"));
  if (
    !Array.isArray(entries) ||
    !entries.length ||
    !zones.length ||
    !entries.every(
      (entry) =>
        ["glob", "domain", "owner", "risk"].every(
          (key) => typeof entry?.[key] === "string" && entry[key].trim(),
        ) && ["low", "medium", "high", "critical"].includes(entry.risk),
    )
  )
    throw new DiagnosticError("règles de circuit illisibles");
  // La requête filtre les avis par propriétaire du dépôt. Ne jamais
  // attribuer ces avis à un autre compte, même si les règles changent.
  // Seul le contrat explicite des workflows de main est pris en charge.
  const jobs = (name) =>
    yaml.load(blob(`.github/workflows/${name}.yml`), {
      schema: yaml.FAILSAFE_SCHEMA,
    }).jobs;
  const train = jobs("merge-train");
  const circuit = jobs("merge-circuits").circuit;
  const relay = jobs("merge-circuits-relais").decide;
  const matches = (job) =>
    job?.env?.OWNER_LOGIN === canonicalOwner &&
    Array.isArray(job.steps) &&
    job.steps.length > 0 &&
    job.steps.every(
      (step) =>
        step.env?.OWNER_LOGIN === undefined ||
        step.env.OWNER_LOGIN === canonicalOwner,
    );
  const execute = train.act?.steps?.filter((step) => step.id === "execute");
  const ownerConfirmed =
    matches(train.plan) &&
    matches(circuit) &&
    matches(relay) &&
    execute?.length === 1 &&
    execute[0].env?.OWNER_LOGIN === canonicalOwner;
  return { entries, zones, ownerConfirmed };
}

function classify(p, rules) {
  const files = p.files?.nodes;
  // GraphQL ne fournit pas l’ancien chemin des renommages. Une liste
  // tronquée ou ambiguë ne permet pas de reproduire la décision du train.
  if (
    !rules ||
    !Array.isArray(files) ||
    files.length !== p.changedFiles ||
    files.length !== p.files.totalCount ||
    files.some(
      (file) =>
        !file?.path ||
        typeof file.path !== "string" ||
        !["ADDED", "MODIFIED", "DELETED"].includes(file.changeType),
    )
  )
    return "";
  const paths = new Set(files.map((file) => file.path));
  if (paths.size !== files.length) return "";
  return classifyCircuit([...paths], rules.entries, rules.zones).circuit;
}

// GraphQL GitHub renvoie des dates UTC. Date.parse seul normalise
// certaines dates impossibles, notamment le 30 février.
function validInstant(value) {
  if (
    typeof value !== "string" ||
    !/^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(?:\.\d+)?Z$/.test(value)
  )
    return false;
  const ms = Date.parse(value);
  return (
    Number.isFinite(ms) &&
    new Date(ms).toISOString().slice(0, 19) === value.slice(0, 19)
  );
}

function requiredChecks(ref, base, main) {
  if (ref.name !== base || ref.commit?.sha !== main)
    throw new DiagnosticError("base modifiée");
  const { checks, contexts } = ref.protection?.required_status_checks ?? {};
  if (
    ref.protected !== true ||
    !Array.isArray(checks) ||
    !Array.isArray(contexts) ||
    checks.length !== contexts.length
  )
    throw new DiagnosticError("protection illisible");
  // Chaque nom doit apparaître exactement une fois dans chaque liste.
  // Ne pas inférer la source d’un contrôle à partir du seul nom.
  const names = new Set(contexts);
  if (names.size !== contexts.length || !names.has(circuitCheck))
    throw new DiagnosticError("liste de contrôles absente ou ambiguë");
  for (const check of checks) {
    if (
      typeof check?.context !== "string" ||
      !check.context.trim() ||
      !names.delete(check.context) ||
      (check.app_id !== null &&
        (!Number.isSafeInteger(check.app_id) || check.app_id <= 0))
    )
      throw new DiagnosticError("contrôles requis incohérents");
  }
  return checks;
}

function readProtection(base, main) {
  const ref = api(
    "--method",
    "GET",
    `repos/${repo}/branches/${encodeURIComponent(base)}`,
  );
  return requiredChecks(ref, base, main);
}

// Les exigences de la branche peuvent changer sans nouveau commit.
// Comparer une fois par base, indépendamment de l’ordre de la réponse.
function confirmProtections(rows, bases) {
  const sources = (checks) =>
    new Map(checks.map(({ context, app_id }) => [context, app_id]));
  const ready = new Set(
    rows.filter((r) => r.verdict === "PRÊTE").map((r) => r.base),
  );
  for (const base of ready) {
    const { oid, required } = bases.get(base);
    const current = readProtection(base, oid);
    if (!isDeepStrictEqual(sources(required), sources(current)))
      throw new DiagnosticError("contrôles requis modifiés");
  }
}

function validSha(value) {
  return typeof value === "string" && sha.test(value);
}

// Une tête sans commit propre ne peut présenter de diff avec son
// ancêtre commun. Les deux compteurs et la liste doivent concorder.
function emptyDiff(p) {
  return (
    p.changedFiles === 0 &&
    p.files?.totalCount === 0 &&
    Array.isArray(p.files.nodes) &&
    p.files.nodes.length === 0
  );
}

function inspect(p, bases, canonicalOwner, sharedHead) {
  const {
    number,
    title,
    state,
    isDraft: draft,
    headRefOid: head,
    baseRefName: base,
    mergeStateStatus: merge,
  } = p;
  // En lecture ciblée, valider les données de la PR avant toute
  // conclusion de fermeture, de fusion ou de sortie du train.
  if (!["OPEN", "CLOSED", "MERGED"].includes(state))
    throw new DiagnosticError("état de PR absent ou inconnu");
  if (
    !validSha(head) ||
    typeof title !== "string" ||
    typeof base !== "string" ||
    !base ||
    /\s/.test(base) ||
    typeof p.isCrossRepository !== "boolean" ||
    typeof draft !== "boolean"
  )
    throw new DiagnosticError("provenance incertaine");
  // GitHub peut ne rendre aucune décision (null), mais une réponse
  // incomplète ne permet pas d’exclure une demande de modifications.
  if (
    ![null, "APPROVED", "REVIEW_REQUIRED", "CHANGES_REQUESTED"].includes(
      p.reviewDecision,
    )
  )
    throw new DiagnosticError("décision de revue absente ou inconnue");
  if (
    ![
      "DRAFT", // Ancienne valeur GraphQL. isDraft reste déterminant.
      "DIRTY",
      "UNKNOWN",
      "BLOCKED",
      "BEHIND",
      "UNSTABLE",
      "HAS_HOOKS",
      "CLEAN",
    ].includes(merge)
  )
    throw new DiagnosticError("état de fusion absent ou inconnu");
  const row = {
    number,
    title,
    head,
    base,
    draft,
    merge,
    state,
    armed: validInstant(p.autoMergeRequest?.enabledAt),
    decision: p.reviewDecision,
  };
  if (state !== "OPEN")
    return {
      ...row,
      verdict: state === "MERGED" ? "FUSIONNÉE" : "ÉCARTÉE",
      reasons: [
        state === "MERGED"
          ? "fusion confirmée, livraison à vérifier séparément"
          : "PR fermée",
      ],
    };
  if (base !== "main" || p.isCrossRepository)
    return {
      ...row,
      verdict: "ÉCARTÉE",
      reasons: [
        "hors du train de main, examiner la base et la provenance séparément",
      ],
    };
  const main = p.baseRef?.target?.oid;
  if (!validSha(main)) throw new DiagnosticError("référence absente");
  if (main === head && merge === "BEHIND")
    throw new DiagnosticError(
      "retard impossible sur deux références identiques",
    );
  if (main === head && !emptyDiff(p))
    throw new DiagnosticError("tête identique à main avec diff non confirmé");
  const commits = p.commits?.nodes;
  if (!Array.isArray(commits) || commits.length !== 1)
    throw new DiagnosticError("dernier commit absent ou ambigu");
  const commit = commits[0]?.commit;
  if (commit?.oid !== head) throw new DiagnosticError("tête modifiée");
  const labels = complete(p.labels)
    .map((l) => l.name)
    .filter((n) => n.startsWith("circuit:"));
  const label = labels.length === 1 ? labels[0].slice(8) : "";
  if (!bases.has(base)) {
    const required = readProtection(base, main);
    let rules;
    try {
      rules = readRules(main, canonicalOwner);
    } catch (error) {
      // Le plafond de chaque appel Git peut précéder l’échéance globale.
      if (error?.code === "ETIMEDOUT" || remaining() <= 0)
        throw new DiagnosticError("délai Git épuisé");
      // Le détail du parseur YAML peut contenir un extrait du document.
      throw new DiagnosticError(
        "lecture Git ou règles de gouvernance de main invalides",
      );
    }
    bases.set(base, { oid: main, required, rules });
  }
  if (main !== bases.get(base).oid) throw new DiagnosticError("base modifiée");
  const { rules } = bases.get(base);
  const circuit = classify(p, rules);
  const reviews = complete(p.reviews).map((r) => ({
    user: r.author,
    commit_id: r.commit?.oid,
    state: r.state,
    submitted_at: r.submittedAt,
  }));
  // Un avis décisif incomplet peut concerner la tête actuelle, même
  // en présence d’une approbation exacte. Ne jamais déduire son auteur.
  let reviewGap;
  let previousReview = -Infinity;
  for (const r of reviews) {
    if (r.state === "COMMENTED" || r.state === "PENDING") continue;
    if (!["APPROVED", "CHANGES_REQUESTED", "DISMISSED"].includes(r.state)) {
      reviewGap = "état de revue indisponible ou inconnu";
      break;
    }
    const login = r.user?.login;
    if (typeof login !== "string" || !login || /\s/.test(login)) {
      reviewGap = "auteur de revue indisponible";
      break;
    }
    if (login !== canonicalOwner) continue;
    if (!validSha(r.commit_id)) {
      reviewGap = "commit de revue indisponible";
      break;
    }
    if (!validInstant(r.submitted_at)) {
      reviewGap = "date de revue indisponible";
      break;
    }
    // ownerApproval se fonde sur le dernier avis fourni. Un tri local
    // pourrait valider un accord que le train ne reconnaît pas.
    const instant = Date.parse(r.submitted_at);
    if (instant <= previousReview) {
      reviewGap = "chronologie des avis du propriétaire à vérifier";
      break;
    }
    previousReview = instant;
  }
  if (!rules?.ownerConfirmed)
    reviewGap = "compte de revue non confirmé par les workflows de main";
  const approval = reviewGap
    ? {
        valid: false,
        mode: null,
        at: null,
        from: null,
        cancelled: false,
        reason: reviewGap,
      }
    : ownerApproval({
        reviews,
        head,
        owner: canonicalOwner,
        carry: (from, to) =>
          circuit === "eleve"
            ? carry(from, to, main)
            : // Sans comparaison, ownerApproval doit conserver la provenance
              // de l’avis sans déclarer son annulation ni le reporter.
              { ok: false, unread: true, reason: "report hors périmètre" },
      });
  // null est une réponse explicite. Un champ omis ou invalide
  // indique une lecture incomplète, jamais une file de contrôles vide.
  const rollup = commit.statusCheckRollup;
  if (rollup === undefined)
    throw new DiagnosticError("bilan des contrôles absent");
  const contexts = rollup === null ? [] : complete(rollup.contexts);
  const ci = checks(
    contexts,
    bases.get(base).required,
    p.number,
    sharedHead ? null : commit.associatedPullRequests,
  );
  const stop = [],
    pending = [];
  if (emptyDiff(p)) stop.push("aucun fichier modifié, vérifier la clôture");
  if (sharedHead)
    pending.push("tête partagée entre PR ouvertes, contrôles à confirmer");
  if (p.mergeable === "CONFLICTING" || merge === "DIRTY")
    stop.push("conflit avec " + base);
  if (p.reviewDecision === "CHANGES_REQUESTED")
    stop.push("modifications demandées");
  if (ci.failed.length) stop.push("requis en échec : " + ci.failed.join(", "));
  for (const item of ci.blocking) {
    const reasons = item.state === "failed" ? stop : pending;
    reasons.push(`${item.name} · ${item.event} · contrôle ${item.id}`);
  }
  if (ci.optional.length)
    stop.push("hors requis en échec : " + ci.optional.join(", "));
  if (circuit === "eleve" && !approval.valid) {
    if (reviewGap) pending.push(approval.reason);
    else if (approval.from && !approval.cancelled)
      pending.push("report non vérifiable, relire les objets Git");
    else
      stop.push(
        approval.cancelled
          ? "approbation périmée, revoir le diff"
          : "approbation owner absente ou retirée",
      );
  }
  if (draft)
    stop.push(
      "brouillon, vérifier le périmètre et les preuves avant toute décision",
    );
  if (merge === "BLOCKED" || p.reviewDecision === "REVIEW_REQUIRED")
    stop.push("protection ou revue à vérifier");
  if (!rules) pending.push("circuit à confirmer, règles de main indisponibles");
  else if (!circuit)
    pending.push("circuit à confirmer, chemins incomplets ou renommés");
  else if (label !== circuit)
    pending.push("étiquette de circuit absente ou incohérente");
  if (ci.pending.length)
    pending.push("contrôle(s) en attente : " + ci.pending.join(", "));
  if (ci.missing.length)
    pending.push("requis non enregistré(s) : " + ci.missing.join(", "));
  if (merge === "UNSTABLE")
    pending.push("GitHub UNSTABLE, vérifier les contrôles");
  else if (
    !["MERGEABLE", "CONFLICTING"].includes(p.mergeable) ||
    !["CLEAN", "BEHIND", "BLOCKED", "DIRTY"].includes(merge)
  )
    pending.push("mergeabilité à confirmer");
  // null indique explicitement l’absence de demande. Un accord élevé
  // ne rend pas fiable un champ manquant ou une date illisible.
  if (p.autoMergeRequest !== null && !row.armed)
    pending.push("date d’armement indisponible");
  else if (
    !row.armed &&
    !draft &&
    ci.circuit === "success" &&
    circuit !== "eleve"
  )
    pending.push("fusion non armée, vérifier le dernier événement du circuit");
  return {
    ...row,
    main,
    label,
    circuit,
    approval,
    ci,
    reasons: [...stop, ...pending],
    verdict: stop.length ? "ÉCARTÉE" : pending.length ? "ATTENDRE" : "PRÊTE",
  };
}

function display(r) {
  const lines = [
    `#${r.number}  ${r.verdict}  — ${r.title?.slice(0, 70) ?? ""}`,
  ];
  if (!r.ci && r.base)
    lines.push(
      `   tête ${r.head} · base ${r.base} · brouillon ${r.draft ? "oui" : "non"}`,
    );
  if (r.ci) {
    const { ci, approval: a } = r;
    lines.push(
      `   tête ${r.head}  base ${r.base}${r.distance ?? ""}`,
      `   ${r.merge} · circuit ${r.circuit || "?"} · fusion auto ${r.armed ? "ARMÉE" : "non armée"}`,
      `   revue GitHub ${r.decision || "-"} · owner ${a.mode || "sans accord vérifié"} ${a.from ?? ""} · ${a.reason}`,
      `   ${ci.total} contrôles distincts · ${ci.required} requis · DoD ${ci.dod.join(", ") || "absent"} · ${ci.replaced} échec(s) antérieur(s) remplacé(s)`,
    );
  }
  lines.push(
    "   " +
      (r.reasons.join(" | ") ||
        "contrôles relevés satisfaits, admission à confirmer par le train"),
  );
  console.log(lines.map((s) => s.replace(/[\p{Cc}\p{Cf}]/gu, " ")).join("\n"));
}

// gh hérite de GH_HOST. Déduire les deux origines de la configuration,
// jamais des URL renvoyées par la comparaison. Aucun lien n’est suivi.
const host = (process.env.GH_HOST || "github.com").toLowerCase();
function validHost() {
  const [dns, port, extra] = host.split(":");
  return (
    extra === undefined &&
    (port === undefined ||
      (/^[1-9][0-9]{0,4}$/.test(port) && Number(port) <= 65535)) &&
    dns.length <= 253 &&
    dns
      .split(".")
      .every((label) => /^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$/.test(label))
  );
}

function validComparison(comparison, base, head) {
  const apiBase =
    host === "github.com" || host.endsWith(".ghe.com")
      ? "https://api." + host
      : "https://" + host + "/api/v3";
  const { ahead_by: ahead, behind_by: behind, status } = comparison;
  const ancestor = comparison.merge_base_commit?.sha;
  // per_page=1 ne fournit que le premier commit. Les URL de la réponse
  // identifient la paire complète, même si plusieurs têtes partagent ce début.
  const path = repo.toLowerCase() + "/compare/" + base + "..." + head;
  const { url, html_url: html, commits } = comparison;
  if (
    typeof url !== "string" ||
    url.toLowerCase() !== apiBase + "/repos/" + path ||
    typeof html !== "string" ||
    html.toLowerCase() !== "https://" + host + "/" + path ||
    !Array.isArray(commits) ||
    commits.length !== (ahead ? 1 : 0)
  )
    return false;
  if (
    ![ahead, behind].every((n) => Number.isSafeInteger(n) && n >= 0) ||
    comparison.total_commits !== ahead ||
    comparison.base_commit?.sha !== base ||
    !validSha(ancestor)
  )
    return false;
  // La première page ne contient qu’un commit propre à la tête.
  // Il ne peut être commun aux deux côtés et ne peut terminer une
  // série de plusieurs commits qu’à la dernière page.
  if (ahead > 0) {
    const first = commits[0]?.sha;
    if (
      !validSha(first) ||
      first === base ||
      first === ancestor ||
      (first === head) !== (ahead === 1)
    )
      return false;
  }
  // Aucun commit propre à un côté si et seulement si ce côté est
  // l’ancêtre commun. Deux SHA distincts ne peuvent pas être identiques.
  if (
    (ahead === 0) !== (ancestor === head) ||
    (behind === 0) !== (ancestor === base)
  )
    return false;
  if (base === head) return status === "identical" && !ahead && !behind;
  if (!ahead) return status === "behind";
  if (!behind) return status === "ahead";
  return status === "diverged";
}

// Contrôler les révisions ensemble après la dernière comparaison. Une
// réponse compare sur deux anciens SHA peut rester parfaitement valide.
function confirmTargets(rows, byNumber, bases) {
  if (!rows.some((r) => r.verdict === "PRÊTE")) return;
  // Une seule réponse pour les preuves décisives. Une demande de 24
  // dossiers complets a expiré (HTTP 504). Les autres têtes restent
  // contrôlées, sans jamais leur conférer un accord par déduction.
  const ready = rows.filter((r) => r.verdict === "PRÊTE");
  const confirm = new Set(ready.slice(0, chunk).map((r) => r.number));
  for (const r of ready.slice(chunk)) {
    r.verdict = "ATTENDRE";
    r.reasons.push(
      `confirmation limitée à ${chunk} PR, lecture ciblée requise pour #${r.number}`,
    );
  }
  try {
    const current = read(
      (targets.length ? rows : ready.slice(0, chunk)).map((r) =>
        String(r.number),
      ),
      confirm,
    );
    for (const p of current.prs) {
      const before = byNumber.get(p.number);
      if (
        !(confirm.has(p.number)
          ? isDeepStrictEqual(p, before)
          : isDeepStrictEqual(identity(p), identity(before)))
      )
        throw new DiagnosticError("preuves modifiées pendant la lecture");
    }
    confirmProtections(rows, bases);
    return;
  } catch {
    // Une panne ou un délai épuisé interdit aussi de publier un état prêt.
  }
  // Les associations de contrôles dépendent de l'ensemble des têtes.
  for (const r of rows) {
    if (r.verdict !== "PRÊTE") continue;
    r.verdict = "ILLISIBLE";
    r.reasons.push("révisions, avis, contrôles ou protections non confirmés");
  }
}

async function run() {
  if (!validHost()) throw new DiagnosticError("hôte gh invalide");
  // Node limite la durée des temporisations à 2^31 - 1 ms.
  for (const value of [wait, interval]) {
    if (!/^[0-9]+$/.test(value) || Number(value) > 2_147_483)
      throw new DiagnosticError("durée invalide");
  }
  if (Number(interval) < 5) throw new DiagnosticError("intervalle invalide");
  if (Number(wait) > 0) deadline = performance.now() + Number(wait) * 1000;
  let rows, byNumber, bases, confirmQueue;
  for (;;) {
    const started = performance.now();
    bases = new Map();
    const snapshot = read(targets);
    const { prs, canonicalOwner } = snapshot;
    confirmQueue = snapshot.confirmQueue;
    // Seule la liste des numéros survit à une relecture. Une sortie de
    // la file ne prouve ni la fermeture ni la fusion de la PR.
    if (!targets.length && rows?.length) {
      const open = new Set(prs.map((p) => p.number));
      const absent = rows
        .filter((r) => !open.has(r.number))
        .map((r) => String(r.number));
      if (absent.length) {
        const departed = read(absent);
        if (
          departed.canonicalOwner !== canonicalOwner ||
          departed.prs.some((p) => !["CLOSED", "MERGED"].includes(p.state))
        )
          throw new DiagnosticError("sortie de file non confirmée");
        for (const p of departed.prs) prs.push(p);
      }
    }
    // Examiner toute la file avant de croire les associations, même si
    // deux pages donnent chacune une seule PR pour le même commit.
    const heads = new Set();
    const shared = new Set();
    for (const { state, headRefOid } of prs) {
      if (state !== "OPEN") continue;
      if (heads.has(headRefOid)) shared.add(headRefOid);
      heads.add(headRefOid);
    }
    byNumber = new Map(prs.map((p) => [p.number, p]));
    rows = prs.map((p) => {
      try {
        return inspect(p, bases, canonicalOwner, shared.has(p.headRefOid));
      } catch (e) {
        return {
          number: p.number,
          head: validSha(p.headRefOid) ? p.headRefOid : null,
          verdict: "ILLISIBLE",
          reasons: [
            e instanceof DiagnosticError
              ? e.message
              : "lecture impossible, vérifier GitHub et les références Git",
          ],
        };
      }
    });
    const left = remaining();
    if (
      !Number(wait) ||
      !rows.some(
        (r) =>
          r.ci?.pending.length ||
          r.ci?.missing.length ||
          (r.merge === "UNSTABLE" && r.verdict === "ATTENDRE"),
      ) ||
      rows.some((r) => r.verdict === "ILLISIBLE")
    )
      break;
    // Réserver une dernière lecture même quand le budget correspond à
    // l’intervalle par défaut. Estimer son coût par le dernier relevé,
    // garder au moins une seconde et ne jamais sonder à moins de 5 s.
    const reserve = Math.max(1000, Math.ceil(performance.now() - started));
    const step =
      Math.min(Number(interval), Math.floor((left - reserve) / 1000)) * 1000;
    if (step < 5000) break;
    console.error(`relecture dans ${step / 1000} s`);
    await sleep(step);
    if (remaining() <= 0) break;
  }
  // Comparer chaque PR ciblée après l’attente. À budget épuisé, timeLimit
  // refuse tout nouvel appel gh et chaque comparaison manquante est signalée.
  const behind = new Set();
  for (const r of rows.filter((r) => targets.length && r.ci)) {
    try {
      const c = api(
        "--method",
        "GET",
        `repos/${repo}/compare/${r.main}...${r.head}?per_page=1`,
      );
      if (
        !validComparison(c, r.main, r.head) ||
        (r.merge === "BEHIND" && c.behind_by === 0) ||
        (c.ahead_by === 0 && !emptyDiff(byNumber.get(r.number)))
      )
        throw new DiagnosticError("comparaison incohérente");
      if (c.behind_by) behind.add(r);
      r.distance = ` · retard ${c.behind_by}, avance ${c.ahead_by}`;
    } catch {
      r.verdict = "ILLISIBLE";
      r.reasons.push("comparaison indisponible");
    }
  }
  confirmTargets(rows, byNumber, bases);
  // Dernière lecture de la file ouverte, y compris vide ou sur une seule
  // page. Les PR fermées relues par numéro ne font pas partie de ces pages.
  // Ce contrôle borne le relevé sans garantir une transaction entre API.
  confirmQueue?.();
  // Conserver les confirmations et la priorité des refus et erreurs.
  for (const r of rows) {
    if (r.merge !== "BEHIND" && !behind.has(r)) continue;
    if (r.verdict === "PRÊTE") r.verdict = "ATTENDRE";
    if (r.verdict === "ATTENDRE")
      r.reasons.push("branche en retard, le train peut la synchroniser");
  }
  const at = new Date().toISOString();
  if (format === "json") console.log(JSON.stringify({ at, repo, rows }));
  else {
    console.log(`# État des PR — ${at} — ${repo}`);
    rows.forEach(display);
  }
  const has = (verdict) => rows.some((r) => r.verdict === verdict);
  process.exitCode = has("ILLISIBLE")
    ? 2
    : has("ÉCARTÉE")
      ? 1
      : has("ATTENDRE")
        ? 3
        : 0;
}

run().catch(() => {
  console.error(
    "Relevé incomplet ou illisible. Vérifier gh et les références.",
  );
  process.exitCode = 2;
});
