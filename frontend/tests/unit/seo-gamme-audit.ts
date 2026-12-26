import { z } from "zod";
import {
  countSellableProducts,
  resolveR2Robots,
  type SellableProduct,
} from "~/utils/seo/r2-indexability";

type Capture =
  | { status: number }
  | { error: "blocked" | "timeout" | "network" };
export function transport(c: Capture) {
  if ("error" in c) return c.error;
  if ([301, 302, 303, 307, 308].includes(c.status)) return "redirect";
  if ([404, 410].includes(c.status)) return "absent";
  if (c.status >= 500) return "unavailable";
  if ([401, 403, 429].includes(c.status)) return "blocked";
  return c.status === 200 ? "served" : "unmeasured";
}

type Listing = Capture & {
  location?: string | undefined;
  products?: readonly SellableProduct[] | undefined;
} & Omit<NonNullable<z.infer<typeof observed>["listing"]>, "products">;

function directive(raw?: string | null) {
  const tokens = raw?.toLowerCase().split(/[\s,]+/) ?? [];
  if (tokens.includes("noindex") || tokens.includes("none")) return "noindex";
  if (tokens.includes("index") || tokens.includes("all")) return "index";
  return undefined;
}

// Only compare directives for the same agent. A header cannot prove a loader decision.
export function listing(input: Listing) {
  const {
    html,
    header,
    canonical,
    alternatives,
    visible,
    rule,
    products,
    total,
  } = input;
  const state = transport(input);
  const a = directive(html),
    b = directive(header);
  const conflict = !!(a && b && a !== b);
  const reliable =
    state === "served" &&
    total != null &&
    Number.isSafeInteger(total) &&
    total >= 0 &&
    (visible ?? 0) <= total &&
    (products?.length ?? 0) <= total;
  const count = reliable ? total : undefined;
  const complete =
    products?.length === count &&
    products?.every(
      (p) => Number.isFinite(p.price_ttc) && !!p.stock_status?.trim(),
    );
  const sellable =
    count === 0 ? 0 : complete ? countSellableProducts(products) : undefined;
  const offer =
    count == null
      ? "unknown"
      : count === 0
        ? "empty"
        : sellable === 0
          ? "none-sellable"
          : sellable == null
            ? "present"
            : "sellable";
  const gate = rule?.sellableGateEnabled && rule.isCatalogGamme;
  const branch = !rule ? undefined : gate ? "threshold" : "legacy";
  const minimum = rule?.minSellable,
    quality = rule?.dataQuality;
  let expected;
  if (
    rule &&
    count != null &&
    (gate
      ? sellable != null &&
        minimum != null &&
        Number.isSafeInteger(minimum) &&
        minimum > 0
      : count !== 1 || Number.isFinite(quality))
  ) {
    // Values neutralised here are unused by the confirmed branch.
    expected = directive(
      resolveR2Robots({
        sellableGateEnabled: rule.sellableGateEnabled,
        isCatalogGamme: rule.isCatalogGamme,
        count,
        sellableCount: sellable ?? 0,
        minSellable: minimum ?? 0,
        dataQuality: quality ?? 0,
      }),
    );
  }
  const cause =
    a !== "noindex" && b !== "noindex"
      ? undefined
      : conflict || a !== "noindex" || expected !== a
        ? "unproven"
        : gate
          ? "threshold"
          : count === 1
            ? "quality"
            : "legacy-count";
  return {
    state,
    status: "status" in input ? input.status : undefined,
    location: state === "redirect" ? input.location : undefined,
    visible,
    count,
    sellable,
    offer,
    alternatives,
    html,
    header,
    canonical,
    conflict,
    branch,
    expected,
    cause,
  };
}

type Hop = Capture & {
  url: string;
  role: string;
  location?: string | undefined;
  ids?: string[] | undefined;
};
function inScope(u: URL, allowed: ReadonlySet<string>) {
  return (
    ["http:", "https:"].includes(u.protocol) &&
    !u.username &&
    !u.password &&
    !u.hash &&
    allowed.has(u.href)
  );
}
// A DOM inventory is a list, not a set. An absent inventory proves nothing.
function inspectIds(ids: readonly string[], fragment: string) {
  const seen = new Set<string>();
  const duplicates = new Set<string>();
  for (const id of ids) {
    if (seen.has(id)) duplicates.add(id);
    seen.add(id);
  }
  // A literal id takes precedence. Decode the URL fragment only once.
  let target = fragment;
  if (fragment && !seen.has(fragment)) {
    try {
      target = decodeURIComponent(fragment);
    } catch {
      // An invalid escape is inconclusive without a browser observation.
      return { duplicateIds: [...duplicates] };
    }
  }
  return {
    duplicateIds: [...duplicates],
    fragmentFound: fragment ? seen.has(target) : undefined,
    fragmentUnique: fragment
      ? seen.has(target) && !duplicates.has(target)
      : undefined,
  };
}

