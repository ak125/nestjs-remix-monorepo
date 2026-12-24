/**
 * Page constructeur (R7) sur la maquette V4.2, pour toutes les marques.
 *
 * Le HTML initial porte tous les textes et tous les liens. JavaScript ne sert
 * qu'au filtre des familles, au sélecteur de véhicule et à « Tout déplier ».
 * Le sélecteur est unique, ouvert dès l'arrivée, avant la recherche.
 */
import { type VehicleBrand } from "@repo/database-types";
import { ArrowRight, Car, Search } from "lucide-react";
import { type ReactNode, useEffect, useRef, useState } from "react";
import { Link } from "react-router";

import { Button } from "~/components/ui/button";
import { Input } from "~/components/ui/input";
import { PublicBreadcrumb } from "~/components/ui/PublicBreadcrumb";
import { PartImage, VehicleImage } from "~/components/ui/ResponsiveImage";
import VehicleSelector from "~/components/vehicle/VehicleSelector";
import {
  type BrandData,
  type PopularGamme,
  type PopularPart,
  type PopularVehicle,
  type RelatedBrand,
} from "~/types/brand.types";
import { resolveImageSourceUrl } from "~/utils/image-optimizer";
import { formatVehicleName, getVehicleClient } from "~/utils/vehicle-cookie";
import {
  type BrandPageContent,
  buildBrandGammes,
  type FeaturedModel,
  PART_FAMILIES,
  type PartFamily,
  type R7Photo,
} from "./brand-page-content";

const WRAP = "mx-auto w-full max-w-7xl px-4 lg:px-12";
const H2 = "font-heading text-2xl font-bold text-navy lg:text-3xl";
const LINK =
  "font-semibold text-navy-500 underline underline-offset-4 hover:text-navy";
const FOCUS =
  "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-cta focus-visible:ring-offset-2";
const CHIP = `min-h-11 rounded-full border px-4 text-sm font-semibold ${FOCUS}`;
const SEARCHES = ["Disque de frein", "W 75/3", "Bosch"];

interface ModelCard {
  id: number;
  label: string;
  src: string | null;
  alt: string;
}

const hasCatalogImage = (v: PopularVehicle) =>
  Boolean(v.image_url && !v.image_url.endsWith("/no.webp"));

/** « 64 ch · Diesel · 1998-2005 » : mêmes données que l'ancienne carte. */
function versionDetails(v: PopularVehicle): string {
  const years =
    v.seo_year_range ||
    (v.type_year_from &&
      (v.type_year_to
        ? `${v.type_year_from}-${v.type_year_to}`
        : `depuis ${v.type_year_from}`));
  return [v.type_power_ps && `${v.type_power_ps} ch`, v.type_fuel, years]
    .filter(Boolean)
    .join(" · ");
}

/** Photos créditées, sinon modèles retenus, sinon modèles déjà servis pour la marque. */
function modelCards(
  photos: R7Photo[],
  featured: FeaturedModel[],
  vehicles: PopularVehicle[],
  brand: string,
): ModelCard[] {
  if (photos.length)
    return photos.map((p) => ({
      id: p.ref_id,
      label: p.label,
      src: resolveImageSourceUrl(p.src),
      alt: p.alt,
    }));
  if (featured.length)
    return featured.map((m) => ({
      id: m.modele_id,
      label: m.modele_name,
      src: resolveImageSourceUrl(m.image_url),
      alt: `${brand} ${m.modele_name}`,
    }));
  const byModel = new Map<number, ModelCard>();
  for (const v of vehicles) {
    if (byModel.has(v.modele_id)) continue;
    byModel.set(v.modele_id, {
      id: v.modele_id,
      label: v.modele_name,
      src: hasCatalogImage(v) ? (v.image_url ?? null) : null,
      alt: `${brand} ${v.modele_name}`,
    });
  }
  return [...byModel.values()].slice(0, 4);
}

function Fold({ title, children }: { title: string; children: ReactNode }) {
  return (
    <details className="group border-t border-slate-200">
      <summary
        className={`flex min-h-14 cursor-pointer list-none items-center justify-between gap-4 py-3 font-semibold text-navy [&::-webkit-details-marker]:hidden ${FOCUS}`}
      >
        {title}
        <span
          aria-hidden="true"
          className="text-2xl leading-none transition-transform group-open:rotate-45 motion-reduce:transition-none"
        >
          +
        </span>
      </summary>
      <div className="pb-5 text-slate-700">{children}</div>
    </details>
  );
}

