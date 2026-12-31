import { ArrowRight } from "lucide-react";
import { useId, useState } from "react";
import { Link } from "react-router";
import { type CompatibleVehicle } from "./VehicleCarousel";

function normalize(value: string) {
  return value
    .toLowerCase()
    .normalize("NFD")
    .replace(/\p{M}/gu, "")
    .replace(/[^a-z0-9]+/g, " ")
    .trim();
}

function label(v: CompatibleVehicle) {
  return [
    v.marque_name,
    v.modele_name,
    v.type_name,
    v.type_fuel,
    v.type_power && v.type_power + " ch",
    v.period,
  ]
    .filter(Boolean)
    .join(" ");
}

const isCatalogueUrl = (url: string) =>
  /^\/pieces\/[a-zA-Z0-9_./-]+\.html$/.test(url) && !url.includes("..");

/**
 * Accès au catalogue de la gamme, ou directement au véhicule quand la saisie
 * désigne une seule motorisation du guide. Sans JavaScript, le lien mène au
 * catalogue complet.
 */
export function CatalogueVehicleChoice({
  catalogue,
  vehicles,
  image,
}: {
  catalogue: string;
  vehicles: CompatibleVehicle[];
  image?: string | null;
}) {
  const id = useId();
  const [query, setQuery] = useState("");
  const [failed, setFailed] = useState(false);
  const options = vehicles.filter((v) => isCatalogueUrl(v.catalog_url));
  const wanted = normalize(query);
  const matches = wanted
    ? options.filter((v) =>
        wanted.split(" ").every((word) => normalize(label(v)).includes(word)),
      )
    : [];
  const selected =
    matches.find((v) => normalize(label(v)) === wanted) ??
    (matches.length === 1 ? matches[0] : undefined);

  return (
    <div className="flex items-center gap-6">
      <div className="min-w-0 flex-1">
        <h2 className="font-heading text-2xl font-bold">
          Quelle pièce pour votre véhicule&nbsp;?
        </h2>
        {options.length > 0 && (
          <>
            <label htmlFor={id} className="mt-2 block text-white/85">
              Recherchez parmi {options.length}{" "}
              {options.length > 1 ? "motorisations" : "motorisation"} du guide
              ou consultez le catalogue complet.
            </label>
            <input
              id={id}
              type="search"
              list={id + "-options"}
              autoComplete="off"
              placeholder="Marque, modèle ou moteur"
              className="mt-4 block min-h-12 w-full rounded-lg bg-white px-4 text-base text-navy placeholder:text-neutral-500 focus-visible:ring-2 focus-visible:ring-cta"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
            />
            <datalist id={id + "-options"}>
              {options.map((v) => (
                <option key={v.type_id} value={label(v)} />
              ))}
            </datalist>
          </>
        )}
        <Link
          to={selected?.catalog_url ?? catalogue}
          className="mt-3 flex min-h-12 items-center justify-center gap-3 rounded-lg bg-cta-light px-5 py-3 text-center font-semibold text-navy no-underline transition-colors hover:bg-cta focus-visible:ring-2 focus-visible:ring-white motion-reduce:transition-none"
        >
          {selected ? "Voir les pièces de ce véhicule" : "Voir le catalogue"}
          <ArrowRight aria-hidden="true" className="size-5" />
        </Link>
        <p role="status" className="mt-2 text-sm text-white/85">
          {selected
            ? label(selected)
            : wanted
              ? matches.length
                ? matches.length + " motorisations correspondent, précisez."
                : "Aucun exemple correspondant dans ce guide."
              : ""}
        </p>
      </div>
      {image && !failed && (
        <div className="hidden w-2/5 shrink-0 rounded-2xl bg-white p-4 md:block">
          <img
            src={image}
            alt=""
            width="400"
            height="240"
            loading="lazy"
            onError={() => setFailed(true)}
            className="h-44 w-full object-contain"
          />
        </div>
      )}
    </div>
  );
}
