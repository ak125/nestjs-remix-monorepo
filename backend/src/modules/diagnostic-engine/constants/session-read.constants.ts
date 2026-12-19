/**
 * Reading window of a saved diagnostic result.
 *
 * A saved result is read back by its link through
 * `GET /api/diagnostic-engine/sessions/:id`. The link opens the result for this
 * many days after `created_at`. Later, the read answers exactly like an
 * unknown id.
 *
 * 90 days: owner decision of 2026-12-19. This is the only place the duration
 * is set. The privacy policy shown on the site states the same duration
 * (`frontend/app/utils/saved-diagnostic-link-policy.ts`); a frontend test
 * fails when the two differ.
 *
 * The window limits reading only: nothing is deleted from storage here.
 */
export const DIAGNOSTIC_SESSION_READ_MAX_AGE_DAYS = 90;

const MS_PER_DAY = 24 * 60 * 60 * 1000;

/**
 * True when `createdAt` is older than the reading window at `now`.
 *
 * A date that cannot be read is not reported as expired: the caller then
 * validates the stored record and rejects it as unreadable, so such a record
 * is never returned either.
 */
export function isDiagnosticSessionReadExpired(
  createdAt: unknown,
  now: number = Date.now(),
): boolean {
  if (typeof createdAt !== 'string') return false;
  const createdMs = Date.parse(createdAt);
  if (Number.isNaN(createdMs)) return false;
  return now - createdMs > DIAGNOSTIC_SESSION_READ_MAX_AGE_DAYS * MS_PER_DAY;
}
