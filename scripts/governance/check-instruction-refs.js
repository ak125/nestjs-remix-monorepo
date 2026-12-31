#!/usr/bin/env node
/**
 * scripts/governance/check-instruction-refs.js
 *
 * Les consignes des agents ne citent que ce qui existe. Lit CLAUDE.md et AGENTS.md (racine et
 * workspaces), les SKILL.md (.claude/skills et workspaces) et .claude/rules/*.md, puis compare
 * leurs citations au contenu SUIVI PAR GIT, pour que le verdict soit le même en local et en CI.
 *
 * Contrôles. Les cinq premiers ne lisent que le texte entre accents graves (code en ligne et
 * blocs sans langage ou de shell) :
 *   [CHEMIN]    chemin du dépôt ou nom de script cité, introuvable
 *   [COMMANDE]  script npm/pnpm absent du package.json concerné
 *   [LANCE]     fichier lancé par node, bash, sh, tsx ou python, introuvable
 *   [WORKFLOW]  fichier de .github/workflows cité, introuvable
 *   [ETAPE]     étape ou job attribué nommément à un workflow qui ne le contient pas, job ou
 *               workflow désigné par son nom et présent dans aucun workflow
 *   [COPIE]     AGENTS.md qui recopie le CLAUDE.md voisin, ou qui n'y renvoie pas
 *   [SKILL]     skill invisible à la racine ou, dans un workspace déclaré, contrat de démarrage
 *               manquant ou source non partagée entre les deux outils
 *
 * Non signalés : prose sans accents graves ; URL ; chemins hors du dépôt (/…, ~, C:\…) ; motifs
 * (*, <…>, $VAR, …) ; citation que la phrase dit elle-même absente (« X n'existe plus », « X,
 * retiré ») ; nom court d'un .md ou .json sans dossier (souvent une mémoire ou un exemple).
 * Comptés à part, non mesurés : chemins ignorés par un .gitignore ou d'un sous-module.
 *
 * Citation d'un autre dépôt : listée à part (« autre dépôt : non mesuré »), jamais comptée comme
 * vérifiée. Il faut que la consigne nomme un dépôt de la liste fermée AUTRES_DEPOTS, avec ou sans
 * « ak125/ », à l'un de ces endroits :
 *   - en tête du chemin : `automecanik-raw/manifests/x.yaml` ; la marque ne vaut que pour lui ;
 *   - sur la ligne de la citation, ou dans le titre le plus proche au-dessus d'elle. Cette marque ne
 *     couvre ni un nom sans dossier, ni un chemin relatif (./, ../), ni un chemin dont le premier
 *     dossier existe ici : rien ne dit alors qu'il n'est pas de ce dépôt. Le préfixer.
 * « un autre dépôt », « côté wiki » ou un dépôt hors liste n'exemptent rien.
 *
 * Ligne de base : audit/baselines/instruction-refs-baseline.json gèle les écarts déjà présents,
 * par identité (contrôle, fichier, cible), sans numéro de ligne. Un écart gelé est listé sans
 * échec ; un écart nouveau fait échouer ; une entrée qui ne correspond plus à rien est signalée
 * à retirer. La garde ne corrige rien et n'écrit que sur --write-baseline.
 *
 * Ce qu'elle ne prouve pas : qu'une commande réussit, qu'une étape de workflow s'exécute, ni
 * qu'une consigne est juste. Elle prouve qu'une chose citée est présente dans l'index git.
 *
 * Avis non bloquants (avis en JSON, stderr en mode texte) : règles de workspace,
 * liens, homonymes et déclarations de hooks de projet. Jamais gelés dans la baseline.
 *
 * Usage :
 *   node scripts/governance/check-instruction-refs.js [--root <dossier>] [--baseline <fichier>]
 *   node scripts/governance/check-instruction-refs.js --json
 *   node scripts/governance/check-instruction-refs.js --skills          (table de visibilité)
 *   node scripts/governance/check-instruction-refs.js --write-baseline  (à relire dans le diff)
 *
 * Codes de sortie : 0 aucun écart nouveau ; 1 au moins un écart nouveau ; 2 contrôle impossible.
 */
"use strict";

const fs = require("node:fs");
const path = require("node:path");
const { spawnSync } = require("node:child_process");

const BASELINE_DEFAUT = "audit/baselines/instruction-refs-baseline.json";
const WORKFLOWS = ".github/workflows/";
/** Emplacement du checkout partagé : un chemin absolu qui y mène est un chemin du dépôt. */
const PREFIXE_CHECKOUT = "/opt/automecanik/app/";

/** Liste fermée des dépôts voisins (ak125/…) que les consignes citent : leur contenu n'est pas ici. */
const AUTRES_DEPOTS = [
  "automecanik-rag",
  "automecanik-raw",
  "automecanik-wiki",
  "governance-vault",
];
const NOM_DEPOT = "(?:ak125/)?(" + AUTRES_DEPOTS.join("|") + ")";
const DEPOT_EN_TETE = new RegExp("^" + NOM_DEPOT + "/");
/** Le nom seul : « automecanik-wiki/exports/x » ou « governance-vault-ops » ne marquent pas la ligne. */
const DEPOT_NOMME = new RegExp("(?<![\\w./@-])" + NOM_DEPOT + "(?![\\w/-])");

const FICHIER_CONSIGNE = [
  /^(CLAUDE|AGENTS)\.md$/,
  /^workspaces\/[^/]+\/(CLAUDE|AGENTS)\.md$/,
  /^(workspaces\/[^/]+\/)?\.claude\/skills\/.+\/SKILL\.md$/,
  /^\.claude\/rules\/[^/]+\.md$/,
];

const EXTENSION_SCRIPT = /\.(sh|bash|js|mjs|cjs|ts|mts|cts|tsx|jsx|py|ps1)$/;
const EXTENSION_FICHIER =
  /\.(sh|bash|js|mjs|cjs|ts|mts|cts|tsx|jsx|py|ps1|md|mdx|json|jsonl|ya?ml|sql|css|csv|toml|txt)$/;