function LinkList({ items }: { items: { to: string; label: string }[] }) {
  return (
    <ul className="grid gap-x-6 sm:grid-cols-2 lg:grid-cols-3">
      {items.map((item) => (
        <li key={item.to}>
          <Link
            to={item.to}
            className={`inline-flex min-h-11 items-center ${LINK} ${FOCUS}`}
          >
            {item.label}
          </Link>
        </li>
      ))}
    </ul>
  );
}

interface BrandPageProps {
  brand: BrandData;
  content: BrandPageContent;
  gammes: PopularGamme[];
  parts: PopularPart[];
  vehicles: PopularVehicle[];
  relatedBrands: RelatedBrand[];
  vehicleBrands: VehicleBrand[];
}

export function BrandPage({
  brand,
  content,
  gammes,
  parts,
  vehicles,
  relatedBrands,
  vehicleBrands,
}: BrandPageProps) {
  const { name, featuredModels, vehiclePhotos, partPhotos } = content;
  const allGammes = buildBrandGammes(gammes, parts);
  const families = PART_FAMILIES.filter((f) =>
    allGammes.some((g) => g.family === f),
  );
  const cards = modelCards(vehiclePhotos, featuredModels, vehicles, name);
  const versions = vehicles.filter((v) => v.vehicle_url);

  const [family, setFamily] = useState<PartFamily | null>(null);
  const [expanded, setExpanded] = useState(false);
  const [model, setModel] = useState<string | null>(null);
  const [savedVehicle, setSavedVehicle] = useState<string | null>(null);
  const selector = useRef<HTMLDivElement>(null);
  const faq = useRef<HTMLDivElement>(null);
  const [faqOpen, setFaqOpen] = useState(false);

  useEffect(() => {
    const saved = getVehicleClient();
    setSavedVehicle(
      saved?.marque_id === brand.marque_id ? formatVehicleName(saved) : null,
    );
  }, [brand.marque_id]);

  // Le seul sélecteur de la page est dans le bandeau : y amener, focus sur l'année.
  const goToSelector = (
    event: React.MouseEvent<HTMLElement>,
    label: string | null = null,
  ) => {
    event.preventDefault();
    setModel(label);
    const area = selector.current;
    const year = area?.querySelector<HTMLSelectElement>("#year-v2");
    area?.scrollIntoView({ block: "start" });
    (year && !year.disabled ? year : area)?.focus({ preventScroll: true });
  };

  const toggleFaq = () => {
    faq.current
      ?.querySelectorAll("details")
      .forEach((d) => (d.open = !faqOpen));
    setFaqOpen(!faqOpen);
  };

  const chip = (value: PartFamily | null, label: string, extra = "") => (
    <button
      key={label}
      type="button"
      aria-pressed={family === value}
      onClick={() => setFamily(value)}
      className={`${CHIP} ${extra} ${
        family === value
          ? "border-navy-500 bg-navy-500 text-white underline underline-offset-4"
          : "border-slate-300 bg-white text-navy hover:border-navy-500"
      }`}
    >
      {label}
    </button>
  );

  const gammeById = (label: string) => allGammes.find((g) => g.name === label);
  const credits = [
    ...vehiclePhotos.map((p) => ({ ...p, change: "photo recadrée" })),
    ...partPhotos.map((p) => ({ ...p, change: "photo détourée" })),
  ];

  return (
    <div className="bg-white">
      <div className="bg-gradient-to-r from-navy-dark via-navy-dark to-navy-500 text-white">
        <div className={`${WRAP} py-4 lg:py-6`}>
          <PublicBreadcrumb
            className="!mb-2 [&_a]:min-h-6 [&_a]:text-white [&_a]:underline [&_a]:underline-offset-4 [&_li]:text-white [&_span]:text-white"
            items={[
              { label: "Constructeurs", href: "/#marques" },
              { label: name },
            ]}
          />
          <div className="relative flex items-center gap-3">
            {/* Téléphone : à droite du nom de la marque, sans ligne de plus. */}
            {brand.marque_logo && (
              <img
                src={brand.marque_logo}
                alt={`Logo ${brand.marque_name}`}
                width={56}
                height={36}
                className="absolute bottom-0 right-0 h-9 w-14 rounded-md bg-white object-contain p-0.5 sm:static lg:h-11 lg:w-16"
              />
            )}
            <h1 className="font-heading text-3xl font-bold leading-tight lg:text-4xl">
              Catalogue pièces auto{" "}
              <span className="text-cta-400 max-sm:block">
                {brand.marque_name}
              </span>
            </h1>
          </div>
          <div className="mt-3 grid gap-4 lg:mt-4 lg:grid-cols-[minmax(0,2fr)_minmax(0,1fr)] lg:items-center lg:gap-8">
            <div
              id="votre-vehicule"
              ref={selector}
              tabIndex={-1}
              role="group"
              aria-label={`Choisir ma ${name}`}
              className="scroll-mt-32 focus:outline-none"
            >
              <div aria-live="polite" className="mb-2 text-sm sm:text-base">
                {savedVehicle && (
                  <p>
                    Votre véhicule&nbsp;: <strong>{savedVehicle}</strong>
                  </p>
                )}
                {model ? (
                  <p>
                    <strong>{model}</strong>&nbsp;: choisissez l&apos;année,
                    puis ce modèle et sa motorisation.
                  </p>
                ) : (
                  !savedVehicle && (
                    <p>
                      Choisissez l&apos;année, le modèle, puis la motorisation.
                    </p>
                  )
                )}
              </div>
              <VehicleSelector
                initialBrands={vehicleBrands}
                mode="full"
                variant="card"
                context="pieces"
                currentVehicle={{
                  brand: { id: brand.marque_id, name: brand.marque_name },
                }}
                redirectOnSelect
                redirectTo="vehicle-page"
                // Téléphone : deux colonnes, les quatre champs au-dessus de la barre du bas.
                className="max-sm:[&_.grid]:grid-cols-2 max-sm:[&_.grid]:gap-3"
              />
            </div>
            <div>
              <form
                action="/search"
                method="get"
                role="search"
                // Téléphone : la colonne de droite reste libre pour la bulle de discussion.
                className="flex items-center gap-2 rounded-xl bg-white p-1.5 max-sm:mr-16"
              >
                <Search
                  className="ml-3 hidden h-5 w-5 shrink-0 text-slate-500 sm:block"
                  aria-hidden="true"
                />
                <Input
                  type="search"
                  name="q"
                  required
                  maxLength={65}
                  enterKeyHint="search"
                  placeholder="Pièce ou référence"
                  aria-label="Pièce ou référence"
                  className="h-12 border-0 bg-transparent text-base text-navy placeholder:text-slate-500"
                />
                <Button
                  type="submit"
                  className="h-12 shrink-0 rounded-lg bg-cta px-4 font-bold text-navy-dark hover:bg-cta-400 sm:px-5"
                >
                  <Search className="sm:hidden" aria-hidden="true" />
                  <span className="sr-only sm:not-sr-only">Rechercher</span>
                </Button>
              </form>
              <p className="mt-1 flex flex-wrap items-center gap-x-3 text-sm">
                Essayer
                {SEARCHES.map((q) => (
                  <Link
                    key={q}
                    to={`/search?q=${encodeURIComponent(q)}`}
                    rel="nofollow"
                    className="inline-flex min-h-11 items-center font-semibold underline underline-offset-4 lg:min-h-8"
                  >
                    {q}
                  </Link>
                ))}
              </p>
            </div>
          </div>
        </div>
      </div>

      <section className={`${WRAP} py-7`} aria-labelledby="r7-pieces">
        <div className="mb-4 flex items-center justify-between gap-4">
          <h2 id="r7-pieces" className={H2}>
            Pièces {name}
          </h2>
          {!family && (
            <button
              type="button"
              aria-expanded={expanded}
              onClick={() => setExpanded(!expanded)}
              className={`min-h-11 text-sm ${LINK} ${FOCUS}`}
            >
              {expanded ? "Réduire" : `Tout voir (${allGammes.length})`}
            </button>
          )}
        </div>
        <div className="mb-4 flex flex-wrap gap-2">
          {chip(null, "Toutes")}
          {families.map((f, i) => chip(f, f, i > 1 ? "hidden md:block" : ""))}
          {families.length > 2 && (
            <select
              aria-label="Autres familles de pièces"
              value={family && families.indexOf(family) > 1 ? family : ""}
              onChange={(e) =>
                setFamily((e.target.value || null) as PartFamily | null)
              }
              className={`min-h-11 ${family && families.indexOf(family) > 1 ? "w-auto" : "min-w-20 flex-1"} rounded-lg border border-slate-300 bg-white pl-2 pr-0 text-base text-navy md:hidden ${FOCUS}`}
            >
              <option value="">Autres</option>
              {families.slice(2).map((f) => (
                <option key={f} value={f}>
                  {f}
                </option>
              ))}
            </select>
          )}
        </div>
        <ul className="grid grid-cols-2 gap-3 md:grid-cols-3 lg:grid-cols-6">
          {allGammes.map((g, i) => {
            const visible = family ? g.family === family : expanded || i < 6;
            const photo = partPhotos.find((p) => p.ref_id === g.id);
            const src = photo
              ? resolveImageSourceUrl(photo.src)
              : g.img &&
                resolveImageSourceUrl(
                  `uploads/articles/gammes-produits/catalogue/${g.img}`,
                );
            return (
              <li key={g.id} className={visible ? "" : "hidden"}>
                <Link
                  to={g.href}
                  className={`group flex h-full flex-col rounded-xl border border-slate-300 bg-white p-3 hover:border-navy-500 ${FOCUS}`}
                >
                  <span className="flex h-20 items-center justify-center lg:h-24">
                    {src && (
                      <PartImage
                        src={src}
                        alt={photo?.alt ?? g.name}
                        className="h-20 w-full object-contain lg:h-24"
                      />
                    )}
                  </span>
                  <span className="mt-2 flex-1 font-heading font-semibold text-navy">
                    {g.name}
                  </span>
                  <span className="mt-3 flex items-center justify-between border-t border-slate-200 pt-2 text-sm font-semibold text-navy-500">
                    Voir les pièces
                    <ArrowRight className="h-4 w-4" aria-hidden="true" />
                  </span>
                </Link>
              </li>
            );
          })}
        </ul>
      </section>

      {cards.length > 0 && (
        <section
          className="border-y border-slate-200 bg-slate-100"
          aria-labelledby="r7-modeles"
        >
          <div className={`${WRAP} py-7`}>
            <div className="mb-4 flex items-center justify-between gap-4">
              <h2 id="r7-modeles" className={H2}>
                Choisissez votre {name}
              </h2>
              <a
                href="#votre-vehicule"
                onClick={(e) => goToSelector(e)}
                className={`inline-flex min-h-11 shrink-0 items-center text-sm ${LINK} ${FOCUS}`}
              >
                Tous les modèles
              </a>
            </div>
            <ul className="grid grid-cols-2 gap-3 lg:grid-cols-4 lg:gap-4">
              {cards.map((card) => (
                <li key={card.id}>
                  <a
                    href="#votre-vehicule"
                    onClick={(e) => goToSelector(e, card.label)}
                    className={`flex h-full flex-col overflow-hidden rounded-xl border border-slate-300 bg-white hover:border-navy-500 ${FOCUS}`}
                  >
                    <div className="relative flex aspect-[3/2] items-center justify-center overflow-hidden bg-white lg:aspect-[7/4] [&>div]:absolute [&>div]:inset-0">
                      {card.src ? (
                        <VehicleImage
                          src={card.src}
                          alt={card.alt}
                          className={
                            vehiclePhotos.length
                              ? "h-full w-full object-cover"
                              : "h-full w-full object-contain p-2"
                          }
                          sizes="(max-width: 1024px) 50vw, 25vw"
                        />
                      ) : (
                        <Car
                          className="h-12 w-12 text-slate-400"
                          aria-hidden="true"
                        />
                      )}
                    </div>
                    <span className="flex flex-1 items-center justify-between gap-2 px-3 py-3 font-heading font-semibold text-navy lg:px-4 lg:text-lg">
                      {card.label}
                      <ArrowRight
                        className="h-5 w-5 shrink-0"
                        aria-hidden="true"
                      />
                    </span>
                  </a>
                </li>
              ))}
            </ul>
          </div>
        </section>
      )}

      {versions.length > 0 && (
        <section className={`${WRAP} pt-7`} aria-labelledby="r7-motorisations">
          <h2 id="r7-motorisations" className={`${H2} mb-4`}>
            Pièces par motorisation {name}
          </h2>
          <ul className="grid border-y border-slate-200 max-sm:divide-y max-sm:divide-slate-200 sm:grid-cols-2 sm:gap-2 sm:border-0 lg:grid-cols-3 lg:gap-3">
            {versions.map((v) => (
              <li key={v.vehicle_url}>
                <Link
                  to={v.vehicle_url!}
                  className={`flex h-full min-h-14 items-center gap-3 py-1.5 text-navy hover:border-navy-500 sm:rounded-xl sm:border sm:border-slate-300 sm:p-2 ${FOCUS}`}
                >
                  {hasCatalogImage(v) && (
                    <div className="w-20 shrink-0 overflow-hidden rounded-md">
                      <VehicleImage
                        src={v.image_url}
                        alt={`${name} ${v.modele_name}`}
                        className="h-10 w-20 object-cover"
                        sizes="80px"
                      />
                    </div>
                  )}
                  <span className="min-w-0 text-sm leading-snug">
                    <strong className="font-semibold">{v.modele_name}</strong>{" "}
                    {v.type_name}{" "}
                    <span className="block text-slate-600">
                      {versionDetails(v)}
                    </span>
                  </span>
                </Link>
              </li>
            ))}
          </ul>
        </section>
      )}

      <div className={`${WRAP} divide-y divide-slate-200`}>
        <section className="py-9" aria-labelledby="r7-intro">
          <h2 id="r7-intro" className={`${H2} mb-4`}>
            Où trouver les pièces de votre {name}&nbsp;?
          </h2>
          <div className="gap-14 space-y-3 leading-relaxed text-slate-700 lg:columns-2">
            {content.intro.map((p) => (
              <p key={p}>{p}</p>
            ))}
          </div>
        </section>

        <section className="py-9" aria-labelledby="r7-version">
          <h2 id="r7-version" className={`${H2} mb-5`}>
            Comment reconnaître votre version {name}&nbsp;?
          </h2>
          <ol className="grid gap-6 lg:grid-cols-3 lg:gap-10">
            {content.steps.map((step, i) => (
              <li
                key={step.title}
                className="grid grid-cols-[2rem_1fr] gap-x-3 lg:grid-cols-1 lg:content-start lg:gap-y-2"
              >
                <span
                  aria-hidden="true"
                  className="flex h-8 w-8 items-center justify-center rounded-full bg-navy-500 font-bold text-white"
                >
                  {i + 1}
                </span>
                <div>
                  <h3 className="font-heading text-lg font-semibold text-navy">
                    {step.title}
                  </h3>
                  <p className="mt-1 leading-relaxed text-slate-700">
                    {step.text}
                  </p>
                </div>
              </li>
            ))}
          </ol>
          <Button
            asChild
            variant="outline"
            className="mt-6 w-full border-slate-400 font-semibold text-navy sm:w-auto"
          >
            <a href="#votre-vehicule" onClick={(e) => goToSelector(e)}>
              Identifier ma {name}
            </a>
          </Button>
        </section>

        <section className="py-9" aria-labelledby="r7-entretien">
          <h2 id="r7-entretien" className={`${H2} mb-3`}>
            Quand remplacer les pièces d&apos;entretien de votre {name}&nbsp;?
          </h2>
          <p className="mb-4 text-slate-700">{content.maintenance.intro}</p>
          <div className="lg:overflow-hidden lg:rounded-xl lg:border lg:border-slate-200">
            <div
              aria-hidden="true"
              className="hidden border-b border-slate-200 bg-slate-100 px-5 py-3 text-sm font-semibold text-navy lg:grid lg:grid-cols-[1fr_2.4fr]"
            >
              <span>Pièce</span>
              <span>Repère à vérifier</span>
            </div>
            <dl className="grid gap-3 lg:gap-0 lg:divide-y lg:divide-slate-200">
              {content.maintenance.rows.map(([label, text]) => {
                const gamme = gammeById(label);
                return (
                  <div
                    key={label}
                    className="rounded-xl border border-slate-200 bg-slate-50 p-4 lg:grid lg:grid-cols-[1fr_2.4fr] lg:items-center lg:rounded-none lg:border-0 lg:bg-white lg:px-5 lg:py-2"
                  >
                    <dt>
                      {gamme ? (
                        <Link
                          to={gamme.href}
                          className={`inline-flex min-h-11 items-center ${LINK} ${FOCUS}`}
                        >
                          {label}
                        </Link>
                      ) : (
                        <span className="font-semibold text-navy">{label}</span>
                      )}
                    </dt>
                    <dd className="text-slate-700">{text}</dd>
                  </div>
                );
              })}
            </dl>
          </div>
        </section>
      </div>

      <section
        className="border-y border-slate-200 bg-slate-100"
        aria-label="Aide au choix"
      >
        <div className={`${WRAP} grid gap-4 py-7 md:grid-cols-2 lg:gap-5`}>
          <div className="rounded-xl bg-navy-500 p-5 text-white lg:p-6">
            <h2 className="font-heading text-xl font-semibold">
              Vous hésitez sur la pièce&nbsp;?
            </h2>
            <p className="mb-4 mt-2">
              Décrivez ce que vous observez pour savoir par où commencer.
            </p>
            <Button
              asChild
              className="bg-cta font-bold text-navy-dark hover:bg-cta-400"
            >
              <Link to="/diagnostic-auto">Identifier le problème</Link>
            </Button>
          </div>
          <div className="rounded-xl border border-slate-200 bg-white p-5 lg:p-6">
            <h2 className="font-heading text-xl font-semibold text-navy">
              Vous préparez une vidange&nbsp;?
            </h2>
            <p className="mb-4 mt-2 text-slate-700">
              Repérez le type de filtre monté et comparez sa référence avec
              celle de la pièce neuve.
            </p>
            <Button
              asChild
              variant="outline"
              className="border-slate-400 font-semibold text-navy"
            >
              <Link to="/blog-pieces-auto/conseils/filtre-a-huile">
                Lire le guide du filtre à huile
              </Link>
            </Button>
          </div>
        </div>
      </section>

      <section className={`${WRAP} pt-9`} aria-labelledby="r7-faq">
        <div className="mb-3 flex items-end justify-between gap-4">
          <h2 id="r7-faq" className={H2}>
            Questions fréquentes
          </h2>
          <button
            type="button"
            onClick={toggleFaq}
            className={`min-h-11 shrink-0 text-sm ${LINK} ${FOCUS}`}
          >
            {faqOpen ? "Tout replier" : "Tout déplier"}
          </button>
        </div>
        <div ref={faq}>
          {content.faq.map((item) => (
            <Fold key={item.q} title={item.q}>
              <p className="max-w-3xl leading-relaxed">{item.a}</p>
            </Fold>
          ))}
        </div>
      </section>

      <section className={`${WRAP} py-9`} aria-labelledby="r7-catalogue">
        <h2 id="r7-catalogue" className={`${H2} mb-3`}>
          Le catalogue {name}
        </h2>
        <Fold title="Toutes les gammes de pièces">
          <LinkList
            items={allGammes.map((g) => ({ to: g.href, label: g.name }))}
          />
        </Fold>
        {parts.some((p) => p.part_url) && (
          <Fold title={`Exemples de pièces pour une ${name}`}>
            <LinkList
              items={parts.flatMap((p) =>
                p.part_url
                  ? [
                      {
                        to: p.part_url,
                        label: `${p.pg_name} · ${p.modele_name} ${p.type_name}`,
                      },
                    ]
                  : [],
              )}
            />
          </Fold>
        )}
        {relatedBrands.length > 0 && (
          <div className="border-t border-slate-200 py-4">
            <h3 className="text-base font-semibold text-navy">
              Autres constructeurs
            </h3>
            <ul className="mt-1 flex flex-wrap gap-x-6">
              {relatedBrands.map((b) => (
                <li key={b.marque_id}>
                  <Link
                    to={`/constructeurs/${b.marque_alias}-${b.marque_id}.html`}
                    className={`inline-flex min-h-11 items-center ${LINK} ${FOCUS}`}
                  >
                    Pièces {b.marque_name}
                  </Link>
                </li>
              ))}
            </ul>
          </div>
        )}
        {credits.length > 0 && (
          <div className="border-t border-slate-200 pt-5 text-sm text-slate-600">
            <h3 className="text-base font-semibold text-navy">
              Crédits photographiques
            </h3>
            <ul className="mt-1 leading-6">
              {credits.map((c) => (
                <li key={c.src}>
                  <a href={c.source_url} className={LINK}>
                    {c.label}
                  </a>
                  &nbsp;: {c.author},{" "}
                  {c.licence_url ? (
                    <a href={c.licence_url} className={LINK}>
                      {c.licence}
                    </a>
                  ) : (
                    c.licence
                  )}
                  , {c.change}.
                </li>
              ))}
            </ul>
          </div>
        )}
      </section>
    </div>
  );
}
