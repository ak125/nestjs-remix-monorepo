import { ChevronUp } from "lucide-react";
import { type ComponentType, lazy, Suspense, useEffect, useRef } from "react";
import {
  type ActionFunctionArgs,
  type HeadersFunction,
  type LinksFunction,
  type LoaderFunctionArgs,
  type MetaFunction,
  data,
  Links,
  Meta,
  Outlet,
  Scripts,
  ScrollRestoration,
  useRouteLoaderData,
  useRouteError,
  isRouteErrorResponse,
  useRevalidator,
  useLocation,
  useMatches,
  useNavigation,
} from "react-router";

import { LazyFooter } from "~/components/home/LazyFooter";
import { LazyBoundary } from "~/components/LazyBoundary";
import {
  reduceReferrer,
  reduceToOriginAndPath,
} from "~/utils/analytics-sanitize";
import { cspNonceContext } from "~/utils/load-context";
import { logger } from "~/utils/logger";
import { safeLazy } from "~/utils/resilient-lazy";
import { getOptionalUser } from "./auth/unified.server";
import { ErrorGeneric } from "./components/errors";
import BottomNav, { DOCKED_ACTION_CLASS } from "./components/layout/BottomNav";
import { Navbar } from "./components/Navbar";
import {
  NotificationContainer,
  NotificationProvider,
} from "./components/notifications/NotificationContainer";
// @ts-ignore
import stylesheet from "./global.css?url";
import { useHydrated } from "./hooks/useHydrated";
import { usePageRoleDataAttrs } from "./hooks/usePageRole";
import { useScrollBehavior } from "./hooks/useScrollBehavior";
import { getRemixApplicationPort } from "./server/remix-api.server";
import { getCart } from "./services/cart.server";
import animationsStylesheet from "./styles/animations.css?url";

// GlobalFooter n'est plus déclaré ici : rendu via <LazyFooter/> (composant partagé,
// specifier canonique unique `~/components/home/Footer`) — voir components/home/LazyFooter.
// ChatWidget passe par safeLazy (durcissement fulfill-with-undefined).
// BottomNav est importé directement : rendu dans la coquille, il est là dès le
// premier affichage et s'hydrate avec elle. En lazy, il arrivait en fin de flux,
// et React supprimait puis recréait sa frontière Suspense quand AppShell se
// re-rendait avant le chargement du chunk : MobileBottomBar, placée au-dessus
// de lui, se déplaçait à chaque fois.
const ChatWidget = safeLazy<ComponentType<{ docked?: boolean }>>(
  () => import("./components/rag/ChatWidget"),
  { name: "ChatWidget" },
);
const LazyToaster = lazy(() =>
  import("sonner").then((m) => ({ default: m.Toaster })),
);

// En SSR, laisser ServerRouter fournir le nonce CSP. À l’hydratation, React
// compare l’attribut que le navigateur masque, pas la propriété .nonce.
const linksNonce =
  typeof document === "undefined"
    ? undefined
    : (document.head.querySelector("link[nonce]")?.getAttribute("nonce") ??
      undefined);

// 🚀 LCP Phase 2: Fonts self-hosted (élimine 2 DNS lookups cross-origin)
// @font-face déclarés dans global.css, preloads ici pour les 2 fonts critiques

export const links: LinksFunction = () => [
  // 🚀 LCP: Preload CSS critique
  { rel: "preload", href: stylesheet, as: "style" },

  // Fonts: Outfit (headings) + DM Sans (body) - above-fold critical
  {
    rel: "preload",
    href: "/fonts/outfit-latin.woff2",
    as: "font",
    type: "font/woff2",
    crossOrigin: "anonymous" as const,
  },
  {
    rel: "preload",
    href: "/fonts/dm-sans-latin.woff2",
    as: "font",
    type: "font/woff2",
    crossOrigin: "anonymous" as const,
  },

  // CSS principal (inclut design tokens via @import, bundlé par Vite)
  { rel: "stylesheet", href: stylesheet },

  // DNS Prefetch & Preconnect
  { rel: "dns-prefetch", href: "https://www.google-analytics.com" },
  { rel: "dns-prefetch", href: "https://www.googletagmanager.com" },
  { rel: "preconnect", href: "https://www.automecanik.com" }, // imgproxy

  // Manifest & Icons
  { rel: "manifest", href: "/manifest.json" },
  {
    rel: "icon",
    type: "image/webp",
    sizes: "192x192",
    href: "/icon-192-v2.webp",
  },
  {
    rel: "icon",
    type: "image/webp",
    sizes: "512x512",
    href: "/icon-512-v2.webp",
  },
  { rel: "apple-touch-icon", sizes: "192x192", href: "/icon-192-v2.webp" },
];

