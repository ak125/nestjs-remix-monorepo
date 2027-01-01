import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { getMonitoringService } from "~/services/monitoring";

const PAGE = "/admin/optimization-summary?session=1b4e28ba&q=bruit#resultat";

describe("monitoring service", () => {
  const fetchMock = vi.fn();

  beforeEach(() => {
    window.history.replaceState({}, "", PAGE);
    fetchMock.mockReset();
    fetchMock.mockResolvedValue(new Response("{}", { status: 500 }));
    vi.stubGlobal("fetch", fetchMock);
    vi.stubGlobal(
      "PerformanceObserver",
      class {
        observe() {}
        disconnect() {}
      },
    );
  });

  afterEach(() => {
    vi.unstubAllGlobals();
    window.history.replaceState({}, "", "/");
  });

  it("reports page, script and request addresses without query string or fragment", async () => {
    const service = getMonitoringService();

    window.dispatchEvent(
      new ErrorEvent("error", {
        message: "boom",
        filename: "http://localhost:3000/assets/app.js?v=abc#x",
      }),
    );
    await window.fetch("/api/rm/page-v2?gamme_id=1&vehicle_id=2");
    fetchMock.mockClear();
    await service.forceFlush();

    const call = fetchMock.mock.calls.find(
      ([endpoint]) => endpoint === "/api/analytics/report",
    );
    const body = JSON.parse((call?.[1] as RequestInit).body as string);
    const sent = body.events.map(
      (event: { type: string; data: Record<string, unknown> }) => event.data,
    );

    const scriptError = sent.find(
      (data: Record<string, unknown>) => data.type === "javascript_error",
    );
    expect(scriptError.url).toBe(
      window.location.origin + "/admin/optimization-summary",
    );
    expect(scriptError.filename).toBe("http://localhost:3000/assets/app.js");

    const apiCall = sent.find(
      (data: Record<string, unknown>) => data.method === "GET",
    );
    expect(apiCall.url).toBe("/api/rm/page-v2");
    expect(JSON.stringify(body)).not.toContain("1b4e28ba");
    expect(JSON.stringify(body)).not.toContain("gamme_id");
  });
});
