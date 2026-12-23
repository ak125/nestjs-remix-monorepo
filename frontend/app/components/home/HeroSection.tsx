import { type VehicleBrand } from "@repo/database-types";
import {
  ArrowDown,
  ArrowUpRight,
  Car,
  Minus,
  Plus,
  Search,
  Stethoscope,
  Wrench,
  X,
} from "lucide-react";
import { type FormEvent, useState } from "react";
import { Link, useNavigate } from "react-router";

import { type CatalogFamily } from "~/components/home/constants";
import { Button } from "~/components/ui/button";
import { Input } from "~/components/ui/input";
import VehicleSelector from "~/components/vehicle/VehicleSelector";
import { useNativeDialog } from "~/hooks/useNativeDialog";

// Véhicule en pièces (direction V9 ordinateur, V10 téléphone, mandat KO).
// L'image est fixe : c'est le plus grand élément du premier écran (LCP), elle ne
// reçoit ni fondu ni déplacement. Seuls les repères s'animent, une seule fois,
// sur transform et opacity, et uniquement sous motion-safe.
const SILHOUETTE_BASE = "/images/home/vehicule-en-pieces";
const SILHOUETTE_WIDTHS = [512, 640, 960, 1280];
const SILHOUETTE_SRCSET = SILHOUETTE_WIDTHS.map(
  (w) => `${SILHOUETTE_BASE}-${w}.webp ${w}w`,
).join(", ");
const SILHOUETTE_SIZES =
  "(min-width: 1280px) 584px, (min-width: 1024px) 45vw, (min-width: 640px) 576px, 60vw";

// Repères : position de la pièce sur l'image (en % de sa largeur et de sa
// hauteur) et identifiant de la gamme. Le nom et le lien viennent du catalogue
// chargé par la page : un repère dont la gamme est absente n'est pas rendu.
const HOTSPOTS = [
  {
    pgId: 259,
    position: "left-[8.7%] top-[56%]",
    delay: "motion-safe:[animation-delay:200ms]",
  },
  {
    pgId: 8,
    position: "left-[23%] top-[42%]",
    delay: "motion-safe:[animation-delay:350ms]",
  },
  {
    pgId: 188,
    position: "left-[49%] top-[58%]",
    delay: "motion-safe:[animation-delay:500ms]",
  },
  {
    pgId: 193,
    position: "left-[65%] top-[52%]",
    delay: "motion-safe:[animation-delay:650ms]",
  },
  {
    pgId: 273,
    position: "left-[79.6%] top-[40%]",
    delay: "motion-safe:[animation-delay:800ms]",
  },
];

interface HeroPart {
  name: string;
  link: string;
  position: string;
  delay: string;
}

function resolveParts(families: CatalogFamily[]): HeroPart[] {
  const parts: HeroPart[] = [];
  for (const spot of HOTSPOTS) {
    const suffix = `-${spot.pgId}.html`;
    for (const family of families) {
      const gamme = (family.searchGammes ?? family.gammes).find((g) =>
        g.link.endsWith(suffix),
      );
      if (gamme) {
        parts.push({
          name: gamme.name,
          link: gamme.link,
          position: spot.position,
          delay: spot.delay,
        });
        break;
      }
    }
  }
  return parts;
}

// Signes les plus courants : chaque lien ouvre l'outil de diagnostic existant.
const SYMPTOMS = [
  { label: "Bruit au freinage", param: "bruit-freinage" },
  { label: "Perte de puissance", param: "perte-puissance" },
  { label: "Voyant moteur", param: "voyant-moteur" },
  { label: "Surchauffe", param: "surchauffe" },
  { label: "Vibrations", param: "vibrations" },
];

const FOCUS_ON_NAVY =
  "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-white focus-visible:ring-offset-2 focus-visible:ring-offset-navy";

