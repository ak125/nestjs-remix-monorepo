import { z } from "zod";

// A link names the path to open in its navigation state: no URL carries it.
const entryState = z.object({
  diagnosticMode: z.enum(["diagnostic", "maintenance"]),
});

/** Path asked by the link that led here; undefined for any other state. */
export function readDiagnosticEntryMode(state: unknown) {
  const parsed = entryState.safeParse(state);
  return parsed.success ? parsed.data.diagnosticMode : undefined;
}
