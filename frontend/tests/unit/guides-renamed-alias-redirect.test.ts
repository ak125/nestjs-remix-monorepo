/**
 * Mandat LC (2.3) — anciennes adresses de guides et de page de référence dont
 * l'alias a été écrit autrement (mot manquant, faute de frappe, singulier ou
 * pluriel). Elles répondaient 404 alors que le guide existe sous un autre alias.
 *
 * Contrat épinglé :
 *   - l'ancien alias répond 301, en un seul saut, vers le guide qui existe ;
 *   - la cible est vérifiée avant de rediriger : absente → 404 comme avant,
 *     illisible (panne, délai) → 503 non mis en cache, jamais 404 ni 301 ;
 *   - un alias hors liste ne coûte aucun appel de plus et répond comme avant ;
 *   - aucune cible n'est elle-même redirigée, aucune ne sort du site.
 */
import { afterEach, describe, expect, it, vi } from "vitest";

import {
  headers as conseilsHeaders,
  loader as conseilsLoader,
} from "~/routes/blog-pieces-auto.conseils.$pg_alias";
import { loader as referenceLoader } from "~/routes/reference-auto.$slug";

vi.mock("~/utils/logger", () => ({
  logger: { log: vi.fn(), error: vi.fn(), warn: vi.fn(), info: vi.fn() },
}));

type Answer = number | Error | Record<string, unknown>;

/** API interne simulée, par chemin exact ; un chemin non prévu répond 404. */
function stubApi(routes: Record<string, Answer>): string[] {
  const calls: string[] = [];
  const known = new Map(Object.entries(routes));
  vi.stubGlobal(
    "fetch",
    vi.fn(async (input: string | URL | Request) => {
      const { pathname } = new URL(
        input instanceof Request ? input.url : String(input),
      );
      calls.push(pathname);
      // Map : un chemin nommé comme une propriété d'objet ne répond pas par elle.
      const answer = known.get(pathname) ?? 404;
      if (answer instanceof Error) throw answer;
      if (typeof answer === "number") {
        return new Response("{}", { status: answer });
      }
      return new Response(JSON.stringify(answer));
    }),
  );
  return calls;
}

afterEach(() => vi.unstubAllGlobals());

// ─── Guides : /blog-pieces-auto/conseils/{alias} ─────────────────────────────

const RENAMED_GUIDES = [
  ["galet-enrouleur-de-courroie", "galet-enrouleur-de-courroie-d-accessoire"],
  ["joint-de-cache-culbuteur", "joint-de-cache-culbuteurs"],
  ["pompe-a-carbarunt", "pompe-a-carburant"],
  ["contacteur-de-recul", "contacteur-de-feu-de-recul"],
  ["contacteur-de-feux-de-recul", "contacteur-de-feu-de-recul"],
  ["interrupteur-des-freins", "interrupteur-des-feux-de-freins"],
  ["cremaillere-de-direction", "cremailliere-de-direction"],
] as const;

const r3 = (alias: string) => "/api/r3-guide/" + alias;
const article = (alias: string) => "/api/blog/article/" + alias;
const guidePayload = (alias: string) => ({
  success: true,
  data: { page: { pg_id: 1, pg_alias: alias } },
});

type Thrown = {
  status?: number;
  headers?: Headers;
  init?: { status?: number; headers?: Record<string, string> };
};

async function conseilsThrownBy(alias: string, search = ""): Promise<Thrown> {
  try {
    await conseilsLoader({
      request: new Request(
        "https://www.automecanik.com/blog-pieces-auto/conseils/" +
          alias +
          search,
      ),
      params: { pg_alias: alias },
      context: {},
    } as never);
  } catch (e) {
    return e as Thrown;
  }
  throw new Error("le loader n'a rien levé");
}

type HeadersArgs = Parameters<typeof conseilsHeaders>[0];
const conseilsHeadersFor = (thrown: Thrown) =>
  conseilsHeaders({
    loaderHeaders: new Headers(),
    parentHeaders: new Headers(),
    actionHeaders: new Headers(),
    errorHeaders: thrown.init?.headers
      ? new Headers(thrown.init.headers)
      : undefined,
  } as unknown as HeadersArgs) as Record<string, string>;

