import { type DiagEntrySource } from "@repo/seo-types";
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

/** The home page when the link that led here says so; any other arrival is "other". */
export function readDiagnosticEntrySource(state: unknown): DiagEntrySource {
  return entrySource.safeParse(state).success ? "r0" : "other";
}