const LANGAGE_SHELL = /^(|bash|sh|shell|zsh|console|text|txt)$/;

// ---------------------------------------------------------------------------------------------
// Lecture du dépôt

function arret(message) {
  console.error("[FATAL] check-instruction-refs — " + message);
  process.exit(2);
}

function git(racine, args, options = {}) {
  return spawnSync("git", ["-C", racine, ...args], {
    encoding: "utf8",
    maxBuffer: 256 * 1024 * 1024,
    ...options,
  });
}

/** Index git : fichiers, dossiers qui en découlent, noms courts. */
function lireIndex(racine) {
  const r = git(racine, ["ls-files", "-s", "-z"]);
  if (r.status !== 0)
    throw new Error(
      "git ls-files impossible dans " + racine + " : " + r.stderr,
    );
  const entrees = r.stdout
    .split("\0")
    .filter(Boolean)
    .map((l) => ({
      mode: l.slice(0, 6),
      chemin: l.slice(l.indexOf("\t") + 1),
    }));
  const fichiers = new Set(entrees.map((e) => e.chemin));
  const sousModules = entrees
    .filter((e) => e.mode === "160000")
    .map((e) => e.chemin);
  const dossiers = new Set();
  const parNom = new Map();
  for (const f of fichiers) {
    for (
      let d = path.posix.dirname(f);
      d !== "." && !dossiers.has(d);
      d = path.posix.dirname(d)
    ) {
      dossiers.add(d);
    }
    const nom = path.posix.basename(f);
    if (!parNom.has(nom)) parNom.set(nom, []);
    parNom.get(nom).push(f);
  }
  const premiers = new Set([...dossiers].filter((d) => !d.includes("/")));
  const mesures = {
    chemins: 0,
    commandes: 0,
    lances: 0,
    workflows: 0,
    etapes: 0,
  };
  return {
    racine,
    fichiers,
    dossiers,
    sousModules,
    parNom,
    premiers,
    mesures,
    ignores: new Map(),
    nonMesurables: new Set(),
    autresDepots: new Map(),
  };
}

const lire = (index, f) => fs.readFileSync(path.join(index.racine, f), "utf8");

/** Ignoré par un .gitignore du dépôt ; les exclusions propres au poste ne comptent pas. */
function estIgnore(index, chemin) {
  if (!index.ignores.has(chemin)) {
    const r = git(index.racine, [
      "check-ignore",
      "-v",
      "--no-index",
      "--",
      chemin,
    ]);
    const m = r.stdout.match(/^(.*?):\d+:(.*)\t/);
    index.ignores.set(
      chemin,
      Boolean(m) &&
        /(^|\/)\.gitignore$/.test(m[1]) &&
        !path.isAbsolute(m[1]) &&
        !m[2].startsWith("!"),
    );
  }
  return index.ignores.get(chemin);
}

// ---------------------------------------------------------------------------------------------
// Extraction : seul le texte entre accents graves devient une citation

/**
 * Rend les citations d'un texte Markdown. Pour un code en ligne, avant et apres portent la
 * prose qui le sépare des citations voisines du même paragraphe : c'est là que se lit « n'existe
 * plus » ou « étape X de Y », jamais plus loin. titre est le titre le plus proche au-dessus.
 */
function extraireCitations(texte) {
  const citations = [];
  const lignes = texte.split("\n");
  let paragraphe = [];
  let debut = 0;
  let titre = "";
  const vider = () => {
    if (paragraphe.length)
      for (const c of citationsEnLigne(paragraphe.join("\n"), debut))
        citations.push({ ...c, titre });
    paragraphe = [];
  };
  for (let i = 0; i < lignes.length; i++) {
    const ouverture = lignes[i].match(/^[\s>]*(`{3,}|~{3,})\s*([\w-]*)/);
    if (ouverture) {
      vider();
      const contenu = [];
      const ligne = i + 2;
      for (i++; i < lignes.length; i++) {
        const l = lignes[i].replace(/^[\s>]*/, "");
        if (l.startsWith(ouverture[1]) && /^[`~]+\s*$/.test(l)) break;
        contenu.push(lignes[i]);
      }
      citations.push({
        bloc: true,
        langage: ouverture[2].toLowerCase(),
        ligne,
        texte: contenu.join("\n"),
        titre,
      });
    } else if (/^[\s>]*$/.test(lignes[i])) {
      vider();
    } else {
      // Une puce, un titre ou une ligne de tableau ouvre une unité de lecture nouvelle.
      if (/^[\s>]*([-*+]|\d+[.)]|#+|\|)\s?/.test(lignes[i])) vider();
      if (/^ {0,3}#{1,6}\s/.test(lignes[i])) titre = lignes[i];
      if (!paragraphe.length) debut = i + 1;
      paragraphe.push(lignes[i]);
    }
  }
  vider();
  return citations;
}

