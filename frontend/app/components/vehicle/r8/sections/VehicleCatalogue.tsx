import {
  ArrowRight,
  ChevronRight,
  CircleDot,
  Filter,
  Gauge,
  Search,
  Stethoscope,
  X,
} from "lucide-react";
import { useState, useRef, type ReactNode } from "react";
import {
  type CatalogFamily,
  type CatalogGamme,
  type VehicleData,
} from "../r8.types";

import { VehicleName } from "./HeroSection";
const themes = [
  {
    label: "Filtres",
    order: [
      "filtre-a-huile",
      "filtre-a-carburant",
      "filtre-a-air",
      "filtre-d-habitacle",
    ],
    task: "Révision et filtres",
    icon: Filter,
  },
  {
    label: "Distribution",
    order: [
      "courroie-de-distribution",
      "kit-de-distribution",
      "courroie-d-accessoire",
    ],
    task: "Distribution",
    icon: Gauge,
  },
  {
    label: "Freinage",
    order: ["plaquette-de-frein", "disque-de-frein", "capteur-abs"],
    task: "Freinage",
    icon: CircleDot,
  },
];

/** Liste d'une famille : deux colonnes serrées sur téléphone, une ensuite. */
const FAMILY_LINKS =
  "grid grid-cols-2 gap-x-3 md:grid-cols-1 [&>a]:px-1 md:[&>a]:px-2 [&>a]:min-w-0";

function clean(value: string) {
  return value
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, " ")
    .trim()
    .replace(/\b(gasoil|gazole)\b/g, "carburant");
}

function destination(v: VehicleData, g: CatalogGamme) {
  return `/pieces/${g.pg_alias}-${g.pg_id}/${v.marque_alias}-${v.marque_id}/${v.modele_alias}-${v.modele_id}/${v.type_alias}-${v.type_id}.html`;
}

