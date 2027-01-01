/**
 * Mandat LT-23 — l'image de partage par défaut a une seule source,
 * SITE_OG_IMAGE_PATH (src/config/site.constants.ts). L'adresse servie est
 * écrite en dur ici : la changer doit faire échouer ce test.
 */
import type { CacheService } from '@cache/cache.service';
import { buildOgImageUrl } from '../../src/modules/catalog/utils/image-urls.utils';
import { MetaTagsService } from '../../src/modules/layout/services/meta-tags.service';

const ADRESSE = 'https://www.automecanik.com/logo-og-v2.webp';

describe('image de partage par défaut', () => {
  const cache = {
    get: jest.fn().mockResolvedValue(null),
    set: jest.fn().mockResolvedValue(undefined),
  } as unknown as CacheService;
  const service = new MetaTagsService(cache);

  it.each([undefined, null, '', 'no.webp'])(
    'buildOgImageUrl(%p) rend la même adresse',
    (source) => {
      expect(buildOgImageUrl(source)).toBe(ADRESSE);
    },
  );

  it("les balises de l'accueil rendent la même adresse", async () => {
    const tags = await service.generateMetaTags('home');
    expect(tags.openGraph?.image).toBe(ADRESSE);
    expect(tags.twitter?.image).toBe(ADRESSE);
  });

  it('une image fournie reste prioritaire', async () => {
    const url = 'https://www.automecanik.com/images/og/selection.webp';
    const tags = await service.generateMetaTags('home', {
      image: { url, alt: '' },
    });
    expect(tags.openGraph?.image).toBe(url);
    expect(tags.twitter?.image).toBe(url);
  });
});
