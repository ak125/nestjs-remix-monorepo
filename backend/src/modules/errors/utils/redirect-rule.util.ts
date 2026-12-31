/** Sujet des lignes qui portent une règle de redirection. */
export const REDIRECT_RULE_SUBJECT = 'REDIRECT_RULE';

/**
 * Une adresse d'arrivée reste sur le site : chemin qui commence par un seul
 * « / », ou adresse https de l'hôte du site.
 */
export function isSiteDestination(
  destination: unknown,
  siteOrigin: string,
): boolean {
  if (typeof destination !== 'string' || /\p{Cc}/u.test(destination)) {
    return false;
  }
  if (destination.startsWith('/')) return !/^\/[/\\]/.test(destination);
  if (!/^https:\/\//i.test(destination)) return false;
  try {
    const { host, username, password } = new URL(destination);
    return host === new URL(siteOrigin).host && !username && !password;
  } catch {
    return false;
  }
}
