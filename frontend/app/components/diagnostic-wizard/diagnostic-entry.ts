import { type DiagEntrySource, type DiagMode } from "@repo/seo-types";
import { z } from "zod";

// A link names the path to open, and the page that holds it, in its
// navigation state. That state is lost in a new tab, in a copied link and
// without JavaScript, so the maintenance path also has an address.
const entryState = z.object({
  diagnosticMode: z.enum(["diagnostic", "maintenance"]),
});
const entrySource = z.object({ diagnosticSource: z.literal("r0") });

/** Path asked by the link that led here, else by the address (`?mode=entretien`). */
export function readDiagnosticEntryMode(
  state: unknown,
  address?: URLSearchParams,
) {
  const parsed = entryState.safeParse(state);
  if (parsed.success) return parsed.data.diagnosticMode;
  return address?.get("mode") === "entretien" ? "maintenance" : undefined;
}

/** Words of a `?symptome=` link, as they are searched at the symptom step. */
export function readSymptomLink(address: URLSearchParams) {
  return (address.get("symptome") ?? "")
    .replace(/[-_\s]+/g, " ")
    .trim()
    .slice(0, 120);
}

/**
 * Path the page is served on. The address is all the server knows, and the
 * first render in the browser must match it: the navigation state, the draft
 * and what was already applied are read after it. A symptom link wins, and a
 * reopened result is not a path.
 */
export function readDiagnosticInitialMode(address: URLSearchParams): DiagMode {
  return address.get("mode") === "entretien" &&
    !address.has("session") &&
    !readSymptomLink(address)
    ? "maintenance"
    : "diagnostic";
}

/**
 * Where the browser came from, when `pathname` is the page it loaded: a
 * navigation inside the site leaves that value as it was. The page gives
 * its history entry a key before the router reads it, so the key of the
 * location does not tell a loaded page from the others.
 */
export function readDocumentLanding(
  navigationType: string,
  pathname: string,
): { referrer: string; origin: string } | undefined {
  // A link followed inside the site is not a loaded page.
  if (navigationType !== "POP" || typeof document === "undefined") return;
  try {
    const [loaded] = performance.getEntriesByType("navigation");
    if (!loaded || new URL(loaded.name).pathname !== pathname) return;
    return { referrer: document.referrer, origin: window.location.origin };
  } catch {
    return;
  }
}

/**
 * The home page when the link that led here says so. The state is lost in a
 * new tab: `landing` is then the page the browser came from, given only for
 * the page it loaded. Any other arrival is "other".
 */
export function readDiagnosticEntrySource(
  state: unknown,
  landing?: { referrer: string; origin: string },
): DiagEntrySource {
  if (entrySource.safeParse(state).success) return "r0";
  if (!landing?.referrer) return "other";
  try {
    const from = new URL(landing.referrer);
    return from.origin === landing.origin && from.pathname === "/"
      ? "r0"
      : "other";
  } catch {
    return "other";
  }
}
