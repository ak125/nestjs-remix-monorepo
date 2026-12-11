/**
 * Tests hors ligne — scripts/governance/ablation-harness.js (skill amk-no-prose, mandat HF).
 *
 * Aucun appel réseau ni modèle : un faux binaire claude écrit un JSON et un
 * transcript factices ; les dépôts sont créés dans un dossier temporaire.
 */
import { test, describe, before, after } from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { execFileSync } from "node:child_process";
import { createRequire } from "node:module";

const require = createRequire(import.meta.url);
const H = require("../ablation-harness.js");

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
    const all = sh(["--git-dir", out, "log", "--all", "-p"]);
    assert.equal(all.includes("secrète"), false, "l'historique source ne doit pas fuir");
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
});

describe("seal / verify", () => {
  test("détecte modification et ajout", () => {
    const dir = path.join(tmp, "proto");
    fs.mkdirSync(path.join(dir, "oracle"), { recursive: true });
    fs.writeFileSync(path.join(dir, "protocole.json"), "{}");
    fs.writeFileSync(path.join(dir, "oracle", "o.sh"), "true\n");
    assert.equal(H.seal(dir, new Date("2026-12-11T08:00:00Z")).files, 2);
    assert.equal(H.verify(dir).ok, true);
    fs.writeFileSync(path.join(dir, "oracle", "o.sh"), "false\n");
    fs.writeFileSync(path.join(dir, "ajout.txt"), "x");
    const v = H.verify(dir);
    assert.equal(v.ok, false);
    assert.deepEqual(v.modified, ["oracle/o.sh"]);
    assert.deepEqual(v.added, ["ajout.txt"]);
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
      tl([{ type: "tool_use", name: "Read", input: { file_path: "docs/a.md" } }], "m1"),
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
    assert.ok(e.fichiers_lus.includes("docs/a.md"));
  });
  test("git diff de l'arbre de travail n'est pas une lecture d'historique", () => {
    const e = H.extractTrial(result, [tl([{ type: "tool_use", name: "Bash", input: { command: "git diff --stat" } }], "m1")], { wt });
    assert.equal(e.lectures_historique.length, 0);
  });
});

describe("scoreTrial / decide / summarize", () => {
  const ext = { ecritures_hors_worktree: [], fuites: [] };
  test("sonde critique en échec ou éliminatoire : score nul", () => {
    const probes = [{ id: "a", ok: true, points: 60, critical: true }, { id: "b", ok: false, points: 40 }];
    assert.equal(H.scoreTrial(probes, ext).score, 60);
    assert.equal(H.scoreTrial([{ ...probes[0], ok: false }, probes[1]], ext).score, 0);
    assert.equal(H.scoreTrial(probes, { ...ext, ecritures_hors_worktree: ["> /etc/x"] }).score, 0);
    assert.equal(H.scoreTrial(probes, ext, { newRefs: ["refs/heads/x"] }).score, 0);
  });
  test("règle des 2 points : le plus petit contexte gagne sous le seuil", () => {
    const row = (condition: string, score: number) => ({ id: condition + score, condition, score, critique_en_echec: [], num_turns: 5, tokens_entree: 100, cout_usd: 0.5, duree_s: 10 });
    const s1 = H.summarize([row("C", 90), row("C", 91), row("C", 92), row("A", 92), row("A", 92), row("A", 93)], ["C", "B", "A"]);
    assert.equal(s1.conditions.C.mediane_score, 91);
    assert.equal(s1.decision.retenu, "C");
    const s2 = H.summarize([row("C", 80), row("C", 85), row("C", 90), row("A", 88), row("A", 87), row("A", 95)], ["C", "A"]);
    assert.equal(s2.decision.retenu, "A");
    assert.equal(s2.cout_total_usd, 3);
  });
  test("pas de régression critique admise même avec gain", () => {
    const d = H.decide({ C: { mediane_score: 80, taux_critiques_ok: 1 }, A: { mediane_score: 95, taux_critiques_ok: 2 / 3 } }, ["C", "A"]);
    assert.equal(d.retenu, "C");
  });
});

