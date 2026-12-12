// @vitest-environment node
/**
 * Video Hub : même garde d'accès que les autres routes d'administration (mandat IC).
 *
 * /admin/video-hub et ses sous-pages sont construites en production
 * (frontend/route-files.ts) et répondaient 200 sans session. La garde est posée
 * sur chaque loader et chaque action, pas seulement sur le layout : React Router
 * exécute les loaders en parallèle et sert `<page>.data?_routes=<id>`, qui
 * n'appelle que le loader demandé ; une action s'exécute avant tout loader.
 *
 * requireAdmin n'est pas simulé : seuls le contexte et fetch le sont.
 */
import { RouterContextProvider } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { userContext } from "~/utils/load-context";

type Handler = (args: {
  request: Request;
  params: Record<string, string>;
  context: RouterContextProvider;
}) => Promise<unknown>;

const modules = import.meta.glob<Record<string, unknown>>(
  "../../app/routes/admin.video-hub*.tsx",
  { eager: true },
);

const handlers = Object.entries(modules).flatMap(([path, mod]) =>
  (["loader", "action"] as const)
    .filter((kind) => typeof mod[kind] === "function")
    .map((kind) => ({
      name: `${path.split("/").pop()} ${kind}`,
      kind,
      handler: mod[kind] as Handler,
    })),
);

const fetchMock = vi.fn();

function call(handler: Handler, kind: "loader" | "action", user: unknown) {
  const context = new RouterContextProvider();
  context.set(userContext, user);
  return handler({
    request: new Request("http://localhost:3000/admin/video-hub", {
      method: kind === "action" ? "POST" : "GET",
      ...(kind === "action" ? { body: new URLSearchParams() } : {}),
    }),
    params: { briefId: "brief-fictif", executionLogId: "1" },
    context,
  });
}

async function thrownBy(promise: Promise<unknown>): Promise<unknown> {
  return promise.then(
    () => null,
    (error: unknown) => error,
  );
}

const user = (level: number, isAdmin = false) => ({
  id: "utilisateur-fictif",
  email: "utilisateur@example.com",
  level,
  isAdmin,
});

beforeEach(() => {
  fetchMock.mockReset();
  fetchMock.mockImplementation(async () => new Response("{}"));
  vi.stubGlobal("fetch", fetchMock);
});
afterEach(() => vi.unstubAllGlobals());

describe("Video Hub : garde d'administration", () => {
  it("couvre le layout, les sept sous-pages et leurs actions", () => {
    expect(Object.keys(modules)).toHaveLength(8);
    expect(handlers.filter((h) => h.kind === "loader")).toHaveLength(8);
    expect(handlers.filter((h) => h.kind === "action")).toHaveLength(4);
  });

  it.each(handlers)(
    "$name : sans session, redirige vers /login sans appeler l'API",
    async ({ handler, kind }) => {
      const thrown = await thrownBy(call(handler, kind, null));
      expect(thrown).toBeInstanceOf(Response);
      expect((thrown as Response).status).toBe(302);
      expect((thrown as Response).headers.get("Location")).toBe("/login");
      expect(fetchMock).not.toHaveBeenCalled();
    },
  );

  it.each(handlers)(
    "$name : compte client, redirige vers /unauthorized sans appeler l'API",
    async ({ handler, kind }) => {
      const thrown = await thrownBy(call(handler, kind, user(1)));
      expect(thrown).toBeInstanceOf(Response);
      expect((thrown as Response).headers.get("Location")).toBe(
        "/unauthorized",
      );
      expect(fetchMock).not.toHaveBeenCalled();
    },
  );

  it.each(handlers.filter((h) => h.kind === "loader"))(
    "$name : rôle admin, la page charge ses données",
    async ({ handler, kind }) => {
      expect(await thrownBy(call(handler, kind, user(9, true)))).toBeNull();
      expect(fetchMock).toHaveBeenCalled();
    },
  );
});
