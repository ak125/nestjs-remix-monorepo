import { normalizeAlias } from "@repo/seo-url-contract";
import { ChevronDown, ChevronUp, Search, X } from "lucide-react";
import { memo, useCallback, useMemo, useState } from "react";
import { Link } from "react-router";
import {
  CATALOG_DOMAINS,
  CATS,
  HOME_GAMMES_PREVIEW,
  type CatalogFamily,
} from "~/components/home/constants";
import { Reveal, Section, SectionHeader } from "~/components/layout";
import { Input } from "~/components/ui/input";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "~/components/ui/tabs";

import { completeCatalogFamily } from "~/utils/homepage-rpc.mapper";

// Check if a family is popular
function isPopular(name: string): boolean {
  const pop = [
    "filtration",
    "freinage",
    "courroie",
    "distribution",
    "embrayage",
  ];
  return pop.some((p) => name.toLowerCase().includes(p));
}

function isIncomplete(cat: CatalogFamily): boolean {
  const announced = Number(cat.gammes_count);
  return (
    Number.isSafeInteger(announced) &&
    announced > (cat.searchGammes ?? cat.gammes).length
  );
}

function CatalogueNotice({ message }: { message: string }) {
  return (
    <div role="status" className="my-2 text-sm text-slate-700">
      <p>{message}</p>
      <button
        type="button"
        className="py-2 font-semibold text-cta underline"
        onClick={() => window.location.reload()}
      >
        Recharger la page
      </button>
    </div>
  );
}

interface CatalogCardProps {
  searching: boolean;
  cat: CatalogFamily;
  /** Gammes found by the search: shown instead of the family's usual list */
  matchedGammes?: CatalogFamily["gammes"];
  index: number;
  isOpen: boolean;
  onToggle: (name: string) => void;
  className?: string;
}

const CatalogFamilyCard = memo(function CatalogFamilyCard({
  cat,
  searching,
  matchedGammes,
  index,
  isOpen,
  onToggle,
  className,
}: CatalogCardProps) {
  // Le total annoncé peut dépasser les liens reçus. Ne jamais promettre
  // de déplier des gammes absentes de la réponse.
  const allGammes = cat.searchGammes ?? cat.gammes;
  const previewGammes = allGammes.slice(0, HOME_GAMMES_PREVIEW);
  const displayedGammes = matchedGammes ?? (isOpen ? allGammes : previewGammes);
  const pop = isPopular(cat.n);
  const received = allGammes.length;
  const incomplete = isIncomplete(cat);
  const hiddenGammes = received - previewGammes.length;
  const hasMore = !matchedGammes && hiddenGammes > 0;

  const isAboveFold = index < 4;
  const revealDelay = isAboveFold ? 0 : Math.min(index * 40, 400);

  return (
    <Reveal key={cat.n} delay={revealDelay} className={className}>
      <div className="group flex flex-col h-full rounded-2xl border border-slate-200/80 bg-white overflow-hidden transition-all duration-200 hover:shadow-[0_8px_30px_rgba(15,23,42,0.10)] hover:-translate-y-0.5">
        {/* Image header — compact, focused */}
        <div
          className={`relative h-36 sm:h-40 overflow-hidden bg-gradient-to-br ${cat.color}`}
        >
          {cat.img ? (
            <img
              src={cat.img}
              alt={`Pièces ${cat.n} — catalogue AutoMecanik`}
              className="w-full h-full object-contain p-3 transition-transform duration-300 group-hover:scale-105"
              loading={isAboveFold ? "eager" : "lazy"}
              width="400"
              height="300"
            />
          ) : (
            <span className="absolute inset-0 flex items-center justify-center text-6xl opacity-50">
              {cat.i}
            </span>
          )}
          {pop && (
            <span className="absolute top-2.5 right-2.5 text-[10px] font-bold uppercase tracking-wide text-black bg-cta/90 px-2 py-0.5 rounded-md shadow-sm z-10">
              Populaire
            </span>
          )}
          {/* Gamme count chip */}
          <span className="absolute bottom-2.5 right-2.5 text-[11px] font-semibold text-white/90 bg-neutral-900/30 backdrop-blur-xs px-2 py-0.5 rounded-md z-10">
            {received} {received === 1 ? "gamme" : "gammes"}
            {incomplete && ` sur ${cat.gammes_count}`}
          </span>
        </div>

        {/* Content */}
        <div className="flex flex-col flex-1 px-4 pt-3.5 pb-4">
          {/* Family name */}
          <h3 className="text-[15px] font-bold text-slate-900 leading-snug tracking-[-0.01em] font-heading mb-1.5 line-clamp-2">
            {cat.n}
          </h3>

          {/* Description — 1 line max */}
          {cat.desc && (
            <p className="text-[12px] text-slate-400 mb-3 line-clamp-1 leading-relaxed">
              {cat.desc}
            </p>
          )}

          {/* Gamme links — clean list */}
          <div className="flex flex-col gap-1 mt-auto">
            {displayedGammes.map((g) => (
              <Link
                key={g.name}
                to={g.link}
                className="flex items-center gap-2 px-2.5 py-2 -mx-1 rounded-lg text-[13px] text-slate-600 font-medium hover:bg-slate-50 hover:text-cta transition-colors group/link"
              >
                <span className="w-1 h-1 rounded-full bg-slate-300 group-hover/link:bg-cta shrink-0" />
                <span className="truncate">{g.name}</span>
              </Link>
            ))}

            {/* Expand / collapse */}
            {hasMore && (
              <button
                type="button"
                onClick={() => onToggle(cat.n)}
                aria-expanded={isOpen}
                className="flex items-center justify-center gap-1.5 mt-1 px-3 py-2 rounded-lg text-[12px] font-semibold text-cta bg-orange-50/80 hover:bg-orange-100 transition-colors"
              >
                {isOpen ? (
                  <>
                    <ChevronUp className="w-3.5 h-3.5" />
                    Voir moins
                  </>
                ) : (
                  <>
                    <ChevronDown className="w-3.5 h-3.5" />+{hiddenGammes}{" "}
                    {hiddenGammes > 1 ? "autres gammes" : "autre gamme"}
                  </>
                )}
              </button>
            )}
            {incomplete && !searching && (
              <CatalogueNotice message="Liste incomplète. Certaines gammes n’ont pas pu être chargées." />
            )}
          </div>
        </div>
      </div>
    </Reveal>
  );
});

