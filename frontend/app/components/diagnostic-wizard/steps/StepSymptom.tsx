/**
 * StepSymptom — Step 2: System scope + symptom picker
 *
 * Systems loaded dynamically from API.
 * Error handling with retry on fetch failures.
 */
import {
  AlertTriangle,
  CheckCircle2,
  Cog,
  RefreshCw,
  Search,
  X,
} from "lucide-react";
import { useState, useEffect, useCallback, useId, useRef } from "react";
import { z } from "zod";
import { Badge } from "~/components/ui/badge";
import { Button } from "~/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "~/components/ui/card";
import { Input } from "~/components/ui/input";
import { Label } from "~/components/ui/label";
import { matchSymptomText, type SymptomTextMatch } from "../symptom-text-match";
import {
  type WizardState,
  type WizardAction,
  type SymptomOption,
} from "../types";

interface SystemOption {
  slug: string;
  label: string;
  description: string;
}

interface Props {
  state: WizardState;
  dispatch: React.Dispatch<WizardAction>;
  onAvailabilityChange?: (ready: boolean) => void;
  /** Words of an entry link: searched once, as if the visitor had typed them. */
  initialText?: string;
  /** The link has been read, or the visitor chose a system without it. */
  onInitialTextUsed?: () => void;
}

const OptionSchema = z.object({
  slug: z.string().trim().min(1),
  label: z.string().trim().min(1),
  description: z
    .string()
    .nullable()
    .transform((value) => value ?? ""),
});
const SystemsResponseSchema = z.object({
  success: z.literal(true),
  systems: z
    .array(OptionSchema)
    .min(1)
    .refine(
      (items) => new Set(items.map((item) => item.slug)).size === items.length,
    ),
});
const SymptomsResponseSchema = z.object({
  success: z.literal(true),
  symptoms: z
    .array(
      OptionSchema.extend({
        urgency: z.enum(["critique", "haute", "moyenne", "basse"]),
      }),
    )
    .refine(
      (items) => new Set(items.map((item) => item.slug)).size === items.length,
    ),
});

const CategoriesResponseSchema = z.object({
  entity_data: z.object({
    clusters: z.array(
      z.object({
        id: z.string().trim().min(1),
        label: z.string(),
        description: z
          .string()
          .nullish()
          .transform((value) => value ?? ""),
      }),
    ),
  }),
});

type Categories = { slug: string; label: string; description: string }[];

/** Outcome of the free-text entry; the typed words are never stored here. */
type TextSearch =
  | { status: "idle" }
  | { status: "loading" }
  | { status: "unavailable" }
  | { status: "done"; match: Exclude<SymptomTextMatch, { kind: "empty" }> };

/** What the step says about a free-text entry, and in which tone. */
function describeTextSearch(
  search: TextSearch,
  systemLabel: (slug: string) => string,
): { tone: string; text: string } | null {
  if (search.status === "idle") return null;
  if (search.status === "loading")
    return {
      tone: "border-gray-200 bg-gray-50 text-gray-600",
      text: "Recherche du système…",
    };
  if (search.status === "unavailable")
    return {
      tone: "border-red-200 bg-red-50 text-red-700",
      text: "La recherche par description est indisponible pour le moment. Vous pouvez choisir le système dans la liste ci-dessous.",
    };
  const { match } = search;
  if (match.kind === "none")
    return {
      tone: "border-gray-200 bg-gray-50 text-gray-700",
      text: "Aucun système ne correspond à ces mots. Choisissez le système concerné dans la liste ci-dessous.",
    };
  if (match.kind === "single")
    return {
      tone: "border-blue-200 bg-blue-50 text-blue-900",
      text: `Système proposé d’après votre description : ${systemLabel(match.system)}. Vérifiez-le ou choisissez-en un autre ci-dessous, puis sélectionnez vos symptômes.`,
    };
  return {
    tone: "border-amber-200 bg-amber-50 text-amber-900",
    text: match.negated
      ? "Votre description contient une négation : aucun système n’est ouvert automatiquement. Choisissez celui qui vous concerne."
      : "Plusieurs systèmes peuvent correspondre à ces mots. Choisissez celui qui vous concerne.",
  };
}

