import { afterEach, describe, expect, it, vi } from "vitest";
import { cartSchema } from "~/schemas/cart.schemas";
import { getCart, updateQuantity } from "~/services/cart.server";
import { buildOrderLines } from "~/services/order.server";

vi.mock("~/utils/logger", () => ({
  logger: { error: vi.fn(), warn: vi.fn(), log: vi.fn(), debug: vi.fn() },
}));

function makeRequest(): Request {
  return new Request("http://localhost/cart", {
    headers: { Cookie: "connect.sid=abc" },
  });
}

afterEach(() => {
  vi.restoreAllMocks();
});

describe("cartServerService.updateQuantity", () => {
  afterEach(() => {
    vi.unstubAllGlobals();
  });
  it("envoie une quantité de remplacement avec la session du panier et transmet le refus", async () => {
    const send = vi
      .fn()
      .mockResolvedValue(
        Response.json({ message: "Quantité refusée" }, { status: 400 }),
      );
    vi.stubGlobal("fetch", send);
    await expect(
      updateQuantity(makeRequest(), "123", 2),
    ).resolves.toMatchObject({ success: false, error: "Quantité refusée" });
    expect(send).toHaveBeenCalledTimes(1);
    const [url, request] = send.mock.calls[0];
    expect(new URL(url).pathname).toBe("/api/cart/items");
    expect(request).toMatchObject({
      method: "POST",
      headers: { Cookie: "connect.sid=abc" },
    });
    expect(JSON.parse(request.body)).toEqual({
      product_id: 123,
      quantity: 2,
      replace: true,
    });
  });
});