export default function HeroSection({
  vehicleBrands,
  families = [],
}: {
  vehicleBrands?: VehicleBrand[];
  families?: CatalogFamily[];
}) {
  const navigate = useNavigate();
  const [vehicleOpen, setVehicleOpen] = useState(false);
  const [mineOpen, setMineOpen] = useState(false);
  const [mineCode, setMineCode] = useState("");
  const { open, close, dialogProps } = useNativeDialog();

  const parts = resolveParts(families);
  const familyCount = families.length;
  const catalogueLabel =
    familyCount > 0
      ? `Explorer les ${familyCount} familles de pièces`
      : "Explorer le catalogue";

  const submitSearch = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    const query = new FormData(event.currentTarget).get("q");
    if (typeof query === "string" && query.trim()) {
      navigate(`/recherche?q=${encodeURIComponent(query.trim())}`);
    }
  };

  const submitMine = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    if (mineCode.length >= 5) {
      navigate(`/search/mine?code=${mineCode.toUpperCase()}`);
    }
  };

  return (
    <>
      <a
        href="#hero-v9"
        className="sr-only focus:not-sr-only focus:absolute focus:left-4 focus:top-4 focus:z-50 focus:rounded-lg focus:bg-white focus:px-4 focus:py-2 focus:text-navy focus:shadow-lg"
      >
        Aller au contenu principal
      </a>

      <section
        id="hero-v9"
        aria-labelledby="hero-titre"
        className="bg-navy text-white"
      >
        <div className="mx-auto grid max-w-7xl gap-4 px-5 pb-6 pt-4 lg:grid-cols-2 lg:grid-rows-[auto_auto_1fr] lg:gap-x-12 lg:px-8 lg:pb-12 lg:pt-8">
          {/* Titre */}
          <div className="order-2 lg:col-start-1 lg:row-start-1 lg:self-end">
            <h1
              id="hero-titre"
              className="font-heading text-2xl font-extrabold leading-tight tracking-tight sm:text-3xl lg:text-5xl"
            >
              Trouvez la pièce compatible{" "}
              <span className="text-cta lg:block">avec votre véhicule</span>
            </h1>
            <p className="mt-2 hidden font-body text-base text-white/80 sm:block lg:mt-3 lg:text-lg">
              Entrez une pièce ou sa référence.
            </p>
          </div>

          {/* Recherche directe par pièce ou référence. Sans JavaScript, le
              formulaire envoie la même adresse en GET. */}
          <form
            method="get"
            action="/recherche"
            role="search"
            onSubmit={submitSearch}
            className="order-3 lg:col-start-1 lg:row-start-2"
          >
            <label htmlFor="hero-recherche" className="sr-only">
              Pièce ou référence
            </label>
            <div className="flex items-center gap-2 rounded-xl bg-white p-1.5 shadow-lg focus-within:ring-2 focus-within:ring-cta">
              <Input
                id="hero-recherche"
                name="q"
                type="search"
                required
                autoComplete="off"
                enterKeyHint="search"
                placeholder="Pièce ou référence"
                className="h-11 flex-1 border-0 bg-transparent text-base text-slate-900 placeholder:text-slate-500 focus-visible:ring-0 focus-visible:ring-offset-0"
              />
              <Button
                type="submit"
                className="h-11 min-w-11 shrink-0 rounded-lg bg-navy px-3 text-base font-semibold text-white hover:bg-navy-light lg:px-5"
              >
                <Search aria-hidden="true" className="size-5" />
                <span className="sr-only lg:not-sr-only">Rechercher</span>
              </Button>
            </div>
          </form>

          {/* Action principale et accès entretien */}
          <nav
            aria-label="Diagnostic et entretien"
            className="order-5 grid grid-cols-2 gap-3 lg:col-start-1 lg:row-start-3 lg:self-start"
          >
            <Link
              to="/diagnostic-auto"
              className={`inline-flex min-h-12 items-center justify-center gap-2 rounded-xl bg-cta px-4 text-base font-semibold text-black hover:bg-cta-hover lg:px-5 ${FOCUS_ON_NAVY}`}
            >
              <Stethoscope aria-hidden="true" className="size-5 shrink-0" />
              <span className="sm:hidden">Diagnostic</span>
              <span className="hidden sm:inline">Comprendre un symptôme</span>
            </Link>
            <Link
              to="/diagnostic-auto?mode=entretien"
              className={`inline-flex min-h-12 items-center justify-center gap-2 rounded-xl border border-white/40 px-4 text-base font-semibold text-white hover:bg-white/10 lg:px-5 ${FOCUS_ON_NAVY}`}
            >
              <Wrench aria-hidden="true" className="size-5 shrink-0" />
              <span className="sm:hidden">Entretien</span>
              <span className="hidden sm:inline">Vérifier mon entretien</span>
            </Link>
            <ul
              aria-label="Symptômes courants"
              className="col-span-2 flex flex-wrap gap-x-5"
            >
              {SYMPTOMS.map(({ label, param }) => (
                <li key={param}>
                  <Link
                    to={`/diagnostic-auto?symptome=${param}`}
                    className={`inline-flex min-h-11 items-center rounded-lg text-sm font-medium text-white/80 underline decoration-white/40 underline-offset-4 hover:text-white hover:decoration-white ${FOCUS_ON_NAVY}`}
                  >
                    {label}
                  </Link>
                </li>
              ))}
            </ul>
          </nav>
          {/* Véhicule en pièces, au-dessus du sélecteur. Dans le code, il vient
              après le titre, la recherche et les actions : c'est l'ordre de
              lecture et de tabulation sur ordinateur (colonne de gauche puis
              colonne de droite). Sur téléphone, order-* le remonte en tête. */}
          <div className="order-1 lg:col-start-2 lg:row-start-1 lg:self-end">
            <div className="flex items-center justify-center gap-3">
              <div className="relative aspect-[5/2] w-3/5 sm:w-full sm:max-w-xl lg:max-w-none">
                <img
                  src={`${SILHOUETTE_BASE}-640.webp`}
                  srcSet={SILHOUETTE_SRCSET}
                  sizes={SILHOUETTE_SIZES}
                  width={1280}
                  height={512}
                  alt="Silhouette d'une voiture composée de pièces détachées"
                  fetchPriority="high"
                  className="h-full w-full object-contain mix-blend-lighten"
                />
                {parts.length > 0 && (
                  <ul className="absolute inset-0 hidden lg:block">
                    {parts.map((part) => (
                      <li
                        key={part.link}
                        className={`absolute ${part.position}`}
                      >
                        <Link
                          to={part.link}
                          title={part.name}
                          className={`group absolute flex size-11 -translate-x-1/2 -translate-y-1/2 items-center justify-center rounded-full ${FOCUS_ON_NAVY}`}
                        >
                          <span
                            className={`relative isolate flex size-6 items-center justify-center rounded-full bg-cta text-black shadow-md motion-safe:animate-reveal-up ${part.delay}`}
                          >
                            <span
                              aria-hidden="true"
                              className={`absolute inset-0 -z-10 rounded-full bg-cta motion-safe:animate-ping motion-safe:[animation-iteration-count:2] ${part.delay}`}
                            />
                            <Plus aria-hidden="true" className="size-4" />
                          </span>
                          <span className="pointer-events-none absolute bottom-full mb-1 whitespace-nowrap rounded-lg bg-white px-2 py-1 text-xs font-semibold text-navy opacity-0 shadow-md group-hover:opacity-100 group-focus-visible:opacity-100 motion-safe:transition-opacity">
                            {part.name}
                          </span>
                        </Link>
                      </li>
                    ))}
                  </ul>
                )}
              </div>
              {parts.length > 0 ? (
                <button
                  type="button"
                  onClick={open}
                  aria-haspopup="dialog"
                  className={`inline-flex min-h-11 shrink-0 items-center gap-1.5 rounded-full border border-white/40 px-4 text-sm font-semibold text-white hover:bg-white/10 lg:hidden ${FOCUS_ON_NAVY}`}
                >
                  <Plus aria-hidden="true" className="size-4" />
                  Explorer
                </button>
              ) : (
                <a
                  href="#catalogue"
                  className={`inline-flex min-h-11 shrink-0 items-center gap-1.5 rounded-full border border-white/40 px-4 text-sm font-semibold text-white hover:bg-white/10 lg:hidden ${FOCUS_ON_NAVY}`}
                >
                  Explorer
                  <ArrowDown aria-hidden="true" className="size-4" />
                </a>
              )}
            </div>
            <div className="hidden justify-end lg:flex">
              <a
                href="#catalogue"
                className={`inline-flex min-h-11 items-center gap-1.5 rounded-lg text-sm font-medium text-white/80 hover:text-white ${FOCUS_ON_NAVY}`}
              >
                {catalogueLabel}
                <ArrowDown aria-hidden="true" className="size-4" />
              </a>
            </div>
          </div>

          {/* Sélecteur véhicule : une seule instance, repliée sur téléphone.
              translate="no" : la traduction du navigateur re-parente les nœuds
              texte d'une zone qui se re-rend, d'où un NotFoundError de React
              (React #11538). Titre, recherche et actions restent traduisibles. */}
          <div
            translate="no"
            className="order-4 rounded-2xl bg-white p-4 text-slate-900 shadow-xl lg:col-start-2 lg:row-span-2 lg:row-start-2 lg:self-start lg:p-5"
          >
            <div className="relative flex min-h-11 items-center justify-between gap-3">
              <h2
                id="hero-vehicule-titre"
                className="flex items-center gap-2 font-heading text-lg font-bold"
              >
                <Car aria-hidden="true" className="size-5 text-cta-dark" />
                Choisir mon véhicule
              </h2>
              <button
                type="button"
                onClick={() => setVehicleOpen((value) => !value)}
                aria-labelledby="hero-vehicule-titre"
                aria-expanded={vehicleOpen}
                aria-controls="hero-vehicule"
                className="absolute inset-0 flex items-center justify-end rounded-lg focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-cta-dark lg:hidden"
              >
                {vehicleOpen ? (
                  <Minus aria-hidden="true" className="size-5" />
                ) : (
                  <Plus aria-hidden="true" className="size-5" />
                )}
              </button>
            </div>
            <div
              id="hero-vehicule"
              className={vehicleOpen ? "mt-3" : "mt-3 hidden lg:block"}
            >
              <VehicleSelector
                initialBrands={vehicleBrands}
                mode="mobile-premium"
                context="homepage"
              />
              <button
                type="button"
                onClick={() => setMineOpen((value) => !value)}
                aria-expanded={mineOpen}
                aria-controls="hero-mine"
                className="mt-2 inline-flex min-h-11 items-center rounded-lg text-sm font-semibold text-navy underline underline-offset-4 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-cta-dark"
              >
                J&apos;ai mon type Mine
              </button>
              <form
                id="hero-mine"
                onSubmit={submitMine}
                className={mineOpen ? "mt-2 space-y-2" : "hidden"}
              >
                <label
                  htmlFor="hero-mine-code"
                  className="block text-sm font-semibold text-slate-700"
                >
                  Numéro de Type Mine ou CNIT
                </label>
                <div className="flex gap-2">
                  <Input
                    id="hero-mine-code"
                    value={mineCode}
                    onChange={(event) =>
                      setMineCode(event.target.value.toUpperCase())
                    }
                    placeholder="Ex : M10RENVP0A5G35"
                    maxLength={20}
                    autoComplete="off"
                    className="h-11 flex-1 rounded-lg font-mono text-base uppercase text-slate-900"
                  />
                  <Button
                    type="submit"
                    disabled={mineCode.length < 5}
                    className="h-11 shrink-0 rounded-lg bg-cta px-4 text-base font-semibold text-black hover:bg-cta-hover"
                  >
                    Rechercher
                  </Button>
                </div>
                <p className="text-xs text-slate-600">
                  Repère D.2.1 sur votre carte grise
                </p>
              </form>
            </div>
          </div>
        </div>

        {/* Téléphone et tablette : les repères sont trop serrés pour être
            touchés sur l'image, la liste des mêmes pièces s'ouvre dans un
            <dialog> natif (même choix que le menu de la barre de navigation). */}
        {parts.length > 0 && (
          <dialog
            {...dialogProps}
            aria-labelledby="hero-pieces-titre"
            className="m-auto w-11/12 max-w-sm rounded-2xl bg-white p-0 text-slate-900 shadow-2xl backdrop:bg-neutral-900/80"
          >
            <div className="flex items-center justify-between gap-3 border-b border-slate-200 py-2 pl-4 pr-2">
              <p
                id="hero-pieces-titre"
                className="font-heading text-lg font-bold"
              >
                Explorer les pièces
              </p>
              <button
                type="button"
                onClick={close}
                aria-label="Fermer"
                className="flex size-11 items-center justify-center rounded-full hover:bg-slate-100 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-cta-dark"
              >
                <X aria-hidden="true" className="size-5" />
              </button>
            </div>
            <ul className="p-2">
              {parts.map((part) => (
                <li key={part.link}>
                  <Link
                    to={part.link}
                    className="flex min-h-11 items-center justify-between gap-3 rounded-xl px-3 text-base font-medium hover:bg-slate-100 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-cta-dark"
                  >
                    {part.name}
                    <ArrowUpRight
                      aria-hidden="true"
                      className="size-4 shrink-0 text-slate-500"
                    />
                  </Link>
                </li>
              ))}
            </ul>
            <div className="border-t border-slate-200 p-2">
              <a
                href="#catalogue"
                onClick={close}
                className="flex min-h-11 items-center justify-between gap-3 rounded-xl px-3 text-base font-semibold text-navy hover:bg-slate-100 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-cta-dark"
              >
                {catalogueLabel}
                <ArrowDown aria-hidden="true" className="size-4 shrink-0" />
              </a>
            </div>
          </dialog>
        )}
      </section>
    </>
  );
}
