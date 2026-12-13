/**
 * Aucun envoi de statistiques ne porte la query string ni le fragment de la
 * page, d'un lien ou du referrer : origine et chemin seulement.
 */
import {
  act,
  cleanup,
  fireEvent,
  render,
  renderHook,
  screen,
} from "@testing-library/react";
import { type ReactNode } from "react";
import { MemoryRouter } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { VehicleAnalytics } from "~/components/vehicle/VehicleAnalytics";
import { useAdvancedAnalyticsComplete } from "~/hooks/useAdvancedAnalyticsComplete";
import { useContentLinkTracking } from "~/hooks/useContentLinkTracking";
import { useSeoLinkTracking } from "~/hooks/useSeoLinkTracking";
import {
  trackArticleView,
  trackCTAClick,
  trackScrollDepth,
  trackSelectorComplete,
  trackSelectorCTA,
  trackSelectorResume,
} from "~/utils/analytics";
import {
  reduceReferrer,
  stripQueryAndFragment,
} from "~/utils/analytics-sanitize";
import {
  reportHydrationError,
  reportNavigationAbort,
} from "~/utils/runtime-errors.client";

const PAGE = "/blog/courroie?session=1b4e28ba&q=bruit#resultat";
const REFERRER = "https://www.google.com/search?q=freins#top";
const pageUrl = () => window.location.origin + "/blog/courroie";

function setReferrer(value: string) {
  Object.defineProperty(document, "referrer", { value, configurable: true });
}

function jsonBody(call: unknown[] | undefined): Record<string, any> {
  const init = call?.[1] as { body: string };
  return JSON.parse(init.body);
}

let sendBeacon: ReturnType<typeof vi.fn>;
let fetchMock: ReturnType<typeof vi.fn>;

async function beaconBody(endpoint: string): Promise<Record<string, any>> {
  const call = sendBeacon.mock.calls.find(([url]) => url === endpoint);
  expect(call).toBeDefined();
  return JSON.parse(await (call?.[1] as Blob).text());
}

beforeEach(() => {
  window.sessionStorage.clear();
  window.history.replaceState({}, "", PAGE);
  setReferrer(REFERRER);
  sendBeacon = vi.fn().mockReturnValue(true);
  Object.defineProperty(navigator, "sendBeacon", {
    value: sendBeacon,
    configurable: true,
    writable: true,
  });
  fetchMock = vi.fn().mockResolvedValue({ ok: true });
  vi.stubGlobal("fetch", fetchMock);
  vi.stubGlobal(
    "PerformanceObserver",
    class {
      observe() {}
      disconnect() {}
    },
  );
  window.gtag = vi.fn();
});

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
  Reflect.deleteProperty(navigator, "sendBeacon");
  Reflect.deleteProperty(window, "gtag");
  window.history.replaceState({}, "", "/");
  setReferrer("");
});

describe("stripQueryAndFragment", () => {
  it("keeps the form of the input and drops query string and fragment", () => {
    expect(stripQueryAndFragment("/pieces/x.html?session=abc#avis")).toBe(
      "/pieces/x.html",
    );
    expect(stripQueryAndFragment("https://a.test/p?x=1")).toBe(
      "https://a.test/p",
    );
    expect(stripQueryAndFragment("/p#frag")).toBe("/p");
    expect(stripQueryAndFragment("/p")).toBe("/p");
    expect(stripQueryAndFragment("")).toBe("");
  });
});

describe("reduceReferrer", () => {
  it("keeps scheme, host and path only", () => {
    expect(reduceReferrer(REFERRER)).toBe("https://www.google.com/search");
    expect(reduceReferrer("https://user:secret@a.test/p?x=1")).toBe(
      "https://a.test/p",
    );
  });

  it("keeps the host of an app referrer, which source classifiers read", () => {
    expect(
      reduceReferrer("android-app://com.google.android.googlequicksearchbox/"),
    ).toBe("android-app://com.google.android.googlequicksearchbox/");
  });

  it("returns undefined for an empty or unparsable referrer", () => {
    expect(reduceReferrer("")).toBeUndefined();
    expect(reduceReferrer(undefined)).toBeUndefined();
    expect(reduceReferrer("pas une url")).toBeUndefined();
  });
});