function citationsEnLigne(texte, ligneDebut) {
  const trouvees = [...texte.matchAll(/(?<!`)(`+)(?!`)([\s\S]*?[^`])\1(?!`)/g)];
  return trouvees.map((m, i) => {
    const fin = m.index + m[0].length;
    const precedente = trouvees[i - 1];
    const suivante = trouvees[i + 1];
    return {
      bloc: false,
      ligne: ligneDebut + texte.slice(0, m.index).split("\n").length - 1,
      texte: m[2].replace(/\s*\n[\s>]*/g, " ").trim(),
      avant: texte.slice(
        precedente ? precedente.index + precedente[0].length : 0,
        m.index,
      ),
      apres: texte.slice(fin, suivante ? suivante.index : texte.length),
    };
  });
}

const RETIRE = "(?:retir|supprim)ée?s?";
/** « X, retiré », « (X, Y) est retiré », « le prompt retiré X » : collé à la citation, pas plus loin. */
const DITE_RETIREE = new RegExp(
  "^[\\s,()—–-]*(?:(?:est|sont|a été|ont été)\\s+)?" + RETIRE + "(?![\\p{L}])",
  "iu",
);
const DITE_RETIREE_AVANT = new RegExp("(?<![\\p{L}])" + RETIRE + "\\s+$", "iu");
const DITE_ABSENTE =
  /^[^.;!?]*?(\bn['’](existe(nt)?\s+(plus|pas)|(a|ont)\s+jamais\s+existé)|\b(does|do)\s+not\s+exist|\bno\s+longer\s+exists?)/i;
const DITE_ABSENTE_AVANT =
  /\bn['’]existe(nt)?\s+(plus|pas)\s+(de\s+|d['’])?$|\bthere\s+is\s+no\s+$/i;
const LIAISON = /^\s*(,|et|ni|ou|and|or|nor)\s*$/i;

/** Vrai si la phrase dit elle-même que la chose citée est absente. Les énumérations suivent. */
function diteAbsente(citations, i) {
  if (citations[i].bloc) return false;
  if (
    DITE_ABSENTE_AVANT.test(citations[i].avant) ||
    DITE_RETIREE_AVANT.test(citations[i].avant)
  )
    return true;
  let j = i;
  while (
    LIAISON.test(citations[j].apres) &&
    citations[j + 1] &&
    !citations[j + 1].bloc
  )
    j++;
  return (
    DITE_ABSENTE.test(citations[j].apres) ||
    DITE_RETIREE.test(citations[j].apres)
  );
}

// ---------------------------------------------------------------------------------------------
// Chemins

/** Déplie a{b,c}d ; un {jeton} sans virgule reste tel quel et sera écarté comme motif. */
function deplier(s) {
  const m = s.match(/^([\s\S]*?)\{([^{}]*,[^{}]*)\}([\s\S]*)$/);
  return m ? m[2].split(",").flatMap((v) => deplier(m[1] + v + m[3])) : [s];
}

/** Rend le chemin cité sans ponctuation, ancre ni numéro de ligne, ou null si ce n'en est pas un. */
function nettoyer(brut) {
  let s = brut.replace(/^[("'[]+/, "").replace(/[)"'\],;:.]+$/, "");
  s = s.replace(/#.*$/, "").replace(/:\d+([-:,]\d+)*$/, "");
  if (s.startsWith(PREFIXE_CHECKOUT)) s = s.slice(PREFIXE_CHECKOUT.length);
  if (!s || /[*<>$…{}|=@\\?%!"'()[\],:+]|\.\.\.|YYYY|AAAA/.test(s)) return null;
  if (/^[/~-]/.test(s)) return null;
  return s;
}

/** Dossiers depuis lesquels une consigne peut citer un chemin : racine, workspace, le sien. */
function bases(fichier) {
  const ws = fichier.match(/^workspaces\/[^/]+/);
  return [...new Set(["", ws ? ws[0] : "", path.posix.dirname(fichier)])];
}

function joindre(base, chemin) {
  const p = path.posix
    .normalize(path.posix.join(base || ".", chemin))
    .replace(/\/$/, "");
  return p.startsWith("..") ? null : p;
}

/** Dépôt voisin que la consigne donne elle-même à un chemin absent d'ici, ou null. */
function autreDepot(index, depuis, chemin, texteLigne, titre) {
  const enTete = chemin.match(DEPOT_EN_TETE);
  if (enTete) return { depot: enTete[1], marque: "dans le chemin" };
  if (!chemin.includes("/") || /^\.\.?\//.test(chemin)) return null;
  const premier = chemin.split("/")[0];
  if (depuis.some((b) => index.dossiers.has(joindre(b, premier)))) return null;
  const surLigne = texteLigne.match(DEPOT_NOMME);
  if (surLigne) return { depot: surLigne[1], marque: "sur la ligne" };
  const auTitre = titre.match(DEPOT_NOMME);
  return auTitre && { depot: auTitre[1], marque: "dans le titre" };
}

/** present, absent, ou sans verdict possible (hors). */
function resoudre(index, depuis, chemin) {
  const essais = depuis
    .map((b) => joindre(b, chemin))
    .filter((p) => p !== null);
  // Tous les essais sortent du dépôt : le chemin ne le concerne pas.
  if (!essais.length) return "hors";
  if (
    essais.some(
      (p) => p === "." || index.fichiers.has(p) || index.dossiers.has(p),
    )
  )
    return "present";
  // Chemin abrégé : « payments/services/x.service.ts » désigne un fichier par sa fin.
  const nu = chemin.replace(/^\.\//, "").replace(/\/$/, "");
  const candidats = index.parNom.get(path.posix.basename(nu)) || [];
  if (
    !nu.startsWith("../") &&
    candidats.some((f) => f === nu || f.endsWith("/" + nu))
  )
    return "present";
  if (essais.some((p) => index.sousModules.some((m) => p.startsWith(m + "/"))))
    return "hors";
  const marque = chemin.endsWith("/") ? "/" : "";
  if (essais.some((p) => estIgnore(index, p + marque))) return "hors";
  return "absent";
}

/** Un mot cité est-il un chemin du dépôt ? Dans un doute, non : la garde se tait. */
function ressembleAUnChemin(index, fichier, chemin) {
  if (/^\.\.?\//.test(chemin)) return true;
  if (!chemin.includes("/"))
    return EXTENSION_SCRIPT.test(chemin) && !/^\./.test(chemin);
  const premier = chemin.split("/")[0];
  if (index.premiers.has(premier)) return true;
  return EXTENSION_FICHIER.test(chemin);
}

// ---------------------------------------------------------------------------------------------
// Commandes

function lirePaquets(index) {
  const parDossier = new Map();
  const parNom = new Map();
  for (const f of index.parNom.get("package.json") || []) {
    let contenu;
    try {
      contenu = JSON.parse(lire(index, f));
    } catch {
      continue;
    }
    const dossier = path.posix.dirname(f) === "." ? "" : path.posix.dirname(f);
    const paquet = {
      dossier,
      scripts: new Set(Object.keys(contenu.scripts || {})),
    };
    parDossier.set(dossier, paquet);
    if (contenu.name) parNom.set(contenu.name, paquet);
  }
  return { parDossier, parNom };
}

/** Découpe un texte de shell en commandes simples, chacune avec le dossier où elle s'exécute. */
function commandes(texte) {
  const sorties = [];
  let dossier = "";
  texte
    .replace(/\\\n/g, " ")
    .split("\n")
    .forEach((ligne, i) => {
      // « (cd x && …) » ne change pas le dossier des lignes suivantes.
      const avant = dossier;
      for (const morceau of ligne
        .replace(/(^|\s)#.*$/, "")
        .split(/&&|\|\||[;|]/)) {
        let mots = morceau
          .trim()
          .replace(/^[$>]\s+/, "")
          .split(/\s+/)
          .filter(Boolean);
        while (
          mots.length &&
          (/^[A-Z_][A-Z0-9_]*=/.test(mots[0]) ||
            /^(sudo|time|exec|then|do|else)$/.test(mots[0]))
        )
          mots.shift();
        if (mots[0] === "timeout") mots = mots.slice(2);
        if (!mots.length) continue;
        mots = mots.map((m) => m.replace(/^["'(]+|["')]+$/g, ""));
        if (mots[0] === "cd") {
          const cible = (mots[1] || "").startsWith(
            PREFIXE_CHECKOUT.slice(0, -1),
          )
            ? mots[1].slice(PREFIXE_CHECKOUT.length) || "."
            : mots[1] || "";
          // Dossier inconnu ou hors du dépôt : ce qui suit n'est pas mesurable.
          dossier =
            cible && !/^[/~$<-]/.test(cible) && dossier !== null
              ? joindre(dossier, cible)
              : null;
          if (dossier === ".") dossier = "";
          continue;
        }
        sorties.push({ mots, dossier, decalage: i });
      }
      if (/\(\s*cd\s/.test(ligne)) dossier = avant;
    });
  return sorties;
}

const PNPM_INTERNES =
  /^(add|audit|bin|config|create|dedupe|deploy|dlx|exec|fetch|i|import|info|init|install|link|list|ls|outdated|pack|patch|prune|publish|rebuild|remove|rm|root|setup|store|unlink|up|update|why|-.*)$/;

/** Script demandé à npm ou pnpm, et le package.json qui doit le déclarer. */
function scriptDemande(mots) {
  if (mots[0] !== "npm" && mots[0] !== "pnpm") return null;
  let paquet = null;
  const reste = [];
  for (let i = 1; i < mots.length; i++) {
    const m = mots[i].match(
      /^(-w|--workspace|--prefix|-C|--dir|--filter|-F)(?:=(.+))?$/,
    );
    if (m && !(mots[0] === "pnpm" && m[1] === "-w"))
      paquet = m[2] || mots[++i] || "";
    else if (
      mots[i] === "--if-present" ||
      mots[i] === "--workspaces" ||
      mots[i] === "-ws"
    )
      return null;
    else if (mots[i] === "--") break;
    else if (!mots[i].startsWith("-")) reste.push(mots[i]);
  }
  let script = null;
  if (reste[0] === "run" || reste[0] === "run-script") script = reste[1];
  else if (/^(test|start|stop|restart)$/.test(reste[0] || ""))
    script = reste[0];
  else if (mots[0] === "pnpm" && reste[0] && !PNPM_INTERNES.test(reste[0]))
    script = reste[0];
  if (!script || !/^[\w:.-]+$/.test(script)) return null;
  return { script, paquet };
}

/** Fichiers confiés à un interpréteur. Rend [] pour -e, -c, -m et les motifs. */
function fichiersLances(mots) {
  let i = 0;
  if (mots[0] === "npx") {
    i = 1;
    while (mots[i] && mots[i].startsWith("-")) i++;
    if (mots[i] !== "tsx") return [];
  }
  if (!/^(node|bash|sh|tsx|python3?)$/.test(mots[i] || "")) return [];
  const test = mots.includes("--test");
  const lances = [];
  for (i++; i < mots.length; i++) {
    const m = mots[i];
    if (/^(-e|-c|-m|-p|-s|--eval|--print|--version|--help)$/.test(m))
      return lances;
    if (/^(-r|--require|--import|--loader|--tsconfig)$/.test(m)) i++;
    else if (/^[<>]|^\d>/.test(m)) break;
    else if (!m.startsWith("-")) {
      if (m.includes("/") || EXTENSION_SCRIPT.test(m)) lances.push(m);
      if (!test) break;
    }
  }
  return lances;
}

// ---------------------------------------------------------------------------------------------
// Contrôle d'un fichier de consigne

function controlerFichier(index, paquets, fichier, ecarts) {
  const texte = lire(index, fichier);
  const lignes = texte.split("\n");
  const citations = extraireCitations(texte);
  const vus = new Set();
  const signaler = (controle, cible, ligne, message) => {
    // Une cible n'est rapportée qu'une fois par fichier, sous son contrôle le plus précis.
    if (vus.has(cible)) return;
    vus.add(cible);
    ecarts.push({ controle, fichier, cible, ligne, message });
  };
  /** Comme resoudre, plus « ailleurs » : absent d'ici et attribué à un autre dépôt. */
  const situer = (depuis, chemin, ligne, titre) => {
    const etat = resoudre(index, depuis, chemin);
    if (etat !== "absent") return etat;
    const ailleurs = autreDepot(
      index,
      depuis,
      chemin,
      lignes[ligne - 1],
      titre,
    );
    if (!ailleurs) return etat;
    const id = fichier + "\t" + chemin;
    if (!index.autresDepots.has(id))
      index.autresDepots.set(id, {
        fichier,
        ligne,
        cible: chemin,
        ...ailleurs,
      });
    return "ailleurs";
  };

  citations.forEach((c, i) => {
    const shell = !c.bloc || LANGAGE_SHELL.test(c.langage);
    if (!shell || diteAbsente(citations, i)) return;

    for (const { mots, dossier, decalage } of commandes(c.texte)) {
      if (dossier === null) continue;
      const ligne = c.ligne + decalage;
      const demande = scriptDemande(mots);
      if (demande)
        controlerScript(
          index,
          paquets,
          fichier,
          demande,
          dossier,
          ligne,
          signaler,
        );
      for (const lance of fichiersLances(mots)) {
        for (const chemin of deplier(lance).map(nettoyer)) {
          if (!chemin) continue;
          const depuis = dossier
            ? [dossier, ...bases(fichier)]
            : bases(fichier);
          const etat = situer(depuis, chemin, ligne, c.titre);
          if (etat === "ailleurs") continue;
          index.mesures.lances++;
          if (etat === "absent") {
            signaler(
              "LANCE",
              chemin,
              ligne,
              "fichier lancé par « " + mots[0] + " », introuvable",
            );
          }
        }
      }
    }

    c.texte.split("\n").forEach((texteLigne, n) => {
      const mots = texteLigne.split(/\s+/).filter(Boolean);
      for (const mot of mots) {
        for (const chemin of deplier(mot).map(nettoyer)) {
          if (!chemin) continue;
          const seul = mots.length === 1 && !c.bloc;
          const workflow =
            chemin.startsWith(WORKFLOWS) ||
            (seul && /^[\w.-]+\.yml$/.test(chemin));
          // Dans une commande ou un bloc, seul un chemin enraciné dans le dépôt est retenu.
          if (!workflow && !ressembleAUnChemin(index, fichier, chemin))
            continue;
          if (!workflow && !seul && !index.premiers.has(chemin.split("/")[0]))
            continue;
          const etat = situer(bases(fichier), chemin, c.ligne + n, c.titre);
          if (etat === "ailleurs") continue;
          index.mesures[workflow ? "workflows" : "chemins"]++;
          if (etat === "hors")
            index.nonMesurables.add(fichier + " : " + chemin);
          if (etat !== "absent") continue;
          if (workflow)
            signaler(
              "WORKFLOW",
              chemin,
              c.ligne + n,
              "fichier de workflow introuvable",
            );
          else
            signaler(
              "CHEMIN",
              chemin,
              c.ligne + n,
              "introuvable dans le dépôt",
            );
        }
      }
    });
  });

  controlerEtapes(index, citations, signaler);
}

function controlerScript(
  index,
  paquets,
  fichier,
  { script, paquet },
  dossier,
  ligne,
  signaler,
) {
  let cible;
  if (paquet !== null) {
    const chemin = nettoyer(paquet);
    cible =
      paquets.parNom.get(paquet) ||
      (chemin && paquets.parDossier.get(joindre(dossier, chemin)));
    if (!cible) {
      if (/[*<$.]/.test(paquet)) return;
      signaler(
        "COMMANDE",
        script + " (" + paquet + ")",
        ligne,
        "paquet « " + paquet + " » introuvable",
      );
      return;
    }
  } else {
    // npm remonte au package.json le plus proche du dossier de lancement.
    const ws = fichier.match(/^workspaces\/[^/]+/);
    let d = dossier || (ws && paquets.parDossier.has(ws[0]) ? ws[0] : "");
    while (d && !paquets.parDossier.has(d))
      d = path.posix.dirname(d) === "." ? "" : path.posix.dirname(d);
    cible = paquets.parDossier.get(d);
    if (!cible) return;
  }
  index.mesures.commandes++;
  if (cible.scripts.has(script)) return;
  const ou = (cible.dossier ? cible.dossier + "/" : "") + "package.json";
  signaler(
    "COMMANDE",
    script + " (" + ou + ")",
    ligne,
    "script « " + script + " » absent de " + ou,
  );
}

/**
 * « étape X de W.yml » ou « W.yml (job X) » : X doit figurer dans W. « le job X », « le workflow X »
 * sans fichier nommé : X doit figurer dans au moins un workflow. Une étape sans workflow nommé
 * n'est pas lue : le mot sert aussi pour des procédures qui ne sont pas des workflows.
 */
function controlerEtapes(index, citations, signaler) {
  const NOM = "(?:étapes?|jobs?|steps?)";
  const entre = new RegExp(
    "^\\s*(?:de|du|dans|of|in)\\s+(?:le\\s+)?(?:workflow\\s+)?$",
    "i",
  );
  const annonce = new RegExp("(?:^|[\\s('’])" + NOM + "\\s+$", "i");
  const apresWorkflow = new RegExp("^\\s*[(,:]?\\s*" + NOM + "\\s+$", "i");
  const seule = /(?:^|[\s('’])(?:jobs?|workflows?)\s+$/i;
  const tous = [...index.fichiers].filter((f) => f.startsWith(WORKFLOWS));
  const workflow = (c) => {
    const p =
      c && !c.bloc && /\.ya?ml$/.test(c.texte) ? nettoyer(c.texte) : null;
    if (!p) return null;
    return (
      [p, WORKFLOWS + p].find(
        (f) => f.startsWith(WORKFLOWS) && index.fichiers.has(f),
      ) || null
    );
  };
  citations.forEach((c, i) => {
    if (c.bloc || diteAbsente(citations, i)) return;
    const precedente = citations[i - 1];
    const suivante = citations[i + 1];
    let w = null;
    if (annonce.test(c.avant) && entre.test(c.apres)) w = workflow(suivante);
    if (!w && precedente && apresWorkflow.test(precedente.apres))
      w = workflow(precedente);
    if (!w && (!seule.test(c.avant) || /\.ya?ml$/.test(c.texte))) return;
    index.mesures.etapes++;
    if ((w ? [w] : tous).some((f) => lire(index, f).includes(c.texte))) return;
    const ou = w || WORKFLOWS;
    signaler(
      "ETAPE",
      c.texte + " @ " + ou,
      c.ligne,
      w ? "absent de " + w : "dans aucun fichier de " + ou,
    );
  });
}

// ---------------------------------------------------------------------------------------------
// AGENTS.md : renvoyer, ne pas recopier

const TAILLE_FENETRE = 8;
const PART_COPIEE_MAX = 0.3;

function fenetres(texte) {
  const mots = texte.toLowerCase().match(/[\p{L}\p{N}_./-]+/gu) || [];
  const sorties = new Set();
  for (let i = 0; i + TAILLE_FENETRE <= mots.length; i++)
    sorties.add(mots.slice(i, i + TAILLE_FENETRE).join(" "));
  return sorties;
}

function controlerAgents(index, fichier, ecarts) {
  const voisin = path.posix.join(path.posix.dirname(fichier), "CLAUDE.md");
  if (!index.fichiers.has(voisin)) return;
  // Un lien symbolique vers CLAUDE.md est un renvoi : il n'y a qu'un texte.
  if (fs.lstatSync(path.join(index.racine, fichier)).isSymbolicLink()) return;
  const texte = lire(index, fichier);
  if (!/CLAUDE\.md/.test(texte)) {
    ecarts.push({
      controle: "COPIE",
      fichier,
      cible: "renvoi",
      ligne: 1,
      message: "ne renvoie pas à " + voisin,
    });
  }
  const siennes = fenetres(texte);
  const autres = fenetres(lire(index, voisin));
  const communes = [...siennes].filter((f) => autres.has(f)).length;
  const part = siennes.size ? communes / siennes.size : 0;
  if (part > PART_COPIEE_MAX) {
    ecarts.push({
      controle: "COPIE",
      fichier,
      cible: "recopie",
      ligne: 1,
      message:
        Math.round(part * 100) +
        " % de son texte est repris mot pour mot de " +
        voisin,
    });
  }
}

// ---------------------------------------------------------------------------------------------
// Visibilité des skills

/**
 * Découverte au démarrage, d'après les documentations de Claude Code et de Codex : chacun lit le
 * dossier de lancement et ses parents jusqu'à la racine git, l'un <dossier>/.claude/skills/<nom>/,
 * l'autre <dossier>/.agents/skills/<nom>/ (liens suivis). Claude Code peut aussi charger un skill
 * de sous-dossier plus tard, en touchant un fichier de ce dossier : ce n'est pas mesuré ici.
 */
function visibiliteSkills(index) {
  const reel = (p) => {
    try {
      return fs.realpathSync(path.join(index.racine, p));
    } catch {
      return null;
    }
  };
  const skills = [...index.fichiers].filter(
    (f) =>
      /(^|\/)\.claude\/skills\/.+\/SKILL\.md$/.test(f) &&
      FICHIER_CONSIGNE[2].test(f),
  );
  const lanceurs = [
    "",
    ...[...index.dossiers].filter((d) => /^workspaces\/[^/]+$/.test(d)).sort(),
  ];
  return skills.sort().map((skill) => {
    const nom = path.posix.basename(path.posix.dirname(skill));
    const vuDepuis = (sousDossier) =>
      lanceurs.filter((l) => {
        const vu = reel(path.posix.join(l, sousDossier, nom, "SKILL.md"));
        return vu !== null && vu === reel(skill);
      });
    return {
      skill,
      claude: vuDepuis(".claude/skills"),
      codex: vuDepuis(".agents/skills"),
    };
  });
}

const nomLanceur = (l) => l || "racine";
const decrire = (liste) =>
  liste.length ? liste.map(nomLanceur).join(", ") : "nulle part";

// La première colonne de la carte existante désigne les répertoires de départ.
// Sans déclaration, le contrôle racine reste applicable.
function controlerSkills(index, visibilite, ecarts) {
  const carte = ".claude/knowledge/workspaces.md";
  const texte = index.fichiers.has(carte) ? lire(index, carte) : "";
  const declares = new Set(
    [...texte.matchAll(/^\|[ \t]*`(workspaces\/[\w.-]+)\/?`[ \t]*\|/gm)].map(
      (m) => m[1],
    ),
  );
  for (const v of visibilite) {
    const ws = v.skill.match(/^(workspaces\/[^/]+)\//)?.[1];
    let motif;
    if (declares.has(ws)) {
      const prioritaire = ws + "/AGENTS.override.md";
      const agents = index.fichiers.has(prioritaire)
        ? prioritaire
        : ws + "/AGENTS.md";
      const manquant = [agents, ws + "/CLAUDE.md"].find(
        (f) => !index.fichiers.has(f) || !lire(index, f).trim(),
      );
      const lien = ws + "/.agents/skills";
      if (manquant) motif = "contrat absent ou vide : " + manquant;
      else if (!index.fichiers.has(lien)) motif = "lien non suivi : " + lien;
      else if (!v.claude.includes(ws) || !v.codex.includes(ws))
        motif = "source locale commune introuvable depuis " + ws;
      else continue;
    } else {
      if (v.claude.includes("") || v.codex.includes("")) continue;
      motif = "invisible depuis la racine";
    }
    ecarts.push({
      controle: "SKILL",
      fichier: v.skill,
      cible: declares.has(ws) ? ws : "racine",
      ligne: 1,
      message:
        motif +
        " ; Claude Code : " +
        decrire(v.claude) +
        " ; Codex : " +
        decrire(v.codex),
    });
  }
}

// ---------------------------------------------------------------------------------------------
// Ligne de base et sortie

const cle = (e) => [e.controle, e.fichier, e.cible].join("\t");

function lireBaseline(chemin) {
  if (!fs.existsSync(chemin)) return [];
  const contenu = JSON.parse(fs.readFileSync(chemin, "utf8"));
  if (!Array.isArray(contenu.ecarts))
    throw new Error("ligne de base sans tableau « ecarts » : " + chemin);
  const vues = new Set();
  for (const e of contenu.ecarts) {
    if (!e.controle || !e.fichier || !e.cible)
      throw new Error(
        "entrée incomplète dans " + chemin + " : " + JSON.stringify(e),
      );
    const identite = cle(e);
    if (vues.has(identite))
      throw new Error("doublon dans " + chemin + " : " + identite);
    vues.add(identite);
  }
  return contenu.ecarts;
}

function ecrireBaseline(chemin, ecarts) {
  const contenu = {
    schemaVersion: "1.0.0",
    _contract:
      "Écarts déjà présents dans les consignes, gelés par identité (contrôle, fichier, cible). Dette à résorber, pas une dérogation : une entrée se retire quand la consigne est corrigée. Un ajout à la main ou par --write-baseline se relit et se motive dans la PR.",
    garde: "scripts/governance/check-instruction-refs.js",
    ecarts: ecarts.map(({ controle, fichier, cible }) => ({
      controle,
      fichier,
      cible,
    })),
  };
  fs.mkdirSync(path.dirname(chemin), { recursive: true });
  fs.writeFileSync(chemin, JSON.stringify(contenu, null, 2) + "\n");
}

// Avis uniquement : aucune extension de la baseline ni des critères bloquants.
// Ne jamais afficher le texte d'une commande (y compris les hooks en ligne).
function avisLocaux(index, paquets, skills) {
  const avis = [];
  const sources = new Map();
  for (const dossier of new Set(skills.flatMap((v) => v.claude))) {
    const contrat = path.posix.join(dossier, "AGENTS.md");
    const cible = path.posix.join(dossier, ".agents/skills");
    const prioritaire = path.posix.join(dossier, "AGENTS.override.md");
    if (!index.fichiers.has(contrat) && !index.fichiers.has(prioritaire))
      continue;
    // Un alias du dossier entier est déjà vérifié plus bas, une seule fois.
    if (index.fichiers.has(cible)) continue;
    if (!index.dossiers.has(cible)) {
      avis.push({
        controle: "LIEN",
        fichier: index.fichiers.has(prioritaire) ? prioritaire : contrat,
        cible,
        message: "Point de découverte local absent de l’index.",
      });
      continue;
    }
    // Un dossier de liens individuels peut être incomplet ou pointer sur une
    // autre source. Le gel de la visibilité racine ne couvre pas ce cas local.
    for (const { skill, claude, codex } of skills) {
      if (!claude.includes(dossier) || codex.includes(dossier)) continue;
      const nom = path.posix.basename(path.posix.dirname(skill));
      avis.push({
        controle: "LIEN",
        fichier: skill,
        cible: path.posix.join(cible, nom, "SKILL.md"),
        message: "Source locale introuvable à cet emplacement pour Codex.",
      });
    }
  }
  for (const { skill } of skills) {
    // Alias comme keyword-planner → kp. Lire uniquement les noms simples du
    // frontmatter. La validation YAML complète reste au validateur du registre.
    const entete = /^---\r?\n([\s\S]*?)\r?\n---\s*(?:\n|$)/.exec(
      lire(index, skill),
    )?.[1];
    const nom =
      /^name:[ \t]*["']?([\w.-]+)["']?[ \t]*(?:#.*)?$/m.exec(entete)?.[1] ??
      path.basename(path.dirname(skill));
    const source = fs.realpathSync(path.join(index.racine, skill));
    if (!sources.has(nom)) sources.set(nom, new Map());
    sources.get(nom).set(source, skill);
  }
  for (const [nom, fichiers] of sources) {
    if (fichiers.size > 1)
      avis.push({
        controle: "HOMONYME",
        fichier: [...fichiers.values()].join(", "),
        cible: nom,
        message: "Sources distinctes. Vérifier la variante et son périmètre.",
      });
  }
  for (const fichier of index.fichiers) {
    if (
      /^workspaces\/[^/]+\/\.claude\/rules\/[^/]+\.md$/.test(fichier) ||
      /^(workspaces\/[^/]+\/)?AGENTS\.override\.md$/.test(fichier)
    ) {
      controlerFichier(index, paquets, fichier, avis);
    }
    if (/^(workspaces\/[^/]+\/)?\.agents\/skills$/.test(fichier)) {
      const cible = path.posix.join(
        path.posix.dirname(fichier),
        "../.claude/skills",
      );
      try {
        if (
          fs.realpathSync(path.join(index.racine, fichier)) ===
          fs.realpathSync(path.join(index.racine, cible))
        )
          continue;
      } catch {
        // Cible absente ou illisible.
      }
      avis.push({
        controle: "LIEN",
        fichier,
        cible,
        message: "Alias de skills non résolu vers la source locale.",
      });
    }
    if (!/^(workspaces\/[^/]+\/)?\.claude\/settings\.json$/.test(fichier))
      continue;
    // Les réglages des workspaces sont distincts. Comparer par événement et matcher.
    const actions = new Map();
    try {
      const document = lire(index, fichier);
      for (const [event, groupes] of Object.entries(
        JSON.parse(document).hooks ?? {},
      )) {
        for (const groupe of groupes) {
          for (const hook of groupe.hooks) {
            if (hook.type !== "command") continue;
            if (typeof hook.command !== "string" || !hook.command.trim())
              throw new Error("commande absente");
            const script =
              /^(?:(?:bash\s+)?(?:\/opt\/automecanik\/app\/|\.\/)?|r=\/opt\/automecanik\/app; \[ -d "\$r" \] \|\| r="\$\{CLAUDE_PROJECT_DIR:\?\}"(?:\/\.\.\/\.\.)?; bash "\$r"\/)(scripts\/claude-hooks\/[\w.-]+\.sh)$/.exec(
                hook.command,
              )?.[1];
            if (script && !index.fichiers.has(script))
              avis.push({
                controle: "HOOK",
                fichier,
                cible: script,
                message: "Script non suivi dans le checkout.",
              });
            const cle = JSON.stringify([
              event,
              groupe.matcher ?? "",
              groupe.if,
              hook.if,
              hook.command,
            ]);
            if (!actions.has(cle)) actions.set(cle, { event, occurrences: 0 });
            actions.get(cle).occurrences++;
          }
        }
      }
    } catch {
      avis.push({
        controle: "CONFIG",
        fichier,
        cible: "hooks",
        message: "Configuration illisible, vérifier la syntaxe.",
      });
    }
    for (const { event, occurrences } of actions.values()) {
      if (occurrences > 1)
        avis.push({
          controle: "DOUBLON",
          fichier,
          cible: event,
          occurrences,
          message:
            "Improvement Check — vérifier les appels identiques et ne conserver qu'un branchement après validation.",
        });
    }
  }
  return avis;
}

function analyser(racine) {
  const index = lireIndex(racine);
  const consignes = [...index.fichiers]
    .filter((f) => FICHIER_CONSIGNE.some((re) => re.test(f)))
    .sort();
  if (!consignes.length)
    throw new Error("aucun fichier de consigne suivi par git dans " + racine);
  const paquets = lirePaquets(index);
  const ecarts = [];
  for (const f of consignes) {
    controlerFichier(index, paquets, f, ecarts);
    if (path.posix.basename(f) === "AGENTS.md")
      controlerAgents(index, f, ecarts);
  }
  const skills = visibiliteSkills(index);
  controlerSkills(index, skills, ecarts);
  ecarts.sort((a, b) => (cle(a) < cle(b) ? -1 : cle(a) > cle(b) ? 1 : 0));
  return {
    consignes,
    ecarts,
    skills,
    avis: avisLocaux(index, paquets, skills),
    mesures: index.mesures,
    nonMesurables: [...index.nonMesurables].sort(),
    autresDepots: [...index.autresDepots.values()],
  };
}

function options(argv) {
  const o = {
    root: path.resolve(__dirname, "..", ".."),
    baseline: null,
    json: false,
    skills: false,
    ecrire: false,
  };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === "--json") o.json = true;
    else if (a === "--skills") o.skills = true;
    else if (a === "--write-baseline") o.ecrire = true;
    else if ((a === "--root" || a === "--baseline") && argv[i + 1])
      o[a.slice(2)] = path.resolve(argv[++i]);
    else arret("option inconnue ou incomplète : " + a);
  }
  o.baseline = o.baseline || path.join(o.root, BASELINE_DEFAUT);
  return o;
}

function main() {
  const o = options(process.argv.slice(2));
  let r;
  let gelees;
  try {
    r = analyser(o.root);
    gelees = o.ecrire ? [] : lireBaseline(o.baseline);
  } catch (e) {
    arret(e.message);
  }
  if (o.ecrire) {
    ecrireBaseline(o.baseline, r.ecarts);
    console.log(
      "Ligne de base écrite : " +
        r.ecarts.length +
        " écart(s) gelé(s) dans " +
        o.baseline,
    );
    return 0;
  }
  const connues = new Set(gelees.map(cle));
  const presentes = new Set(r.ecarts.map(cle));
  const nouveaux = r.ecarts.filter((e) => !connues.has(cle(e)));
  const anciens = r.ecarts.filter((e) => connues.has(cle(e)));
  const resorbes = gelees.filter((e) => !presentes.has(cle(e)));
  const code = nouveaux.length ? 1 : 0;

  if (o.json) {
    console.log(
      JSON.stringify(
        {
          ok: code === 0,
          consignes: r.consignes,
          nouveaux,
          anciens,
          resorbes,
          avis: r.avis,
          skills: r.skills,
          mesures: r.mesures,
          nonMesurables: r.nonMesurables,
          autresDepots: r.autresDepots,
        },
        null,
        2,
      ),
    );
    return code;
  }
  for (const a of r.avis)
    console.error(
      "[avis " +
        a.controle +
        "] " +
        a.fichier +
        " — " +
        a.cible +
        " : " +
        a.message,
    );
  if (o.skills) {
    for (const v of r.skills)
      console.log(
        v.skill +
          "\n    Claude Code : " +
          decrire(v.claude) +
          " ; Codex : " +
          decrire(v.codex),
      );
    return code;
  }
  const ligne = (e) =>
    "  [" +
    e.controle +
    "] " +
    e.fichier +
    ":" +
    e.ligne +
    " — " +
    e.cible +
    " : " +
    e.message;
  if (anciens.length)
    console.log(
      "Écarts gelés par la ligne de base (" +
        anciens.length +
        ") :\n" +
        anciens.map(ligne).join("\n"),
    );
  if (r.autresDepots.length) {
    console.log("Autre dépôt : non mesuré (" + r.autresDepots.length + ") :");
    for (const a of r.autresDepots)
      console.log(
        "  " +
          a.fichier +
          ":" +
          a.ligne +
          " — " +
          a.cible +
          " : " +
          a.depot +
          ", nommé " +
          a.marque,
      );
  }
  if (resorbes.length) {
    console.log(
      "Entrées de la ligne de base sans écart correspondant, à retirer (" +
        resorbes.length +
        ") :",
    );
    for (const e of resorbes)
      console.log("  [" + e.controle + "] " + e.fichier + " — " + e.cible);
  }
  if (nouveaux.length)
    console.log(
      "ÉCARTS NOUVEAUX (" +
        nouveaux.length +
        ") :\n" +
        nouveaux.map(ligne).join("\n"),
    );
  const m = r.mesures;
  console.log(
    "Mesuré : " +
      m.chemins +
      " chemins, " +
      m.commandes +
      " commandes npm/pnpm, " +
      m.lances +
      " fichiers lancés, " +
      m.workflows +
      " workflows, " +
      m.etapes +
      " étapes ; " +
      r.skills.length +
      " skills ; non mesurables : " +
      r.nonMesurables.length,
  );
  console.log(
    r.consignes.length +
      " consignes lues, " +
      nouveaux.length +
      " écart(s) nouveau(x), " +
      anciens.length +
      " gelé(s), " +
      resorbes.length +
      " à retirer ; autre dépôt, non mesuré : " +
      r.autresDepots.length,
  );
  return code;
}

process.exitCode = main();
