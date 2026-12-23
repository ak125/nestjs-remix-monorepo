import {
  type BrandItem,
  type BlogArticle,
  type CatalogFamily,
  BLOG,
  CATS,
  HOME_GAMMES_PREVIEW,
  IMG_PROXY_FAMILIES,
  IMG_PROXY_LOGOS,
  MARQUES,
} from "~/components/home/constants";
import { getFamilyTheme } from "~/utils/family-theme";
import { logger } from "~/utils/logger";
import {
  HomepageRpcSchema,
  type HomepageRpcData,
  type HomepageBrand,
  type HomepageEquipementier,
  type HomepageBlogArticle,
} from "./homepage-rpc.schema";

// ─── Loader data shape ──────────────────────────────────
export interface SlimFamily {
  mf_id: number;
  mf_name: string;
  mf_pic?: string | null;
  mf_description?: string | null;
  gammes: Array<{
    pg_id: number;
    pg_alias: string;
    pg_name: string;
    pg_img?: string | null;
  }>;
  /** Gammes left out of `gammes`, without image: the card counts, opens and
   *  searches `gammes` + `more_gammes`, the one list of the family */
  more_gammes?: Array<{ pg_id: number; pg_alias: string; pg_name: string }>;
}

export interface HomepageLoaderData {
  families: SlimFamily[];
  brands: BrandItem[];
  equipementiers: Array<{ name: string; logo?: string }>;
  blogArticles: HomepageBlogArticle[];
}

// ─── RPC → Loader data (with Zod validation, logging-only) ──
export function mapHomepageRpcToLoaderData(
  rpcRaw: unknown,
): HomepageLoaderData {
  if (!rpcRaw) {
    return { families: [], brands: [], equipementiers: [], blogArticles: [] };
  }

  const zodResult = HomepageRpcSchema.safeParse(rpcRaw);
  if (!zodResult.success) {
    logger.warn("[homepage-rpc] Zod drift:", {
      issues: zodResult.error.issues.slice(0, 5).map((i) => ({
        path: i.path.join("."),
        message: i.message,
      })),
    });
  }

  const data = rpcRaw as HomepageRpcData;

  // Slim families: limit gammes to HOME_GAMMES_PREVIEW, strip pg_name_meta
  const families: SlimFamily[] = (data.catalog?.families ?? []).map((f) => {
    const allGammes = f.gammes ?? [];
    return {
      mf_id: Number(f.mf_id),
      mf_name: f.mf_name,
      mf_pic: f.mf_pic,
      mf_description: f.mf_description,
      gammes: allGammes.slice(0, HOME_GAMMES_PREVIEW).map((g) => ({
        pg_id: g.pg_id,
        pg_alias: g.pg_alias,
        pg_name: g.pg_name,
        pg_img: g.pg_img,
      })),
    };
  });

  const brands: BrandItem[] = (data.brands ?? []).map((b: HomepageBrand) => ({
    id: b.marque_id,
    name: b.marque_name,
    slug: b.marque_alias,
    logo: b.marque_logo ? `${IMG_PROXY_LOGOS}/${b.marque_logo}` : undefined,
  }));

  const equipementiers = (data.equipementiers ?? []).map(
    (e: HomepageEquipementier) => ({
      name: e.pm_name,
      logo: e.pm_logo
        ? `/img/uploads/equipementiers-automobiles/${e.pm_logo}`
        : undefined,
    }),
  );

  const blogArticles: HomepageBlogArticle[] = data.blog_articles ?? [];

  return { families, brands, equipementiers, blogArticles };
}

// ─── Split endpoint mappers (Phase 1 perf) ──────────────

/** Map /homepage-families response to SlimFamily[] */
export function mapFamiliesFromSplit(raw: unknown): SlimFamily[] {
  if (!raw || typeof raw !== "object") return [];
  const data = raw as { catalog?: { families?: unknown[] } };
  const families = data.catalog?.families;
  if (!Array.isArray(families)) return [];

  return families.map((f: any) => {
    const allGammes = f.gammes ?? [];
    return {
      mf_id: Number(f.mf_id),
      mf_name: f.mf_name,
      mf_pic: f.mf_pic,
      mf_description: f.mf_description,
      gammes: allGammes.slice(0, HOME_GAMMES_PREVIEW).map((g: any) => ({
        pg_id: g.pg_id,
        pg_alias: g.pg_alias,
        pg_name: g.pg_name,
        pg_img: g.pg_img,
      })),
      more_gammes: allGammes.slice(HOME_GAMMES_PREVIEW).map((g: any) => ({
        pg_id: g.pg_id,
        pg_alias: g.pg_alias,
        pg_name: g.pg_name,
      })),
    };
  });
}

