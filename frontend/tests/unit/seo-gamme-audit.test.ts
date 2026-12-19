import { createElement } from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { MemoryRouter } from "react-router";
import QuickAccessGrid from "~/components/home/QuickAccessGrid";
import { it, expect } from "vitest";
import {
  auditCapture,
  listing,
  trace as replay,
  transport,
} from "./seo-gamme-audit";

const sale = { price_ttc: 20, stock_status: "PREORDER" };
const rule = {
  sellableGateEnabled: true,
  isCatalogGamme: true,
  minSellable: 2,
};
const offer = {
  status: 200,
  html: "noindex, follow",
  total: 1,
  products: [sale],
  rule,
};
it("does not infer stock from robots, alternatives or partial observations", () => {
  expect(listing({ status: 200, html: offer.html })).toMatchObject({
    offer: "unknown",
    cause: "unproven",
  });
  expect(listing({ ...offer, total: null })).toMatchObject({
    offer: "unknown",
    cause: "unproven",
  });
  expect(listing({ ...offer, total: 2 })).toMatchObject({
    offer: "present",
    cause: "unproven",
  });
  expect(listing({ ...offer, products: [{}] }).sellable).toBeUndefined();
  expect(
    listing({ ...offer, total: 0, products: [], alternatives: true }),
  ).toMatchObject({ offer: "empty", alternatives: true });
  expect(listing({ ...offer, total: 0, visible: 1 }).offer).toBe("unknown");
});
it("counts preorders, distinguishes threshold, header conflict and unknown cause", () => {
  expect(listing(offer)).toMatchObject({
    offer: "sellable",
    sellable: 1,
    cause: "threshold",
  });
  expect(
    listing({ ...offer, total: 2, products: [sale, sale], html: "index" })
      .expected,
  ).toBe("index");
  expect(listing({ ...offer, header: "index, follow" })).toMatchObject({
    conflict: true,
    cause: "unproven",
  });
  const { rule: _rule, ...withoutRule } = offer;
  expect(listing(withoutRule).cause).toBe("unproven");
  expect(listing({ ...offer, html: null, header: "noindex" }).cause).toBe(
    "unproven",
  );
});
it.each([
  { ...sale, price_ttc: 0 },
  { ...sale, stock_status: "OUT_OF_STOCK" },
])("not sellable %o", (product) => {
  expect(listing({ ...offer, products: [product] })).toMatchObject({
    offer: "none-sellable",
    sellable: 0,
  });
});
it.each([
  { ...rule, sellableGateEnabled: false },
  { ...rule, isCatalogGamme: false },
])("uses effective legacy branch %o", (r) => {
  expect(listing({ ...offer, rule: r }).cause).toBe("unproven");
  expect(listing({ ...offer, rule: { ...r, dataQuality: 10 } })).toMatchObject({
    offer: "sellable",
    cause: "quality",
  });
});
it.each([
  [404, "absent"],
  [410, "absent"],
  [503, "unavailable"],
  [403, "blocked"],
  [429, "blocked"],
] as const)("status %i", (status, state) => {
  expect(listing({ ...offer, status })).toMatchObject({
    state,
    offer: "unknown",
  });
});
it("keeps capture failures", () => {
  expect(transport({ error: "timeout" })).toBe("timeout");
  expect(transport({ error: "blocked" })).toBe("blocked");
});
const root = "http://127.0.0.1:3000";
const tool = { url: root + "/diagnostic-auto", status: 200, role: "tool" };
const old = {
  url: tool.url + "/voyant-disque-de-frein",
  role: "R5",
  status: 200,
};
const advice = {
  url: root + "/blog-pieces-auto/conseils/disque-de-frein",
  role: "R3",
  status: 200,
};
const redirect = {
  ...old,
  status: 301,
  location: advice.url + "#diagnostic-rapide",
};
const allowed = new Set([tool.url, old.url, advice.url, advice.url + "?a=1"]);
const trace = (hops: Parameters<typeof replay>[0]) => replay(hops, allowed);
it("keeps tool, legacy and missing link distinct", () => {
  expect(trace([tool])).toMatchObject({ origin: "tool", initial: 200 });
  expect(trace([old])).toMatchObject({ origin: "R5", initial: 200 });
  expect(trace([]).outcome).toBe("no-link");
});
it("reports each role and checks fragment only on final page", () => {
  expect(
    trace([redirect, { ...advice, ids: ["diagnostic-rapide"] }]),
  ).toMatchObject({
    origin: "R5",
    initial: 301,
    final: "R3",
    finalStatus: 200,
    outcome: "served",
    fragmentFound: true,
  });
  expect(trace([redirect, { ...advice, ids: [] }])).toMatchObject({
    fragmentFound: false,
  });
  expect(trace([redirect, { ...advice, status: 404 }]).outcome).toBe("absent");
  expect(trace([redirect]).outcome).toBe("unverified-target");
  expect(trace([redirect, tool]).outcome).toBe("unverified-target");
  expect(trace([{ ...old, status: 301 }]).outcome).toBe("missing-location");
  expect(trace([{ ...redirect, location: "http://[" }]).outcome).toBe(
    "invalid-location",
  );
});
it("reports a repeated FAQ id with no incoming redirect or fragment", () => {
  const url = "http://127.0.0.1:3000/r1";
  const hops = [{ url, role: "R1", status: 200, ids: ["faq", "faq", "faq"] }];
  const { route } = auditCapture(
    { source: "R1 fixture", hops },
    new Set([url]),
  );
  expect(route).toMatchObject({ final: "R1", duplicateIds: ["faq"] });
  expect(route).not.toHaveProperty("fragmentUnique", true);
});
it("separates fragment presence from uniqueness on the final DOM", () => {
  const start = {
    ...redirect,
    location: advice.url + "#faq",
    ids: ["dup", "dup"],
  };
  const result = (ids: string[]) => trace([start, { ...advice, ids }]);
  expect(result(["faq", "faq"])).toMatchObject({
    fragmentFound: true,
    fragmentUnique: false,
    duplicateIds: ["faq"],
  });
  expect(result(["faq", "other", "other"])).toMatchObject({
    fragmentFound: true,
    fragmentUnique: true,
    duplicateIds: ["other"],
  });
  expect(result([])).toMatchObject({
    fragmentFound: false,
    fragmentUnique: false,
    duplicateIds: [],
  });
});
it("matches the literal id before decoding the fragment once", () => {
  const result = (hash: string, ids: string[]) =>
    trace([
      { ...redirect, location: advice.url + "#" + hash },
      { ...advice, ids },
    ]);
  expect(result("%66aq", ["faq", "faq"])).toMatchObject({
    fragment: "%66aq",
    fragmentFound: true,
    fragmentUnique: false,
  });
  expect(result("%66aq", ["%66aq", "faq", "faq"])).toMatchObject({
    fragmentUnique: true,
  });
  expect(result("coût%20a+b", ["coût a+b"])).toMatchObject({
    fragmentUnique: true,
  });
  expect(result("%2566aq", ["faq"])).toMatchObject({ fragmentFound: false });
  expect(result("%zz", ["%zz"])).toMatchObject({ fragmentUnique: true });
  expect(result("%zz", ["faq", "faq"])).toEqual(
    expect.objectContaining({ duplicateIds: ["faq"] }),
  );
  expect(result("%zz", [])).not.toHaveProperty("fragmentFound");
});
it("does not infer a DOM inventory from an unmeasured or failed page", () => {
  for (const route of [
    trace([redirect, advice]),
    trace([redirect, { ...advice, status: 404, ids: ["faq", "faq"] }]),
  ]) {
    expect(route).not.toHaveProperty("duplicateIds");
    expect(route).not.toHaveProperty("fragmentUnique");
  }
});
it("checks intermediate hops and loops", () => {
  const mid = {
    ...advice,
    url: advice.url + "?a=1",
    status: 302,
    location: old.url,
  };
  const start = { ...redirect, location: mid.url };
  expect(trace([start, mid]).outcome).toBe("loop");
  expect(
    trace([start, { ...mid, location: advice.url }, advice]),
  ).toMatchObject({ initial: 301, final: "R3", outcome: "served" });
});

