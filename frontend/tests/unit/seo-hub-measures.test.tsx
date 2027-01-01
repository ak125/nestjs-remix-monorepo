/**
 * SEO Hub vu de l'administrateur : le chargeur réel reçoit une panne, l'écran la
 * dit. Aucun « 0 », aucun « Aucune alerte active », aucun succès inventé.
 */
import {
  COCKPIT_MEASURES,
  type CockpitDashboard,
  type Measure,
} from "@repo/seo-types";
import { cleanup, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import * as audit from "~/routes/admin.seo-hub.audit";
import * as content from "~/routes/admin.seo-hub.content._index";
import * as hub from "~/routes/admin.seo-hub._index";
import * as clusters from "~/routes/admin.seo-hub.keyword-clusters";
import * as monitoring from "~/routes/admin.seo-hub.monitoring";

const state = vi.hoisted(() => ({ data: {} as unknown }));
vi.mock("react-router", async (original) => ({
  ...(await original<typeof import("react-router")>()),
  useLoaderData: () => state.data,
  useFetcher: () => ({ submit: vi.fn(), data: undefined }),
  useSearchParams: () => [new URLSearchParams(), vi.fn()],
  Link: ({ children }: { children: React.ReactNode }) => <a>{children}</a>,
}));

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

const measure = (over: Partial<Measure> = {}): Measure => ({
  valeur: 0,
  unite: "URL",
  statut: "verifie",
  source: "essai",
  observe_le: "2026-12-30T10:00:00.000Z",
  periode: null,
  couverture: null,
  cause: null,
  ...over,
});
const board = (over: Partial<CockpitDashboard["mesures"]> = {}) => ({
  status: "WARNING",
  score: { min: 72, max: 72, non_mesures: [] },
  mesures: {
    ...Object.fromEntries(COCKPIT_MEASURES.map((k) => [k, measure()])),
    ...over,
  },
});
const ok = (data: unknown) => () => Response.json({ success: true, data });
const http = (status: number) => () =>
  Response.json({ message: "non" }, { status });
const healthy = {
  alertes: [],
  sources: [
    { source: "essai", statut: "verifie", observe_le: null, cause: null },
  ],
};

async function open(
  route: { loader: unknown; default: React.ComponentType },
  replies: Record<string, () => Response | Promise<Response>>,
) {
  vi.stubGlobal(
    "fetch",
    vi.fn(async (url: string) => {
      const hit = Object.keys(replies).find((key) => url.includes(key));
      return hit ? replies[hit]() : http(500)();
    }),
  );
  state.data = await (route.loader as (a: object) => Promise<unknown>)({
    request: new Request("http://127.0.0.1:3000/admin/seo-hub"),
  });
  const Page = route.default;
  return render(<Page />);
}

const BROKEN: [string, () => Response | Promise<Response>, RegExp][] = [
  ["403", http(403), /accès refusé \(403\)/],
  ["500", http(500), /erreur du service \(500\)/],
  [
    "délai dépassé",
    () => Promise.reject(new DOMException("trop long", "TimeoutError")),
    /délai de réponse dépassé/,
  ],
  ["JSON invalide", () => new Response("<html>"), /réponse illisible/],
  [
    "échec métier",
    () => Response.json({ success: false, data: [] }),
    /signale un échec/,
  ],
  ["champ manquant", ok({ status: "HEALTHY" }), /réponse incomplète/],
];

describe("SEO Hub : tableau", () => {
  it.each(BROKEN)(
    "%s : ni zéro ni « aucune alerte »",
    async (_, reply, why) => {
      const { container } = await open(hub, { "seo-cockpit": reply });
      expect(screen.getAllByText(why).length).toBeGreaterThan(0);
      expect(screen.queryByText("Aucune alerte active")).toBeNull();
      expect(container.textContent).not.toMatch(/(^|\D)0( ?%|\D|$)/);
    },
  );

  it("alertes seules en panne : le tableau valide reste lisible", async () => {
    await open(hub, {
      dashboard: ok(board({ totalUrls: measure({ valeur: 321_000 }) })),
      alerts: http(500),
    });
    expect(screen.getByText(/321.000/)).toBeTruthy();
    expect(screen.getByText(/Alertes indisponibles/)).toBeTruthy();
    expect(screen.queryByText("Aucune alerte active")).toBeNull();
  });

  it("zéro réel et liste vide valide s'affichent comme tels", async () => {
    await open(hub, { dashboard: ok(board()), alerts: ok(healthy) });
    expect(screen.getAllByText("0").length).toBeGreaterThan(5);
    expect(screen.getByText("Aucune alerte active")).toBeTruthy();
    expect(screen.getByText("72 %")).toBeTruthy();
  });

  it("liste vide avec une source muette : la source est nommée", async () => {
    await open(hub, {
      dashboard: ok(board()),
      alerts: ok({
        alertes: [],
        sources: [
          {
            source: "complétude des gammes",
            statut: "indisponible",
            observe_le: null,
            cause: "statement timeout",
          },
        ],
      }),
    });
    expect(screen.queryByText("Aucune alerte active")).toBeNull();
    expect(screen.getByText(/complétude des gammes/)).toBeTruthy();
  });

  it("un encadrement non conclu n'est pas un feu vert", async () => {
    await open(hub, {
      dashboard: ok({
        ...board({
          crawl24h: measure({
            valeur: null,
            statut: "non_mesure",
            cause: "non branché",
          }),
        }),
        status: "UNKNOWN",
        score: { min: 38, max: 88, non_mesures: ["passages de Googlebot"] },
      }),
      alerts: ok(healthy),
    });
    expect(screen.getByText("38 à 88 %")).toBeTruthy();
    expect(screen.getByText("Non conclu")).toBeTruthy();
    expect(screen.getByText("Non mesuré")).toBeTruthy();
  });
});

describe("SEO Hub : autres écrans", () => {
  it.each([
    ["contenu", content, /erreur du service \(500\)/],
    ["groupes", clusters, /Groupes de mots-clés indisponibles/],
    ["audit", audit, /Statistiques indisponibles/],
    ["suivi", monitoring, /Crawl indisponible/],
  ])("%s en panne : la panne se voit", async (_, route, text) => {
    await open(route, {});
    expect(screen.getAllByText(text).length).toBeGreaterThan(0);
    expect(screen.queryByText("0")).toBeNull();
    expect(screen.queryByText(/^Aucun/)).toBeNull();
  });

  it("contenu : totaux, publiés et brouillons viennent de l'API", async () => {
    await open(content, {
      "content/stats": ok({
        r4Total: measure({ valeur: 120 }),
        r4Published: measure({ valeur: 100 }),
        r5Total: measure({ valeur: 40 }),
        r5Published: measure({
          valeur: null,
          statut: "indisponible",
          cause: "panne",
        }),
        conseils: measure({ valeur: 85 }),
        guides: measure({ valeur: 12 }),
      }),
    });
    expect(screen.getByText("120")).toBeTruthy();
    expect(screen.getByText("20 brouillons")).toBeTruthy();
    expect(screen.getByText("Brouillons non connus")).toBeTruthy();
    expect(screen.getAllByText("85")).toHaveLength(2);
  });

  it("suivi : sans aucun passage enregistré, le crawl est non mesuré", async () => {
    await open(monitoring, { "/crawl": ok([]) });
    expect(screen.getByText(/Crawl non mesuré/)).toBeTruthy();
    expect(screen.queryByText("0")).toBeNull();
  });
});
