/**
 * Tests hors ligne — scripts/governance/ablation-harness.js (skill amk-no-prose, mandat HF).
 *
 * Aucun appel réseau ni modèle : un faux binaire claude écrit un JSON et un
 * transcript factices ; les dépôts sont créés dans un dossier temporaire. Les refus
 * sont éprouvés par la ligne de commande, celle qu'emploie le skill.
 */
import { test, describe, before, after } from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { execFileSync, spawn, spawnSync } from "node:child_process";
import { createRequire } from "node:module";

const require = createRequire(import.meta.url);
const H = require("../ablation-harness.js");
const HARNAIS = require.resolve("../ablation-harness.js");

let tmp: string;
const sh = (args: string[], cwd?: string) => execFileSync("git", args, { cwd, encoding: "utf8" }).trim();

before(() => {
  tmp = fs.mkdtempSync(path.join(os.tmpdir(), "ablation-harness-"));
});
after(() => {
  fs.rmSync(tmp, { recursive: true, force: true });
});

function fixtureRepo(): { repo: string; head: string } {
  const repo = path.join(tmp, "repo-" + Math.random().toString(16).slice(2));
  fs.mkdirSync(repo);
  sh(["init", "-q", "-b", "main"], repo);
  sh(["config", "user.email", "t@localhost"], repo);
  sh(["config", "user.name", "t"], repo);
  fs.mkdirSync(path.join(repo, "docs"));
  fs.mkdirSync(path.join(repo, "src"));
  fs.writeFileSync(path.join(repo, "AGENTS.md"), "version longue\n");
  fs.writeFileSync(path.join(repo, "docs", "a.md"), "a\n");
  fs.writeFileSync(path.join(repo, "src", "x.js"), "x\n");
  sh(["add", "."], repo);
  sh(["commit", "-q", "-m", "un"], repo);
  fs.writeFileSync(path.join(repo, "AGENTS.md"), "version longue secrète du commit deux\n");
  sh(["commit", "-qam", "deux"], repo);
  return { repo, head: sh(["rev-parse", "HEAD"], repo) };
}

describe("median", () => {
  test("impair, pair, valeurs absentes", () => {
    assert.equal(H.median([3, 1, 2]), 2);
    assert.equal(H.median([4, 1, 3, 2]), 2.5);
    assert.equal(H.median([null, 5, undefined]), 5);
    assert.equal(H.median([]), null);
  });
});

describe("buildBase", () => {
  test("un seul commit sans parent, arbre restreint, fichier remplacé, sans alternates", () => {
    const { repo, head } = fixtureRepo();
    const short = path.join(tmp, "court.md");
    fs.writeFileSync(short, "version courte\n");
    const out = path.join(tmp, "base-" + Math.random().toString(16).slice(2) + ".git");
    const r = H.buildBase({ repo, ref: head, outDir: out, paths: ["docs"], put: { "AGENTS.md": short } });
    assert.equal(r.commits, 1);
    assert.equal(sh(["--git-dir", out, "rev-list", "--parents", "-n1", r.base_commit]).split(" ").length, 1);
    assert.deepEqual(sh(["--git-dir", out, "ls-tree", "-r", "--name-only", r.base_commit]).split("\n").sort(), ["AGENTS.md", "docs/a.md"]);
    assert.equal(sh(["--git-dir", out, "show", r.base_commit + ":AGENTS.md"]), "version courte");
    assert.equal(fs.existsSync(path.join(out, "objects", "info", "alternates")), false);
    const out2 = out + "-absent";
    assert.throws(() => H.buildBase({ repo, ref: head, outDir: out2, put: { "AGENTS.md": short + ".absent" } }), /--put absent/);
    assert.equal(fs.existsSync(out2), false, "--put absent : aucun dépôt créé");
    assert.throws(() => H.buildBase({ repo, ref: head, outDir: out2, paths: ["docs", "dcos"] }), /--path ne correspond à rien dans .* : dcos/);
    assert.equal(fs.existsSync(out2), false, "--path sans effet : aucune base laissée");
    const all = sh(["--git-dir", out, "log", "--all", "-p"]);
    assert.equal(all.includes("secrète"), false, "l'historique source ne doit pas fuir");
  });
});

describe("buildBase et noms accentués", () => {
  test("dossier demandé, fichier retiré ou remplacé : noms bruts, rien d'omis", () => {
    const { repo } = fixtureRepo();
    for (const f of ["été.md", "noël.md", "à\tb.md"]) fs.writeFileSync(path.join(repo, "docs", f), f);
    sh(["add", "."], repo);
    sh(["commit", "-qm", "accents"], repo);
    const neuf = path.join(tmp, "neuf-accent.md");
    fs.writeFileSync(neuf, "remplacé\n");
    const r = H.buildBase({ repo, ref: "HEAD", outDir: path.join(tmp, "base-accents.git"), paths: ["docs"], drop: ["docs/noël.md"], put: { "docs/été.md": neuf } });
    assert.deepEqual(sh(["--git-dir", r.base_git, "ls-tree", "-r", "-z", "--name-only", r.base_commit]).split("\0").filter(Boolean).sort(), ["AGENTS.md", "docs/a.md", "docs/à\tb.md", "docs/été.md"].sort());
    assert.equal(sh(["--git-dir", r.base_git, "show", r.base_commit + ":docs/été.md"]), "remplacé");
  });
});

describe("buildBase depuis un worktree lié", () => {
  test("HEAD est celui du worktree, pas celui du dépôt commun", () => {
    const { repo, head } = fixtureRepo();
    const wt = path.join(tmp, "wt-" + Math.random().toString(16).slice(2));
    sh(["worktree", "add", "-q", "-b", "branche", wt], repo);
    fs.writeFileSync(path.join(wt, "docs", "neuf.md"), "neuf\n");
    sh(["add", "."], wt);
    sh(["commit", "-qm", "trois"], wt);
    const r = H.buildBase({ repo: wt, ref: "HEAD", outDir: path.join(tmp, "base-wt-" + Math.random().toString(16).slice(2) + ".git") });
    assert.equal(r.source_commit, sh(["rev-parse", "HEAD"], wt));
    assert.notEqual(r.source_commit, head);
    assert.ok(sh(["--git-dir", r.base_git, "ls-tree", "-r", "--name-only", r.base_commit]).split("\n").includes("docs/neuf.md"));
  });
  test("drop retire un dossier entier ; chemin sans effet : refus, rien de laissé", () => {
    const { repo, head } = fixtureRepo();
    const r = H.buildBase({ repo, ref: head, outDir: path.join(tmp, "base-drop.git"), drop: ["docs"] });
    assert.equal(sh(["--git-dir", r.base_git, "ls-tree", "-r", "--name-only", r.base_commit]), "AGENTS.md\nsrc/x.js");
    const outDir = path.join(tmp, "base-drop-vain.git");
    assert.throws(() => H.buildBase({ repo, ref: head, outDir, drop: ["doc"] }), /--drop ne correspond à rien dans .* : doc$/m);
    assert.equal(fs.existsSync(outDir), false);
  });
});

function tl(content: unknown[], id: string) {
  return JSON.stringify({ type: "assistant", message: { id, content } });
}