describe("cartServerService.getCart — no silent fallback", () => {
  it("accepte un panier invité sans identifiant de compte", async () => {
    vi.stubGlobal(
      "fetch",
      vi.fn().mockResolvedValue(
        Response.json({
          user_id: null,
          cart_id: "guest-cart",
          items: [],
          totals: {},
          metadata: {},
        }),
      ),
    );
    const cart = await getCart(makeRequest());
    expect(cart.metadata?.session_id).toBe("guest-cart");
    expect(cart.metadata?.user_id).toBeUndefined();
    expect(cartSchema.safeParse(cart).success).toBe(true);
  });
  it("normalise un panier rempli (200)", async () => {
    const backend = {
      user_id: "usr_1",
      items: [{ id: "i1", product_id: "p1", quantity: 2, price: 10 }],
      totals: { total_items: 2, total: 20, subtotal: 20 },
      metadata: {},
    };
    vi.stubGlobal(
      "fetch",
      vi.fn().mockResolvedValue(
        new Response(JSON.stringify(backend), {
          status: 200,
          headers: { "Content-Type": "application/json" },
        }),
      ),
    );

    const cart = await getCart(makeRequest());
    expect(cart.items).toHaveLength(1);
    expect(cart.metadata?.user_id).toBe("usr_1");
    expect(cart.summary.total_price).toBe(20);
    // Aucun article factice (« T-Shirt Premium ») ne doit apparaître.
    expect(cart.items.some((i) => i.product_name === "T-Shirt Premium")).toBe(
      false,
    );
  });

  it("transmet la zone pour laquelle le port a été calculé", async () => {
    // DOM-TOM : aucun seuil de gratuité (`null`), transmis tel quel.
    const delivery = {
      zone: "domtom1",
      destination: "à La Réunion",
      free_from_subtotal: null,
    };
    vi.stubGlobal(
      "fetch",
      vi.fn().mockImplementation(
        async () =>
          new Response(
            JSON.stringify({
              items: [],
              totals: {},
              delivery,
            }),
          ),
      ),
    );
    expect((await getCart(makeRequest())).summary.delivery).toEqual(delivery);
  });

  it("aucune adresse connue (null) → aucune zone dans le panier", async () => {
    vi.stubGlobal(
      "fetch",
      vi
        .fn()
        .mockResolvedValue(
          new Response(
            JSON.stringify({ items: [], totals: {}, delivery: null }),
          ),
        ),
    );
    expect((await getCart(makeRequest())).summary.delivery).toBeUndefined();
  });

  it("traite un panier vide (200) comme un succès, pas une erreur", async () => {
    vi.stubGlobal(
      "fetch",
      vi.fn().mockResolvedValue(
        new Response(JSON.stringify({ items: [], totals: {}, metadata: {} }), {
          status: 200,
          headers: { "Content-Type": "application/json" },
        }),
      ),
    );

    const cart = await getCart(makeRequest());
    expect(cart.items).toEqual([]);
    expect(cart.summary.total_items).toBe(0);
  });

  it("PROPAGE une erreur si le backend répond non-2xx (jamais de panier démo)", async () => {
    vi.stubGlobal(
      "fetch",
      vi.fn().mockResolvedValue(
        new Response("boom", {
          status: 500,
          statusText: "Internal Server Error",
        }),
      ),
    );

    await expect(getCart(makeRequest())).rejects.toThrow(/responded 500/);
  });

  it("PROPAGE une erreur réseau (fetch rejette) — pas de fallback silencieux", async () => {
    vi.stubGlobal(
      "fetch",
      vi.fn().mockRejectedValue(new Error("ECONNREFUSED")),
    );

    await expect(getCart(makeRequest())).rejects.toThrow(/unreachable/);
  });

  it("RETENTE une fois sur erreur transitoire (503) puis réussit", async () => {
    const ok = new Response(
      JSON.stringify({ items: [], totals: {}, metadata: {} }),
      { status: 200, headers: { "Content-Type": "application/json" } },
    );
    const fetchMock = vi
      .fn()
      .mockResolvedValueOnce(new Response("busy", { status: 503 }))
      .mockResolvedValueOnce(ok);
    vi.stubGlobal("fetch", fetchMock);

    const cart = await getCart(makeRequest());
    expect(cart.items).toEqual([]);
    expect(fetchMock).toHaveBeenCalledTimes(2);
  });

  it("PROPAGE une erreur si le corps 200 est un JSON illisible", async () => {
    vi.stubGlobal(
      "fetch",
      vi.fn().mockResolvedValue(
        new Response("{ not json", {
          status: 200,
          headers: { "Content-Type": "application/json" },
        }),
      ),
    );

    await expect(getCart(makeRequest())).rejects.toThrow(/invalid JSON/);
  });

  it("PROPAGE une erreur si le corps 200 n'est pas un objet (jamais de panier démo)", async () => {
    vi.stubGlobal(
      "fetch",
      vi.fn().mockResolvedValue(
        new Response(JSON.stringify("unexpected"), {
          status: 200,
          headers: { "Content-Type": "application/json" },
        }),
      ),
    );

    await expect(getCart(makeRequest())).rejects.toThrow(/non-object body/);
  });
});

describe("cartServerService.getCart — attribution website_url (orl_website_url)", () => {
  it("conserve website_url jusqu'aux lignes de commande", async () => {
    const backend = {
      user_id: "usr_1",
      items: [
        {
          id: "i1",
          product_id: "123",
          quantity: 1,
          price: 10,
          website_url: "/pieces/filtre-a-huile-7.html",
        },
      ],
      totals: { total_items: 1, total: 10, subtotal: 10 },
      metadata: {},
    };
    vi.stubGlobal(
      "fetch",
      vi.fn().mockResolvedValue(
        new Response(JSON.stringify(backend), {
          status: 200,
          headers: { "Content-Type": "application/json" },
        }),
      ),
    );

    const cart = await getCart(makeRequest());
    expect(cart.items[0].website_url).toBe("/pieces/filtre-a-huile-7.html");

    const lines = buildOrderLines(cart.items);
    expect(lines[0].website_url).toBe("/pieces/filtre-a-huile-7.html");
  });
});