const URGENCY_COLORS: Record<string, string> = {
  critique: "bg-red-100 text-red-800 border-red-300",
  haute: "bg-red-100 text-red-700 border-red-200",
  moyenne: "bg-amber-100 text-amber-700 border-amber-200",
  basse: "bg-green-100 text-green-700 border-green-200",
};

const URGENCY_LABELS: Record<string, string> = {
  critique: "Urgence critique",
  haute: "Urgence haute",
  moyenne: "Urgence moyenne",
  basse: "Urgence basse",
};

export function StepSymptom({
  state,
  dispatch,
  onAvailabilityChange,
  initialText,
  onInitialTextUsed,
}: Props) {
  const [systems, setSystems] = useState<SystemOption[]>([]);
  const [loadingSystems, setLoadingSystems] = useState(true);
  const [systemsError, setSystemsError] = useState(false);

  const [symptoms, setSymptoms] = useState<SymptomOption[]>([]);
  const [loadingSymptoms, setLoadingSymptoms] = useState(true);
  const [symptomsError, setSymptomsError] = useState(false);

  const [symptomsSystem, setSymptomsSystem] = useState<string | null>(null);
  const [scopeUnmatched, setScopeUnmatched] = useState(false);
  const systemsRequest = useRef<AbortController | null>(null);
  const symptomsRequest = useRef<AbortController | null>(null);

  // Free-text entry: the words stay in this component. They are matched in
  // the browser against the validated vocabulary and are sent nowhere.
  const freeTextId = useId();
  const [freeText, setFreeText] = useState(initialText ?? "");
  const [textSearch, setTextSearch] = useState<TextSearch>({ status: "idle" });
  const vocabularyRequest = useRef<AbortController | null>(null);
  // Vocabulary read so far: a retry only asks for what is still missing.
  const vocabulary = useRef<{
    categories: Categories | null;
    symptomsBySystem: Record<string, SymptomOption[]>;
  }>({ categories: null, symptomsBySystem: {} });

  const fetchSystems = useCallback(async () => {
    systemsRequest.current?.abort();
    const controller = new AbortController();
    systemsRequest.current = controller;
    setLoadingSystems(true);
    setSystemsError(false);
    setSystems([]);
    try {
      const res = await fetch("/api/diagnostic-engine/systems", {
        signal: controller.signal,
      });
      if (!res.ok) throw new Error("Systems unavailable");
      const data = SystemsResponseSchema.parse(await res.json());
      if (controller.signal.aborted) return;
      if (data.systems.length === 0) throw new Error("No system offered");
      setSystems(data.systems);
      // A requested system the engine does not offer is cleared, never
      // replaced by another one: the visitor chooses.
      if (
        state.systemScope &&
        !data.systems.some((item) => item.slug === state.systemScope)
      ) {
        setScopeUnmatched(true);
        dispatch({ type: "SET_SYSTEM", payload: "" });
      }
    } catch {
      if (!controller.signal.aborted) setSystemsError(true);
    } finally {
      if (!controller.signal.aborted) setLoadingSystems(false);
    }
  }, [state.systemScope, dispatch]);

  const scopeOffered = systems.some((s) => s.slug === state.systemScope);

  const fetchSymptoms = useCallback(async () => {
    symptomsRequest.current?.abort();
    setSymptomsError(false);
    setSymptoms([]);
    setSymptomsSystem(null);
    // Symptoms are only read for a system the engine offers.
    if (!scopeOffered) {
      setLoadingSymptoms(false);
      return;
    }
    const controller = new AbortController();
    symptomsRequest.current = controller;
    setLoadingSymptoms(true);
    try {
      const res = await fetch(
        `/api/diagnostic-engine/symptoms?system=${encodeURIComponent(state.systemScope)}`,
        { signal: controller.signal },
      );
      if (!res.ok) throw new Error("Symptoms unavailable");
      const data = SymptomsResponseSchema.parse(await res.json());
      if (controller.signal.aborted) return;
      setSymptoms(data.symptoms);
      setSymptomsSystem(state.systemScope);
    } catch {
      if (!controller.signal.aborted) setSymptomsError(true);
    } finally {
      if (!controller.signal.aborted) setLoadingSymptoms(false);
    }
  }, [state.systemScope, scopeOffered]);

  useEffect(() => {
    void fetchSystems();
    return () => systemsRequest.current?.abort();
  }, []); // eslint-disable-line react-hooks/exhaustive-deps

  useEffect(() => {
    void fetchSymptoms();
    return () => symptomsRequest.current?.abort();
  }, [fetchSymptoms]);

  useEffect(() => () => vocabularyRequest.current?.abort(), []);

  // Read when a search ends: the visitor may have picked a system meanwhile.
  const openSystem = useRef(state.systemScope);
  useEffect(() => {
    openSystem.current = state.systemScope;
  }, [state.systemScope]);

  // The system the last search opened, until the visitor answers it. Words
  // typed next that no longer name it alone close it again: the message and
  // the open system never disagree.
  const proposal = useRef<string | null>(null);
  useEffect(() => {
    if (state.symptomSlugs.length > 0) proposal.current = null;
  }, [state.symptomSlugs]);

  const selectSystem = (slug: string) => {
    if (initialText) onInitialTextUsed?.();
    if (slug === openSystem.current) return;
    dispatch({ type: "SET_SYSTEM", payload: slug });
    dispatch({ type: "SET_SYMPTOMS", payload: [] });
    setScopeUnmatched(false);
  };

  // The whole validated vocabulary is read before matching: a partial read
  // is reported as unavailable, never answered as « no match ».
  const searchByText = async () => {
    vocabularyRequest.current?.abort();
    if (!freeText.trim()) {
      setTextSearch({ status: "idle" });
      return;
    }
    if (systems.length === 0) {
      setTextSearch({ status: "unavailable" });
      return;
    }
    const controller = new AbortController();
    vocabularyRequest.current = controller;
    setTextSearch({ status: "loading" });
    const read = async (url: string) => {
      const res = await fetch(url, { signal: controller.signal });
      if (!res.ok) throw new Error("Vocabulary unavailable");
      return res.json() as Promise<unknown>;
    };
    const known = vocabulary.current;
    try {
      await Promise.all([
        known.categories ??
          read("/api/diagnostic-engine/vocab-clusters").then((data) => {
            known.categories = CategoriesResponseSchema.parse(
              data,
            ).entity_data.clusters.map(({ id, ...rest }) => ({
              slug: id,
              ...rest,
            }));
          }),
        ...systems
          .filter((system) => !known.symptomsBySystem[system.slug])
          .map((system) =>
            read(
              `/api/diagnostic-engine/symptoms?system=${encodeURIComponent(system.slug)}`,
            ).then((data) => {
              known.symptomsBySystem[system.slug] =
                SymptomsResponseSchema.parse(data).symptoms;
            }),
          ),
      ]);
    } catch {
      if (!controller.signal.aborted) setTextSearch({ status: "unavailable" });
      return;
    }
    if (controller.signal.aborted) return;
    const match = matchSymptomText(freeText, {
      systems,
      symptomsBySystem: known.symptomsBySystem,
      categories: known.categories ?? [],
    });
    if (initialText) onInitialTextUsed?.();
    if (match.kind === "empty") {
      setTextSearch({ status: "idle" });
      return;
    }
    setTextSearch({ status: "done", match });
    // A single match opens its system. No symptom is ever ticked from the
    // typed words: the visitor answers the questionnaire.
    if (match.kind === "single") {
      if (match.system !== openSystem.current) proposal.current = match.system;
      selectSystem(match.system);
    } else if (proposal.current && proposal.current === openSystem.current) {
      proposal.current = null;
      dispatch({ type: "SET_SYSTEM", payload: "" });
    }
  };
  // A system picked in a list is the visitor's own choice.
  const chooseSystem = (slug: string) => {
    proposal.current = null;
    selectSystem(slug);
  };
  // An entry link is searched once the systems are read. Unreadable systems
  // or vocabulary leave it pending: the next opening of the step tries again.
  const linkSearched = useRef(false);
  useEffect(() => {
    if (!initialText || linkSearched.current || loadingSystems) return;
    linkSearched.current = true;
    void searchByText();
  }, [loadingSystems]); // eslint-disable-line react-hooks/exhaustive-deps

  const systemLabel = (slug: string) =>
    systems.find((system) => system.slug === slug)?.label ?? slug;
  const textFeedback = describeTextSearch(textSearch, systemLabel);

  useEffect(() => {
    onAvailabilityChange?.(
      !loadingSystems &&
        !systemsError &&
        scopeOffered &&
        !loadingSymptoms &&
        !symptomsError &&
        symptomsSystem === state.systemScope &&
        symptoms.length > 0 &&
        state.symptomSlugs.every((slug) =>
          symptoms.some((item) => item.slug === slug),
        ),
    );
  }, [
    loadingSystems,
    systemsError,
    scopeOffered,
    loadingSymptoms,
    symptomsError,
    symptomsSystem,
    symptoms,
    state.systemScope,
    state.symptomSlugs,
    onAvailabilityChange,
  ]);

  useEffect(() => () => onAvailabilityChange?.(false), [onAvailabilityChange]);

  const isSelected = (slug: string) => state.symptomSlugs.includes(slug);
  const primarySymptom = state.symptomSlugs[0];
  const activeSystem = systems.find((s) => s.slug === state.systemScope);

  return (
    <div className="space-y-6">
      <div className="text-center space-y-2">
        <h2 className="text-xl font-semibold text-gray-900">
          Décrivez le problème
        </h2>
        <p className="text-sm text-gray-500">
          Choisissez le système concerné, puis sélectionnez vos symptômes.
        </p>
      </div>

      {/* Free-text entry: finds the system, never the cause */}
      <form
        role="search"
        aria-label="Trouver le système à partir d’une description"
        className="space-y-2"
        onSubmit={(event) => {
          event.preventDefault();
          void searchByText();
        }}
      >
        <Label htmlFor={freeTextId}>
          Votre problème, avec vos mots (facultatif)
        </Label>
        <div className="flex flex-col sm:flex-row gap-2">
          <Input
            id={freeTextId}
            type="search"
            value={freeText}
            onChange={(event) => setFreeText(event.target.value)}
            maxLength={120}
            autoComplete="off"
            enterKeyHint="search"
            placeholder="Ex. : bruit au freinage"
            className="sm:flex-1"
          />
          <Button
            type="submit"
            variant="outline"
            disabled={textSearch.status === "loading"}
            className="h-11 gap-2"
          >
            <Search className="w-4 h-4" aria-hidden />
            Trouver le système
          </Button>
        </div>
        {/* Announcements only: the buttons stay outside the live region */}
        <div role="status" className="text-sm">
          {textFeedback && (
            <p className={`rounded-lg border p-3 ${textFeedback.tone}`}>
              {textFeedback.text}
            </p>
          )}
        </div>
        {textSearch.status === "unavailable" && (
          <Button
            type="submit"
            variant="outline"
            size="sm"
            className="min-h-[44px] gap-1.5"
          >
            <RefreshCw className="w-4 h-4" aria-hidden />
            Réessayer la recherche
          </Button>
        )}
        {textSearch.status === "done" &&
          textSearch.match.kind === "choices" && (
            <div
              role="group"
              aria-label="Systèmes évoqués par votre description"
              className="flex flex-wrap gap-2"
            >
              {textSearch.match.systems.map((slug) => (
                <Button
                  key={slug}
                  type="button"
                  variant="outline"
                  size="sm"
                  aria-pressed={state.systemScope === slug}
                  onClick={() => chooseSystem(slug)}
                  className="min-h-[44px]"
                >
                  {systemLabel(slug)}
                </Button>
              ))}
            </div>
          )}
      </form>

      {scopeUnmatched && (
        <p
          className="rounded-lg border border-amber-200 bg-amber-50 p-3 text-sm text-amber-900"
          role="status"
        >
          Le système demandé ne correspond pas à un seul système de l’outil :
          choisissez celui qui concerne votre problème.
        </p>
      )}

      {/* System selector */}
      {loadingSystems ? (
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
          {[1, 2].map((i) => (
            <div
              key={i}
              className="h-20 bg-gray-100 rounded-lg animate-pulse"
            />
          ))}
        </div>
      ) : systemsError ? (
        <div className="rounded-lg border border-red-200 bg-red-50 p-4 text-center space-y-2">
          <p className="text-sm text-red-700">
            Impossible de charger les systèmes disponibles.
          </p>
          <Button
            variant="outline"
            size="sm"
            onClick={fetchSystems}
            className="gap-1.5"
          >
            <RefreshCw className="w-3.5 h-3.5" />
            Réessayer
          </Button>
        </div>
      ) : (
        <div
          className="grid grid-cols-1 sm:grid-cols-2 gap-3"
          role="radiogroup"
          aria-label="Système mécanique"
        >
          {systems.map((sys) => {
            const active = state.systemScope === sys.slug;
            return (
              <button
                key={sys.slug}
                type="button"
                role="radio"
                aria-checked={active}
                onClick={() => chooseSystem(sys.slug)}
                className={`flex items-start gap-3 p-4 rounded-lg border text-left transition-all min-h-[56px] ${
                  active
                    ? "border-blue-500 bg-blue-50 ring-1 ring-blue-200"
                    : "border-gray-200 hover:border-gray-300 hover:bg-gray-50"
                }`}
              >
                <Cog
                  className={`w-5 h-5 mt-0.5 shrink-0 ${
                    active ? "text-blue-600" : "text-gray-400"
                  }`}
                />
                <span>
                  <span
                    className={`font-medium text-sm ${
                      active ? "text-blue-900 font-semibold" : "text-gray-900"
                    }`}
                  >
                    {sys.label}
                  </span>
                  <span className="block text-xs text-gray-500 mt-0.5">
                    {sys.description}
                  </span>
                </span>
              </button>
            );
          })}
        </div>
      )}

      {/* Selected symptoms summary */}
      {state.symptomSlugs.length > 0 && (
        <div className="flex flex-wrap gap-2">
          {state.symptomSlugs.map((slug, i) => {
            const symptom = symptoms.find((s) => s.slug === slug);
            return (
              <Badge
                key={slug}
                variant="outline"
                className={`gap-1.5 py-1.5 px-3 text-sm ${
                  i === 0
                    ? "bg-blue-50 border-blue-300 text-blue-700"
                    : "bg-gray-50 border-gray-300 text-blue-900"
                }`}
              >
                {i === 0 && <CheckCircle2 className="w-3.5 h-3.5" />}
                {symptom?.label || slug}
                <button
                  type="button"
                  aria-label={`Retirer ${symptom?.label || slug}`}
                  onClick={() =>
                    dispatch({ type: "REMOVE_SYMPTOM", payload: slug })
                  }
                  className="ml-1 hover:text-red-500 min-w-[24px] min-h-[24px] flex items-center justify-center"
                >
                  <X className="w-3 h-3" />
                </button>
              </Badge>
            );
          })}
        </div>
      )}

      {/* Symptom picker */}
      <Card>
        <CardHeader className="pb-3">
          <CardTitle className="text-base flex items-center gap-2">
            <Cog className="w-5 h-5 text-blue-600" />
            {activeSystem?.label || "Système à choisir"} — Symptômes
          </CardTitle>
        </CardHeader>
        <CardContent>
          {systemsError || (!loadingSystems && !scopeOffered) ? (
            <p className="text-sm text-gray-500 text-center py-4">
              Choisissez d’abord le système concerné ci-dessus.
            </p>
          ) : loadingSymptoms ||
            (!symptomsError && symptomsSystem !== state.systemScope) ? (
            <div className="space-y-3">
              {[1, 2, 3].map((i) => (
                <div
                  key={i}
                  className="h-20 bg-gray-100 rounded-lg animate-pulse"
                />
              ))}
            </div>
          ) : symptomsError ? (
            <div className="rounded-lg border border-red-200 bg-red-50 p-4 text-center space-y-2">
              <p className="text-sm text-red-700">
                Impossible de charger les symptômes pour ce système.
              </p>
              <Button
                variant="outline"
                size="sm"
                onClick={fetchSymptoms}
                className="gap-1.5"
              >
                <RefreshCw className="w-3.5 h-3.5" />
                Réessayer
              </Button>
            </div>
          ) : symptoms.length === 0 ? (
            <p className="text-sm text-gray-500 text-center py-4">
              Aucun symptôme disponible pour ce système.
            </p>
          ) : (
            <div
              className="space-y-2"
              role="group"
              aria-label="Symptômes disponibles"
            >
              {symptoms.map((symptom) => {
                const selected = isSelected(symptom.slug);
                const isPrimary = primarySymptom === symptom.slug;

                return (
                  <button
                    key={symptom.slug}
                    type="button"
                    role="checkbox"
                    aria-checked={selected}
                    aria-label={`${symptom.label} — ${URGENCY_LABELS[symptom.urgency] || symptom.urgency}`}
                    onClick={() => {
                      if (selected) {
                        dispatch({
                          type: "REMOVE_SYMPTOM",
                          payload: symptom.slug,
                        });
                      } else {
                        dispatch({
                          type: "ADD_SYMPTOM",
                          payload: symptom.slug,
                        });
                      }
                    }}
                    className={`w-full flex items-start gap-3 p-4 rounded-lg border text-left transition-all min-h-[56px] ${
                      selected
                        ? isPrimary
                          ? "border-blue-500 bg-blue-50 ring-1 ring-blue-200"
                          : "border-blue-300 bg-blue-50/50"
                        : "border-gray-200 hover:border-gray-300 hover:bg-gray-50"
                    }`}
                  >
                    <span
                      className={`mt-0.5 w-5 h-5 rounded-full border-2 flex items-center justify-center shrink-0 ${
                        selected
                          ? "border-blue-500 bg-blue-500"
                          : "border-gray-300"
                      }`}
                    >
                      {selected && (
                        <CheckCircle2 className="w-3 h-3 text-white" />
                      )}
                    </span>

                    <span className="flex-1 min-w-0">
                      <span className="flex items-center gap-2 flex-wrap">
                        <span
                          className={`font-medium text-sm ${
                            selected ? "text-blue-900" : "text-gray-900"
                          }`}
                        >
                          {symptom.label}
                        </span>
                        {isPrimary && (
                          <Badge
                            variant="outline"
                            className="text-[10px] px-1.5 py-0 bg-blue-100 border-blue-200 text-blue-700"
                          >
                            Principal
                          </Badge>
                        )}
                        <Badge
                          variant="outline"
                          className={`text-[10px] px-1.5 py-0 ${
                            URGENCY_COLORS[symptom.urgency] || ""
                          }`}
                        >
                          {(symptom.urgency === "haute" ||
                            symptom.urgency === "critique") && (
                            <AlertTriangle className="w-2.5 h-2.5 mr-0.5" />
                          )}
                          {URGENCY_LABELS[symptom.urgency] || symptom.urgency}
                        </Badge>
                      </span>
                      <span className="block text-xs text-gray-500 mt-1 leading-relaxed">
                        {symptom.description}
                      </span>
                    </span>
                  </button>
                );
              })}
            </div>
          )}
        </CardContent>
      </Card>
    </div>
  );
}