export const meta: MetaFunction = () => [
  // charset et viewport sont hardcodés dans le Layout JSX - pas de doublon ici
  { title: "Automecanik - Pièces auto à prix pas cher" },
  {
    name: "description",
    content:
      "Catalogue de pièces détachées auto pour toutes marques et modèles. Livraison rapide. Qualité garantie.",
  },
  { name: "theme-color", content: "#0F1E38" },
  {
    property: "og:image",
    content: "https://www.automecanik.com/logo-og-v2.webp",
  },
  { property: "og:image:width", content: "1200" },
  { property: "og:image:height", content: "630" },
  { name: "twitter:card", content: "summary_large_image" },
  {
    name: "twitter:image",
    content: "https://www.automecanik.com/logo-og-v2.webp",
  },
];

// Bot UA regex - aligned with BotGuard patterns (server-side only)
const BOT_UA_PATTERN =
  /bot|crawl|spider|slurp|googlebot|bingbot|yandex|baidu|duckduck|semrush|ahrefs|mj12|dotbot|blexbot|gptbot|chatgpt|claude|perplexity|bytespider|python|curl|wget|scrapy|phantom|headless|selenium|puppeteer/i;

export const loader = async ({ request, context }: LoaderFunctionArgs) => {
  // User synchrone (Redis, rapide) - nécessaire pour Navbar SSR
  const user = await getOptionalUser({ context });

  // Bot detection - empêche le chargement de gtag.js pour les bots
  const userAgent = request.headers.get("user-agent") || "";
  const isBot = BOT_UA_PATTERN.test(userAgent);

  // Cart deferred - ne bloque PAS le rendu SSR (P0 perf: -1-2s FCP)
  const cartPromise = getCart(request).catch((err) => {
    logger.warn("⚠️ [root.loader] Erreur chargement panier:", err.message);
    return null;
  });

  // Règle de port (forfait et seuil de gratuité) : lue du backend par le port
  // applicatif, en mémoire. Le frontend n'en porte aucune valeur ; si elle ne
  // peut pas être lue, l'erreur est journalisée et les composants n'affichent
  // aucune promesse de seuil (`null`) plutôt qu'un montant inventé.
  const shippingPolicy = await Promise.resolve()
    .then(() => getRemixApplicationPort(context).getShippingPolicy())
    .catch((err) => {
      logger.error(
        "[root.loader] Politique de port indisponible, seuil de gratuité non affiché:",
        err instanceof Error ? err.message : err,
      );
      return null;
    });

  // Politique de retour : même chemin, même règle d'indisponibilité (`null` ⇒
  // ni délai de retour affiché ni hasMerchantReturnPolicy déclaré).
  const returnPolicy = await Promise.resolve()
    .then(() => getRemixApplicationPort(context).getReturnPolicy())
    .catch((err) => {
      logger.error(
        "[root.loader] Politique de retour indisponible, délai de retour non affiché:",
        err instanceof Error ? err.message : err,
      );
      return null;
    });

  return {
    user,
    cart: cartPromise,
    shippingPolicy,
    returnPolicy,
    isBot,
    cspNonce: context.get(cspNonceContext) || "",
    // Public runtime env exposed to the browser via `window.ENV` (see <script>
    // injection below). Same image runs in DEV/PROD with different values, so
    // these MUST be read at request time, not inlined at build time.
    ENV: {
      VITE_SENTRY_DSN: process.env.VITE_SENTRY_DSN || "",
      SENTRY_ENVIRONMENT:
        process.env.SENTRY_ENVIRONMENT ||
        process.env.APP_ENV ||
        process.env.NODE_ENV ||
        "development",
      // GA4 measurement ID — provisionné par environnement (docker-compose.prod.yml
      // uniquement). Vide en DEV (`npm run dev`) et PREPROD (CI) → le tag gtag n'est
      // PAS injecté, ce qui évite que les navigateurs headless E2E/Lighthouse polluent
      // la propriété GA4 de PROD (hostname=localhost, géo datacenter). Config-driven,
      // pas de measurement ID en dur dans le bundle client.
      VITE_GA_MEASUREMENT_ID: process.env.VITE_GA_MEASUREMENT_ID || "",
    },
  };
};

export const headers: HeadersFunction = () => ({
  "Cache-Control": "private, max-age=60",
});

