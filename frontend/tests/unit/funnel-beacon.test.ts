import { describe, it, expect, beforeEach, afterEach, vi } from "vitest";
import { classifyReferrer, emitFunnel } from "~/utils/funnel-beacon";

describe("classifyReferrer", () => {
  // Cleanup avant ET après chaque test : évite leak de stub entre tests
  // (un test qui fail au milieu pourrait laisser le stub actif sinon).
  beforeEach(() => {
    vi.unstubAllGlobals();
  });
  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it('returns "direct" if no referrer', () => {
    vi.stubGlobal("document", { referrer: "" });
    vi.stubGlobal("window", { location: { hostname: "www.automecanik.com" } });
    expect(classifyReferrer()).toBe("direct");
  });

  it('returns "internal" for same-host www referrer', () => {
    vi.stubGlobal("document", {
      referrer: "https://www.automecanik.com/blog-pieces-auto/conseils/cardan",
    });
    vi.stubGlobal("window", { location: { hostname: "www.automecanik.com" } });
    expect(classifyReferrer()).toBe("internal");
  });

  it('returns "internal" for apex referrer (non-www → www)', () => {
    vi.stubGlobal("document", { referrer: "https://automecanik.com/anything" });
    vi.stubGlobal("window", { location: { hostname: "www.automecanik.com" } });
    expect(classifyReferrer()).toBe("internal");
  });

  it('returns "internal" for any automecanik.com subdomain', () => {
    vi.stubGlobal("document", { referrer: "https://blog.automecanik.com/x" });
    vi.stubGlobal("window", { location: { hostname: "www.automecanik.com" } });
    expect(classifyReferrer()).toBe("internal");
  });

  it('returns "organic" for google referrer', () => {
    vi.stubGlobal("document", {
      referrer: "https://www.google.fr/search?q=cardan+206",
    });
    vi.stubGlobal("window", { location: { hostname: "www.automecanik.com" } });
    expect(classifyReferrer()).toBe("organic");
  });

  it('returns "other" for arbitrary external referrer', () => {
    vi.stubGlobal("document", { referrer: "https://example.com/whatever" });
    vi.stubGlobal("window", { location: { hostname: "www.automecanik.com" } });
    expect(classifyReferrer()).toBe("other");
  });

  it('returns "direct" in SSR (no window)', () => {
    vi.stubGlobal("window", undefined);
    expect(classifyReferrer()).toBe("direct");
  });
});

describe("emitFunnel", () => {
  let sendBeacon: ReturnType<typeof vi.fn>;

  async function sentBody(): Promise<Record<string, unknown>> {
    expect(sendBeacon).toHaveBeenCalledTimes(1);
    const [endpoint, blob] = sendBeacon.mock.lastCall as [string, Blob];
    expect(endpoint).toBe("/api/seo/funnel/event");
    return JSON.parse(await blob.text()) as Record<string, unknown>;
  }

  beforeEach(() => {
    vi.unstubAllGlobals();
    sendBeacon = vi.fn().mockReturnValue(true);
    Object.defineProperty(navigator, "sendBeacon", {
      value: sendBeacon,
      configurable: true,
      writable: true,
    });
  });

  afterEach(() => {
    Reflect.deleteProperty(navigator, "sendBeacon");
    window.history.replaceState({}, "", "/");
  });

  it("sends origin and path as the default entity_url, without query string or fragment", async () => {
    window.history.replaceState({}, "", "/diagnostic-auto?session=1b4e28ba&utm_source=google#resultat");
    emitFunnel({
      event_type: "diag_hub_view",
      payload: { session_id: "sid-12345678", device: "desktop" },
    });

    expect((await sentBody()).entity_url).toBe(`${window.location.origin}/diagnostic-auto`);
  });

  it("keeps an entity_url given by the caller", async () => {
    window.history.replaceState({}, "", "/diagnostic-auto?session=1b4e28ba");
    emitFunnel({
      event_type: "diag_hub_view",
      entity_url: "https://www.automecanik.com/diagnostic-auto",
      payload: { session_id: "sid-12345678", device: "desktop" },
    });

    expect((await sentBody()).entity_url).toBe("https://www.automecanik.com/diagnostic-auto");
  });

  it("reduces an entity_url given by the caller to origin and path", async () => {
    emitFunnel({
      event_type: "diag_hub_view",
      entity_url:
        "https://www.automecanik.com/diagnostic-auto?session=1b4e28ba#resultat",
      payload: { session_id: "sid-12345678", device: "desktop" },
    });

    expect((await sentBody()).entity_url).toBe("https://www.automecanik.com/diagnostic-auto");
  });

  it("sends payload.source_url as a path, without query string or fragment", async () => {
    emitFunnel({
      event_type: "r2_add_to_cart",
      payload: {
        session_id: "sid-12345678",
        product_id: "7282494",
        quantity: 1,
        unit_price_cents: 1990,
        source_url: "/pieces/a-1/b-2/c-3/d-4.html?session=1b4e28ba#avis",
      },
    });

    const payload = (await sentBody()).payload as Record<string, unknown>;
    expect(payload.source_url).toBe("/pieces/a-1/b-2/c-3/d-4.html");
    expect(payload.product_id).toBe("7282494");
  });
});
