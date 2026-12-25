import { PackageOpen } from "lucide-react";
import { Link } from "react-router";

// Aide commerciale R1, indépendante des critères éditoriaux et de la FAQ.
// Le service de recherche de joints est confirmé pour le filtre à huile seul.
export default function GammePurchaseHelp({
  gammeId,
  onSelect,
}: {
  gammeId: number;
  onSelect: () => void;
}) {
  const oilFilter = gammeId === 7;
  return (
    <aside
      aria-label="Aide avant achat"
      className="my-6 flex items-start gap-4 rounded-2xl border border-slate-200 bg-slate-50 p-4 sm:p-6"
    >
      <PackageOpen
        aria-hidden="true"
        className="hidden sm:block shrink-0 text-blue-700"
      />
      <div className="min-w-0 text-sm leading-relaxed text-slate-700">
        <h3 className="mb-2 text-base font-semibold text-slate-900">
          {oilFilter
            ? "Aide avant achat · Contenu de la boîte"
            : "Aide avant achat"}
        </h3>
        {oilFilter && (
          <p className="mb-2">
            Pour savoir si le joint est fourni, consultez le descriptif de la
            pièce. La photo seule ne suffit pas.
          </p>
        )}
        <p>
          Sélectionnez votre véhicule pour voir les pièces compatibles sur la
          page suivante.
        </p>
        <button
          type="button"
          onClick={onSelect}
          className="my-3 min-h-11 w-full rounded-xl bg-blue-700 px-4 py-2 font-semibold text-white hover:bg-blue-800 focus-visible:ring-2 focus-visible:ring-blue-600 focus-visible:ring-offset-2 sm:w-auto"
        >
          Sélectionner mon véhicule
        </button>
        <p className="max-w-3xl">
          Vous hésitez&nbsp;?{" "}
          <Link
            to="/contact"
            className="font-semibold text-blue-800 underline underline-offset-2"
          >
            Contactez-nous
          </Link>{" "}
          même sans référence. Indiquez la marque, le modèle, l’année et la
          motorisation de votre véhicule. Si vous avez repéré une pièce, ajoutez
          sa marque et sa référence.
        </p>
        {oilFilter && (
          <details className="mt-1 max-w-3xl">
            <summary className="cursor-pointer py-3 font-semibold text-blue-800">
              Si le joint est vendu séparément
            </summary>
            Nous pouvons rechercher pour vous le joint seul, un filtre qui le
            comprend ou un kit complet, selon votre véhicule et les
            disponibilités.
          </details>
        )}
      </div>
    </aside>
  );
}
