import { act, renderHook } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { useDeliveryShipping } from "~/hooks/useDeliveryShipping";

/**
 * Mandat IC, complément 1 — le tunnel envoie l'adresse au panier et n'annonce un
 * port `ready` que si le panier relu porte la zone répondue pour elle.
 */
const revalidate = vi.hoisted(() => vi.fn());
vi.mock("react-router", () => ({ useRevalidator: () => ({ revalidate }) }));
vi.mock("~/utils/logger", () => ({ logger: { error: vi.fn() } }));

const fetchMock = vi.fn();
const answer = (zone: string) =>
  new Response(JSON.stringify({ success: true, shipping: { zone } }));

beforeEach(() => {
  vi.useFakeTimers();
  revalidate.mockReset().mockResolvedValue(undefined);
  fetchMock.mockReset().mockImplementation(async () => answer("domtom1"));
  vi.stubGlobal("fetch", fetchMock);
});
afterEach(() => {
  vi.useRealTimers();
  vi.unstubAllGlobals();
});

type Props = { zipCode: string; zone?: string };

function setup(initialProps: Props) {
  return renderHook(
    ({ zipCode, zone }: Props) =>
      useDeliveryShipping(
        { zipCode, country: "France" },
        zone
          ? { zone, destination: null, free_from_subtotal: null }
          : undefined,
      ),
    { initialProps },
  );
}
const wait = () => act(() => vi.advanceTimersByTimeAsync(300));

describe("useDeliveryShipping", () => {
  it("code postal incomplet → aucun appel, paiement non prêt", async () => {
    const { result } = setup({ zipCode: "97" });
    await wait();
    expect(result.current.status).toBe("incomplete");
    expect(fetchMock).not.toHaveBeenCalled();
  });

  it("envoie l'adresse, relit le panier, puis devient prêt", async () => {
    const { result, rerender } = setup({ zipCode: "97400" });
    expect(result.current.status).toBe("pending");
    revalidate.mockImplementation(async () => {
      rerender({ zipCode: "97400", zone: "domtom1" });
    });
    await wait();

    expect(fetchMock).toHaveBeenCalledTimes(1);
    const [url, init] = fetchMock.mock.calls[0];
    expect(url).toBe("/api/cart/shipping");
    expect(JSON.parse(init.body)).toEqual({
      postalCode: "97400",
      country: "France",
    });
    expect(revalidate).toHaveBeenCalledTimes(1);
    expect(result.current.status).toBe("ready");
  });

  it("changement d'adresse → plus prêt, même si la zone du panier est connue", async () => {
    const { result, rerender } = setup({ zipCode: "97400", zone: "domtom1" });
    await wait();
    expect(result.current.status).toBe("ready");
    rerender({ zipCode: "75002", zone: "domtom1" });
    expect(result.current.status).toBe("pending");
  });

  it("une saisie rapide n'envoie que la dernière adresse", async () => {
    const { rerender } = setup({ zipCode: "97400" });
    await act(() => vi.advanceTimersByTimeAsync(100));
    rerender({ zipCode: "20200" });
    await wait();
    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(JSON.parse(fetchMock.mock.calls[0][1].body).postalCode).toBe(
      "20200",
    );
  });

  it("appel refusé → erreur sans boucle, puis nouvel essai à la demande", async () => {
    fetchMock.mockResolvedValue(new Response("", { status: 500 }));
    const { result } = setup({ zipCode: "97400", zone: "domtom1" });
    await wait();
    await wait();
    expect(result.current.status).toBe("error");
    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(revalidate).not.toHaveBeenCalled();

    act(() => result.current.retry());
    expect(result.current.status).toBe("pending");
    await wait();
    expect(fetchMock).toHaveBeenCalledTimes(2);
  });

  it("panier relu sur une autre zone → erreur, jamais prêt", async () => {
    const { result } = setup({ zipCode: "97400", zone: "france" });
    await wait();
    expect(revalidate).toHaveBeenCalledTimes(1);
    expect(result.current.status).toBe("error");
  });
});