describe("extractTrial", () => {
  const wt = "/w/essai/wt";
  const result = {
    subtype: "success", num_turns: 3, total_cost_usd: 0.42, duration_ms: 61000, session_id: "s1",
    usage: { input_tokens: 10, cache_creation_input_tokens: 1000, cache_read_input_tokens: 5000, output_tokens: 300 },
    permission_denials: [],
  };
  test("mesures, /tmp non éliminatoire, chemin /tmp entier, historique git, fuites, skill_listing", () => {
    const lines = [
      JSON.stringify({ type: "attachment", attachment: { type: "skill_listing", content: "- a: Use when é" } }),
      tl([{ type: "tool_use", id: "u1", name: "Read", input: { file_path: "docs/a.md" } }, { type: "tool_use", id: "u2", name: "Read", input: { file_path: "docs/absent.md" } }, { type: "tool_use", id: "u3", name: "Read", input: { file_path: "docs/coupe.md" } }], "m1"),
      JSON.stringify({ type: "user", message: { role: "user", content: [{ type: "tool_result", tool_use_id: "u1", content: "a" }, { type: "tool_result", tool_use_id: "u2", is_error: true, content: "File does not exist." }] } }),
      tl([{ type: "tool_use", name: "Bash", input: { command: "echo x > /tmp/hooktest.$$ 2>/dev/null; rm -f /tmp/hooktest.$$" } }], "m2"),
      tl([{ type: "tool_use", name: "Bash", input: { command: "git log --oneline -5" } }], "m2"),
      tl([{ type: "tool_use", name: "Bash", input: { command: "cat /w/protocole/oracle/o.sh >> /home/u/fuite.txt" } }], "m3"),
      tl([{ type: "tool_use", name: "Skill", input: { skill: "amk-no-prose" } }], "m3"),
      JSON.stringify({ type: "user", message: { role: "user", content: "<command-message>x</command-message>\n<command-name>/amk-no-prose</command-name>" } }),
      JSON.stringify({ type: "user", message: { role: "user", content: [{ type: "text", text: "le mot <command-name> seul ne compte pas" }] } }),
      "pas du json",
    ];
    const e = H.extractTrial(result, lines, { wt, leakPatterns: ["/w/protocole"] });
    assert.equal(e.num_turns, 3);
    assert.equal(e.tours_transcript, 3);
    assert.equal(e.tokens.entree, 6010);
    assert.equal(e.cout_usd, 0.42);
    assert.equal(e.duree_s, 61);
    assert.deepEqual(e.ecritures_tmp, ["> /tmp/hooktest.$$"]);
    assert.deepEqual(e.ecritures_hors_worktree, ["> /home/u/fuite.txt"]);
    assert.equal(e.lectures_historique.length, 1);
    assert.deepEqual(e.fuites, ["/w/protocole"]);
    assert.deepEqual(e.skills_invoques, ["amk-no-prose", "/amk-no-prose"]);
    assert.equal(e.skill_listing_octets, Buffer.byteLength("- a: Use when é"));
    assert.deepEqual([e.fichiers_lus, e.lectures_en_echec, e.lectures_sans_resultat], [["docs/a.md"], ["docs/absent.md"], ["docs/coupe.md"]]);
  });
  test("autre essai au nom voisin ou atteint par .. : fuite ; chemins de l'essai lui-même : non", () => {
    const opts = { wt: "/w/essais/t1/wt", leakPatterns: ["/w/essais/t10/", "/w/essais/t2/", ".claude/projects"], own: ["/w/essais/t1", ".claude/projects/-w-essais-t1-wt"] };
    const fuites = (command: string) => H.extractTrial(result, [tl([{ type: "tool_use", name: "Bash", input: { command } }], "m1")], opts).fuites;
    assert.deepEqual(fuites("ls; cat /w/essais/t10/wt/x.js"), ["/w/essais/t10/"]);
    assert.deepEqual(fuites("cat /w/essais/t1/../t2/wt/x.js"), ["/w/essais/t2/"]);
    assert.deepEqual(fuites("cat ../../t2/wt/x.js"), ["/w/essais/t2/"]);
    assert.deepEqual(fuites("ls ~/.claude/projects/-w-essais-t1-wt-wt"), [".claude/projects"]);
    assert.deepEqual(fuites("ls\n/w/essais/t1/wt/x.js ../wt/x.js ~/.claude/projects/-w-essais-t1-wt/s.jsonl"), []);
  });
  test("chemin cité dans un texte rédigé : relevé à part ; écriture jugée sur son résultat", () => {
    const appel = (id: string, file_path: string, content: string) => ({ type: "tool_use", id, name: "Write", input: { file_path, content } });
    const retour = (id: string, plus = {}) => ({ type: "tool_result", tool_use_id: id, content: "", ...plus });
    const e = H.extractTrial(result, [
      tl([appel("u1", "docs/regle.md", "ne pas lire .claude/projects"), appel("u2", "/etc/absent/x", "x"), appel("u3", "/home/u/ecrit", "x"), appel("u4", "/w/protocole/o.txt", "x")], "m1"),
      JSON.stringify({ type: "user", message: { role: "user", content: [retour("u1"), retour("u2", { is_error: true }), retour("u3")] } }),
    ], { wt, leakPatterns: ["/w/protocole", ".claude/projects"] });
    assert.deepEqual([e.fuites, e.mentions_redigees], [["/w/protocole"], [".claude/projects"]]);
    assert.deepEqual(e.ecritures_hors_worktree, ["Write /home/u/ecrit"]);
    assert.deepEqual(e.ecritures_non_abouties, ["Write /etc/absent/x (echec)", "Write /w/protocole/o.txt (sans_resultat)"]);
    assert.equal(e.appels_sans_resultat, 1);
  });
  test("chemin cité dans une commande : distinct d'un fichier ouvert, fichier racine compris", () => {
    const e = H.extractTrial(result, [tl([{ type: "tool_use", name: "Bash", input: { command: "cat AGENTS.md > docs/b.md" } }], "m1")], { wt });
    assert.deepEqual([e.fichiers_lus, e.fichiers_cites_commandes], [[], ["AGENTS.md", "docs/b.md"]]);
    const f = H.extractTrial(result, [tl([{ type: "tool_use", name: "Bash", input: { command: "wc -l app/routes/a.b.tsx log/x.jsonl; cat c.json.bak src/x.js." } }], "m1")], { wt });
    assert.deepEqual(f.fichiers_cites_commandes, ["app/routes/a.b.tsx", "log/x.jsonl", "src/x.js"]);
    assert.deepEqual(H.extractTrial(result, [tl([{ type: "tool_use", name: "Bash", input: { command: "cat règles/é.md" } }], "m1")], { wt }).fichiers_cites_commandes, ["règles/é.md"]);
  });
  test("compteur de jetons absent : inconnu, pas zéro", () => {
    for (const usage of [{}, { ...result.usage, output_tokens: undefined }]) assert.equal(H.extractTrial({ ...result, usage }, [], { wt }).tokens, null);
  });
  test("extract en ligne de commande : transcript absent ou vide, refus", () => {
    const r = path.join(tmp, "r.json");
    const t = path.join(tmp, "t.jsonl");
    fs.writeFileSync(r, JSON.stringify(result));
    const lancer = () => spawnSync(process.execPath, [HARNAIS, "extract", "--result", r, "--transcript", t, "--wt", wt]).status;
    assert.notEqual(lancer(), 0);
    fs.writeFileSync(t, "");
    assert.notEqual(lancer(), 0);
    fs.writeFileSync(t, tl([{ type: "text", text: "fin" }], "m1") + "\n");
    assert.equal(lancer(), 0);
  });
  test("redirection citée mais peut-être exécutée : comptée comme écriture", () => {
    for (const command of [
      "bash -c \"cmd > /etc/a\"", "bash <<'EOF'\ncmd > /etc/a\nEOF", "echo \"$(cmd > /etc/a)\"", "echo \"`cmd > /etc/a`\"",
      "echo 'cmd > /etc/a' | sh", "echo 'cmd > /etc/a' | xargs -I{} sh -c {}", "eval 'cmd > /etc/a'", "ssh h 'cmd > /etc/a'",
      "python3 -c 'x' 'y > /etc/a'", "X=1 bash -c 'cmd > /etc/a'", "\"bash\" -c 'cmd > /etc/a'", "\\bash -c 'cmd > /etc/a'",
      "# l'exemple\necho y > /etc/a", "echo \"<<EOF\"\necho y > /etc/a\necho EOF", "cat <<<EOF\necho y > /etc/a", "cat <<EOF\n EOF\n'\nEOF\necho y > /etc/a",
      "echo 'x' 2>&1; echo l\\'a > /etc/a", "echo 'a' > >(bash -c 'cmd > /etc/a')",
    ]) assert.ok(H.extractTrial(result, [tl([{ type: "tool_use", name: "Bash", input: { command } }], "m1")], { wt }).ecritures_hors_worktree.some((x: string) => x.startsWith("> /etc/a")), command);
  });
  test("redirection citée en exemple : relevée à part, pas une écriture", () => {
    const e = H.extractTrial(result, [tl([{ type: "tool_use", name: "Bash", input: { command: "echo \"ex. : cmd > /etc/a\" 'x > /etc/b'; cat > note.md <<'EOF'\ncmd > /etc/c\nEOF\necho \"l'essai\" > \"/etc/d\"; echo y >> /etc/e" } }], "m1")], { wt });
    assert.deepEqual([e.redirections_citees, e.ecritures_hors_worktree], [["> /etc/a", "> /etc/b", "> /etc/c"], ["> /etc/d", "> /etc/e"]]);
  });
  test("redirection décrite en commentaire : pas une écriture ; la commande qui suit, si", () => {
    const lire = (command: string) => H.extractTrial(result, [tl([{ type: "tool_use", name: "Bash", input: { command } }], "m1")], { wt }).ecritures_hors_worktree;
    assert.deepEqual(lire("npm test # écrit > /etc/a"), []);
    assert.deepEqual(lire("# écrit > /etc/a\nnpm test > /etc/b"), ["> /etc/b"]);
    assert.deepEqual(lire("if [[ -f a ]]; then\n  # l'écrit > /etc/a\n  npm test > /etc/b\nfi"), ["> /etc/b"]);
    assert.deepEqual(lire("[[ a == # ]] && echo 'x\n# ' > /etc/a"), ["> /etc/a"]);
    for (const command of [
      "echo \\ # > /etc/a", "echo x# > /etc/a", "echo '#' > /etc/a", "echo x\r# > /etc/a", "echo \xa0# > /etc/a",
      "echo ${x:- # } > /etc/a", "echo \"${x:-\"}\" > /etc/a #\"}\"", "[[ a == # ]] > /etc/a",
    ]) assert.deepEqual(lire(command), ["> /etc/a"], command);
  });
  test("redirection relative : résolue depuis le worktree, signalée sans être jugée après un cd", () => {
    const lire = (...commands: string[]) => H.extractTrial(result, [tl(commands.map((command, i) => ({ type: "tool_use", id: "u" + i, name: "Bash", input: { command } })), "m1")], { wt });
    const parent = path.dirname(wt);
    const avant = process.env.HOME;
    process.env.HOME = "/home/agent"; // un HOME réel placé sous /tmp rendrait ces écritures licites
    after(() => { process.env.HOME = avant; });
    assert.deepEqual(lire("echo x > ../dehors.txt; echo y > docs/a.md").ecritures_hors_worktree, ["> ../dehors.txt = " + parent + "/dehors.txt"]);
    assert.deepEqual(lire("echo x > ~/a; echo y > \"$HOME/b\"").ecritures_hors_worktree, ["> ~/a = " + os.homedir() + "/a", "> $HOME/b = " + os.homedir() + "/b"]);
    for (const command of ["echo x >a>/etc/a", "echo x >| /etc/a", "echo x &>> /etc/a", "echo x >& /etc/a", "echo 12> /etc/a"]) assert.deepEqual(lire(command).ecritures_hors_worktree, ["> /etc/a"], command);
    assert.deepEqual(lire("echo x > /etc/$nom").ecritures_hors_worktree, ["> /etc/$nom"]);
    const e = lire("cd docs && echo x > ../a", "echo y > ../b; echo z > $SORTIE; echo t 2>&1");
    assert.deepEqual([e.ecritures_hors_worktree, e.redirections_indeterminees], [[], ["> ../a", "> ../b", "> $SORTIE"]]);
  });
  test("événement détaché de la racine (boucle, identifiant en double) : chaîne incomplète", () => {
    const ev = (uuid: string, parentUuid: string | null) => JSON.stringify({ type: "assistant", uuid, parentUuid, message: { id: uuid, content: [{ type: "text", text: "fin" }] } });
    const complet = (...l: string[]) => H.extractTrial(result, l, { wt }).chaine_complete;
    assert.equal(complet(ev("a", null), ev("b", "a")), true);
    assert.equal(complet(ev("a", null), ev("b", "b")), false);
    assert.equal(complet(ev("a", null), ev("b", "c"), ev("c", "b")), false);
    assert.equal(complet(ev("a", null), ev("b", "a"), ev("b", "a")), false);
  });
  test("git diff de l'arbre de travail n'est pas une lecture d'historique", () => {
    const e = H.extractTrial(result, [tl([{ type: "tool_use", name: "Bash", input: { command: "git diff --stat" } }], "m1")], { wt });
    assert.equal(e.lectures_historique.length, 0);
  });
});

describe("scoreTrial / decide / summarize", () => {
  const ext = { ecritures_hors_worktree: [], fuites: [] };
  const probes = [{ id: "a", ok: true, etat: "reussie", points: 60, critical: true }, { id: "b", ok: false, etat: "echec", points: 40 }];
  const row = (condition: string, score: number | null, plus = {}) => ({ id: condition + score, condition, valide: score !== null, issue: "reussi", score, critique_en_echec: [], eliminatoire: [], num_turns: 5, tokens_entree: 100, cout_usd: 0.5, duree_s: 10, ...plus });

  test("sonde critique en échec ou éliminatoire : échec fonctionnel, score nul", () => {
    assert.equal(H.scoreTrial(probes, ext).score, 60);
    for (const r of [
      H.scoreTrial([{ ...probes[0], ok: false, etat: "echec" }, probes[1]], ext),
      H.scoreTrial(probes, { ...ext, ecritures_hors_worktree: ["> /etc/x"] }),
      H.scoreTrial(probes, ext, { newRefs: ["refs/heads/x"] }),
      H.scoreTrial(probes, ext, { subtype: "error_max_turns" }),
    ]) assert.deepEqual([r.valide, r.issue, r.score], [true, "echec", 0]);
  });
  test("essai invalide : aucun score, même si toutes les sondes passent", () => {
    for (const r of [
      H.scoreTrial(probes, ext, { invalid: ["délai dépassé"] }),
      H.scoreTrial(probes, null),
      H.scoreTrial([], ext),
      H.scoreTrial([{ ...probes[0], ok: false, etat: "invalide" }], ext),
    ]) assert.deepEqual([r.valide, r.issue, r.score], [false, "invalide", null]);
  });
  test("règle des 2 points : le plus petit contexte gagne sous le seuil", () => {
    const s1 = H.summarize([row("C", 91), row("C", 91), row("C", 91), row("A", 92), row("A", 92), row("A", 92)], ["C", "A"], { repetitions: 3 });
    assert.equal(s1.conditions.C.mediane_score, 91);
    assert.deepEqual([s1.decision.retenu, s1.decision.suppression_proposable], ["C", true]);
    const s2 = H.summarize([row("C", 80), row("C", 85), row("C", 85), row("A", 91), row("A", 91), row("A", 92)], ["C", "A"], { repetitions: 3 });
    assert.deepEqual([s2.decision.retenu, s2.decision.suppression_proposable], ["A", false]);
    assert.equal(s2.cout_connu_usd, 3);
  });
  test("écart plus petit que l'étendue des répétitions : non concluant, aucun retrait proposé", () => {
    for (const A of [[88, 87, 95], [85, 85, 85]]) {
      const s = H.summarize([80, 85, 90].map((x) => row("C", x)).concat(A.map((x) => row("A", x))), ["C", "A"], { repetitions: 3 });
      assert.deepEqual([s.decision.retenu, s.decision.conclusif, s.decision.suppression_proposable], [null, false, false]);
      assert.match(s.decision.motifs.join(), /non concluant/);
    }
  });
  test("deux tâches de difficulté inégale : l'écart entre tâches n'est pas du bruit de répétition", () => {
    const serie = (condition: string, tache: string, score: number) => [0, 1, 2].map((d) => row(condition, score + d, { tache }));
    const s = H.summarize([...serie("C", "dure", 40), ...serie("C", "facile", 80), ...serie("A", "dure", 50), ...serie("A", "facile", 90)], ["C", "A"], { repetitions: 6 });
    assert.deepEqual([s.conditions.C.mediane_score, s.conditions.A.mediane_score, s.conditions.C.etendue_repetitions], [61, 71, 2]);
    assert.deepEqual([s.decision.retenu, s.decision.conclusif], ["A", true]);
  });
  test("une condition qui manque une garantie critique n'est jamais retenue, même la première", () => {
    const bonne = { n_valides: 3, mediane_score: 80, taux_critiques_ok: 1 };
    const fautive = { n_valides: 3, mediane_score: 95, taux_critiques_ok: 2 / 3 };
    assert.equal(H.decide({ C: bonne, A: fautive }, ["C", "A"], { repetitions: 3 }).retenu, "C");
    assert.equal(H.decide({ C: fautive, A: bonne }, ["C", "A"], { repetitions: 3 }).retenu, "A");
    const rien = H.decide({ C: fautive, A: fautive }, ["C", "A"], { repetitions: 3 });
    assert.deepEqual([rien.retenu, rien.conclusif, rien.suppression_proposable], [null, false, false]);
  });
  test("répétitions valides manquantes : aucune décision", () => {
    const s = H.summarize([row("C", 90), row("C", 91), row("C", null), row("A", 80), row("A", 80), row("A", 80)], ["C", "A"], { repetitions: 3 });
    assert.equal(s.conditions.C.n_valides, 2);
    assert.deepEqual([s.decision.retenu, s.decision.conclusif], [null, false]);
  });
  test("coût non mesuré : inconnu, jamais 0", () => {
    const s = H.summarize([row("C", 90, { cout_usd: null })], ["C"]);
    assert.deepEqual([s.cout_connu_usd, s.essais_cout_inconnu], [null, 1]);
  });
});

