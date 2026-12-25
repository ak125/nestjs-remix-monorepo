import { TABLES } from '@repo/database-types';
import { BlogArticleDataService } from './blog-article-data.service';
import { BlogArticleTransformService } from './blog-article-transform.service';
import { BlogArticle } from '../interfaces/blog.interfaces';

/**
 * L'image d'une page conseils était cherchée sous `{pg_alias}.webp`. Onze gammes
 * ont un autre nom de fichier (pg_img) : leur image répondait 404.
 */
function makeService(pg_img: string | null) {
  const from = (table: string) => {
    const query = {
      select: () => query,
      eq: () => query,
      order: () => query,
      limit: () => query,
      single: async () => ({
        data:
          table === TABLES.pieces_gamme
            ? { pg_id: 2234, pg_name: 'Turbo', pg_img }
            : { ba_id: 1, ba_h1: 'Turbo', ba_alias: 'turbo' },
      }),
    };
    return query;
  };
  const service = new BlogArticleDataService(
    { client: { from } } as never,
    new BlogArticleTransformService(),
    {} as never,
  );
  jest
    .spyOn(service as never, 'loadArticleWithSections' as never)
    .mockResolvedValue({} as BlogArticle as never);
  return service;
}

describe('BlogArticleDataService — image des pages conseils', () => {
  it('prend le fichier pg_img de la gamme', async () => {
    const { article } = await makeService(
      'turbocompresseur.webp',
    ).getArticleByGamme('turbo');
    expect(article?.featuredImage).toContain('/turbocompresseur.webp');
  });

  it("garde le nom tiré de l'alias quand pg_img est vide", async () => {
    const { article } = await makeService(null).getArticleByGamme('turbo');
    expect(article?.featuredImage).toContain('/turbo.webp');
  });
});
