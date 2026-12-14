// @vitest-environment node
import { readFileSync } from "node:fs";
import { runInNewContext } from "node:vm";
import { JSDOM } from "jsdom";
import ts from "typescript";
import { afterEach, describe, expect, it } from "vitest";

import {
  reduceReferrer,
  reduceToOriginAndPath,
} from "../../app/utils/analytics-sanitize";

// Execute the inline script shipped by Layout, not a copied bootstrap. The DOM
// has no resource loader: gtag.js and analytics collection never leave the test.
const source = ts.createSourceFile(
  "root.tsx",
  readFileSync(new URL("../../app/root.tsx", import.meta.url), "utf8"),
  ts.ScriptTarget.Latest,
  true,
  ts.ScriptKind.TSX,
);
let bootstrapExpression = "";
let pageViewEffect = "";
function findBootstrap(node: ts.Node): void {
  if (
    ts.isPropertyAssignment(node) &&
    node.name.getText(source) === "__html" &&
    ts.isTemplateExpression(node.initializer) &&
    node.initializer.head.text.includes("window.dataLayer")
  ) {
    bootstrapExpression = node.initializer.getText(source);
  }
  if (
    ts.isCallExpression(node) &&
    node.expression.getText(source) === "useEffect" &&
    node.arguments[0]?.getText(source).includes("const trackPageView")
  ) {
    pageViewEffect = ts.transpileModule(
      "(" + node.arguments[0].getText(source) + ")()",
      { compilerOptions: { target: ts.ScriptTarget.ES2022 } },
    ).outputText;
  }
  ts.forEachChild(node, findBootstrap);
}
findBootstrap(source);
if (!bootstrapExpression) throw new Error("Layout GA4 bootstrap not found");
const bootstrap = runInNewContext(bootstrapExpression, {
  gaMeasurementId: "G-TESTONLY",
}) as string;

const doms: JSDOM[] = [];
afterEach(() => {
  for (const dom of doms.splice(0)) dom.window.close();
});

function start(
  hasIdleCallback = true,
  automated = false,
  path = "/pieces?marque=renault#position",
  title = "Pièces auto",
) {
  const dom = new JSDOM("<!doctype html><title></title>", {
    url: new URL(path, "https://automecanik.example").href,
    runScripts: "outside-only",
    referrer: "https://search.example/resultats?q=origine#ancre",
  });
  doms.push(dom);
  const { window } = dom;
  window.document.title = title;
  if (automated) {
    Object.defineProperty(window.navigator, "webdriver", { value: true });
  }
  const pending: Array<() => void> = [];
  window.setTimeout = ((callback: () => void) => {
    pending.push(callback);
    return pending.length;
  }) as typeof window.setTimeout;
  if (hasIdleCallback) {
    window.requestIdleCallback = (callback: () => void) => {
      pending.push(callback);
      return pending.length;
    };
  }
  window.eval(bootstrap);
  const commands = () =>
    Array.from(window.dataLayer as ArrayLike<ArrayLike<unknown>>, (entry) =>
      Array.from(entry),
    );
  const flush = () => {
    while (pending.length) pending.shift()!();
  };
  return { window, commands, flush };
}

describe("GA4 deferred bootstrap", () => {
  it.each(["/search", "/search/results"])(
    "keeps the search text out of config on %s without changing the browser title",
    (path) => {
      const title = "Recherche: IZ-prive | 2 résultats";
      const { window, commands } = start(
        true,
        false,
        path + "?q=IZ-prive",
        title,
      );
      const config = commands().find(([command]) => command === "config");
      expect(config?.[2]).toMatchObject({ page_title: "Recherche" });
      expect(JSON.stringify(commands())).not.toContain("IZ-prive");
      expect(window.document.title).toBe(title);
    },
  );

  it("removes queries and fragments before the initial configuration is queued", () => {
    const { commands } = start();
    const config = commands().find(([command]) => command === "config");
    expect(config?.[2]).toMatchObject({
      page_title: "Pièces auto",
      page_location: "https://automecanik.example/pieces",
      page_referrer: "https://search.example/resultats",
      send_page_view: false,
    });
  });

  it.each([true, false])(
    "configures the destination before a page view queued ahead of the script (idle=%s)",
    (idle) => {
      const { window, commands } = start(idle);
      window.gtag("event", "page_view", {
        page_location: window.location.origin + window.location.pathname,
        page_title: window.document.title,
      });
      const queue = commands();
      const configIndex = queue.findIndex(([command]) => command === "config");
      const viewIndex = queue.findIndex(([command]) => command === "event");
      expect(configIndex).toBeGreaterThan(-1);
      expect(configIndex).toBeLessThan(viewIndex);
      expect(queue[configIndex]).toEqual([
        "config",
        "G-TESTONLY",
        expect.objectContaining({ send_page_view: false }),
      ]);
      expect(window.document.querySelectorAll("script")).toHaveLength(0);
    },
  );

  it("does not reconfigure or add a second script when interaction and idle overlap", () => {
    const { window, commands, flush } = start();
    window.dispatchEvent(new window.Event("click"));
    window.dispatchEvent(new window.Event("scroll"));
    flush();
    const scripts = window.document.querySelectorAll("script");
    expect(scripts).toHaveLength(1);
    expect(scripts[0].src).toBe(
      "https://www.googletagmanager.com/gtag/js?id=G-TESTONLY",
    );
    scripts[0].dispatchEvent(new window.Event("load"));
    expect(commands().filter(([command]) => command === "config")).toHaveLength(
      1,
    );
    expect(commands().filter(([command]) => command === "event")).toHaveLength(
      0,
    );
  });

  it.each([true, false])(
    "never downloads gtag.js in a browser under automation (idle=%s)",
    (idle) => {
      const { window, commands, flush } = start(idle, true);
      window.dispatchEvent(new window.Event("scroll"));
      window.gtag("event", "page_view", { page_title: "Pièces auto" });
      flush();
      expect(window.document.querySelectorAll("script")).toHaveLength(0);
      expect(
        commands().filter(
          ([command, action]) => command === "consent" && action === "update",
        ),
      ).toHaveLength(0);
    },
  );

  it("keeps denied consent ahead of configuration and defers the existing consent update until load", () => {
    const { window, commands, flush } = start();
    expect(commands()[0]).toEqual([
      "consent",
      "default",
      expect.objectContaining({
        analytics_storage: "denied",
        ad_storage: "denied",
      }),
    ]);
    expect(
      commands().filter(
        ([command, action]) => command === "consent" && action === "update",
      ),
    ).toHaveLength(0);
    flush();
    window.document
      .querySelector("script")!
      .dispatchEvent(new window.Event("load"));
    expect(
      commands().filter(
        ([command, action]) => command === "consent" && action === "update",
      ),
    ).toEqual([["consent", "update", { analytics_storage: "granted" }]]);
  });
});

