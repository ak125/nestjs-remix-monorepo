import { buildR8H1Emitted } from "@repo/seo-types/build-r8-h1";

import { useState } from "react";
import { isValidImagePath } from "~/utils/image-optimizer";
import { type LoaderData } from "../r8.types";

// Mise en forme uniquement. Le texte du H1 reste celui du contrat SEO.
export function VehicleName({ name }: { name: string }) {
  return (
    <>
      {(name ?? "").split(/(\s+)/).map((word, i) =>
        /^[A-ZÀ-ÖØ-Þ]{4,}$/.test(word) && !/^[IVXLCDM]+$/.test(word) ? (
          <span key={i}>
            {word[0]}
            <span className="lowercase">{word.slice(1)}</span>
          </span>
        ) : (
          word
        ),
      )}
    </>
  );
}
export function HeroSection({
  vehicle: v,
}: {
  vehicle: LoaderData["vehicle"];
}) {
  const [failed, setFailed] = useState(false);
  const label = buildR8H1Emitted({
    marqueName: v.marque_name,
    modeleName: v.modele_name,
    typeName: v.type_name,
    typePowerPs: v.type_power_ps,
    typeYearFrom: v.type_year_from,
    typeYearTo: v.type_year_to,
  });
  const name = v.marque_name + " " + v.modele_name;
  const split = label.startsWith(name + " ")
    ? label.lastIndexOf(" de " + v.type_year_from)
    : -1;
  return (
    <section
      data-section="S_HERO"
      className="bg-white text-slate-900 rounded-t-2xl border border-b-0 border-slate-200 max-w-[1120px] mx-auto px-3 md:px-9 py-2 md:py-6 md:bg-[linear-gradient(110deg,white_61%,#f4f7fb_61%)]"
    >
      <div className="relative flex items-center justify-between gap-2 md:pr-[39%]">
        <div>
          <p className="font-bold uppercase text-[11px] tracking-widest text-blue-900">
            <span className="inline-block w-4 h-0.5 mr-2 bg-orange-500 align-middle" />
            Votre véhicule
          </p>
          <h1 className="text-[21px] md:text-[42px] leading-tight font-bold tracking-tight">
            {split > name.length ? (
              <>
                <VehicleName name={name} />
                <span className="block text-blue-900 text-base md:text-2xl tracking-normal">
                  {v.type_power_ps &&
                  label
                    .slice(name.length, split)
                    .endsWith(" " + v.type_power_ps + " ch") ? (
                    <>
                      {label.slice(
                        name.length,
                        split - String(v.type_power_ps).length - 4,
                      )}
                      <span className="before:content-['·'] before:mx-1">
                        {label.slice(
                          split - String(v.type_power_ps).length - 4,
                          split,
                        )}
                      </span>
                    </>
                  ) : (
                    label.slice(name.length, split)
                  )}
                </span>
                <span className="block text-xs md:text-sm font-normal tracking-normal text-slate-600 md:sr-only">
                  {label.slice(split)}
                </span>
              </>
            ) : (
              label
            )}
          </h1>
        </div>
        {!failed && isValidImagePath(v.modele_pic) && (
          <img
            src={`/img/uploads/constructeurs-automobiles/marques-modeles/${v.marque_alias}/${v.modele_pic}`}
            alt=""
            width={224}
            height={144}
            className="shrink-0 w-[28%] max-w-72 rounded-lg object-contain md:absolute md:top-3 md:right-[6%] md:w-[29%] md:max-h-36"
            onError={() => setFailed(true)}
          />
        )}
      </div>
      <div className="flex flex-wrap gap-x-2 md:gap-x-4 md:pr-[39%] items-center text-xs md:text-sm">
        <span className="md:hidden">
          {[v.type_fuel, v.type_body].filter(Boolean).join(" · ")}
        </span>
        <span className="hidden md:block w-full">
          {[
            v.type_fuel,
            split > name.length ? label.slice(split).trim() : null,
            v.type_body,
          ]
            .filter(Boolean)
            .join(" · ")}
        </span>
        <a
          href="#fiche"
          className="inline-flex items-center underline text-blue-900 font-semibold min-h-9"
        >
          Fiche technique
        </a>
        <a
          href="/"
          className="inline-flex items-center underline text-blue-900 font-semibold min-h-9"
        >
          Changer de véhicule
        </a>
      </div>
      <p className="text-xs text-slate-600">
        Vérifiez les critères de montage sur chaque pièce.
      </p>
    </section>
  );
}