describe("conseils — ancien alias de guide écrit autrement", () => {
  it.each(RENAMED_GUIDES)(
    "%s → 301 en un saut vers /conseils/%s",
    async (oldAlias, target) => {
      const calls = stubApi({ [r3(target)]: guidePayload(target) });

      const thrown = await conseilsThrownBy(oldAlias);

      expect(thrown).toBeInstanceOf(Response);
      expect(thrown.status).toBe(301);
      expect(thrown.headers?.get("Location")).toBe(
        "/blog-pieces-auto/conseils/" + target,
      );
      // La cible a été lue avant de rediriger ; l'ancien repli ba_alias n'a pas
      // été interrogé.
      expect(calls).toEqual([r3(oldAlias), r3(target)]);
    },
  );

  it("les paramètres d'adresse ne suivent pas, comme la redirection ba_alias voisine", async () => {
    stubApi({
      [r3("pompe-a-carburant")]: guidePayload("pompe-a-carburant"),
    });

    const thrown = await conseilsThrownBy("pompe-a-carbarunt", "?utm_source=x");

    expect(thrown.status).toBe(301);
    expect(thrown.headers?.get("Location")).toBe(
      "/blog-pieces-auto/conseils/pompe-a-carburant",
    );
  });

  it("cible absente → pas de redirection, 404 non mis en cache comme avant", async () => {
    const calls = stubApi({});

    const thrown = await conseilsThrownBy("pompe-a-carbarunt");

    expect(thrown).not.toBeInstanceOf(Response);
    expect(thrown.init?.status).toBe(404);
    expect(conseilsHeadersFor(thrown)["Cache-Control"]).toBe(
      "no-cache, no-store, must-revalidate",
    );
    // Le repli ba_alias existant garde la main après la liste.
    expect(calls).toEqual([
      r3("pompe-a-carbarunt"),
      r3("pompe-a-carburant"),
      article("pompe-a-carbarunt"),
    ]);
  });

  it.each([
    ["réponse 500", 500],
    ["réponse 429", 429],
    ["réseau coupé", new TypeError("fetch failed")],
  ] as const)(
    "lecture de la cible en panne (%s) → 503 non mis en cache, ni 404 ni 301",
    async (_cas, failure) => {
      stubApi({ [r3("pompe-a-carburant")]: failure });

      const thrown = await conseilsThrownBy("pompe-a-carbarunt");

      expect(thrown).not.toBeInstanceOf(Response);
      expect(thrown.init?.status).toBe(503);
      expect(conseilsHeadersFor(thrown)).toEqual({
        "Cache-Control": "no-cache, no-store, must-revalidate",
        "Retry-After": "60",
      });
    },
  );

  it("alias hors liste : aucun appel de plus, 404 comme avant", async () => {
    const calls = stubApi({});

    const thrown = await conseilsThrownBy("alias-inconnu");

    expect(thrown.init?.status).toBe(404);
    expect(calls).toEqual([r3("alias-inconnu"), article("alias-inconnu")]);
  });

  it.each(["constructor", "toString", "__proto__", "hasOwnProperty"])(
    "nom de propriété JavaScript « %s » : jamais pris pour un ancien alias",
    async (alias) => {
      const calls = stubApi({});

      const thrown = await conseilsThrownBy(alias);

      expect(thrown.init?.status).toBe(404);
      expect(calls).toEqual([r3(alias), article(alias)]);
    },
  );

  it("aucune boucle ni chaîne : une cible sans guide n'est jamais redirigée", async () => {
    const olds = new Set<string>(RENAMED_GUIDES.map(([oldAlias]) => oldAlias));
    for (const [, target] of RENAMED_GUIDES) {
      expect(olds.has(target)).toBe(false);
      stubApi({});
      const thrown = await conseilsThrownBy(target);
      expect(thrown.init?.status).toBe(404);
    }
  });
});

// ─── Référence : /reference-auto/{slug} ──────────────────────────────────────

const OLD_REF = "p-d-amorcage";
const NEW_REF = "pompe-d-amorcage";
const ref = (slug: string) => "/api/seo/reference/" + slug;
const refRedirect = (slug: string) => "/api/seo/reference/redirect/" + slug;
const refPayload = (slug: string) => ({ slug, title: "Pompe d'amorçage" });