function startNavigation() {
  const { window, commands, flush } = start();
  const prevUrlRef = { current: "" };
  const visit = (url: string, title: string) => {
    window.history.pushState({}, "", url);
    window.document.title = title;
    runInNewContext(pageViewEffect, {
      window,
      document: window.document,
      URL: window.URL,
      reduceToOriginAndPath,
      reduceReferrer,
      location: {
        pathname: window.location.pathname,
        search: window.location.search,
      },
      navigation: { state: "idle" },
      prevUrlRef,
    });
  };
  return { visit, commands, flush };
}

describe("SPA page view attribution", () => {
  it("protects search titles across rapid navigation and retains ordinary titles", () => {
    const { visit, commands, flush } = startNavigation();
    visit("/search?q=IZ-prive", "Résultats pour IZ-prive");
    visit("/search/results?q=IZ-prive", "Recherche: IZ-prive | 2 résultats");
    visit("/pieces", "Recherche: IZ-prive | 2 résultats");
    visit("/blog", "Conseils auto");
    flush();
    const titles = commands()
      .filter(([command, name]) => command === "event" && name === "page_view")
      .map(([, , params]) => (params as { page_title: string }).page_title);
    expect(titles).toEqual([
      "Recherche",
      "Recherche",
      "Recherche",
      "Conseils auto",
    ]);
    expect(JSON.stringify(commands())).not.toContain("IZ-prive");
  });

  it("preserves each committed page and its referrer when idle callbacks run after another navigation", () => {
    const { visit, commands, flush } = startNavigation();
    visit("/pieces?marque=renault", "Catalogue Renault");
    visit("/blog?utm_source=test#ancre", "Conseils auto");
    flush();
    expect(
      commands()
        .filter(
          ([command, name]) => command === "event" && name === "page_view",
        )
        .map(([, , params]) => params),
    ).toEqual([
      {
        page_path: "/pieces",
        page_title: "Catalogue Renault",
        page_location: "https://automecanik.example/pieces",
        page_referrer: "https://search.example/resultats",
      },
      {
        page_path: "/blog",
        page_title: "Conseils auto",
        page_location: "https://automecanik.example/blog",
        page_referrer: "https://automecanik.example/pieces",
      },
    ]);
    visit("/blog?utm_source=test#ancre", "Conseils auto");
    flush();
    expect(
      commands().filter(
        ([command, name]) => command === "event" && name === "page_view",
      ),
    ).toHaveLength(2);
    visit("/blog?utm_source=autre", "Conseils auto");
    flush();
    const views = commands().filter(
      ([command, action]) => command === "event" && action === "page_view",
    );
    expect(views).toHaveLength(3);
    expect(views[2]?.[2]).toMatchObject({
      page_path: "/blog",
      page_location: "https://automecanik.example/blog",
      page_referrer: "https://automecanik.example/blog",
    });
    visit("/pieces?marque=renault", "Catalogue Renault");
    flush();
    expect(
      commands()
        .filter(
          ([command, name]) => command === "event" && name === "page_view",
        )
        .slice(-1)[0]?.[2],
    ).toEqual({
      page_path: "/pieces",
      page_title: "Catalogue Renault",
      page_location: "https://automecanik.example/pieces",
      page_referrer: "https://automecanik.example/blog",
    });
  });
});
