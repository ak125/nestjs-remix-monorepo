import { type DiagEntrySource } from "@repo/seo-types";
import { z } from "zod";

// A link names the path to open, and the page that holds it, in its
// navigation state: no URL carries either.
const entryState = z.object({
  diagnosticMode: z.enum(["diagnostic", "maintenance"]),
});
const entrySource = z.object({ diagnosticSource: z.literal("r0") });

/** Path asked by the link that led here; undefined for any other state. */
export function readDiagnosticEntryMode(state: unknown) {
  const parsed = entryState.safeParse(state);
  return parsed.success ? parsed.data.diagnosticMode : undefined;
}

/** The home page when the link that led here says so; any other arrival is "other". */
export function readDiagnosticEntrySource(state: unknown): DiagEntrySource {
  return entrySource.safeParse(state).success ? "r0" : "other";
}
