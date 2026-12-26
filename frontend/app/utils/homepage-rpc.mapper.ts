import {
  type BrandItem,
  type BlogArticle,
  type CatalogFamily,
  BLOG,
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

/** Marque telle que l'API l'envoie (`marque_*`) → marque affichée. */
export function toBrandItem(b: HomepageBrand): BrandItem {
  return {
    id: b.marque_id,
    name: b.marque_name,
    slug: b.marque_alias,
    logo: b.marque_logo ? `${IMG_PROXY_LOGOS}/${b.marque_logo}` : undefined,
  };
}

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
  gammes_count: number;
  /** Gammes left out of `gammes`, without image: the catalogue search needs them all */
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
      gammes_count: allGammes.length,
    };
  });

  const brands: BrandItem[] = (data.brands ?? []).map(toBrandItem);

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
      gammes_count: f.gammes_count ?? allGammes.length,
      more_gammes: allGammes.slice(HOME_GAMMES_PREVIEW).map((g: any) => ({
        pg_id: g.pg_id,
        pg_alias: g.pg_alias,
        pg_name: g.pg_name,
      })),
    };
  });
}

/** Map /homepage-below-fold response to below-fold data */
export function mapBelowFoldData(raw: unknown): {
  brands: BrandItem[];
  equipementiers: Array<{ name: string; logo?: string }>;
  blogArticles: HomepageBlogArticle[];
} {
  if (!raw || typeof raw !== "object") {
    return { brands: [], equipementiers: [], blogArticles: [] };
  }
  const data = raw as Record<string, any>;

  const brands: BrandItem[] = (data.brands ?? []).map(toBrandItem);

  const equipementiers = (data.equipementiers ?? []).map(
    (e: HomepageEquipementier) => ({
      name: e.pm_name,
      logo: e.pm_logo
        ? `/img/uploads/equipementiers-automobiles/${e.pm_logo}`
        : undefined,
    }),
  );

  return {
    brands,
    equipementiers,
    blogArticles: data.blog_articles ?? [],
  };
}

// ─── Families → CatalogFamily[] ─────────
const toGammeLink = (g: {
  pg_id: number;
  pg_alias: string;
  pg_name: string;
}) => ({
  name: g.pg_name,
  link: `/pieces/${g.pg_alias}-${g.pg_id}.html`,
});

export function mapFamiliesToCatalog(families: SlimFamily[]): CatalogFamily[] {
  return families.map((f) => ({
    mf_id: f.mf_id,
    img: f.mf_pic ? `${IMG_PROXY_FAMILIES}/${f.mf_pic}` : undefined,
    i: "\u{1F4E6}",
    n: f.mf_name,
    desc: f.mf_description || "",
    color: getFamilyTheme(f.mf_name).gradient,
    gammes: (f.gammes ?? []).map(toGammeLink),
    gammes_count: f.gammes_count,
    searchGammes: [...(f.gammes ?? []), ...(f.more_gammes ?? [])].map(
      toGammeLink,
    ),
  }));
}

// La hiérarchie et le RPC d'accueil regroupent les gammes par mc_mf_prime.
// Leurs caches sont distincts. N'accepter qu'un complément complet de la même
// famille qui conserve chaque lien déjà reçu, y compris en cas de cache décalé.
export function completeCatalogFamily(
  cat: CatalogFamily,
  raw: unknown,
): CatalogFamily {
  const data = raw as {
    success?: boolean;
    catalog?: {
      families?: Array<{
        mf_id: number | string;
        gammes_count: number;
        gammes: Parameters<typeof toGammeLink>[0][];
      }>;
    };
  };
  if (data?.success !== true || !Array.isArray(data.catalog?.families))
    return cat;
  const rows = data.catalog.families.filter(
    (f) => Number(f?.mf_id) === cat.mf_id,
  );
  if (rows.length !== 1) return cat;
  const { gammes, gammes_count } = rows[0];
  if (
    !Array.isArray(gammes) ||
    gammes.length !== Number(cat.gammes_count) ||
    Number(gammes_count) !== gammes.length
  )
    return cat;
  const ids = new Set<string>();
  for (const g of gammes) {
    if (
      !g ||
      !/^[1-9][0-9]*$/.test(String(g.pg_id)) ||
      ids.has(String(g.pg_id)) ||
      typeof g.pg_name !== "string" ||
      !g.pg_name.trim() ||
      typeof g.pg_alias !== "string" ||
      !/^[a-zA-Z0-9_-]+$/.test(g.pg_alias)
    )
      return cat;
    ids.add(String(g.pg_id));
  }
  const searchGammes = gammes.map(toGammeLink);
  const links = new Set(searchGammes.map((g) => g.link));
  if (!(cat.searchGammes ?? cat.gammes).every((g) => links.has(g.link)))
    return cat;
  return {
    ...cat,
    searchGammes,
    gammes: searchGammes.slice(0, HOME_GAMMES_PREVIEW),
  };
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
  families: SlimFamily[],
): BlogArticle[] {
  if (articles.length === 0) {
    return BLOG.map((b) => ({ ...b, link: "/blog-pieces-auto" }));
  }

  const gammeImgMap = new Map<string, string>();
  for (const f of families) {
    for (const g of f.gammes ?? []) {
      if (g.pg_img) gammeImgMap.set(g.pg_alias, g.pg_img);
    }
  }

  return articles.map((a) => ({
    ico: "\u{1F4F0}",
    t: a.ba_title,
    d: a.ba_descrip || a.ba_preview || "",
    tag: a.pg_name || a.ba_category || "Guide",
    link: `/blog-pieces-auto/conseils/${a.pg_alias || a.ba_alias}`,
    img:
      a.pg_alias && gammeImgMap.get(a.pg_alias)
        ? `/img/uploads/articles/gammes-produits/catalogue/${gammeImgMap.get(a.pg_alias)}`
        : undefined,
  }));
}
