import { z } from "zod";
import { type BlogArticle } from "~/components/blog/blog-helpers";
import { canonicalBlogArticlePath } from "./blog-article-redirect.server";
import { cardCopy } from "./blog-editorial.server";
import { getInternalApiUrl } from "./internal-api.server";
import { logger } from "./logger";

// Même périmètre et mêmes adresses que les quatre rubriques du blog.
// Les corps des articles ne sont jamais renvoyés au navigateur.
const article = z.object({
  title: z.string(),
  slug: z.string().min(1),
  featuredImage: z.string().nullish(),
  pg_alias: z.string().nullish(),
  tags: z.array(z.string()).nullish(),
});
const advice = z.object({
  success: z.literal(true),
  data: z.object({
    families: z.array(z.object({ articles: z.array(article) })),
  }),
});
const guides = z.object({
  success: z.literal(true),
  data: z.object({
    guides: z.array(article),
    total: z.number().int().nonnegative().optional(),
    page: z.number().int().positive().optional(),
  }),
});
const brands = z.object({
  success: z.literal(true),
  data: z.array(
    z.object({
      marque_name: z.string(),
      marque_alias: z.string().min(1),
    }),
  ),
});
const glossary = z.object({
  references: z.array(
    z.object({
      title: z.string(),
      slug: z.string().min(1),
      href: z.string().nullish(),
    }),
  ),
});

function normalize(text: string) {
  return text
    .normalize("NFD")
    .replace(/\p{M}/gu, "")
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, " ")
    .trim();
}

// Une promesse par rubrique publique, sans cookies, origine utilisateur ni requête
// mémorisée. Les requêtes simultanées partagent la lecture, jamais une erreur.
type Entry = {
  title: string;
  href: string;
  keywords: string;
  slug?: string;
  image?: string | null;
  alias?: string | null;
};
// On normalise chaque texte une fois par chargement, jamais à chaque frappe.
function prepare(entries: Entry[]) {
  return entries.map(({ keywords, ...item }) => ({
    ...item,
    searchable: normalize(item.title + " " + keywords),
  }));
}
type Index = ReturnType<typeof prepare>;
const cache = new Map<string, { expires: number; pending: Promise<Index> }>();
function indexed(key: string, build: () => Promise<Entry[]>) {
  const cached = cache.get(key);
  if (cached && cached.expires > Date.now()) return cached.pending;
  const pending = build()
    .then(prepare)
    .catch((error: unknown) => {
      if (cache.get(key)?.pending === pending) cache.delete(key);
      throw error;
    });
  cache.set(key, { expires: Date.now() + 120_000, pending });
  return pending;
}
async function read(path: string): Promise<unknown> {
  const response = await fetch(getInternalApiUrl(path), {
    signal: AbortSignal.timeout(8000),
  });
  if (!response.ok) throw new Error("HTTP " + response.status);
  return response.json();
}

function adviceIndex() {
  return indexed("advice", async () =>
    advice
      .parse(await read("/api/blog/advice-hierarchy"))
      .data.families.flatMap((family) =>
        family.articles.map((item) => ({
          ...cardCopy("advice", item.pg_alias, item.title),
          href: canonicalBlogArticlePath({ ...item, type: "advice" }),
          keywords: [
            item.pg_alias,
            item.title.split(" : guide complet [")[0],
            ...(item.tags ?? []),
          ].join(" "),
          slug: item.slug,
          image: item.featuredImage,
          alias: item.pg_alias,
        })),
      ),
  );
}

// R3 et R6 partagent l’alias de gamme. Les fichiers du catalogue ne se
// déduisent pas du slug (accents, pluriels, mots de liaison).
export async function cataloguePhotos() {
  const photos = new Map<string, string>();
  for (const entry of await adviceIndex()) {
    if (
      entry.alias &&
      entry.image?.startsWith(
        "/img/uploads/articles/gammes-produits/catalogue/",
      )
    ) {
      photos.set(entry.alias, entry.image);
    }
  }
  return photos;
}

// Le hub ne fournit ni l'alias de gamme ni la photo. Résoudre par slug
// d'article exact, jamais par ressemblance entre deux désignations.
export async function blogCards() {
  const lookup = new Map<string, Index[number]>();
  try {
    for (const entry of await adviceIndex()) {
      if (entry.slug) lookup.set(entry.slug, entry);
    }
  } catch {
    logger.warn(
      "Index des conseils indisponible, conservation des liens d’origine",
    );
  }
  return (items: BlogArticle[]) =>
    items.map((item) => {
      if (item.type === "guide")
        return { ...item, ...cardCopy("guide", item.slug, item.title) };
      if (item.type !== "advice") return item;
      const found = lookup.get(item.slug);
      return {
        ...item,
        ...cardCopy("advice", found?.alias ?? item.pg_alias, item.title),
        canonicalUrl: found?.href.startsWith("/blog-pieces-auto/conseils/")
          ? "https://www.automecanik.com" + found.href
          : item.canonicalUrl,
        featuredImage: item.featuredImage || found?.image || undefined,
      };
    });
}

