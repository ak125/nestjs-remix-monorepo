import { act, renderHook, waitFor } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { useCart } from "~/hooks/useCart";
import { useRootCart } from "~/hooks/useRootData";

const { loader, addItem } = vi.hoisted(() => ({
  loader: vi.fn(),
  addItem: vi.fn(),
}));
vi.mock("react-router", () => ({ useRouteLoaderData: loader }));

vi.mock("~/services/cart.api", () => ({
  cartApi: { addItem },
  formatPrice: vi.fn(),
  getProductImageUrl: vi.fn(),
}));
vi.mock("~/utils/funnel-beacon", () => ({
  emitFunnel: vi.fn(),
  getFunnelSessionId: vi.fn(),
}));

const empty = { items: [], summary: { total_items: 0, subtotal: 0 } };
const confirmed = {
  items: [{ product_id: 6381981, quantity: 1, price: 10.56 }],
  summary: { total_items: 1, subtotal: 10.56 },
};

describe("confirmation du panier invité", () => {
  it("affiche le panier confirmé dans le volet monté, même si le premier chargement finit après", async () => {
    let resolve!: (cart: typeof empty) => void;
    const cart = new Promise<typeof empty>((done) => {
      resolve = done;
    });
    loader.mockReturnValue({ cart });
    const sidebar = renderHook(() => useRootCart());
    const button = renderHook(() => useCart());
    addItem.mockResolvedValueOnce({ success: true, cart: confirmed });
    await act(async () => {
      expect(await button.result.current.addToCart(6381981, 1, 19052)).toBe(
        true,
      );
    });
    expect(sidebar.result.current?.summary.subtotal).toBe(10.56);
    await act(async () => {
      resolve(empty);
      await cart;
    });
    expect(sidebar.result.current?.summary.total_items).toBe(1);
    loader.mockReturnValue({ cart: Promise.resolve(empty) });
    sidebar.rerender();
    await waitFor(() =>
      expect(sidebar.result.current?.summary.total_items).toBe(0),
    );
  });
  it("un refus ne publie aucun nouveau panier", async () => {
    loader.mockReturnValue({ cart: empty });
    const sidebar = renderHook(() => useRootCart());
    const button = renderHook(() => useCart());
    addItem.mockResolvedValueOnce({ success: false, cart: confirmed });
    await act(async () => {
      expect(await button.result.current.addToCart(6381981)).toBe(false);
    });
    expect(sidebar.result.current?.summary.total_items).toBe(0);
  });
});
