/**
 * Lecture d'une source du SEO Hub. Chaque panne est nommée et reste celle de sa
 * source : une lecture qui échoue ne rend jamais une valeur vide.
 */
import { type z } from "zod";
import { getInternalApiUrl } from "~/utils/internal-api.server";
import { logger } from "~/utils/logger";

export type CockpitRead<T> =
  | { data: T; cause: null }
  | { data: null; cause: string };

const TIMEOUT_MS = 10_000;

export async function readCockpit<S extends z.ZodType>(
  request: Request,
  path: string,
  schema: S,
): Promise<CockpitRead<z.infer<S>>> {
  const fail = (cause: string): CockpitRead<z.infer<S>> => {
    logger.error(`[SEO Hub] ${path} : ${cause}`);
    return { data: null, cause };
  };
  let res: Response;
  try {
    res = await fetch(getInternalApiUrl(path), {
      headers: { Cookie: request.headers.get("Cookie") ?? "" },
      signal: AbortSignal.timeout(TIMEOUT_MS),
    });
  } catch (error) {
    return fail(
      (error as { name?: string } | null)?.name === "TimeoutError"
        ? "délai de réponse dépassé"
        : "service injoignable",
    );
  }
  if (res.status === 401 || res.status === 403) {
    return fail(`accès refusé (${res.status})`);
  }
  if (!res.ok) return fail(`erreur du service (${res.status})`);

  let body: unknown;
  try {
    body = await res.json();
  } catch {
    return fail("réponse illisible");
  }
  const { success, data } = (body ?? {}) as {
    success?: unknown;
    data?: unknown;
  };
  if (success !== true) return fail("le service signale un échec");
  const parsed = schema.safeParse(data);
  if (!parsed.success) {
    const where = parsed.error.issues[0]?.path.join(".") || "réponse";
    return fail(`réponse incomplète (${where})`);
  }
  return { data: parsed.data, cause: null };
}