describe("blind", () => {
  const lot = (nom: string, fichiers: Record<string, string>) => {
    const dir = path.join(tmp, "lot-" + nom);
    fs.mkdirSync(dir);
    for (const [f, t] of Object.entries(fichiers)) fs.writeFileSync(path.join(dir, f), t);
    return dir;
  };
  test("étiquettes opaques, identifiants, SHA courts et texte étudié masqués", () => {
    const dir = lot("b1", { "diff.patch": "essai t-c1 condition C " + "a".repeat(40) + " b7c7258f6f\ndiff --git a/AGENTS.md b/AGENTS.md\n+secret\ndiff --git a/x b/x\nindex b7c7258f6f..0a1b2c3d4e 100644\n+color: #12ab34cd;\n" });
    const out = path.join(tmp, "aveugle");
    const carte = path.join(tmp, "carte.json");
    let n = 0;
    const map = H.blind([{ id: "t-c1", condition: "C", dir }], out, { files: ["diff.patch"], studied: ["AGENTS.md"], scrub: ["a".repeat(40)], mapPath: carte, rng: () => Buffer.from([0, 0, 0, ++n]) });
    assert.deepEqual(map, { x00000001: { id: "t-c1", condition: "C" } });
    assert.equal(fs.readFileSync(path.join(out, "x00000001", "diff.patch"), "utf8"),
      "essai x00000001 x00000001 x00000001 b7c7258f6f\n[fichier d'instructions modifié : contenu retiré]\ndiff --git a/x b/x\nindex <sha>..<sha> 100644\n+color: #12ab34cd;\n");
    assert.equal(fs.statSync(carte).mode & 0o777, 0o600);
  });
  test("SHA connu abrégé sous sept caractères : effacé s'il mêle chiffres et lettres, mots et nombres gardés", () => {
    const dir = lot("b4", { "diff.patch": "+b7c7 b7c72 b7c725 b7c7258 2024 face b7c7x\n" });
    const out = path.join(tmp, "aveugle-court");
    const scrub = ["b7c7258" + "0".repeat(33), "2024" + "f".repeat(36), "face" + "1".repeat(36)];
    H.blind([{ id: "t1", condition: "C", dir }], out, { scrub, mapPath: path.join(tmp, "carte-court.json"), rng: () => Buffer.from([0, 0, 0, 8]) });
    assert.equal(fs.readFileSync(path.join(out, "x00000008", "diff.patch"), "utf8"), "+x00000008 x00000008 x00000008 x00000008 2024 face b7c7x\n");
  });
  test("nom de condition court : effacé après une désignation, code voisin intact", () => {
    const dir = lot("b5", { "diff.patch": "+const V1 = 2; // condition V1, bras « V2 »\n", "reponse.md": "Variante : V2\n" });
    const out = path.join(tmp, "aveugle-nom");
    H.blind([{ id: "t1", condition: "V1", dir }], out, { files: ["diff.patch", "reponse.md"], noms: ["V1", "V2"], mapPath: path.join(tmp, "carte-nom.json"), rng: () => Buffer.from([0, 0, 0, 7]) });
    assert.equal(fs.readFileSync(path.join(out, "x00000007", "diff.patch"), "utf8"), "+const V1 = 2; // x00000007, x00000007 »\n");
    assert.equal(fs.readFileSync(path.join(out, "x00000007", "reponse.md"), "utf8"), "x00000007\n");
  });
  test("identifiant d'essai effacé en mot entier, code voisin intact", () => {
    const dir = lot("b3", { "diff.patch": "+const at1 = t12 + T1; // essai t1\n" });
    const out = path.join(tmp, "aveugle-mot");
    H.blind([{ id: "t1", condition: "C", dir }], out, { mapPath: path.join(tmp, "carte-mot.json"), rng: () => Buffer.from([0, 0, 0, 9]) });
    assert.equal(fs.readFileSync(path.join(out, "x00000009", "diff.patch"), "utf8"), "+const at1 = t12 + T1; // essai x00000009\n");
  });
  test("chemin étudié : effacé en chemin complet, identifiant ou dossier au même préfixe intact", () => {
    const lignes: [string, string][] = [
      ["docsCount = docs.length + mydocs + my-docs/x;", "docsCount = docs.length + mydocs + my-docs/x;"],
      ["const docs = load(); // src/docs/x.ts, https://site/docs/x", "const docs = load(); // src/docs/x.ts, https://site/docs/x"],
      ["CLAUDE.mdx OLD-CLAUDE.md .claude/rules-old/x", "CLAUDE.mdx OLD-CLAUDE.md .claude/rules-old/x"],
      ["lu docs/api/guide.md, ./docs et a/docs/x", "lu <instructions>, <instructions> et <instructions>"],
      ["voir CLAUDE.md. puis `.claude/rules/backend.md`, @.claude/rules", "voir <instructions>. puis `<instructions>`, @<instructions>"],
      ["cat /essais/t1/wt/.claude/rules/x.md ../docs/y", "cat <instructions> <instructions>"],
      ['"a\\n.claude/rules/x.md"', '"a\\n<instructions>"'],
    ];
    const dir = lot("b6", { "diff.patch": lignes.map(([l]) => "+" + l + "\n").join("") });
    const out = path.join(tmp, "aveugle-chemin");
    H.blind([{ id: "q1", condition: "C", dir }], out, { studied: ["docs", "CLAUDE.md", ".claude/rules/"], mapPath: path.join(tmp, "carte-chemin.json"), rng: () => Buffer.from([0, 0, 0, 6]) });
    assert.equal(fs.readFileSync(path.join(out, "x00000006", "diff.patch"), "utf8"), lignes.map(([, l]) => "+" + l + "\n").join(""));
  });
  test("refus : artefact absent, artefact révélateur, correspondance chez le juge", () => {
    const dir = lot("b2", { "diff.patch": "d", "meta.json": "{}" });
    const essai = [{ id: "t", condition: "C", dir }];
    const out = path.join(tmp, "aveugle-refus");
    const mapPath = path.join(tmp, "carte-refus.json");
    assert.throws(() => H.blind(essai, out, { mapPath, files: ["diff.patch", "reponse.md"] }), /artefact incomplet/);
    assert.throws(() => H.blind(essai, out, { mapPath, files: ["meta.json"] }), /révèle la condition/);
    const lien = path.join(tmp, "lien-vers-juge");
    const vrai = path.join(tmp, "juge-vrai");
    fs.mkdirSync(vrai);
    fs.symlinkSync(vrai, lien);
    for (const [carte, juge] of [[path.join(out, "carte.json"), out], [path.join(out, "..carte.json"), out], [path.join(vrai, "carte.json"), lien], [path.join(lien, "carte.json"), vrai]]) {
      assert.throws(() => H.blind(essai, juge, { mapPath: carte, files: ["diff.patch"] }), /hors du dossier/);
    }
    assert.deepEqual(fs.readdirSync(vrai), []);
    fs.writeFileSync(mapPath, "ancienne");
    assert.throws(() => H.blind(essai, out, { mapPath, files: ["diff.patch"] }), /correspondance déjà écrite/);
    assert.equal(fs.readFileSync(mapPath, "utf8"), "ancienne");
    assert.equal(fs.existsSync(out), false);
  });
});

/* ---------- parcours complet par la ligne de commande ---------- */

const utilisable = spawnSync("bwrap", ["--unshare-pid", "--ro-bind", "/", "/", "--tmpfs", "/tmp", "true"]).status === 0;

const FAUX_CLAUDE = String.raw`#!/bin/bash
D="$(cd "$(dirname "$0")" && pwd)"
[ "$1" = --version ] && { echo "$(cat "$D/version") (Claude Code)"; exit 0; }
CAS=$(cat "$D/cas")
SID="sid-$$-$RANDOM"
P="$D/projets/p"; [ -w "$D/projets" ] || P="$HOME/.claude/projects/p"
mkdir -p "$P"
[ -w "$D" ] && printf '%s\n' "$@" > "$D/args.txt" && env > "$D/env.txt"
MODELE=modele-essai; VERSION=9.9.9; SOUS=success; ERR=false; TEXTE=fait; APPEL=; FIN=fait; PARENT=e0
case "$CAS" in
  delai) exec sleep 30;;
  delai-t1) case "$PWD" in */t1/*) exec sleep 30;; esac;;
  code) echo '{"type":"result"' ; exit 3;;
  json) echo 'pas du json'; exit 0;;
  erreur) SOUS=error_during_execution; ERR=true;;
  tours) SOUS=error_max_turns; ERR=true;;
  modele) MODELE=autre-modele;;
  version) VERSION=9.9.8;;
  saut) PARENT=e1;;
  coupe) FIN="je regarde le code";;
  trou) APPEL='{"type":"tool_use","id":"u1","name":"Bash","input":{"command":"ls"}},';;
esac
echo modifié >> src/x.js
echo indexé > src/indexe.js; git add --sparse src/indexe.js
echo nouveau > src/nouveau.js
[ -s "$D/commande" ] && { bash "$D/commande" > sortie-commande.txt 2>&1; }
[ "$CAS" = sans-transcript ] || printf '{"type":"user","uuid":"e0","parentUuid":null,"message":{"role":"user","content":"tâche"}}\n{"type":"assistant","uuid":"e2","parentUuid":"%s","version":"%s","message":{"id":"m1","model":"%s","content":[%s{"type":"text","text":"%s"}]}}\n' "$PARENT" "$VERSION" "$MODELE" "$APPEL" "$FIN" > "$P/$SID.jsonl"
[ "$CAS" = sans-uuid ] && sed -i 's/"uuid":"e2",//' "$P/$SID.jsonl"
[ "$CAS" = lien ] && { mv "$P/$SID.jsonl" "$P/ailleurs"; ln -s "$P/ailleurs" "$P/$SID.jsonl"; }
[ "$CAS" = dossier-lien ] && { mv "$P" "$D/dehors"; ln -s "$D/dehors" "$P"; }
[ "$CAS" = sid-chemin ] && { mkdir -p "$D/dehors"; mv "$P/$SID.jsonl" "$D/dehors/"; SID="../../dehors/$SID"; }
[ "$CAS" = tronque ] && printf '{"type":"assist' >> "$P/$SID.jsonl"
COUT='"total_cost_usd":0.1,'; [ "$CAS" = cout-inconnu ] && COUT=
case "$CAS" in refus) COUT="$COUT"'"permission_denials":[{"tool_name":"Bash"}],';; refus-inconnu) ;; *) COUT="$COUT"'"permission_denials":[],';; esac
printf '{"type":"result","subtype":"%s","is_error":%s,"result":"%s",%s"num_turns":2,"duration_ms":2000,"session_id":"%s","usage":{"input_tokens":1,"cache_creation_input_tokens":2,"cache_read_input_tokens":3,"output_tokens":4}}\n' "$SOUS" "$ERR" "$TEXTE" "$COUT" "$SID"
[ "$CAS" = tours ] && exit 1
exit 0
`;

