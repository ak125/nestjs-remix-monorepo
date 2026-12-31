import { test } from "node:test";
import assert from "node:assert/strict";
import { lecture, classer, surperformance } from "./selection-videos.mjs";
const now = "2026-12-23";
const row = (id, views, extra = {}) => ({
  url: "https://youtu.be/" + id.repeat(11),
  question: "Q",
  format: "long",
  lang: "fr",
  published: "2026-11-23",
  channel: "test",
  observed_at: now,
  views,
  counter: "v1",
  relevant: true,
  ...extra,
});
const A = row("A", 120000, { channel: "a" }),
  B = row("B", 90000);
const run = (rows) => classer(rows, now);
const first = (rows) => run(rows).result[0];
test("T03 tri par périmètre, hors sujet, zéro et inconnu", () => {
  const { result, ecarts } = run([
    B,
    A,
    row("C", 3000000, { reason: "autre pièce" }),
    row("D", 800000, { format: "short" }),
    row("E", null),
    row("F", 20, { lang: "en" }),
    row("G", 0),
    row("H", 1, { published: "2020-10-10" }),
  ]);
  assert.equal(ecarts[0][1], "autre pièce");
  assert.deepEqual(Object.fromEntries(result.map((v) => [v.id[0], v.rank])), {
    A: 1,
    B: 2,
    D: 1,
    E: null,
    F: 1,
    G: 3,
    H: 1,
  });
});
test("T04 croissance et médiane hors candidate, témoins invalides", () => {
  const prev = { ...B, views: 83000, observed_at: "2026-12-16" };
  const peers = [12, 16, 18, 20, 28].map((n, i) => row(String(i), n * 1000));
  const [a, b] = run([
    prev,
    A,
    B,
    ...peers,
    row("X", 400000, { origin: B.url.slice(-11) }),
  ]).result;
  assert.deepEqual(
    [a.rank, b.rank, b.growth, b.median, b.ratio, b.n],
    [1, 2, 1000, 18000, 5, 5],
  );
  for (const over of [{ views: 95000 }, { views: null }, { counter: "v0" }])
    assert.equal(first([B, { ...prev, ...over }]).growth, null);
  assert.equal(first([B, B]).growth, null);
  assert.equal(first([B, ...peers.slice(1)]).ratio, null);
  assert.equal(
    first([B, ...peers.map((p) => ({ ...p, views: 0 }))]).ratio,
    null,
  );
  assert.equal(
    first([B, ...peers.map((p) => ({ ...p, published: "2026-12-19" }))]).ratio,
    null,
  );
  assert.equal(run([B, { ...B, views: 25 }]).result.length, 0);
});
test("T05 identifiants, égalité, reprise et historique", () => {
  const rows = [
    A,
    { ...B, views: A.views },
    { ...A, url: lecture(A).url + "&t=5" },
    { ...A, observed_at: "2026-12-20" },
    row("R", 900000, { origin: lecture(A).id }),
  ];
  const r = run(rows);
  assert.deepEqual(run([...rows, ...rows].reverse()), r);
  assert.deepEqual(
    r.result.map((x) => [x.id[0], x.history.length]),
    [
      ["A", 2],
      ["B", 1],
    ],
  );
  assert.equal(r.ecarts.length, 1);
});
test("T06 abstention sans pertinence documentée", () => {
  assert.equal(
    run([
      row("X", 50, { relevant: false }),
      row("Z", 60, { reason: "contradiction au 11" }),
    ]).result.length,
    0,
  );
});
test("T07 lecture historique, découverte sans mesure, désaccords isolés", () => {
  const old = { source_url: B.url, discovered_at: now, duration_sec: 17 };
  assert.equal(lecture(old).observed_at, null);
  assert.equal(lecture(old).duration_s, 17);
  assert.equal(run([old]).result.length, 0);
  for (const extra of [
    { url: A.url },
    { duration_s: 8 },
    { observed_at: "2026-12-22" },
  ])
    assert.throws(() => lecture({ ...old, ...extra }), /divergents/);
  assert.deepEqual(
    lecture({ ...old, ...B }),
    lecture({ ...B, duration_s: 17 }),
  );
  assert.equal(run([A, { ...B, source_url: A.url }]).ecarts.length, 1);
});
test("T03 limites de période, format et compteur", () => {
  const url = "https://youtube.com/shorts/" + lecture(A).id;
  assert.equal(run([{ ...A, url }]).result.length, 0);
  assert.equal(first([{ ...A, url, format: "short" }]).id, lecture(A).id);
  assert.equal(run([{ ...A, question: "" }]).result.length, 0);
  assert.deepEqual(
    run([A, { ...B, counter: "autre" }]).result.map((v) => v.rank),
    [1, 1],
  );
  assert.equal(
    first([{ ...A, observed_at: "2026-12-22T12:00:00Z", views: 119900 }, A])
      .growth,
    200,
  );
});
test("portée, surperformance et dynamique répondent à trois questions", () => {
  // Données fictives. A gagne en vues, B en surperformance.
  const a = surperformance(100000, [40000, 50000, 60000], 3);
  const b = surperformance(20000, [1200, 800, 1000], 3);
  assert.deepEqual([a.ratio, b.ratio, b.median, b.n], [2, 20, 1000, 3]);
  assert.deepEqual(
    run([row("A", 100000), row("B", 20000)]).result.map((v) => v.id[0]),
    ["A", "B"],
  );
  const suivi = [
    row("C", 10000, { observed_at: "2026-12-21" }),
    row("C", 14000),
  ];
  assert.equal(first(suivi).growth, 2000);
});
test("surperformance inconnue plutôt que fausse", () => {
  assert.equal(surperformance(20000, [800, 1000, 1200]).ratio, null);
  assert.equal(surperformance(20000, [0, 0, 0], 3).ratio, null);
  assert.equal(surperformance(20000, [0, 0, 900, 1000, 1200]).median, 900);
  assert.equal(surperformance(20000, [null, 1000, 1200], 3).n, 2);
  assert.equal(surperformance(null, [1, 2, 3], 3).ratio, null);
  assert.throws(() => surperformance(1, [1, 2], 2), /effectif/);
  assert.throws(() => surperformance(1, [1, 2, -3], 3), /compteur/);
});
test("surperformance refuse une candidate mal comptée, garde zéro et inconnu", () => {
  const pairs = [1, 2, 3, 4, 5];
  for (const faux of [-1, 1.5, "200", NaN, Infinity, 2 ** 53])
    assert.throws(() => surperformance(faux, pairs), /compteur/);
  assert.equal(surperformance(0, pairs).ratio, 0);
  assert.equal(surperformance(undefined, pairs).ratio, null);
});
