import { afterEach, expect, it, vi } from "vitest";
import { cartApi } from "~/services/cart.api";

afterEach(() => {
  vi.unstubAllGlobals();
});

it.each([
  [200, { success: false, message: "refus" }, false],
  [200, {}, false],
  [400, { success: true }, false],
  [201, { success: true }, true],
] as const)(
  "vérifie la confirmation applicative pour HTTP %i et %j",
  async (status, data, success) => {
    vi.stubGlobal(
      "fetch",
      vi.fn().mockResolvedValue(Response.json(data, { status })),
    );
    expect((await cartApi.addItem(6381981, 1, 19052)).success).toBe(success);
  },
);