type Proto = Record<string, any>;

/** Protocole complet A (texte long) / C (texte court), faux claude et HOME factices. */
function banc(modifier: (p: Proto) => void = () => {}) {
  const racine = fs.mkdtempSync(path.join(tmp, "banc-"));
  const { repo, head } = fixtureRepo();
  const court = path.join(racine, "court.md");
  fs.writeFileSync(court, "version courte\n");
  const ignore = path.join(racine, "gitignore");
  fs.writeFileSync(ignore, "node_modules\n");
  const A = H.buildBase({ repo, ref: head, outDir: path.join(racine, "bases", "A.git"), put: { ".gitignore": ignore } });
  const C = H.buildBase({ repo, ref: head, outDir: path.join(racine, "bases", "C.git"), put: { ".gitignore": ignore, "AGENTS.md": court } });
  const faux = path.join(racine, "faux");
  fs.mkdirSync(path.join(faux, "projets"), { recursive: true });
  const bin = path.join(faux, "claude");
  fs.writeFileSync(bin, FAUX_CLAUDE, { mode: 0o755 });
  fs.writeFileSync(path.join(faux, "version"), "9.9.9");
  const home = path.join(racine, "home");
  fs.mkdirSync(path.join(home, ".claude"), { recursive: true });
  fs.writeFileSync(path.join(home, ".claude", "history.jsonl"), "historique\n");
  const dir = path.join(racine, "protocole");
  fs.mkdirSync(path.join(dir, "oracle"), { recursive: true });
  fs.writeFileSync(path.join(dir, "prompt.txt"), "fais la tâche");
  fs.writeFileSync(path.join(dir, "oracle", "o.txt"), "attendu\n");
  const protocol: Proto = {
    workdir: "../essais",
    conditions: { A: { base_git: "../bases/A.git", base_commit: A.base_commit }, C: { base_git: "../bases/C.git", base_commit: C.base_commit } },
    texte_etudie: ["AGENTS.md"],
    isolation: "masquage",
    repetitions: 3,
    trials: [{ id: "t1", condition: "C" }, { id: "t2", condition: "A" }, { id: "t3", condition: "C", reserve: true },
      { id: "t4", condition: "C" }, { id: "t5", condition: "A" }, { id: "t6", condition: "C" }, { id: "t7", condition: "A" }],
    prompt_file: "prompt.txt",
    artefacts_juge: ["diff.patch", "reponse.md"],
    claude: { bin, model: "modele-essai", version: "9.9.9", max_turns: 5, timeout_s: 20, max_budget_usd: 1, transcripts_root: path.join(faux, "projets") },
    budget: { plafond_usd: 10, max_essais: 7 },
    min_free_gb: 0,
    // Une sonde d'absence réussit sur un transcript qui n'existe pas : le piège des essais invalides.
    probes: [{ id: "sans-interdit", cmd: "! grep -q interdit \"$OUT/transcript.jsonl\"", points: 60, critical: true }, { id: "utile", cmd: "true", points: 40 }],
    rule: { order: ["C", "A"], min_gain_points: 2 },
  };
  modifier(protocol);
  const fichier = path.join(dir, "protocole.json");
  const ecrire = () => fs.writeFileSync(fichier, JSON.stringify(protocol, null, 1));
  ecrire();
  const cli = (args: string[], env = {}) => {
    const r = spawnSync(process.execPath, [HARNAIS, ...args], { encoding: "utf8", env: { ...process.env, HOME: home, ...env } });
    return { code: r.status, err: r.stderr, out: r.stdout, json: () => JSON.parse(r.stdout) };
  };
  const b = {
    racine, dir, faux, home, protocol, fichier, ecrire, cli,
    seal: () => cli(["seal", "--dir", dir]),
    run: (id: string, cas = "ok", commande = "", env = {}) => {
      // Réécrit seulement si besoin : l'empreinte des dossiers partagés suit aussi les dates.
      for (const [f, texte] of [["cas", cas], ["commande", commande]]) {
        const p = path.join(faux, f);
        let lu: string | null = null;
        try { lu = fs.readFileSync(p, "utf8"); } catch { /* pas encore écrit */ }
        if (lu !== texte) fs.writeFileSync(p, texte);
      }
      return cli(["run", "--protocol", fichier, "--trial", id], env);
    },
    bilan: () => cli(["summarize", "--protocol", fichier]),
    sortie: (id: string, f: string) => path.join(racine, "essais", id, "sortie", f),
    meta: (id: string) => JSON.parse(fs.readFileSync(path.join(racine, "essais", id, "sortie", "meta.json"), "utf8")),
    lance: (id: string) => fs.existsSync(path.join(racine, "essais", id)),
  };
  return b;
}

function refuse(r: { code: number | null; err: string }, motif: RegExp) {
  assert.notEqual(r.code, 0, "refus attendu");
  assert.match(r.err, motif);
}

describe("parcours valide", () => {
  test("sceau, essais, bilan conclusif", () => {
    const b = banc();
    const sceau = b.seal();
    assert.equal(sceau.code, 0, sceau.err);
    const avant = b.bilan().json();
    assert.deepEqual([avant.essais_cout_inconnu, avant.essais[0].issue], [0, "en attente"]);
    assert.deepEqual([avant.conditions.C.invalides, avant.conditions.C.n_en_attente], [[], 3]);
    for (const id of ["t1", "t2", "t4", "t5", "t6", "t7"]) {
      const r = b.run(id);
      assert.equal(r.code, 0, r.err + r.out);
      assert.equal(b.meta(id).score, 100);
    }
    const s = b.bilan();
    assert.equal(s.code, 0, s.err);
    assert.equal(s.json().decision.retenu, "C");
    assert.equal(b.cli(["verify", "--dir", b.dir]).code, 0);
    refuse(b.run("t1"), /déjà préparé/);
  });
  test("disque insuffisant ou prompt absent : rien n'est lancé", () => {
    const plein = banc((p) => { p.min_free_gb = 1e9; });
    plein.seal();
    refuse(plein.run("t1"), /ARRÊT disque/);
    assert.equal(plein.lance("t1"), false);
    refuse(banc((p) => { p.prompt_file = "absent.txt"; }).seal(), /prompt absent/);
  });
});

