/**
 * VehicleCarousel — véhicules fréquemment concernés, en cartes compactes.
 * Rendu par le serveur, sans rendu différé : les liens des véhicules sont dans le HTML servi.
 */

import {
  ArrowLeft,
  ArrowRight,
  Car,
  ChevronDown,
  LayoutGrid,
} from "lucide-react";
import { useEffect, useRef, useState } from "react";

export interface CompatibleVehicle {
  type_id: number;
  type_alias: string;
  type_name: string;
  type_power: number;
  type_fuel: string;
  type_body: string;
  period: string;
  modele_id: number;
  modele_alias: string;
  modele_name: string;
  modele_pic: string | null;
  marque_id: number;
  marque_alias: string;
  marque_name: string;
  marque_logo: string | null;
  catalog_url: string;
}

interface VehicleCarouselProps {
  vehicles: CompatibleVehicle[];
  gamme?: string;
  title?: string;
}

const control =
  "inline-flex min-h-11 min-w-11 cursor-pointer items-center justify-center gap-2 rounded-lg border border-neutral-200 bg-white px-3 text-sm font-semibold text-navy hover:bg-neutral-50 focus-visible:ring-2 focus-visible:ring-secondary disabled:cursor-not-allowed disabled:opacity-50";

/**
 * Maquette R3-13 : 2 cartes, puis 3, 4 et 5 à 561, 841 et 1061 px. De 375 à 767 px,
 * un bord de la carte suivante (--peek) montre que la rangée défile.
 */
const cardsPerRow =
  "mt-4 gap-[var(--gap)] [--gap:7px] [--n:2] [--peek:0px] min-[375px]:[--gap:10px] min-[375px]:[--peek:25px] min-[561px]:[--n:3] min-[768px]:[--gap:11px] min-[768px]:[--peek:0px] min-[841px]:[--n:4] min-[1061px]:[--gap:14px] min-[1061px]:[--n:5]";

const VehicleCarousel: React.FC<VehicleCarouselProps> = ({
  vehicles,
  gamme,
  title,
}) => {
  const rail = useRef<HTMLDivElement>(null);
  const [grid, setGrid] = useState(false);
  const [range, setRange] = useState({ first: 1, last: 1, ready: false });
  useEffect(() => {
    const el = rail.current;
    if (!el || grid) return;
    function measure() {
      if (!el?.clientWidth) return;
      const stride =
        (el.children[1] as HTMLElement)?.offsetLeft -
          (el.children[0] as HTMLElement)?.offsetLeft || el.clientWidth;
      const first = Math.round(el.scrollLeft / stride) + 1;
      const end = el.scrollWidth - el.clientWidth - el.scrollLeft < 2;
      const last = end
        ? vehicles.length
        : Math.max(
            first,
            Math.floor((el.scrollLeft + el.clientWidth + 16) / stride),
          );
      setRange({ first, last, ready: true });
    }
    const observer = new ResizeObserver(measure);
    observer.observe(el);
    el.addEventListener("scroll", measure, { passive: true });
    measure();
    return () => {
      observer.disconnect();
      el.removeEventListener("scroll", measure);
    };
  }, [grid, vehicles]);

  function move(delta: number) {
    const el = rail.current;
    if (!el) return;
    const card = el.children[range.first - 1 + delta] as
      | HTMLElement
      | undefined;
    if (card)
      el.scrollTo({
        left: card.offsetLeft,
        behavior: window.matchMedia("(prefers-reduced-motion: reduce)").matches
          ? "instant"
          : "smooth",
      });
  }

  if (!vehicles || vehicles.length === 0) {
    return null;
  }

  // Le nom de la gamme n'est pas recomposé depuis l'alias d'URL : l'alias n'a ni accents
  // ni apostrophes et ne dit pas l'article (du, de la, de l', des). Un titre accordé
  // arrive par `title`.
  const dynamicTitle =
    title ||
    (gamme
      ? "Véhicules fréquemment concernés par le remplacement"
      : "Véhicules compatibles");

  return (
    <section className="my-6 rounded-2xl border border-neutral-100 bg-white p-4 sm:p-6">
      <h2 className="font-heading text-xl font-bold text-navy">
        {dynamicTitle}
      </h2>

      {/* Sous 768 px, la liste ne sert qu'au maillage : elle est repliée derrière ce bouton,
          fermée au chargement. Le <details> ne contient que le bouton et la liste est son
          voisin (peer-open) : dès 768 px elle reste affichée, quel que soit le navigateur. */}
      <details className="group peer md:hidden">
        <summary className="flex min-h-11 cursor-pointer list-none items-center gap-2 text-sm font-semibold text-secondary [&::-webkit-details-marker]:[display:none]">
          Voir les véhicules
          <span className="font-normal text-neutral-600">
            {vehicles.length}{" "}
            {vehicles.length > 1 ? "motorisations" : "motorisation"}
          </span>
          <ChevronDown
            className="ml-auto h-5 w-5 shrink-0 transition-transform group-open:rotate-180 motion-reduce:transition-none"
            aria-hidden="true"
          />
        </summary>
      </details>

      <div className="hidden peer-open:block md:block">
        <div
          ref={rail}
          className={`${cardsPerRow} ${
            grid
              ? "grid grid-cols-[repeat(var(--n),minmax(0,1fr))]"
              : "relative flex snap-x snap-mandatory overflow-x-auto pb-1"
          }`}
        >
          {vehicles.map((vehicle) => (
            <VehicleCard key={vehicle.type_id} vehicle={vehicle} grid={grid} />
          ))}
        </div>
        {range.ready && vehicles.length > 1 && (
          <div className="mt-4 flex flex-wrap items-center gap-3 text-sm text-neutral-700">
            {!grid && (
              <>
                <button
                  type="button"
                  className={control}
                  aria-label="Véhicule précédent"
                  disabled={range.first === 1}
                  onClick={() => move(-1)}
                >
                  <ArrowLeft aria-hidden="true" className="size-4" />
                </button>
                <span className="tabular-nums" aria-live="polite">
                  {range.first}–{range.last} sur {vehicles.length}
                </span>
                <button
                  type="button"
                  className={control}
                  aria-label="Véhicule suivant"
                  disabled={range.last >= vehicles.length}
                  onClick={() => move(1)}
                >
                  <ArrowRight aria-hidden="true" className="size-4" />
                </button>
                <progress
                  aria-hidden="true"
                  value={range.last}
                  max={vehicles.length}
                  className="hidden h-1 flex-1 appearance-none overflow-hidden rounded-full sm:block [&::-moz-progress-bar]:bg-cta [&::-webkit-progress-bar]:bg-navy-50 [&::-webkit-progress-value]:rounded-full [&::-webkit-progress-value]:bg-cta"
                />
              </>
            )}
            <button
              type="button"
              className={`${control} ml-auto`}
              aria-pressed={grid}
              onClick={() => setGrid(!grid)}
            >
              <LayoutGrid aria-hidden="true" className="size-4" />
              {grid ? "Revenir au défilement" : "Tout afficher"}
            </button>
          </div>
        )}
        <p className="mt-3 text-sm text-neutral-600">
          Données de compatibilité constructeur. Vérifiez l'année et la
          motorisation de votre véhicule avant commande.
        </p>
      </div>
    </section>
  );
};

