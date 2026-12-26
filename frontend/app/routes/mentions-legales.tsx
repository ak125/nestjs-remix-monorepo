// Route: /mentions-legales -> Mentions légales
import { type LoaderFunctionArgs, type MetaFunction } from "react-router";
import { type GammePhotoCredits } from "~/components/content/ImageCredits";
import { getInternalApiUrl } from "~/utils/internal-api.server";

// SEO Page Role (Phase 5 - Quasi-Incopiable)
import { logger } from "~/utils/logger";
import { PageRole, createPageRoleMeta } from "~/utils/page-role.types";

/**
 * Handle export pour propager le rôle SEO au root Layout
 */
export const handle = {
  pageRole: createPageRoleMeta(PageRole.R6_SUPPORT, {
    canonicalEntity: "mentions-legales",
  }),
};

const API_URL = getInternalApiUrl("");

export const meta: MetaFunction<typeof loader> = ({ loaderData: data }) => {
  if (!data) {
    return [{ title: "Mentions légales - Automecanik" }];
  }
  return [
    { title: `${data.page.title} - Automecanik` },
    {
      name: "description",
      content: data.page.description || "Mentions légales Automecanik",
    },
    { name: "robots", content: "noindex, follow" },
    {
      tagName: "link",
      rel: "canonical",
      href: "https://www.automecanik.com/mentions-legales",
    },
  ];
};

/** Auteurs des photos, par gamme ; null si la lecture échoue, ce que la page dit. */
async function loadPhotoCredits(): Promise<GammePhotoCredits[] | null> {
  try {
    const response = await fetch(`${API_URL}/api/support/legal/photo-credits`, {
      headers: { Accept: "application/json" },
    });
    if (response.ok) return (await response.json()) as GammePhotoCredits[];
    logger.error("Crédits photos illisibles :", response.status);
  } catch (error) {
    logger.error("Crédits photos illisibles :", error);
  }
  return null;
}

export async function loader({ request }: LoaderFunctionArgs) {
  const photoCredits = await loadPhotoCredits();
  try {
    const response = await fetch(`${API_URL}/api/support/legal/ariane/ml`, {
      headers: { Accept: "application/json" },
    });

    if (response.ok) {
      const dbPage = await response.json();
      return {
        page: {
          key: "legal-notice",
          title: dbPage.h1 || dbPage.title,
          content: dbPage.content,
          description: dbPage.description,
          keywords: dbPage.keywords,
          breadcrumb: dbPage.breadcrumb,
          indexable: false,
        },
        photoCredits,
        fromDB: true,
      };
    }
  } catch (error) {
    logger.warn("Failed to fetch mentions légales:", error);
  }

  return {
    page: {
      key: "legal-notice",
      title: "Mentions légales",
      content: "<p>Contenu non disponible</p>",
      description: "",
      keywords: "",
      breadcrumb: "Mentions légales",
      indexable: false,
    },
    photoCredits,
    fromDB: false,
  };
}

export { default } from "./legal.$pageKey";