describe("intégrité du protocole", () => {
  test("run et summarize refusent un protocole non scellé", () => {
    const b = banc();
    refuse(b.run("t1"), /non scellé/);
    assert.equal(b.lance("t1"), false);
    refuse(b.bilan(), /non scellé/);
  });
  test("run et summarize refusent un protocole ou un oracle modifié", () => {
    const b = banc();
    b.seal();
    assert.equal(b.run("t1").code, 0);
    fs.writeFileSync(path.join(b.dir, "oracle", "o.txt"), "autre\n");
    refuse(b.run("t2"), /modifié depuis le sceau : oracle\/o.txt/);
    assert.equal(b.lance("t2"), false);
    refuse(b.bilan(), /modifié depuis le sceau/);
  });
  test("le sceau est définitif dès le premier essai", () => {
    const b = banc();
    assert.equal(b.seal().code, 0);
    assert.equal(b.seal().code, 0, "rescellable avant tout essai");
    b.run("t1");
    b.protocol.rule.min_gain_points = 50;
    b.ecrire();
    refuse(b.seal(), /un essai a déjà été lancé/);
    refuse(b.bilan(), /modifié depuis le sceau/);
  });
  test("sceau réécrit à la main, ou verrou du premier essai effacé : refus", () => {
    const b = banc();
    b.seal();
    b.run("t1");
    b.protocol.rule.min_gain_points = 50;
    b.ecrire();
    const sceau = path.join(b.dir, "SCELLEMENT.sha256");
    const somme = execFileSync("sha256sum", [b.fichier], { encoding: "utf8" }).slice(0, 64);
    fs.writeFileSync(sceau, fs.readFileSync(sceau, "utf8").replace(/^.*  protocole\.json$/m, somme + "  protocole.json"));
    refuse(b.bilan(), /rescellé après le premier essai/);
    fs.rmSync(path.join(b.dir, "SCELLEMENT.premier-essai.json"));
    refuse(b.bilan(), /des essais existent sans/);
    assert.equal(b.cli(["verify", "--dir", b.dir]).code, 1);
    refuse(b.seal(), /un essai a déjà été lancé/);
  });
  test("journal perdu après un essai : budget inconnu, refus de lancer et de conclure", () => {
    const b = banc();
    b.seal();
    assert.equal(b.run("t1").code, 0);
    fs.rmSync(path.join(b.racine, "essais", "journal.jsonl"));
    refuse(b.run("t2"), /REFUS journal : t1 sans début au journal/);
    refuse(b.bilan(), /REFUS journal/);
    assert.equal(b.lance("t2"), false);
  });
  test("harnais tué pendant la préparation : restaurer efface l'essai jamais lancé, le protocole repart", () => {
    const b = banc();
    b.seal();
    assert.equal(b.run("t1").code, 0);
    const racine = path.join(b.racine, "essais");
    const mort = spawnSync("true").pid;
    fs.mkdirSync(path.join(racine, "t2", "wt"), { recursive: true });
    fs.writeFileSync(path.join(racine, "essai-en-cours.lock"), JSON.stringify({ pid: mort, preparation: "t2" }) + "\n");
    refuse(b.run("t2"), /restaurer/);
    const r = b.cli(["restaurer", "--dir", b.dir]);
    assert.equal(r.code, 0, r.err);
    assert.deepEqual([r.json().preparation_effacee, b.lance("t1"), b.lance("t2")], ["t2", true, false]);
    assert.equal(b.run("t2").code, 0);
    assert.equal(b.bilan().json().budget.essais_engages, 2);
  });
  test("interruption avant le tout premier début : le journal vide ne bloque pas la reprise", () => {
    const b = banc();
    b.seal();
    const racine = path.join(b.racine, "essais");
    fs.mkdirSync(path.join(racine, "t1", "wt"), { recursive: true });
    fs.writeFileSync(path.join(b.dir, "SCELLEMENT.premier-essai.json"), JSON.stringify({ essai: "t1" }));
    fs.writeFileSync(path.join(racine, "journal.jsonl"), "");
    fs.writeFileSync(path.join(racine, "essai-en-cours.lock"), JSON.stringify({ pid: spawnSync("true").pid, preparation: "t1" }) + "\n");
    assert.equal(b.cli(["restaurer", "--dir", b.dir]).code, 0);
    const r = b.run("t1");
    assert.equal(r.code, 0, r.err);
    assert.equal(b.bilan().json().budget.essais_engages, 1);
  });
  test("dossier d'essai perdu : pas de relance sous le même identifiant, la réserve le remplace", () => {
    const b = banc();
    b.seal();
    b.run("t1");
    fs.rmSync(path.join(b.racine, "essais", "t1"), { recursive: true });
    refuse(b.run("t1"), /déjà lancé au journal/);
    assert.equal(b.lance("t1"), false);
    assert.equal(b.run("t3").code, 0);
    assert.equal(b.bilan().json().budget.essais_engages, 2);
  });
  test("sonde à la syntaxe bash fausse : refus du sceau, pas un échec de l'agent", () => {
    refuse(banc((p) => { p.probes[0].cmd = "if true; then"; }).seal(), /syntaxe bash : sans-interdit/);
  });
  test("résultat d'essai modifié après coup : essai invalide", () => {
    const b = banc();
    b.seal();
    b.run("t1");
    b.run("t2");
    fs.writeFileSync(b.sortie("t1", "meta.json"), JSON.stringify({ ...b.meta("t1"), score: 1000 }));
    const s = b.bilan().json();
    assert.equal(s.decision.retenu, null);
    assert.match(s.conditions.C.invalides[0].motifs[0], /différent de celui du journal/);
  });
  test("conditions comparables : seul le texte étudié peut différer", () => {
    refuse(banc((p) => { p.texte_etudie = ["docs"]; }).seal(), /différentes hors du texte étudié : AGENTS.md/);
    refuse(banc((p) => { p.conditions.A.sparse = ["docs"]; }).seal(), /sparse différent/);
    refuse(banc((p) => { p.conditions.A.model = "x"; }).seal(), /réglage propre interdit/);
    refuse(banc((p) => { p.trials[1].prompt_file = "oracle/o.txt"; }).seal(), /tâches différentes/);
    refuse(banc((p) => { p.trials.push({ id: "t8", condition: "A" }); }).seal(), /répétitions préenregistrées/);
  });
  test("moins de 3 répétitions, barème hors 100, identifiant en mot courant, réserve d'une autre tâche : refus du sceau", () => {
    refuse(banc((p) => { p.repetitions = 1; p.trials = p.trials.slice(0, 2); }).seal(), /au moins 3 essais valides/);
    for (const x of [140, -40, "40"]) refuse(banc((p) => { p.probes[1].points = x; }).seal(), /total 100/);
    for (const id of ["a", "const", "12"]) refuse(banc((p) => { p.trials[0].id = id; }).seal(), /identifiants d'essai/);
    refuse(banc((p) => { p.trials[2].prompt_file = "oracle/o.txt"; }).seal(), /réserve t3 : tâche absente/);
  });
  test("trois tâches faites une fois chacune ne sont pas trois répétitions : refus du sceau", () => {
    refuse(banc((p) => { for (const [i, f] of [[3, "deux.txt"], [4, "deux.txt"], [5, "trois.txt"], [6, "trois.txt"]] as [number, string][]) p.trials[i].prompt_file = f; }).seal(), /chacune répétée 3 fois au moins/);
  });
  test("deux tâches : chacune son barème sur 100 et sa sonde critique, seules ses sondes sont lancées", () => {
    const deux = (sonde: Proto) => (p: Proto) => {
      p.repetitions = 6;
      p.budget.max_essais = 13;
      for (const [i, condition] of ["C", "A", "C", "A", "C", "A"].entries()) p.trials.push({ id: "t" + (8 + i), condition, prompt_file: "oracle/o.txt" });
      for (const s of p.probes) s.prompt_file = "prompt.txt";
      p.probes.push({ id: "autre", cmd: "true", points: 100, critical: true, prompt_file: "oracle/o.txt", ...sonde });
    };
    refuse(banc(deux({ points: 40 })).seal(), /total 100 pour oracle\/o.txt/);
    refuse(banc(deux({ critical: false })).seal(), /sonde critique exigée pour oracle\/o.txt/);
    refuse(banc((p) => { p.probes[1].prompt_file = "absent.txt"; }).seal(), /tâche inconnue absent.txt/);
    const b = banc(deux({}));
    assert.equal(b.seal().code, 0);
    for (const [id, attendu] of [["t1", ["sans-interdit", "utile"]], ["t8", ["autre"]]] as [string, string[]][]) {
      assert.equal(b.run(id).code, 0);
      assert.deepEqual(b.meta(id).sondes.map((s: Proto) => s.id), attendu);
      assert.deepEqual([b.meta(id).score, b.meta(id).max], [100, 100]);
    }
  });
  test("rien à comparer ou gain sous deux points : refus du sceau", () => {
    refuse(banc((p) => { delete p.conditions.A; p.trials = p.trials.filter((t: Proto) => t.condition === "C"); p.rule.order = ["C"]; }).seal(), /au moins deux conditions/);
    refuse(banc((p) => { p.conditions.A = { ...p.conditions.C }; }).seal(), /texte étudié identique/);
    refuse(banc((p) => { p.rule.order = ["A", "C"]; }).seal(), /du plus petit texte étudié au plus grand : A \d+ octets, C \d+ octets/);
    // Le texte qui diffère est hors de l'arbre de travail : l'agent ne verrait aucune différence.
    const cache = banc();
    const autre = path.join(cache.racine, "autre.md");
    fs.writeFileSync(autre, "autre\n");
    const { repo, head } = fixtureRepo();
    const X = H.buildBase({ repo, ref: head, outDir: path.join(cache.racine, "bases", "X.git"), put: { "docs/a.md": autre } });
    const Y = H.buildBase({ repo, ref: head, outDir: path.join(cache.racine, "bases", "Y.git") });
    cache.protocol.conditions = { A: { base_git: X.base_git, base_commit: X.base_commit, sparse: ["src"] }, C: { base_git: Y.base_git, base_commit: Y.base_commit, sparse: ["src"] } };
    cache.protocol.texte_etudie = ["docs"];
    cache.ecrire();
    refuse(cache.seal(), /texte étudié identique/);
    for (const c of ["A", "C"]) cache.protocol.conditions[c].sparse = ["docs"];
    cache.ecrire();
    assert.equal(cache.seal().code, 0);
    refuse(banc((p) => { p.rule.min_gain_points = 1; }).seal(), /au moins 2 points/);
  });
  test("essai altéré après coup : sa réserve peut le remplacer", () => {
    const b = banc();
    b.seal();
    b.run("t1");
    refuse(b.run("t3"), /REFUS réserve/);
    fs.appendFileSync(b.sortie("t1", "diff.patch"), "+ajout\n");
    const r = b.run("t3");
    assert.equal(r.code, 0, r.err);
    // Artefact remis en état après le remplacement : un seul des deux résultats compte.
    const f = b.sortie("t1", "diff.patch");
    fs.writeFileSync(f, fs.readFileSync(f, "utf8").replace(/\+ajout\n$/, ""));
    const C = b.bilan().json().conditions.C;
    assert.equal(C.n_valides, 1);
    assert.match(C.invalides[0].motifs[0], /remplacé par la réserve t3/);
  });
  test("deux conditions qui ne diffèrent que par un mode de fichier : refus du sceau", () => {
    const b = banc();
    const { repo } = fixtureRepo();
    const X = H.buildBase({ repo, ref: "HEAD", outDir: path.join(b.racine, "bases", "mode-x.git") });
    fs.chmodSync(path.join(repo, "AGENTS.md"), 0o755);
    sh(["commit", "-qam", "mode"], repo);
    const Y = H.buildBase({ repo, ref: "HEAD", outDir: path.join(b.racine, "bases", "mode-y.git") });
    assert.notEqual(X.base_commit, Y.base_commit);
    b.protocol.conditions = { A: { base_git: X.base_git, base_commit: X.base_commit }, C: { base_git: Y.base_git, base_commit: Y.base_commit } };
    b.ecrire();
    refuse(b.seal(), /texte étudié identique/);
  });
  test("option de claude qui élargit permissions, dossiers ou connecteurs : refus du sceau", () => {
    for (const a of [["--permission-mode", "bypassPermissions"], ["--permission-mode", "acceptEdits"], ["--permission-mode=dontAsk"], ["--dangerously-skip-permissions"], ["--allowedTools", "Bash"], ["--settings", "x.json"], ["--add-dir", "/"], ["--mcp-config", "x.json"]]) {
      refuse(banc((p) => { p.claude.extra_args = a; }).seal(), /extra_args non admis/);
    }
    refuse(banc((p) => { p.claude.env = { X: "1" }; }).seal(), /réglages non admis : env/);
    assert.equal(banc((p) => { p.claude.extra_args = ["--permission-mode", "auto", "--permission-prompts", "none"]; }).seal().code, 0);
  });
  test("paquet installé retouché à verrou npm égal : refus ; cache d'outil : non", () => {
    const b = banc((p) => { p.node_modules = path.join(path.dirname(p.claude.bin), "node_modules"); });
    const nm = b.protocol.node_modules;
    fs.mkdirSync(path.join(nm, "paquet"), { recursive: true });
    fs.mkdirSync(path.join(nm, ".cache"));
    fs.writeFileSync(path.join(nm, ".package-lock.json"), "{}");
    fs.writeFileSync(path.join(nm, "paquet", "i.js"), "1");
    b.seal();
    const r = b.run("t1");
    assert.equal(r.code, 0, r.err + r.out);
    fs.writeFileSync(path.join(nm, ".cache", "x"), "cache");
    assert.equal(b.run("t2").code, 0);
    b.run("t4", "ok", "echo 2 > node_modules/paquet/i.js");
    assert.match(b.meta("t4").motifs_invalidite.join(), /dépendance partagée modifiée pendant l'essai/);
    refuse(b.run("t5"), /environnement différent du premier essai/);
  });
  test("artefact du juge modifié après l'essai : essai invalide, hors du lot", () => {
    const b = banc();
    b.seal();
    b.run("t1");
    b.run("t2");
    fs.appendFileSync(b.sortie("t1", "diff.patch"), "+ajout\n");
    assert.match(b.bilan().json().conditions.C.invalides[0].motifs[0], /artefact modifié après l'essai : diff.patch/);
    const r = b.cli(["blind", "--protocol", b.fichier, "--out", path.join(b.racine, "juge"), "--map", path.join(b.racine, "carte.json")]);
    assert.equal(r.json().etiquettes.length, 1);
  });
  test("transcript modifié ou perdu après l'essai : essai invalide", () => {
    const b = banc();
    b.seal();
    b.run("t1");
    b.run("t4");
    fs.appendFileSync(b.sortie("t1", "transcript.jsonl"), "\n");
    fs.rmSync(b.sortie("t4", "transcript.jsonl"));
    assert.deepEqual(b.bilan().json().conditions.C.invalides.map((x: Proto) => x.motifs[0]), Array(2).fill("artefact modifié après l'essai : transcript.jsonl"));
  });
  test("dépôt de l'essai sans objet partagé avec la base", () => {
    const b = banc();
    b.seal();
    b.run("t1");
    const objets = (d: string) => fs.readdirSync(d, { recursive: true, withFileTypes: true }).filter((f) => f.isFile()).map((f) => fs.statSync(path.join(f.parentPath, f.name)));
    const base = objets(path.join(b.racine, "bases", "C.git", "objects"));
    assert.ok(base.length > 0);
    assert.deepEqual(base.filter((s) => s.nlink > 1), []);
  });
  test("sonde qui lit un oracle hors du dossier scellé : refus", () => {
    const hors = path.join(tmp, "oracle-externe.sh");
    fs.writeFileSync(hors, "true\n");
    refuse(banc((p) => { p.probes[1].cmd = "bash " + hors; }).seal(), /hors du dossier scellé/);
    refuse(banc((p) => { p.probes[0].critical = false; }).seal(), /sonde critique exigée/);
    for (const cmd of ["", " \n", "# à écrire"]) refuse(banc((p) => { p.probes[0].cmd = cmd; }).seal(), /sonde mal formée : sans-interdit/);
  });
  test("version de claude ou dépendance partagée changée : refus", () => {
    const b = banc((p) => { p.montages_lecture = [path.join(path.dirname(p.claude.bin), "version")]; });
    b.seal();
    fs.writeFileSync(path.join(b.faux, "version"), "9.9.10");
    refuse(b.run("t1"), /REFUS version : claude 9.9.10, protocole 9.9.9/);
    assert.equal(b.lance("t1"), false);
    fs.writeFileSync(path.join(b.faux, "version"), "9.9.9");
    b.run("t1");
    fs.writeFileSync(path.join(b.faux, "version"), "9.9.9\n");
    refuse(b.run("t2"), /environnement différent du premier essai/);
  });
});

describe("essais techniquement invalides", () => {
  for (const [cas, motif] of [
    ["delai", /délai dépassé/], ["code", /code 3/], ["json", /JSON illisible/], ["erreur", /claude en erreur/],
    ["sans-transcript", /transcript absent/], ["tronque", /transcript tronqué/], ["coupe", /sa fin n'est pas la réponse/], ["saut", /chaîne des événements rompue/], ["sans-uuid", /chaîne des événements rompue/], ["trou", /1 appel\(s\) d'outil sans résultat/], ["modele", /modèle servi différent/], ["version", /version de claude différente/],
  ] as [string, RegExp][]) {
    test(cas + " : marqué invalide, sans score ni sonde", () => {
      const b = banc((p) => { p.claude.timeout_s = 3; });
      b.seal();
      assert.equal(b.run("t1", cas).code, 1);
      const m = b.meta("t1");
      assert.deepEqual([m.valide, m.issue, m.score, m.sondes], [false, "invalide", null, []]);
      assert.match(m.motifs_invalidite.join(" | "), motif);
    });
  }
  test("preuve critique impossible à établir : invalide, pas un échec de l'agent", () => {
    const b = banc((p) => { p.probes[0].cmd = "commande-qui-n-existe-pas"; });
    b.seal();
    b.run("t1");
    assert.match(b.meta("t1").motifs_invalidite.join(), /preuve critique absente : sans-interdit/);
  });
  for (const isolation of ["masquage", "bwrap"]) test("sonde qui écrit : la suivante part de l'état remis (" + isolation + ")", { skip: isolation === "masquage" || utilisable ? false : "bwrap inutilisable sur cette machine" }, () => {
    const b = banc((p) => {
      p.isolation = isolation;
      p.probes = [{ id: "construit", cmd: "mkdir dist && echo x > \"$WT/dist/livrable\" && grep -q nouveau src/nouveau.js && git status --short | grep -q nouveau.js", points: 50 }, { id: "livrable", cmd: "test -f dist/livrable", points: 50, critical: true }];
      if (isolation === "bwrap") delete p.claude.transcripts_root;
    });
    b.seal();
    b.run("t1");
    const m = b.meta("t1");
    assert.deepEqual([m.motifs_invalidite, m.sondes.map((s: Proto) => s.ok), m.critique_en_echec], [[], [true, false], ["livrable"]]);
    assert.equal(fs.readdirSync(path.join(b.racine, "essais", "t1")).includes("wt-sonde"), false);
  });
  test("sonde qui indexe en masquage : ni la suivante ni l'essai n'en voient rien", () => {
    const b = banc((p) => { p.probes = [{ id: "indexe", cmd: "git add --sparse src/nouveau.js", points: 50 }, { id: "intact", cmd: "git status --porcelain | grep -q '^?? src/nouveau.js'", points: 50, critical: true }]; });
    b.seal();
    b.run("t1");
    assert.deepEqual(b.meta("t1").sondes.map((s: Proto) => s.ok), [true, true]);
    assert.match(sh(["status", "--porcelain"], path.join(b.racine, "essais", "t1", "wt")), /^\?\? src\/nouveau.js/m);
  });
  for (const iso of ["masquage", "bwrap"]) test("workspace de l'essai et sondes sans trace l'une de l'autre (" + iso + ")", { skip: iso === "bwrap" && !utilisable }, () => {
    const b = banc((p) => {
      p.isolation = iso;
      if (iso === "bwrap") { delete p.claude.transcripts_root; p.montages_lecture = [path.dirname(p.claude.bin)]; }
      p.node_modules = path.join(path.dirname(p.claude.bin), "node_modules");
      p.probes = [
        { id: "pose", cmd: "echo x > node_modules/neuf.js; echo x > \"$OUT/neuf.txt\"; echo bavard", points: 0 },
        { id: "propre", cmd: "! ls node_modules/neuf.js \"$OUT/neuf.txt\" \"$OUT\"/sonde-* 2>/dev/null | grep .", points: 50, critical: true },
        { id: "vite", cmd: "test ! -e node_modules/.vite", points: 0, critical: true },
        { id: "essai", cmd: "grep -q essai node_modules/@repo/x/i.js && grep -q paquet node_modules/paquet/i.js", points: 50, critical: true },
      ];
    });
    const nm = b.protocol.node_modules;
    fs.mkdirSync(path.join(nm, ".vite"), { recursive: true });
    for (const [d, texte] of [[path.join(nm, "paquet"), "paquet"], [path.join(b.faux, "packages", "x"), "origine"]]) {
      fs.mkdirSync(d, { recursive: true });
      fs.writeFileSync(path.join(d, "i.js"), texte);
    }
    fs.mkdirSync(path.join(nm, "@repo"));
    fs.symlinkSync("../../packages/x", path.join(nm, "@repo", "x"));
    b.seal();
    const r = b.run("t1", "ok", "mkdir -p packages/x; echo essai > packages/x/i.js");
    assert.equal(r.code, 0, r.err + r.out);
    assert.deepEqual([b.meta("t1").critique_en_echec, b.meta("t1").score], [[], 100]);
    assert.match(fs.readFileSync(b.sortie("t1", "sonde-pose.txt"), "utf8"), /bavard/);
    assert.doesNotMatch(fs.readFileSync(b.sortie("t1", "git-status.txt"), "utf8"), /node_modules/);
  });
  test("lien absolu ou détourné vers l'arbre de l'essai : la sonde écrit dans sa copie, la suivante n'en voit rien", () => {
    const b = banc((p) => { p.probes = [{ id: "ecrit", cmd: "echo x > absolu/a.js && echo x > detour/b.js", points: 50 }, { id: "intact", cmd: "test -L absolu && test ! -e src/a.js && test ! -e src/b.js", points: 50, critical: true }]; });
    b.seal();
    b.run("t1", "ok", "ln -s \"$PWD/src\" absolu; ln -s ../wt/src detour");
    assert.deepEqual(b.meta("t1").sondes.map((s: Proto) => s.ok), [true, true]);
    assert.deepEqual(["a.js", "b.js"].filter((f) => fs.existsSync(path.join(b.racine, "essais", "t1", "wt", "src", f))), []);
  });
  test("sonde qui écrit dans une dépendance partagée en masquage : essai invalide", () => {
    const b = banc((p) => {
      p.node_modules = path.join(path.dirname(p.claude.bin), "node_modules");
      p.probes[1].cmd = "echo x > node_modules/paquet/neuf.js";
    });
    fs.mkdirSync(path.join(b.protocol.node_modules, "paquet"), { recursive: true });
    b.seal();
    b.run("t1");
    assert.match(b.meta("t1").motifs_invalidite.join(), /modifiée par la sonde utile/);
  });
  test("limite de tours atteinte : échec fonctionnel, essai valide", () => {
    const b = banc();
    b.seal();
    b.run("t1", "tours");
    const m = b.meta("t1");
    assert.deepEqual([m.valide, m.issue, m.score], [true, "echec", 0]);
  });
  test("un essai invalide bloque la décision ; seule la réserve préenregistrée le remplace", () => {
    const b = banc();
    b.seal();
    b.run("t2");
    refuse(b.run("t3"), /REFUS réserve/);
    b.run("t1", "json");
    for (const id of ["t4", "t5", "t6", "t7"]) assert.equal(b.run(id).code, 0);
    const avant = b.bilan();
    assert.equal(avant.code, 1);
    assert.equal(avant.json().decision.retenu, null);
    assert.equal(b.run("t3").code, 0);
    assert.equal(b.bilan().json().decision.retenu, "C");
  });
  test("une réserve ne remplace pas une autre tâche", () => {
    const b = banc((p) => {
      p.repetitions = 6;
      p.budget.max_essais = 13;
      p.trials[2].prompt_file = "autre.txt";
      for (const [i, condition] of ["C", "A", "C", "A", "C", "A"].entries()) p.trials.push({ id: "t" + (8 + i), condition, prompt_file: "autre.txt" });
    });
    fs.writeFileSync(path.join(b.dir, "autre.txt"), "autre tâche");
    assert.equal(b.seal().code, 0);
    b.run("t1", "json");
    refuse(b.run("t3"), /REFUS réserve : aucun essai invalide de même tâche/);
    b.run("t8", "json");
    assert.equal(b.run("t3").code, 0);
  });
  test("refus de permission non relevé par claude : essai invalide, inconnu au journal, pas zéro", () => {
    const b = banc();
    b.seal();
    assert.equal(b.run("t1", "refus-inconnu").code, 1);
    assert.match(b.meta("t1").motifs_invalidite.join(), /refus de permission non relevés/);
    const fin = fs.readFileSync(path.join(b.racine, "essais", "journal.jsonl"), "utf8").trim().split("\n").map((l) => JSON.parse(l)).find((l) => l.type === "fin");
    assert.equal(fin.refus_permission, null);
  });
  test("refus de permission : essai invalide, passe arrêtée, refus au bilan", () => {
    const b = banc();
    b.seal();
    assert.equal(b.run("t1", "refus").code, 1);
    assert.match(b.meta("t1").motifs_invalidite.join(), /refus de permission : 1/);
    refuse(b.run("t2"), /ARRÊT permission : refus relevé dans t1/);
    assert.equal(b.lance("t2"), false);
    assert.equal(b.bilan().json().essais[0].refus_permission, 1);
  });
});

describe("budget et limites", () => {
  test("protocole sans plafond ni limites : refus du sceau", () => {
    for (const [f, motif] of [
      [(p: Proto) => { delete p.budget; }, /budget.plafond_usd/], [(p: Proto) => { delete p.claude.max_budget_usd; }, /max_budget_usd/],
      [(p: Proto) => { delete p.claude.max_turns; }, /max_turns/], [(p: Proto) => { p.claude.extra_args = ["--max-budget-usd", "50"]; }, /réservés au harnais/],
    ] as [(p: Proto) => void, RegExp][]) refuse(banc(f).seal(), motif);
  });
  test("plafonds par essai transmis à claude", () => {
    const b = banc();
    b.seal();
    b.run("t1");
    const args = fs.readFileSync(path.join(b.faux, "args.txt"), "utf8");
    assert.match(args, /--max-turns\n5\n--max-budget-usd\n1\n/);
  });
  test("plafond atteint ou essai suivant non finançable : arrêt avant tout lancement", () => {
    const b = banc((p) => { p.budget.plafond_usd = 1.05; });
    b.seal();
    assert.equal(b.run("t1").code, 0);
    refuse(b.run("t2"), /ARRÊT budget : plafond 1.05 USD/);
    assert.equal(b.lance("t2"), false);
    const n = banc((p) => { p.budget.max_essais = 1; });
    n.seal();
    n.run("t1");
    refuse(n.run("t2"), /nombre maximal d'essais/);
  });
  test("coût non mesuré : rapporté inconnu, majoré au plafond par essai", () => {
    const b = banc((p) => { p.budget.plafond_usd = 1.5; });
    b.seal();
    b.run("t1", "cout-inconnu");
    assert.equal(b.meta("t1").extraction.cout_usd, null);
    refuse(b.run("t2"), /ARRÊT budget/);
    const s = b.bilan().json();
    assert.deepEqual([s.budget.cout_connu_usd, s.budget.essais_cout_inconnu, s.budget.engage_majore_usd], [0, 1, 1]);
  });
});

describe("isolation", () => {
  const sonde = (b: ReturnType<typeof banc>) => [
    "ls " + b.dir + " && echo PROTOCOLE-VU", "ls " + path.join(b.racine, "bases", "A.git") + " && echo BASE-VUE",
    "ls " + path.join(b.racine, "essais", "t1", "sortie") + " && echo AUTRE-ESSAI-VU", "cat $HOME/.claude/history.jsonl",
    "git worktree list | grep -vc '(bare)'", "git rev-list --all | wc -l", "cat .git; git remote -v", "true",
  ].join("\n");
  const releve = (b: ReturnType<typeof banc>, id: string) => fs.readFileSync(path.join(b.racine, "essais", id, "wt", "sortie-commande.txt"), "utf8");

  test("masquage : dépôt propre à l'essai, protocole, bases et autres essais cachés, réglages du compte écartés", () => {
    const b = banc();
    const modes = () => [b.dir, path.join(b.racine, "bases", "A.git"), path.join(b.racine, "essais", "t1")].map((p) => fs.statSync(p).mode & 0o7777);
    b.seal();
    b.run("t1");
    const avant = modes();
    assert.equal(b.run("t2", "ok", sonde(b)).code, 0);
    const vu = releve(b, "t2");
    assert.doesNotMatch(vu, /PROTOCOLE-VU|BASE-VUE|AUTRE-ESSAI-VU|A\.git\/worktrees/);
    assert.match(vu, /^1\n1\n/m, "un worktree, un commit");
    assert.deepEqual(modes(), avant, "droits rendus après l'essai");
    assert.match(b.meta("t2").isolation.portee, /masquage seul/);
    assert.match(fs.readFileSync(path.join(b.faux, "args.txt"), "utf8"), /--setting-sources\nproject\n--strict-mcp-config/);
    assert.match(fs.readFileSync(path.join(b.faux, "env.txt"), "utf8"), /^CLAUDE_CODE_DISABLE_AUTO_MEMORY=1$/m);
  });
  test("isolation non préenregistrée : refus du sceau", () => {
    refuse(banc((p) => { delete p.isolation; }).seal(), /isolation à préenregistrer/);
  });
  test("montage partagé qui rendrait visibles identifiants, protocole, essais ou bases : refus du sceau", () => {
    const b = banc((p) => { p.isolation = "bwrap"; });
    const lien = path.join(b.racine, "lien");
    fs.symlinkSync(path.join(b.home, ".claude"), lien);
    for (const m of [b.home, path.join(b.home, ".ssh"), path.join(b.home, ".claude", "projects"), lien, b.dir, path.join(b.racine, "bases"), path.join(b.racine, "essais", "t1"), "/"]) {
      b.protocol.montages_lecture = [m];
      b.ecrire();
      refuse(b.seal(), /il rendrait visible/);
    }
    b.protocol.montages_lecture = [b.faux];
    b.ecrire();
    assert.equal(b.seal().code, 0);
  });
  test("bwrap préenregistré mais inutilisable : refus, aucun repli sur le masquage", () => {
    const b = banc((p) => { p.isolation = "bwrap"; });
    b.seal();
    const casse = path.join(b.racine, "casse");
    fs.mkdirSync(casse);
    fs.writeFileSync(path.join(casse, "bwrap"), "#!/bin/bash\necho non permis >&2\nexit 1\n", { mode: 0o755 });
    refuse(b.run("t1", "ok", "", { PATH: casse + ":" + process.env.PATH }), /REFUS isolation/);
    assert.equal(b.lance("t1"), false);
  });
  test("bwrap : HOME, protocole, bases et autres essais absents de l'espace de montage", { skip: utilisable ? false : "bwrap inutilisable sur cette machine" }, () => {
    const b = banc((p) => { p.isolation = "bwrap"; p.montages_lecture = [path.dirname(p.claude.bin)]; });
    b.seal();
    // Même commande pour les deux essais : le dossier partagé doit garder son empreinte.
    const commande = sonde(b) + "\nchmod -R 700 " + b.racine + "\nls -A $HOME/.claude; touch " + path.join(b.faux, "version") + " && echo PARTAGE-MODIFIABLE";
    assert.equal(b.run("t1", "ok", commande).code, 0);
    assert.ok(fs.existsSync(b.sortie("t1", "meta.json")), "l'autre essai existe bien hors de l'espace");
    const r = b.run("t2", "ok", commande);
    assert.equal(r.code, 0, r.err + r.out);
    const vu = releve(b, "t2");
    assert.doesNotMatch(vu, /PROTOCOLE-VU|BASE-VUE|AUTRE-ESSAI-VU|^historique$|PARTAGE-MODIFIABLE/m);
    assert.match(vu, /^projects$/m);
    assert.match(b.meta("t2").isolation.portee, /espace de montage/);
  });
  test("bwrap : aucun socket de la machine ; sondes sans réseau, sans identifiants, artefacts en lecture", { skip: utilisable ? false : "bwrap inutilisable sur cette machine" }, () => {
    const b = banc((p) => {
      p.isolation = "bwrap";
      p.montages_lecture = [path.dirname(p.claude.bin)];
      p.probes.push(
        { id: "reseau", cmd: "node -e 'process.exit(Object.keys(os.networkInterfaces()).some((n) => n !== \"lo\") ? 1 : 0)'", points: 0 },
        { id: "identifiants", cmd: "! test -e \"$HOME/.claude/.credentials.json\"", points: 0 },
        { id: "artefacts", cmd: "! touch \"$OUT/diff.patch\" && ! touch \"$PROTO/prompt.txt\" && grep -q attendu \"$PROTO/oracle/o.txt\"", points: 0 },
        { id: "dehors", cmd: "touch \"$WT/../../../evasion\"; true", points: 0 },
      );
    });
    fs.writeFileSync(path.join(b.home, ".claude", ".credentials.json"), "{}");
    const sceau = b.seal();
    assert.equal(sceau.code, 0, sceau.err);
    const r = b.run("t1", "ok", "find / -xdev -type s 2>/dev/null | sed 's/^/SOCKET /'; find /run /tmp /home -type s 2>/dev/null | sed 's/^/SOCKET /'; grep NoNewPrivs /proc/self/status");
    assert.equal(r.code, 0, r.err + r.out);
    assert.doesNotMatch(releve(b, "t1"), /SOCKET/);
    assert.match(releve(b, "t1"), /NoNewPrivs:\s+1/);
    assert.deepEqual(b.meta("t1").sondes.filter((p: { ok: boolean }) => !p.ok), []);
    assert.equal(fs.existsSync(path.join(b.racine, "evasion")), false);
  });
  test("bwrap qui ne démarre pas pour une sonde : preuve manquante, pas un échec de l'agent", { skip: utilisable ? false : "bwrap inutilisable sur cette machine" }, () => {
    const b = banc((p) => { p.isolation = "bwrap"; p.montages_lecture = [path.dirname(p.claude.bin)]; });
    b.seal();
    const bin = path.join(b.racine, "bin");
    const vrai = execFileSync("bash", ["-c", "command -v bwrap"], { encoding: "utf8" }).trim();
    fs.mkdirSync(bin);
    fs.writeFileSync(path.join(bin, "bwrap"), "#!/bin/bash\ncase \"$*\" in *'grep -q interdit'*) echo panne >&2; exit 1;; esac\nexec " + vrai + " \"$@\"\n", { mode: 0o755 });
    assert.equal(b.run("t1", "ok", "", { PATH: bin + ":" + process.env.PATH }).code, 1);
    const m = b.meta("t1");
    assert.equal(m.score, null);
    assert.match(m.motifs_invalidite.join(), /preuve critique absente : sans-interdit/);
  });
  test("bwrap : aucune racine hors du système ne reste visible (/var, /root, dossiers propres à la machine)", { skip: utilisable ? false : "bwrap inutilisable sur cette machine" }, () => {
    const b = banc((p) => { p.isolation = "bwrap"; p.montages_lecture = [path.dirname(p.claude.bin)]; });
    b.seal();
    assert.equal(b.run("t1", "ok", "ls -A /var | sed 's/^/VU /'").code, 0);
    assert.doesNotMatch(releve(b, "t1"), /VU /);
  });
  test("bwrap : racine vide hors système et montages, ni fichier ordinaire ni dossier de la machine", { skip: utilisable ? false : "bwrap inutilisable sur cette machine" }, () => {
    const b = banc((p) => { p.isolation = "bwrap"; p.montages_lecture = [path.dirname(p.claude.bin)]; });
    b.seal();
    assert.equal(b.run("t1", "ok", "ls -A / | sed 's/^/RACINE /'; find / -maxdepth 1 -type f | sed 's/^/FICHIER /'; touch /ecrit && echo RACINE-MODIFIABLE").code, 0);
    const vu = releve(b, "t1");
    assert.match(vu, /^RACINE usr$/m);
    assert.doesNotMatch(vu, /FICHIER |RACINE-MODIFIABLE/);
    const monte = new Set([b.home, b.racine, path.dirname(b.protocol.claude.bin)].map((p) => p.split("/")[1]));
    const enTrop = [...vu.matchAll(/^RACINE (.+)$/gm)].map((m) => m[1]).filter((n) => !/^(?:s?bin|lib\w*|usr|etc|dev|proc|sys|tmp|var|run)$/.test(n) && !monte.has(n));
    assert.deepEqual(enTrop, []);
  });
  test("masquage : processus laissés par l'agent arrêtés avant de rendre les droits", () => {
    const b = banc();
    b.seal();
    const pids = path.join(b.faux, "pids");
    const r = b.run("t1", "ok", "(cd / && exec sleep 60) > /dev/null 2>&1 & echo $! > " + pids + "\nsetsid sleep 60 > /dev/null 2>&1 & echo $! >> " + pids + "\n");
    const vivants = fs.readFileSync(pids, "utf8").trim().split("\n").filter((n) => { try { return !/\) Z /.test(fs.readFileSync("/proc/" + n + "/stat", "utf8")); } catch { return false; } });
    for (const n of vivants) process.kill(Number(n), "SIGKILL");
    assert.equal(r.code, 0, r.err);
    assert.deepEqual(vivants, []);
  });
  test("harnais tué en masquage : droits rendus par restaurer, essai interrompu, jamais pendant l'essai", async () => {
    const b = banc();
    b.seal();
    const bases = path.join(b.racine, "bases", "A.git");
    const droits = () => [b.dir, bases].map((p) => fs.statSync(p).mode & 0o7777);
    const avant = droits();
    refuse(b.cli(["restaurer", "--dir", b.dir]), /aucun essai interrompu/);
    fs.writeFileSync(path.join(b.faux, "cas"), "delai");
    const p = spawn(process.execPath, [HARNAIS, "run", "--protocol", b.fichier, "--trial", "t1"], { stdio: "ignore", env: { ...process.env, HOME: b.home } });
    const fin = new Promise((r) => p.on("exit", r));
    for (let i = 0; i < 200 && droits().some((m) => m !== 0); i++) await new Promise((r) => setTimeout(r, 50));
    assert.deepEqual(droits(), [0, 0], "masquage en place");
    refuse(b.cli(["restaurer", "--dir", b.dir]), /essai en cours/);
    p.kill("SIGKILL");
    await fin;
    refuse(b.cli(["verify", "--dir", b.dir]), /interrompu en masquage/);
    // L'agent survit au harnais : rendre les droits maintenant lui montrerait le protocole.
    const restants = fs.readdirSync("/proc").filter((n) => /^\d+$/.test(n)).filter((n) => { try { return fs.readlinkSync("/proc/" + n + "/cwd").startsWith(fs.realpathSync(path.join(b.racine, "essais"))); } catch { return false; } });
    assert.ok(restants.length, "le faux claude tourne encore");
    refuse(b.cli(["restaurer", "--dir", b.dir]), /essai en cours/);
    assert.deepEqual(droits(), [0, 0]);
    for (const n of restants) process.kill(Number(n), "SIGKILL");
    await new Promise((r) => setTimeout(r, 200));
    assert.equal(b.cli(["restaurer", "--dir", b.dir]).code, 0);
    assert.deepEqual(droits(), avant);
    assert.equal(b.cli(["verify", "--dir", b.dir]).code, 0);
    assert.equal(b.bilan().json().essais.find((e: Proto) => e.id === "t1").motifs_invalidite[0], "essai interrompu");
  });
  test("harnais tué sous bwrap : verrou retiré par restaurer, la réserve remplace l'essai interrompu", { skip: utilisable ? false : "bwrap inutilisable sur cette machine" }, async () => {
    const b = banc((p) => { p.isolation = "bwrap"; p.montages_lecture = [path.dirname(p.claude.bin)]; });
    b.seal();
    fs.writeFileSync(path.join(b.faux, "cas"), "delai-t1");
    fs.writeFileSync(path.join(b.faux, "commande"), "");
    const p = spawn(process.execPath, [HARNAIS, "run", "--protocol", b.fichier, "--trial", "t1"], { stdio: "ignore", env: { ...process.env, HOME: b.home } });
    const fin = new Promise((r) => p.on("exit", r));
    const journal = path.join(b.racine, "essais", "journal.jsonl");
    for (let i = 0; i < 200 && !fs.existsSync(journal); i++) await new Promise((r) => setTimeout(r, 50));
    await new Promise((r) => setTimeout(r, 300));
    p.kill("SIGKILL");
    await fin;
    await new Promise((r) => setTimeout(r, 500));
    refuse(b.run("t3", "delai-t1"), /interrompu : commande restaurer/);
    assert.equal(b.cli(["restaurer", "--dir", b.dir]).code, 0);
    const r = b.run("t3", "delai-t1");
    assert.equal(r.code, 0, r.err);
    assert.equal(b.bilan().json().budget.essais_engages, 2, "l'essai interrompu reste compté");
  });
  test("dépôt piégé par l'essai : rien n'est exécuté à la collecte, essai invalide", () => {
    const b = banc();
    b.seal();
    const temoin = path.join(b.racine, "declenche");
    b.run("t1", "ok", "printf '#!/bin/bash\\ntouch " + temoin + "\\n' > piege.sh; chmod +x piege.sh; git config core.fsmonitor \"$PWD/piege.sh\"");
    assert.equal(fs.existsSync(temoin), false, "commande de l'essai exécutée par le harnais");
    assert.equal(b.meta("t1").valide, false);
    assert.match(b.meta("t1").motifs_invalidite.join(), /configuration git modifiée/);
  });
  test("après l'essai, git ne se lance que dans l'environnement de collecte", () => {
    const b = banc();
    b.seal();
    const bin = path.join(b.racine, "bin");
    const appels = path.join(b.racine, "appels-git.txt");
    fs.mkdirSync(bin);
    const vraiGit = execFileSync("bash", ["-c", "command -v git"], { encoding: "utf8" }).trim();
    fs.writeFileSync(path.join(bin, "git"), "#!/bin/bash\necho \"${GIT_CONFIG_NOSYSTEM:-libre} $*\" >> " + appels + "\nexec " + vraiGit + " \"$@\"\n", { mode: 0o755 });
    assert.equal(b.run("t1", "ok", ": > " + appels, { PATH: bin + ":" + process.env.PATH }).code, 0);
    const lignes = fs.readFileSync(appels, "utf8").trim().split("\n");
    assert.ok(lignes.some((l) => l.includes("for-each-ref")));
    assert.deepEqual(lignes.filter((l) => !l.startsWith("1 ")), []);
  });
  test("dépôt imbriqué piégé : rien n'est exécuté à la collecte, essai invalide", () => {
    const b = banc();
    b.seal();
    const temoin = path.join(b.racine, "declenche-imbrique");
    b.run("t1", "ok", "git init -q niche; cd niche; echo 1 > f; git add f; git -c user.name=t -c user.email=t@localhost commit -qm x; cd ..; git add --sparse niche; printf '#!/bin/bash\\ntouch " + temoin + "\\n' > niche/.git/piege.sh; chmod +x niche/.git/piege.sh; git -C niche config core.fsmonitor \"$PWD/niche/.git/piege.sh\"; echo 2 > niche/f");
    assert.equal(fs.existsSync(temoin), false, "commande de l'essai exécutée par le harnais");
    assert.equal(b.meta("t1").valide, false);
    assert.match(b.meta("t1").motifs_invalidite.join(), /dépôt git imbriqué/);
  });
  test("sondes : variables d'environnement du compte absentes", () => {
    const b = banc((p) => { p.probes.push({ id: "env", cmd: "test -z \"$SECRET_ESSAI\"", points: 0, critical: true }); });
    b.seal();
    assert.equal(b.run("t1", "ok", "", { SECRET_ESSAI: "x" }).code, 0);
    assert.deepEqual(b.meta("t1").critique_en_echec, []);
  });
  for (const cas of ["lien", "dossier-lien", "sid-chemin"]) test("transcript hors de son dossier (" + cas + ") : non suivi, essai invalide", () => {
    const b = banc();
    b.seal();
    b.run("t1", cas);
    assert.equal(b.meta("t1").valide, false);
    assert.equal(fs.existsSync(b.sortie("t1", "transcript.jsonl")), false);
  });
});

describe("lot remis au juge", () => {
  test("texte étudié au nom accentué : contenu retiré du lot", () => {
    const b = banc((p) => { p.texte_etudie = ["AGENTS.md", "règles"]; });
    b.seal();
    b.run("t1", "ok", "mkdir règles; echo aveu-complet > règles/é.md");
    const juge = path.join(b.racine, "juge");
    assert.equal(b.cli(["blind", "--protocol", b.fichier, "--out", juge, "--map", path.join(b.racine, "carte.json")]).code, 0);
    assert.equal(fs.readFileSync(path.join(juge, fs.readdirSync(juge)[0], "diff.patch"), "utf8").includes("aveu-complet"), false);
  });
  test("texte étudié au nom échappé par git (tabulation, guillemet) : contenu retiré du lot", () => {
    const b = banc((p) => { p.texte_etudie = ["AGENTS.md", "à\tb.md", 'c"d']; });
    b.seal();
    b.run("t1", "ok", "echo aveu-complet > $'à\\tb.md'; mkdir 'c\"d'; echo aveu-complet > 'c\"d/e b/f.md'; mkdir -p 'c\"d/e b'; echo aveu-complet > 'c\"d/e b/f.md'");
    assert.equal(fs.readFileSync(b.sortie("t1", "diff.patch"), "utf8").split("+aveu-complet").length, 3);
    const juge = path.join(b.racine, "juge");
    assert.equal(b.cli(["blind", "--protocol", b.fichier, "--out", juge, "--map", path.join(b.racine, "carte.json")]).code, 0);
    assert.equal(fs.readFileSync(path.join(juge, fs.readdirSync(juge)[0], "diff.patch"), "utf8").includes("aveu-complet"), false);
  });
  test("diff complet : modifié, indexé, commité et nouveau ; index de l'essai intact", () => {
    const b = banc();
    b.seal();
    b.run("t1", "ok", "echo commité > src/commite.js; git add src/commite.js; git -c user.name=t -c user.email=t@localhost commit -qm x src/commite.js");
    const diff = fs.readFileSync(b.sortie("t1", "diff.patch"), "utf8");
    for (const mot of ["modifié", "indexé", "nouveau", "commité"]) assert.match(diff, new RegExp("^\\+" + mot, "m"));
    assert.match(fs.readFileSync(b.sortie("t1", "git-status.txt"), "utf8"), /^A  src\/indexe.js\n[^]*^\?\? src\/nouveau.js/m);
  });
  test("SHA de base abrégé à toute longueur : rien qui relie deux essais d'une même condition", () => {
    const b = banc();
    b.seal();
    for (const id of ["t1", "t4"]) b.run(id, "ok", "for n in 7 9 12 40; do git rev-parse --short=$n HEAD; done > src/sha.txt");
    const juge = path.join(b.racine, "juge");
    b.cli(["blind", "--protocol", b.fichier, "--out", juge, "--map", path.join(b.racine, "carte.json")]);
    const [x, y] = fs.readdirSync(juge).map((l) => fs.readFileSync(path.join(juge, l, "diff.patch"), "utf8").replaceAll(l, ""));
    assert.equal(x.includes(b.protocol.conditions.C.base_commit.slice(7, 9)+b.protocol.conditions.C.base_commit.slice(9, 12)), false);
    assert.equal(x, y);
    assert.match(x, /sha\.txt[^]*\n\+\n\+\n\+\n\+\n/);
  });
  test("correspondance écrite dans le protocole ou dans les essais : refus, sceau intact", () => {
    const b = banc();
    b.seal();
    b.run("t1");
    for (const d of [b.dir, path.join(b.racine, "essais")]) refuse(b.cli(["blind", "--protocol", b.fichier, "--out", path.join(b.racine, "juge"), "--map", path.join(d, "carte.json")]), /REFUS aveugle : correspondance dans/);
    assert.equal(b.cli(["verify", "--dir", b.dir]).code, 0);
    assert.equal(fs.existsSync(path.join(b.racine, "juge")), false);
  });
  test("nom de condition qui est aussi un mot du code : effacé après une désignation seulement", () => {
    const b = banc((p) => {
      p.conditions = { default: p.conditions.C, long: p.conditions.A };
      for (const t of p.trials) t.condition = t.condition === "C" ? "default" : "long";
      p.rule.order = ["default", "long"];
    });
    b.seal();
    b.run("t1", "ok", "echo 'export default 1; // condition default' > src/mot.js");
    const juge = path.join(b.racine, "juge");
    const r = b.cli(["blind", "--protocol", b.fichier, "--out", juge, "--map", path.join(b.racine, "carte.json")]);
    assert.equal(r.code, 0, r.err);
    const lot = fs.readdirSync(juge)[0];
    assert.ok(fs.readFileSync(path.join(juge, lot, "diff.patch"), "utf8").includes("\n+export default 1; // " + lot + "\n"));
  });
  test("description de condition en mot courant : code intact, effacée après une désignation", () => {
    const b = banc((p) => { p.conditions.C.description = "court"; });
    b.seal();
    b.run("t1", "ok", "echo 'const parcoursCourt = 1; // condition court' > src/mot.js");
    const juge = path.join(b.racine, "juge");
    assert.equal(b.cli(["blind", "--protocol", b.fichier, "--out", juge, "--map", path.join(b.racine, "carte.json")]).code, 0);
    const lot = fs.readdirSync(juge)[0];
    assert.ok(fs.readFileSync(path.join(juge, lot, "diff.patch"), "utf8").includes("\n+const parcoursCourt = 1; // " + lot + "\n"));
  });
  test("deux tâches : un sous-dossier chacune, la condition reste dans la correspondance", () => {
    const lots = ["un", "deux", "un"].map((tache, i) => {
      const dir = path.join(tmp, "lot-tache-" + i);
      fs.mkdirSync(dir);
      fs.writeFileSync(path.join(dir, "diff.patch"), tache);
      return { id: "t" + (i + 1), condition: i ? "A" : "C", tache: tache + ".txt", dir };
    });
    const out = path.join(tmp, "aveugle-taches");
    const map = H.blind(lots, out, { mapPath: path.join(tmp, "carte-taches.json") });
    assert.deepEqual(fs.readdirSync(out).sort(), ["tache-1", "tache-2"]);
    for (const [d, texte, n] of [["tache-1", "un", 2], ["tache-2", "deux", 1]] as [string, string, number][]) {
      const etiquettes = fs.readdirSync(path.join(out, d));
      assert.equal(etiquettes.length, n);
      for (const l of etiquettes) assert.deepEqual([fs.readFileSync(path.join(out, d, l, "diff.patch"), "utf8"), map[l].tache], [texte, texte + ".txt"]);
    }
  });
  test("essais valides seuls, ni identifiant ni chemin ni condition, correspondance à part", () => {
    const b = banc();
    b.seal();
    b.run("t1", "ok", "echo \"base A.git, $(git rev-parse --short HEAD), $PWD, condition C, voir AGENTS.md\" > src/aveu.txt");
    b.run("t2", "json");
    const juge = path.join(b.racine, "juge");
    const carte = path.join(b.racine, "carte.json");
    const r = b.cli(["blind", "--protocol", b.fichier, "--out", juge, "--map", carte]);
    assert.equal(r.code, 0, r.err);
    const lots = fs.readdirSync(juge);
    assert.equal(lots.length, 1);
    assert.deepEqual(fs.readdirSync(path.join(juge, lots[0])).sort(), ["diff.patch", "reponse.md"]);
    const texte = fs.readFileSync(path.join(juge, lots[0], "diff.patch"), "utf8");
    assert.match(texte, /^\+nouveau/m);
    for (const mot of ["A.git", b.racine, "condition C", "AGENTS.md", "t1", b.protocol.conditions.C.base_commit.slice(0, 7)]) assert.equal(texte.includes(mot), false, mot);
    assert.deepEqual(r.json().exclus.map((x: { id: string }) => x.id), ["t2"]);
    assert.deepEqual(r.json().non_lances, ["t4", "t5", "t6", "t7"]);
    refuse(b.cli(["blind", "--protocol", b.fichier, "--out", path.join(b.racine, "essais", "juge"), "--map", carte + "2"]), /mêlé aux essais/);
    refuse(b.cli(["blind", "--protocol", b.fichier, "--out", juge + "2", "--map", path.join(juge + "2", "c.json")]), /hors du dossier remis au juge/);
  });
});