function PartImage({
  file,
  folder = "gammes-produits/catalogue",
  fallback,
}: {
  file?: string;
  folder?: "gammes-produits/catalogue" | "familles-produits";
  fallback: ReactNode;
}) {
  const [failed, setFailed] = useState("");
  return file &&
    file !== failed &&
    /^[a-z0-9_-]+\.(webp|png|jpe?g)$/i.test(file) ? (
    <img
      className="object-contain w-20 h-14 shrink-0"
      width={80}
      height={56}
      alt=""
      loading="lazy"
      src={`/img/uploads/articles/${folder}/${file}`}
      onError={() => setFailed(file)}
    />
  ) : (
    fallback
  );
}
export function VehicleCatalogue({
  vehicle,
  families,
}: {
  vehicle: VehicleData;
  families: CatalogFamily[];
}) {
  const [query, setQuery] = useState("");
  const [task, setTask] = useState<string>();
  // Familles dont les gammes au-delà des premières sont dépliées.
  const [opened, setOpened] = useState<number[]>([]);
  const field = useRef<HTMLInputElement>(null);
  const categories = families
    .map((f) => {
      const items = [
        ...new Map(f.gammes.map((g) => [destination(vehicle, g), g])).entries(),
      ];
      return {
        ...f,
        items,
        first: items.filter(([, g]) => g.shown !== false),
        rest: items.filter(([, g]) => g.shown === false),
      };
    })
    .filter((f) => f.items.length);
  const all = Array.from(new Map(categories.flatMap((f) => f.items)));
  const foldable = categories.filter((f) => f.rest.length);
  const expanded = foldable.every((f) => opened.includes(f.mf_id));
  // Une gamme à l'offre inconnue n'a de lien qu'une fois sa famille dépliée,
  // comme sur la page d'avant : elle reste trouvable sans lien ajouté au HTML.
  const linkable = ([, g]: [string, CatalogGamme]) =>
    g.shown !== false || g.hasOffer === true;
  const words = clean(query);
  const matches = words
    ? all.filter(([, g]) => {
        const label = clean(g.pg_name + " " + g.pg_alias);
        return words.split(" ").every((word) => label.includes(word));
      })
    : [];
  const groups = themes
    .map((t) => ({
      ...t,
      items: t.order.flatMap((alias) =>
        all.filter((item) => item[1].pg_alias === alias && linkable(item)),
      ),
    }))
    .filter((t) => t.items.length);
  const current = groups.find((g) => g.task === task) ?? groups[0];
  function clear() {
    setQuery("");
    field.current?.focus();
  }
  const links = (items: typeof all) =>
    items.map(([url, g]) => (
      <a
        key={url}
        className="flex items-center justify-between gap-2 min-h-11 border-t border-slate-200 pl-2 pr-14 md:pr-2 text-sm font-medium text-blue-900 hover:underline hover:bg-blue-50 focus-visible:ring-2"
        href={url}
      >
        {g.pg_name}
        <ChevronRight size={16} className="shrink-0" aria-hidden />
      </a>
    ));
  return (
    <>
      <section className="bg-[#e8eef6] border border-slate-200 rounded-b-2xl max-w-[1120px] mx-auto">
        <div className="px-3 md:px-9 mx-auto py-2 md:py-4">
          <form
            role="search"
            onSubmit={(e) => {
              e.preventDefault();
              if (matches.length === 1) window.location.assign(matches[0][0]);
              else
                document
                  .querySelector<HTMLAnchorElement>("#r8-results a")
                  ?.focus();
            }}
          >
            <label
              htmlFor="r8-search"
              className="block font-bold text-sm md:text-lg text-slate-900"
            >
              Quelle pièce cherchez-vous ?
            </label>
            <div className="flex items-center gap-2 mt-1 md:mt-2 focus-within:ring-2 focus-within:ring-blue-700">
              <input
                ref={field}
                id="r8-search"
                value={query}
                onChange={(e) => setQuery(e.target.value)}
                onKeyDown={(e) => {
                  if (e.key === "Escape") clear();
                }}
                placeholder="Filtre à huile, capteur ABS…"
                className="min-w-0 flex-1 bg-white border border-slate-400 px-3 py-2.5 md:py-3 rounded-lg text-base"
                aria-controls="r8-results"
              />
              {query && (
                <button
                  type="button"
                  aria-label="Effacer"
                  onClick={clear}
                  className="p-3"
                >
                  <X size={20} />
                </button>
              )}
              <button
                type="submit"
                className="inline-flex items-center justify-center gap-2 p-3 md:px-5 rounded-lg text-black bg-orange-400 hover:bg-orange-300"
                aria-label="Rechercher"
              >
                <Search size={21} />
                <span className="hidden md:inline font-bold">Rechercher</span>
              </button>
            </div>
          </form>
          <p role="status" className="text-sm mt-2">
            {!all.length
              ? "Catalogue indisponible pour ce véhicule."
              : query.trim()
                ? matches.length
                  ? matches.length +
                    (matches.length === 1 ? " résultat" : " résultats")
                  : "Aucune gamme trouvée. Essayez un autre nom."
                : ""}
          </p>
          <div
            id="r8-results"
            className="grid md:grid-cols-2 bg-white rounded-lg"
          >
            {links(matches)}
          </div>
          <div className="flex items-center flex-wrap gap-x-3 text-sm">
            {["Filtre à huile", "Capteur ABS", "Distribution"]
              .filter((x) =>
                all.some(([, g]) => clean(g.pg_name).includes(clean(x))),
              )
              .map((x) => (
                <button
                  key={x}
                  className="underline text-blue-900 min-h-11"
                  type="button"
                  onClick={() => {
                    setQuery(x);
                    field.current?.focus();
                  }}
                >
                  {x}
                </button>
              ))}
            <a
              href="#catalogue"
              className="md:ml-auto inline-flex items-center gap-2 min-h-11 text-blue-900 font-bold"
            >
              Tout le catalogue <ArrowRight size={16} aria-hidden />
            </a>
          </div>
        </div>
      </section>
      <div className="max-w-[1120px] mx-auto py-5 space-y-6 text-slate-900">
        {groups.length > 0 && (
          <section>
            <h2 className="font-bold text-xl md:text-2xl mb-3">
              Pièces pour votre <VehicleName name={vehicle.modele_name} />
            </h2>
            <div className="grid gap-4 md:grid-cols-3">
              {groups.map(({ label, icon: Icon, items }) => (
                <div
                  key={label}
                  className="bg-white border border-slate-200 rounded-2xl shadow-sm px-3 md:px-5 pb-3"
                >
                  <h3 className="flex gap-3 items-center py-3 text-lg font-bold text-blue-950">
                    <PartImage
                      file={items[0][1].pg_img}
                      fallback={
                        <Icon
                          size={32}
                          className="text-orange-700"
                          aria-hidden
                        />
                      }
                    />
                    {label}
                  </h3>
                  {links(items)}
                </div>
              ))}
            </div>
          </section>
        )}
        <section
          id="r8-diagnostic"
          className="flex flex-wrap items-center justify-between gap-4 bg-blue-950 text-white p-5 rounded-2xl"
        >
          <div>
            <p className="uppercase tracking-widest text-xs font-bold text-blue-100">
              Diagnostic
            </p>
            <h2 className="font-bold text-xl flex gap-3 items-center">
              <Stethoscope className="shrink-0" aria-hidden />
              Comprendre un symptôme
            </h2>
            <p className="text-sm text-blue-100">
              Un bruit, un voyant ou une vibration ? Décrivez ce que vous
              observez avant de choisir une pièce.
            </p>
          </div>
          <a
            href="/diagnostic-auto"
            className="bg-orange-400 text-black rounded-xl px-4 py-3 font-bold"
          >
            Lancer le diagnostic
          </a>
        </section>
        {current && (
          <section
            id="r8-maintenance"
            className="grid md:grid-cols-2 gap-5 rounded-2xl border bg-white p-5"
          >
            <div>
              <h2 className="font-bold text-xl">Préparer mon entretien</h2>
              <p className="my-2 text-slate-600">
                Choisissez une intervention pour retrouver les pièces proposées
                pour votre véhicule.
              </p>
              <label className="font-semibold text-sm">
                Intervention
                <select
                  className="mt-2 block rounded-xl p-3 w-full border border-slate-400 bg-white"
                  value={current.task}
                  aria-controls="r8-task"
                  onChange={(e) => setTask(e.target.value)}
                >
                  {groups.map((g) => (
                    <option key={g.task}>{g.task}</option>
                  ))}
                </select>
              </label>
            </div>
            <div id="r8-task" aria-live="polite">
              {links(current.items)}
            </div>
          </section>
        )}
        <section id="catalogue" className="scroll-mt-28">
          <div className="flex flex-wrap items-center justify-between gap-x-3 mb-3">
            <h2 className="font-bold text-2xl">Catalogue complet</h2>
            <span>
              {categories.length} familles · {all.length} gammes
            </span>
            {foldable.length > 0 && (
              <button
                type="button"
                className="text-blue-900 font-bold underline min-h-11"
                onClick={() =>
                  setOpened(expanded ? [] : foldable.map((f) => f.mf_id))
                }
              >
                {expanded ? "Tout replier" : "Tout déplier"}
              </button>
            )}
          </div>
          {!all.length && <p>Catalogue indisponible pour ce véhicule.</p>}
          <div className="grid items-start md:grid-cols-2 lg:grid-cols-3 gap-3">
            {categories.map((f) => (
              <div
                key={f.mf_id}
                data-family={f.mf_id}
                className="rounded-xl border bg-white px-3 pb-2"
              >
                <h3 className="flex items-center gap-3 min-h-14 py-2 text-base font-semibold text-blue-950">
                  <PartImage
                    file={f.mf_pic}
                    folder="familles-produits"
                    fallback={null}
                  />
                  {f.mf_name} ({f.items.length})
                </h3>
                <div className={FAMILY_LINKS}>{links(f.first)}</div>
                {f.rest.length > 0 && (
                  <details
                    open={opened.includes(f.mf_id)}
                    onToggle={(e) => {
                      const isOpen = e.currentTarget.open;
                      setOpened((ids) =>
                        isOpen === ids.includes(f.mf_id)
                          ? ids
                          : isOpen
                            ? [...ids, f.mf_id]
                            : ids.filter((id) => id !== f.mf_id),
                      );
                    }}
                  >
                    <summary className="flex items-center min-h-11 border-t border-slate-200 pl-2 cursor-pointer text-sm font-bold text-blue-900 underline">
                      {opened.includes(f.mf_id)
                        ? "Voir moins"
                        : `+${f.rest.length} ${f.rest.length > 1 ? "pièces" : "pièce"}`}
                    </summary>
                    <div className={FAMILY_LINKS}>
                      {links(
                        opened.includes(f.mf_id)
                          ? f.rest
                          : f.rest.filter(linkable),
                      )}
                    </div>
                  </details>
                )}
              </div>
            ))}
          </div>
          <a
            className="inline-flex py-4 underline text-blue-900"
            href="#r8-search"
          >
            Retour à la recherche
          </a>
        </section>
      </div>
    </>
  );
}
