import { type LoaderFunctionArgs, RouterContextProvider } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";
import { headers as cartHeaders, loader as loadCart } from "~/routes/cart";
import {
  headers as checkoutHeaders,
  loader as loadCheckout,
} from "~/routes/checkout";
import { setVehicleCookie } from "~/utils/vehicle-cookie";

vi.mock("~/auth/unified.server", () => ({ getOptionalUser: async () => null }));
vi.mock("~/services/payment.server", () => ({
  getAvailablePaymentMethods: async () => [],
}));
vi.mock("~/utils/logger", () => ({
  logger: { error: vi.fn(), warn: vi.fn(), log: vi.fn(), debug: vi.fn() },
}));

afterEach(() => {
  vi.unstubAllGlobals();
});

const cookie = setVehicleCookie({
  marque_id: 140,
  marque_name: "Renault",
  marque_alias: "renault",
  modele_id: 140004,
  modele_name: "Clio III",
  modele_alias: "clio-iii",
  year: 2010,
  type_id: 19051,
  type_name: "1.5 dCi 68 ch",
  type_alias: "1-5-dci",
}).split(";")[0];

function args(path: string, selected = true): LoaderFunctionArgs {
  return {
    request: new Request("http://localhost" + path, {
      headers: selected ? { Cookie: cookie } : {},
    }),
    params: {},
    context: new RouterContextProvider(),
    url: new URL("http://localhost" + path),
    pattern: path,
  };
}

function backend(types: (number | undefined)[]) {
  const suggestions: string[] = [];
  const items = types.map((type_id, i) => ({
    id: String(i),
    product_id: String(i + 1),
    product_name: "Filtre",
    pg_id: 7,
    quantity: 1,
    price: 12,
    type_id,
    created_at: "2026-12-01T00:00:00Z",
    updated_at: "2026-12-01T00:00:00Z",
  }));
  vi.stubGlobal("fetch", async (input: RequestInfo | URL) => {
    const path = new URL(String(input)).pathname;
    if (path === "/api/cart")
      return Response.json({
        items,
        totals: { total_items: items.length, total: items.length * 12 },
      });
    suggestions.push(path);
    return Response.json({ data: { cross_gammes: [] } });
  });
  return suggestions;
}

describe("Véhicule du panier et de la commande", () => {
  it("propose le véhicule choisi dans le panier vide uniquement comme lien de reprise", async () => {
    const suggestions = backend([]);
    const result = await loadCart(args("/cart"));
    expect(result.success).toBe(true);
    expect(result.vehicle?.type_id).toBe(19051);
    expect(suggestions).toEqual([]);
  });

  it.each([
    {
      name: "même véhicule",
      types: [19051, 19051],
      selected: true,
      visible: true,
      target: 19051,
    },
    {
      name: "passage de 86 à 68 ch",
      types: [19052],
      selected: true,
      visible: false,
      target: 19052,
    },
    {
      name: "sélection effacée",
      types: [19052],
      selected: false,
      visible: false,
      target: 19052,
    },
    {
      name: "articles sans véhicule",
      types: [undefined],
      selected: true,
      visible: false,
      target: null,
    },
    {
      name: "véhicule partiellement renseigné",
      types: [19051, undefined],
      selected: true,
      visible: false,
      target: null,
    },
    {
      name: "véhicules différents même en présence d'une majorité",
      types: [19051, 19051, 19052],
      selected: true,
      visible: false,
      target: null,
    },
    {
      name: "identifiant non valide",
      types: [-1],
      selected: true,
      visible: false,
      target: null,
    },
  ])("$name", async ({ types, selected, visible, target }) => {
    const suggestions = backend(types);
    const cart = await loadCart(args("/cart", selected));
    const checkout = await loadCheckout(args("/checkout", selected));
    expect(cart.success).toBe(true);
    expect(cart.vehicle?.type_id ?? null).toBe(visible ? 19051 : null);
    expect(checkout).toMatchObject({
      vehicle: cart.vehicle,
      cart: {
        items: cart.cart.items,
        summary: { total_price: 12 * types.length },
      },
    });
    expect(cart.cart.items.map((item) => item.type_id)).toEqual(types);
    expect(suggestions).toEqual(
      target ? ["/api/cross-selling/v5/" + target + "/7"] : [],
    );
  });
});

describe("Cache du véhicule en visite anonyme", () => {
  it.each([
    ["/cart", cartHeaders],
    ["/checkout", checkoutHeaders],
  ] as const)(
    "%s ne réutilise pas le véhicule après un changement ou un effacement",
    (_path, headers) => {
      const result = new Headers(
        headers({
          parentHeaders: new Headers({
            "Cache-Control": "private, max-age=60",
          }),
          loaderHeaders: new Headers(),
          actionHeaders: new Headers(),
          errorHeaders: undefined,
        }),
      );
      expect(result.get("Cache-Control")).toBe(
        "private, no-cache, no-store, must-revalidate",
      );
    },
  );
});