function guideEntries(items: z.infer<typeof article>[]): Entry[] {
  return items.map((item) => ({
    title: cardCopy("guide", item.slug, item.title).title,
    href: canonicalBlogArticlePath({
      ...item,
      type: "guide",
      legacy_table: "__blog_guide",
    }),
    keywords: [
      item.slug,
      item.title.split(" : ")[0],
      ...(item.tags ?? []),
    ].join(" "),
  }));
}

// Réutiliser la liste publique déjà reçue sur la rubrique. Ne jamais
// conserver les corps d’articles, une réponse partielle ou une erreur.
export function indexLoadedGuides(payload: unknown) {
  const parsed = guides.safeParse(payload);
  if (!parsed.success || !parsed.data.data.guides.length) return;
  const { page, total, guides: rows } = parsed.data.data;
  if ((page ?? 1) !== 1 || (total ?? rows.length) !== rows.length) return;
  const entries = prepare(guideEntries(rows));
  cache.set("guide", {
    expires: Date.now() + 120_000,
    pending: Promise.resolve(entries),
  });
}

export async function searchBlog(
  request: Request,
  query: string,
  type?: string,
) {
  const normalized = normalize(query);
  if (query.trim() && !normalized) return { results: [], unavailable: [] };
  const terms = normalized.split(" ");
  request.signal.throwIfAborted();
  const sources: Record<string, () => Promise<Entry[]>> = {
    guide: async () =>
      guideEntries(
        guides.parse(
          await read("/api/blog/guides?limit=300&type=achat&view=search"),
        ).data.guides,
      ),
    constructeur: async () =>
      brands
        .parse(await read("/api/brands/brands-logos?limit=50"))
        .data.map((item) => ({
          title: item.marque_name,
          href: "/blog-pieces-auto/auto/" + item.marque_alias.toLowerCase(),
          keywords: item.marque_alias,
        })),
    glossaire: async () =>
      glossary
        .parse(await read("/api/seo/reference"))
        .references.map((item) => ({
          title: item.title,
          href: item.href?.startsWith("/reference-auto/")
            ? item.href
            : "/reference-auto/" + item.slug,
          keywords: item.slug,
        })),
  };
  const loaders: Record<string, () => Promise<Index>> = { advice: adviceIndex };
  for (const [key, load] of Object.entries(sources)) {
    loaders[key] = () => indexed(key, load);
  }
  const selected = Object.entries(loaders).filter(
    ([key]) => !type || key === type,
  );
  const groups = await Promise.all(
    selected.map(async ([key, load]) => {
      try {
        const items = await load();
        const matches = items
          .filter(({ searchable }) =>
            terms.every((term) => searchable.includes(term)),
          )
          .map(({ title, href }) => ({ title, href, type: key }));
        return { key, matches };
      } catch (error) {
        logger.warn(
          {
            source: key,
            reason: error instanceof Error ? error.name : "unknown",
          },
          "Recherche blog indisponible",
        );
        return { key, matches: null };
      }
    }),
  );
  const results = groups.flatMap((group) => group.matches ?? []);
  // Le titre ou la pièce demandée passe avant les simples mentions dans les tags.
  const unique = [
    ...new Map(results.map((item) => [item.href, item])).values(),
  ];
  function rank(item: (typeof unique)[number]) {
    const slug = normalize(item.href.slice(item.href.lastIndexOf("/") + 1));
    if (slug === normalized) return 0;
    if (slug.startsWith(normalized)) return 1;
    const title = normalize(item.title);
    return terms.every((term) => title.includes(term)) ? 2 : 3;
  }
  // Les quatre niveaux gardent l'ordre d’origine en cas d’égalité.
  let ordered = unique;
  if (normalized) {
    const groupsByRank = Array.from({ length: 4 }, (): typeof unique => []);
    for (const item of unique) groupsByRank[rank(item)].push(item);
    ordered = groupsByRank.flat();
  }
  return {
    results: ordered,
    unavailable: groups
      .filter((group) => group.matches === null)
      .map((group) => group.key),
  };
}