// One entry per manual response, absolute request URL, no fragment on the wire.
export function trace(hops: Hop[], allowed: ReadonlySet<string>) {
  const first = hops[0];
  if (!first) return { outcome: "no-link" };
  const initial = "status" in first ? first.status : first.error;
  if (!URL.canParse(first.url)) return { initial, outcome: "invalid-url" };
  const base = new URL(first.url);
  const permitted = (u: URL) => inScope(u, allowed) && u.origin === base.origin;
  if (base.href !== first.url || !permitted(base))
    return { initial, outcome: "out-of-scope" };
  const path = base.pathname;
  const origin = path === "/diagnostic-auto" ? "tool" : first.role;
  const seen = new Set<string>();
  let fragment = "";
  for (const [i, hop] of hops.entries()) {
    const url = new URL(hop.url);
    seen.add(url.href);
    const result = { origin, initial, url: hop.url, fragment };
    if (!("status" in hop)) return { ...result, outcome: transport(hop) };
    if (transport(hop) !== "redirect") {
      if (i !== hops.length - 1) return { ...result, outcome: "inconsistent" };
      const outcome = transport(hop);
      return {
        ...result,
        outcome,
        finalStatus: hop.status,
        final: outcome === "served" ? hop.role : undefined,
        ...(outcome === "served" && hop.ids
          ? inspectIds(hop.ids, fragment)
          : {}),
      };
    }
    if (!hop.location) return { ...result, outcome: "missing-location" };
    if (!URL.canParse(hop.location, url))
      return { ...result, outcome: "invalid-location" };
    const next = new URL(hop.location, url);
    if (!["http:", "https:"].includes(next.protocol))
      return { ...result, outcome: "invalid-location" };
    if (hop.location.includes("#")) fragment = next.hash.slice(1);
    next.hash = "";
    if (!permitted(next)) return { ...result, outcome: "out-of-scope" };
    if (seen.has(next.href)) return { ...result, outcome: "loop" };
    if (next.href !== hops[i + 1]?.url)
      return {
        ...result,
        outcome: "unverified-target",
        target: next.href,
        fragment,
      };
  }
  throw new Error("Empty trace");
}

// Offline adapter. The approved set must be supplied independently of Location.
const hopFields = {
  url: z.string(),
  role: z.string().min(1),
  location: z.string().optional(),
  ids: z.array(z.string()).optional(),
};
const observed = z.strictObject({
  source: z.string().min(1),
  hops: z
    .array(
      z.union([
        z.strictObject({ ...hopFields, status: z.int().min(100).max(599) }),
        z.strictObject({
          ...hopFields,
          error: z.enum(["blocked", "network", "timeout"]),
        }),
      ]),
    )
    .min(1),
  listing: z
    .strictObject({
      html: z.string().nullish(),
      header: z.string().nullish(),
      canonical: z.string().nullish(),
      alternatives: z.boolean().optional(),
      visible: z.int().nonnegative().optional(),
      total: z.int().nonnegative().nullish(),
      products: z
        .array(
          z.strictObject({
            price_ttc: z.number(),
            stock_status: z.string().min(1),
          }),
        )
        .optional(),
      rule: z
        .strictObject({
          sellableGateEnabled: z.boolean(),
          isCatalogGamme: z.boolean(),
          minSellable: z.int().positive().optional(),
          dataQuality: z.number().optional(),
        })
        .optional(),
    })
    .optional(),
});
export function auditCapture(raw: unknown, allowed: ReadonlySet<string>) {
  const { source, hops, listing: fields } = observed.parse(raw);
  const first = hops[0];
  if (!first) throw new Error("Missing initial response");
  const route = trace(hops, allowed);
  if (
    !URL.canParse(first.url) ||
    new URL(first.url).href !== first.url ||
    !inScope(new URL(first.url), allowed)
  )
    return { source, route };
  if (fields && first.role !== "R2")
    throw new Error("Listing requires an initial R2");
  return {
    source,
    route,
    r2: first.role === "R2" ? listing({ ...first, ...fields }) : undefined,
  };
}
