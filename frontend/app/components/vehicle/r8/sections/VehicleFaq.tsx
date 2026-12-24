import { ChevronDown, HeadphonesIcon } from "lucide-react";
import { type ReactNode } from "react";
import { type LoaderData } from "../r8.types";
import { VehicleName } from "./HeroSection";

export interface VehicleFaqItem {
  question: ReactNode;
  answer: ReactNode;
}

/**
 * Questions communes à toutes les pages R8. Le nom du véhicule vient des données ;
 * « votre » évite l'accord (ma / mon) et reste juste sans nom. Une page = une seule
 * motorisation : aucune question ne compare deux versions.
 */
function commonItems(vehicle: LoaderData["vehicle"]): VehicleFaqItem[] {
  const name = [vehicle.marque_name, vehicle.modele_name]
    .map((part) => part?.trim())
    .filter(Boolean)
    .join(" ");
  const label = <VehicleName name={name || "véhicule"} />;
  // Source lue : notice Renault de la Clio III. Rien n'est affirmé pour un autre modèle.
  const isClio3 =
    vehicle.marque_alias === "renault" && vehicle.modele_alias === "clio-iii";

  return [
    {
      question: <>Où trouver la périodicité des révisions de votre {label} ?</>,
      answer: (
        <>
          Dans le carnet d’entretien de la voiture.
          {isClio3 && " La notice Renault de la Clio III y renvoie."}
        </>
      ),
    },
    {
      question: "Où trouver la référence de votre pièce actuelle ?",
      answer: (
        <>
          Sur la pièce, sur sa boîte ou sur la facture de la dernière
          intervention. Saisissez-la dans la{" "}
          {/* Lien nécessaire : l'en-tête mobile de R8 n'a pas de recherche générale,
              et la recherche du véhicule ne connaît que des noms de pièces. */}
          <a
            href="/search"
            rel="nofollow"
            className="font-semibold text-blue-900 underline"
          >
            recherche générale du site
          </a>
          , puis vérifiez que la pièce est bien proposée pour votre {label}.
        </>
      ),
    },
    {
      question: <>Où lire le numéro d’identification de votre {label} ?</>,
      answer:
        "Au champ E de la carte grise. Si votre carte grise est ancienne et n’a pas ces lettres, contactez notre service client avec le document en main. Donnez ce numéro si vous hésitez sur les restrictions d’une pièce.",
    },
  ];
}

/**
 * Bloc FAQ unique de la page R8, trois questions en tout : celles du véhicule quand
 * elles sont relues (`readReviewedFaq`), sinon les questions communes. Volets natifs : les réponses sont dans le HTML servi et
 * s'ouvrent sans JavaScript. Aucun balisage FAQPage : le contrat R8 n'admet que
 * Vehicle et BreadcrumbList (packages/seo-role-contracts/src/contracts/r8.ts).
 */
export function VehicleFaq({
  vehicle,
  reviewedItems,
}: {
  vehicle: LoaderData["vehicle"];
  reviewedItems?: VehicleFaqItem[] | null;
}) {
  const items = reviewedItems ?? commonItems(vehicle);
  return (
    <section
      className="mb-12 max-w-[1088px] mx-auto"
      data-section="S_FAQ"
      aria-labelledby="r8-faq-title"
    >
      <div className="bg-white rounded-2xl border border-gray-200 shadow-sm overflow-hidden">
        <div className="p-5 md:p-6 border-b border-gray-100 flex items-center gap-3">
          <div className="p-2 rounded-lg bg-blue-50">
            <HeadphonesIcon size={24} className="text-blue-900" aria-hidden />
          </div>
          <h2 id="r8-faq-title" className="text-xl font-bold text-gray-900">
            Questions fréquentes
          </h2>
        </div>
        <div className="divide-y divide-gray-100">
          {items.map((item, index) => (
            <details key={index} className="group">
              <summary className="flex min-h-11 cursor-pointer list-none items-center justify-between gap-4 p-4 md:p-5 font-medium text-gray-900 hover:bg-gray-50 focus-visible:outline focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-blue-700 [&::-webkit-details-marker]:[display:none]">
                <span>{item.question}</span>
                <ChevronDown
                  size={20}
                  aria-hidden
                  className="shrink-0 text-gray-500 transition-transform group-open:rotate-180 motion-reduce:transition-none"
                />
              </summary>
              <p className="px-4 pb-4 md:px-5 md:pb-5 text-gray-700 leading-relaxed">
                {item.answer}
              </p>
            </details>
          ))}
        </div>
      </div>
    </section>
  );
}