/** Gamme alias → image, over every gamme of the raw families response. The slim
 *  loader families keep an image for the previewed gammes only, so an article
 *  about a later gamme of its family could not find its picture there. */
function gammeImagesByAlias(familiesRaw: unknown): Map<string, string> {
  const images = new Map<string, string>();
  const families = (familiesRaw as { catalog?: { families?: unknown } } | null)
    ?.catalog?.families;
  if (!Array.isArray(families)) return images;
  for (const f of families) {
    for (const g of f?.gammes ?? []) {
      if (g?.pg_alias && g?.pg_img) images.set(g.pg_alias, g.pg_img);
    }
  }
  return images;
}

/** Map /homepage-below-fold response to below-fold data. `familiesRaw` is the
 *  raw families response: it gives each blog article the image of its gamme. */
export function mapBelowFoldData(
  raw: unknown,
  familiesRaw?: unknown,
): {
  brands: BrandItem[];
  equipementiers: Array<{ name: string; logo?: string }>;
  blogArticles: HomepageBlogArticle[];
} {
  if (!raw || typeof raw !== "object") {
    return { brands: [], equipementiers: [], blogArticles: [] };
  }
  const data = raw as Record<string, any>;

  const brands: BrandItem[] = (data.brands ?? []).map((b: HomepageBrand) => ({
    id: b.marque_id,
    name: b.marque_name,
    slug: b.marque_alias,
    logo: b.marque_logo ? `${IMG_PROXY_LOGOS}/${b.marque_logo}` : undefined,
  }));

  const equipementiers = (data.equipementiers ?? []).map(
    (e: HomepageEquipementier) => ({
      name: e.pm_name,
      logo: e.pm_logo
        ? `/img/uploads/equipementiers-automobiles/${e.pm_logo}`
        : undefined,
    }),
  );

  const gammeImages = gammeImagesByAlias(familiesRaw);
  const blogArticles = (data.blog_articles ?? []).map(
    (a: HomepageBlogArticle) => {
      const pg_img = a.pg_alias ? gammeImages.get(a.pg_alias) : undefined;
      return pg_img ? { ...a, pg_img } : a;
    },
  );

  return { brands, equipementiers, blogArticles };
}

// ─── Families → CatalogFamily[] (with fallback) ─────────
const toGammeLink = (g: {
  pg_id: number;
  pg_alias: string;
  pg_name: string;
}) => ({
  name: g.pg_name,
  link: `/pieces/${g.pg_alias}-${g.pg_id}.html`,
});

export function mapFamiliesToCatalog(families: SlimFamily[]): CatalogFamily[] {
  if (families.length > 0) {
    return families.map((f) => ({
      mf_id: f.mf_id,
      img: f.mf_pic ? `${IMG_PROXY_FAMILIES}/${f.mf_pic}` : undefined,
      i: "\u{1F4E6}",
      n: f.mf_name,
      desc: f.mf_description || "",
      color: getFamilyTheme(f.mf_name).gradient,
      gammes: (f.gammes ?? []).map(toGammeLink),
      searchGammes: [...(f.gammes ?? []), ...(f.more_gammes ?? [])].map(
        toGammeLink,
      ),
    }));
  }

  return CATS.map((c) => ({
    ...c,
    desc: c.desc || "",
    color: getFamilyTheme(c.n).gradient,
    img: c.pic ? `${IMG_PROXY_FAMILIES}/${c.pic}` : undefined,
    gammes: c.sub.map((s) => ({ name: s, link: "#" })),
  }));
}

// ─── Brands fallback ────────────────────────────────────
export function mapBrandsWithFallback(brands: BrandItem[]): BrandItem[] {
  if (brands.length > 0) return brands;
  return MARQUES.map((m) => ({
    id: 0,
    name: m.n,
    slug: m.n.toLowerCase().replace(/\s/g, "-"),
    logo: undefined,
  }));
}

// ─── Blog articles → BlogArticle[] (with fallback) ──────
export function mapBlogArticles(
  articles: HomepageBlogArticle[],
): BlogArticle[] {
  if (articles.length === 0) {
    return BLOG.map((b) => ({ ...b, link: "/blog-pieces-auto" }));
  }

  return articles.map((a) => ({
    ico: "\u{1F4F0}",
    t: a.ba_title,
    d: a.ba_descrip || a.ba_preview || "",
    tag: a.pg_name || a.ba_category || "Guide",
    link: `/blog-pieces-auto/conseils/${a.pg_alias || a.ba_alias}`,
    img: a.pg_img
      ? `/img/uploads/articles/gammes-produits/catalogue/${a.pg_img}`
      : undefined,
  }));
}