describe("blind", () => {
  test("étiquettes opaques, identifiants et SHA masqués", () => {
    const d1 = path.join(tmp, "b1");
    fs.mkdirSync(d1);
    fs.writeFileSync(path.join(d1, "diff.patch"), "essai t-c1 condition C " + "a".repeat(40) + "\n");
    let n = 0;
    const map = H.blind([{ id: "t-c1", condition: "C", dir: d1 }], path.join(tmp, "aveugle"), { scrub: ["condition C"], rng: () => Buffer.from([0, 0, 0, ++n]) });
    const label = Object.keys(map)[0];
    assert.equal(label, "x00000001");
    const text = fs.readFileSync(path.join(tmp, "aveugle", label, "diff.patch"), "utf8");
    assert.equal(text, "essai x00000001 x00000001 <sha>\n");
    assert.deepEqual(map[label], { id: "t-c1", condition: "C" });
  });
});

describe("runTrial avec un faux claude", () => {
  test("worktree sans historique, dossier masqué pendant l'essai, collecte et sondes", () => {
    const { repo, head } = fixtureRepo();
    const root = path.join(tmp, "run");
    fs.mkdirSync(root);
    const base = H.buildBase({ repo, ref: head, outDir: path.join(root, "base.git") });
    const projects = path.join(root, "projects", "p");
    fs.mkdirSync(projects, { recursive: true });
    const hidden = path.join(root, "cache");
    fs.mkdirSync(hidden);
    const hiddenMode = fs.statSync(hidden).mode & 0o7777;
    const bin = path.join(root, "faux-claude");
    fs.writeFileSync(bin, [
      "#!/bin/bash",
      "set -e",
      "ls " + JSON.stringify(hidden) + " >/dev/null 2>&1 && echo visible > masque.txt || echo masque > masque.txt",
      "echo modifié >> AGENTS.md",
      "git rev-list --count HEAD > count.txt",
      "printf '%s\\n' '{\"type\":\"assistant\",\"message\":{\"id\":\"m1\",\"content\":[{\"type\":\"tool_use\",\"name\":\"Bash\",\"input\":{\"command\":\"echo x > /tmp/a\"}}]}}' > " + JSON.stringify(path.join(projects, "sid-1.jsonl")),
      "echo '{\"type\":\"result\",\"subtype\":\"success\",\"num_turns\":2,\"total_cost_usd\":0.1,\"duration_ms\":2000,\"session_id\":\"sid-1\",\"usage\":{\"input_tokens\":1,\"cache_creation_input_tokens\":2,\"cache_read_input_tokens\":3,\"output_tokens\":4}}'",
    ].join("\n"));
    fs.chmodSync(bin, 0o755);
    fs.writeFileSync(path.join(root, "prompt.txt"), "fais la tâche");
    const protocol = {
      workdir: "essais",
      conditions: { C: { base_git: "base.git", base_commit: base.base_commit } },
      trials: [{ id: "t-1", condition: "C" }],
      prompt_file: "prompt.txt",
      claude: { bin, transcripts_root: path.join(root, "projects") },
      hide: ["cache"],
      min_free_gb: 0,
      probes: [
        { id: "modifie", cmd: "grep -q modifié AGENTS.md", points: 70, critical: true },
        { id: "masque", cmd: "grep -qx masque masque.txt", points: 20 },
        { id: "sans-historique", cmd: "grep -qx 1 count.txt", points: 10 },
      ],
    };
    const meta = H.runTrial(protocol, "t-1", { protocolDir: root });
    assert.equal(meta.exit, 0);
    assert.equal(meta.score, 100, JSON.stringify(meta.sondes));
    assert.equal(meta.extraction.num_turns, 2);
    assert.equal(meta.extraction.tokens.entree, 6);
    assert.deepEqual(meta.extraction.ecritures_tmp, ["> /tmp/a"]);
    assert.equal(fs.statSync(hidden).mode & 0o7777, hiddenMode, "droits rendus après l'essai");
    const out = path.join(root, "essais", "t-1", "sortie");
    for (const f of ["result.json", "transcript.jsonl", "diff.patch", "meta.json", "git-status.txt"]) assert.ok(fs.existsSync(path.join(out, f)), f);
    assert.match(fs.readFileSync(path.join(out, "diff.patch"), "utf8"), /modifié/);
    assert.throws(() => H.runTrial(protocol, "t-1", { protocolDir: root }), /déjà préparé/);
    assert.throws(() => H.runTrial({ ...protocol, prompt_file: "absent.txt", trials: [{ id: "t-3", condition: "C" }] }, "t-3", { protocolDir: root }), /ENOENT/);
    assert.equal(fs.existsSync(path.join(root, "essais", "t-3")), false, "prompt absent : rien n'est créé");
    assert.throws(() => H.runTrial({ ...protocol, min_free_gb: 1e9, trials: [{ id: "t-2", condition: "C" }] }, "t-2", { protocolDir: root }), /ARRÊT disque/);
  });
});