async function referenceOutcome(slug: string): Promise<Response | unknown> {
  try {
    return await referenceLoader({
      params: { slug },
      request: new Request("https://www.automecanik.com/reference-auto/" + slug),
      context: {},
    } as never);
  } catch (e) {
    return e;
  }
}

describe("reference-auto — ancien slug écrit autrement", () => {
  it("p-d-amorcage → 301 en un saut vers /reference-auto/pompe-d-amorcage", async () => {
    const calls = stubApi({ [ref(NEW_REF)]: refPayload(NEW_REF) });

    const outcome = (await referenceOutcome(OLD_REF)) as Response;

    expect(outcome).toBeInstanceOf(Response);
    expect(outcome.status).toBe(301);
    expect(outcome.headers.get("Location")).toBe("/reference-auto/" + NEW_REF);
    // Comme la redirection voisine de ce loader : jamais gardée en cache.
    expect(outcome.headers.get("Cache-Control")).toBe("no-store");
    expect(calls).toContain(ref(NEW_REF));
  });

  it("cible elle-même consolidée vers un guide → 301 direct vers le guide, sans chaîne", async () => {
    stubApi({
      [ref(NEW_REF)]: refPayload(NEW_REF),
      [refRedirect(NEW_REF)]: {
        redirect_to: "/blog-pieces-auto/conseils/pompe-d-amorcage",
      },
    });

    const outcome = (await referenceOutcome(OLD_REF)) as Response;

    expect(outcome.status).toBe(301);
    expect(outcome.headers.get("Location")).toBe(
      "/blog-pieces-auto/conseils/pompe-d-amorcage",
    );
  });

  it("consolidation de la cible vers un autre domaine → ignorée, la cible du site est gardée", async () => {
    stubApi({
      [ref(NEW_REF)]: refPayload(NEW_REF),
      [refRedirect(NEW_REF)]: { redirect_to: "https://evil.example/x" },
    });

    const outcome = (await referenceOutcome(OLD_REF)) as Response;

    expect(outcome.status).toBe(301);
    expect(outcome.headers.get("Location")).toBe("/reference-auto/" + NEW_REF);
  });

  it("cible absente → 404 comme avant, pas de redirection", async () => {
    stubApi({});

    const outcome = (await referenceOutcome(OLD_REF)) as Response;

    expect(outcome).toBeInstanceOf(Response);
    expect(outcome.status).toBe(404);
    expect(outcome.headers.get("Location")).toBeNull();
  });

  it.each([
    ["réponse 500", 500],
    ["réponse 429", 429],
    ["réseau coupé", new TypeError("fetch failed")],
  ] as const)(
    "lecture de la cible en panne (%s) → 503 Retry-After, ni 404 ni 301",
    async (_cas, failure) => {
      stubApi({ [ref(NEW_REF)]: failure });

      const outcome = (await referenceOutcome(OLD_REF)) as Response;

      expect(outcome).toBeInstanceOf(Response);
      expect(outcome.status).toBe(503);
      expect(outcome.headers.get("Retry-After")).toBe("60");
      expect(outcome.headers.get("Location")).toBeNull();
    },
  );

  it("l'ancien slug existe à nouveau côté backend → page servie, la liste n'est pas consultée", async () => {
    const calls = stubApi({
      [ref(OLD_REF)]: refPayload(OLD_REF),
      [ref(NEW_REF)]: refPayload(NEW_REF),
    });

    const outcome = await referenceOutcome(OLD_REF);

    expect(outcome).not.toBeInstanceOf(Response);
    expect(calls).not.toContain(ref(NEW_REF));
  });

  it.each(["slug-inconnu", "constructor", "tostring"])(
    "slug hors liste « %s » : aucun appel de plus, 404 comme avant",
    async (slug) => {
      const calls = stubApi({});

      const outcome = (await referenceOutcome(slug)) as Response;

      expect(outcome.status).toBe(404);
      expect([...calls].sort()).toEqual(
        [ref(slug), ref(slug) + "/related", refRedirect(slug)].sort(),
      );
    },
  );

  it("aucune boucle : la cible sans page répond 404, jamais une redirection", async () => {
    stubApi({});

    const outcome = (await referenceOutcome(NEW_REF)) as Response;

    expect(outcome.status).toBe(404);
    expect(outcome.headers.get("Location")).toBeNull();
  });
});