// Reject POST requests from bots/crawlers - root route has no forms
export const action = async (_args: ActionFunctionArgs) => {
  return data(
    { error: "Method not allowed" },
    { status: 405, headers: { Allow: "GET" } },
  );
};

// Re-exports depuis module neutre pour éviter la dépendance circulaire root ↔ Navbar
export { useOptionalUser, useRootCart } from "./hooks/useRootData";

/** Lazy-loaded ChatWidget wrapped in error boundary + suspense + hydration guard */
function ChatWidgetSafe({ docked }: { docked: boolean }) {
  const isHydrated = useHydrated();
  if (!isHydrated) return null;
  return (
    <LazyBoundary name="ChatWidget">
      <Suspense fallback={null}>
        <ChatWidget docked={docked} />
      </Suspense>
    </LazyBoundary>
  );
}

/**
 * AppShell - Inner component that safely uses hooks
 * Rendered inside providers where React/Remix context is available
 * (Fixes Remix 2.15 hook context timing issue)
 */
function AppShell({ children }: { children: React.ReactNode }) {
  const revalidator = useRevalidator();
  const location = useLocation();
  const matches = useMatches();
  const hideGlobalFooter = matches.some(
    (m) => (m.handle as any)?.hideGlobalFooter,
  );
  const hideGlobalNavbar = matches.some(
    (m) => (m.handle as any)?.hideGlobalNavbar,
  );
  const hideBottomNav = matches.some((m) => (m.handle as any)?.hideBottomNav);
  const isAdmin = location.pathname.startsWith("/admin");

  // 🎯 Phase 5 SEO: Récupérer les data-attributes du rôle de page
  const pageRoleAttrs = usePageRoleDataAttrs();
  const { showScrollTop, scrollToTop } = useScrollBehavior();

  // Extraire les valeurs primitives pour éviter les re-renders en boucle
  // (les dépendances d'objets causent des boucles infinies)
  const gtmPageRole = pageRoleAttrs?.["data-page-role"];
  const gtmPageIntent = pageRoleAttrs?.["data-page-intent"];
  const gtmContentType = pageRoleAttrs?.["data-content-type"];
  const gtmClusterId = pageRoleAttrs?.["data-cluster-id"];
  const gtmFunnelStage = pageRoleAttrs?.["data-funnel-stage"];
  const gtmConversionGoal = pageRoleAttrs?.["data-conversion-goal"];
  const gtmVehicleContext = pageRoleAttrs?.["data-vehicle-context"];

  // 📊 Google Analytics - Tracking SPA (dedup + navigation.state idle)
  const prevUrlRef = useRef("");
  const navigation = useNavigation();

  useEffect(() => {
    if (typeof window === "undefined") return;
    // Attendre que la navigation soit stabilisée (pas de redirect en cours)
    if (navigation.state !== "idle") return;

    const currentUrl = location.pathname + location.search;
    // Dedup : ne pas re-fire si même URL (évite inflation /login et redirects)
    if (currentUrl === prevUrlRef.current) return;
    // Snapshot this committed view before idle work: another navigation may
    // change document.title/location before the callback runs.
    // Origine et chemin seulement : ni requête ni fragment vers la mesure.
    const pageView = {
      page_path: location.pathname,
      // Le titre de recherche reprend la saisie. Il peut encore être affiché
      // au début de la navigation suivante, même après disparition de q.
      page_title:
        new window.URLSearchParams(location.search).has("q") ||
        document.title.startsWith("Recherche: ")
          ? "Recherche"
          : document.title,
      page_location: reduceToOriginAndPath(
        window.location.origin + location.pathname,
      ),
      page_referrer: prevUrlRef.current
        ? reduceToOriginAndPath(window.location.origin + prevUrlRef.current)
        : (reduceReferrer(document.referrer) ?? ""),
    };
    prevUrlRef.current = currentUrl;

    const trackPageView = () => {
      // Exclure les pages admin du tracking GA4
      if (location.pathname.startsWith("/admin")) return;

      if (typeof window.gtag === "function") {
        window.gtag("event", "page_view", pageView);
      }
    };

    // requestIdleCallback pour ne pas bloquer l'INP
    if ("requestIdleCallback" in window) {
      (
        window as Window & {
          requestIdleCallback: (
            cb: () => void,
            opts?: { timeout: number },
          ) => number;
        }
      ).requestIdleCallback(trackPageView, { timeout: 1000 });
    } else {
      setTimeout(trackPageView, 0);
    }
  }, [location.pathname, location.search, navigation.state]);

  // 📊 Phase 9: DataLayer GTM - Push pageRole attributes
  // IMPORTANT: Dépendre de primitives (gtm*) au lieu de l'objet pageRoleAttrs
  // pour éviter une boucle infinie de re-renders
  useEffect(() => {
    if (typeof window === "undefined" || !gtmPageRole) return;

    // Exclure les pages admin
    if (location.pathname.startsWith("/admin")) return;

    // Initialiser dataLayer si nécessaire
    window.dataLayer = window.dataLayer || [];

    // Push les attributs de rôle pour GTM
    window.dataLayer.push({
      event: "page_role_loaded",
      pageRole: gtmPageRole,
      pageIntent: gtmPageIntent,
      contentType: gtmContentType,
      clusterId: gtmClusterId,
      funnelStage: gtmFunnelStage,
      conversionGoal: gtmConversionGoal,
      vehicleContext: gtmVehicleContext,
    });
  }, [
    location.pathname,
    gtmPageRole,
    gtmPageIntent,
    gtmContentType,
    gtmClusterId,
    gtmFunnelStage,
    gtmConversionGoal,
    gtmVehicleContext,
  ]);

  // 🔄 Synchronisation panier globale via événement
  // ⚠️ FIX BOUCLE: Ajout d'un flag anti-boucle pour éviter les revalidations en cascade
  useEffect(() => {
    let debounceTimer: ReturnType<typeof setTimeout> | null = null;
    let isRevalidating = false;

    const handleCartUpdated = () => {
      // Ignorer si une revalidation est déjà en cours
      if (isRevalidating) {
        logger.log("🛑 [root] cart:updated ignoré (revalidation en cours)");
        return;
      }

      if (debounceTimer) {
        clearTimeout(debounceTimer);
      }
      debounceTimer = setTimeout(() => {
        logger.log("🔄 [root] cart:updated → revalidate");
        isRevalidating = true;
        revalidator.revalidate();
        // Reset le flag après 2 secondes
        setTimeout(() => {
          isRevalidating = false;
        }, 2000);
      }, 300);
    };

    window.addEventListener("cart:updated", handleCartUpdated);
    return () => {
      window.removeEventListener("cart:updated", handleCartUpdated);
      if (debounceTimer) clearTimeout(debounceTimer);
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  return (
    <div
      className="min-h-screen flex flex-col max-w-[100vw]"
      {...pageRoleAttrs}
    >
      {/* ⏳ Indicateur de navigation global (INP fix) — sans lui, un clic sur un
          <Link> ne peint RIEN avant la fin du chargement de la page cible, donc
          toute cette fenêtre (réseau + rendu) est comptée dans l'INP du clic.
          Même pattern déjà utilisé localement dans pieces.$slug.tsx, généralisé
          ici à toutes les routes (ex: reference-auto/*, qui n'en avait aucun). */}
      {navigation.state !== "idle" && (
        <div
          role="status"
          aria-label="Chargement en cours"
          className="fixed top-0 left-0 right-0 z-[60] h-1 bg-blue-500 animate-pulse"
        />
      )}
      {!hideGlobalNavbar && <Navbar />}
      <main className="grow flex flex-col">
        <div className="grow">{children}</div>
      </main>
      {!hideGlobalFooter && <LazyFooter />}
      {!hideBottomNav && <BottomNav />}
      <NotificationContainer />
      <button
        onClick={scrollToTop}
        type="button"
        className={`${hideBottomNav && isAdmin ? "fixed bottom-[calc(var(--floating-bottom)+--spacing(16))] right-4 md:bottom-24 md:right-8 z-[9999] w-12 h-12 rounded-full shadow-2xl flex items-center justify-center bg-cta hover:bg-cta-hover text-black hover:scale-110" : `${DOCKED_ACTION_CLASS} ${hideBottomNav ? "right-0 z-[51]" : "right-11"} lg:bottom-24 lg:right-8 lg:z-[9999] lg:h-12 lg:rounded-full lg:shadow-2xl lg:bg-cta lg:hover:bg-cta-hover lg:text-black lg:hover:scale-110`} transition-all duration-300 ${showScrollTop ? "" : hideBottomNav && isAdmin ? "opacity-0 scale-50 pointer-events-none" : "lg:opacity-0 lg:scale-50 lg:pointer-events-none"}`}
        aria-label="Retour en haut"
      >
        {hideBottomNav && isAdmin ? (
          <ChevronUp className="w-6 h-6" />
        ) : (
          <>
            <ChevronUp className="w-5 h-5 lg:w-6 lg:h-6" />
            <span className="lg:hidden">Haut</span>
          </>
        )}
      </button>
      {!isAdmin && <ChatWidgetSafe docked={!hideBottomNav} />}
    </div>
  );
}

/**
 * Layout - Hook-free wrapper component
 * Provides HTML structure and context providers only
 * All hook logic is delegated to AppShell (rendered inside providers)
 */
export function Layout({ children }: { children: React.ReactNode }) {
  const data = useRouteLoaderData<typeof loader>("root");
  const nonce = data?.cspNonce || "";
  const isBot = data?.isBot ?? false;
  // GA4 mesure uniquement quand l'ID est provisionné (PROD). Vide en DEV/PREPROD
  // → pas de tag → pas de pollution CI/headless. Cf. loader ENV ci-dessus.
  const gaMeasurementId = data?.ENV?.VITE_GA_MEASUREMENT_ID ?? "";

  return (
    <html lang="fr" className="h-full" suppressHydrationWarning>
      <head suppressHydrationWarning>
        <meta charSet="utf-8" />
        <meta
          name="viewport"
          content="width=device-width, initial-scale=1, viewport-fit=cover"
        />
        {/* LCP: <Links/> (CSS render-blocking + font/module preloads) AVANT <Meta/>.
            Invariant : aucun bloc JSON-LD volumineux (script:ld+json émis par meta()
            — Product/FAQPage, ~18 Ko sur R2) ne doit précéder la découverte du CSS
            bloquant. charSet/viewport restent en tête (parse encoding). Ne pas
            revenir à l'ordre RR par défaut Meta→Links.
            Ref: audit/lcp-cwv-mobile-3-groups-root-cause-2026-07-14.md §3A */}
        <Links nonce={linksNonce} />
        <Meta />
        {/* Runtime ENV exposed to the browser. Must run BEFORE entry.client.tsx
            so Sentry can pick up the DSN at hydration. JSON.stringify is safe
            for this minimal set (no user-controlled keys). */}
        {data?.ENV ? (
          <script
            nonce={nonce}
            suppressHydrationWarning
            dangerouslySetInnerHTML={{
              __html: `window.ENV = ${JSON.stringify(data.ENV)};`,
            }}
          />
        ) : null}
        {/* 🚀 LCP Phase 2: Fonts self-hosted - @font-face dans global.css, preloads dans links() */}
        {/* 🚀 LCP: Animations CSS - non-render-blocking (not needed for first paint) */}
        <link
          rel="stylesheet"
          href={animationsStylesheet}
          media="print"
          onLoad={(e) => {
            (e.currentTarget as HTMLLinkElement).media = "all";
          }}
        />
        <noscript>
          <link rel="stylesheet" href={animationsStylesheet} />
        </noscript>
        {/* Google Analytics 4 - Optimisé avec requestIdleCallback + Consent Mode v2 (RGPD) */}
        {/* Triple garde anti-pollution GA4 :
            1. !isBot         → exclut les crawlers (UA serveur)
            2. gaMeasurementId → l'ID n'est provisionné qu'en PROD (docker-compose.prod.yml),
               donc pas de tag en DEV/PREPROD (stoppe la pollution headless E2E/Lighthouse).
            3. navigator.webdriver → __loadGTM ne télécharge pas gtag.js dans un navigateur
               piloté dont l'UA imite un Chrome ordinaire. */}
        {!isBot && gaMeasurementId !== "" && (
          <script
            nonce={nonce}
            suppressHydrationWarning
            dangerouslySetInnerHTML={{
              __html: `
              window.dataLayer = window.dataLayer || [];
              function gtag(){dataLayer.push(arguments);}

              // Consent Mode v2 - Default denied (RGPD compliant)
              gtag('consent', 'default', {
                'analytics_storage': 'denied',
                'ad_storage': 'denied',
                'ad_user_data': 'denied',
                'ad_personalization': 'denied',
                'wait_for_update': 500
              });

              // Queue the destination before SPA events. gtag.js processes the
              // queue before onload; events queued before config have no target.
              // Only the network download is deferred, not configuration.
              gtag('js', new Date());
              gtag('config', '${gaMeasurementId}', {
                // Même règle que pour les vues SPA, avant l’hydratation.
                page_title: new URLSearchParams(window.location.search).has('q') ||
                  document.title.startsWith('Recherche: ') ? 'Recherche' : document.title,
                page_location: window.location.origin + window.location.pathname,
                // Le référent du navigateur est déjà une URL sans identifiants.
                // Renseigner aussi la valeur vide pour éviter un repli sur la valeur brute.
                page_referrer: document.referrer.split(/[?#]/, 1)[0],
                send_page_view: false
              });

              // Fonction pour accorder le consentement analytics
              window.__grantAnalyticsConsent = function() {
                gtag('consent', 'update', { 'analytics_storage': 'granted' });
              };

              // Fonction pour charger GTM une seule fois (optimisée avec requestIdleCallback)
              window.__loadGTM = function() {
                // Navigateur piloté (WebDriver, Puppeteer, Playwright) : son UA peut imiter
                // un Chrome ordinaire et passer !isBot. gtag reste une file locale, rien n'est envoyé.
                if (navigator.webdriver === true) return;
                if (window.__gtmLoaded) return;
                window.__gtmLoaded = true;

                var loadScript = function() {
                  var script = document.createElement('script');
                  script.src = 'https://www.googletagmanager.com/gtag/js?id=${gaMeasurementId}';
                  script.async = true;
                  script.onload = function() {
                    // Accorder le consentement analytics après chargement
                    window.__grantAnalyticsConsent();
                  };
                  document.head.appendChild(script);
                };

                // Double requestIdleCallback pour minimiser l'impact sur le main thread
                if ('requestIdleCallback' in window) {
                  requestIdleCallback(loadScript, { timeout: 2000 });
                } else {
                  setTimeout(loadScript, 0);
                }
              };

              // Charger sur première interaction (scroll, click, keypress, touch, mousemove)
              var events = ['scroll', 'click', 'keypress', 'touchstart', 'mousemove'];
              var loadOnInteraction = function() {
                window.__loadGTM();
                events.forEach(function(e) {
                  window.removeEventListener(e, loadOnInteraction, { passive: true, capture: true });
                });
              };
              events.forEach(function(e) {
                window.addEventListener(e, loadOnInteraction, { passive: true, capture: true });
              });

              // Fallback: charger quand le browser est idle (plus intelligent que setTimeout fixe)
              if ('requestIdleCallback' in window) {
                requestIdleCallback(window.__loadGTM, { timeout: 5000 });
              } else {
                // Safari/anciens navigateurs: timeout de 3s
                setTimeout(window.__loadGTM, 3000);
              }
            `,
            }}
          />
        )}
      </head>
      <body className="h-full bg-gray-100" suppressHydrationWarning>
        <NotificationProvider>
          <AppShell>{children}</AppShell>
        </NotificationProvider>
        {/* 🎉 Sonner Toaster - Lazy-loaded (non-critique pour first paint) */}
        <Suspense fallback={null}>
          <LazyToaster
            position="bottom-right"
            richColors
            closeButton
            duration={3000}
          />
        </Suspense>
        <ScrollRestoration nonce={nonce} />
        <Scripts nonce={nonce} />
      </body>
    </html>
  );
}

export default function App() {
  return <Outlet />;
}

// ErrorBoundary globale pour gérer les erreurs de routes
// Wrappé avec meta noindex pour éviter l'indexation des pages d'erreur
export function ErrorBoundary() {
  const error = useRouteError();

  // Déterminer le contenu d'erreur à afficher
  const getErrorContent = () => {
    if (isRouteErrorResponse(error)) {
      return (
        <ErrorGeneric
          status={error.status}
          message={error.statusText || error.data?.message}
          details={error.data?.details}
        />
      );
    }

    // Erreur non-HTTP (erreur JavaScript, etc.)
    const errorMessage = error instanceof Error ? error.message : String(error);
    const errorStack =
      error instanceof Error ? error.stack : JSON.stringify(error, null, 2);

    return (
      <ErrorGeneric
        status={500}
        message={errorMessage}
        details={errorStack || "Une erreur technique s'est produite."}
        showStackTrace={process.env.NODE_ENV === "development"}
        stack={errorStack}
      />
    );
  };

  // Wrapper avec meta noindex pour SEO
  return (
    <html lang="fr">
      <head>
        <meta charSet="utf-8" />
        <meta
          name="viewport"
          content="width=device-width, initial-scale=1, viewport-fit=cover"
        />
        <meta name="robots" content="noindex, nofollow" />
        <title>Erreur | Automecanik</title>
        <Links nonce={linksNonce} />
      </head>
      <body>
        {getErrorContent()}
        <Scripts />
      </body>
    </html>
  );
}