describe("GA4 events of analytics.ts", () => {
  it.each([
    ["article_view", () => trackArticleView("42", "Courroie")],
    ["cta_click", () => trackCTAClick("/pieces/x.html", "Voir", "42")],
    ["scroll_depth", () => trackScrollDepth("42", 50)],
    ["selector_complete", () => trackSelectorComplete("courroie", "clio")],
    ["selector_cta_click", () => trackSelectorCTA("courroie", "clio")],
    ["selector_resume", () => trackSelectorResume("courroie", "clio")],
  ])("%s sends page_location as origin and path", (eventName, emit) => {
    emit();
    expect(window.gtag).toHaveBeenCalledWith(
      "event",
      eventName,
      expect.objectContaining({ page_location: pageUrl() }),
    );
  });

  it("cta_click sends link_url without query string or fragment", () => {
    trackCTAClick("/pieces/x.html?ref=abc#top", "Voir", "42");
    expect(window.gtag).toHaveBeenCalledWith(
      "event",
      "cta_click",
      expect.objectContaining({ link_url: "/pieces/x.html" }),
    );
  });
});

describe("runtime error beacon", () => {
  it("sends url as origin and path", async () => {
    reportHydrationError();
    const body = await beaconBody("/api/seo/runtime-event");
    expect(body.url).toBe(pageUrl());
  });

  it("sends the aborted navigation target without query string or fragment", async () => {
    reportNavigationAbort("/panier?token=abc#etape");
    const body = await beaconBody("/api/seo/runtime-event");
    expect(body.meta.target_url).toBe("/panier");
  });
});

describe("useAdvancedAnalyticsComplete", () => {
  it("reports url as origin and path", async () => {
    const { result } = renderHook(() => useAdvancedAnalyticsComplete());
    await act(async () => {
      result.current.trackEvent("vue");
    });
    const call = fetchMock.mock.calls.find(
      ([url]) => url === "/api/analytics/report",
    );
    expect(jsonBody(call).events[0].url).toBe(pageUrl());
  });
});

describe("useSeoLinkTracking", () => {
  const wrapper = ({ children }: { children: ReactNode }) => (
    <MemoryRouter initialEntries={[PAGE]}>{children}</MemoryRouter>
  );

  it("sends source, destination and referer without query string (params API)", async () => {
    const { result } = renderHook(() => useSeoLinkTracking(), { wrapper });
    await act(async () => {
      result.current.trackClick({
        linkType: "LinkGammeCar",
        sourceUrl: "/blog/courroie?session=1b4e28ba",
        destinationUrl: "/pieces/x.html?ref=abc#avis",
      });
    });
    const body = await beaconBody("/api/seo/track-click");
    expect(body.sourceUrl).toBe("/blog/courroie");
    expect(body.destinationUrl).toBe("/pieces/x.html");
    expect(body.referer).toBe("https://www.google.com/search");
  });

  it("sends the destination without query string (legacy API)", async () => {
    const { result } = renderHook(() => useSeoLinkTracking(), { wrapper });
    await act(async () => {
      result.current.trackClick("LinkGammeCar", "/pieces/x.html?ref=abc#avis");
    });
    const body = await beaconBody("/api/seo/track-click");
    expect(body.sourceUrl).toBe("/blog/courroie");
    expect(body.destinationUrl).toBe("/pieces/x.html");
  });
});

describe("useContentLinkTracking", () => {
  function Probe() {
    const { containerRef } = useContentLinkTracking({
      trackImpressions: false,
    });
    return (
      <div ref={containerRef}>
        <a
          className="seo-internal-link"
          href="/pieces/x.html?ref=abc#avis"
          onClick={(event) => event.preventDefault()}
        >
          lien
        </a>
      </div>
    );
  }

  it("sends the clicked destination without query string or fragment", async () => {
    render(
      <MemoryRouter initialEntries={[PAGE]}>
        <Probe />
      </MemoryRouter>,
    );
    await act(async () => {
      fireEvent.click(screen.getByText("lien"));
    });
    const call = fetchMock.mock.calls.find(
      ([url]) => url === "/api/seo/track-click",
    );
    const body = jsonBody(call);
    expect(body.sourceUrl).toBe("/blog/courroie");
    expect(body.destinationUrl).toBe("/pieces/x.html");
  });
});

describe("VehicleAnalytics", () => {
  it("sends the referrer without query string", async () => {
    await act(async () => {
      render(
        <VehicleAnalytics
          vehicle={{ brand: "renault", model: "clio", type: "1.5 dci" }}
        />,
      );
    });
    const call = fetchMock.mock.calls.find(
      ([url]) => url === "/api/analytics/vehicle-events",
    );
    const body = jsonBody(call);
    expect(body.metadata.referrer).toBe("https://www.google.com/search");
    expect(body.metadata.page).toBe("/blog/courroie");
  });
});
