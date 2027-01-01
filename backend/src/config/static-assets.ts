import type { NestExpressApplication } from '@nestjs/platform-express';
import type { Request, Response } from 'express';

/**
 * Fichiers /assets/ des versions précédentes, rangés à chaque mise en ligne par
 * scripts/ci/prod-previous-assets.sh et montés en lecture seule par
 * docker-compose.prod.yml. Dossier absent (DEV, PREPROD) : rien de plus n'est servi.
 */
const PREVIOUS_ASSETS_DIR = '/app/previous-assets';

const STATIC_OPTIONS = { immutable: true, maxAge: '1y', index: false } as const;

/**
 * Sert les fichiers de la version en ligne, puis ceux des versions précédentes : une
 * page gardée par Cloudflare demande encore les scripts de la version qui l'a rendue.
 * Un fichier /assets/ inconnu reçoit un 404 que personne ne garde, sans rendu de page.
 */
export function serveStaticAssets(
  app: NestExpressApplication,
  publicDir: string,
  previousAssetsDir: string = PREVIOUS_ASSETS_DIR,
): void {
  app.useStaticAssets(publicDir, STATIC_OPTIONS);
  app.useStaticAssets(previousAssetsDir, {
    ...STATIC_OPTIONS,
    prefix: '/assets/',
  });
  app.use('/assets', (_req: Request, res: Response) => {
    res
      .status(404)
      .set('Cache-Control', 'no-store')
      .type('text/plain')
      .send('Not found');
  });
}