interface VehicleCardProps {
  vehicle: CompatibleVehicle;
  grid: boolean;
}

const VehicleCard: React.FC<VehicleCardProps> = ({ vehicle, grid }) => {
  const [logoError, setLogoError] = useState(false);
  // Une image peut déjà être en échec avant l’hydratation.
  function hideBroken(img: HTMLImageElement | null) {
    if (img?.complete && !img.naturalWidth) setLogoError(true);
  }

  return (
    <a
      href={vehicle.catalog_url}
      className={`block min-w-0 shrink-0 snap-start overflow-hidden rounded-xl border border-neutral-100 bg-white text-center text-navy transition-colors hover:border-secondary focus-visible:ring-2 focus-visible:ring-secondary motion-reduce:transition-none ${grid ? "w-full" : "w-[calc((100%-var(--peek)+var(--gap))/var(--n)-var(--gap))]"}`}
      aria-label={`Voir les pièces pour ${vehicle.marque_name} ${vehicle.modele_name} ${vehicle.type_name}`}
    >
      <span className="flex h-full flex-col">
        <span className="flex-1 px-3 pb-3 pt-4">
          <span className="flex h-12 items-center justify-center">
            {vehicle.marque_logo && !logoError ? (
              <img
                src={vehicle.marque_logo}
                alt=""
                width={64}
                height={48}
                className="h-12 w-16 object-contain"
                onError={() => setLogoError(true)}
                ref={hideBroken}
                loading="lazy"
              />
            ) : (
              <Car aria-hidden="true" className="size-8 text-neutral-400" />
            )}
          </span>
          <span className="mt-2 block text-xs uppercase tracking-wide text-neutral-600">
            {vehicle.marque_name}
          </span>
          <span className="block break-words font-heading font-bold">
            {vehicle.modele_name}
          </span>
          <span className="block text-xs text-neutral-600">
            {vehicle.period}
          </span>
        </span>
        <span className="flex min-h-11 items-center justify-between gap-2 bg-navy-50 px-3 text-left text-sm">
          <span className="min-w-0 break-words">
            {vehicle.type_name}
            {vehicle.type_power ? ` · ${vehicle.type_power} ch` : ""}
          </span>
          <ArrowRight
            aria-hidden="true"
            className="size-4 shrink-0 text-secondary"
          />
        </span>
      </span>
    </a>
  );
};

export default VehicleCarousel;
