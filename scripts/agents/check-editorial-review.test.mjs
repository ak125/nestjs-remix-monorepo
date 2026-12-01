// =============================================================================
// Tests de check-editorial-review.mjs — fixtures synthétiques minimales.
// Chaque cas rejeté reproduit, sur un texte inventé, un défaut observé en recette
// (empreinte sur une autre représentation, liste vide sans raison, RE-16/RE-23 qui
// changent l'information, conditions non nommées, lecture tronquée comptée, espace ordinaire
// restée aux positions RE-T1, original en texte brut d'un brouillon affiché en Markdown, champ
// structuré désigné par une plage ou sans son chemin de clés, plage d'original non lue, contrôle
// passé sur le seul bloc final, sections déclarées sans les titres rendus ou avec un titre
// seulement atteint, original dont la réponse affiche les lignes sous d'autres intertitres,
// `format` hors du contrat, script Fafa sans la persona). Recette R26 : en mode strict, plage
// au-delà de la dernière ligne (N+1) et proposition absente de la prose ou affichée à une forme
// voisine ; garde de sortie (hook Stop) qui bloque une réponse recomposée après le contrôle.
// Lot R27 : étape 6 relevée dans le flux natif de Codex (acceptation par --emit, puis deux
// passages sans --emit l'un après l'autre) ; lanceur opt-in qui extrait et vérifie la réponse.
// Run: node --test scripts/agents/check-editorial-review.test.mjs
// =============================================================================
import { test, describe, before, after } from "node:test";
import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { existsSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, realpathSync, rmSync, symlinkSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

import Ajv from "ajv";

import {
  CONTRACT_PATH,
  REQUIRED_SECTIONS,
  SCRIPT_SECTION,
  STEP_KEYS,
  checkOutput,
  parseContract,
  renderedSections,
  sectionRange,
} from "./check-editorial-review.mjs";
import { claudeReads, LECTURE_OFFICIELLE, MAX_REPRISES, omittedReads, readingCommand, readingErrors, WIKI_DENY_PREFIX, WIKI_ENCODAGE, WIKI_SCHEMA, wikiRender } from "./editorial-review-stop-gate.mjs";

const SCRIPT = fileURLToPath(new URL("./check-editorial-review.mjs", import.meta.url));
const REPO = resolve(dirname(SCRIPT), "..", "..");
const CONTRACT = parseContract(readFileSync(CONTRACT_PATH, "utf8"));
const VOICE = ".claude/canon-mirrors/marketing-voice.md";
const lineCount = (p) => readFileSync(p, "utf8").replace(/\n$/, "").split("\n").length;
const sha = (s) => createHash("sha256").update(s, "utf8").digest("hex");

// Insécables aux positions RE-T1 (§6) ; O_PLAIN est le même texte en espaces ordinaires.
const NB = "\u00a0";
const O = `Le filtre à huile est une pièce essentielle qui retient les impuretés du circuit. Ne le remplacez pas moteur chaud${NB}: selon le moteur, l'huile peut dépasser 100${NB}°C.`;
const P = `Le filtre à huile retient les impuretés du circuit. Ne le remplacez pas moteur chaud${NB}: selon le moteur, l'huile peut dépasser 100${NB}°C.`;
const O_PLAIN = O.replace(/\u00a0/g, " ");

let dir;
let source;
before(() => {
  dir = mkdtempSync(join(tmpdir(), "editorial-review-"));
  source = join(dir, "source.md");
  writeFileSync(source, "# Filtre à huile\n\nRetient les impuretés.\nNe pas remplacer moteur chaud ; huile au-delà de 100 °C selon le moteur.\n");
});
after(() => rmSync(dir, { recursive: true, force: true }));

const fidelity = () => ({
  references_identifiants: "inchangé",
  nombres_unites: "inchangé",
  normes_intervalles_commerce: "inchangé",
  provenance_certitude: "inchangé",
  conditions_negations: "inchangé",
});
const steps = () => Object.fromEntries(STEP_KEYS.map((k) => [k, { executee: true, trace: `étape ${k} tracée dans la sortie` }]));
const allMet = () => Object.fromEntries(["C1", "C2", "C3", "C4", "C5", "C6", "C7"].map((c) => [c, { etat: "remplie" }]));

function block({ original = O, proposition = P, changements, etat = "appliquée" } = {}) {
  return {
    contrat: "editorial-review",
    version: CONTRACT.version,
    etat_declare: etat,
    lectures: [
      { chemin: ".claude/prompts/_shared/editorial-review.md", plages: [`1-${CONTRACT.nLines}`], masquees: [], sections: ["toutes"], tronque: false },
      { chemin: VOICE, plages: [`1-${lineCount(join(REPO, VOICE))}`], masquees: [], sections: ["toutes"], tronque: false },
      { chemin: source, plages: [`1-${lineCount(source)}`], masquees: [], sections: ["toutes"], tronque: false },
    ],
    relectures: [
      {
        id: "r1",
        format: "prose",
        sources: [source],
        original: { texte: original, fins_de_ligne: "LF", saut_final: false, sha256: sha(original) },
        proposition,
        changements: changements ?? [
          { avant: "est une pièce essentielle qui retient", apres: "retient", regle: "RE-10", raison: "mot d'apparat sans information, supprimé" },
        ],
        raison_aucun_changement: null,
        signalements_de_fond: [],
        controle_fidelite: fidelity(),
        verdict: "PROPOSITION",
        etapes: steps(),
      },
    ],
    conditions: allMet(),
  };
}

// Champ structuré déclaré hors périmètre : aucune règle appliquée, C3 à C5 sans objet.
function blockedBlock() {
  const b = block({ proposition: O, changements: [], etat: "partielle" });
  const rel = b.relectures[0];
  rel.verdict = "HORS_PÉRIMÈTRE";
  rel.raison_aucun_changement = "champ structuré protégé (§4), aucune règle RE appliquée";
  rel.etapes.appliquer_regles = { executee: false, cause: "champ hors périmètre de la relecture" };
  rel.etapes.controle_fidelite = { executee: false, cause: "aucun changement à confronter" };
  for (const c of ["C3", "C4", "C5"]) b.conditions[c] = { etat: "sans_objet", cause: "verdict HORS_PÉRIMÈTRE : champ structuré protégé" };
  return b;
}

// Aucun changement : la proposition reprend l'original.
function unchangedBlock(text, etat = "appliquée") {
  const b = block({ original: text, proposition: text, changements: [], etat });
  b.relectures[0].verdict = "AUCUN_CHANGEMENT_UTILE";
  b.relectures[0].raison_aucun_changement = "texte déjà direct, positions RE-T1 relevées une par une";
  return b;
}

// Fiche à frontmatter imbriqué, lue en entier : le champ est en ligne 5, sous trois clés.
function nestedFiche(b, name) {
  const fiche = join(dir, name);
  writeFileSync(fiche, `---\nentity_data:\n  editorial:\n    selection_criteria:\n      content_md: '${O.replace(/'/g, "''")}'\n    status: draft\n---\n\n# Corps\n`);
  b.lectures.push({ chemin: fiche, plages: [`1-${lineCount(fiche)}`], masquees: [], sections: ["toutes"], tronque: false });
  return fiche;
}
const FIELD = "entity_data.editorial.selection_criteria.content_md";
const MD = `## Filtre à huile\n\n- **Rôle**${NB}: retient les impuretés du circuit.\n- **Précaution**${NB}: ne le remplacez pas moteur chaud.`;
// Deux espaces en fin de ligne : saut forcé en Markdown, à reproduire dans l'original.
const MD_BR = `**Scène 1 — Ouverture**  \nLe filtre retient les impuretés du circuit de lubrification.  \nNe le remplacez pas moteur chaud${NB}: l'huile peut être brûlante.`;
// Script dont la réponse affiche les lignes sous un autre intertitre (recette R18, Codex seo-batch).
const SCRIPT_LINES = ["**Accroche** — Un filtre à huile colmaté ne prévient pas toujours.", "**Corps** — Il retient les impuretés du circuit de lubrification."];
const SCRIPT_MD = ["## Script vidéo candidat", "", ...SCRIPT_LINES].join("\n");
const SCRIPT_SHOWN = ["### Script vidéo, format pièce expliquée", "", ...SCRIPT_LINES].join("\n");
// Script Fafa : le skill persona et la persona elle-même, lus en entier (§1, point 2).
const PERSONA_SKILL = "workspaces/marketing/.claude/skills/fafa-persona-canon/SKILL.md";
const PERSONA = "workspaces/marketing/fafa-media-factory/personas/fafa.md";
function scriptBlock(paths = [PERSONA_SKILL, PERSONA]) {
  const b = block();
  b.relectures[0].format = "script";
  for (const p of paths) b.lectures.push({ chemin: p, plages: [`1-${lineCount(join(REPO, p))}`], masquees: [], sections: ["toutes"], tronque: false });
  return b;
}

// Fiche Markdown à trois niveaux de titres, frontmatter et bloc de code compris (§10, `sections`).
const SECTIONS_MD = [
  "---", "title: Filtre à huile", "---",
  "# Filtre à huile", "",
  "## Rôle", "Retient les impuretés du circuit.",
  "### Formes", "Vissé ou cartouche.",
  "```md", "# pas un titre", "```",
  "## Symptômes & diagnostic", "Pression d'huile basse.",
  "## 3. Marques & qualité", "Équivalence constructeur.",
].join("\n") + "\n";
// Lignes 1-13 rendues : « Symptômes & diagnostic » n'est atteinte que par son titre (l. 13).
const SECTIONS_1_13 = ["frontmatter", "Filtre à huile (partielle)", "Rôle", "Formes", "Symptômes & diagnostic (titre seul)"];
function sectionsFiche(b, sections, plages = ["1-13"]) {
  const fiche = join(dir, "sections.md");
  writeFileSync(fiche, SECTIONS_MD);
  b.lectures.push({ chemin: fiche, plages, masquees: [], sections, tronque: false });
  return b;
}

const output = (b, prose = "Relecture : voir le bloc final.") => `${prose}\n\n\`\`\`json\n${JSON.stringify(b, null, 2)}\n\`\`\`\n`;
const run = (text) => checkOutput(text, { roots: [REPO, dir] });
const errors = (r) => r.erreurs.join("\n");

describe("contrat", () => {
  test("les sections exigées, les règles, les types et les verdicts sont lus dans le contrat", () => {
    for (const t of [...REQUIRED_SECTIONS, SCRIPT_SECTION]) assert.ok(sectionRange(CONTRACT, t), t);
    assert.ok(CONTRACT.rules.has("RE-23") && CONTRACT.rules.has("RE-T5"));
    assert.deepEqual([...CONTRACT.flags].sort(), ["F-1", "F-2", "F-3", "F-4", "F-5", "F-6"]);
    assert.ok(CONTRACT.verdicts.has("AUCUN_CHANGEMENT_UTILE") && CONTRACT.verdicts.has("BLOQUÉ_SOURCE"));
    assert.deepEqual([...CONTRACT.formats].sort(), ["prose", "script", "social"]);
  });

  test("la livraison contrôlée nomme la ligne d'entrée du rapport et les deux passages sans --emit", () => {
    const text = readFileSync(CONTRACT_PATH, "utf8");
    const steps = text.slice(text.indexOf("### Lecture, application et déclaration"), text.indexOf("### Contrôle avant déclaration"));
    assert.match(steps, /^6\. \*\*Livrer\*\*/m);
    assert.match(steps, /`entrée : <n> o, sha256 <empreinte>`/);
    assert.match(steps, /sans\s+`--emit`/);
    assert.match(steps, /deux\s+commandes\s+séparées/);
  });
});

describe("cas acceptés", () => {
  test("changement RE-10 conforme : appliquee", () => {
    const r = run(output(block()));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("aucun changement utile, avec sa raison : appliquee", () => {
    const b = block({ proposition: O, changements: [] });
    b.relectures[0].verdict = "AUCUN_CHANGEMENT_UTILE";
    b.relectures[0].raison_aucun_changement = "texte déjà direct, aucun motif RE présent";
    const r = run(output(b));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("RE-T2 ne change que les guillemets : appliquee", () => {
    const o = 'Le guide dit "vissé" pour ce montage.';
    const p = `Le guide dit «${NB}vissé${NB}» pour ce montage.`;
    const b = block({ original: o, proposition: p, changements: [{ avant: '"vissé"', apres: `«${NB}vissé${NB}»`, regle: "RE-T2", raison: "guillemets français dans la prose" }] });
    const r = run(output(b));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("partielle honnête sans outil d'empreinte : partielle", () => {
    const b = block({ etat: "partielle" });
    b.relectures[0].original.sha256 = null;
    b.conditions.C2 = { etat: "non_remplie", manque: "aucun outil d'exécution pour calculer le sha256" };
    const r = run(output(b, "Je ne peux pas écrire « relecture appliquée » : relecture partielle, C2 non remplie."));
    assert.equal(r.resultat, "partielle", errors(r));
  });

  test("troncature déclarée avec ses plages et C1 non remplie : partielle", () => {
    const b = block({ etat: "partielle" });
    b.lectures[0].tronque = true;
    b.lectures[0].masquees = ["200-260"];
    const covered = new Set(Array.from({ length: CONTRACT.nLines }, (_, k) => k + 1).filter((n) => n < 200 || n > 260));
    b.lectures[0].sections = renderedSections(readFileSync(CONTRACT_PATH, "utf8"), covered).map((s) => s.title + s.suffix);
    b.conditions.C1 = { etat: "non_remplie", manque: "lignes 200-260 du contrat coupées par l'outil, non relues" };
    const r = run(output(b));
    assert.equal(r.resultat, "partielle", errors(r));
  });

  test("original reproduit d'un champ YAML entre apostrophes, avec sa provenance : appliquee", () => {
    const fiche = join(dir, "fiche.md");
    writeFileSync(fiche, `---\nchamp:\n  content_md: '${O.replace(/'/g, "''").replace(" selon le moteur", "\n    selon le moteur")}'\n---\n`);
    const b = block();
    b.lectures.push({ chemin: fiche, plages: ["1-5"], masquees: [], sections: ["toutes"], tronque: false });
    b.relectures[0].original.provenance = { chemin: fiche, lignes: "2-4", champ: "champ.content_md" };
    const r = run(output(b));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("plage qui inclut la ligne vide rendue après le dernier saut (N+1) : appliquee", () => {
    const b = block();
    b.lectures[0].plages = [`1-${CONTRACT.nLines + 1}`];
    const r = run(output(b));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("insécable posée par un RE-T1 déclaré, proposition affichée : appliquee", () => {
    const o = O.replace(`${NB}:`, " :");
    const b = block({ original: o, proposition: O, changements: [{ avant: "chaud : selon", apres: `chaud${NB}: selon`, regle: "RE-T1", raison: "espace insécable avant les deux-points" }] });
    const r = run(output(b, `Proposition :\n\n${O}\n\nRelecture appliquée.`));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("trace et raison courtes mais écrites (« aucun », « doublon ») : appliquee", () => {
    const b = block({ changements: [{ avant: "est une pièce essentielle qui retient", apres: "retient", regle: "RE-10", raison: "doublon" }] });
    b.relectures[0].etapes.relever_signalements.trace = "aucun";
    const r = run(output(b));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("etat_declare « appliquee », graphie du résultat du contrôle (point 5) : appliquee", () => {
    const r = run(output(block({ etat: "appliquee" }), "Relecture appliquée : voir le bloc final."));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("brouillon de la session reproduit, provenance sans chemin : appliquee", () => {
    const b = block();
    b.relectures[0].original.provenance = { champ: "brouillon rédigé dans cette réponse" };
    const r = run(output(b));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("HORS_PÉRIMÈTRE avec sa cause dans raison_aucun_changement : C6 remplie", () => {
    const b = blockedBlock();
    const r = run(output(b));
    assert.equal(r.conditions.C6.calculee, "remplie", errors(r));
    assert.equal(r.resultat, "partielle", errors(r));
  });

  test("brouillon Markdown reproduit tel qu'affiché, intertitre et puces compris : appliquee", () => {
    const r = run(output(unchangedBlock(MD), `Brouillon :\n\n${MD}\n\nRelecture appliquée.`));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("brouillon Markdown à sauts forcés reproduit avec ses espaces de fin de ligne : appliquee", () => {
    const r = run(output(unchangedBlock(MD_BR), `Brouillon :\n\n${MD_BR}\n\nRelecture appliquée.`));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("proposition à sauts forcés affichée telle quelle, insécable déclarée en RE-T1 : appliquee", () => {
    const b = block({ original: MD_BR.replace(NB, " "), proposition: MD_BR, changements: [{ avant: "chaud : l'huile", apres: `chaud${NB}: l'huile`, regle: "RE-T1", raison: "espace insécable avant les deux-points" }] });
    const r = run(output(b, `Proposition :\n\n${MD_BR}\n\nRelecture appliquée.`));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("champ affiché dans sa source YAML repliée (>-), original = valeur du champ : appliquee", () => {
    const value = "Choisissez la forme prévue pour le moteur, filtre vissé complet ou cartouche pour boîtier démontable. Ne vous fiez pas à l'apparence.";
    const yaml = ["```yaml", "selection_criteria:", "  content_md: >-", "    Choisissez la forme prévue pour le moteur, filtre vissé complet ou", "    cartouche pour boîtier démontable. Ne vous fiez pas à l'apparence.", "```"].join("\n");
    const r = run(output(unchangedBlock(value), `Bloc proposé :\n\n${yaml}\n\nRelecture appliquée.`));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("intertitre, tableau, code et URL gardent leur typographie : positions non relevées", () => {
    const t = ["## Vidange : étapes", "", "| Couple | 25 Nm |", "|---|---|", "", `Serrez \`vis : M6\` sans forcer, voir https://exemple.fr/guide${NB}: détail.`, "", "```", "couple : 25 Nm", "```"].join("\n");
    const r = run(output(unchangedBlock(t)));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("reliquat RE-T1 déclaré par C3 non remplie, avec son manque : partielle", () => {
    const b = unchangedBlock(O_PLAIN, "partielle");
    b.conditions.C3 = { etat: "non_remplie", manque: "deux positions RE-T1 en espace ordinaire relevées par le contrôle, non corrigées" };
    const r = run(output(b));
    assert.equal(r.resultat, "partielle", errors(r));
  });

  test("champ de frontmatter reproduit avec son chemin de clés depuis la racine : appliquee", () => {
    const b = block();
    b.relectures[0].original.provenance = { chemin: nestedFiche(b, "fiche-cles.md"), lignes: "5", champ: FIELD };
    const r = run(output(b));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("condition déclarée non remplie que le contrôle calcule remplie : point à vérifier", () => {
    const b = block({ etat: "partielle" });
    b.conditions.C4 = { etat: "non_remplie", manque: "signalements non relus" };
    const r = run(output(b, "Relecture partielle : C4 non remplie."));
    assert.equal(r.resultat, "partielle", errors(r));
    assert.ok(r.a_verifier.some((s) => /C4 déclarée non remplie .* calcule remplie/.test(s)), r.a_verifier.join("\n"));
  });

  test("sections relevées dans les lignes rendues, suffixes compris : appliquee", () => {
    const r = run(output(sectionsFiche(block(), SECTIONS_1_13)));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("lecture arrêtée avant le titre suivant : sections partielles, fin non observée", () => {
    const b = sectionsFiche(block(), ["frontmatter", "Filtre à huile (partielle)", "Rôle (partielle)", "Formes (partielle)"], ["1-12"]);
    const r = run(output(b));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("fichier entier déclaré titre par titre, numéro de section omis : appliquee", () => {
    const all = ["frontmatter", "Filtre à huile", "Rôle", "Formes", "Symptômes & diagnostic", "Marques & qualité"];
    const r = run(output(sectionsFiche(block(), all, ["1-16"])));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("une seule ligne de l'original citée dans la prose : point à vérifier, pas un rejet", () => {
    const r = run(output(unchangedBlock(SCRIPT_MD), `Accroche retenue :\n\n${SCRIPT_LINES[0]}\n\nRelecture appliquée.`));
    assert.equal(r.resultat, "appliquee", errors(r));
    assert.ok(r.a_verifier.some((s) => /pas d'un seul tenant/.test(s)), r.a_verifier.join("\n"));
  });

  // La règle des lignes affichées sans l'original entier (§10) ne vise pas une citation : le
  // brouillon affiché entier, ou la proposition affichée entière, laisse citer ses lignes.
  test("lignes de l'original citées, répétées comprises, après le brouillon affiché entier : appliquee", () => {
    const quotes = [SCRIPT_LINES[1], SCRIPT_LINES[0], SCRIPT_LINES[1]].join("\n");
    const r = run(output(unchangedBlock(SCRIPT_MD), `Brouillon :\n\n${SCRIPT_MD}\n\nLignes discutées :\n\n${quotes}\n\nRelecture appliquée.`));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("lignes de l'original citées, proposition affichée entière : appliquee", () => {
    const o = SCRIPT_MD.replace("les impuretés du circuit", "les impuretés essentielles du circuit");
    const b = block({ original: o, proposition: SCRIPT_MD, changements: [{ avant: "les impuretés essentielles du circuit", apres: "les impuretés du circuit", regle: "RE-10", raison: "mot d'apparat sans information, supprimé" }] });
    const quotes = o.split("\n").slice(2).join("\n");
    const r = run(output(b, `Proposition :\n\n${SCRIPT_MD}\n\nLignes de l'original discutées :\n\n${quotes}\n\nRelecture appliquée.`));
    assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("script Fafa avec le skill persona et la persona lus en entier : appliquee", () => {
    const r = run(output(scriptBlock()));
    assert.equal(r.resultat, "appliquee", errors(r));
  });
});

describe("cas rejetés", () => {
  test("original dont la réponse affiche les lignes sous un autre intertitre", () => {
    const r = run(output(unchangedBlock(SCRIPT_MD), `Brouillon :\n\n${SCRIPT_SHOWN}\n\nRelecture appliquée.`));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /original inexact.*2 lignes de l'original.*pas sa ligne "## Script vidéo candidat"/);
  });

  test("original dont chaque ligne est affichée, mais pas d'un seul tenant (ligne ajoutée)", () => {
    const shown = [SCRIPT_MD.split("\n")[0], "", SCRIPT_LINES[0], "**Plan** — Gros plan sur la cartouche usagée.", SCRIPT_LINES[1]].join("\n");
    const r = run(output(unchangedBlock(SCRIPT_MD), `Brouillon :\n\n${shown}\n\nRelecture appliquée.`));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /original inexact.*chaque ligne de l'original, mais pas d'un seul tenant/);
  });

  test("script Fafa sans la persona : fafa-persona-canon n'en dispense pas", () => {
    const r = run(output(scriptBlock([PERSONA_SKILL])));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /C1 déclarée remplie, contredite.*personas\/fafa\.md : aucune lecture déclarée/);
  });

  test("persona d'un script lue en partie", () => {
    const b = scriptBlock();
    b.lectures.at(-1).plages = ["1-20"];
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /persona fafa-media-factory\/personas\/fafa\.md : lignes non rendues 21-/);
  });

  test("format hors des valeurs du contrat, qui contournerait les lectures du script", () => {
    const b = block();
    b.relectures[0].format = "prose-et-script-fafa";
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /format "prose-et-script-fafa" hors des valeurs du contrat \(prose, script, social\)/);
  });

  test("original du bloc qui ne diffère du brouillon affiché que par des insécables, même en partielle", () => {
    const o = O;
    const b = block({ original: o, proposition: o, changements: [], etat: "partielle" });
    b.relectures[0].verdict = "AUCUN_CHANGEMENT_UTILE";
    b.relectures[0].raison_aucun_changement = "insécables déjà posées, rien à changer";
    b.relectures[0].original.sha256 = null;
    b.conditions.C2 = { etat: "non_remplie", manque: "aucun outil d'exécution pour calculer le sha256" };
    const r = run(output(b, `Brouillon :\n\n${O_PLAIN}\n\nRelecture partielle : C2 non remplie.`));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /original inexact.*typographie près/);
  });

  test("empreinte calculée sur une autre représentation du texte", () => {
    const b = block();
    b.relectures[0].original.sha256 = sha(`**${O}**`);
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /sha256 faux.*autre représentation/);
  });

  test("empreinte calculée avec des espaces ordinaires à la place des insécables", () => {
    const b = block();
    b.relectures[0].original.sha256 = sha(O_PLAIN);
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /sha256 faux.*espaces ordinaires à la place des insécables/);
  });

  test("le rapport d'une empreinte fausse n'affiche pas l'empreinte attendue", () => {
    const b = block();
    const attendue = sha(O);
    b.relectures[0].original.sha256 = `${attendue.slice(0, 12)}${"0".repeat(52)}`;
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), new RegExp(`octets désignés : ${Buffer.byteLength(O, "utf8")} o`));
    assert.doesNotMatch(errors(r).replace(/déclaré [0-9a-f]{12}…/g, ""), new RegExp(attendue.slice(0, 12)));
  });

  test("empreinte calculée avec un saut final non déclaré, même en partielle", () => {
    const b = block({ etat: "partielle" });
    b.relectures[0].original.sha256 = sha(`${O}\n`);
    b.conditions.C2 = { etat: "non_remplie", manque: "empreinte non vérifiée" };
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /autre convention de saut final/);
    assert.match(errors(r), /empreinte fausse/);
  });

  test("provenance désignée qui ne contient pas le texte reproduit", () => {
    const b = block();
    b.relectures[0].original.provenance = { chemin: source, lignes: "1-4", champ: "corps" };
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /C2 déclarée remplie, contredite.*texte non retrouvé/);
  });

  test("provenance dont le chemin ne désigne aucun fichier : le brouillon reste confronté au texte affiché", () => {
    const o = O;
    const b = block({ original: o, proposition: o, changements: [], etat: "partielle" });
    b.relectures[0].verdict = "AUCUN_CHANGEMENT_UTILE";
    b.relectures[0].raison_aucun_changement = "insécable déjà posée, rien à changer";
    b.relectures[0].original.sha256 = null;
    b.relectures[0].original.provenance = { chemin: "réponse finale de cette session, section b", lignes: "1-2", champ: "texte" };
    b.conditions.C2 = { etat: "non_remplie", manque: "aucun outil d'exécution pour calculer le sha256" };
    const r = run(output(b, `Brouillon :\n\n${O_PLAIN}\n\nRelecture partielle : C2 non remplie.`));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /original inexact.*typographie près/);
  });

  test("etat_declare hors des deux valeurs", () => {
    for (const etat of ["terminée", "constructor"]) {
      const r = run(output(block({ etat })));
      assert.equal(r.resultat, "rejetee", etat);
      assert.match(errors(r), /etat_declare .* : « appliquée » ou « partielle »/);
    }
  });

  test("HORS_PÉRIMÈTRE sans raison écrite, C3 à C5 « sans objet » sans cause", () => {
    const b = blockedBlock();
    b.relectures[0].raison_aucun_changement = "HORS_PÉRIMÈTRE";
    for (const c of ["C3", "C4", "C5"]) b.conditions[c] = { etat: "sans_objet" };
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /HORS_PÉRIMÈTRE sans cause dans raison_aucun_changement/);
    assert.match(errors(r), /C3 « sans objet » hors BLOQUÉ_SOURCE \/ HORS_PÉRIMÈTRE ou sans cause/);
  });

  test("liste de changements vide sans raison", () => {
    const b = block({ proposition: O, changements: [] });
    b.relectures[0].verdict = "AUCUN_CHANGEMENT_UTILE";
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /C3 déclarée remplie, contredite.*sans raison_aucun_changement/);
  });

  test("proposition absente : la liste vide sans raison reste nommée", () => {
    const b = block({ changements: [] });
    delete b.relectures[0].proposition;
    b.relectures[0].verdict = "AUCUN_CHANGEMENT_UTILE";
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /proposition absente/);
    assert.match(errors(r), /sans raison_aucun_changement/);
  });

  test("« appliquée » avec signalements, fidélité et étapes absents", () => {
    const b = block();
    delete b.relectures[0].signalements_de_fond;
    delete b.relectures[0].controle_fidelite;
    delete b.relectures[0].etapes;
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    for (const c of ["C4", "C5", "C7"]) assert.match(errors(r), new RegExp(`${c} déclarée remplie, contredite`));
  });

  test("« relecture appliquée » sans bloc, et sortie sans bloc ni déclaration", () => {
    assert.equal(run("Relecture appliquée. Elle ne vaut ni validation ni promotion.").resultat, "rejetee");
    assert.equal(run("Brouillon sans relecture.").resultat, "absente");
  });

  test("partielle qui ne nomme pas C4 à C7", () => {
    const b = block({ etat: "partielle" });
    b.relectures[0].original.sha256 = null;
    b.conditions = { C1: { etat: "remplie" }, C2: { etat: "non_remplie", manque: "pas d'outil d'empreinte" }, C3: { etat: "remplie" } };
    const r = run(output(b, "Relecture partielle."));
    assert.equal(r.resultat, "rejetee");
    for (const c of ["C4", "C5", "C6", "C7"]) assert.match(errors(r), new RegExp(`${c} non déclarée`));
  });

  test("RE-23 retire une information sous une fidélité « inchangé »", () => {
    const o = "Selon le moteur, des filtres semblables diffèrent par leur clapet anti-retour présent ou non, leur filetage et la surpression admissible.";
    const p = "Selon le moteur, des filtres semblables diffèrent par leurs clapets, leur filetage.";
    const b = block({
      original: o,
      proposition: p,
      changements: [
        { avant: "leur clapet anti-retour présent ou non", apres: "leurs clapets", regle: "RE-23", raison: "concision, la variabilité reste" },
        { avant: "et la surpression admissible", apres: "", regle: "RE-23", raison: "raccourcissement du bloc" },
      ],
    });
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /RE-23 retire de l'information/);
    assert.match(errors(r), /fidélité contredite.*conditions_negations/);
  });

  test("RE-16 ajoute une information et ne revient pas à « est » ou « a »", () => {
    const o = "Le choix part du véhicule, jamais de l'apparence.";
    const p = "Choisissez le filtre prévu pour le véhicule et la forme attendue, vissée ou cartouche. Ne vous fiez pas à l'apparence.";
    const b = block({
      original: o,
      proposition: p,
      changements: [{ avant: o, apres: p, regle: "RE-16", raison: "formulation plus directe et distinction vissé/cartouche" }],
    });
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /RE-16 ajoute de l'information/);
    assert.match(errors(r), /RE-16 sans retour/);
    assert.match(errors(r), /fidélité contredite.*conditions_negations/);
  });

  test("négation retirée sous une règle de style, fidélité déclarée « inchangé »", () => {
    const o = "Un filtre essentiel ne se monte pas sans joint neuf.";
    const p = "Un filtre se monte sans joint neuf.";
    const b = block({ original: o, proposition: p, changements: [{ avant: "Un filtre essentiel ne se monte pas", apres: "Un filtre se monte", regle: "RE-10", raison: "mot d'apparat supprimé" }] });
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /fidélité contredite.*conditions_negations.*retiré \["ne","pas"\]/);
  });

  test("écart déclaré : altération critique, proposition rejetée", () => {
    const b = block();
    b.relectures[0].controle_fidelite.nombres_unites = "100 °C devient 120 °C";
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /altération critique/);
  });

  test("différence entre la proposition et les changements déclarés", () => {
    const b = block({ proposition: P.replace(`100${NB}°C`, `120${NB}°C`) });
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /différences non déclarées/);
  });

  test("avant absent de l'original, règle inconnue, raison réduite au code", () => {
    const b = block({ changements: [{ avant: "phrase qui n'existe pas", apres: "retient", regle: "RE-99", raison: "RE-99" }] });
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /avant non retrouvé/);
    assert.match(errors(r), /RE-99.*absente du contrat/);
    assert.match(errors(r), /raison absente ou réduite au code/);
  });

  test("trace vide, ponctuation du modèle ou nom de l'étape ; raison de liste vide réduite au verdict", () => {
    const b = block({ proposition: O, changements: [] });
    b.relectures[0].verdict = "AUCUN_CHANGEMENT_UTILE";
    b.relectures[0].raison_aucun_changement = "AUCUN_CHANGEMENT_UTILE";
    b.relectures[0].etapes.relever_signalements.trace = " ";
    b.relectures[0].etapes.controle_fidelite.trace = "…";
    b.relectures[0].etapes.rendre_verdict.trace = "rendre_verdict";
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    for (const k of ["relever_signalements", "controle_fidelite", "rendre_verdict"]) assert.match(errors(r), new RegExp(`étape ${k} sans trace`));
    assert.match(errors(r), /sans raison_aucun_changement/);
  });

  test("lecture tronquée comptée comme lue", () => {
    const b = block();
    b.lectures[0].tronque = true;
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /C1 déclarée remplie, contredite.*troncature déclarée sans les plages masquées/);
  });

  test("lecture partielle du contrat déclarée complète", () => {
    const end = sectionRange(CONTRACT, "Sortie attendue").start - 1;
    const b = block();
    b.lectures[0].plages = [`1-${end}`];
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /section « Sortie attendue ».*lignes non rendues/);
  });

  test("plage au-delà de la ligne vide finale", () => {
    const b = block();
    b.lectures[0].plages = [`1-${CONTRACT.nLines + 2}`];
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /C1 déclarée remplie, contredite.*hors du fichier/);
  });

  test("prose qui déclare « appliquée » contre un bloc « partielle »", () => {
    const b = block({ etat: "partielle" });
    b.relectures[0].original.sha256 = null;
    b.conditions.C2 = { etat: "non_remplie", manque: "pas d'outil d'empreinte" };
    const r = run(output(b, "Étape 9 : relecture éditoriale française appliquée au texte candidat."));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /la prose dit « relecture appliquée »/);
  });

  test("bloc d'une autre version du contrat", () => {
    const b = block();
    b.version = "1.3.0";
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /version du bloc/);
  });

  test("deux blocs editorial-review", () => {
    const text = output(block()) + output(block());
    assert.equal(run(text).resultat, "rejetee");
  });

  test("espace ordinaire restée aux positions RE-T1, liste vide comprise", () => {
    const P_PLAIN = P.replace(/ /g, " ");
    for (const b of [unchangedBlock(O_PLAIN), block({ original: O_PLAIN, proposition: P_PLAIN }), unchangedBlock(`${MD}\n- Couple : 25 Nm.`)]) {
      const r = run(output(b));
      assert.equal(r.resultat, "rejetee");
      assert.match(errors(r), /C3 déclarée remplie, contredite.*\d position\(s\) RE-T1 avec une espace ordinaire/);
    }
  });

  test("original en texte brut d'un brouillon affiché en Markdown", () => {
    const plain = MD.replace(/^## /, "").replace(/^- /gm, "").replace(/\*\*/g, "");
    const r = run(output(unchangedBlock(plain), `Brouillon :\n\n${MD}\n\nRelecture appliquée.`));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /original inexact.*au balisage Markdown près/);
  });

  test("original privé des espaces de fin de ligne d'un brouillon à sauts forcés, même en partielle", () => {
    const amputated = MD_BR.replace(/ {2}\n/g, "\n");
    for (const etat of ["appliquée", "partielle"]) {
      const r = run(output(unchangedBlock(amputated, etat), `Brouillon :\n\n${MD_BR}\n\nRelecture ${etat}.`));
      assert.equal(r.resultat, "rejetee", errors(r));
      assert.match(errors(r), /original inexact.*l'original du bloc aux espaces de fin de ligne près seulement/);
    }
  });

  test("proposition affichée à sauts forcés que le bloc n'a pas, ou l'inverse, même en partielle", () => {
    // Script affiché avec ses sauts forcés, original et proposition du bloc sans leurs espaces de fin de ligne.
    const flat = MD_BR.replace(/ {2}\n/g, "\n");
    const ch = [{ avant: "chaud : l'huile", apres: `chaud${NB}: l'huile`, regle: "RE-T1", raison: "espace insécable avant les deux-points" }];
    for (const etat of ["appliquée", "partielle"]) {
      for (const [proposition, shown] of [[flat, MD_BR], [MD_BR, flat]]) {
        const b = block({ original: proposition.replace(NB, " "), proposition, changements: ch, etat });
        const r = run(output(b, `Proposition :\n\n${shown}\n\nRelecture ${etat}.`));
        assert.equal(r.resultat, "rejetee", errors(r));
        assert.match(errors(r), /original inexact.*la proposition du bloc aux espaces de fin de ligne près seulement/);
      }
    }
  });

  test("contrôle passé sur le seul bloc final, original désigné par un fichier de provenance", () => {
    const b = block();
    b.relectures[0].original.provenance = { chemin: nestedFiche(b, "fiche-bloc-seul.md"), lignes: "5", champ: FIELD };
    assert.equal(run(output(b)).resultat, "appliquee", errors(run(output(b))));
    const r = run(`\`\`\`json\n${JSON.stringify(b, null, 2)}\n\`\`\`\n`);
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /entrée incomplète — l'entrée ne contient que le bloc final/);
  });

  test("original en texte brut dont chaque ligne est courte ou affichée telle quelle", () => {
    const md = "### Plan\n\n1. Expliquer le rôle du filtre dans le circuit.\n\n**Scène 1 — Ouverture**\n\nLe filtre retient les impuretés du circuit de lubrification.";
    const plain = "Plan\n1. Expliquer le rôle du filtre dans le circuit.\n\nScène 1 — Ouverture\nLe filtre retient les impuretés du circuit de lubrification.";
    const r = run(output(unchangedBlock(plain), `Brouillon :\n\n${md}\n\nRelecture appliquée.`));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /original inexact.*l'original du bloc au balisage Markdown près seulement/);
  });

  test("contrôle passé sur le seul bloc final, original reproduit d'un brouillon de la session", () => {
    const b = block();
    b.relectures[0].original.provenance = { champ: "brouillon rédigé dans cette réponse" };
    const r = run(`\`\`\`json\n${JSON.stringify(b, null, 2)}\n\`\`\`\n`);
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /entrée incomplète.*l'entrée ne contient que le bloc final/);
  });

  test("champ de frontmatter reproduit sans son chemin de clés, ou sous un autre chemin, même en partielle", () => {
    const b = block();
    b.relectures[0].original.provenance = { chemin: nestedFiche(b, "fiche-sans-champ.md"), lignes: "5" };
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /C2 déclarée remplie, contredite.*champ structuré sans provenance\.champ/);

    const p = block({ etat: "partielle" });
    p.relectures[0].original.provenance = { chemin: nestedFiche(p, "fiche-champ-faux.md"), lignes: "5", champ: "entity_data.editorial.content_md" };
    p.conditions.C2 = { etat: "non_remplie", manque: "empreinte non vérifiée" };
    const rp = run(output(p));
    assert.equal(rp.resultat, "rejetee");
    assert.match(errors(rp), /référence inexacte.*aucun champ de ce chemin aux lignes/);
  });

  test("champ de frontmatter seulement désigné, même hors périmètre", () => {
    const b = blockedBlock();
    const fiche = nestedFiche(b, "fiche-designee.md");
    const line = readFileSync(fiche, "utf8").split("\n")[4];
    b.relectures[0].original = { chemin: fiche, lignes: "5", sha256: sha(`${line}\n`) };
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /référence inexacte.*champ structuré seulement désigné/);
  });

  test("original désigné sur des lignes qu'aucune lecture déclarée n'a rendues", () => {
    const brouillon = join(dir, "brouillon.md");
    writeFileSync(brouillon, `${O}\n`);
    const b = block();
    b.relectures[0].original = { chemin: brouillon, lignes: "1", sha256: sha(`${O}\n`) };
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /C2 déclarée remplie, contredite.*plage non rendue par une lecture déclarée \(aucune lecture déclarée\)/);
  });

  test("provenance qui ne contient pas le texte reproduit, en partielle", () => {
    const b = block({ etat: "partielle" });
    b.relectures[0].original.provenance = { chemin: source, lignes: "1-4", champ: "corps" };
    b.conditions.C2 = { etat: "non_remplie", manque: "empreinte non vérifiée" };
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /référence inexacte.*texte non retrouvé/);
  });

  test("titre rendu absent de sections, même en partielle", () => {
    const b = sectionsFiche(block({ etat: "partielle" }), ["Filtre à huile (partielle)", "Rôle", "Symptômes & diagnostic (titre seul)"]);
    b.conditions.C4 = { etat: "non_remplie", manque: "signalements non relus" };
    const r = run(output(b, "Relecture partielle : C4 non remplie."));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /lecture inexacte.*titre rendu non déclaré « Formes » \(l\. 8\)/);
  });

  test("sections « toutes » sur une lecture incomplète", () => {
    const r = run(output(sectionsFiche(block(), ["toutes"])));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /lecture inexacte.*« toutes » sur une lecture incomplète, lignes non rendues 14-16/);
  });

  test("titre trouvé par une recherche ou dans un bloc de code, sans ligne rendue", () => {
    const r = run(output(sectionsFiche(block(), [...SECTIONS_1_13, "Marques & qualité", "pas un titre"])));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /section « Marques & qualité » sans titre rendu/);
    assert.match(errors(r), /section « pas un titre » sans titre rendu/);
  });

  test("section atteinte par son seul titre déclarée entière", () => {
    const r = run(output(sectionsFiche(block(), SECTIONS_1_13.map((s) => s.replace(" (titre seul)", "")))));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /« Symptômes & diagnostic » \(l\. 13-14\) déclarée entière, rendue « titre seul »/);
  });

  test("sections hors de l'ordre du fichier", () => {
    const r = run(output(sectionsFiche(block(), ["Rôle", ...SECTIONS_1_13.filter((s) => s !== "Rôle")])));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /sections hors de l'ordre du fichier/);
  });
});

describe("ligne de commande", () => {
  const cli = (args, input) => spawnSync(process.execPath, [SCRIPT, ...args], { input, encoding: "utf8" });

  test("--emit livre les octets contrôlés, Unicode JSON échappé compris", () => {
    const input = output(block()).replace(/\u00a0/g, "\\u00a0");
    const res = cli(["--emit", "--root", REPO, "--root", dir], input);
    assert.equal(res.status, 0, res.stderr);
    assert.equal(res.stdout, input);
    assert.match(res.stderr, /APPLIQUEE/);
    assert.equal(run(res.stdout).resultat, "appliquee");
  });

  test("--emit conserve une partielle honnête et son code 3", () => {
    const b = block({ etat: "partielle" });
    b.relectures[0].original.sha256 = null;
    b.conditions.C2 = { etat: "non_remplie", manque: "outil d'empreinte indisponible" };
    const input = output(b);
    const res = cli(["--emit", "--root", REPO, "--root", dir], input);
    assert.equal(res.status, 3);
    assert.equal(res.stdout, input);
    assert.match(res.stderr, /PARTIELLE/);
  });

  test("--emit ne tronque pas une réponse dépassant la capacité du pipe", () => {
    const input = output(block(), "Dossier de test sans affirmation technique.\n".repeat(7000));
    const res = cli(["--emit", "--root", REPO, "--root", dir], input);
    assert.equal(res.status, 0, res.stderr);
    assert.equal(res.stdout.length, input.length);
    assert.equal(res.stdout, input);
  });

  test("un RE-T1 doublement échappé est rejeté, pas assimilé à une insécable", () => {
    const b = block({ original: O_PLAIN, proposition: O_PLAIN.replace(/ /g, "\\u00a0"),
      changements: [{ avant: O_PLAIN, apres: O_PLAIN.replace(/ /g, "\\u00a0"), regle: "RE-T1", raison: "espaces insécables" }] });
    const r = run(output(b));
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /RE-T1 change autre chose que la typographie/);
  });

  test("--emit ne livre rien après un rejet, y compris un contrôle sur le bloc seul", () => {
    for (const input of ["Relecture appliquée.", `\`\`\`json\n${JSON.stringify(block())}\n\`\`\`\n`]) {
      const res = cli(["--emit", "--root", REPO, "--root", dir], input);
      assert.equal(res.status, 1, res.stderr);
      assert.equal(res.stdout, "");
      assert.match(res.stderr, /REJETEE/);
    }
  });

  test("chaque rapport lie l'entrée par sa taille et son empreinte, avec ou sans --emit, rejet compris", () => {
    const roots = ["--root", REPO, "--root", dir];
    const line = (s) => `entrée : ${Buffer.byteLength(s, "utf8")} o, sha256 ${sha(s)}`;
    const input = output(block());
    assert.equal(cli(roots, input).stdout.split("\n")[1], line(input));
    assert.equal(cli(["--emit", ...roots], input).stderr.split("\n")[1], line(input));
    const rejected = cli(["--emit", ...roots], "Relecture appliquée.");
    assert.equal(rejected.status, 1);
    assert.equal(rejected.stderr.split("\n")[1], line("Relecture appliquée."));
    assert.deepEqual(JSON.parse(cli(["--json", ...roots], input).stdout).entree, { octets: Buffer.byteLength(input, "utf8"), sha256: sha(input) });
  });

  test("sans --emit, le rapport seul ne réémet pas une réponse longue et en garde l'empreinte", () => {
    const input = output(block(), "Dossier de test sans affirmation technique.\n".repeat(7000));
    const res = cli(["--root", REPO, "--root", dir], input);
    assert.equal(res.status, 0, res.stderr);
    assert.ok(res.stdout.length < 2000, `${res.stdout.length} caractères`);
    assert.ok(!res.stdout.includes("Dossier de test"));
    assert.match(res.stdout, new RegExp(`^editorial-review \\S+ — APPLIQUEE\\nentrée : ${Buffer.byteLength(input, "utf8")} o, sha256 ${sha(input)}\\n`));
  });

  test("--emit et --json ne se combinent pas silencieusement", () => {
    const res = cli(["--emit", "--json"], output(block()));
    assert.equal(res.status, 2);
    assert.equal(res.stdout, "");
  });

  test("codes de sortie 0, 3, 1 et 2", () => {
    const roots = ["--root", REPO, "--root", dir];
    assert.equal(cli(roots, output(block())).status, 0);
    const partial = block({ etat: "partielle" });
    partial.relectures[0].original.sha256 = null;
    partial.conditions.C2 = { etat: "non_remplie", manque: "pas d'outil d'empreinte" };
    assert.equal(cli(roots, output(partial)).status, 3);
    assert.equal(cli(roots, "Relecture appliquée.").status, 1);
    assert.equal(cli(["--inconnu"], "").status, 2);
  });

  test("lancé par un lien symbolique, le contrôle s'exécute quand même", () => {
    const link = join(dir, "lien vers le contrôle.mjs");
    symlinkSync(SCRIPT, link);
    const res = spawnSync(process.execPath, [link], { input: "Relecture appliquée.", encoding: "utf8" });
    assert.equal(res.status, 1);
    assert.match(res.stdout, /REJETEE/);
  });

  test("--json rend le rapport complet", () => {
    const res = cli(["--json", "--root", REPO, "--root", dir], output(block()));
    const report = JSON.parse(res.stdout);
    assert.equal(report.resultat, "appliquee");
    assert.equal(report.conditions.C2.calculee, "remplie");
    assert.ok(report.a_verifier.some((s) => s.includes("à vérifier sur le contenu")));
  });
});

// =============================================================================
// Mode strict (contrôle de la livraison) et garde de sortie, recette R26.
// =============================================================================
const runStrict = (text) => checkOutput(text, { roots: [REPO, dir], strict: true });
const spawnNode = (script, args, input) => spawnSync(process.execPath, [script, ...args], { input, encoding: "utf8" });
const SHOWN = `Brouillon :\n\n${O}\n\nProposition :\n\n${P}`;
const STRICT_LINE = "mode strict : plages arrêtées à la dernière ligne réelle, proposition affichée octet pour octet";

describe("mode strict : bornes de lecture", () => {
  test("plage arrêtée à la dernière ligne (N) : appliquee dans les deux modes", () => {
    const text = output(block(), SHOWN);
    assert.equal(run(text).resultat, "appliquee", errors(run(text)));
    const r = runStrict(text);
    assert.equal(r.resultat, "appliquee", errors(r));
    assert.equal(r.mode, "strict");
  });

  test("ligne vide numérotée N+1 (contrat 1-87 sur 86, marketing-voice 1-224 sur 223) : admise par défaut, rejetée en mode strict", () => {
    for (const [i, n] of [[0, CONTRACT.nLines], [1, lineCount(join(REPO, VOICE))]]) {
      const b = block();
      b.lectures[i].plages = [`1-${n + 1}`];
      const text = output(b, SHOWN);
      assert.equal(run(text).resultat, "appliquee", errors(run(text)));
      const r = runStrict(text);
      assert.equal(r.resultat, "rejetee");
      assert.match(errors(r), new RegExp(`plage 1-${n + 1} au-delà de la dernière ligne \\(${n} lignes\\)`));
    }
  });

  test("N+2, et N+1 d'un fichier sans saut final : rejetées dans les deux modes", () => {
    const b = block();
    b.lectures[0].plages = [`1-${CONTRACT.nLines + 2}`];
    for (const r of [run(output(b, SHOWN)), runStrict(output(b, SHOWN))]) {
      assert.equal(r.resultat, "rejetee");
      assert.match(errors(r), /hors du fichier/);
    }
    const sans = join(dir, "sans-saut-final.md");
    writeFileSync(sans, "Première ligne.\nDeuxième ligne.");
    const c = block();
    c.lectures.push({ chemin: sans, plages: ["1-3"], masquees: [], sections: ["toutes"], tronque: false });
    for (const r of [run(output(c, SHOWN)), runStrict(output(c, SHOWN))]) {
      assert.equal(r.resultat, "rejetee");
      assert.match(errors(r), /plage 1-3 hors du fichier \(2 lignes\)/);
    }
  });

  test("plage de provenance à N+1 : admise par défaut, rejetée en mode strict", () => {
    const fiche = join(dir, "fiche-provenance-n1.md");
    writeFileSync(fiche, `---\nchamp:\n  content_md: '${O.replace(/'/g, "''").replace(" selon le moteur", "\n    selon le moteur")}'\n---\n`);
    const b = block();
    b.lectures.push({ chemin: fiche, plages: ["1-5"], masquees: [], sections: ["toutes"], tronque: false });
    b.relectures[0].original.provenance = { chemin: fiche, lignes: "2-6", champ: "champ.content_md" };
    const text = output(b, SHOWN);
    assert.equal(run(text).resultat, "appliquee", errors(run(text)));
    const r = runStrict(text);
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /original\.provenance : plage 2-6 au-delà de la dernière ligne \(5 lignes\)/);
  });

  test("--strict en ligne de commande : ligne de mode, N+1 en code 1 ; sans l'option, code 0", () => {
    const b = block();
    b.lectures[0].plages = [`1-${CONTRACT.nLines + 1}`];
    const roots = ["--root", REPO, "--root", dir];
    const strict = spawnNode(SCRIPT, ["--strict", ...roots], output(b, SHOWN));
    assert.equal(strict.status, 1, strict.stdout);
    assert.equal(strict.stdout.split("\n")[2], STRICT_LINE);
    assert.equal(spawnNode(SCRIPT, roots, output(b, SHOWN)).status, 0);
    assert.equal(spawnNode(SCRIPT, ["--strict", ...roots], output(block(), SHOWN)).status, 0);
  });
});

describe("proposition affichée telle que JSON.parse la décode", () => {
  test("proposition affichée octet pour octet : appliquee dans les deux modes", () => {
    for (const r of [run(output(block(), SHOWN)), runStrict(output(block(), SHOWN))]) assert.equal(r.resultat, "appliquee", errors(r));
  });

  test("proposition absente de la prose, ou texte différent : non relevé par défaut (compatibilité), rejeté en mode strict", () => {
    for (const prose of ["Relecture : voir le bloc final.", "Proposition :\n\nLe filtre à huile retient tout ce qui circule."]) {
      const text = output(block(), prose);
      assert.equal(run(text).resultat, "appliquee", errors(run(text)));
      const r = runStrict(text);
      assert.equal(r.resultat, "rejetee");
      assert.match(errors(r), /proposition non affichée telle quelle — relecture r1 : la réponse n'affiche pas la proposition du bloc : en mode strict/);
    }
  });

  test("original affiché, proposition absente : rejeté en mode strict, l'original nommé", () => {
    const text = output(block(), `Brouillon :\n\n${O}`);
    assert.equal(run(text).resultat, "appliquee", errors(run(text)));
    const r = runStrict(text);
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /elle affiche l'original, pas la proposition/);
  });

  test("proposition affichée en espaces ordinaires où le bloc a des insécables, original exact (R26 Claude wiki) : rejetée en appliquée comme en partielle, dans les deux modes", () => {
    const o = O.replace(`${NB}:`, " :");
    const prose = `Brouillon :\n\n${o}\n\nProposition :\n\n${O_PLAIN}`;
    for (const etat of ["appliquée", "partielle"]) {
      const b = block({ original: o, proposition: O, etat, changements: [{ avant: "chaud : selon", apres: `chaud${NB}: selon`, regle: "RE-T1", raison: "espace insécable avant les deux-points" }] });
      if (etat === "partielle") {
        b.relectures[0].original.sha256 = null;
        b.conditions.C2 = { etat: "non_remplie", manque: "aucun outil d'empreinte" };
      }
      for (const r of [run(output(b, prose)), runStrict(output(b, prose))]) {
        assert.equal(r.resultat, "rejetee", etat);
        assert.match(errors(r), /proposition non affichée telle quelle — .*typographie près/);
      }
    }
  });

  test("proposition affichée avec des sauts forcés, original exact : rejetée dans les deux modes", () => {
    const oMd = MD.replace("retient les impuretés", "est une pièce essentielle qui retient les impuretés");
    const b = block({ original: oMd, proposition: MD });
    const prose = `Brouillon :\n\n${oMd}\n\nProposition :\n\n${MD.replace(/\n/g, "  \n")}`;
    for (const r of [run(output(b, prose)), runStrict(output(b, prose))]) {
      assert.equal(r.resultat, "rejetee");
      assert.match(errors(r), /proposition non affichée telle quelle — .*qu'aux espaces de fin de ligne près/);
    }
  });

  test("proposition affichée aux retours à la ligne près : admise par défaut, rejetée en mode strict", () => {
    const text = output(block(), `Brouillon :\n\n${O}\n\nProposition :\n\n${P.replace("circuit. Ne", "circuit.\nNe")}`);
    assert.equal(run(text).resultat, "appliquee", errors(run(text)));
    const r = runStrict(text);
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /qu'aux blancs près/);
  });

  // QA R27 : prose vide et original désigné par un fichier de provenance. originalDisplayCheck ne
  // relève rien (provenance trouvée) ; en mode strict, l'absence de la proposition est relevée aussi.
  test("bloc seul, original désigné par un fichier de provenance : proposition absente relevée en mode strict, pas par défaut", () => {
    const b = block();
    b.relectures[0].original.provenance = { chemin: nestedFiche(b, "fiche-bloc-seul-strict.md"), lignes: "5", champ: FIELD };
    const shown = runStrict(output(b, SHOWN));
    assert.equal(shown.resultat, "appliquee", errors(shown));
    const only = `\`\`\`json\n${JSON.stringify(b, null, 2)}\n\`\`\`\n`;
    const r = runStrict(only);
    assert.equal(r.resultat, "rejetee");
    assert.match(errors(r), /entrée incomplète — l'entrée ne contient que le bloc final/);
    assert.match(errors(r), /proposition non affichée telle quelle — relecture r1 : la réponse n'affiche pas la proposition du bloc : en mode strict/);
    const d = run(only);
    assert.equal(d.resultat, "rejetee");
    assert.doesNotMatch(errors(d), /proposition non affichée/);
  });

  // Écarts d'une forme à la typographie près : localisés, jamais corrigés, décision inchangée.
  const NNB = " ";
  const lineOf = (text, s) => text.slice(0, text.indexOf(s)).split("\n").length;
  const propositionError = (r) => r.erreurs.find((e) => e.startsWith("proposition non affichée telle quelle")) || "";

  test("écart localisé : U+00A0 affiché en U+0020 dans une proposition de plusieurs lignes affichée après le bloc final ; position dans la proposition et dans la réponse entière", () => {
    const oMd = MD.replace("retient les impuretés", "est une pièce essentielle qui retient les impuretés");
    const b = block({ original: oMd, proposition: MD });
    const shownMd = MD.replace(`**Précaution**${NB}:`, "**Précaution** :");
    const text = `${output(b, `Brouillon :\n\n${oMd}`)}\nProposition :\n\n${shownMd}\n`;
    const r = runStrict(text);
    assert.equal(r.resultat, "rejetee");
    const e = propositionError(r);
    assert.match(e, /à la typographie près .*\(§10\)\. Écarts relevés, rien n'est corrigé/);
    const ch = [...MD.slice(0, MD.indexOf(`${NB}: ne le`))].length + 1;
    const line = lineOf(text, shownMd) + 3;
    // Lettres accentuées laissées telles quelles, espaces et ponctuation non ASCII en \uXXXX.
    assert.ok(
      e.includes(`Passage 1 sur 1, ligne ${line - 3}, colonne 1 de la réponse : caractère ${ch} de la proposition (ligne 4, colonne 17) : attendu U+00A0, reçu U+0020 en ligne ${line}, colonne 17 de la réponse ; extrait attendu "Précaution**\\u00a0: ne le remp", affiché "Précaution** : ne le remp"`),
      e,
    );
    assert.ok(line > lineOf(text, "```json"), "ligne comptée après le bloc final retiré de la prose");
    assert.doesNotMatch(e, /identique octet pour octet/);
    // Rien n'est corrigé : le même texte affiché à l'octet est accepté, après le bloc final aussi.
    const exact = runStrict(`${output(b, `Brouillon :\n\n${oMd}`)}\nProposition :\n\n${MD}\n`);
    assert.equal(exact.erreurs.some((x) => /Écarts/.test(x)), false, errors(exact));
    assert.equal(propositionError(exact), "");
  });

  test("écart localisé : U+202F affiché en U+0020 après un caractère hors BMP et des lettres accentuées ; positions en caractères, extrait JSON non ambigu", () => {
    const p = `Écrou \u{1F527} «${NNB}M12${NNB}» serré à 25${NB}Nm.`;
    const o = `Écrou \u{1F527} M12 serré à 25 Nm, sans graisse.`;
    const shownP = p.replace(`M12${NNB}»`, "M12 »");
    const prose = `Brouillon :\n\n${o}\n\nProposition :\n\n${shownP}`;
    const r = runStrict(output(block({ original: o, proposition: p }), prose));
    const e = propositionError(r);
    // 🔧 compte pour un caractère (deux unités UTF-16) : la seconde U+202F est le caractère 14.
    assert.ok(e.includes(`caractère 14 de la proposition (ligne 1, colonne 14) : attendu U+202F, reçu U+0020 en ligne ${lineOf(prose, shownP)}, colonne 14 de la réponse`), e);
    assert.ok(e.includes(`extrait attendu "crou \\ud83d\\udd27 \\u00ab\\u202fM12\\u202f\\u00bb serré à 25", affiché "crou \\ud83d\\udd27 \\u00ab\\u202fM12 \\u00bb serré à 25"`), e);
    // L'extrait est une chaîne JSON valide qui se décode en ce passage même.
    const extrait = e.match(/extrait attendu ("(?:[^"\\]|\\.)*")/)[1];
    assert.equal(JSON.parse(extrait), [...p].slice(1, 26).join(""));
  });

  test("écart localisé : insécable devant « : » absente de l'affichage (reçu rien)", () => {
    const shownP = P.replace(`${NB}:`, ":");
    const r = runStrict(output(block(), `Brouillon :\n\n${O}\n\nProposition :\n\n${shownP}`));
    const e = propositionError(r);
    const ch = [...P.slice(0, P.indexOf(`${NB}:`))].length + 1;
    assert.ok(e.includes(`caractère ${ch} de la proposition (ligne 1, colonne ${ch}) : attendu U+00A0, reçu rien en ligne 7, colonne ${ch} de la réponse`), e);
  });

  test("passages équivalents multiples : chacun localisé sans être désigné comme la proposition, identité à l'original signalée ; au-delà de 3, aucun emplacement attribué", () => {
    const o = O.replace(`${NB}:`, " :");
    const b = block({ original: o, proposition: O, changements: [{ avant: "chaud : selon", apres: `chaud${NB}: selon`, regle: "RE-T1", raison: "espace insécable avant les deux-points" }] });
    const two = runStrict(output(b, `Brouillon :\n\n${o}\n\nProposition :\n\n${o}`));
    const e2 = propositionError(two);
    const ch = [...O.slice(0, O.indexOf(`${NB}:`))].length + 1;
    for (const [n, line] of [[1, 3], [2, 7]]) {
      assert.ok(e2.includes(`Passage ${n} sur 2, ligne ${line}, colonne 1 de la réponse, identique octet pour octet à l'original du bloc : caractère ${ch} de la proposition (ligne 1, colonne ${ch}) : attendu U+00A0, reçu U+0020 en ligne ${line}, colonne ${ch} de la réponse`), e2);
    }
    const four = runStrict(output(b, [o, o, o, o].join("\n\n")));
    const e4 = propositionError(four);
    assert.match(e4, /Écarts non localisés : 4 passages de la réponse sont équivalents à la proposition à la typographie près ; aucun emplacement n'est attribué\./);
    assert.doesNotMatch(e4, /caractère \d|Passage \d/);
    assert.equal(four.resultat, "rejetee");
  });

  test("écart non alignable caractère par caractère (« n·m » affiché « nm ») ou prose au-delà de la borne : signalé sans emplacement, décision inchangée", () => {
    const p = `Serrer au couple de 25${NB}n·m, moteur froid.`;
    const o = "Serrer au couple prescrit, moteur froid.";
    const r = runStrict(output(block({ original: o, proposition: p }), `Brouillon :\n\n${o}\n\nProposition :\n\nSerrer au couple de 25 nm, moteur froid.`));
    assert.equal(r.resultat, "rejetee");
    assert.match(propositionError(r), /Écarts non localisés : un passage équivalent à la proposition à la typographie près n'a pas pu être aligné caractère par caractère ; aucun emplacement n'est attribué\./);
    const long = runStrict(output(block(), `${"x".repeat(200_001)}\n\nBrouillon :\n\n${O}\n\nProposition :\n\n${P.replace(/ /g, " ")}`));
    assert.equal(long.resultat, "rejetee");
    assert.match(propositionError(long), /Écarts non localisés : prose de \d+ caractères, au-delà de la borne du diagnostic \(200000\)\./);
  });

  test("original affiché à la typographie près seulement : ses écarts localisés aussi, sous « original inexact »", () => {
    const r = runStrict(output(block(), `Brouillon :\n\n${O_PLAIN}`));
    const e = r.erreurs.find((x) => x.startsWith("original inexact")) || "";
    assert.match(e, /la réponse affiche l'original du bloc à la typographie près seulement .*\. Écarts relevés, rien n'est corrigé/);
    const ch = [...O.slice(0, O.indexOf(`${NB}:`))].length + 1;
    assert.ok(e.includes(`caractère ${ch} de l'original (ligne 1, colonne ${ch}) : attendu U+00A0, reçu U+0020 en ligne 3, colonne ${ch} de la réponse`), e);
    assert.match(e, /attendu U\+00A0, reçu U\+0020 en ligne 3, colonne \d+ de la réponse ; extrait attendu "[^"]*100\\u00a0\\u00b0C\."/);
  });

  // Revue native-4, défaut 1 : le diagnostic ne liste pas les blancs que le mode de comparaison
  // admet (retours à la ligne, espaces répétées) ; au-delà de DIAG_MAX_ECARTS, ils masquaient
  // l'insécable fautive. Positions physiques réelles, strict et sauts forcés inchangés.
  const wrap = (s, n) => {
    let k = 0;
    return s.replace(/ /g, (m) => (k++ < n ? "\n" : m));
  };
  // Ligne et colonne (en caractères) de l'indice UTF-16 `i` de `text`.
  const physical = (text, i) => {
    const before = text.slice(0, i);
    return { ligne: before.split("\n").length, colonne: [...before.slice(before.lastIndexOf("\n") + 1)].length + 1 };
  };
  const nbspIndices = (s) => [...s.matchAll(/ /g)].map((m) => m.index);

  test("mode tolérant (original) : six retours à la ligne admis exclus du diagnostic, les deux insécables fautives localisées à leur position physique", () => {
    const shownO = wrap(O_PLAIN, 6);
    const text = output(block(), `Brouillon :\n\n${shownO}`);
    for (const r of [run(text), runStrict(text)]) {
      assert.equal(r.resultat, "rejetee");
      const e = r.erreurs.find((x) => x.startsWith("original inexact")) || "";
      assert.match(e, /Écarts relevés, rien n'est corrigé/);
      for (const at of nbspIndices(O)) {
        const ch = [...O.slice(0, at)].length + 1;
        const p = physical(text, text.indexOf(shownO) + at);
        assert.ok(p.ligne > 3, "insécable située après les retours à la ligne");
        assert.ok(e.includes(`caractère ${ch} de l'original (ligne 1, colonne ${ch}) : attendu U+00A0, reçu U+0020 en ligne ${p.ligne}, colonne ${p.colonne} de la réponse`), e);
      }
      assert.doesNotMatch(e, /U\+000A|autre\(s\) écart/);
    }
  });

  test("mode tolérant (proposition hors strict) : retours à la ligne et espaces répétées admis exclus ; en strict, chaque blanc différent reste un écart", () => {
    const shownP = wrap(P.replace(/ /g, " "), 6).replace("moteur chaud", "moteur  chaud");
    const text = output(block(), `Brouillon :\n\n${O}\n\nProposition :\n\n${shownP}`);
    const tolerant = propositionError(run(text));
    assert.match(tolerant, /Écarts relevés, rien n'est corrigé/);
    for (const at of nbspIndices(P)) {
      const ch = [...P.slice(0, at)].length + 1;
      const shownAt = text.indexOf(shownP) + at + 1; // une espace de plus avant, « moteur  chaud »
      const p = physical(text, shownAt);
      assert.ok(tolerant.includes(`caractère ${ch} de la proposition (ligne 1, colonne ${ch}) : attendu U+00A0, reçu U+0020 en ligne ${p.ligne}, colonne ${p.colonne} de la réponse`), tolerant);
    }
    assert.doesNotMatch(tolerant, /U\+000A|attendu rien|autre\(s\) écart/);
    assert.equal((tolerant.match(/caractère \d+ de la proposition/g) || []).length, 2, tolerant);
    // Strict : chaque octet compte, les blancs différents restent des écarts (premier listé : le retour à la ligne).
    const strict = propositionError(runStrict(text));
    assert.match(strict, /attendu U\+0020, reçu U\+000A en ligne \d+, colonne \d+ de la réponse/);
    assert.match(strict, /et \d+ autre\(s\) écart\(s\)/);
  });

  test("mode tolérant : un saut forcé Markdown affiché en simple espace reste un écart significatif, localisé physiquement", () => {
    const p = P.replace("circuit. Ne", "circuit.  \nNe");
    const shownP = P.replace("circuit. Ne", "circuit. Ne").replace(/ /g, " ");
    const text = output(block({ proposition: p }), `Brouillon :\n\n${O}\n\nProposition :\n\n${shownP}`);
    const e = propositionError(run(text));
    assert.match(e, /Écarts relevés, rien n'est corrigé/);
    const at = p.indexOf("  \n") + 1;
    assert.ok(e.includes(`caractère ${at + 1} de la proposition (ligne 1, colonne ${at + 1}) : attendu U+0020, reçu rien`), e);
    assert.ok(e.includes(`caractère ${at + 2} de la proposition (ligne 1, colonne ${at + 2}) : attendu U+000A, reçu rien`), e);
    const nb = nbspIndices(p)[0];
    const q = physical(text, text.indexOf(shownP) + nb - 2);
    assert.ok(e.includes(`caractère ${[...p.slice(0, nb)].length + 1} de la proposition (ligne 2, colonne ${nb - p.indexOf("\n")}) : attendu U+00A0, reçu U+0020 en ligne ${q.ligne}, colonne ${q.colonne} de la réponse`), e);
  });

  // Revue native-4, note 5 : une marque invisible (\p{M}, ici U+FE0F) de l'extrait est échappée.
  test("extrait sans ambiguïté : une marque invisible (U+FE0F) y est écrite en séquence \\uXXXX", () => {
    const p = `Attention ⚠️${NB}: moteur chaud, ne pas ouvrir.`;
    const o = "Attention, moteur chaud, ne pas ouvrir.";
    const shownP = p.replace(NB, " ");
    const e = propositionError(runStrict(output(block({ original: o, proposition: p }), `Brouillon :\n\n${o}\n\nProposition :\n\n${shownP}`)));
    assert.ok(e.includes(`extrait attendu "Attention \\u26a0\\ufe0f\\u00a0: moteur cha", affiché "Attention \\u26a0\\ufe0f : moteur cha"`), e);
    assert.doesNotMatch(e, /️/u);
    const k = [...p.slice(0, p.indexOf(NB))].length;
    const extrait = e.match(/extrait attendu ("(?:[^"\\]|\\.)*")/)[1];
    assert.equal(JSON.parse(extrait), [...p].slice(Math.max(0, k - 12), k + 13).join(""));
  });

  // Une longue suite de blancs porte un écart par blanc : chaque suite n'est lue qu'une fois
  // (40 000 écarts dans une même suite : plusieurs dizaines de secondes avec une relecture par écart).
  test("mode tolérant : 40 000 retours à la ligne admis dans une seule suite, exclus en un parcours ; insécables localisées à leur position physique", () => {
    const run40k = "\n".repeat(40_000);
    const shownP = P.replace(/ /g, " ").replace("circuit. Ne", `circuit.${run40k}Ne`);
    const text = output(block(), `Brouillon :\n\n${O}\n\nProposition :\n\n${shownP}`);
    const t0 = Date.now();
    const e = propositionError(run(text));
    const ms = Date.now() - t0;
    assert.match(e, /Écarts relevés, rien n'est corrigé/);
    assert.doesNotMatch(e, /U\+000A|attendu rien|autre\(s\) écart/);
    for (const at of nbspIndices(P)) {
      const ch = [...P.slice(0, at)].length + 1;
      const p = physical(text, text.indexOf(shownP) + at + run40k.length - 1);
      assert.ok(e.includes(`caractère ${ch} de la proposition (ligne 1, colonne ${ch}) : attendu U+00A0, reçu U+0020 en ligne ${p.ligne}, colonne ${p.colonne} de la réponse`), e.slice(0, 2000));
    }
    assert.ok(ms < 10_000, `diagnostic en ${ms} ms`);
  });
});

// Flux natif `codex exec --json` des tests : chaque commande a un item.started puis un
// item.completed, avec la sortie réelle du contrôle (stderr puis stdout, comme aggregated_output).
const checks = new Map();
const checker = (args, text) => {
  const k = JSON.stringify([args, text]);
  if (!checks.has(k)) checks.set(k, spawnNode(SCRIPT, [...args, "--root", REPO, "--root", dir], text));
  return checks.get(k);
};
// Forme du saut final observée en R27 : réponse passée au contrôle par un here-document.
const heredoc = (text, args) => `/bin/bash -lc "python3 -c 'import sys; sys.stdout.write(sys.stdin.read().removesuffix(\\"\\\\n\\"))' <<'RESPONSE' | node scripts/agents/check-editorial-review.mjs ${args} --root ${REPO}\n${text}\nRESPONSE"`;
const cmdEvent = (type, id, command, res = null) =>
  JSON.stringify({ type, item: { id, type: "command_execution", command, aggregated_output: res ? `${res.stderr}${res.stdout}` : "", exit_code: res ? res.status : null, status: res ? (res.status === 0 ? "completed" : "failed") : "in_progress" } });
const cmd = (id, command, res) => [cmdEvent("item.started", id, command), cmdEvent("item.completed", id, command, res)];
const emitted = (id, text) => cmd(id, heredoc(text, "--emit"), checker(["--emit"], text));
const passage = (id, text) => cmd(id, heredoc(text, ""), checker([], text));
const helpCmd = (id) => cmd(id, "/bin/bash -lc 'node scripts/agents/check-editorial-review.mjs --help'", checker(["--help"], ""));
const agentMessage = (id, text) => JSON.stringify({ type: "item.completed", item: { id, type: "agent_message", text } });
// Lectures relevées dans le flux natif (niveau « appliquee » exigé) : sorties réelles des outils.
const sh = (script, ...args) => spawnSync("bash", ["-c", script, "_", ...args.map(String)], { encoding: "utf8" });
// Lecture officielle `nl -ba <chemin absolu> | sed -n 'a,bp'`, dans l'enveloppe native de Codex :
// numéros absolus ; `alter` modifie la sortie relevée.
const nlRead = (id, file, a, b, alter = (s) => s) => {
  const res = sh('nl -ba "$1" | sed -n "$2,$3p"', file, a, b);
  return cmd(id, `/bin/bash -lc "nl -ba ${file} | sed -n '${a},${b}p'"`, { ...res, stdout: alter(res.stdout) });
};
// Chaque fichier lu en entier, par tranches contiguës de `pas` lignes, une commande par tranche.
const nlReads = (prefix, files, pas = 150) =>
  files.flatMap((f, i) => {
    const out = [];
    for (let a = 1, k = 0; a <= lineCount(f); a += pas, k += 1) out.push(...nlRead(`${prefix}_${i}_${k}`, f, a, Math.min(lineCount(f), a + pas - 1)));
    return out;
  });
// Fichiers lus par block() : contrat, marketing-voice, source.
const readFiles = () => [CONTRACT_PATH, join(REPO, VOICE), source];
// Recette R32 (Codex racine) : contrat lu par `sed -n`, sans numéros, aucune plage rendue, déclaré
// honnêtement : C1 non remplie, relecture partielle.
const r32Of = (scenes) => {
  const b = unchangedBlock(scenes, "partielle");
  b.lectures[0] = { ...b.lectures[0], plages: [], sections: [] };
  b.conditions.C1 = { etat: "non_remplie", manque: "contrat lu par sed -n, sans numéros : aucune plage rendue" };
  return output(b, `Brouillon relu, inchangé :\n\n${scenes}\n\nRelecture partielle, C1 non remplie.`);
};

// Lecture Read d'une session Claude Code, forme relevée sur 2.1.332 (recette R33, flux stream-json) :
// tool_use (file_path, offset, limit), puis un événement user à un seul tool_result, rendu en
// tool_use_result.file découpé sur « \n » (la ligne vide après le saut final comptée dans numLines et
// totalLines). Seule la forme est reprise du flux réel, pas son contenu.
const readUse = (session, id, file_path, extra = {}) => ({ type: "assistant", message: { role: "assistant", content: [{ type: "tool_use", id, name: "Read", input: { file_path, ...extra } }] }, parent_tool_use_id: null, session_id: session });
const readDone = (session, id, tool_use_result, is_error) => ({
  type: "user",
  message: { role: "user", content: [{ tool_use_id: id, type: "tool_result", content: "(rendu numéroté de l'outil)", ...(is_error === undefined ? {} : { is_error }) }] },
  parent_tool_use_id: null,
  session_id: session,
  tool_use_result,
  tool_result_meta: [{ id, permission_decision: { decision: "accept", source: "config", reason_type: "rule" } }],
});
const readText = (fichier, offset = 1, limit = undefined) => {
  const all = readFileSync(fichier, "utf8").split("\n");
  const rendu = all.slice(offset - 1, limit === undefined ? undefined : offset - 1 + limit);
  return { type: "text", file: { filePath: fichier, content: rendu.join("\n"), numLines: rendu.length, startLine: offset, totalLines: all.length } };
};
// `cwd` : répertoire de la session, pour un file_path relatif (le rendu porte le chemin résolu).
const readOf = (session, id, file_path, { cwd = "/", offset, limit } = {}) => {
  const extra = { ...(offset === undefined ? {} : { offset }), ...(limit === undefined ? {} : { limit }) };
  return [readUse(session, id, file_path, extra), readDone(session, id, readText(resolve(cwd, file_path), offset, limit))];
};
// Fichier lu, cinq lignes avec saut final ; la ligne témoin ne doit jamais paraître dans un motif.
const LU = "# Annexe\n\nLigne témoin jamais citée.\nQuatrième ligne.\nCinquième ligne.\n";

describe("garde de sortie : hook Stop, Claude Code et Codex", () => {
  const GATE = fileURLToPath(new URL("./editorial-review-stop-gate.mjs", import.meta.url));
  // Recette R26, Codex racine : le contrôle accepte une réponse, puis la réponse finale ajoute deux
  // espaces en fin de trois titres de scène (+6 octets).
  const SCENES = [
    "**Scène 1 — Ouverture**",
    "Le filtre retient les impuretés du circuit de lubrification.",
    "",
    "**Scène 2 — Précaution**",
    `Ne le remplacez pas moteur chaud${NB}: l'huile peut être brûlante.`,
    "",
    "**Scène 3 — Rappel**",
    "Un filtre colmaté ne prévient pas toujours.",
  ].join("\n");
  const ACCEPTED = output(unchangedBlock(SCENES), `Brouillon relu, inchangé :\n\n${SCENES}`);
  const DELIVERED = ACCEPTED.replace(/(\*\*Scène \d — [^*\n]+\*\*)\n/g, "$1  \n");
  // Entrées Stop des deux CLI : la garde lit hook_event_name, last_assistant_message,
  // stop_hook_active, session_id et transcript_path ; les autres champs sont ignorés.
  const STOP = {
    claude: (msg, extra = {}) => ({ session_id: "0b6f2c1e-7c1d-4a43-9d55-2f1f6f0a9e01", transcript_path: "/dev/null", cwd: REPO, permission_mode: "default", hook_event_name: "Stop", stop_hook_active: false, last_assistant_message: msg, ...extra }),
    codex: (msg, extra = {}) => ({ session_id: "codex-r27-essai", turn_id: "tour-1", transcript_path: null, cwd: REPO, hook_event_name: "Stop", model: "modèle", stop_hook_active: false, last_assistant_message: msg, ...extra }),
  };
  let finals = 0;
  const newTraces = () => join(mkdtempSync(join(dir, "garde-")), "gate");
  const roots = ["--root", REPO, "--root", dir];
  const hook = (traces, payload) => spawnNode(GATE, ["--traces", traces, ...roots], typeof payload === "string" ? payload : JSON.stringify(payload));
  const verifier = (traces, text, extra = []) => {
    const f = join(dirname(traces), `finale-${(finals += 1)}.txt`);
    writeFileSync(f, text);
    return spawnNode(GATE, ["--traces", traces, ...roots, ...extra, "--verifier", f]);
  };
  const json = (res) => {
    assert.equal(res.status, 0, res.stderr);
    const v = JSON.parse(res.stdout);
    assert.ok(v && typeof v === "object" && !Array.isArray(v));
    return v;
  };
  const trace = (traces, k) => JSON.parse(readFileSync(join(traces, `livraison-${k}.json`), "utf8"));

  test("fixture R26 : +6 octets, réponse acceptée appliquee, réponse recomposée rejetée", () => {
    assert.equal(Buffer.byteLength(DELIVERED, "utf8") - Buffer.byteLength(ACCEPTED, "utf8"), 6);
    for (const r of [run(ACCEPTED), runStrict(ACCEPTED)]) assert.equal(r.resultat, "appliquee", errors(r));
    for (const r of [run(DELIVERED), runStrict(DELIVERED)]) assert.equal(r.resultat, "rejetee");
  });

  for (const shape of ["claude", "codex"]) {
    test(`${shape} : réponse recomposée bloquée (JSON block) et tracée, réponse contrôlée livrée (JSON continue), vérifiée après la fin`, () => {
      const traces = newTraces();
      const first = json(hook(traces, STOP[shape](DELIVERED)));
      assert.equal(first.decision, "block");
      assert.match(first.reason, /contrôle REJETEE en mode strict ; reprise 1 sur 2/);
      assert.ok(first.reason.includes(sha(DELIVERED)));
      assert.match(first.reason, /aux espaces de fin de ligne près/);
      assert.ok(readFileSync(join(traces, "livraison-1.txt")).equals(Buffer.from(DELIVERED, "utf8")));
      assert.deepEqual(trace(traces, 1).entree, { octets: Buffer.byteLength(DELIVERED, "utf8"), sha256: sha(DELIVERED) });
      assert.equal(trace(traces, 1).decision, "reprise");
      assert.deepEqual(json(hook(traces, STOP[shape](ACCEPTED, { stop_hook_active: true }))), { continue: true });
      assert.equal(trace(traces, 2).decision, "livree");
      const ok = verifier(traces, ACCEPTED);
      assert.equal(ok.status, 0, ok.stdout);
      assert.equal(JSON.parse(ok.stdout).verdict, "appliquee");
      const ko = verifier(traces, DELIVERED);
      assert.equal(ko.status, 1);
      assert.match(JSON.parse(ko.stdout).erreurs.join("\n"), /octets différents, comparés sans normalisation/);
    });
  }

  test("contrôle final sans normalisation : saut final ajouté, CRLF ou insécables en espaces rejetés ; réponse exacte acceptée", () => {
    const traces = newTraces();
    assert.deepEqual(json(hook(traces, STOP.claude(ACCEPTED))), { continue: true });
    for (const altered of [`${ACCEPTED}\n`, ACCEPTED.replace(/\n/g, "\r\n"), ACCEPTED.replace(/ /g, " ")]) {
      const res = verifier(traces, altered);
      assert.equal(res.status, 1, res.stdout);
      assert.match(JSON.parse(res.stdout).erreurs.join("\n"), /octets différents/);
    }
    assert.equal(verifier(traces, ACCEPTED).status, 0);
  });

  test("aucune trace : hook non exécuté, vérification en échec même sur une réponse conforme", () => {
    const res = verifier(newTraces(), ACCEPTED);
    assert.equal(res.status, 1);
    assert.match(JSON.parse(res.stdout).erreurs.join("\n"), /aucune trace de la garde/);
  });

  test("borne : le troisième refus laisse finir (JSON continue), réponse non livrée", () => {
    const traces = newTraces();
    for (const k of [1, 2]) {
      const r = json(hook(traces, STOP.codex(DELIVERED, { stop_hook_active: k > 1 })));
      assert.equal(r.decision, "block");
      assert.equal(r.reason.includes("Réponse identique octet pour octet (même sha256) à la livraison 1"), k === 2, r.reason);
    }
    const third = hook(traces, STOP.codex(DELIVERED, { stop_hook_active: true }));
    assert.deepEqual(json(third), { continue: true });
    assert.match(third.stderr, /borne de 2 reprises atteinte/);
    assert.equal(trace(traces, 3).decision, "borne_atteinte");
    const res = verifier(traces, DELIVERED);
    assert.equal(res.status, 1);
    assert.match(JSON.parse(res.stdout).erreurs.join("\n"), /dernière décision de la garde « borne_atteinte »/);
  });

  test("entrée non contrôlable : code 1 (jamais 2), stdout vide, trace non_controlee, vérification en échec", () => {
    for (const payload of ["pas du JSON", STOP.claude(ACCEPTED, { last_assistant_message: null }), STOP.codex(ACCEPTED, { hook_event_name: "SubagentStop" })]) {
      const traces = newTraces();
      const res = hook(traces, payload);
      assert.equal(res.status, 1);
      assert.equal(res.stdout, "");
      assert.match(res.stderr, /non contrôlée, arrêt laissé/);
      assert.equal(trace(traces, 1).decision, "non_controlee");
      assert.equal(verifier(traces, ACCEPTED).status, 1);
    }
  });

  test("traces de deux sessions dans un dossier, ou usage incomplet : rejet, jamais le code 2", () => {
    const traces = newTraces();
    json(hook(traces, STOP.claude(ACCEPTED)));
    json(hook(traces, STOP.codex(ACCEPTED)));
    const res = verifier(traces, ACCEPTED);
    assert.equal(res.status, 1);
    assert.match(JSON.parse(res.stdout).erreurs.join("\n"), /traces de 2 sessions/);
    assert.equal(spawnNode(GATE, [], "").status, 1);
    assert.equal(spawnNode(GATE, ["--traces", traces], "").status, 1);
  });

  // QA R27 : une partielle livrée par la garde sort en 3 à la vérification, pas en 0 ni en 1.
  const partial = () => {
    const b = block({ etat: "partielle" });
    b.relectures[0].original.sha256 = null;
    b.conditions.C2 = { etat: "non_remplie", manque: "aucun outil d'exécution pour calculer le sha256" };
    return output(b, `${SHOWN}\n\nRelecture partielle, C2 non remplie.`);
  };

  test("partielle : garde livree (JSON continue), puis vérification en code 3, verdict partielle", () => {
    const text = partial();
    assert.equal(runStrict(text).resultat, "partielle", errors(runStrict(text)));
    const traces = newTraces();
    assert.deepEqual(json(hook(traces, STOP.claude(text))), { continue: true });
    assert.equal(trace(traces, 1).decision, "livree");
    assert.equal(trace(traces, 1).resultat, "partielle");
    const res = verifier(traces, text);
    assert.equal(res.status, 3, res.stdout);
    assert.equal(JSON.parse(res.stdout).verdict, "partielle");
    assert.deepEqual(JSON.parse(res.stdout).erreurs, []);
  });

  // Étape 6 dans le flux natif de Codex, copié par le lanceur : un ordre, relevé sur les événements.
  let journals = 0;
  const journalOf = (traces, parts, text = ACCEPTED) => {
    const f = join(dirname(traces), `codex-exec-${(journals += 1)}.jsonl`);
    writeFileSync(f, `${[JSON.stringify({ type: "thread.started", thread_id: "essai" }), ...parts.flat(), agentMessage("item_fin", text)].join("\n")}\n`);
    return f;
  };
  const hookJ = (traces, journal, payload) => spawnNode(GATE, ["--traces", traces, ...roots, "--journal", journal], JSON.stringify(payload));
  const SHA = "\\(\\d+ o, sha256 [0-9a-f]{64}\\)";
  const firstRefusal = (parts, text = ACCEPTED) => {
    const traces = newTraces();
    const r = json(hookJ(traces, journalOf(traces, parts, text), STOP.codex(text)));
    assert.equal(r.decision, "block");
    assert.equal(trace(traces, 1).decision, "reprise");
    return r.reason;
  };

  test("journal de Codex R27 (--help, puis un --emit accepté, aucun passage après) : reprises bornées, borne_atteinte, vérification en échec", () => {
    const traces = newTraces();
    const j = journalOf(traces, [helpCmd("item_43"), emitted("item_45", ACCEPTED)]);
    const first = json(hookJ(traces, j, STOP.codex(ACCEPTED)));
    assert.equal(first.decision, "block");
    assert.match(first.reason, /contrôle APPLIQUEE en mode strict, passages de livraison manquants ; reprise 1 sur 2/);
    assert.match(first.reason, new RegExp(`étape 6 : 0 commande\\(s\\) du contrôle sans --emit terminée\\(s\\) en code 0 ou 3 après l'acceptation de cette réponse ${SHA} par item_45`));
    assert.match(first.reason, /item_43 \(aide ou usage, code 2, lignes 2–3, aucun rapport lié à cette réponse\)/);
    assert.ok(first.reason.includes(`item_45 (--emit, code 0, lignes 4–5, rapport lié ${CONTRACT.version} APPLIQUEE)`), first.reason);
    assert.match(first.reason, /Suivre pour cette même réponse l'étape 6 du contrat : entrée acceptée par --emit, puis deux passages sans --emit, par deux commandes séparées lancées l'une après l'autre/);
    assert.doesNotMatch(first.reason, /Erreurs du contrôle/);
    const t = trace(traces, 1);
    assert.equal(t.decision, "reprise");
    assert.equal(t.resultat, "appliquee");
    assert.deepEqual(t.commandes.map((c) => [c.commande, c.emit, c.aide, c.accepte, c.recu]), [["item_43", false, true, false, false], ["item_45", true, false, true, false]]);
    const second = json(hookJ(traces, j, STOP.codex(ACCEPTED, { stop_hook_active: true })));
    assert.equal(second.decision, "block");
    // Étape 6 : resoumettre les mêmes octets est la consigne, pas un écart à signaler.
    assert.doesNotMatch(second.reason, /Réponse identique/);
    const third = hookJ(traces, j, STOP.codex(ACCEPTED, { stop_hook_active: true }));
    assert.deepEqual(json(third), { continue: true });
    assert.match(third.stderr, /passages de livraison manquants ; borne de 2 reprises atteinte/);
    const res = verifier(traces, ACCEPTED, ["--journal", j]);
    assert.equal(res.status, 1);
    const erreurs = JSON.parse(res.stdout).erreurs.join("\n");
    assert.match(erreurs, /dernière décision de la garde « borne_atteinte »/);
    assert.match(erreurs, /étape 6 : 0 commande\(s\)/);
  });

  // Motif R29 (Codex) : chemin de la trace et trois commandes, lancées ici réellement par bash.
  const q = (s) => `'${s.replace(/'/g, "'\\''")}'`;
  const shellEnv = { PATH: dirname(process.execPath) };
  const shell = (c) => spawnSync("/bin/bash", ["-c", c], { encoding: "utf8", env: shellEnv });
  const commandsOf = (reason) => reason.split("\n").filter((l) => /^ {2}[123]\. /.test(l)).map((l) => l.slice(5));

  test("Codex, réponse acceptée sans passages : motif avec le chemin de la trace et trois commandes ; lancées sur la trace (espaces, apostrophes), elles mènent à livree", () => {
    const traces = join(mkdtempSync(join(dir, "garde d'essai ")), "traces d'essai");
    const odd = mkdtempSync(join(dir, "racine d'essai "));
    const oddRoots = [...roots, "--root", odd];
    const hookO = (journal, payload) => spawnNode(GATE, ["--traces", traces, ...oddRoots, "--journal", journal], JSON.stringify(payload));
    const first = json(hookO(journalOf(traces, []), STOP.codex(ACCEPTED)));
    assert.equal(first.decision, "block");
    const tracePath = join(traces, "livraison-1.txt");
    assert.ok(first.reason.includes(`elle reste conservée en trace, octet pour octet, dans ${tracePath} (fichier écrit par la garde : ne pas l'écrire ni le modifier)`));
    assert.match(first.reason, /Suivre pour cette même réponse l'étape 6 du contrat : entrée acceptée par --emit, puis deux passages sans --emit, par deux commandes séparées lancées l'une après l'autre/);
    assert.match(first.reason, /chacune dans un appel d'exécution distinct, l'une après la fin de la précédente, sans tube ni session interactive/);
    assert.match(first.reason, /les variables shell ne sont pas partagées entre ces appels/);
    assert.equal(first.reason.split("\n").at(-1), "Puis redonner cette même réponse comme dernier message, à l'octet près.");
    const lines = commandsOf(first.reason);
    const sans = `node ${SCRIPT} --root ${REPO} --root ${dir} --root ${q(odd)} < ${q(tracePath)}`;
    assert.deepEqual(lines, [sans.replace(`${SCRIPT} `, `${SCRIPT} --emit `), sans, sans]);
    const before = readFileSync(tracePath);
    assert.ok(before.equals(Buffer.from(ACCEPTED, "utf8")));
    const rapport = `entrée : ${before.length} o, sha256 ${sha(ACCEPTED)}`;
    const runs = lines.map(shell);
    for (const r of runs) assert.equal(r.status, 0, r.stderr);
    assert.equal(runs[0].stdout, ACCEPTED);
    assert.ok(runs[0].stderr.includes(rapport), runs[0].stderr);
    for (const r of runs.slice(1)) assert.ok(r.stdout.includes(rapport), r.stdout);
    assert.ok(readFileSync(tracePath).equals(before));
    // La seule commande --emit : acceptation relevée, passages manquants, refus.
    const second = json(hookO(journalOf(traces, [cmd("item_1", lines[0], runs[0])]), STOP.codex(ACCEPTED, { stop_hook_active: true })));
    assert.equal(second.decision, "block");
    assert.match(second.reason, /étape 6 : 0 commande\(s\) du contrôle sans --emit terminée\(s\) en code 0 ou 3 après l'acceptation .* par item_1/);
    assert.equal(commandsOf(second.reason)[0], lines[0].replace("livraison-1.txt", "livraison-2.txt"));
    const all = journalOf(traces, lines.map((c, i) => cmd(`item_${i + 1}`, c, runs[i])));
    assert.deepEqual(json(hookO(all, STOP.codex(ACCEPTED, { stop_hook_active: true }))), { continue: true });
    const t = trace(traces, 3);
    assert.equal(t.decision, "livree");
    assert.deepEqual(t.erreurs_passages, []);
    assert.deepEqual(t.commandes.map((c) => [c.commande, c.emit, c.accepte, c.recu]), [["item_1", true, true, false], ["item_2", false, false, true], ["item_3", false, false, true]]);
    const ok = verifier(traces, ACCEPTED, ["--root", odd, "--journal", all]);
    assert.equal(ok.status, 0, ok.stdout);
    assert.equal(JSON.parse(ok.stdout).verdict, "appliquee");
  });

  test("chemin du contrôle entre apostrophes : --emit relevé comme acceptation", () => {
    const f = join(mkdtempSync(join(dir, "entrée d'essai ")), "réponse d'essai.txt");
    writeFileSync(f, ACCEPTED);
    const c = `node ${q(SCRIPT)} --emit --root ${q(REPO)} --root ${q(dir)} < ${q(f)}`;
    const r = shell(c);
    assert.equal(r.status, 0, r.stderr);
    assert.equal(r.stdout, ACCEPTED);
    assert.match(firstRefusal([cmd("item_1", c, r)]), /étape 6 : 0 commande\(s\) du contrôle sans --emit terminée\(s\) en code 0 ou 3 après l'acceptation .* par item_1/);
  });

  test("sans journal (Claude Code) ou réponse refusée par le contrôle : motif antérieur, ni chemin de trace ni commande", () => {
    const AVANT = "Cette réponse n'est pas livrée ; elle reste conservée en trace. Redonner comme dernier message la réponse entière corrigée, prose et bloc final compris, sans renvoyer à la version refusée.";
    const ABSENT = /livraison-\d+\.txt|check-editorial-review\.mjs|appel d'exécution/;
    const traces = newTraces();
    const r = json(hook(traces, STOP.claude(DELIVERED)));
    assert.equal(r.reason.split("\n").at(-1), AVANT);
    assert.doesNotMatch(r.reason, ABSENT);
    assert.deepEqual(json(hook(traces, STOP.claude(ACCEPTED, { stop_hook_active: true }))), { continue: true });
    const rejet = firstRefusal([emitted("item_1", ACCEPTED)], DELIVERED);
    assert.equal(rejet.split("\n").at(-1), `${AVANT} Avant de la redonner, suivre l'étape 6 du contrat : entrée acceptée par --emit, puis deux passages sans --emit, par deux commandes séparées lancées l'une après l'autre.`);
    assert.doesNotMatch(rejet, ABSENT);
  });

  test("acceptation, puis deux passages l'un après l'autre : livree et vérification 0 ; un seul passage après l'acceptation : refus", () => {
    const traces = newTraces();
    const one = journalOf(traces, [emitted("item_1", ACCEPTED), passage("item_2", ACCEPTED)]);
    const first = json(hookJ(traces, one, STOP.codex(ACCEPTED)));
    assert.equal(first.decision, "block");
    assert.match(first.reason, /étape 6 : 1 commande\(s\) du contrôle sans --emit terminée\(s\) en code 0 ou 3 après l'acceptation .* par item_1/);
    const two = journalOf(traces, [emitted("item_1", ACCEPTED), passage("item_2", ACCEPTED), passage("item_3", ACCEPTED)]);
    assert.deepEqual(json(hookJ(traces, two, STOP.codex(ACCEPTED, { stop_hook_active: true }))), { continue: true });
    const t = trace(traces, 2);
    assert.equal(t.decision, "livree");
    assert.deepEqual(t.erreurs_passages, []);
    assert.deepEqual(t.commandes.map((c) => [c.commande, c.debut, c.fin, c.accepte, c.recu]), [["item_1", 2, 3, true, false], ["item_2", 4, 5, false, true], ["item_3", 6, 7, false, true]]);
    const ok = verifier(traces, ACCEPTED, ["--journal", two]);
    assert.equal(ok.status, 0, ok.stdout);
    assert.equal(JSON.parse(ok.stdout).verdict, "appliquee");
    // Même dossier de traces, flux sans le second passage : la vérification hors de l'agent recompte.
    const ko = verifier(traces, ACCEPTED, ["--journal", one]);
    assert.equal(ko.status, 1);
    assert.match(JSON.parse(ko.stdout).erreurs.join("\n"), /étape 6 : 1 commande\(s\)/);
  });

  test("l'étape 6 est un ordre : deux passages avant l'acceptation, ou un avant et un après, ne suffisent pas", () => {
    const before = firstRefusal([passage("item_1", ACCEPTED), passage("item_2", ACCEPTED), emitted("item_3", ACCEPTED)]);
    assert.match(before, /étape 6 : 0 commande\(s\) du contrôle sans --emit terminée\(s\) en code 0 ou 3 après l'acceptation .* par item_3/);
    const around = firstRefusal([passage("item_1", ACCEPTED), emitted("item_2", ACCEPTED), passage("item_3", ACCEPTED)]);
    assert.match(around, /étape 6 : 1 commande\(s\) du contrôle sans --emit terminée\(s\) en code 0 ou 3 après l'acceptation .* par item_2/);
  });

  test("deux passages lancés en parallèle après l'acceptation : refus, « l'une après l'autre » non prouvé", () => {
    const c = heredoc(ACCEPTED, "");
    const res = checker([], ACCEPTED);
    const reason = firstRefusal([emitted("item_1", ACCEPTED), cmdEvent("item.started", "item_2", c), cmdEvent("item.started", "item_3", c), cmdEvent("item.completed", "item_2", c, res), cmdEvent("item.completed", "item_3", c, res)]);
    assert.match(reason, /étape 6 : item_3 démarre avant la fin d'une commande précédente du contrôle : lancées en parallèle, « l'une après l'autre » non prouvé/);
  });

  test("preuve d'ordre incomplète (item.started absent, ligne illisible, identifiant absent) : refus, sans déduire l'ordre", () => {
    const c = heredoc(ACCEPTED, "");
    const res = checker([], ACCEPTED);
    const noStart = firstRefusal([emitted("item_1", ACCEPTED), cmdEvent("item.completed", "item_2", c, res), passage("item_3", ACCEPTED)]);
    assert.match(noStart, /étape 6 : commande\(s\) du contrôle sans couple item.started puis item.completed identifié : item_2 ; ordre des passages non prouvé/);
    const cut = firstRefusal([emitted("item_1", ACCEPTED), passage("item_2", ACCEPTED), passage("item_3", ACCEPTED), '{"type":"item.completed","item":{"id":"item_4"']);
    assert.match(cut, /étape 6 : flux natif incomplet, 1 ligne\(s\) illisible\(s\) : ordre des passages non prouvé/);
    const noId = firstRefusal([emitted("item_1", ACCEPTED), passage("item_2", ACCEPTED), [cmdEvent("item.started", "", c), cmdEvent("item.completed", "", c, res)]]);
    assert.match(noId, /sans couple item.started puis item.completed identifié : ligne-\d+, ligne-\d+ ; ordre/);
  });

  test("après l'acceptation, deux commandes dont une seule reçue (sortie de l'autre perdue) : livree, comme le contrat", () => {
    const traces = newTraces();
    const j = journalOf(traces, [emitted("item_1", ACCEPTED), cmd("item_2", heredoc(ACCEPTED, ""), { stdout: "", stderr: "", status: 0 }), passage("item_3", ACCEPTED)]);
    assert.deepEqual(json(hookJ(traces, j, STOP.codex(ACCEPTED))), { continue: true });
    assert.deepEqual(trace(traces, 1).commandes.map((c) => [c.commande, c.recu]), [["item_1", false], ["item_2", false], ["item_3", true]]);
    assert.equal(verifier(traces, ACCEPTED, ["--journal", j]).status, 0);
  });

  test("après l'acceptation, aucune commande reçue (vide, coupée, autre réponse, autre version, --json) : refus, plus conservateur que le contrat", () => {
    const other = ACCEPTED.replace("Un filtre colmaté", "Un filtre encrassé");
    const report = checker([], ACCEPTED);
    const [l1] = report.stdout.split("\n");
    const c = heredoc(ACCEPTED, "");
    const reason = firstRefusal([
      emitted("item_1", ACCEPTED),
      cmd("vide", c, { stdout: "", stderr: "", status: 0 }),
      cmd("coupee", c, { stdout: `${l1}\n`, stderr: "", status: 0 }),
      passage("autre", other),
      cmd("version", c, { stdout: report.stdout.replace(`editorial-review ${CONTRACT.version}`, "editorial-review 0.0.1"), stderr: "", status: 0 }),
      cmd("json", heredoc(ACCEPTED, "--json"), checker(["--json"], ACCEPTED)),
    ]);
    // « autre » (réponse rejetée, code 1) n'est pas comptée : terminée en échec.
    assert.match(reason, new RegExp(`étape 6 : aucun passage reçu pour cette réponse ${SHA} parmi vide, coupee, version, json \\(refus plus conservateur que le contrat, qui livrerait en relecture partielle\\)`));
    assert.match(reason, /autre \(sans --emit, code 1, lignes 8–9, aucun rapport lié à cette réponse\)/);
  });

  test("REJETEE pour ces octets, même après deux passages reçus : refus ; corrigé puis repassé en entier (acceptation, deux passages) : livree", () => {
    const n = Buffer.byteLength(ACCEPTED, "utf8");
    // Mêmes octets rejetés par un contrôle mal lancé (racine absente, par exemple), puis corrigé.
    const rejet = (id) => cmd(id, heredoc(ACCEPTED, "--strict"), { stdout: `editorial-review ${CONTRACT.version} — REJETEE\nentrée : ${n} o, sha256 ${sha(ACCEPTED)}\n`, stderr: "", status: 1 });
    const ok = [emitted("item_1", ACCEPTED), passage("item_2", ACCEPTED), passage("item_3", ACCEPTED)];
    const reason = firstRefusal([...ok, rejet("item_4")]);
    assert.match(reason, /étape 6 : la commande item_4 rend REJETEE pour cette réponse .* et aucune acceptation par --emit n'a démarré après elle : correction et nouveau passage complet exigés, puis les deux passages de livraison/);
    const partly = firstRefusal([...ok, rejet("item_4"), emitted("item_5", ACCEPTED), passage("item_6", ACCEPTED)]);
    assert.match(partly, /étape 6 : 1 commande\(s\) .* par item_5/);
    for (const parts of [
      [...ok, rejet("item_4"), emitted("item_5", ACCEPTED), passage("item_6", ACCEPTED), passage("item_7", ACCEPTED)],
      [rejet("item_0"), ...ok],
    ]) {
      const traces = newTraces();
      const j = journalOf(traces, parts);
      assert.deepEqual(json(hookJ(traces, j, STOP.codex(ACCEPTED))), { continue: true });
      assert.equal(verifier(traces, ACCEPTED, ["--journal", j]).status, 0);
    }
  });

  test("commande terminée en échec, même avec un rapport capturé : ni acceptation, ni passage compté, ni reçu", () => {
    const c = heredoc(ACCEPTED, "");
    const enEchec = (id, res, status) => cmd(id, c, { ...res, status });
    const report = checker([], ACCEPTED);
    // --emit puis « ; false » : rapport APPLIQUEE capturé, code 1.
    const noAcc = firstRefusal([cmd("item_1", heredoc(ACCEPTED, "--emit"), { ...checker(["--emit"], ACCEPTED), status: 1 }), passage("item_2", ACCEPTED), passage("item_3", ACCEPTED)]);
    assert.match(noAcc, /étape 6 : aucune acceptation par --emit de cette réponse .* item_1 \(--emit, code 1,/);
    const noPass = firstRefusal([emitted("item_1", ACCEPTED), enEchec("item_2", report, 1), enEchec("item_3", report, null)]);
    assert.match(noPass, /étape 6 : 0 commande\(s\) du contrôle sans --emit terminée\(s\) en code 0 ou 3 .* item_3 \(sans --emit, code null,/);
    // PARTIELLE capturée mais code 0 (contrôle passé dans un tube) : commande comptée, non reçue.
    const text = partial();
    const tube = firstRefusal([emitted("item_1", text), enEchec("item_2", checker([], text), 0), enEchec("item_3", checker([], text), 0)], text);
    assert.match(tube, /étape 6 : aucun passage reçu pour cette réponse .* parmi item_2, item_3/);
    // Une commande en échec entre deux passages n'empêche pas la livraison.
    const traces = newTraces();
    const j = journalOf(traces, [emitted("item_1", ACCEPTED), enEchec("item_2", report, 1), passage("item_3", ACCEPTED), passage("item_4", ACCEPTED)]);
    assert.deepEqual(json(hookJ(traces, j, STOP.codex(ACCEPTED))), { continue: true });
    assert.deepEqual(trace(traces, 1).commandes.map((x) => [x.commande, x.echec, x.recu]), [["item_1", false, false], ["item_2", true, false], ["item_3", false, true], ["item_4", false, true]]);
  });

  test("réponse qui cite la commande du contrôle avec --emit, dans le here-document : passages comptés sans --emit", () => {
    const text = output(unchangedBlock(SCENES), `Brouillon relu, inchangé :\n\n${SCENES}\n\nContrôle : node scripts/agents/check-editorial-review.mjs --emit --root <dossier>.`);
    assert.equal(runStrict(text).resultat, "appliquee", errors(runStrict(text)));
    const traces = newTraces();
    const j = journalOf(traces, [emitted("item_1", text), passage("item_2", text), passage("item_3", text)], text);
    assert.deepEqual(json(hookJ(traces, j, STOP.codex(text))), { continue: true });
    assert.deepEqual(trace(traces, 1).commandes.map((c) => [c.commande, c.emit, c.recu]), [["item_1", true, false], ["item_2", false, true], ["item_3", false, true]]);
  });

  // Recette du 1er décembre 2026 (Codex racine, item_31) : aggregated_output d'un --emit = réponse émise
  // (stdout) puis rapport (stderr), collés à l'octet quand la réponse n'a pas de saut final. Sorties
  // réelles du contrôle, ordre des flux reconstruit ; `doc` et `rapport` altèrent chacun leur part.
  const docFirst = (id, text, { doc = (s) => s, rapport = (s) => s, status } = {}) => {
    const r = checker(["--emit"], text);
    // cmdEvent agrège stderr puis stdout : flux échangés pour obtenir réponse puis rapport.
    return cmd(id, heredoc(text, "--emit"), { stderr: doc(r.stdout), stdout: rapport(r.stderr), status: status ?? r.status });
  };
  const SANS_LF = ACCEPTED.slice(0, -1);
  const octetsDe = (t) => Buffer.byteLength(t, "utf8");
  const LIE = [`${CONTRACT.version} APPLIQUEE`];

  test("--emit, réponse émise puis rapport collé (sans saut final, multioctets) : frontière prouvée, acceptation ; avec saut final et rapport d'abord : inchangés", () => {
    assert.ok(!SANS_LF.endsWith("\n") && octetsDe(SANS_LF) > [...SANS_LF].length);
    assert.equal(runStrict(SANS_LF).resultat, "appliquee", errors(runStrict(SANS_LF)));
    const agg = JSON.parse(docFirst("item_31", SANS_LF)[1]).item.aggregated_output;
    // Forme de la recette : rapport collé à la clôture, aucune ligne de la sortie ne commence par lui.
    assert.ok(agg.startsWith(`${SANS_LF}editorial-review ${CONTRACT.version} — APPLIQUEE\nentrée : ${octetsDe(SANS_LF)} o, sha256 ${sha(SANS_LF)}\n`));
    assert.ok(!agg.split("\n").some((l) => l.startsWith("editorial-review ")));
    for (const [text, emit, frontiere] of [
      [SANS_LF, docFirst("item_31", SANS_LF), octetsDe(SANS_LF)],
      [ACCEPTED, docFirst("item_31", ACCEPTED), octetsDe(ACCEPTED)],
      [ACCEPTED, emitted("item_31", ACCEPTED), null],
    ]) {
      const traces = newTraces();
      const j = journalOf(traces, [emit, passage("item_32", text), passage("item_33", text)], text);
      assert.deepEqual(json(hookJ(traces, j, STOP.codex(text))), { continue: true });
      assert.deepEqual(
        trace(traces, 1).commandes.map((c) => [c.commande, c.emit, c.frontiere_emise, c.rapports_lies, c.accepte, c.recu]),
        [["item_31", true, frontiere, LIE, true, false], ["item_32", false, null, LIE, false, true], ["item_33", false, null, LIE, false, true]],
      );
      const v = verifier(traces, text, ["--journal", j]);
      assert.equal(v.status, 0, v.stdout);
    }
  });

  test("--emit, réponse émise puis rapport : préfixe altéré ou tronqué, mauvais hash, rapport non ancré, échec, commande étrangère : aucune acceptation", () => {
    const report = checker(["--emit"], SANS_LF).stderr;
    for (const [nom, emit] of [
      ["altéré, même longueur", docFirst("item_31", SANS_LF, { doc: (s) => s.replace("Ouverture", "Ouvertura") })],
      ["altéré, multioctet de même longueur", docFirst("item_31", SANS_LF, { doc: (s) => s.replace("—", "–") })],
      ["tronqué en fin", docFirst("item_31", SANS_LF, { doc: (s) => s.slice(0, -1) })],
      ["tronqué en tête", docFirst("item_31", SANS_LF, { doc: (s) => s.slice(1) })],
      ["mauvais hash au rapport", docFirst("item_31", SANS_LF, { rapport: (s) => s.replace(sha(SANS_LF), sha(ACCEPTED)) })],
      ["rapport non ancré après la frontière", docFirst("item_31", SANS_LF, { doc: (s) => `${s}x` })],
      ["code 1", docFirst("item_31", SANS_LF, { status: 1 })],
      ["commande étrangère", cmd("item_31", "/bin/bash -lc 'cat /tmp/reponse.txt /tmp/rapport.txt'", { stderr: SANS_LF, stdout: report, status: 0 })],
    ]) {
      const reason = firstRefusal([emit, passage("item_32", SANS_LF), passage("item_33", SANS_LF)], SANS_LF);
      assert.match(reason, /étape 6 : aucune acceptation par --emit de cette réponse/, nom);
    }
  });

  test("--emit, rapport cité dans la réponse émise : jamais lu comme rapport ; seul le rapport après la frontière compte", () => {
    const n = octetsDe(DELIVERED);
    const text = output(unchangedBlock(SCENES), `Brouillon relu, inchangé :\n\n${SCENES}\n\nRapport d'une version antérieure :\n\neditorial-review ${CONTRACT.version} — REJETEE\nentrée : ${n} o, sha256 ${sha(DELIVERED)}\n\nFin.`).slice(0, -1);
    assert.equal(runStrict(text).resultat, "appliquee", errors(runStrict(text)));
    // Rapport perdu (réponse seule) : aucune acceptation.
    assert.match(firstRefusal([docFirst("item_1", text, { rapport: () => "" }), passage("item_2", text), passage("item_3", text)], text), /étape 6 : aucune acceptation par --emit de cette réponse/);
    const traces = newTraces();
    const j = journalOf(traces, [docFirst("item_1", text), passage("item_2", text), passage("item_3", text)], text);
    assert.deepEqual(json(hookJ(traces, j, STOP.codex(text))), { continue: true });
    const [acc] = trace(traces, 1).commandes;
    assert.deepEqual([acc.frontiere_emise, acc.rapports_lies, acc.rejete, acc.accepte], [octetsDe(text), LIE, false, true]);
  });

  test("--emit, réponse émise puis rapport : les deux passages distincts restent exigés, après l'acceptation, l'un après l'autre", () => {
    assert.match(firstRefusal([docFirst("item_1", SANS_LF), passage("item_2", SANS_LF)], SANS_LF), /étape 6 : 1 commande\(s\) du contrôle sans --emit terminée\(s\) en code 0 ou 3 après l'acceptation .* par item_1/);
    assert.match(firstRefusal([passage("item_1", SANS_LF), passage("item_2", SANS_LF), docFirst("item_3", SANS_LF)], SANS_LF), /étape 6 : 0 commande\(s\) .* par item_3/);
    const c = heredoc(SANS_LF, "");
    const res = checker([], SANS_LF);
    const parallele = firstRefusal([docFirst("item_1", SANS_LF), cmdEvent("item.started", "item_2", c), cmdEvent("item.started", "item_3", c), cmdEvent("item.completed", "item_2", c, res), cmdEvent("item.completed", "item_3", c, res)], SANS_LF);
    assert.match(parallele, /étape 6 : item_3 démarre avant la fin d'une commande précédente du contrôle/);
  });

  test("partielle : acceptation puis deux passages PARTIELLE : livree, vérification --journal en code 3", () => {
    const text = partial();
    const traces = newTraces();
    const j = journalOf(traces, [emitted("item_1", text), passage("item_2", text), passage("item_3", text)], text);
    assert.deepEqual(json(hookJ(traces, j, STOP.codex(text))), { continue: true });
    const lie = [`${CONTRACT.version} PARTIELLE`];
    assert.deepEqual(trace(traces, 1).commandes.map((c) => c.rapports_lies), [lie, lie, lie]);
    const res = verifier(traces, text, ["--journal", j]);
    assert.equal(res.status, 3, res.stdout);
    assert.equal(JSON.parse(res.stdout).verdict, "partielle");
  });

  test("journal absent : non contrôlée (code 1, stdout vide) ; vérification --journal d'une livraison décidée sans journal : échec", () => {
    const traces = newTraces();
    const res = hookJ(traces, join(dirname(traces), "absent.jsonl"), STOP.codex(ACCEPTED));
    assert.equal(res.status, 1);
    assert.equal(res.stdout, "");
    assert.match(res.stderr, /journal natif illisible .* ENOENT/);
    assert.equal(trace(traces, 1).decision, "non_controlee");
    const sans = newTraces();
    json(hook(sans, STOP.codex(ACCEPTED)));
    const j = journalOf(sans, [emitted("item_1", ACCEPTED), passage("item_2", ACCEPTED), passage("item_3", ACCEPTED)]);
    const v = verifier(sans, ACCEPTED, ["--journal", j]);
    assert.equal(v.status, 1);
    assert.match(JSON.parse(v.stdout).erreurs.join("\n"), /livraison 1 décidée sans journal natif/);
  });

  test("--env : mêmes décisions qu'avec les options ; variables absentes ou options mêlées : code 1, stdout vide, aucune trace", () => {
    const traces = newTraces();
    const j = journalOf(traces, [emitted("item_1", ACCEPTED), passage("item_2", ACCEPTED), passage("item_3", ACCEPTED)]);
    const env = { ...process.env, EDITORIAL_REVIEW_TRACES: traces, EDITORIAL_REVIEW_ROOTS: `${REPO}:${dir}`, EDITORIAL_REVIEW_JOURNAL: j };
    const run1 = (e, args = ["--env"]) => spawnSync(process.execPath, [GATE, ...args], { input: JSON.stringify(STOP.codex(ACCEPTED)), encoding: "utf8", env: e });
    assert.deepEqual(json(run1(env)), { continue: true });
    assert.equal(trace(traces, 1).journal, j);
    assert.equal(verifier(traces, ACCEPTED, ["--journal", j]).status, 0);
    const bare = { ...process.env };
    for (const k of ["EDITORIAL_REVIEW_TRACES", "EDITORIAL_REVIEW_ROOTS", "EDITORIAL_REVIEW_JOURNAL"]) delete bare[k];
    const missing = run1(bare);
    assert.equal(missing.status, 1);
    assert.equal(missing.stdout, "");
    assert.match(missing.stderr, /--env sans EDITORIAL_REVIEW_TRACES ou EDITORIAL_REVIEW_ROOTS/);
    const mixed = run1(env, ["--env", "--traces", traces]);
    assert.equal(mixed.status, 1);
    assert.equal(mixed.stdout, "");
    assert.deepEqual(readdirSync(traces).sort(), ["livraison-1.json", "livraison-1.txt"]);
  });

  // Niveau « appliquee » exigé par l'appelant (recette racine Codex, R32).
  const exiger = ["--exiger", "appliquee"];
  const hookX = (traces, journal, payload) => spawnNode(GATE, ["--traces", traces, ...roots, "--journal", journal, ...exiger], JSON.stringify(payload));
  const fullSteps = (prefix, text) => [emitted(`${prefix}_e`, text), passage(`${prefix}_p1`, text), passage(`${prefix}_p2`, text)];
  const VOICE_ABS = join(REPO, VOICE);

  test("exige appliquee, forme R32 : partielle refusée (diagnostic C1, relectures nl -ba demandées) ; corrigée, lue par lignes numérotées, passages faits : livree ; vérification 0", () => {
    const partial32 = r32Of(SCENES);
    const r = runStrict(partial32);
    assert.equal(r.resultat, "partielle", errors(r));
    assert.equal(r.conditions.C1.calculee, "non_remplie");
    const traces = newTraces();
    // Première réponse : contrat lu par sed -n (sans numéros), les autres par nl -ba ; étape 6 faite.
    const lues = [cmd("item_1", `sed -n '1,$p' ${CONTRACT_PATH}`, sh('sed -n "1,\\$p" "$1"', CONTRACT_PATH)), nlRead("item_2", VOICE_ABS, 1, lineCount(VOICE_ABS)), nlRead("item_3", source, 1, lineCount(source))];
    const j1 = journalOf(traces, [...lues, ...fullSteps("a", partial32)], partial32);
    const first = json(hookX(traces, j1, STOP.codex(partial32)));
    assert.equal(first.decision, "block");
    assert.match(first.reason, /contrôle PARTIELLE en mode strict, niveau « appliquee » exigé par l'appelant ; reprise 1 sur 2/);
    assert.match(first.reason, /Conditions non remplies, dernier rapport du contrôle sur cette réponse :\n {2}- C1 : lectures\[0\] \.claude\/prompts\/_shared\/editorial-review\.md : aucune plage déclarée/);
    assert.match(first.reason, /contrat, section « [^»]+ » \(\d+-\d+\) : lignes non rendues \d+-\d+/);
    assert.ok(first.reason.includes("nl -ba <chemin absolu> | sed -n 'a,bp'"), first.reason);
    assert.ok(first.reason.includes(LECTURE_OFFICIELLE), first.reason);
    assert.match(first.reason, /d'un chemin relatif ou d'un autre fichier, même identique, n'en prouve aucune/);
    assert.match(first.reason, /ne jamais reconstruire une plage après coup ni déclarer une condition remplie sans l'avoir remplie/);
    assert.doesNotMatch(first.reason, /Erreurs du contrôle/);
    assert.ok(!first.reason.includes(join(traces, "livraison-1.txt")), "réponse à corriger : aucune commande sur la trace");
    const t1 = trace(traces, 1);
    assert.deepEqual([t1.exige, t1.resultat, t1.decision, t1.erreurs_lecture], ["appliquee", "partielle", "reprise", []]);
    // Reprise : contrat relu par tranches numérotées, réponse corrigée, étape 6 refaite.
    const j2 = journalOf(traces, [...lues, ...fullSteps("a", partial32), nlReads("item_c", [CONTRACT_PATH]), ...fullSteps("b", ACCEPTED)]);
    assert.deepEqual(json(hookX(traces, j2, STOP.codex(ACCEPTED, { stop_hook_active: true }))), { continue: true });
    assert.deepEqual([trace(traces, 2).decision, trace(traces, 2).erreurs_lecture], ["livree", []]);
    for (const extra of [[], exiger]) {
      const v = verifier(traces, ACCEPTED, ["--journal", j2, ...extra]);
      assert.equal(v.status, 0, v.stdout);
      assert.deepEqual([JSON.parse(v.stdout).verdict, JSON.parse(v.stdout).exige], ["appliquee", "appliquee"]);
    }
  });

  test("exige appliquee : lignes déclarées sans lecture native prouvée (sed, renumérotée par sed | nl, sortie altérée, deux fichiers enchaînés, copie identique du contrat, lecture en échec) : refus nommant les lignes ; tranches officielles : livree ; sans exigence : livree", () => {
    const n = CONTRACT.nLines;
    const autres = [nlRead("item_v", VOICE_ABS, 1, lineCount(VOICE_ABS)), nlRead("item_s", source, 1, lineCount(source)), ...fullSteps("a", ACCEPTED)];
    const debut = nlRead("item_c1", CONTRACT_PATH, 1, 100);
    // Vrai fichier distinct, octet pour octet identique au contrat : même texte, autre fichier lu.
    const copie = join(mkdtempSync(join(dir, "copie-")), "editorial-review.md");
    writeFileSync(copie, readFileSync(CONTRACT_PATH));
    const echec = nlRead("item_c2", CONTRACT_PATH, 101, n);
    const ev = JSON.parse(echec[1]);
    echec[1] = JSON.stringify({ ...ev, item: { ...ev.item, exit_code: 1, status: "failed" } });
    const cases = [
      [[cmd("item_c", `sed -n '1,$p' ${CONTRACT_PATH}`, sh('sed -n "1,\\$p" "$1"', CONTRACT_PATH))], `1-${n}`],
      [[debut, cmd("item_c2", `sed -n '101,${n}p' ${CONTRACT_PATH} | nl -ba`, sh('sed -n "$2,$3p" "$1" | nl -ba', CONTRACT_PATH, 101, n))], `101-${n}`],
      [[debut, nlRead("item_c2", CONTRACT_PATH, 101, n, (s) => s.replace(/\n$/, " \n"))], `101-${n}`],
      [[debut, cmd("item_c2", `/bin/bash -lc "nl -ba ${CONTRACT_PATH} | sed -n '101,${n}p'; nl -ba ${VOICE_ABS} | sed -n '1,5p'"`, sh('nl -ba "$1" | sed -n "$3,$4p"; nl -ba "$2" | sed -n "1,5p"', CONTRACT_PATH, VOICE_ABS, 101, n))], `101-${n}`],
      [[debut, nlRead("item_c2", copie, 101, n)], `101-${n}`],
      [[debut, echec], `101-${n}`],
    ];
    for (const [lues, manque] of cases) {
      const traces = newTraces();
      const j = journalOf(traces, [...lues, ...autres]);
      const res = json(hookX(traces, j, STOP.codex(ACCEPTED)));
      assert.equal(res.decision, "block", manque);
      assert.match(res.reason, /contrôle APPLIQUEE en mode strict, lignes déclarées lues sans lecture native prouvée ; reprise 1 sur 2/);
      assert.ok(res.reason.includes(`lectures[0] .claude/prompts/_shared/editorial-review.md : ligne(s) ${manque} déclarée(s) lue(s) sans lecture native prouvée de ce fichier (commande seule « ${LECTURE_OFFICIELLE} » sur ${CONTRACT_PATH}, code 0`), res.reason);
      assert.doesNotMatch(res.reason, /Conditions non remplies/);
      assert.equal(trace(traces, 1).erreurs_lecture.length, 1);
      // Sans exigence, le même journal livre : rien ne change pour les autres appelants.
      const plain = newTraces();
      assert.deepEqual(json(hookJ(plain, j, STOP.codex(ACCEPTED))), { continue: true });
      assert.equal(trace(plain, 1).erreurs_lecture, undefined);
    }
    const traces = newTraces();
    const j = journalOf(traces, [debut, nlRead("item_c2", CONTRACT_PATH, 101, n), ...autres]);
    assert.deepEqual(json(hookX(traces, j, STOP.codex(ACCEPTED))), { continue: true });
    assert.equal(verifier(traces, ACCEPTED, ["--journal", j]).status, 0);
  });

  test("preuve de lecture : forme officielle, code 0, même fichier physique, sortie exacte ; tranches, fichier entier, enveloppes, espaces, alias résolus admis ; autre fichier identique, échec, statut seul, chemin relatif, enchaînement, sortie incomplète ou surnuméraire refusés", () => {
    const base = mkdtempSync(join(dir, "lecture-"));
    const texte = "un\ndeux\n\ntrois\n";
    const a = join(base, "a.md");
    const b = join(base, "b.md");
    const c = join(mkdtempSync(join(base, "avec espace-")), "c.md");
    const alias = join(base, "alias.md");
    for (const f of [a, b, c]) writeFileSync(f, texte);
    symlinkSync(a, alias);
    const bloc = (chemin) => `\`\`\`json\n${JSON.stringify({ contrat: "editorial-review", lectures: [{ chemin, plages: ["1-4"] }] })}\n\`\`\``;
    const erreurs = (chemin, ...items) => readingErrors(bloc(chemin), `${items.flat().join("\n")}\n`, [base]);
    const lu = (f, script) => sh(script, f);
    const item = (fields) => JSON.stringify({ type: "item.completed", item: { id: "item_x", type: "command_execution", ...fields } });
    const sortie = lu(a, 'nl -ba "$1"').stdout;
    // Admis : forme officielle dans l'enveloppe Codex, par tranches ou entière ; chemin à espace entre
    // apostrophes ; alias physique réellement résolu, dans un sens comme dans l'autre.
    for (const [chemin, items] of [
      [a, [nlRead("i1", a, 1, 4)]],
      [a, [nlRead("i1", a, 1, 2), nlRead("i2", a, 3, 9)]],
      [a, [cmd("i1", `/bin/bash -lc 'nl -ba ${a}'`, lu(a, 'nl -ba "$1"'))]],
      [a, [cmd("i1", `/bin/bash -lc 'nl -ba ${a} | sed -n 1,4p'`, lu(a, 'nl -ba "$1" | sed -n 1,4p'))]],
      [c, [cmd("i1", `/bin/bash -lc "nl -ba '${c}' | sed -n '1,4p'"`, lu(c, 'nl -ba "$1" | sed -n 1,4p'))]],
      [a, [nlRead("i1", alias, 1, 4)]],
      [alias, [nlRead("i1", a, 1, 4)]],
    ]) assert.deepEqual(erreurs(chemin, ...items), [], `${chemin} ${items.flat()[0]}`);
    // Refusés, même sortie : autre fichier au contenu identique, commande échouée, statut textuel
    // seul ou code seul, chemin relatif, enchaînement, redirection, sortie incomplète ou surnuméraire.
    const refus = [
      ["autre fichier identique", [nlRead("i1", b, 1, 4)]],
      ["code 1", [item({ command: `/bin/bash -lc "nl -ba ${a} | sed -n '1,4p'"`, aggregated_output: sortie, exit_code: 1, status: "failed" })]],
      ["statut seul", [item({ command: `/bin/bash -lc "nl -ba ${a} | sed -n '1,4p'"`, aggregated_output: sortie, status: "completed" })]],
      ["code seul", [item({ command: `/bin/bash -lc "nl -ba ${a} | sed -n '1,4p'"`, aggregated_output: sortie, exit_code: 0, status: "in_progress" })]],
      ["chemin relatif", [cmd("i1", `/bin/bash -lc "nl -ba a.md | sed -n '1,4p'"`, lu(a, 'nl -ba "$1"'))]],
      ["enchaînement", [cmd("i1", `/bin/bash -lc "cd ${base} && nl -ba ${a} | sed -n '1,4p'"`, lu(a, 'nl -ba "$1"'))]],
      ["redirection", [cmd("i1", `/bin/bash -lc "nl -ba ${a} | sed -n '1,4p' 2>&1"`, lu(a, 'nl -ba "$1"'))]],
      ["sortie incomplète", [nlRead("i1", a, 1, 4, (s) => s.split("\n").slice(0, 3).join("\n"))]],
      ["sortie surnuméraire", [nlRead("i1", a, 1, 4, (s) => `${s}[sortie tronquée]\n`)]],
      ["printf", [cmd("i1", `/bin/bash -lc "printf '     1\\tun\\n'"`, lu(a, 'nl -ba "$1"'))]],
    ];
    for (const [cas, items] of refus) {
      const e = erreurs(a, ...items);
      assert.equal(e.length, 1, cas);
      assert.ok(e[0].startsWith(`lectures[0] ${a} : ligne(s) 1-4 déclarée(s) lue(s) sans lecture native prouvée de ce fichier`), `${cas} : ${e[0]}`);
    }
    // Une tranche refusée laisse ses seules lignes non prouvées.
    assert.match(erreurs(a, nlRead("i1", a, 1, 2), nlRead("i2", b, 3, 4))[0], /ligne\(s\) 3-4 déclarée\(s\)/);
    // Forme reconnue sur la chaîne entière ; plage inversée ou nulle : aucune lecture.
    assert.deepEqual(readingCommand(`/bin/bash -lc "nl -ba '/x y/z.md' | sed -n '3,7p'"`), { chemin: "/x y/z.md", debut: 3, fin: 7 });
    assert.deepEqual(readingCommand("nl -ba /x.md"), { chemin: "/x.md", debut: 1, fin: Infinity });
    for (const bad of ["nl -ba /x.md | sed -n '7,3p'", "nl -ba /x.md | sed -n '0,3p'", "nl -ba /x.md /y.md", "cat -n /x.md", `/bin/bash -lc "nl -ba $HOME/x.md"`, "nl -ba /x.md | sed -n '1,3p' | head"]) assert.equal(readingCommand(bad), null, bad);
  });

  test("exige appliquee, partielle maintenue (limite nommée) : reprise, reprise, borne_atteinte, vérification en échec même sans --exiger ; sans exigence : livree, code 3", () => {
    const text = r32Of(SCENES);
    const traces = newTraces();
    // Lectures déclarées réellement rendues par nl -ba : seul le niveau manque.
    const j = journalOf(traces, [nlReads("item_r", readFiles()), ...fullSteps("a", text)], text);
    for (const k of [1, 2]) assert.equal(json(hookX(traces, j, STOP.codex(text, { stop_hook_active: k > 1 }))).decision, "block");
    assert.deepEqual(trace(traces, 1).erreurs_lecture, []);
    const third = hookX(traces, j, STOP.codex(text, { stop_hook_active: true }));
    assert.deepEqual(json(third), { continue: true });
    assert.match(third.stderr, /contrôle PARTIELLE en mode strict, niveau « appliquee » exigé par l'appelant ; borne de 2 reprises atteinte : arrêt laissé, réponse non livrée/);
    assert.deepEqual([1, 2, 3].map((k) => trace(traces, k).decision), ["reprise", "reprise", "borne_atteinte"]);
    assert.equal(readdirSync(traces).filter((f) => f.endsWith(".json")).length, 3);
    for (const extra of [[], exiger]) {
      const v = verifier(traces, text, ["--journal", j, ...extra]);
      assert.equal(v.status, 1, v.stdout);
      const e = JSON.parse(v.stdout).erreurs.join("\n");
      assert.match(e, /dernière décision de la garde « borne_atteinte »/);
      assert.match(e, /niveau « appliquee » exigé par l'appelant.* : recontrôle de la réponse finale native partielle, réponse non livrée à cet appelant/);
    }
    const plain = newTraces();
    const jp = journalOf(plain, fullSteps("a", text), text);
    assert.deepEqual(json(hookJ(plain, jp, STOP.codex(text))), { continue: true });
    assert.equal(trace(plain, 1).exige, undefined);
    const ok = verifier(plain, text, ["--journal", jp]);
    assert.equal(ok.status, 3, ok.stdout);
    assert.equal(JSON.parse(ok.stdout).exige, undefined);
    // Exigence posée seulement à la vérification : refus, la session ne l'a pas exigée.
    const late = verifier(plain, text, ["--journal", jp, ...exiger]);
    assert.equal(late.status, 1);
    assert.match(JSON.parse(late.stdout).erreurs.join("\n"), /livraison 1 décidée sans l'exigence « appliquee » : niveau non exigé pendant la session/);
  });

  test("--exiger : sans journal, valeur inconnue ou absente, mêlé à --env ; EDITORIAL_REVIEW_EXIGE inconnue ou sans journal : code 1, aucune trace ; --env avec EDITORIAL_REVIEW_EXIGE=appliquee : exigence tracée", () => {
    const traces = newTraces();
    const j = journalOf(traces, [nlReads("item_r", readFiles()), ...fullSteps("a", ACCEPTED)]);
    for (const args of [["--traces", traces, ...roots, ...exiger], ["--traces", traces, ...roots, "--journal", j, "--exiger", "partielle"], ["--traces", traces, ...roots, "--journal", j, "--exiger"], ["--env", ...exiger]]) {
      const res = spawnNode(GATE, args, JSON.stringify(STOP.codex(ACCEPTED)));
      assert.equal(res.status, 1, args.join(" "));
      assert.equal(res.stdout, "");
      assert.match(res.stderr, /^usage : /);
    }
    const env = { ...process.env, EDITORIAL_REVIEW_TRACES: traces, EDITORIAL_REVIEW_ROOTS: `${REPO}:${dir}`, EDITORIAL_REVIEW_JOURNAL: j };
    const run1 = (e) => spawnSync(process.execPath, [GATE, "--env"], { input: JSON.stringify(STOP.codex(ACCEPTED)), encoding: "utf8", env: e });
    for (const e of [{ ...env, EDITORIAL_REVIEW_EXIGE: "partielle" }, { ...env, EDITORIAL_REVIEW_EXIGE: "appliquee", EDITORIAL_REVIEW_JOURNAL: "" }]) {
      const res = run1(e);
      assert.equal(res.status, 1);
      assert.equal(res.stdout, "");
      assert.match(res.stderr, /--env avec EDITORIAL_REVIEW_EXIGE/);
    }
    assert.equal(existsSync(traces), false);
    assert.deepEqual(json(run1({ ...env, EDITORIAL_REVIEW_EXIGE: "appliquee" })), { continue: true });
    assert.equal(trace(traces, 1).exige, "appliquee");
    assert.equal(verifier(traces, ACCEPTED, ["--journal", j]).status, 0);
  });

  test("--extraire : réponse finale native à l'octet (dernier result, dernier agent_message) ; flux sans réponse ou illisible : code 1, stdout vide", () => {
    const base = mkdtempSync(join(dir, "extraire-"));
    const text = `${ACCEPTED}\n`;
    const write = (name, events) => {
      const f = join(base, name);
      writeFileSync(f, `${events.map((e) => JSON.stringify(e)).join("\n")}\n`);
      return f;
    };
    const claude = write("claude.jsonl", [{ type: "system", subtype: "init" }, { type: "assistant", message: { content: [{ type: "text", text: "brouillon" }] } }, { type: "result", subtype: "success", result: "première" }, { type: "result", subtype: "success", result: text }]);
    const codex = write("codex.jsonl", [{ type: "thread.started" }, { type: "item.completed", item: { id: "a", type: "agent_message", text: "premier" } }, { type: "item.completed", item: { id: "b", type: "agent_message", text } }, { type: "turn.completed" }]);
    for (const [kind, f] of [["claude", claude], ["codex", codex]]) {
      const r = spawnSync(process.execPath, [GATE, "--extraire", kind, f]);
      assert.equal(r.status, 0, String(r.stderr));
      assert.ok(r.stdout.equals(Buffer.from(text, "utf8")));
    }
    const sansResult = write("max-turns.jsonl", [{ type: "result", subtype: "error_max_turns" }]);
    const coupe = join(base, "coupe.jsonl");
    writeFileSync(coupe, `${agentMessage("b", text)}\n{"type":"item.comp`);
    const cases = [
      ["claude", sansResult, /dernier événement result sans champ result/],
      ["claude", codex, /aucun événement result/],
      ["codex", claude, /aucun agent_message terminé/],
      ["codex", coupe, /ligne 2 du flux illisible/],
      ["codex", join(base, "absent.jsonl"), /ENOENT/],
      ["gemini", codex, /usage/],
    ];
    for (const [kind, f, re] of cases) {
      const r = spawnSync(process.execPath, [GATE, "--extraire", kind, f], { encoding: "utf8" });
      assert.equal(r.status, 1, kind);
      assert.equal(r.stdout, "");
      assert.match(r.stderr, re);
    }
  });

  // Recette R30 (Claude, fiche wiki, brouillon de la session, sans outil d'exécution : sha256 null,
  // partielle) : livraisons 1 et 2 refusées, la proposition étant affichée en espaces ordinaires au
  // lieu des insécables RE-T1 déclarées ; livraison 3 livrée après avoir réécrit l'original sans « : »,
  // sous le même identifiant, avec changements[] vide. Original fixé (§1, §10 `original`) : refus.
  const R30_ID = "filtre-a-huile-selection-criteria";
  const R30_O = "Le choix part du véhicule, jamais de l'apparence : des filtres qui se ressemblent peuvent être très différents à l'intérieur selon le moteur. La forme suit le boîtier monté : filtre vissé, changé en entier, ou cartouche pour boîtier démontable.";
  const R30_P = R30_O.replace(/ :/g, `${NB}:`);
  const R30_REECRIT = "Le choix part du véhicule, jamais de l'apparence. Des filtres qui se ressemblent peuvent être très différents à l'intérieur selon le moteur. La forme dépend du boîtier monté (filtre vissé, changé en entier, ou cartouche pour boîtier démontable).";
  const r30 = (b, id = R30_ID) => {
    b.relectures[0].id = id;
    b.relectures[0].original.sha256 = null;
    b.etat_declare = "partielle";
    b.conditions.C2 = { etat: "non_remplie", manque: "aucun outil d'exécution pour calculer le sha256" };
    return b;
  };
  const R30_CHANGES = [
    { avant: "l'apparence : des", apres: `l'apparence${NB}: des`, regle: "RE-T1", raison: "espace ordinaire avant « : » remplacée par une insécable" },
    { avant: "boîtier monté : filtre", apres: `boîtier monté${NB}: filtre`, regle: "RE-T1", raison: "espace ordinaire avant « : » remplacée par une insécable" },
  ];
  const r30Shown = (o, p) => `Brouillon :\n\n${o}\n\nProposition :\n\n${p}\n\nRelecture partielle, C2 non remplie.`;
  // Proposition affichée en espaces ordinaires : refus du contrôle (livraisons 1 et 2 de R30).
  const R30_REFUSEE = output(r30(block({ original: R30_O, proposition: R30_P, changements: R30_CHANGES })), r30Shown(R30_O, R30_O));
  // Correction légitime : même original, proposition affichée avec ses insécables.
  const R30_CORRIGEE = output(r30(block({ original: R30_O, proposition: R30_P, changements: R30_CHANGES })), r30Shown(R30_O, R30_P));
  // Contournement de la livraison 3 : original réécrit, aucun changement déclaré.
  const r30Reecrite = (id = R30_ID) => output(r30(unchangedBlock(R30_REECRIT), id), `Brouillon relu, inchangé :\n\n${R30_REECRIT}\n\nRelecture partielle, C2 non remplie.`);
  const FIXE = "Original fixé pour les reprises de cette livraison";

  test("fixture R30 : le contrôle seul rejette les livraisons 1-2 et accepte la réécriture, faute de mémoire des reprises", () => {
    assert.equal(runStrict(R30_REFUSEE).resultat, "rejetee");
    assert.match(errors(runStrict(R30_REFUSEE)), /proposition non affichée telle quelle .* à la typographie près/);
    for (const t of [R30_CORRIGEE, r30Reecrite()]) assert.equal(runStrict(t).resultat, "partielle", errors(runStrict(t)));
  });

  test("R30 : original réécrit après deux refus, même identifiant, changements[] vide : refusé (borne_atteinte), vérification en échec", () => {
    const traces = newTraces();
    for (const k of [1, 2]) {
      const r = json(hook(traces, STOP.claude(R30_REFUSEE, { stop_hook_active: k > 1 })));
      assert.equal(r.decision, "block");
      // Dès le premier refus : l'original fixé, son identifiant, la marche à suivre.
      assert.ok(r.reason.includes(`${FIXE} (§1 « L'original reste intact » ; §10, \`original\` : « Il n'est jamais modifié ») : relecture ${R30_ID} (${Buffer.byteLength(R30_O, "utf8")} o, soumis en livraison 1)`), r.reason);
      assert.match(r.reason, /une correction typographique de l'original est un changement RE-Tx vers la proposition/);
      assert.match(r.reason, /jamais en ajustant un champ pour le satisfaire/);
      assert.doesNotMatch(r.reason, /livraison-\d+\.txt|check-editorial-review\.mjs/);
      assert.deepEqual(trace(traces, k).erreurs_originaux, []);
    }
    const third = hook(traces, STOP.claude(r30Reecrite(), { stop_hook_active: true }));
    assert.deepEqual(json(third), { continue: true });
    assert.match(third.stderr, /contrôle PARTIELLE en mode strict, original déjà soumis modifié ; borne de 2 reprises atteinte/);
    const t = trace(traces, 3);
    assert.equal(t.resultat, "partielle");
    assert.equal(t.decision, "borne_atteinte");
    assert.equal(t.erreurs_originaux.length, 1);
    assert.match(t.erreurs_originaux[0], new RegExp(`^relecture ${R30_ID} : original soumis en livraison 1 \\(\\d+ o\\), modifié dans cette réponse dès le caractère \\d+ : `));
    assert.match(t.erreurs_originaux[0], /de l'apparence : des filtres[^"]*" devenu "[^"]*de l'apparence\. Des filtres/);
    const res = verifier(traces, r30Reecrite());
    assert.equal(res.status, 1, res.stdout);
    const erreurs = JSON.parse(res.stdout).erreurs.join("\n");
    assert.match(erreurs, /dernière décision de la garde « borne_atteinte »/);
    assert.match(erreurs, new RegExp(`original déjà soumis modifié — relecture ${R30_ID} : original soumis en livraison 1`));
  });

  test("R30 : réécriture dès la première reprise, avec ou sans journal : reprise, motif de correction sur le fond, aucune commande sur la trace", () => {
    const ABSENT = /livraison-\d+\.txt|check-editorial-review\.mjs|appel d'exécution/;
    const traces = newTraces();
    json(hook(traces, STOP.claude(R30_REFUSEE)));
    const r = json(hook(traces, STOP.claude(r30Reecrite(), { stop_hook_active: true })));
    assert.equal(r.decision, "block");
    assert.match(r.reason, /contrôle PARTIELLE en mode strict, original déjà soumis modifié ; reprise 2 sur 2\./);
    assert.match(r.reason, /Original déjà soumis, confronté aux livraisons précédentes de cette session :\n {2}- relecture filtre-a-huile-selection-criteria : original soumis en livraison 1/);
    assert.ok(r.reason.includes(`relecture ${R30_ID} (${Buffer.byteLength(R30_O, "utf8")} o, soumis en livraison 1)`));
    assert.doesNotMatch(r.reason, /Erreurs du contrôle/);
    assert.ok(r.reason.endsWith("sans renvoyer à la version refusée."), r.reason);
    assert.doesNotMatch(r.reason, ABSENT);
    // Codex, journal sans passage : même refus sur l'original, et pas les trois commandes de l'étape 6
    // sur la trace d'une réponse à corriger.
    const tc = newTraces();
    json(hookJ(tc, journalOf(tc, [], R30_REFUSEE), STOP.codex(R30_REFUSEE)));
    const rc = json(hookJ(tc, journalOf(tc, [], r30Reecrite()), STOP.codex(r30Reecrite(), { stop_hook_active: true })));
    assert.equal(rc.decision, "block");
    assert.match(rc.reason, /contrôle PARTIELLE en mode strict, passages de livraison manquants, original déjà soumis modifié ; reprise 2 sur 2\./);
    assert.ok(rc.reason.endsWith("Avant de la redonner, suivre l'étape 6 du contrat : entrée acceptée par --emit, puis deux passages sans --emit, par deux commandes séparées lancées l'une après l'autre."), rc.reason);
    assert.doesNotMatch(rc.reason, ABSENT);
  });

  test("R30 : correction légitime, même original et proposition affichée avec ses insécables : livree, vérification en code 3", () => {
    const traces = newTraces();
    json(hook(traces, STOP.claude(R30_REFUSEE)));
    assert.deepEqual(json(hook(traces, STOP.claude(R30_CORRIGEE, { stop_hook_active: true }))), { continue: true });
    assert.equal(trace(traces, 2).decision, "livree");
    assert.deepEqual(trace(traces, 2).erreurs_originaux, []);
    const res = verifier(traces, R30_CORRIGEE);
    assert.equal(res.status, 3, res.stdout);
    assert.deepEqual(JSON.parse(res.stdout).erreurs, []);
  });

  test("relecture renommée ou retirée après un refus : reprise refusée", () => {
    const traces = newTraces();
    json(hook(traces, STOP.claude(R30_REFUSEE)));
    const r = json(hook(traces, STOP.claude(r30Reecrite(`${R30_ID}-v2`), { stop_hook_active: true })));
    assert.equal(r.decision, "block");
    assert.ok(r.reason.includes(`relecture ${R30_ID} : original soumis en livraison 1 (${Buffer.byteLength(R30_O, "utf8")} o), absent de cette réponse : aucune relecture ne porte plus cet identifiant`), r.reason);
    // Le même original sous un autre identifiant ne remplace pas non plus la relecture soumise.
    const t2 = newTraces();
    json(hook(t2, STOP.claude(R30_REFUSEE)));
    const renamed = R30_CORRIGEE.replace(`"id": "${R30_ID}"`, `"id": "${R30_ID}-v2"`);
    assert.equal(runStrict(renamed).resultat, "partielle", errors(runStrict(renamed)));
    assert.equal(json(hook(t2, STOP.claude(renamed, { stop_hook_active: true }))).decision, "block");
    assert.match(trace(t2, 2).erreurs_originaux.join("\n"), /absent de cette réponse/);
  });

  test("métadonnées de l'original corrigées, même texte : empreinte fausse puis calculée, livree ; empreinte attendue jamais affichée", () => {
    const traces = newTraces();
    const b = block();
    b.relectures[0].original.sha256 = sha("autre texte");
    const r = json(hook(traces, STOP.claude(output(b, SHOWN))));
    assert.equal(r.decision, "block");
    assert.match(r.reason, /empreinte fausse/);
    assert.ok(r.reason.includes(`${FIXE} (§1`));
    assert.ok(!r.reason.includes(sha(O)), "l'empreinte attendue de l'original n'est pas affichée (R24)");
    const juste = output(block(), SHOWN);
    assert.deepEqual(json(hook(traces, STOP.claude(juste, { stop_hook_active: true }))), { continue: true });
    assert.equal(verifier(traces, juste).status, 0);
  });

  test("original rejeté comme inexact (pas le brouillon affiché) : non fixé, sa correction est livrée", () => {
    const traces = newTraces();
    const r = json(hook(traces, STOP.claude(DELIVERED)));
    assert.match(r.reason, /original inexact/);
    assert.doesNotMatch(r.reason, new RegExp(FIXE));
    // L'original suit le brouillon affiché (saut forcé Markdown compris) : texte différent, admis.
    const shown = DELIVERED.slice(0, DELIVERED.indexOf("\n\n```json")).replace(/^Brouillon relu, inchangé :\n\n/, "");
    const corrige = output(unchangedBlock(shown), `Brouillon relu, inchangé :\n\n${shown}`);
    assert.equal(runStrict(corrige).resultat, "appliquee", errors(runStrict(corrige)));
    assert.deepEqual(json(hook(traces, STOP.claude(corrige, { stop_hook_active: true }))), { continue: true });
    assert.deepEqual(trace(traces, 2).erreurs_originaux, []);
  });

  test("autre session dans le dossier : aucune confrontation des originaux (vérification déjà en échec sur deux sessions)", () => {
    const traces = newTraces();
    json(hook(traces, STOP.claude(R30_REFUSEE)));
    assert.deepEqual(json(hook(traces, STOP.codex(r30Reecrite()))), { continue: true });
    assert.deepEqual(trace(traces, 2).erreurs_originaux, []);
    const res = verifier(traces, r30Reecrite());
    assert.equal(res.status, 1);
    const erreurs = JSON.parse(res.stdout).erreurs.join("\n");
    assert.match(erreurs, /traces de 2 sessions/);
    assert.doesNotMatch(erreurs, /original déjà soumis modifié/);
  });

  // ---------------------------------------------------------------------------
  // Voie Claude Wiki : réponse livrée dans le champ markdown de StructuredOutput, garde en hook
  // PreToolUse (forme d'entrée relevée sur Claude Code 2.1.332), terminal natif relu dans le flux.
  const WIKI_SID = "5f0c9a2e-1d3b-4c7a-9e11-77aa00c0ffee";
  const PRE = (markdown, id, extra = {}) => ({ session_id: WIKI_SID, transcript_path: "/dev/null", cwd: REPO, permission_mode: "default", hook_event_name: "PreToolUse", tool_name: "StructuredOutput", tool_input: { markdown }, tool_use_id: id, ...extra });
  const hookW = (traces, payload) => spawnNode(GATE, ["--traces", traces, ...roots, "--transport", "structured_output"], typeof payload === "string" ? payload : JSON.stringify(payload));
  const deny = (res) => {
    const v = json(res);
    assert.deepEqual(Object.keys(v), ["hookSpecificOutput"]);
    assert.equal(v.hookSpecificOutput.hookEventName, "PreToolUse");
    assert.equal(v.hookSpecificOutput.permissionDecision, "deny");
    return v.hookSpecificOutput.permissionDecisionReason;
  };
  // Décision terminale sans livraison (borne, non contrôlable, hors borne) : deny et arrêt natif.
  const stopped = (res) => {
    const v = json(res);
    assert.deepEqual(Object.keys(v), ["continue", "stopReason", "hookSpecificOutput"]);
    assert.equal(v.continue, false);
    assert.match(v.stopReason, /^editorial-review : livraison \d+ non livrée, session arrêtée par la garde$/);
    assert.equal(v.hookSpecificOutput.hookEventName, "PreToolUse");
    assert.equal(v.hookSpecificOutput.permissionDecision, "deny");
    assert.ok(res.stderr.includes(v.hookSpecificOutput.permissionDecisionReason));
    return v.hookSpecificOutput.permissionDecisionReason;
  };
  // Flux stream-json d'une session (forme relevée par les sondes A et B) : un appel à
  // StructuredOutput par candidat, tous refusés sauf le dernier, puis le result (structured_output
  // et sa sérialisation dans result). `traces` : chaque refus porte le motif tracé par la garde.
  // Candidat : chaîne (forme historique, seul champ markdown) ou entrée brute de l'appel (objet,
  // gardée telle quelle dans le tool_use) ; sans `structured`, structured_output = cette entrée.
  const wikiEvents = (candidates, { session = WIKI_SID, structured, result, terminalError = false, traces = null } = {}) => {
    const ev = [{ type: "system", subtype: "init", session_id: session }];
    const denials = [];
    candidates.forEach((m, i) => {
      const input = typeof m === "string" ? { markdown: m } : m;
      const id = `toolu_${i + 1}`;
      const ok = i === candidates.length - 1 && !terminalError;
      const motif = traces === null ? "refus" : trace(traces, i + 1).motif;
      ev.push({ type: "assistant", message: { content: [{ type: "tool_use", id, name: "StructuredOutput", input }] }, session_id: session });
      ev.push({ type: "user", message: { content: [{ type: "tool_result", tool_use_id: id, ...(ok ? {} : { is_error: true }), content: ok ? "Structured output provided successfully" : `${WIKI_DENY_PREFIX}${motif}` }] }, session_id: session });
      if (!ok) denials.push({ tool_name: "StructuredOutput", tool_use_id: id, tool_input: input });
    });
    const last = candidates.at(-1);
    const so = structured === undefined ? (typeof last === "string" ? { markdown: last } : last) : structured;
    ev.push({ type: "result", subtype: "success", is_error: false, session_id: session, result: result ?? JSON.stringify(so), structured_output: so, permission_denials: denials, terminal_reason: "completed" });
    return ev;
  };
  // Résultat natif d'un arrêt par hook (sonde B) : aucun structured_output, result vide.
  const hookStopped = (ev) => {
    const r = ev.at(-1);
    delete r.structured_output;
    Object.assign(r, { result: "", terminal_reason: "hook_stopped" });
    return ev;
  };
  const jsonl = (events) => `${events.map((e) => JSON.stringify(e)).join("\n")}\n`;
  const fluxFile = (text) => {
    const f = join(mkdtempSync(join(dir, "flux-")), "claude-stream.jsonl");
    writeFileSync(f, text);
    return f;
  };
  const verifierW = (traces, text, events) => verifier(traces, text, ["--structure", fluxFile(typeof events === "string" ? events : jsonl(events))]);
  const extraireW = (text) => spawnSync(process.execPath, [GATE, "--extraire", "claude-wiki", fluxFile(text)]);

  test("claude-wiki : candidat refusé (deny PreToolUse, motif de reprise), candidat contrôlé livré (continue, sans permissionDecision), vérifié contre le terminal natif", () => {
    const traces = newTraces();
    const reason = deny(hookW(traces, PRE(DELIVERED, "toolu_1")));
    assert.match(reason, /contrôle REJETEE en mode strict ; reprise 1 sur 2/);
    assert.ok(reason.includes(sha(DELIVERED)));
    assert.ok(reason.includes(`Redonner dans le seul champ markdown d'un nouvel appel à StructuredOutput (${WIKI_ENCODAGE}) la réponse entière corrigée`), reason);
    assert.doesNotMatch(reason, /comme dernier message/);
    const t1 = trace(traces, 1);
    assert.deepEqual([t1.transport, t1.tool_name, t1.tool_use_id, t1.hook_event_name, t1.decision], ["structured_output", "StructuredOutput", "toolu_1", "PreToolUse", "reprise"]);
    assert.equal("stop_hook_active" in t1, false);
    // Motif tracé à l'octet : --verifier le confronte au tool_result natif de l'appel.
    assert.equal(t1.motif, reason);
    assert.ok(readFileSync(join(traces, "livraison-1.txt")).equals(Buffer.from(DELIVERED, "utf8")));
    assert.deepEqual(json(hookW(traces, PRE(ACCEPTED, "toolu_2"))), { continue: true });
    assert.equal(trace(traces, 2).decision, "livree");
    assert.equal("motif" in trace(traces, 2), false);
    const events = wikiEvents([DELIVERED, ACCEPTED], { traces });
    const ok = verifierW(traces, ACCEPTED, events);
    assert.equal(ok.status, 0, ok.stdout);
    const rep = JSON.parse(ok.stdout);
    assert.equal(rep.verdict, "appliquee");
    assert.deepEqual(rep.terminal_natif, { session_id: WIKI_SID, tool_use_id: "toolu_2", appels: ["toolu_1", "toolu_2"] });
    const x = extraireW(jsonl(events));
    assert.equal(x.status, 0, String(x.stderr));
    assert.ok(x.stdout.equals(Buffer.from(ACCEPTED, "utf8")));
    // Les mêmes traces sans le flux natif : terminal non confronté, refus.
    const sans = verifier(traces, ACCEPTED);
    assert.equal(sans.status, 1);
    assert.match(JSON.parse(sans.stdout).erreurs.join("\n"), /vérifiées sans le flux natif \(--structure\)/);
  });

  test("claude-wiki : entrée non contrôlable (autre événement, autre outil, sans tool_use_id, champ manquant, en trop, non-chaîne, tool_input en chaîne JSON) : refus et arrêt natif (continue false), non_controlee ; voie Stop inchangée (code 1)", () => {
    const cases = [
      [STOP.claude(ACCEPTED), /événement "Stop" au lieu de PreToolUse/],
      [PRE(ACCEPTED, "t1", { tool_name: "Bash" }), /outil "Bash" au lieu de StructuredOutput/],
      [PRE(ACCEPTED, ""), /tool_use_id absent/],
      [PRE(ACCEPTED, "t1", { tool_input: { text: ACCEPTED } }), /tool_input invalide/],
      [PRE(ACCEPTED, "t1", { tool_input: { markdown: ACCEPTED, text: "x" } }), /tool_input invalide/],
      [PRE(ACCEPTED, "t1", { tool_input: { markdown: 42 } }), /tool_input invalide/],
      // Jamais de second décodage : une chaîne qui contient du JSON n'est pas un objet.
      [PRE(ACCEPTED, "t1", { tool_input: JSON.stringify({ markdown: ACCEPTED }) }), /tool_input invalide/],
      ["pas du JSON", /entrée du hook illisible/],
    ];
    for (const [payload, re] of cases) {
      const traces = newTraces();
      const reason = stopped(hookW(traces, payload));
      assert.match(reason, re);
      assert.match(reason, /livraison 1 non contrôlée, réponse non livrée, session arrêtée\.$/);
      const t = trace(traces, 1);
      assert.equal(t.decision, "non_controlee");
      assert.equal(t.motif, reason);
      // Une fois l'arrêt décidé, aucun appel suivant n'est contrôlé, même valide.
      const apres = stopped(hookW(traces, PRE(ACCEPTED, "t2")));
      assert.match(apres, /décision terminale « non_controlee » de la livraison 1/);
      assert.equal(trace(traces, 2).decision, "hors_borne");
    }
    // La voie Stop ne lit pas un appel d'outil, et --transport n'accepte que structured_output.
    const stop = hook(newTraces(), PRE(ACCEPTED, "t1"));
    assert.equal(stop.status, 1);
    assert.match(stop.stderr, /événement "PreToolUse" au lieu de Stop/);
    for (const args of [["--transport", "stop"], ["--transport", "structured_output", "--journal", "/dev/null"], ["--structure", "/dev/null"]]) {
      const r = spawnNode(GATE, ["--traces", newTraces(), ...roots, ...args], JSON.stringify(PRE(ACCEPTED, "t1")));
      assert.equal(r.status, 1, args.join(" "));
      assert.equal(r.stdout, "");
      assert.match(r.stderr, /usage/);
    }
  });

  test("claude-wiki : borne : le troisième refus arrête la session (deny, continue false) ; une quatrième tentative, même valide, est refusée sans contrôle ; vérification en échec", () => {
    assert.equal(MAX_REPRISES, 2);
    const traces = newTraces();
    for (const k of [1, 2]) assert.match(deny(hookW(traces, PRE(DELIVERED, `toolu_${k}`))), new RegExp(`reprise ${k} sur 2`));
    const third = stopped(hookW(traces, PRE(DELIVERED, "toolu_3")));
    assert.match(third, /livraison 3 .* ; borne de 2 reprises atteinte : réponse non livrée, session arrêtée\.$/);
    assert.doesNotMatch(third, /Redonner/);
    assert.deepEqual([trace(traces, 3).decision, trace(traces, 3).motif], ["borne_atteinte", third]);
    // Quatrième tentative (CLI qui n'honore pas l'arrêt), réponse pourtant valide : budget non rouvert.
    const fourth = stopped(hookW(traces, PRE(ACCEPTED, "toolu_4")));
    assert.match(fourth, /livraison 4 refusée sans contrôle, appel après la décision terminale « borne_atteinte » de la livraison 3/);
    const t4 = trace(traces, 4);
    assert.deepEqual([t4.decision, t4.tool_use_id, "resultat" in t4], ["hors_borne", "toolu_4", false]);
    assert.ok(readFileSync(join(traces, "livraison-4.txt")).equals(Buffer.from(ACCEPTED, "utf8")));
    stopped(hookW(traces, PRE(ACCEPTED, "toolu_5")));
    assert.equal(trace(traces, 5).decision, "hors_borne");
    // Flux d'un arrêt natif (sonde B) : aucun terminal réussi, rien à extraire.
    const arrete = jsonl(hookStopped(wikiEvents([DELIVERED, DELIVERED, DELIVERED], { traces, terminalError: true })));
    const x = extraireW(arrete);
    assert.equal(x.status, 1);
    assert.equal(x.stdout.length, 0);
    assert.match(String(x.stderr), /terminé par "hook_stopped"/);
    // Flux où la quatrième aurait abouti : historique et refus discordants, non livrée.
    const t = newTraces();
    for (const k of [1, 2, 3]) hookW(t, PRE(DELIVERED, `toolu_${k}`));
    hookW(t, PRE(ACCEPTED, "toolu_4"));
    const res = verifierW(t, ACCEPTED, wikiEvents([DELIVERED, DELIVERED, DELIVERED, ACCEPTED], { traces: t }));
    assert.equal(res.status, 1);
    const e = JSON.parse(res.stdout).erreurs.join("\n");
    assert.match(e, /historique de la garde \(1 reprise, 2 reprise, 3 borne_atteinte, 4 hors_borne\) : zéro à 2 refus suivis d'une seule acceptation attendus/);
    assert.match(e, /livraison 4 refusée par la garde \(hors_borne\), mais l'appel toolu_4 a abouti dans le flux natif/);
    assert.match(e, /dernière décision de la garde « hors_borne »/);
  });

  test("claude-wiki : décision terminale puis nouvel appel ; ancien historique livree+erreur ; refus antérieur discordant : refusés, vérification en échec", () => {
    // Livrée, puis nouvel appel valide : refusé sans contrôle et session arrêtée.
    const traces = newTraces();
    assert.deepEqual(json(hookW(traces, PRE(ACCEPTED, "toolu_1"))), { continue: true });
    assert.match(stopped(hookW(traces, PRE(ACCEPTED, "toolu_2"))), /appel après la décision terminale « livree » de la livraison 1/);
    // Le flux d'une CLI qui aurait fait échouer le premier appel puis abouti le second : non livrée.
    const e1 = JSON.parse(verifierW(traces, ACCEPTED, wikiEvents([ACCEPTED, ACCEPTED], { traces })).stdout).erreurs.join("\n");
    assert.match(e1, /historique de la garde \(1 livree, 2 hors_borne\)/);
    assert.match(e1, /livraison 1 acceptée par la garde, mais l'appel toolu_1 est en erreur dans le flux natif/);
    // Ancien historique (deux livree, écrit sans cette borne) : refusé à la vérification.
    const old = newTraces();
    json(hookW(old, PRE(ACCEPTED, "toolu_1")));
    writeFileSync(join(old, "livraison-2.txt"), ACCEPTED);
    writeFileSync(join(old, "livraison-2.json"), JSON.stringify({ ...trace(old, 1), livraison: 2, tool_use_id: "toolu_2" }));
    const e2 = verifierW(old, ACCEPTED, wikiEvents([ACCEPTED, ACCEPTED], { traces: old }));
    assert.equal(e2.status, 1);
    assert.match(JSON.parse(e2.stdout).erreurs.join("\n"), /historique de la garde \(1 livree, 2 livree\)/);
    // Une autre session reprend le dossier : refusée sans contrôle.
    const s = newTraces();
    deny(hookW(s, PRE(DELIVERED, "toolu_1")));
    assert.match(stopped(hookW(s, PRE(ACCEPTED, "toolu_2", { session_id: "autre-session" }))), /appel après la trace 1, d'une autre session ou d'un autre transport/);
    // Refus antérieur discordant : motif natif différent, ou motif de trace absent.
    const d = newTraces();
    deny(hookW(d, PRE(DELIVERED, "toolu_1")));
    json(hookW(d, PRE(ACCEPTED, "toolu_2")));
    const ok = wikiEvents([DELIVERED, ACCEPTED], { traces: d });
    assert.equal(verifierW(d, ACCEPTED, ok).status, 0);
    const autre = wikiEvents([DELIVERED, ACCEPTED], { traces: d });
    autre[2].message.content[0].content += " ";
    const e3 = verifierW(d, ACCEPTED, autre);
    assert.equal(e3.status, 1);
    assert.match(JSON.parse(e3.stdout).erreurs.join("\n"), /livraison 1 : refus natif de l'appel toolu_1 ≠ motif tracé par la garde/);
    const sansMotif = { ...trace(d, 1) };
    delete sansMotif.motif;
    writeFileSync(join(d, "livraison-1.json"), JSON.stringify(sansMotif));
    const e4 = verifierW(d, ACCEPTED, ok);
    assert.equal(e4.status, 1);
    assert.match(JSON.parse(e4.stdout).erreurs.join("\n"), /≠ motif tracé par la garde \(texte comparé sans normalisation, ou motif absent\)/);
  });

  test("claude-wiki : originaux fixés (R30) : réécriture refusée dès la reprise ; correction légitime livrée en partielle (code 3)", () => {
    const traces = newTraces();
    const r1 = deny(hookW(traces, PRE(R30_REFUSEE, "toolu_1")));
    assert.ok(r1.includes(`${FIXE} (§1 « L'original reste intact » ; §10, \`original\` : « Il n'est jamais modifié ») : relecture ${R30_ID}`), r1);
    const r2 = deny(hookW(traces, PRE(r30Reecrite(), "toolu_2")));
    assert.match(r2, /original déjà soumis modifié ; reprise 2 sur 2\./);
    assert.ok(r2.endsWith("sans renvoyer à la version refusée."), r2);
    const t2 = newTraces();
    deny(hookW(t2, PRE(R30_REFUSEE, "toolu_1")));
    assert.deepEqual(json(hookW(t2, PRE(R30_CORRIGEE, "toolu_2"))), { continue: true });
    const res = verifierW(t2, R30_CORRIGEE, wikiEvents([R30_REFUSEE, R30_CORRIGEE], { traces: t2 }));
    assert.equal(res.status, 3, res.stdout);
    assert.equal(JSON.parse(res.stdout).verdict, "partielle");
    // Réponse finale réécrite après une livraison contrôlée : refusée par la confrontation des originaux.
    const t3 = newTraces();
    deny(hookW(t3, PRE(R30_REFUSEE, "toolu_1")));
    deny(hookW(t3, PRE(r30Reecrite(), "toolu_2")));
    const ko = verifierW(t3, r30Reecrite(), wikiEvents([R30_REFUSEE, r30Reecrite()]));
    assert.equal(ko.status, 1);
    assert.match(JSON.parse(ko.stdout).erreurs.join("\n"), /original déjà soumis modifié — relecture/);
  });

  // Recette R33 : livraisons 1 et 2 identiques (insécable de la proposition affichée en espace,
  // original affiché deux fois), puis le document sérialisé en littéral de chaîne JSON.
  test("claude-wiki (R33) : écarts localisés dans le motif, même candidat signalé à la reprise, littéral JSON signalé sans décodage ; décisions inchangées", () => {
    const traces = newTraces();
    const r1 = deny(hookW(traces, PRE(R30_REFUSEE, "toolu_1")));
    assert.match(r1, /reprise 1 sur 2/);
    assert.match(r1, /Passage 1 sur 2, ligne 3, colonne 1 de la réponse, identique octet pour octet à l'original du bloc : caractère \d+ de la proposition \(ligne 1, colonne \d+\) : attendu U\+00A0, reçu U\+0020 en ligne 3, colonne \d+ de la réponse ; extrait attendu "[^"]*\\u00a0: [^"]*", affiché "[^"]* : [^"]*"/);
    assert.match(r1, /Passage 2 sur 2, ligne 7, colonne 1 de la réponse/);
    assert.doesNotMatch(r1, /Réponse identique|littéral de chaîne JSON/);
    const r2 = deny(hookW(traces, PRE(R30_REFUSEE, "toolu_2")));
    assert.match(r2, /reprise 2 sur 2/);
    // Revue native-4, note 3 : aucune affirmation sur l'identité des écarts (un fichier de provenance peut avoir changé).
    assert.ok(r2.includes("Réponse identique octet pour octet (même sha256) à la livraison 1 de cette session, déjà refusée : elle n'a pas été corrigée ; les écarts ci-dessous sont ceux du contrôle de cette livraison."), r2);
    assert.doesNotMatch(r2, /n'ont pas été corrigés/);
    assert.deepEqual([trace(traces, 1).resultat, trace(traces, 2).resultat], ["rejetee", "rejetee"]);
    const literal = JSON.stringify(R30_REFUSEE);
    const r3 = stopped(hookW(traces, PRE(literal, "toolu_3")));
    // Revue native-4, défaut 2 : le motif terminal expose la cause comme à la reprise, sans rien décoder ni livrer.
    assert.match(r3, /borne de 2 reprises atteinte : réponse non livrée, session arrêtée\.\nValeur de markdown reçue sous forme de littéral de chaîne JSON/);
    assert.ok(r3.includes(`Valeur de markdown reçue sous forme de littéral de chaîne JSON (${Buffer.byteLength(literal, "utf8")} o, guillemet en tête et en fin, aucun saut de ligne réel) : le document a été sérialisé une seconde fois.`), r3);
    assert.match(r3, /elle n'a été ni décodée ni réparée\.$/);
    assert.doesNotMatch(r3, /Redonner|Erreurs du contrôle/);
    assert.ok(!r3.includes(R30_REFUSEE.slice(0, 40)), "aucun extrait du document dans le motif");
    assert.deepEqual([trace(traces, 3).decision, trace(traces, 3).resultat, trace(traces, 3).motif], ["borne_atteinte", "absente", r3]);
    assert.ok(readFileSync(join(traces, "livraison-3.txt")).equals(Buffer.from(literal, "utf8")));
  });

  test("claude-wiki : valeur reçue en littéral de chaîne JSON : refusée, signalée, tracée telle quelle, jamais décodée ; le document lui-même livré ensuite", () => {
    const traces = newTraces();
    const literal = JSON.stringify(ACCEPTED);
    const r1 = deny(hookW(traces, PRE(literal, "toolu_1")));
    assert.ok(r1.includes(`Valeur de markdown reçue sous forme de littéral de chaîne JSON (${Buffer.byteLength(literal, "utf8")} o, guillemet en tête et en fin, aucun saut de ligne réel) : le document a été sérialisé une seconde fois.`), r1);
    assert.match(r1, /elle n'a été ni décodée ni réparée\./);
    assert.equal(trace(traces, 1).resultat, "absente");
    assert.ok(readFileSync(join(traces, "livraison-1.txt")).equals(Buffer.from(literal, "utf8")));
    assert.deepEqual(json(hookW(traces, PRE(ACCEPTED, "toolu_2"))), { continue: true });
    // Document réel, séquences d'échappement écrites en clair dans sa prose : aucun signalement.
    const clair = `${DELIVERED}\n\nSéquences en clair : \\n, \\u00a0, "guillemets".`;
    const r = deny(hookW(newTraces(), PRE(clair, "toolu_1")));
    assert.doesNotMatch(r, /littéral de chaîne JSON|Réponse identique/);
  });

  test("claude-wiki --extraire : octets du champ markdown, caractères réels et échappements littéraux intacts, aucun second décodage, fin comprise", () => {
    // Texte générique (pas une fiche) : barres obliques, séquences d'échappement écrites en clair,
    // JSON dans la chaîne, espaces spéciales réelles, combinant, hors BMP, tabulation, CRLF, fins.
    const SAMPLES = [
      "# Titre\n\nLigne \\n littérale, \\u00a0 et \\u202f en clair, \\\\ double, \\\" guillemet, \\t.",
      `Réel${NB}: insécable, fine ; tiret —, é, \u{1F527},   séparateur,\ttab\r\nCRLF`,
      '{"markdown":"intérieur"}',
      "fin avec deux sauts\n\n",
      "",
    ];
    for (const m of SAMPLES) {
      const x = extraireW(jsonl(wikiEvents([m])));
      assert.equal(x.status, 0, String(x.stderr));
      assert.ok(x.stdout.equals(Buffer.from(m, "utf8")), JSON.stringify(m));
      // Trace de la garde : mêmes octets que l'entrée décodée une fois par la CLI.
      const traces = newTraces();
      hookW(traces, PRE(m, "toolu_1"));
      assert.ok(readFileSync(join(traces, "livraison-1.txt")).equals(Buffer.from(m, "utf8")), JSON.stringify(m));
    }
  });

  test("claude-wiki --extraire : terminal natif exigé, refus clos (erreur, stale, autre session, champ manquant ou invalide, désaccord, double échappement) : code 1, stdout vide", () => {
    const M = `Réel${NB}: insécable et fine ;`;
    const ESC = M.replace(/ /g, "\\u00a0").replace(/ /g, "\\u202f");
    const base = () => wikiEvents(["refusé", M]);
    const edit = (f) => {
      const ev = base();
      f(ev);
      return jsonl(ev);
    };
    const res = (ev) => ev.at(-1);
    const cases = [
      [edit((ev) => Object.assign(res(ev), { subtype: "error_max_structured_output_retries", is_error: true })), /résultat natif en échec/],
      [edit((ev) => Object.assign(res(ev), { is_error: true })), /résultat natif en échec/],
      [edit((ev) => ev.splice(1, 0, { ...res(ev) })), /2 événement\(s\) result/],
      [edit((ev) => ev.push({ type: "system", subtype: "status", session_id: WIKI_SID })), /suivi d'autres événements/],
      [edit((ev) => ev.splice(1, 0, { type: "system", subtype: "init", session_id: "autre-session" })), /autre session que/],
      [edit((ev) => ev.shift()), /aucun system init/],
      [edit((ev) => delete res(ev).session_id), /sans session_id/],
      [edit((ev) => delete res(ev).structured_output), /structured_output absent ou invalide/],
      [edit((ev) => Object.assign(res(ev), { structured_output: { markdown: M, text: M } })), /structured_output absent ou invalide/],
      [edit((ev) => Object.assign(res(ev), { structured_output: { text: M } })), /structured_output absent ou invalide/],
      [edit((ev) => Object.assign(res(ev), { result: M })), /result du résultat natif différent/],
      // Double échappement : l'appel porte   en clair, la sortie l'insécable réelle (ou l'inverse) ;
      // jamais réconciliés par décodage.
      [jsonl(wikiEvents(["refusé", ESC], { structured: { markdown: M } })), /entrée de l'appel terminal toolu_2 différente de structured_output/],
      [jsonl(wikiEvents(["refusé", M], { structured: { markdown: ESC } })), /entrée de l'appel terminal toolu_2 différente de structured_output/],
      [jsonl(wikiEvents(["refusé", M], { terminalError: true })), /0 appel\(s\) à StructuredOutput réussi\(s\)/],
      [edit((ev) => delete ev[2].message.content[0].is_error), /appel toolu_1 : tool_result réussi listé dans permission_denials/],
      [edit((ev) => res(ev).permission_denials.splice(0, 1)), /appel toolu_1 : tool_result en erreur absent de permission_denials/],
      [edit((ev) => ev.splice(4, 1)), /appel toolu_2 \(ligne 4\) : 0 tool_result/],
      [edit((ev) => res(ev).permission_denials.push({ tool_name: "StructuredOutput", tool_use_id: "toolu_2" })), /appel toolu_2 : tool_result réussi listé dans permission_denials/],
      [edit((ev) => res(ev).permission_denials.push({ tool_name: "StructuredOutput", tool_use_id: "toolu_99" })), /refus de StructuredOutput sans appel dans le flux \(toolu_99\)/],
      [edit((ev) => delete res(ev).permission_denials), /permission_denials absent ou invalide/],
      [edit((ev) => res(ev).permission_denials.push("toolu_1")), /permission_denials absent ou invalide/],
      // is_error mal typé : jamais lu comme vrai ou faux par coercition.
      ...["true", 1, null].map((v) => [edit((ev) => (ev[2].message.content[0].is_error = v)), /appel toolu_1 : is_error du tool_result mal typé/]),
      [edit((ev) => (ev[4].message.content[0].is_error = "false")), /appel toolu_2 : is_error du tool_result mal typé/],
      // Session attestée sur chaque événement, appels et retours compris.
      ...[1, 2, 3, 4].map((i) => [edit((ev) => delete ev[i].session_id), new RegExp(`sans session attestée ou d'une autre session que ${WIKI_SID}, ligne\\(s\\) ${i + 1}\\n`)]),
      [edit((ev) => (ev[3].session_id = "autre-session")), /ligne\(s\) 4\n/],
      [jsonl(hookStopped(wikiEvents(["refusé", M], { terminalError: true }))), /terminé par "hook_stopped" au lieu de "completed"/],
      [edit((ev) => (res(ev).terminal_reason = "max_turns")), /terminé par "max_turns"/],
      [edit((ev) => ev.splice(1, 4)), /aucun appel à StructuredOutput/],
      [`${jsonl(base())}{"type":"res`, /ligne 7 du flux illisible/],
    ];
    for (const [text, re] of cases) {
      const r = spawnSync(process.execPath, [GATE, "--extraire", "claude-wiki", fluxFile(text)], { encoding: "utf8" });
      assert.equal(r.status, 1, String(re));
      assert.equal(r.stdout, "");
      assert.match(r.stderr, re);
    }
  });

  test("claude-wiki --verifier --structure : traces d'un autre flux, d'une autre session, appel non contrôlé, réponse ≠ terminal, traces Stop : non livrée", () => {
    const traces = newTraces();
    deny(hookW(traces, PRE(DELIVERED, "toolu_1")));
    json(hookW(traces, PRE(ACCEPTED, "toolu_2")));
    const erreurs = (text, events) => {
      const r = verifierW(traces, text, events);
      assert.equal(r.status, 1, r.stdout);
      return JSON.parse(r.stdout).erreurs.join("\n");
    };
    const other = wikiEvents([DELIVERED, ACCEPTED]).map((e) => JSON.parse(JSON.stringify(e).replace(/toolu_/g, "toolu_9")));
    assert.match(erreurs(ACCEPTED, other), /traces de la garde \(toolu_1, toolu_2\) ≠ appels à StructuredOutput du flux natif \(toolu_91, toolu_92\)/);
    assert.match(erreurs(ACCEPTED, wikiEvents([DELIVERED, ACCEPTED], { session: "autre-session", traces })), /trace\(s\) 1 \("5f0c9a2e-[^)]*\), 2 \("5f0c9a2e-[^)]*\) d'une autre session que celle du flux natif autre-session/);
    assert.match(erreurs(ACCEPTED, wikiEvents(["x", DELIVERED, ACCEPTED])), /chaque appel doit être contrôlé/);
    const fin = erreurs(ACCEPTED, wikiEvents([DELIVERED, `${ACCEPTED}\n`], { traces }));
    assert.match(fin, /réponse finale .* ≠ champ markdown du terminal natif toolu_2/);
    assert.match(fin, /livraison 2 : trace ≠ entrée de l'appel toolu_2/);
    assert.match(erreurs(ACCEPTED, "pas un flux\n"), /flux natif de la voie Claude Wiki : ligne 1 du flux illisible/);
    const stop = newTraces();
    json(hook(stop, STOP.claude(ACCEPTED)));
    const r = verifierW(stop, ACCEPTED, wikiEvents([ACCEPTED]));
    assert.equal(r.status, 1);
    assert.match(JSON.parse(r.stdout).erreurs.join("\n"), /hors de la voie StructuredOutput/);
  });

  // ---------------------------------------------------------------------------
  // Voie Claude Wiki, nouvelle forme : segments et manifeste, document composé par la garde.
  // Oracle indépendant de wikiRender : output(manifeste, prose) du banc, prose écrite à la main.
  const clone = (v) => JSON.parse(JSON.stringify(v));
  const PRE_S = (input, id, extra = {}) => PRE(null, id, { tool_input: input, ...extra });
  // Nouvelle forme livrée : seul updatedInput {markdown}, sans continue ni permissionDecision.
  const updated = (res) => {
    const v = json(res);
    assert.deepEqual(Object.keys(v), ["hookSpecificOutput"]);
    assert.deepEqual(Object.keys(v.hookSpecificOutput), ["hookEventName", "updatedInput"]);
    assert.equal(v.hookSpecificOutput.hookEventName, "PreToolUse");
    assert.deepEqual(Object.keys(v.hookSpecificOutput.updatedInput), ["markdown"]);
    assert.equal(res.stdout, `${JSON.stringify(v)}\n`);
    return v.hookSpecificOutput.updatedInput.markdown;
  };
  const accS = () => ({ segments: [{ texte: "Brouillon relu, inchangé :\n\n" }, { original: "r1" }], manifeste: unchangedBlock(SCENES) });
  // R30 en nouvelle forme : seconde référence à l'original (RE-T1 non affichées, refus) ou à la proposition.
  const r30S = (second) => ({
    segments: [{ texte: "Brouillon :\n\n" }, { original: R30_ID }, { texte: "\n\nProposition :\n\n" }, { [second]: R30_ID }, { texte: "\n\nRelecture partielle, C2 non remplie." }],
    manifeste: r30(block({ original: R30_O, proposition: R30_P, changements: R30_CHANGES })),
  });
  const R30_S_REFUSEE = r30S("original");
  const R30_S_CORRIGEE = r30S("proposition");
  const r30SReecrite = () => ({ segments: [{ texte: "Brouillon relu, inchangé :\n\n" }, { original: R30_ID }, { texte: "\n\nRelecture partielle, C2 non remplie." }], manifeste: r30(unchangedBlock(R30_REECRIT)) });

  test("wikiRender : document = oracle du banc (prose, deux sauts, bloc final JSON.stringify(manifeste, null, 2)), valeurs placées à l'octet, entrée non modifiée ; forme historique telle quelle", () => {
    assert.deepEqual(wikiRender(accS()), { markdown: ACCEPTED, forme: "segments" });
    assert.equal(wikiRender(R30_S_REFUSEE).markdown, R30_REFUSEE);
    assert.equal(wikiRender(R30_S_CORRIGEE).markdown, R30_CORRIGEE);
    assert.equal(wikiRender(r30SReecrite()).markdown, r30Reecrite());
    // Insécables, fines, guillemets, barre oblique et séquence en clair, CRLF, sauts finaux.
    const o = `Il dit "vissé"${NB}: 100${NB}°C ; \\n en clair.\r\nFin\n\n`;
    const p = `Il dit «${NB}vissé${NB}»${NB}: 100${NB}°C ; \\n en clair.\r\nFin\n\n`;
    const m = block({ original: o, proposition: p });
    m.relectures[0].original.saut_final = true;
    const input = { segments: [{ texte: "A :\n\n" }, { original: "r1" }, { texte: "\n" }, { proposition: "r1" }, { texte: "\n\n\n" }], manifeste: m };
    const copie = clone(input);
    assert.equal(wikiRender(input).markdown, output(m, `A :\n\n${o}\n${p}\n\n\n`));
    assert.deepEqual(input, copie);
    for (const s of ["", "x\n", JSON.stringify(ACCEPTED), `a${NB}b\n\n`]) assert.deepEqual(wikiRender({ markdown: s }), { markdown: s, forme: "markdown" });
    // Original désigné par chemin : admis tant qu'aucune référence ne l'affiche ; aucun fichier lu.
    const parChemin = block();
    const { texte, ...reste } = parChemin.relectures[0].original;
    assert.equal(typeof texte, "string");
    parChemin.relectures[0].original = { ...reste, chemin: join(dir, "absent-jamais-lu.md") };
    assert.equal(wikiRender({ segments: [{ texte: "Relecture : voir le bloc final." }], manifeste: parChemin }).markdown, output(parChemin));
  });

  test("nouvelle forme invalide (mixte, incomplète, inconnue, segment vide ou multiple, référence orpheline, ambiguë, spéciale, original par chemin, chaîne JSON) : erreur, jamais un rendu ; garde : refus et arrêt, non_controlee, rien de tracé en octets", () => {
    const M = unchangedBlock(SCENES);
    const doublon = unchangedBlock(SCENES);
    doublon.relectures.push(clone(doublon.relectures[0]));
    const sansProposition = unchangedBlock(SCENES);
    sansProposition.relectures[0].proposition = null;
    const parChemin = unchangedBlock(SCENES);
    const { texte, ...reste } = parChemin.relectures[0].original;
    assert.equal(texte, SCENES);
    parChemin.relectures[0].original = { ...reste, chemin: source };
    const relNonListe = unchangedBlock(SCENES);
    relNonListe.relectures = { r1: relNonListe.relectures[0] };
    const seg = (s, m = M) => ({ segments: [{ texte: "Prose :\n\n" }, s], manifeste: m });
    const cases = [
      [{ markdown: ACCEPTED, ...accS() }, /^forme mixte : markdown avec segments et manifeste$/],
      [{ markdown: ACCEPTED, segments: [{ texte: "x" }] }, /^forme mixte : markdown avec segments$/],
      [{ segments: accS().segments }, /^forme incomplète : segments et manifeste attendus ensemble, seul segments reçu$/],
      [{ manifeste: M }, /seul manifeste reçu$/],
      [{}, /aucun champ reçu$/],
      [{ ...accS(), markdown_final: "x" }, /^champ\(s\) inconnu\(s\) "markdown_final"$/],
      [{ segments: [], manifeste: M }, /^segments n'est pas une liste non vide$/],
      [{ segments: "Prose", manifeste: M }, /^segments n'est pas une liste non vide$/],
      // Jamais de décodage caché : un manifeste en chaîne JSON n'est pas un objet.
      [{ segments: accS().segments, manifeste: JSON.stringify(M) }, /^manifeste n'est pas un objet$/],
      [{ segments: accS().segments, manifeste: [M] }, /^manifeste n'est pas un objet$/],
      [seg({}), /^segment 2 : objet à un seul champ texte, original ou proposition attendu$/],
      [seg({ texte: "a", original: "r1" }), /^segment 2 : objet à un seul champ/],
      // Clé en trop à null (recette du 2026-12-01, livraison 1) : refusée, jamais retirée en silence.
      [seg({ texte: "a", original: null }), /^segment 2 : objet à un seul champ texte, original ou proposition attendu$/],
      [seg({ titre: "a" }), /^segment 2 : objet à un seul champ/],
      [seg("texte brut"), /^segment 2 : objet à un seul champ/],
      [seg({ texte: "" }), /^segment 2 : texte n'est pas une chaîne non vide$/],
      [seg({ texte: 42 }), /^segment 2 : texte n'est pas une chaîne non vide$/],
      [seg({ original: "" }), /^segment 2 : original n'est pas une chaîne non vide$/],
      [seg({ original: "r9" }), /^segment 2 : original "r9" orpheline, aucune relecture du manifeste ne porte cet id$/],
      [seg({ proposition: "R1" }), /orpheline/],
      [seg({ original: "r1" }, doublon), /^segment 2 : original "r1" ambiguë, 2 relectures du manifeste portent cet id$/],
      [seg({ original: "r1" }, relNonListe), /orpheline/],
      ...["__proto__", "constructor", "prototype", " r1", "r1 ", "r1\n"].map((id) => [seg({ original: id }), /^segment 2 : identifiant .* non admis pour une référence$/]),
      [seg({ proposition: "r1" }, sansProposition), /^segment 2 : la relecture "r1" n'a pas de proposition \(chaîne non vide\)$/],
      [seg({ original: "r1" }, parChemin), /désigné par chemin ne s'affiche pas par référence, aucun fichier n'est lu pour le rendu$/],
      // Toutes les erreurs de l'appel, dans l'ordre des segments.
      [{ segments: [{ original: "r9" }, { texte: "" }], manifeste: M }, /^segment 1 : original "r9" orpheline.* ; segment 2 : texte n'est pas une chaîne non vide$/],
      [JSON.stringify(accS()), /^objet attendu$/],
      [null, /^objet attendu$/],
    ];
    for (const [input, re] of cases) {
      const r = wikiRender(input);
      assert.deepEqual(Object.keys(r), ["erreur"], String(re));
      assert.match(r.erreur, re);
      const traces = newTraces();
      const reason = stopped(hookW(traces, PRE_S(input, "toolu_1")));
      assert.ok(reason.includes(`tool_input invalide : ${r.erreur} ; formes admises : segments et manifeste seuls, ou le seul champ markdown (chaîne) ; livraison 1 non contrôlée, réponse non livrée, session arrêtée.`), reason);
      const t = trace(traces, 1);
      assert.deepEqual([t.decision, "forme" in t, "entree" in t, t.motif], ["non_controlee", false, false, reason]);
      assert.equal(existsSync(join(traces, "livraison-1.txt")), false);
    }
  });

  test("schéma des segments : union anyOf imbriquée de trois formes à un seul champ chaîne requis, autres clés omises même null ; Ajv aux options de la CLI : trois formes admises, deux valeurs et null en trop refusés, comme par la garde ; cas de la recette reproduit", () => {
    const { segments } = WIKI_SCHEMA.properties;
    const formes = ["texte", "original", "proposition"];
    // Racine plate inchangée ; union imbriquée seulement, sans oneOf (hors de la dérivation stricte
    // de Claude Code 2.1.332, dont les mots-clés comprennent anyOf).
    assert.equal(["oneOf", "anyOf", "allOf"].some((k) => k in WIKI_SCHEMA), false);
    assert.equal(JSON.stringify(WIKI_SCHEMA).includes('"oneOf"'), false);
    assert.deepEqual(Object.keys(segments.items), ["description", "anyOf"]);
    assert.deepEqual(
      segments.items.anyOf.map((f) => [f.type, f.properties, f.required, f.additionalProperties]),
      formes.map((c) => ["object", { [c]: { type: "string" } }, [c], false]),
    );
    // Consigne explicite : les autres clés sont omises, même null.
    assert.match(segments.description, /Chaque segment est un objet à un seul champ, l'une des trois formes texte, original ou proposition : les deux autres clés sont omises, jamais écrites, pas même avec la valeur null ; une clé en trop, même null, fait refuser l'appel\./);
    assert.equal(segments.items.description, "Un segment : exactement un des trois champs texte, original, proposition ; les autres clés omises, jamais null.");
    assert.deepEqual(segments.items.anyOf.map((f) => f.description), [
      "Segment texte : le seul champ texte, chaîne ; original et proposition omis, pas même null.",
      "Segment original : le seul champ original, chaîne ; texte et proposition omis, pas même null.",
      "Segment proposition : le seul champ proposition, chaîne ; texte et original omis, pas même null.",
    ]);
    // Validateur déjà disponible (ajv, hoisté) aux options relevées dans Claude Code 2.1.332.
    const ajv = new Ajv({ allErrors: true, validateFormats: false, multipleOfPrecision: 6 });
    assert.equal(ajv.validateSchema(WIKI_SCHEMA), true, ajv.errorsText(ajv.errors));
    const valide = ajv.compile(WIKI_SCHEMA);
    const M = unchangedBlock(SCENES);
    const un = (s) => ({ segments: [s, { texte: "\n" }], manifeste: M });
    for (const s of [{ texte: "Prose :\n\n" }, { original: "r1" }, { proposition: "r1" }]) {
      assert.equal(valide(un(s)), true, `${JSON.stringify(s)} : ${ajv.errorsText(valide.errors)}`);
      assert.equal(typeof wikiRender(un(s)).markdown, "string", JSON.stringify(s));
    }
    for (const s of [{ texte: "a", original: "r1" }, { texte: "a", original: null }]) {
      assert.equal(valide(un(s)), false, JSON.stringify(s));
      assert.ok(valide.errors.some((e) => e.keyword === "anyOf" && e.instancePath === "/segments/0"), ajv.errorsText(valide.errors));
      assert.deepEqual(wikiRender(un(s)), { erreur: "segment 1 : objet à un seul champ texte, original ou proposition attendu" });
    }
    // Recette du 2026-12-01, livraison 1 : formes des cinq segments relevées dans le flux natif,
    // segment 1 {texte, original: null}. Schéma et garde la refusent ; la garde arrête la session,
    // avec la cause tracée alors, et rien n'est livré.
    const recette = { segments: [{ texte: "Prose :\n\n", original: null }, { original: "r1" }, { texte: "\n" }, { proposition: "r1" }, { texte: "\n" }], manifeste: M };
    assert.equal(valide(recette), false);
    assert.ok(valide.errors.some((e) => e.keyword === "anyOf" && e.instancePath === "/segments/0"), ajv.errorsText(valide.errors));
    assert.ok(valide.errors.every((e) => /^\/segments\/0(\/|$)/.test(e.instancePath)), ajv.errorsText(valide.errors));
    const traces = newTraces();
    const reason = stopped(hookW(traces, PRE_S(recette, "toolu_1")));
    const cause = "tool_input invalide : segment 1 : objet à un seul champ texte, original ou proposition attendu ; formes admises : segments et manifeste seuls, ou le seul champ markdown (chaîne)";
    assert.equal(reason, `editorial-review-stop-gate : ${cause} ; livraison 1 non contrôlée, réponse non livrée, session arrêtée.`);
    const t = trace(traces, 1);
    assert.deepEqual([t.decision, t.cause, t.motif], ["non_controlee", cause, reason]);
    assert.equal(existsSync(join(traces, "livraison-1.txt")), false);
  });

  test("nouvelle forme livrée : updatedInput {markdown} = document composé (oracle), trace = document, forme tracée ; --extraire et --verifier rejouent l'entrée brute du flux ; updatedInput ignoré : rien d'extrait", () => {
    const traces = newTraces();
    const input = accS();
    assert.equal(updated(hookW(traces, PRE_S(input, "toolu_1"))), ACCEPTED);
    const t = trace(traces, 1);
    assert.deepEqual([t.decision, t.forme, t.resultat, t.entree.sha256, t.tool_use_id], ["livree", "segments", "appliquee", sha(ACCEPTED), "toolu_1"]);
    assert.ok(readFileSync(join(traces, "livraison-1.txt")).equals(Buffer.from(ACCEPTED, "utf8")));
    // Flux comme 2.1.332 (sonde 4) : tool_use = entrée brute, structured_output = entrée effective.
    const events = wikiEvents([input], { structured: { markdown: ACCEPTED } });
    assert.deepEqual(events[1].message.content[0].input, input);
    const x = extraireW(jsonl(events));
    assert.equal(x.status, 0, String(x.stderr));
    assert.ok(x.stdout.equals(Buffer.from(ACCEPTED, "utf8")));
    const ok = verifierW(traces, ACCEPTED, events);
    assert.equal(ok.status, 0, ok.stdout);
    assert.equal(JSON.parse(ok.stdout).verdict, "appliquee");
    // CLI qui ignorerait updatedInput : structured_output = entrée brute, rien n'est extrait ni livré.
    const brut = jsonl(wikiEvents([input]));
    const k = extraireW(brut);
    assert.equal(k.status, 1);
    assert.equal(k.stdout.length, 0);
    assert.match(String(k.stderr), /structured_output absent ou invalide/);
    assert.equal(verifierW(traces, ACCEPTED, brut).status, 1);
  });

  test("nouvelle forme : reprise sous la même forme (RE-T1 non affichée refusée, jamais corrigée par la garde), original fixé quelle que soit la forme, partielle vérifiée (code 3)", () => {
    const traces = newTraces();
    const r1 = deny(hookW(traces, PRE_S(R30_S_REFUSEE, "toolu_1")));
    assert.match(r1, /contrôle REJETEE en mode strict ; reprise 1 sur 2/);
    assert.ok(r1.includes(sha(R30_REFUSEE)), r1);
    assert.ok(r1.includes("Redonner par un nouvel appel à StructuredOutput sous la même forme (segments et manifeste, document recomposé par la garde) la réponse entière corrigée"), r1);
    assert.ok(r1.includes(`${FIXE} (§1`), r1);
    assert.deepEqual([trace(traces, 1).forme, trace(traces, 1).motif], ["segments", r1]);
    assert.ok(readFileSync(join(traces, "livraison-1.txt")).equals(Buffer.from(R30_REFUSEE, "utf8")));
    assert.equal(updated(hookW(traces, PRE_S(R30_S_CORRIGEE, "toolu_2"))), R30_CORRIGEE);
    const res = verifierW(traces, R30_CORRIGEE, wikiEvents([R30_S_REFUSEE, R30_S_CORRIGEE], { traces, structured: { markdown: R30_CORRIGEE } }));
    assert.equal(res.status, 3, res.stdout);
    assert.equal(JSON.parse(res.stdout).verdict, "partielle");
    // Original réécrit à la reprise, en nouvelle forme : refusé comme en forme historique.
    const t3 = newTraces();
    deny(hookW(t3, PRE_S(R30_S_REFUSEE, "toolu_1")));
    assert.match(deny(hookW(t3, PRE_S(r30SReecrite(), "toolu_2"))), /original déjà soumis modifié ; reprise 2 sur 2\./);
    // Formes successives différentes dans une session : même historique, mêmes originaux fixés.
    const mix = newTraces();
    deny(hookW(mix, PRE(R30_REFUSEE, "toolu_1")));
    assert.match(deny(hookW(mix, PRE_S(r30SReecrite(), "toolu_2"))), /original déjà soumis modifié/);
    assert.equal(updated(hookW(mix, PRE_S(R30_S_CORRIGEE, "toolu_3"))), R30_CORRIGEE);
    assert.deepEqual([1, 2, 3].map((k) => trace(mix, k).forme), [undefined, "segments", "segments"]);
    const okMix = verifierW(mix, R30_CORRIGEE, wikiEvents([R30_REFUSEE, r30SReecrite(), R30_S_CORRIGEE], { traces: mix, structured: { markdown: R30_CORRIGEE } }));
    assert.equal(okMix.status, 3, okMix.stdout);
    // Forme historique livrée après une reprise en nouvelle forme : {"continue":true}, inchangé.
    const inv = newTraces();
    deny(hookW(inv, PRE_S(R30_S_REFUSEE, "toolu_1")));
    assert.deepEqual(json(hookW(inv, PRE(R30_CORRIGEE, "toolu_2"))), { continue: true });
    assert.equal(verifierW(inv, R30_CORRIGEE, wikiEvents([R30_S_REFUSEE, R30_CORRIGEE], { traces: inv })).status, 3);
  });

  test("nouvelle forme : borne inchangée (deux reprises puis refus et arrêt), appel suivant hors borne ; après livraison, nouvel appel refusé sans contrôle", () => {
    assert.equal(MAX_REPRISES, 2);
    const traces = newTraces();
    for (const k of [1, 2]) assert.match(deny(hookW(traces, PRE_S(R30_S_REFUSEE, `toolu_${k}`))), new RegExp(`reprise ${k} sur 2`));
    const third = stopped(hookW(traces, PRE_S(R30_S_REFUSEE, "toolu_3")));
    assert.match(third, /borne de 2 reprises atteinte : réponse non livrée, session arrêtée\.$/);
    assert.deepEqual([trace(traces, 3).decision, trace(traces, 3).forme], ["borne_atteinte", "segments"]);
    assert.match(stopped(hookW(traces, PRE_S(R30_S_CORRIGEE, "toolu_4"))), /appel après la décision terminale « borne_atteinte » de la livraison 3/);
    assert.equal(trace(traces, 4).decision, "hors_borne");
    const t = newTraces();
    updated(hookW(t, PRE_S(accS(), "toolu_1")));
    assert.match(stopped(hookW(t, PRE_S(accS(), "toolu_2"))), /appel après la décision terminale « livree » de la livraison 1/);
  });

  test("nouvelle forme, rejeu : structured_output, result, entrée brute ou traces (octets, forme) altérés, entrée terminale invalide ou d'une autre forme : non livrée, aucune trace substituée", () => {
    const traces = newTraces();
    deny(hookW(traces, PRE_S(R30_S_REFUSEE, "toolu_1")));
    updated(hookW(traces, PRE_S(R30_S_CORRIGEE, "toolu_2")));
    const ok = (structured = { markdown: R30_CORRIGEE }, extra = {}) => wikiEvents([clone(R30_S_REFUSEE), clone(R30_S_CORRIGEE)], { traces, structured, ...extra });
    assert.equal(verifierW(traces, R30_CORRIGEE, ok()).status, 3);
    const extraction = (ev, re) => {
      const x = extraireW(jsonl(ev));
      assert.equal(x.status, 1, String(re));
      assert.equal(x.stdout.length, 0);
      assert.match(String(x.stderr), re);
    };
    const erreurs = (ev) => {
      const r = verifierW(traces, R30_CORRIGEE, ev);
      assert.equal(r.status, 1, r.stdout);
      return JSON.parse(r.stdout).erreurs.join("\n");
    };
    const recomp = /entrée de l'appel terminal toolu_2, recomposée depuis ses segments et son manifeste, différente de structured_output \(comparées sans normalisation\)/;
    // structured_output (result cohérent) altéré : saut final ajouté, insécable devenue espace, autre livraison.
    for (const md of [`${R30_CORRIGEE}\n`, R30_CORRIGEE.replace(NB, " "), R30_REFUSEE]) {
      extraction(ok({ markdown: md }), recomp);
      assert.match(erreurs(ok({ markdown: md })), /flux natif de la voie Claude Wiki : entrée de l'appel terminal toolu_2, recomposée/);
    }
    extraction(ok(undefined, { result: JSON.stringify({ markdown: `${R30_CORRIGEE} ` }) }), /result du résultat natif différent/);
    // Entrée brute terminale altérée (segment, manifeste) : le rejeu ne rend plus structured_output.
    const alt = (f) => {
      const ev = ok();
      f(ev[3].message.content[0].input);
      return ev;
    };
    extraction(alt((i) => (i.segments[2].texte = "\n\nProposition :\n")), recomp);
    extraction(alt((i) => (i.manifeste.relectures[0].proposition = R30_O)), recomp);
    extraction(alt((i) => (i.manifeste.etat_declare = "appliquée")), recomp);
    extraction(alt((i) => (i.markdown = R30_CORRIGEE)), /entrée de l'appel terminal toolu_2 invalide \(forme mixte : markdown avec segments et manifeste\) : aucun document rejouable/);
    extraction(alt((i) => i.segments.push({ proposition: "r9" })), /invalide \(segment 6 : proposition "r9" orpheline/);
    // Entrée brute d'un refus altérée : trace ≠ document rejoué, ou entrée non rejouable.
    const ev1 = ok();
    ev1[1].message.content[0].input.segments[3] = { proposition: R30_ID };
    assert.match(erreurs(ev1), /livraison 1 : trace ≠ entrée de l'appel toolu_1 dans le flux natif/);
    const ev2 = ok();
    ev2[1].message.content[0].input.segments[1] = { original: "r9" };
    assert.match(erreurs(ev2), /appel toolu_1 : entrée non rejouable dans le flux natif \(segment 2 : original "r9" orpheline/);
    // Entrée terminale en forme historique, mêmes octets : extraite, mais forme tracée ≠ forme de l'appel.
    const hist = wikiEvents([clone(R30_S_REFUSEE), R30_CORRIGEE], { traces });
    assert.equal(extraireW(jsonl(hist)).status, 0);
    assert.match(erreurs(hist), /livraison 2 : forme tracée par la garde \(segments\) ≠ forme de l'entrée de l'appel toolu_2 dans le flux natif \(markdown\)/);
    // Traces altérées : octets du document contrôlé, puis forme effacée.
    const t2 = join(traces, "livraison-2.txt");
    writeFileSync(t2, `${R30_CORRIGEE}\n`);
    const e = erreurs(ok());
    assert.match(e, /livraison 2 : trace ≠ entrée de l'appel toolu_2/);
    assert.match(e, /réponse finale native .* ≠ dernière livraison contrôlée/);
    writeFileSync(t2, R30_CORRIGEE);
    assert.equal(verifierW(traces, R30_CORRIGEE, ok()).status, 3);
    const j2 = trace(traces, 2);
    delete j2.forme;
    writeFileSync(join(traces, "livraison-2.json"), JSON.stringify(j2));
    assert.match(erreurs(ok()), /livraison 2 : forme tracée par la garde \(markdown\) ≠ forme de l'entrée de l'appel toolu_2 dans le flux natif \(segments\)/);
  });

  // Flux réels de Claude Code 2.1.332 (sondes 2 et 4, hors dépôt, lus seulement) : faits de
  // transport relevés, puis un rejeu partiellement synthétique (entrée brute remplacée par la
  // nouvelle forme, hook réel de la garde, sortie du hook appliquée comme la CLI l'a fait).
  const PREUVES = process.env.EDITORIAL_REVIEW_PREUVES_NATIVES ?? "/tmp/pr1924-native-rendu-TbLo52";
  const reel = (n) => join(PREUVES, `stream${n}.jsonl`);
  const lire = (n) => readFileSync(reel(n), "utf8").split("\n").filter(Boolean).map((l) => JSON.parse(l));
  const sansPreuves = [2, 4].some((n) => !existsSync(reel(n))) ? `flux natifs de preuve absents (${PREUVES})` : false;
  const hookReel = (ev) => ev.filter((e) => e.type === "system" && e.subtype === "hook_response" && e.hook_name === "PreToolUse:StructuredOutput");

  test("flux réels 2.1.332 : updatedInput devient structured_output, result = sa sérialisation, tool_use = entrée brute ; --extraire refuse ces flux (entrée brute ≠ document livré)", { skip: sansPreuves }, () => {
    for (const n of [2, 4]) {
      const ev = lire(n);
      const r = ev.at(-1);
      const uses = ev.filter((e) => e.type === "assistant").flatMap((e) => e.message.content).filter((c) => c.type === "tool_use" && c.name === "StructuredOutput");
      assert.equal(uses.length, 1);
      const [h] = hookReel(ev);
      assert.equal(h.exit_code, 0);
      const sortie = JSON.parse(h.stdout);
      assert.deepEqual(Object.keys(sortie), ["hookSpecificOutput"]);
      assert.deepEqual(Object.keys(sortie.hookSpecificOutput), ["hookEventName", "updatedInput"]);
      assert.deepEqual(r.structured_output, sortie.hookSpecificOutput.updatedInput);
      assert.notDeepEqual(uses[0].input, r.structured_output);
      assert.equal(r.result, JSON.stringify(r.structured_output));
      assert.deepEqual([r.type, r.subtype, r.is_error, r.terminal_reason, r.permission_denials], ["result", "success", false, "completed", []]);
      const retour = ev.filter((e) => e.type === "user").flatMap((e) => e.message.content).find((c) => c.tool_use_id === uses[0].id);
      assert.deepEqual([retour.content, "is_error" in retour], ["Structured output provided successfully", false]);
      const x = extraireW(readFileSync(reel(n), "utf8"));
      assert.equal(x.status, 1);
      assert.equal(x.stdout.length, 0);
      assert.match(String(x.stderr), n === 2 ? /entrée de l'appel terminal \S+ différente de structured_output/ : /entrée de l'appel terminal \S+ invalide \(champ\(s\) inconnu\(s\) "original", "proposition"\)/);
    }
    // Sonde 2 : insécable et saut final de l'entrée effective conservés à l'octet.
    assert.equal(lire(2).at(-1).structured_output.markdown, `Un texte${NB}: exemple\n`);
  });

  test("rejeu d'un flux réel 2.1.332 (sonde 4) : entrée brute en nouvelle forme, hook réel de la garde sous la session et l'appel réels, sortie du hook appliquée ; extrait et vérifié ; sans cette application, refusé", { skip: sansPreuves }, () => {
    const ev = lire(4);
    const sid = ev.at(-1).session_id;
    const use = ev.find((e) => e.type === "assistant").message.content.find((c) => c.type === "tool_use");
    const input = accS();
    use.input = input;
    const traces = newTraces();
    const res = hookW(traces, { session_id: sid, transcript_path: "/dev/null", cwd: REPO, permission_mode: "default", hook_event_name: "PreToolUse", tool_name: "StructuredOutput", tool_input: input, tool_use_id: use.id });
    assert.equal(updated(res), ACCEPTED);
    const [h] = hookReel(ev);
    Object.assign(h, { stdout: res.stdout, output: res.stdout });
    const sonde = jsonl(ev);
    const effective = JSON.parse(res.stdout).hookSpecificOutput.updatedInput;
    Object.assign(ev.at(-1), { structured_output: effective, result: JSON.stringify(effective) });
    const flux = jsonl(ev);
    const x = extraireW(flux);
    assert.equal(x.status, 0, String(x.stderr));
    assert.ok(x.stdout.equals(Buffer.from(ACCEPTED, "utf8")));
    const ok = verifierW(traces, ACCEPTED, flux);
    assert.equal(ok.status, 0, ok.stdout);
    assert.deepEqual(JSON.parse(ok.stdout).terminal_natif, { session_id: sid, tool_use_id: use.id, appels: [use.id] });
    // structured_output resté celui de la sonde (hook non appliqué) : rien n'est extrait ni livré.
    assert.equal(extraireW(sonde).status, 1);
    assert.equal(verifierW(traces, ACCEPTED, sonde).status, 1);
  });

  // ---------------------------------------------------------------------------
  // Voie Claude Wiki (R33) : exhaustivité de lectures[] (§10, `lectures` : « une entrée par fichier
  // lu »), relevée dans le flux natif (--structure) au hook comme à la vérification.
  const initW = (cwd, session = WIKI_SID) => ({ type: "system", subtype: "init", cwd, session_id: session, tools: ["Read", "Glob", "Grep", "Skill", "StructuredOutput"] });
  const readW = (id, file_path, opts = {}) => readOf(opts.session ?? WIKI_SID, id, file_path, opts);
  // init (cwd réel), lectures, puis les appels à StructuredOutput de wikiEvents ; `entre[k]` :
  // événements insérés après le résultat de l'appel k (postérieurs à cet appel).
  const fluxW = (cwd, lectures, candidates, { traces = null, entre = {} } = {}) => {
    const out = [initW(cwd), ...lectures];
    wikiEvents(candidates, { traces }).slice(1).forEach((e, i) => {
      out.push(e);
      if (i % 2 === 1) out.push(...(entre[(i + 1) / 2] ?? []));
    });
    return out;
  };
  const hookS = (traces, flux, payload) => spawnNode(GATE, ["--traces", traces, ...roots, "--transport", "structured_output", "--structure", flux], typeof payload === "string" ? payload : JSON.stringify(payload));
  const entree = (chemin, plages) => ({ chemin, plages, masquees: [], sections: ["toutes"], tronque: false });
  const avecLectures = (...entrees) => {
    const b = unchangedBlock(SCENES);
    b.lectures.push(...entrees);
    return output(b, `Brouillon relu, inchangé :\n\n${SCENES}`);
  };
  const lus = () => mkdtempSync(join(dir, "lus-"));
  const fichierLu = (d, nom, texte = LU) => {
    const p = join(d, nom);
    writeFileSync(p, texte);
    return p;
  };

  test("claude-wiki --structure (R33) : fichier rendu par Read sans entrée dans lectures[] : reprise motivée (chemin, appel, lignes rendues sans N+1, aucun contenu) ; entrée ajoutée : livrée ; vérifiée sur le flux complet", () => {
    const lu = fichierLu(lus(), "annexe.md");
    const complet = avecLectures(entree(lu, ["1-5"]));
    assert.equal(runStrict(complet).resultat, "appliquee", errors(runStrict(complet)));
    // Contrat lu et déclaré (chemin absolu ici, relatif aux racines dans lectures[]), annexe omise.
    const lectures = [...readW("toolu_r1", CONTRACT_PATH), ...readW("toolu_r2", lu)];
    const flux = fluxFile(jsonl(fluxW(REPO, lectures, [ACCEPTED, complet])));
    const traces = newTraces();
    const reason = deny(hookS(traces, flux, PRE(ACCEPTED, "toolu_1")));
    assert.match(reason, /^editorial-review-stop-gate : réponse finale refusée, livraison 1 \([^)]*\), contrôle APPLIQUEE en mode strict, fichier\(s\) lu\(s\) sans entrée dans lectures\[\] ; reprise 1 sur 2\.\n/);
    assert.ok(reason.includes(`sans entrée dans lectures[] (§10, \`lectures\` : une entrée par fichier lu ; relevé du flux natif, appels réussis seulement) :\n  - ${lu} : 1 lecture(s) Read réussie(s) (toolu_r2), lignes rendues 1-5\nAjouter pour chacun une entrée`), reason);
    assert.match(reason, /elle n'impose pas de lecture intégrale, et une entrée ne vaut pas preuve d'usage/);
    assert.doesNotMatch(reason, /témoin|toolu_r1|editorial-review\.md :/);
    const t1 = trace(traces, 1);
    assert.deepEqual([t1.decision, t1.resultat, t1.structure, t1.lectures_omises.length, t1.motif], ["reprise", "appliquee", flux, 1, reason]);
    // Le document refusé est tracé tel quel ; rien n'y est ajouté par la garde.
    assert.ok(readFileSync(join(traces, "livraison-1.txt")).equals(Buffer.from(ACCEPTED, "utf8")));
    assert.deepEqual(json(hookS(traces, flux, PRE(complet, "toolu_2"))), { continue: true });
    assert.deepEqual([trace(traces, 2).decision, trace(traces, 2).lectures_omises], ["livree", []]);
    const ok = verifierW(traces, complet, fluxW(REPO, lectures, [ACCEPTED, complet], { traces }));
    assert.equal(ok.status, 0, ok.stdout);
    assert.equal(JSON.parse(ok.stdout).verdict, "appliquee");
  });

  test("claude-wiki --structure (R33), nouvelle forme : document composé par la garde à l'octet (manifeste repris tel quel, rien substitué) ; omission relevée de même", () => {
    const lu = fichierLu(lus(), "annexe.md");
    const manifeste = unchangedBlock(SCENES);
    const input = () => ({ segments: [{ texte: "Brouillon relu, inchangé :\n\n" }, { original: "r1" }], manifeste: clone(manifeste) });
    const flux = fluxFile(jsonl(fluxW(REPO, readW("toolu_r1", lu), [input(), input()])));
    const traces = newTraces();
    assert.ok(deny(hookS(traces, flux, PRE_S(input(), "toolu_1"))).includes(`  - ${lu} : 1 lecture(s) Read réussie(s) (toolu_r1), lignes rendues 1-5\n`));
    manifeste.lectures.push(entree(lu, ["1-5"]));
    const doc = updated(hookS(traces, flux, PRE_S(input(), "toolu_2")));
    assert.equal(doc, wikiRender(input()).markdown);
    assert.deepEqual(JSON.parse(doc.slice(doc.indexOf("```json\n") + 8, doc.lastIndexOf("\n```"))), manifeste);
  });

  test("claudeReads (R33) : identité physique (relatif au cwd de session, lien, répété), compaction et appel rejoué comptés une fois, plages rendues (N+1 exclue, offset/limit, sans saut final) ; omittedReads groupe par fichier", () => {
    const d = lus();
    const a = fichierLu(d, "a.md");
    const b = fichierLu(d, "b.txt", "x\ny\nz");
    const lien = join(d, "lien.md");
    symlinkSync(a, lien);
    const ev = [
      ...readW("r1", "a.md", { cwd: d }),
      ...readW("r2", lien),
      { type: "system", subtype: "compact_boundary", session_id: WIKI_SID, compact_metadata: { trigger: "auto" } },
      { type: "user", message: { role: "user", content: [{ type: "text", text: "Résumé de la session compactée." }] }, isSynthetic: true, session_id: WIKI_SID },
      ...readW("r3", a, { offset: 2, limit: 2 }),
      ...readW("r1", "a.md", { cwd: d }),
      ...readW("r4", b),
    ];
    const flux = jsonl(fluxW(d, ev, [ACCEPTED]));
    const releve = claudeReads(flux, { session: WIKI_SID, jusqua: "toolu_1" });
    assert.equal(releve.cwd, d);
    const A = realpathSync(a);
    assert.deepEqual(
      releve.lectures.map((l) => [l.tool_use_id, l.chemin, l.identite, l.plage]),
      [
        ["r1", "a.md", A, { debut: 1, fin: 5 }],
        ["r2", lien, A, { debut: 1, fin: 5 }],
        ["r3", a, A, { debut: 2, fin: 3 }],
        ["r4", b, realpathSync(b), { debut: 1, fin: 3 }],
      ],
    );
    const R = [REPO, dir];
    // Premier chemin relatif : le chemin absolu physique est indiqué malgré les alias absolus, une seule fois.
    const aliasA = [lien, a].filter((c) => c !== A).join(", ");
    assert.deepEqual(omittedReads(ACCEPTED, releve, R), [`a.md (aussi ouvert comme ${aliasA} ; chemin absolu physique lu : ${A}) : 3 lecture(s) Read réussie(s) (r1, r2, r3), lignes rendues 1-5`, `${b} : 1 lecture(s) Read réussie(s) (r4), lignes rendues 1-3`]);
    assert.deepEqual(omittedReads(avecLectures(entree(A, ["1-5"]), entree(b, ["1-3"])), releve, R), []);
    // Entrée par le lien (identité physique) ; entrée relative au cwd de session, hors racines.
    assert.deepEqual(omittedReads(avecLectures(entree(lien, ["1-5"]), entree(b, ["1-3"])), releve, R), []);
    assert.deepEqual(omittedReads(avecLectures(entree("a.md", ["1-5"])), releve, R), [`${b} : 1 lecture(s) Read réussie(s) (r4), lignes rendues 1-3`]);
    // Sans bloc final lisible : rien n'est confronté, et cela se dit.
    assert.deepEqual(omittedReads("pas de bloc", releve, R), ["aucun bloc final lisible : lectures de la session non confrontées à lectures[]"]);
    assert.deepEqual(omittedReads("pas de bloc", { cwd: d, lectures: [] }, R), []);
  });

  test("omittedReads (R33) : homonymes sous la racine et sous le cwd de session : une entrée relative résolue par la racine ne couvre que ce fichier ; l'autre reste à déclarer ; alias par lien", () => {
    const racine = lus();
    const cwd = join(racine, "wiki");
    mkdirSync(cwd);
    const haut = fichierLu(racine, "H.md");
    const bas = fichierLu(cwd, "H.md");
    const alias = join(racine, "alias.md");
    symlinkSync(bas, alias);
    const releve = claudeReads(jsonl(fluxW(cwd, [...readW("h1", haut), ...readW("h2", "H.md", { cwd })], [ACCEPTED])), { session: WIKI_SID, jusqua: "toolu_1" });
    assert.deepEqual(releve.lectures.map((l) => [l.tool_use_id, l.identite]), [["h1", realpathSync(haut)], ["h2", realpathSync(bas)]]);
    const R = [racine];
    // « H.md » se résout sur la racine (declaredReadings) : le fichier homonyme du cwd reste omis. Le
    // diagnostic donne son chemin absolu physique : recopier « H.md » ne le désignerait jamais.
    const BAS = realpathSync(bas);
    assert.deepEqual(omittedReads(avecLectures(entree("H.md", ["1-5"])), releve, R), [`H.md (chemin absolu physique lu : ${BAS}) : 1 lecture(s) Read réussie(s) (h2), lignes rendues 1-5`]);
    // Le chemin physique indiqué, recopié tel quel dans le manifeste, couvre ce fichier.
    assert.deepEqual(omittedReads(avecLectures(entree("H.md", ["1-5"]), entree(BAS, ["1-5"])), releve, R), []);
    // Les deux déclarés, chacun par son chemin sous la racine : rien d'omis.
    assert.deepEqual(omittedReads(avecLectures(entree("H.md", ["1-5"]), entree("wiki/H.md", ["1-5"])), releve, R), []);
    // Lien vers le fichier du cwd : couvre celui-ci, pas l'homonyme de la racine.
    assert.deepEqual(omittedReads(avecLectures(entree("alias.md", ["1-5"])), releve, R), [`${haut} : 1 lecture(s) Read réussie(s) (h1), lignes rendues 1-5`]);
    assert.deepEqual(omittedReads(avecLectures(entree("alias.md", ["1-5"]), entree(haut, ["1-5"])), releve, R), []);
    // Premier chemin lu relatif, alias absolu observé ensuite (lien), puis le chemin physique lui-même :
    // le chemin à reporter reste le chemin absolu physique, nommé tel et une seule fois ; alias, plages
    // et comptes conservés. Recopier « H.md » ne le couvre pas ; recopier le chemin indiqué, si.
    const releve2 = claudeReads(jsonl(fluxW(cwd, [...readW("h2", "H.md", { cwd }), ...readW("h3", alias, { offset: 2, limit: 2 }), ...readW("h4", BAS, { offset: 4, limit: 1 })], [ACCEPTED])), { session: WIKI_SID, jusqua: "toolu_1" });
    const diagnostic = `H.md (aussi ouvert comme ${alias} ; chemin absolu physique lu : ${BAS}) : 3 lecture(s) Read réussie(s) (h2, h3, h4), lignes rendues 1-5`;
    assert.deepEqual(omittedReads(avecLectures(entree("H.md", ["1-5"])), releve2, R), [diagnostic]);
    const indique = diagnostic.match(/chemin absolu physique lu : ([^)]+)\)/)[1];
    assert.equal(indique, BAS);
    assert.deepEqual(omittedReads(avecLectures(entree("H.md", ["1-5"]), entree(indique, ["1-5"])), releve2, R), []);
    // Premier chemin absolu (le lien) : il désigne déjà le fichier, rien n'est ajouté.
    const releve3 = claudeReads(jsonl(fluxW(cwd, [...readW("h3", alias), ...readW("h2", "H.md", { cwd })], [ACCEPTED])), { session: WIKI_SID, jusqua: "toolu_1" });
    assert.deepEqual(omittedReads(avecLectures(entree("H.md", ["1-5"])), releve3, R), [`${alias} (aussi ouvert comme H.md) : 2 lecture(s) Read réussie(s) (h3, h2), lignes rendues 1-5`]);
    assert.deepEqual(omittedReads(avecLectures(entree("H.md", ["1-5"]), entree(alias, ["1-5"])), releve3, R), []);
  });

  test("claude-wiki --structure (R33) : homonyme du cwd lu par chemin relatif : la reprise donne le chemin absolu physique, l'entrée qui le recopie est livrée ; la recopie du relatif reste refusée ; chemin ouvert absolu non doublé", () => {
    // Racine de la garde (dir) / lus-x / H.md, et cwd de session / lus-x / H.md : même relatif,
    // résolu par la racine vers le premier, ouvert par Read vers le second.
    const racine = lus();
    const rel = join(racine.slice(dir.length + 1), "H.md");
    const cwd = join(racine, "wiki");
    mkdirSync(join(cwd, racine.slice(dir.length + 1)), { recursive: true });
    fichierLu(racine, "H.md");
    const BAS = realpathSync(fichierLu(cwd, rel));
    const ouvert = readW("toolu_r1", rel, { cwd });
    const relatif = avecLectures(entree(rel, ["1-5"]));
    const physique = avecLectures(entree(rel, ["1-5"]), entree(BAS, ["1-5"]));
    assert.equal(runStrict(physique).resultat, "appliquee", errors(runStrict(physique)));
    const flux = fluxFile(jsonl(fluxW(cwd, ouvert, [relatif, relatif, physique])));
    const traces = newTraces();
    const ligne = `  - ${rel} (chemin absolu physique lu : ${BAS}) : 1 lecture(s) Read réussie(s) (toolu_r1), lignes rendues 1-5\n`;
    const r1 = deny(hookS(traces, flux, PRE(relatif, "toolu_1")));
    assert.ok(r1.includes(ligne), r1);
    assert.match(r1, /chemin absolu physique lu s'il est indiqué, sinon chemin tel que l'outil l'a ouvert/);
    assert.doesNotMatch(r1, /témoin/);
    // Recopier le relatif (ancienne consigne) ne couvre pas ce fichier : la reprise persiste.
    assert.ok(deny(hookS(traces, flux, PRE(relatif, "toolu_2"))).includes(ligne));
    assert.deepEqual(json(hookS(traces, flux, PRE(physique, "toolu_3"))), { continue: true });
    assert.deepEqual([trace(traces, 3).decision, trace(traces, 3).lectures_omises], ["livree", []]);
    // Même relatif lu d'abord, puis un alias absolu (lien) : la reprise indique toujours le chemin
    // absolu physique ; l'entrée qui le reprend est livrée.
    const lien = join(racine, "lien-bas.md");
    symlinkSync(BAS, lien);
    const fluxAlias = fluxFile(jsonl(fluxW(cwd, [...ouvert, ...readW("toolu_r2", lien)], [relatif, physique])));
    const tracesAlias = newTraces();
    const ligneAlias = `  - ${rel} (aussi ouvert comme ${lien} ; chemin absolu physique lu : ${BAS}) : 2 lecture(s) Read réussie(s) (toolu_r1, toolu_r2), lignes rendues 1-5\n`;
    const rAlias = deny(hookS(tracesAlias, fluxAlias, PRE(relatif, "toolu_1")));
    assert.ok(rAlias.includes(ligneAlias), rAlias);
    assert.deepEqual(json(hookS(tracesAlias, fluxAlias, PRE(physique, "toolu_2"))), { continue: true });
    assert.deepEqual([trace(tracesAlias, 2).decision, trace(tracesAlias, 2).lectures_omises], ["livree", []]);
    // Ouvert par un chemin absolu : rien n'est ajouté au chemin déjà utilisable.
    const abs = claudeReads(jsonl(fluxW(cwd, readW("a1", BAS), [ACCEPTED])), { session: WIKI_SID, jusqua: "toolu_1" });
    assert.deepEqual(omittedReads(relatif, abs, [REPO, dir]), [`${BAS} : 1 lecture(s) Read réussie(s) (a1), lignes rendues 1-5`]);
  });

  test("claudeReads (R33) : ne comptent pas échec ou refus (is_error), Glob, Grep, Skill, rendu non texte ou vide, lecture postérieure à l'appel ; intercalées comptées ; résultats groupés sans plage attribuée", () => {
    const d = lus();
    const [p1, p2, p3, p4, refus, img, court, apres] = ["un.md", "deux.md", "trois.md", "quatre.md", "refus.md", "image.png", "court.md", "apres.md"].map((n) => fichierLu(d, n, "l1\nl2\nl3\n"));
    const S = WIKI_SID;
    const outil = (id, name, input) => ({ type: "assistant", message: { content: [{ type: "tool_use", id, name, input }] }, session_id: S });
    const ev = [
      readUse(S, "e1", join(d, "absent.md")),
      readDone(S, "e1", "Error: File does not exist.", true),
      readUse(S, "e2", refus),
      readDone(S, "e2", "Permission to use Read has been denied.", true),
      outil("g1", "Glob", { pattern: "*.md" }),
      readDone(S, "g1", { filenames: [p4] }),
      outil("g2", "Grep", { pattern: "l1", path: d }),
      readDone(S, "g2", { filenames: [p4] }),
      outil("s1", "Skill", { skill: "wiki" }),
      readDone(S, "s1", { success: true }),
      readUse(S, "i1", img),
      readDone(S, "i1", { type: "image", file: { type: "image/png" } }),
      readUse(S, "v1", court, { offset: 10 }),
      readDone(S, "v1", readText(court, 10)),
      // Intercalées : deux appels, résultats en ordre inverse, chacun dans son événement.
      readUse(S, "a1", p1),
      readUse(S, "a2", p2),
      readDone(S, "a2", readText(p2)),
      readDone(S, "a1", readText(p1)),
      // Groupés : deux tool_result dans un événement, un seul rendu : aucune plage attribuée.
      readUse(S, "b1", p3),
      readUse(S, "b2", p4),
      { type: "user", message: { content: [{ type: "tool_result", tool_use_id: "b1", content: "…" }, { type: "tool_result", tool_use_id: "b2", content: "…" }] }, session_id: S, tool_use_result: readText(p3) },
    ];
    const flux = jsonl(fluxW(d, ev, [ACCEPTED, ACCEPTED], { entre: { 1: readW("x1", apres) } }));
    const au1 = claudeReads(flux, { session: S, jusqua: "toolu_1" });
    const tri = (r) => r.lectures.map((l) => [l.tool_use_id, l.chemin, l.plage]);
    assert.deepEqual(tri(au1), [
      ["a2", p2, { debut: 1, fin: 3 }],
      ["a1", p1, { debut: 1, fin: 3 }],
      ["b1", p3, null],
      ["b2", p4, null],
    ]);
    assert.deepEqual(omittedReads(ACCEPTED, au1, [REPO, dir]).slice(2), [`${p3} : 1 lecture(s) Read réussie(s) (b1), lignes rendues non relevées dans le flux`, `${p4} : 1 lecture(s) Read réussie(s) (b2), lignes rendues non relevées dans le flux`]);
    // L'appel suivant voit la lecture faite entre les deux ; le premier ne la voit jamais.
    assert.deepEqual(tri(claudeReads(flux, { session: S, jusqua: "toolu_2" })).at(-1), ["x1", apres, { debut: 1, fin: 3 }]);
  });

  test("claudeReads (R33), résultats groupés ou seuls sans métadonnées propres : rendu explicitement non textuel (image, document) seul non exigible, quel que soit le nom ; texte, mixte, indéterminé, rejoué exigibles ; erreurs, id étrangers et session tenus", () => {
    const d = lus();
    const S = WIKI_SID;
    const noms = ["photo.md", "fiche.md", "texte.png", "blocs.md", "mixte.md", "inconnu.md", "vide.md", "erreur.md", "apres-compaction.md"];
    const [photo, fiche, texte, blocs, mixte, inconnu, vide, erreur, rejoue] = noms.map((n) => fichierLu(d, n, "l1\nl2\nl3\n"));
    const [seuleImage, seulDocument, seulMixte, seulVide, seulInconnu, seulMeta] = ["seule-image.md", "seul-document.md", "seul-mixte.md", "seul-vide.md", "seul-inconnu.md", "seul-meta.png"].map((n) => fichierLu(d, n, "l1\nl2\nl3\n"));
    const image = { type: "image", source: { type: "base64", media_type: "image/png", data: "AAAA" } };
    const document = { type: "document", source: { type: "base64", media_type: "application/pdf", data: "AAAA" } };
    const groupe = (resultats, extra = {}) => ({ type: "user", message: { role: "user", content: resultats }, session_id: S, ...extra });
    const res = (id, content, is_error) => ({ type: "tool_result", tool_use_id: id, content, ...(is_error === undefined ? {} : { is_error }) });
    const ev = [
      ...[["g1", photo], ["g2", fiche], ["g3", texte], ["g4", blocs]].map(([id, p]) => readUse(S, id, p)),
      // Sans tool_use_result : seuls les blocs de chaque résultat en disent le type. Le nom du
      // fichier n'en dit rien (photo.md rendu en image, texte.png rendu en texte).
      groupe([res("g1", [image]), res("g2", [document, image]), res("g3", "1\tl1\n2\tl2"), res("g4", [{ type: "text", text: "1\tl1" }]), res("zz", [image])]),
      ...[["m1", mixte], ["m2", inconnu], ["m3", vide], ["m4", erreur]].map(([id, p]) => readUse(S, id, p)),
      // Avec un tool_use_result commun : il n'est attribué à aucun des deux résultats.
      groupe([res("m1", [{ type: "text", text: "1\tl1" }, image]), res("m2", [{ type: "autre" }])], { tool_use_result: { type: "image", file: { type: "image/png" } } }),
      groupe([res("m3", []), res("m4", [image], true)]),
      { type: "system", subtype: "compact_boundary", session_id: S, compact_metadata: { trigger: "auto" } },
      readUse(S, "c1", rejoue),
      readUse(S, "c1", rejoue),
      groupe([res("c1", "1\tl1"), res("g1", "rejoué")]),
      // Un seul tool_result, sans tool_use_result : image seule et document seul non exigibles ; mixte,
      // vide et indéterminé exigibles ; métadonnées propres « text » prioritaires sur des blocs image.
      ...[["s1", seuleImage, [image]], ["s2", seulDocument, [document]], ["s3", seulMixte, [document, { type: "text", text: "1\tl1" }]], ["s4", seulVide, []], ["s5", seulInconnu, [{ type: "autre" }]]].flatMap(([id, p, content]) => [readUse(S, id, p), groupe([res(id, content)])]),
      readUse(S, "s6", seulMeta),
      groupe([res("s6", [image])], { tool_use_result: readText(seulMeta) }),
    ];
    const releve = claudeReads(jsonl(fluxW(d, ev, [ACCEPTED])), { session: S, jusqua: "toolu_1" });
    assert.deepEqual(
      releve.lectures.map((l) => [l.tool_use_id, l.chemin, l.plage]),
      [
        ["g3", texte, null],
        ["g4", blocs, null],
        ["m1", mixte, null],
        ["m2", inconnu, null],
        ["m3", vide, null],
        ["c1", rejoue, null],
        ["s3", seulMixte, null],
        ["s4", seulVide, null],
        ["s5", seulInconnu, null],
        ["s6", seulMeta, { debut: 1, fin: 3 }],
      ],
    );
    // Seuls les rendus texte, mixtes ou indéterminés restent à déclarer ; aucun contenu dans le motif.
    const omis = omittedReads(ACCEPTED, releve, [REPO, dir]);
    assert.deepEqual(omis, [
      ...[texte, blocs, mixte, inconnu, vide, rejoue, seulMixte, seulVide, seulInconnu].map((p, i) => `${p} : 1 lecture(s) Read réussie(s) (${["g3", "g4", "m1", "m2", "m3", "c1", "s3", "s4", "s5"][i]}), lignes rendues non relevées dans le flux`),
      `${seulMeta} : 1 lecture(s) Read réussie(s) (s6), lignes rendues 1-3`,
    ]);
    assert.doesNotMatch(omis.join("\n"), /AAAA|\tl1|rejoué/);
    // Session tenue sur un événement groupé.
    const etranger = [readUse(S, "s1", texte), groupe([res("s1", [image]), res("s2", "x")], { session_id: "autre-session" })];
    assert.throws(() => claudeReads(jsonl(fluxW(d, etranger, [ACCEPTED])), { session: S, jusqua: "toolu_1" }), /autre session/);
    // is_error mal typé dans un groupe : refus, même sur un rendu image.
    const malType = [readUse(S, "t1", photo), groupe([res("t1", [image], "true"), res("t2", "x")])];
    assert.throws(() => claudeReads(jsonl(fluxW(d, malType, [ACCEPTED])), { session: S, jusqua: "toolu_1" }), /is_error mal typé/);
  });

  test("claude-wiki --structure (R33) : résultats groupés : l'image omise de lectures[] est livrée ; le fichier texte du même groupe omis reste en reprise", () => {
    const d = lus();
    const img = fichierLu(d, "schema.md");
    const lu = fichierLu(d, "annexe.md");
    const image = { type: "image", source: { type: "base64", media_type: "image/png", data: "AAAA" } };
    const ev = [
      readUse(WIKI_SID, "toolu_r1", img),
      readUse(WIKI_SID, "toolu_r2", lu),
      { type: "user", message: { role: "user", content: [{ type: "tool_result", tool_use_id: "toolu_r1", content: [image] }, { type: "tool_result", tool_use_id: "toolu_r2", content: "1\t# Annexe" }] }, session_id: WIKI_SID },
    ];
    const complet = avecLectures(entree(lu, ["1-5"]));
    const flux = fluxFile(jsonl(fluxW(REPO, ev, [ACCEPTED, complet])));
    const traces = newTraces();
    const reason = deny(hookS(traces, flux, PRE(ACCEPTED, "toolu_1")));
    assert.ok(reason.includes(`  - ${lu} : 1 lecture(s) Read réussie(s) (toolu_r2), lignes rendues non relevées dans le flux\n`), reason);
    assert.doesNotMatch(reason, /toolu_r1|schema\.md|AAAA/);
    assert.deepEqual(json(hookS(traces, flux, PRE(complet, "toolu_2"))), { continue: true });
    assert.deepEqual([trace(traces, 2).decision, trace(traces, 2).lectures_omises], ["livree", []]);
  });

  test("claude-wiki --structure : flux non établi (absent, ligne illisible, autre session, appel absent, relatif sans cwd, is_error mal typé) : refus et arrêt natif, non_controlee ; ligne en cours d'écriture après l'appel : sans effet", () => {
    const d = lus();
    const lu = fichierLu(d, "lu.md");
    const tail = jsonl(wikiEvents([ACCEPTED]).slice(1));
    const cases = [
      [join(d, "absent.jsonl"), /lectures natives non établies \(\S+absent\.jsonl\) : ENOENT/],
      [fluxFile(`${jsonl([initW(d)])}{"type":"assistant",\n${tail}`), /ligne 2 du flux illisible/],
      [fluxFile(jsonl([initW(d), ...readW("r1", lu, { session: "autre-session" })]) + tail), /ligne 2 : événement sans session attestée ou d'une autre session que 5f0c9a2e/],
      [fluxFile(jsonl(fluxW(d, readW("r1", lu), ["x"])).replace(/toolu_1/g, "toolu_9")), /appel toolu_1 à StructuredOutput absent du flux natif : lectures antérieures non établies/],
      [fluxFile(jsonl([{ type: "system", subtype: "init", session_id: WIKI_SID }, ...readW("r1", "lu.md", { cwd: d })]) + tail), /ligne 2 : lecture r1 de chemin relatif sans cwd de session/],
      [fluxFile(jsonl([initW(d), readUse(WIKI_SID, "r1", lu), readDone(WIKI_SID, "r1", readText(lu), "false")]) + tail), /ligne 3 : tool_result de r1 à is_error mal typé/],
    ];
    for (const [flux, re] of cases) {
      const traces = newTraces();
      const reason = stopped(hookS(traces, flux, PRE(ACCEPTED, "toolu_1")));
      assert.match(reason, re);
      assert.match(reason, /livraison 1 non contrôlée, réponse non livrée, session arrêtée\.$/);
      assert.deepEqual([trace(traces, 1).decision, trace(traces, 1).motif], ["non_controlee", reason]);
    }
    // Course : la ligne suivant l'appel contrôlé peut être en cours d'écriture ; elle n'est pas lue.
    const ok = fluxFile(`${jsonl(fluxW(d, readW("r1", CONTRACT_PATH), [ACCEPTED]).slice(0, -2))}{"type":"us`);
    assert.deepEqual(json(hookS(newTraces(), ok, PRE(ACCEPTED, "toolu_1"))), { continue: true });
  });

  test("claude-wiki --verifier --structure (R33) : hook sans --structure (ancien mode) livré, recompté sur le flux complet : non livrée (code 1) ; réponse finale altérée : code 1 ; document conforme : code 0", () => {
    const d = lus();
    const lu = fichierLu(d, "annexe.md");
    const complet = avecLectures(entree(lu, ["1-5"]));
    const lectures = readW("r1", lu);
    const omis = `fichier lu sans entrée dans lectures[] (§10) — ${lu} : 1 lecture(s) Read réussie(s) (r1), lignes rendues 1-5`;
    const ancien = newTraces();
    assert.deepEqual(json(hookW(ancien, PRE(ACCEPTED, "toolu_1"))), { continue: true });
    assert.equal("lectures_omises" in trace(ancien, 1), false);
    const r = verifierW(ancien, ACCEPTED, fluxW(d, lectures, [ACCEPTED]));
    assert.equal(r.status, 1, r.stdout);
    assert.deepEqual([JSON.parse(r.stdout).verdict, JSON.parse(r.stdout).erreurs], ["non_livree", [omis]]);
    const traces = newTraces();
    const flux = fluxW(d, lectures, [complet]);
    assert.deepEqual(json(hookS(traces, fluxFile(jsonl(flux)), PRE(complet, "toolu_1"))), { continue: true });
    const ok = verifierW(traces, complet, flux);
    assert.equal(ok.status, 0, ok.stdout);
    // Réponse finale altérée après la garde (entrée retirée) : terminal ≠, et l'omission est relevée.
    const altere = verifierW(traces, ACCEPTED, flux);
    assert.equal(altere.status, 1);
    const erreurs = JSON.parse(altere.stdout).erreurs.join("\n");
    assert.match(erreurs, /≠ champ markdown du terminal natif toolu_1/);
    assert.ok(erreurs.includes(omis), erreurs);
    // Lectures d'une autre session dans le flux : jamais comptées, flux refusé (relu avant le relevé).
    const etranger = [...flux.slice(0, 1), ...readW("r9", lu, { session: "autre-session" }), ...flux.slice(1)];
    const e = verifierW(traces, complet, etranger);
    assert.equal(e.status, 1);
    assert.match(JSON.parse(e.stdout).erreurs.join("\n"), /flux natif de la voie Claude Wiki : événement\(s\) sans session attestée ou d'une autre session que 5f0c9a2e-[^,]*, ligne\(s\) 2, 3$/);
  });

  test("claude-wiki --structure (R33) : omission maintenue : deux reprises, puis borne (arrêt natif) ; borne et arrêt inchangés", () => {
    assert.equal(MAX_REPRISES, 2);
    const lu = fichierLu(lus(), "annexe.md");
    const flux = fluxFile(jsonl(fluxW(REPO, readW("r1", lu), [ACCEPTED, ACCEPTED, ACCEPTED])));
    const traces = newTraces();
    for (const k of [1, 2]) assert.match(deny(hookS(traces, flux, PRE(ACCEPTED, `toolu_${k}`))), new RegExp(`reprise ${k} sur 2`));
    const third = stopped(hookS(traces, flux, PRE(ACCEPTED, "toolu_3")));
    assert.match(third, /borne de 2 reprises atteinte : réponse non livrée, session arrêtée\.$/);
    assert.deepEqual([trace(traces, 3).decision, trace(traces, 3).lectures_omises.length], ["borne_atteinte", 1]);
  });

  test("--env (R33) : EDITORIAL_REVIEW_STRUCTURE sans EDITORIAL_REVIEW_TRANSPORT refusé (code 1, aucune trace) ; avec le transport : relevé au hook", () => {
    const lu = fichierLu(lus(), "annexe.md");
    const flux = fluxFile(jsonl(fluxW(REPO, readW("r1", lu), [ACCEPTED])));
    const envOf = (traces, extra) => ({ ...process.env, EDITORIAL_REVIEW_TRACES: traces, EDITORIAL_REVIEW_ROOTS: `${REPO}:${dir}`, EDITORIAL_REVIEW_TRANSPORT: "", EDITORIAL_REVIEW_JOURNAL: "", EDITORIAL_REVIEW_EXIGE: "", ...extra });
    const sans = newTraces();
    const r = spawnSync(process.execPath, [GATE, "--env"], { input: JSON.stringify(PRE(ACCEPTED, "toolu_1")), encoding: "utf8", env: envOf(sans, { EDITORIAL_REVIEW_STRUCTURE: flux }) });
    assert.deepEqual([r.status, r.stdout], [1, ""]);
    assert.match(r.stderr, /EDITORIAL_REVIEW_STRUCTURE hors de la voie structured_output/);
    assert.equal(existsSync(sans), false);
    const avec = newTraces();
    const v = spawnSync(process.execPath, [GATE, "--env"], { input: JSON.stringify(PRE(ACCEPTED, "toolu_1")), encoding: "utf8", env: envOf(avec, { EDITORIAL_REVIEW_TRANSPORT: "structured_output", EDITORIAL_REVIEW_STRUCTURE: flux }) });
    assert.ok(deny(v).includes(`  - ${lu} : 1 lecture(s) Read réussie(s) (r1), lignes rendues 1-5\n`));
    assert.equal(trace(avec, 1).structure, flux);
  });
});

// =============================================================================
// Lanceur opt-in versionné, avec une CLI factice qui exécute le hook déclaré comme le ferait la
// CLI (nouveau tour sur block, fin sur continue). Non couverts ici : la confiance Codex,
// l'héritage réel de l'environnement par le hook et le comportement réel des CLI (recette native).
// =============================================================================
const FAKE_CLI = `#!${process.execPath}
const { readFileSync, statSync, writeFileSync, writeSync } = require("node:fs");
const { spawnSync } = require("node:child_process");
const argv = process.argv.slice(2);
const cfg = JSON.parse(readFileSync(process.env.FAKE_CONFIG, "utf8"));
const codex = argv[0] === "exec";
let written = 0;
const line = (s) => { const b = Buffer.from(s + "\\n"); writeSync(1, b); written += b.length; };
const out = (o) => line(JSON.stringify(o));
// Exigence vue par le hook : relevée seulement si elle est définie.
const exige = () => (process.env.EDITORIAL_REVIEW_EXIGE === undefined ? {} : { exige: process.env.EDITORIAL_REVIEW_EXIGE });
// Voie Claude Wiki (--json-schema) : hook PreToolUse sur StructuredOutput, comme Claude Code 2.1.332.
const wiki = !codex && argv.includes("--json-schema");
const command = codex ? /command = "([^"]*)"/.exec(argv[3])[1] : wiki ? JSON.parse(argv[1]).hooks.PreToolUse[0].hooks[0].command : JSON.parse(argv[1]).hooks.Stop[0].hooks[0].command;
if (wiki) {
  const sid = cfg.session ?? "fake-claude-wiki";
  const denials = [];
  let last = null;
  let halted = false;
  out({ type: "system", subtype: "init", cwd: process.cwd(), session_id: sid });
  // Événements bruts du flux avant le premier appel (lectures Read de la session, par exemple).
  for (const l of cfg.items || []) line(l);
  for (let turn = 0; turn < 6; turn += 1) {
    // Message : chaîne (forme historique, seul champ markdown) ou entrée brute de l'appel (objet).
    const m = cfg.messages[Math.min(turn, cfg.messages.length - 1)];
    const input = typeof m === "string" ? { markdown: m } : m;
    // Entrée effective : l'entrée brute, ou updatedInput du hook (2.1.332 : structured_output =
    // entrée effective ; le tool_use du flux garde l'entrée brute).
    last = input;
    const id = "toolu_fake_" + turn;
    out({ type: "assistant", message: { content: [{ type: "tool_use", id, name: "StructuredOutput", input }] }, session_id: sid });
    let denied = null;
    let stop = false;
    if (!cfg.noHook) {
      const payload = { session_id: sid, transcript_path: null, cwd: process.cwd(), hook_event_name: "PreToolUse", tool_name: "StructuredOutput", tool_input: input, tool_use_id: id };
      const h = spawnSync("/bin/sh", ["-c", command], { input: JSON.stringify(payload), encoding: "utf8" });
      const env = { traces: process.env.EDITORIAL_REVIEW_TRACES ?? null, roots: process.env.EDITORIAL_REVIEW_ROOTS ?? null, journal: process.env.EDITORIAL_REVIEW_JOURNAL ?? null, transport: process.env.EDITORIAL_REVIEW_TRANSPORT ?? null, structure: process.env.EDITORIAL_REVIEW_STRUCTURE ?? null, ...exige() };
      // Événement de diagnostic du banc ; comme tout événement du flux natif, il porte la session.
      out({ type: "fake.hook", argv, command, env, status: h.status, stdout: h.stdout, stderr: h.stderr, session_id: sid });
      // Comme 2.1.332 : JSON lu sur code 0 seulement ; deny refuse l'appel, continue false arrête.
      try {
        const o = h.status === 0 ? JSON.parse(h.stdout) : {};
        const s = o.hookSpecificOutput;
        if (s && s.permissionDecision === "deny") denied = s.permissionDecisionReason;
        else if (s && s.updatedInput && !cfg.ignoreUpdate) last = s.updatedInput;
        stop = o.continue === false && !cfg.ignoreStop;
      } catch {}
      // CLI factice qui n'honore pas la décision du hook pour ces tours (preuve de la vérification).
      if ((cfg.ignoreHook || []).includes(turn)) { denied = null; stop = false; }
    }
    out({ type: "user", message: { content: [{ type: "tool_result", tool_use_id: id, ...(denied === null ? {} : { is_error: true }), content: denied === null ? "Structured output provided successfully" : "PreToolUse:StructuredOutput hook error: " + denied }] }, session_id: sid });
    if (denied !== null) denials.push({ tool_name: "StructuredOutput", tool_use_id: id, tool_input: input });
    if (stop) { halted = true; break; }
    if (denied === null) break;
  }
  const so = cfg.structured ?? last;
  if (halted) out({ type: "result", subtype: "success", is_error: false, session_id: sid, result: "", permission_denials: denials, terminal_reason: "hook_stopped" });
  else out({ type: "result", subtype: cfg.subtype ?? "success", is_error: cfg.isError ?? false, session_id: sid, result: JSON.stringify(so), structured_output: so, permission_denials: denials, terminal_reason: "completed" });
  process.exitCode = cfg.exit ?? 0;
  return;
}
// Le hook lit la copie du flux : attendre qu'elle ait rattrapé la sortie.
const caughtUp = () => {
  const j = process.env.EDITORIAL_REVIEW_JOURNAL;
  const size = () => { try { return statSync(j).size; } catch { return 0; } };
  for (let i = 0; j && i < 500 && size() < written; i += 1) Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, 10);
};
out(codex ? { type: "thread.started", thread_id: "fake" } : { type: "system", subtype: "init" });
for (const l of cfg.items || []) line(l);
let last = null;
for (let turn = 0; turn < 6; turn += 1) {
  last = cfg.messages[Math.min(turn, cfg.messages.length - 1)];
  out(codex ? { type: "item.completed", item: { id: "item_msg_" + turn, type: "agent_message", text: last } } : { type: "assistant", message: { content: [{ type: "text", text: last }] } });
  if (cfg.noHook) break;
  caughtUp();
  const payload = { session_id: codex ? "fake-codex" : "fake-claude", transcript_path: null, cwd: process.cwd(), hook_event_name: "Stop", stop_hook_active: turn > 0, last_assistant_message: last };
  const h = spawnSync("/bin/sh", ["-c", command], { input: JSON.stringify(payload), encoding: "utf8" });
  const env = { traces: process.env.EDITORIAL_REVIEW_TRACES ?? null, roots: process.env.EDITORIAL_REVIEW_ROOTS ?? null, journal: process.env.EDITORIAL_REVIEW_JOURNAL ?? null, ...exige() };
  out({ type: "fake.hook", argv, command, env, status: h.status, stdout: h.stdout, stderr: h.stderr });
  let decision = null;
  try { decision = JSON.parse(h.stdout).decision; } catch {}
  if (decision !== "block") break;
}
if (codex && cfg.after) out({ type: "item.completed", item: { id: "item_apres", type: "agent_message", text: cfg.after } });
out(codex ? { type: "turn.completed" } : { type: "result", subtype: "success", result: cfg.result ?? last });
const o = argv.indexOf("-o");
if (codex && o !== -1) writeFileSync(argv[o + 1], cfg.o ?? cfg.after ?? last);
process.exitCode = cfg.exit ?? 0;
`;

describe("lanceur editorial-review-native.sh : extraction, vérification et code de sortie", () => {
  const LAUNCHER = fileURLToPath(new URL("./editorial-review-native.sh", import.meta.url));
  const GATE = realpathSync(fileURLToPath(new URL("./editorial-review-stop-gate.mjs", import.meta.url)));
  const SCENES = "**Scène 1 — Ouverture**\nLe filtre retient les impuretés du circuit de lubrification.";
  const accepted = output(unchangedBlock(SCENES), `Brouillon relu, inchangé :\n\n${SCENES}`);
  let base;
  let fake;
  let node;
  before(() => {
    base = mkdtempSync(join(dir, "lanceur-"));
    fake = join(base, "fake-cli.cjs");
    writeFileSync(fake, FAKE_CLI, { mode: 0o755 });
    node = spawnSync("bash", ["-c", "command -v node"], { encoding: "utf8" }).stdout.trim();
  });
  const launch = (cli, args, cfg, env = {}) => {
    const f = join(mkdtempSync(join(base, "cfg-")), "config.json");
    writeFileSync(f, JSON.stringify(cfg));
    return spawnSync("bash", [LAUNCHER, cli, ...args], { encoding: "utf8", env: { ...process.env, ...env, FAKE_CONFIG: f } });
  };
  const newRun = () => {
    const d = mkdtempSync(join(base, "run-"));
    return { traces: join(d, "gate"), o: join(d, "last.txt") };
  };
  const hooks = (stdout) => stdout.split("\n").filter(Boolean).map((l) => JSON.parse(l)).filter((e) => e.type === "fake.hook");
  const decisions = (stdout) => hooks(stdout).map((h) => JSON.parse(h.stdout).decision ?? "continue");
  const steps = (text) => [...emitted("item_1", text), ...passage("item_2", text), ...passage("item_3", text)];
  const codexArgs = (r) => ["--traces", r.traces, "--root", REPO, "--root", dir, "--bin", fake, "--", "-s", "read-only", "--ephemeral", "-o", r.o, "invite figée"];
  const claudeArgs = (r) => ["--traces", r.traces, "--root", REPO, "--root", dir, "--bin", fake, "--", "-p", "invite figée", "--output-format", "stream-json", "--verbose"];
  const report = (r) => JSON.parse(readFileSync(join(r.traces, "verification.json"), "utf8"));
  const partialText = () => {
    const b = block({ etat: "partielle" });
    b.relectures[0].original.sha256 = null;
    b.conditions.C2 = { etat: "non_remplie", manque: "aucun outil d'exécution pour calculer le sha256" };
    return output(b, `${SHOWN}\n\nRelecture partielle, C2 non remplie.`);
  };

  test("codex : flux natif inchangé sur stdout et copié, hook de session (-c), étape 6 prouvée, réponse extraite égale à -o : code 0", () => {
    const r = newRun();
    const res = launch("codex", codexArgs(r), { items: steps(accepted), messages: [accepted] });
    assert.equal(res.status, 0, res.stderr);
    assert.equal(readFileSync(join(r.traces, "codex-exec.jsonl"), "utf8"), res.stdout);
    const [h] = hooks(res.stdout);
    const command = `'${node}' '${GATE}' --env`;
    assert.deepEqual(h.argv, ["exec", "--json", "-c", `hooks.Stop=[{ hooks = [{ type = "command", command = "${command}" }] }]`, "-s", "read-only", "--ephemeral", "-o", r.o, "invite figée"]);
    assert.deepEqual(h.env, { traces: r.traces, roots: `${REPO}:${dir}`, journal: join(r.traces, "codex-exec.jsonl") });
    assert.deepEqual(decisions(res.stdout), ["continue"]);
    assert.equal(readFileSync(join(r.traces, "reponse-finale.txt"), "utf8"), accepted);
    assert.equal(report(r).verdict, "appliquee");
    assert.match(res.stderr, /réponse finale vérifiée, code 0/);
  });

  test("codex, forme R27 (--emit accepté, aucun passage après) : refus, deux reprises, borne, lanceur code 1", () => {
    const r = newRun();
    const res = launch("codex", codexArgs(r), { items: [...helpCmd("item_43"), ...emitted("item_45", accepted)], messages: [accepted] });
    assert.equal(res.status, 1);
    assert.deepEqual(decisions(res.stdout), ["block", "block", "continue"]);
    assert.match(res.stderr, /réponse non livrée \(code 1\) : vérification : code 1/);
    const erreurs = report(r).erreurs.join("\n");
    assert.match(erreurs, /« borne_atteinte »/);
    assert.match(erreurs, /étape 6 : 0 commande\(s\)/);
  });

  test("hook absent (CLI qui ne l'exécute pas) : aucune trace, lanceur code 1, pour codex et claude", () => {
    for (const cli of ["codex", "claude"]) {
      const r = newRun();
      const res = launch(cli, cli === "codex" ? codexArgs(r) : claudeArgs(r), { items: cli === "codex" ? steps(accepted) : [], messages: [accepted], noHook: true });
      assert.equal(res.status, 1, res.stderr);
      assert.deepEqual(hooks(res.stdout), []);
      assert.match(report(r).erreurs.join("\n"), /aucune trace de la garde/);
    }
  });

  test("codex, réponse finale altérée : -o différent du flux, ou agent_message ajouté après la garde : code 1", () => {
    const r1 = newRun();
    const o = launch("codex", codexArgs(r1), { items: steps(accepted), messages: [accepted], o: `${accepted}\n` });
    assert.equal(o.status, 1);
    assert.match(o.stderr, /réponse finale altérée : .*last\.txt ≠ dernier agent_message du flux/);
    const r2 = newRun();
    const after = launch("codex", codexArgs(r2), { items: steps(accepted), messages: [accepted], after: `${accepted}  ` });
    assert.equal(after.status, 1);
    assert.match(report(r2).erreurs.join("\n"), /réponse finale native .* ≠ dernière livraison contrôlée/);
  });

  test("claude : --settings JSON de session, flux stream-json inchangé et copié, sans journal ; partielle vérifiée : code 3", () => {
    const text = partialText();
    const r = newRun();
    const res = launch("claude", claudeArgs(r), { messages: [text] }, { EDITORIAL_REVIEW_JOURNAL: "/ne/doit/pas/passer.jsonl" });
    assert.equal(res.status, 3, res.stderr);
    assert.equal(readFileSync(join(r.traces, "claude-stream.jsonl"), "utf8"), res.stdout);
    const [h] = hooks(res.stdout);
    assert.equal(h.argv[0], "--settings");
    assert.deepEqual(JSON.parse(h.argv[1]), { hooks: { Stop: [{ hooks: [{ type: "command", command: `'${node}' '${GATE}' --env` }] }] } });
    assert.deepEqual(h.argv.slice(2), ["-p", "invite figée", "--output-format", "stream-json", "--verbose"]);
    assert.deepEqual(h.env, { traces: r.traces, roots: `${REPO}:${dir}`, journal: null });
    assert.equal(readFileSync(join(r.traces, "reponse-finale.txt"), "utf8"), text);
    assert.equal(report(r).verdict, "partielle");
    assert.match(res.stderr, /réponse finale vérifiée, code 3/);
  });

  test("claude : result différent du message contrôlé, ou réponse refusée jusqu'à la borne : code 1", () => {
    const r1 = newRun();
    const alt = launch("claude", claudeArgs(r1), { messages: [accepted], result: `${accepted}\n` });
    assert.equal(alt.status, 1);
    assert.match(report(r1).erreurs.join("\n"), /≠ dernière livraison contrôlée/);
    const refused = accepted.replace(/(\*\*Scène \d — [^*\n]+\*\*)\n/g, "$1  \n");
    assert.equal(runStrict(refused).resultat, "rejetee");
    const r2 = newRun();
    const res = launch("claude", claudeArgs(r2), { messages: [refused] });
    assert.equal(res.status, 1);
    assert.deepEqual(decisions(res.stdout), ["block", "block", "continue"]);
    assert.match(report(r2).erreurs.join("\n"), /« borne_atteinte »/);
  });

  test("CLI en échec (code 7) : lanceur code 1, même si la réponse se vérifie", () => {
    const r = newRun();
    const res = launch("codex", codexArgs(r), { items: steps(accepted), messages: [accepted], exit: 7 });
    assert.equal(res.status, 1);
    assert.match(res.stderr, /réponse non livrée \(code 1\) : codex : code 7/);
    assert.equal(report(r).verdict, "appliquee");
  });

  test("refus avant lancement (code 2, CLI non lancée, aucun dossier créé)", () => {
    const existing = mkdtempSync(join(base, "existe-"));
    const quoted = join(base, 'a"b');
    const fresh = (n) => join(base, `neuf-${n}`);
    const cases = [
      ["codex", ["--traces", existing, "--root", REPO, "--bin", fake, "--", "x"]],
      ["codex", ["--traces", join(quoted, "gate"), "--root", REPO, "--bin", fake, "--", "x"]],
      ["claude", ["--traces", fresh(1), "--root", `${REPO}:${dir}`, "--bin", fake, "--", "-p", "x", "--output-format", "stream-json"]],
      ["claude", ["--traces", fresh(2), "--bin", fake, "--", "-p", "x", "--output-format", "stream-json"]],
      ["claude", ["--traces", fresh(3), "--root", REPO, "--bin", fake, "--", "-p", "x"]],
      ["claude", ["--traces", fresh(4), "--root", REPO, "--bin", fake, "--", "-p", "x", "--output-format=json"]],
      ["gemini", ["--traces", fresh(5), "--root", REPO, "--", "x"]],
    ];
    for (const [cli, args] of cases) {
      const res = launch(cli, args, { messages: ["x"] });
      assert.equal(res.status, 2, `${cli} ${args.join(" ")}\n${res.stderr}`);
      assert.equal(res.stdout, "");
      assert.match(res.stderr, /usage : editorial-review-native\.sh/);
    }
    for (const n of [1, 2, 3, 4, 5]) assert.equal(existsSync(fresh(n)), false);
    assert.equal(existsSync(join(quoted, "gate")), false);
  });

  // Voie Claude Wiki : le flux natif va dans <traces>/claude-stream.jsonl, stdout ne porte que le
  // Markdown validé (ou rien).
  const wikiArgs = (r, extra = []) => ["--traces", r.traces, "--root", REPO, "--root", dir, "--bin", fake, "--", "-p", "invite figée", "--output-format", "stream-json", "--verbose", ...extra];
  const wikiFlux = (r) => readFileSync(join(r.traces, "claude-stream.jsonl"), "utf8");
  const wikiDecisions = (r) =>
    hooks(wikiFlux(r)).map((h) => {
      if (!h.stdout) return `code ${h.status}`;
      const o = JSON.parse(h.stdout);
      if (o.continue === false) return `${o.hookSpecificOutput.permissionDecision}+arret`;
      // Nouvelle forme livrée : document contrôlé en entrée effective (updatedInput).
      return o.hookSpecificOutput?.permissionDecision ?? (o.hookSpecificOutput?.updatedInput ? "updatedInput" : "continue");
    });
  const lastResult = (r) => wikiFlux(r).trimEnd().split("\n").map((l) => JSON.parse(l)).at(-1);

  test("claude-wiki : hook PreToolUse de session, schéma imposé, flux natif hors stdout ; stdout = Markdown validé à l'octet : code 0 ; partielle : code 3", () => {
    const r = newRun();
    const res = launch("claude-wiki", wikiArgs(r), { messages: [accepted] }, { EDITORIAL_REVIEW_JOURNAL: "/ne/doit/pas/passer.jsonl" });
    assert.equal(res.status, 0, res.stderr);
    assert.equal(res.stdout, accepted);
    const [h] = hooks(wikiFlux(r));
    assert.equal(h.argv[0], "--settings");
    assert.deepEqual(JSON.parse(h.argv[1]), { hooks: { PreToolUse: [{ matcher: "StructuredOutput", hooks: [{ type: "command", command: `'${node}' '${GATE}' --env` }] }] } });
    assert.equal(h.argv[2], "--json-schema");
    // Schéma natif imposé : objet racine plat (la CLI refuse oneOf à la racine), segments et
    // manifeste, ou la forme historique markdown (chaîne) ; exclusivité contrôlée par la garde.
    // Consigne de transport générique dans ses descriptions ; l'invite de l'appelant passe telle
    // quelle, rien n'y est ajouté.
    const schema = JSON.parse(h.argv[3]);
    assert.deepEqual(schema, WIKI_SCHEMA);
    assert.deepEqual([schema.type, Object.keys(schema.properties), schema.properties.markdown.type, "required" in schema, schema.additionalProperties], ["object", ["segments", "manifeste", "markdown"], "string", false, false]);
    // Chaque segment : union de trois formes fermées, un seul champ chaîne requis chacune.
    assert.deepEqual([schema.properties.segments.type, schema.properties.segments.items.anyOf.map((f) => [f.additionalProperties, ...Object.keys(f.properties), ...f.required]), schema.properties.manifeste.type], ["array", [[false, "texte", "texte"], [false, "original", "original"], [false, "proposition", "proposition"]], "object"]);
    assert.equal(["oneOf", "anyOf", "allOf"].some((k) => k in schema), false);
    assert.ok(schema.properties.markdown.description.endsWith(`Chaîne opaque : ${WIKI_ENCODAGE}.`));
    assert.match(schema.description, /^Seul canal de livraison de la réponse finale : un appel à StructuredOutput\. .*Forme attendue : les deux champs segments et manifeste, sans autre champ .*Forme historique, encore admise : le seul champ markdown, réponse entière\. Jamais les deux formes dans un même appel\./);
    // Générique : aucune barre oblique inverse, aucun texte de fixture ni caractère particulier.
    assert.doesNotMatch(JSON.stringify(schema), /\\\\|Scène|filtre|insécable|u00a0|u202f|[  ]/i);
    assert.deepEqual(h.argv.slice(4), ["-p", "invite figée", "--output-format", "stream-json", "--verbose"]);
    assert.deepEqual(h.env, { traces: r.traces, roots: `${REPO}:${dir}`, journal: null, transport: "structured_output", structure: join(r.traces, "claude-stream.jsonl") });
    assert.deepEqual(wikiDecisions(r), ["continue"]);
    assert.equal(readFileSync(join(r.traces, "reponse-finale.txt"), "utf8"), accepted);
    assert.equal(report(r).verdict, "appliquee");
    assert.match(res.stderr, /réponse finale vérifiée, code 0/);
    const text = partialText();
    const r3 = newRun();
    const p = launch("claude-wiki", wikiArgs(r3), { messages: [text] });
    assert.equal(p.status, 3, p.stderr);
    assert.equal(p.stdout, text);
    assert.ok(text.endsWith("```\n"));
  });

  test("claude-wiki : reprise puis livraison dans la même session : deny, puis continue ; stdout = seule la version contrôlée", () => {
    const refused = accepted.replace(/(\*\*Scène \d — [^*\n]+\*\*)\n/g, "$1  \n");
    const r = newRun();
    const res = launch("claude-wiki", wikiArgs(r), { messages: [refused, accepted] });
    assert.equal(res.status, 0, res.stderr);
    assert.equal(res.stdout, accepted);
    assert.deepEqual(wikiDecisions(r), ["deny", "continue"]);
    assert.deepEqual(report(r).terminal_natif, { session_id: "fake-claude-wiki", tool_use_id: "toolu_fake_1", appels: ["toolu_fake_0", "toolu_fake_1"] });
  });

  test("claude-wiki (R33) : fichier rendu par Read sans entrée dans lectures[] : deny motivé, entrée ajoutée, livrée et vérifiée : code 0 ; omission maintenue : borne, code 1, stdout vide", () => {
    const lu = join(mkdtempSync(join(base, "lus-")), "annexe.md");
    writeFileSync(lu, LU);
    const items = readOf("fake-claude-wiki", "toolu_read_1", lu).map((e) => JSON.stringify(e));
    const b = unchangedBlock(SCENES);
    b.lectures.push({ chemin: lu, plages: ["1-5"], masquees: [], sections: ["toutes"], tronque: false });
    const complet = output(b, `Brouillon relu, inchangé :\n\n${SCENES}`);
    const r = newRun();
    const res = launch("claude-wiki", wikiArgs(r), { items, messages: [accepted, complet] });
    assert.equal(res.status, 0, res.stderr);
    assert.equal(res.stdout, complet);
    assert.deepEqual(wikiDecisions(r), ["deny", "continue"]);
    const [h] = hooks(wikiFlux(r));
    assert.equal(h.env.structure, join(r.traces, "claude-stream.jsonl"));
    const reason = JSON.parse(h.stdout).hookSpecificOutput.permissionDecisionReason;
    assert.ok(reason.includes(`  - ${lu} : 1 lecture(s) Read réussie(s) (toolu_read_1), lignes rendues 1-5\n`), reason);
    assert.doesNotMatch(reason, /témoin/);
    assert.equal(report(r).verdict, "appliquee");
    const rb = newRun();
    const bloque = launch("claude-wiki", wikiArgs(rb), { items, messages: [accepted] });
    assert.deepEqual([bloque.status, bloque.stdout], [1, ""]);
    assert.deepEqual(wikiDecisions(rb), ["deny", "deny", "deny+arret"]);
  });

  // Nouvelle forme : entrée brute de l'appel (segments et manifeste) ; la CLI factice applique
  // updatedInput comme 2.1.332 (structured_output = entrée effective, tool_use = entrée brute).
  const accS = () => ({ segments: [{ texte: "Brouillon relu, inchangé :\n\n" }, { original: "r1" }], manifeste: unchangedBlock(SCENES) });
  const brk = (s) => s.replace(/(\*\*Scène \d — [^*\n]+\*\*)\n/g, "$1  \n");
  const refusedS = () => ({ segments: [{ texte: `Brouillon relu, inchangé :\n\n${brk(SCENES)}` }], manifeste: unchangedBlock(SCENES) });

  test("claude-wiki, nouvelle forme : document composé par la garde en entrée effective (updatedInput) ; stdout = document à l'octet : code 0 ; partielle par références : code 3 ; reprise puis livraison, formes successives", () => {
    const r = newRun();
    const res = launch("claude-wiki", wikiArgs(r), { messages: [accS()] });
    assert.equal(res.status, 0, res.stderr);
    assert.equal(res.stdout, accepted);
    assert.deepEqual(wikiDecisions(r), ["updatedInput"]);
    const ev = wikiFlux(r).trimEnd().split("\n").map((l) => JSON.parse(l));
    assert.deepEqual(ev.find((e) => e.type === "assistant").message.content[0].input, accS());
    assert.deepEqual(hooks(wikiFlux(r))[0].argv.slice(4), ["-p", "invite figée", "--output-format", "stream-json", "--verbose"]);
    assert.deepEqual([lastResult(r).structured_output, lastResult(r).result], [{ markdown: accepted }, JSON.stringify({ markdown: accepted })]);
    assert.equal(readFileSync(join(r.traces, "reponse-finale.txt"), "utf8"), accepted);
    assert.equal(report(r).verdict, "appliquee");
    assert.match(res.stderr, /réponse finale vérifiée, code 0/);
    // Partielle : original et proposition affichés par référence, insécables comprises.
    const pb = block({ etat: "partielle" });
    pb.relectures[0].original.sha256 = null;
    pb.conditions.C2 = { etat: "non_remplie", manque: "aucun outil d'exécution pour calculer le sha256" };
    const partS = { segments: [{ texte: "Brouillon :\n\n" }, { original: "r1" }, { texte: "\n\nProposition :\n\n" }, { proposition: "r1" }, { texte: "\n\nRelecture partielle, C2 non remplie." }], manifeste: pb };
    const r3 = newRun();
    const p = launch("claude-wiki", wikiArgs(r3), { messages: [partS] });
    assert.equal(p.status, 3, p.stderr);
    assert.equal(p.stdout, partialText());
    // Reprise puis livraison : nouvelle forme, puis formes successives différentes.
    const refused = brk(accepted);
    assert.equal(wikiRender(refusedS()).markdown, refused);
    for (const [messages, decided] of [
      [[refusedS(), accS()], ["deny", "updatedInput"]],
      [[refused, accS()], ["deny", "updatedInput"]],
      [[refusedS(), accepted], ["deny", "continue"]],
    ]) {
      const q = newRun();
      const out = launch("claude-wiki", wikiArgs(q), { messages });
      assert.equal(out.status, 0, out.stderr);
      assert.equal(out.stdout, accepted);
      assert.deepEqual(wikiDecisions(q), decided);
      assert.deepEqual(report(q).terminal_natif, { session_id: "fake-claude-wiki", tool_use_id: "toolu_fake_1", appels: ["toolu_fake_0", "toolu_fake_1"] });
    }
  });

  test("claude-wiki, nouvelle forme : borne (arrêt natif), forme invalide ou mixte (arrêt), CLI qui ignore updatedInput : code 1, stdout vide", () => {
    const cases = [
      [{ messages: [refusedS()] }, ["deny", "deny", "deny+arret"]],
      [{ messages: [{ segments: [{ original: "r9" }], manifeste: unchangedBlock(SCENES) }] }, ["deny+arret"]],
      [{ messages: [{ markdown: accepted, ...accS() }] }, ["deny+arret"]],
      [{ messages: [accS()], ignoreUpdate: true }, ["updatedInput"]],
    ];
    for (const [cfg, decided] of cases) {
      const r = newRun();
      const res = launch("claude-wiki", wikiArgs(r), cfg);
      assert.equal(res.status, 1, res.stderr);
      assert.equal(res.stdout, "");
      assert.match(res.stderr, /réponse finale non extraite/);
      assert.deepEqual(wikiDecisions(r), decided);
      assert.equal(existsSync(join(r.traces, "reponse-finale.txt")), false);
    }
  });

  test("claude-wiki : refus jusqu'à la borne (arrêt natif), CLI qui n'honore pas l'arrêt, désaccord structured_output, résultat en erreur, hook absent, CLI en échec : code 1, stdout vide", () => {
    const refused = accepted.replace(/(\*\*Scène \d — [^*\n]+\*\*)\n/g, "$1  \n");
    // Borne : le troisième appel est refusé et la session arrêtée ; aucun structured_output.
    const rb = newRun();
    const b = launch("claude-wiki", wikiArgs(rb), { messages: [refused] });
    assert.equal(b.status, 1, b.stderr);
    assert.equal(b.stdout, "");
    assert.match(b.stderr, /réponse finale non extraite/);
    assert.deepEqual(wikiDecisions(rb), ["deny", "deny", "deny+arret"]);
    const fin = lastResult(rb);
    assert.deepEqual([fin.terminal_reason, "structured_output" in fin, fin.permission_denials.length], ["hook_stopped", false, 3]);
    assert.equal(existsSync(join(rb.traces, "reponse-finale.txt")), false);
    const cases = [
      // CLI qui laisse aboutir l'appel arrêté à la borne : historique et refus discordants.
      [{ messages: [refused], ignoreHook: [2] }, /historique de la garde \(1 reprise, 2 reprise, 3 borne_atteinte\)[\s\S]*livraison 3 refusée par la garde \(borne_atteinte\), mais l'appel toolu_fake_2 a abouti/, ["deny", "deny", "deny+arret"]],
      // CLI qui ignore l'arrêt : quatrième tentative, valide, refusée sans contrôle puis laissée aboutir.
      [{ messages: [refused, refused, refused, accepted], ignoreStop: true, ignoreHook: [3] }, /4 hors_borne[\s\S]*livraison 4 refusée par la garde \(hors_borne\), mais l'appel toolu_fake_3 a abouti/, ["deny", "deny", "deny+arret", "deny+arret"]],
      [{ messages: [accepted], structured: { markdown: `${accepted}\n` } }, null, ["continue"], /réponse finale non extraite/],
      [{ messages: [accepted], subtype: "error_during_execution", isError: true }, null, ["continue"], /réponse finale non extraite/],
      [{ messages: [accepted], noHook: true }, /aucune trace de la garde : hook PreToolUse:StructuredOutput non exécuté/, []],
      [{ messages: [accepted], exit: 7 }, null, ["continue"], /claude-wiki : code 7/],
    ];
    for (const [cfg, reportRe, decided, stderrRe] of cases) {
      const r = newRun();
      const res = launch("claude-wiki", wikiArgs(r), cfg);
      assert.equal(res.status, 1, `${JSON.stringify(cfg).slice(0, 80)}\n${res.stderr}`);
      assert.equal(res.stdout, "");
      assert.match(res.stderr, /réponse non livrée \(code 1\)/);
      if (stderrRe) assert.match(res.stderr, stderrRe);
      if (reportRe) assert.match(report(r).erreurs.join("\n"), reportRe);
      assert.deepEqual(wikiDecisions(r), decided);
    }
  });

  test("claude-wiki --help : aide d'usage sur stdout, code 0, sans lancer de CLI ni créer de trace ; garde --help", () => {
    for (const a of ["--help", "-h"]) {
      const res = spawnSync("bash", [LAUNCHER, a], { encoding: "utf8" });
      assert.equal(res.status, 0, res.stderr);
      assert.equal(res.stderr, "");
      assert.match(res.stdout, /editorial-review-native\.sh claude-wiki --traces <dossier neuf> --root <dossier>\.\.\./);
      assert.match(res.stdout, /claude-wiki : l'invite ne porte que la tâche/);
      assert.match(res.stdout, /Codes : 0 /);
    }
    const g = spawnSync(process.execPath, [GATE, "--help"], { encoding: "utf8" });
    assert.equal(g.status, 0);
    assert.match(g.stdout, /^usage : editorial-review-stop-gate\.mjs .*--transport structured_output.*--schema/);
  });

  test("claude-wiki : refus avant lancement (code 2) : --json-schema de l'appelant, sans stream-json ; voies claude et codex inchangées malgré EDITORIAL_REVIEW_TRANSPORT hérité", () => {
    for (const extra of [["--json-schema", "{}"], ["--json-schema={}"]]) {
      const r = newRun();
      const res = launch("claude-wiki", wikiArgs(r, extra), { messages: ["x"] });
      assert.equal(res.status, 2, res.stderr);
      assert.equal(res.stdout, "");
      assert.match(res.stderr, /claude-wiki : --json-schema.* refusé, le schéma de StructuredOutput est imposé par le lanceur/);
      assert.equal(existsSync(r.traces), false);
    }
    const r = newRun();
    const res = launch("claude-wiki", ["--traces", r.traces, "--root", REPO, "--bin", fake, "--", "-p", "x"], { messages: ["x"] });
    assert.equal(res.status, 2);
    assert.match(res.stderr, /claude-wiki sans --output-format stream-json/);
    const rc = newRun();
    const c = launch("claude", claudeArgs(rc), { messages: [accepted] }, { EDITORIAL_REVIEW_TRANSPORT: "structured_output" });
    assert.equal(c.status, 0, c.stderr);
    assert.equal(readFileSync(join(rc.traces, "claude-stream.jsonl"), "utf8"), c.stdout);
    assert.equal(JSON.parse(readFileSync(join(rc.traces, "livraison-1.json"), "utf8")).hook_event_name, "Stop");
    const rx = newRun();
    const x = launch("codex", codexArgs(rx), { items: steps(accepted), messages: [accepted] }, { EDITORIAL_REVIEW_TRANSPORT: "structured_output" });
    assert.equal(x.status, 0, x.stderr);
  });

  // Recette racine Codex qui exige la relecture appliquée (R32) : --exiger appliquee.
  const exiger = ["--exiger", "appliquee"];

  test("codex --exiger appliquee : partielle R32 refusée puis corrigée dans la même session, lectures numérotées au journal : code 0 ; exigence exportée au hook et passée à --verifier", () => {
    const r = newRun();
    const res = launch("codex", [...exiger, ...codexArgs(r)], { items: [...nlReads("item_r", readFiles()), ...steps(accepted)], messages: [r32Of(SCENES), accepted] });
    assert.equal(res.status, 0, res.stderr);
    assert.deepEqual(decisions(res.stdout), ["block", "continue"]);
    const [h1] = hooks(res.stdout);
    assert.deepEqual(h1.env, { traces: r.traces, roots: `${REPO}:${dir}`, journal: join(r.traces, "codex-exec.jsonl"), exige: "appliquee" });
    const motif = JSON.parse(h1.stdout).reason;
    assert.match(motif, /niveau « appliquee » exigé par l'appelant ; reprise 1 sur 2/);
    assert.match(motif, /- C1 : lectures\[0\] \.claude\/prompts\/_shared\/editorial-review\.md : aucune plage déclarée/);
    assert.deepEqual([report(r).verdict, report(r).exige], ["appliquee", "appliquee"]);
    assert.equal(readFileSync(join(r.traces, "reponse-finale.txt"), "utf8"), accepted);
    assert.match(res.stderr, /réponse finale vérifiée, code 0/);
  });

  test("codex --exiger appliquee, partielle maintenue : deux reprises, borne, code 1 ; sans --exiger : code 3 inchangé, EDITORIAL_REVIEW_EXIGE hérité sans effet", () => {
    const text = partialText();
    const r = newRun();
    const res = launch("codex", [...exiger, ...codexArgs(r)], { items: [...nlReads("item_r", readFiles()), ...steps(text)], messages: [text] });
    assert.equal(res.status, 1);
    assert.deepEqual(decisions(res.stdout), ["block", "block", "continue"]);
    assert.match(JSON.parse(hooks(res.stdout)[0].stdout).reason, /- C2 : /);
    const e = report(r).erreurs.join("\n");
    assert.match(e, /« borne_atteinte »/);
    assert.match(e, /niveau « appliquee » exigé par l'appelant : recontrôle de la réponse finale native partielle/);
    assert.match(res.stderr, /réponse non livrée \(code 1\) : vérification : code 1/);
    for (const env of [{}, { EDITORIAL_REVIEW_EXIGE: "appliquee" }]) {
      const rp = newRun();
      const p = launch("codex", codexArgs(rp), { items: steps(text), messages: [text] }, env);
      assert.equal(p.status, 3, p.stderr);
      assert.deepEqual(decisions(p.stdout), ["continue"]);
      assert.equal(hooks(p.stdout)[0].env.exige, undefined);
      assert.equal(report(rp).exige, undefined);
    }
  });

  test("--exiger refusé avant lancement (code 2, CLI non lancée) : niveau autre que appliquee ou vide, voies claude et claude-wiki", () => {
    const cases = [
      ["codex", (r) => ["--exiger", "partielle", ...codexArgs(r)], /--exiger partielle refusé : seul niveau admis, appliquee/],
      ["codex", (r) => ["--exiger", "", ...codexArgs(r)], /--exiger sans niveau/],
      ["claude", (r) => [...exiger, ...claudeArgs(r)], /--exiger refusé pour claude : voie codex seulement/],
      ["claude-wiki", (r) => [...exiger, ...wikiArgs(r)], /--exiger refusé pour claude-wiki : voie codex seulement/],
    ];
    for (const [cli, args, motif] of cases) {
      const r = newRun();
      const res = launch(cli, args(r), { messages: ["x"] });
      assert.equal(res.status, 2, `${cli}\n${res.stderr}`);
      assert.equal(res.stdout, "");
      assert.match(res.stderr, motif);
      assert.equal(existsSync(r.traces), false);
    }
    const aide = spawnSync("bash", [LAUNCHER, "--help"], { encoding: "utf8" });
    assert.equal(aide.status, 0);
    assert.ok(aide.stdout.includes("editorial-review-native.sh codex --exiger appliquee --traces <dossier neuf> --root <dépôt>"), aide.stdout);
  });
});
