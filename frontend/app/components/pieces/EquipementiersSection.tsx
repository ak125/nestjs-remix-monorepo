import { Info } from "lucide-react";
import { memo } from "react";
import { BrandLogo } from "~/components/ui/BrandLogo";
import { Button } from "~/components/ui/button";
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from "~/components/ui/dialog";

interface EquipementierItem {
  pm_id: number;
  pm_name: string;
  pm_logo: string;
  title: string;
  image: string;
  description: string;
}

interface EquipementiersSectionProps {
  equipementiers?: {
    title: string;
    items: EquipementierItem[];
  };
  isDarkMode?: boolean;
  /** Pilote R1. Le catalogue fournit le nom, seule une description validée
   * pour cette marque et cette gamme ouvre la fiche. */
  expertiseGamme?: string;
  /** Nombre max d'équipementiers affichés (SEO: éviter dilution) */
  maxItems?: number;
  /** Masquer le H2 interne (le parent fournit le sien) */
  hideTitle?: boolean;
}

const EquipementiersSection = memo(function EquipementiersSection({
  equipementiers,
  maxItems,
  expertiseGamme,
  hideTitle = false,
}: EquipementiersSectionProps) {
  if (!equipementiers?.items || equipementiers.items.length === 0) {
    return null;
  }

  const displayItems = maxItems
    ? equipementiers.items.slice(0, maxItems)
    : equipementiers.items;

  const compact =
    Boolean(expertiseGamme) ||
    (!maxItems && displayItems.every((item) => !item.description?.trim()));

  return (
    <section
      data-section="equipementiers"
      className="bg-white rounded-xl shadow-lg mb-8 overflow-hidden"
    >
      {!hideTitle && (
        <div className="bg-gradient-to-r from-orange-600 to-orange-700 p-6">
          <h2 className="text-2xl font-bold text-white flex items-center gap-3">
            🏭 {equipementiers.title}
            <span className="bg-white/20 px-3 py-1 rounded-full text-sm font-medium">
              {equipementiers.items.length} marques
            </span>
          </h2>
        </div>
      )}

      <div className="p-6">
        {/* La présence au catalogue ne justifie aucun label de qualité. */}
        {/* Pas de lien : aucune page ne correspond à une marque
            d'équipementier, et le payload ne porte aucune URL (cf. PR #133). */}
        <div
          className={
            compact
              ? "grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-4"
              : "grid grid-cols-1 md:grid-cols-2 gap-6"
          }
        >
          {displayItems.map((equipementier) => (
            <div
              key={equipementier.pm_id}
              className={
                compact
                  ? "relative min-w-0 rounded-lg border border-gray-200 p-3"
                  : "border border-gray-200 rounded-lg p-5"
              }
            >
              <div
                className={
                  compact
                    ? "flex flex-col items-center gap-2 text-center"
                    : "flex items-start space-x-4"
                }
              >
                <div className="shrink-0">
                  {(!equipementier.pm_logo && !equipementier.image) ||
                  (equipementier.pm_logo || equipementier.image).endsWith(
                    "/default.webp",
                  ) ? (
                    <BrandLogo
                      logoPath={null}
                      brandName={equipementier.pm_name}
                      type="equipementier"
                      size={64}
                    />
                  ) : (
                    <img
                      src={equipementier.pm_logo || equipementier.image}
                      alt={`Logo ${equipementier.pm_name}`}
                      width={64}
                      height={64}
                      className="w-16 h-16 object-contain rounded-lg border-2 border-gray-100 p-2"
                      loading="lazy"
                      decoding="async"
                      onError={(e) => {
                        const fallback = "/images/default-piece.svg";
                        // A failed fallback must not issue another request.
                        if (e.currentTarget.getAttribute("src") !== fallback) {
                          e.currentTarget.src = fallback;
                        }
                      }}
                    />
                  )}
                </div>

                <div className="min-w-0 max-w-full flex-1 break-words">
                  <h3
                    className={
                      compact
                        ? "font-semibold text-sm text-gray-900"
                        : "font-semibold text-gray-900 mb-2"
                    }
                  >
                    {equipementier.pm_name}
                  </h3>

                  {expertiseGamme && equipementier.description?.trim() && (
                    <Dialog>
                      <DialogTrigger asChild>
                        <button
                          type="button"
                          aria-label={`Découvrir l’expertise de ${equipementier.pm_name} · ${expertiseGamme}`}
                          className="absolute inset-0 flex cursor-pointer items-start justify-end rounded-lg p-2 text-blue-700 ring-1 ring-inset ring-blue-200 transition-colors hover:bg-blue-50/30 hover:ring-blue-500 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-blue-700"
                        >
                          <Info aria-hidden="true" className="size-4" />
                        </button>
                      </DialogTrigger>
                      <DialogContent
                        overlayClassName="z-[10000]"
                        closeLabel="Fermer la fiche"
                        className="z-[10001] max-h-[85dvh] overflow-y-auto bg-white text-slate-900 [&>button.absolute]:top-1 [&>button.absolute]:right-1 [&>button.absolute]:grid [&>button.absolute]:size-11 [&>button.absolute]:place-items-center"
                      >
                        <DialogHeader className="text-left">
                          <span className="pr-8 text-sm font-medium text-blue-700">
                            {expertiseGamme}
                          </span>
                          <DialogTitle className="break-words pr-6 text-xl">
                            {equipementier.pm_name}
                          </DialogTitle>
                          <DialogDescription className="whitespace-pre-line break-words pt-2 text-base leading-relaxed text-slate-700">
                            {equipementier.description.trim()}
                          </DialogDescription>
                        </DialogHeader>
                        <DialogClose asChild>
                          <Button
                            type="button"
                            variant="blue"
                            className="w-full sm:w-auto sm:justify-self-end"
                          >
                            Fermer
                          </Button>
                        </DialogClose>
                      </DialogContent>
                    </Dialog>
                  )}
                  {!expertiseGamme && equipementier.description && (
                    <p className="text-sm text-gray-600 leading-relaxed">
                      {equipementier.description}
                    </p>
                  )}
                </div>
              </div>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
});

export default EquipementiersSection;
