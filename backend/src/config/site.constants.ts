/**
 * Domaine canonique du site — TOUJOURS avec www.
 * Utiliser cette constante partout au lieu de hardcoder le domaine.
 *
 * Fichier isole (zero dependance) pour eviter les problemes
 * d'import circulaire dans les tests Jest.
 */
export const SITE_ORIGIN = 'https://www.automecanik.com';

/**
 * Hostname canonique nu (sans schema) — derive de SITE_ORIGIN.
 * Pour les APIs qui filtrent par host brut (ex. dimension GA4 `hostName`).
 * Permet d'exclure le trafic non-PROD (localhost = CI headless / DEV).
 */
export const SITE_HOSTNAME = new URL(SITE_ORIGIN).hostname;

/** Logo courant ; même fichier que SITE_CONFIG.logo (frontend/app/config/site.ts). */
export const SITE_LOGO_PATH = '/logo-navbar-v2@2x.webp';

/** Image de partage par défaut ; même fichier que OG_FALLBACK (frontend/app/utils/og-constants.ts). */
export const SITE_OG_IMAGE_PATH = '/logo-og-v2.webp';