it("leaves the final role unconfirmed when a destination is unverified", () => {
  for (const result of [
    trace([redirect]),
    trace([redirect, { ...advice, status: 404 }]),
    trace([redirect, { url: advice.url, role: "R3", error: "timeout" }]),
    trace([old, advice]),
  ]) {
    expect(result).not.toHaveProperty("final", "R5");
    expect(result).not.toHaveProperty("final", "R3");
  }
  expect(trace([redirect])).not.toHaveProperty("finalStatus");
  expect(trace([redirect, { ...advice, status: 404 }])).toMatchObject({
    initial: 301,
    finalStatus: 404,
    outcome: "absent",
  });
});

it("finds the diagnostic tool in the rendered R0 shortcuts", () => {
  const html = renderToStaticMarkup(
    createElement(MemoryRouter, null, createElement(QuickAccessGrid)),
  );
  const dom = new DOMParser().parseFromString(html, "text/html");
  const links = Array.from(dom.querySelectorAll("a[href]"), (a) =>
    a.getAttribute("href"),
  );
  expect(links).toContain("/diagnostic-auto");
  expect(links.some((url) => url?.startsWith("/diagnostic-auto/"))).toBe(false);
});

it.each([
  "https://tiers.example/x",
  root + "/hors-liste",
  root + "/diagnostic-auto?extra=1",
  "http://127.0.0.1:3001/x",
  "http://user@127.0.0.1:3000/diagnostic-auto",
])("rejects unapproved destination %s", (location) => {
  const hops = [
    { ...redirect, location },
    { ...advice, url: location },
  ];
  expect(trace(hops).outcome).toBe("out-of-scope");
  expect(trace(hops)).not.toHaveProperty("final");
  if (new URL(location).origin !== root)
    expect(replay(hops, new Set([...allowed, location])).outcome).toBe(
      "out-of-scope",
    );
});
it("keeps the R2 redirect distinct from the destination", () => {
  const capture = {
    source: "fixture",
    hops: [{ ...redirect, role: "R2" }, advice],
    listing: { total: 0 },
  };
  expect(auditCapture(capture, allowed)).toMatchObject({
    route: { initial: 301, final: "R3" },
    r2: {
      state: "redirect",
      status: 301,
      location: redirect.location,
      offer: "unknown",
    },
  });
  expect(auditCapture(capture, new Set())).not.toHaveProperty("r2");
  expect(() =>
    auditCapture({ ...capture, listing: { total: "0" } }, allowed),
  ).toThrow();
});
it("replays the sanitized HE SSR observation without inventing stock", () => {
  const path =
    "/pieces/filtre-a-huile-7/renault-140/clio-iii-140004/1-5-dci-19052.html";
  const url = root + path;
  const record = {
    source: "HE 2026-12-15 SSR 19052",
    hops: [{ url, status: 200, role: "R2" }],
    listing: {
      html: "index, follow",
      canonical: "https://www.automecanik.com" + path,
    },
  };
  expect(
    auditCapture(JSON.parse(JSON.stringify(record)), new Set([url])),
  ).toMatchObject({
    route: { outcome: "served", final: "R2" },
    r2: { offer: "unknown", ...record.listing },
  });
});