export default function CatalogueSection({
  families: initial,
}: {
  families: CatalogFamily[];
}) {
  const [recovery, setRecovery] = useState<{
    source: CatalogFamily[];
    list: CatalogFamily[];
    state: "pending" | "finished";
    updated?: boolean;
    target: number;
  }>();
  // Homepage remappe les mêmes données à chaque rendu. Comparer les valeurs
  // sérialisables uniquement si une récupération existe et que la source change.
  const source = recovery?.source;
  const sameSource = useMemo(
    () =>
      !source ||
      source === initial ||
      JSON.stringify(source) === JSON.stringify(initial),
    [source, initial],
  );
  const current = sameSource ? recovery : undefined;
  if (recovery && !sameSource) setRecovery(undefined);
  const families = current?.list ?? initial;
  async function recover(target: number) {
    if (!Number.isSafeInteger(target) || target <= 0) return;
    const pending = {
      source: initial,
      list: families,
      state: "pending" as const,
      target,
    };
    setRecovery(pending);
    let list = families;
    try {
      const response = await fetch(
        `/api/catalog/family-gammes/${target}?scope=homepage`,
        {
          signal: AbortSignal.timeout(10000),
        },
      );
      if (response.ok) {
        const raw: unknown = await response.json();
        list = families.map((cat) =>
          cat.mf_id === target && isIncomplete(cat)
            ? completeCatalogFamily(cat, raw)
            : cat,
        );
      }
    } catch {
      // Une panne de la famille ne doit pas retirer les liens déjà visibles.
    }
    setRecovery((previous) =>
      previous === pending
        ? {
            source: initial,
            list,
            state: "finished",
            target,
            updated: list.some((cat, i) => cat !== families[i]),
          }
        : previous,
    );
  }
  const [expandedCats, setExpandedCats] = useState<Set<string>>(new Set());
  const [catSearch, setCatSearch] = useState("");
  const searching = catSearch.trim() !== "";
  const [showAllFamilies, setShowAllFamilies] = useState(false);
  const [_activeTab, setActiveTab] = useState("Tout");
  // Le dépliage reste local, même en cas de réponse partielle.
  const toggleCat = useCallback((name: string) => {
    setExpandedCats((prev) => {
      const next = new Set(prev);
      if (next.has(name)) next.delete(name);
      else next.add(name);
      return next;
    });
  }, []);

  // Search every gamme of each family, opened or not. The query and the names go
  // through the same normalization (case, accents, apostrophes, spaces).
  const searchResults = useMemo<
    Array<{ cat: CatalogFamily; matchedGammes?: CatalogFamily["gammes"] }>
  >(() => {
    if (!searching) return families.map((cat) => ({ cat }));
    const q = normalizeAlias(catSearch);
    if (q === "") return [];
    const matches = (text: string) => normalizeAlias(text).includes(q);
    return families.flatMap((cat) => {
      const matchedGammes = (cat.searchGammes ?? cat.gammes).filter((g) =>
        matches(g.name),
      );
      if (matchedGammes.length > 0) return [{ cat, matchedGammes }];
      return matches(cat.n) || matches(cat.desc) ? [{ cat }] : [];
    });
  }, [families, catSearch, searching]);

  // Sans données du chargeur, les exemples ne sont ni des liens ni des résultats.
  if (families.length === 0) {
    return (
      <Section variant="white" spacing="md" id="catalogue">
        <SectionHeader title="Catalogue pièces auto" />
        <CatalogueNotice message="Catalogue temporairement indisponible. Les familles de pièces n’ont pas pu être chargées." />
        <details className="mt-4 text-sm text-slate-700">
          <summary className="cursor-pointer py-2 font-semibold">
            Exemples de pièces par famille
          </summary>
          <ul className="grid gap-3 py-3 sm:grid-cols-2 lg:grid-cols-3">
            {CATS.map((cat) => (
              <li key={cat.mf_id}>
                <strong className="block">{cat.n}</strong>
                {cat.sub.join(", ")}
              </li>
            ))}
          </ul>
        </details>
      </Section>
    );
  }

  return (
    <Section variant="white" spacing="md" id="catalogue">
      <SectionHeader
        title="Catalogue pièces auto"
        sub={`Pièces neuves pour toutes marques — ${families.length} familles techniques`}
      />

      {/* translate="no" — neutralise la cause racine du crash NotFoundError
          "removeChild ... not a child" (Sentry PROD, page /, fragment #catalogue).
          La traduction navigateur (Chrome / Google Translate) re-parente les nœuds
          texte de ce widget dans des <font> ; un re-render React (frappe dans la
          recherche, changement d'onglet, expand/collapse) appelle ensuite removeChild
          sur un nœud déplacé → DOMException. Marquer ce sous-arbre interactif comme
          non-traduisible empêche le traducteur d'y toucher. Le <SectionHeader>
          ci-dessus reste hors de ce sous-arbre, donc traduisible. Cf. React #11538. */}
      <Tabs
        translate="no"
        defaultValue="Tout"
        className="w-full"
        aria-label="Catalogue par domaine technique"
        onValueChange={(val) => {
          setShowAllFamilies(false);
          setActiveTab(val);
        }}
      >
        {/* Barre unifiée : filtres + recherche */}
        <div className="mb-5 sm:mb-6 flex flex-col gap-3 lg:flex-row lg:items-center lg:gap-4">
          {/* Pills scroll horizontal */}
          <div className="relative flex-1 min-w-0">
            <div className="absolute right-0 top-0 bottom-0 w-8 bg-gradient-to-l from-white to-transparent pointer-events-none z-10 lg:hidden" />
            <TabsList className="w-full justify-start overflow-x-auto hide-scroll rounded-xl bg-slate-100 p-1 flex-nowrap h-auto">
              {CATALOG_DOMAINS.map((domain) => {
                const count = domain.familyIds
                  ? families.filter((c) => domain.familyIds!.includes(c.mf_id))
                      .length
                  : families.length;
                const DomainIcon = domain.icon;
                return (
                  <TabsTrigger
                    key={domain.label}
                    value={domain.label}
                    className="group text-xs sm:text-[13px] px-3 sm:px-4 py-2.5 sm:py-2.5 rounded-lg whitespace-nowrap font-semibold flex items-center gap-1.5 min-h-[44px] text-slate-500 hover:text-slate-700 hover:bg-white/60 data-[state=active]:bg-white data-[state=active]:text-slate-900 data-[state=active]:shadow-sm data-[state=active]:ring-1 data-[state=active]:ring-slate-200"
                  >
                    <DomainIcon className="w-3.5 h-3.5 shrink-0 group-data-[state=active]:text-cta" />
                    <span className="hidden sm:inline">{domain.label}</span>
                    <span className="sm:hidden">
                      {domain.label.split(" ")[0]}
                    </span>
                    <span className="px-1.5 py-0.5 text-xs rounded-full bg-slate-200/60 font-medium leading-none group-data-[state=active]:bg-cta/10 group-data-[state=active]:text-cta">
                      {count}
                    </span>
                  </TabsTrigger>
                );
              })}
            </TabsList>
          </div>

          {/* Recherche */}
          <div className="relative w-full lg:w-64 shrink-0">
            <Search
              size={14}
              className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400 z-10"
            />
            <Input
              value={catSearch}
              onChange={(e) => setCatSearch(e.target.value)}
              className="pl-9 pr-8 h-11 bg-slate-50 border-slate-200 rounded-xl text-[13px] focus-visible:border-cta/40 focus-visible:ring-cta/10"
              placeholder="Rechercher une pièce..."
            />
            {catSearch && (
              <button
                type="button"
                onClick={() => setCatSearch("")}
                className="absolute right-2.5 top-1/2 -translate-y-1/2 p-1.5 rounded-full text-slate-400 hover:text-slate-600 hover:bg-slate-200 transition-colors"
                aria-label="Effacer la recherche"
              >
                <X size={14} />
              </button>
            )}
          </div>
        </div>

        {CATALOG_DOMAINS.map((domain) => {
          const inDomain = (cat: CatalogFamily) =>
            domain.familyIds === null || domain.familyIds.includes(cat.mf_id);
          // Une famille absente des résultats peut contenir la gamme recherchée.
          const missing = families.filter(
            (cat) => inDomain(cat) && isIncomplete(cat),
          );
          const partialSearch = searching && missing.length > 0;
          const filtered = searchResults.filter(({ cat }) => inDomain(cat));
          return (
            <TabsContent
              key={domain.label}
              value={domain.label}
              className="mt-0"
            >
              {missing.map((cat) => (
                <div key={cat.mf_id} className="mb-3 text-sm">
                  <button
                    type="button"
                    className="py-2 font-semibold text-cta underline"
                    onClick={() => recover(cat.mf_id)}
                    disabled={current?.state === "pending"}
                  >
                    {current?.state === "pending" &&
                    current.target === cat.mf_id
                      ? "Chargement des gammes…"
                      : `Compléter la famille ${cat.n}`}
                  </button>
                  {current?.state === "finished" &&
                    current.target === cat.mf_id && (
                      <p role="status">
                        {current.updated
                          ? "Liste mise à jour. Le nombre de gammes publiées diffère du total annoncé."
                          : "Impossible de compléter cette famille. Les liens disponibles restent accessibles."}
                      </p>
                    )}
                </div>
              ))}
              {partialSearch && (
                <CatalogueNotice message="Résultats partiels. Certaines gammes n’ont pas pu être chargées." />
              )}
              {filtered.length === 0 ? (
                <div className="py-8 text-center">
                  <Search size={24} className="text-slate-300 mx-auto mb-2" />
                  <div className="text-[13px] text-slate-400">
                    {partialSearch
                      ? "Aucun résultat parmi les gammes chargées"
                      : "Aucune famille trouvée"}
                    {catSearch && <> pour &ldquo;{catSearch}&rdquo;</>}
                  </div>
                </div>
              ) : (
                <>
                  <div className="grid grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-3 sm:gap-4 lg:gap-5">
                    {filtered.map(({ cat, matchedGammes }, i) => {
                      // Domain tabs (≤8 families): show all. "Tout" (19): paginate.
                      const isDomainTab = domain.familyIds !== null;
                      const hiddenClass = isDomainTab
                        ? undefined
                        : !showAllFamilies && i >= 8
                          ? "hidden"
                          : undefined;

                      return (
                        <CatalogFamilyCard
                          key={cat.n}
                          cat={cat}
                          searching={searching}
                          matchedGammes={matchedGammes}
                          index={i}
                          isOpen={expandedCats.has(cat.n)}
                          onToggle={toggleCat}
                          className={hiddenClass}
                        />
                      );
                    })}
                  </div>
                  {domain.familyIds === null &&
                    !showAllFamilies &&
                    filtered.length > 8 && (
                      <div className="flex justify-center mt-5">
                        <button
                          type="button"
                          onClick={() => setShowAllFamilies(true)}
                          className="px-6 py-3 rounded-full border border-slate-200 bg-white text-slate-700 text-sm font-semibold shadow-sm hover:bg-slate-50 hover:border-slate-300 transition-colors tracking-[-0.03em]"
                        >
                          Voir les {filtered.length - 8} familles restantes
                        </button>
                      </div>
                    )}
                </>
              )}
            </TabsContent>
          );
        })}
      </Tabs>
    </Section>
  );
}
