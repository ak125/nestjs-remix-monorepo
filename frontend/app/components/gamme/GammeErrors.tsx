import { AlertTriangle, X } from "lucide-react";
import { Reveal, Section } from "~/components/layout";

interface GammeErrorsProps {
  errors?: string[];
  gammeName?: string;
  /** Texte éditorial de la gamme, déjà assaini par extractEditorialBlocks */
  editorial?: string[];
}

const DEFAULT_ERRORS = [
  "Confondre deux motorisations proches",
  "Ignorer case D.2 carte grise",
  "Modèle sans vérifier type",
  "Sans comparer réf. OE",
];

export default function GammeErrors({
  errors,
  gammeName: _gammeName,
  editorial = [],
}: GammeErrorsProps) {
  const items = errors || DEFAULT_ERRORS;
  if (!items.length && !editorial.length) return null;
  // Trois conseils tiennent sur une ligne, sans case vide.
  const columns = items.length === 3 ? "lg:grid-cols-3" : "lg:grid-cols-2";

  return (
    <Section variant="slate">
      <div className="flex items-center gap-2.5 mb-5 sm:mb-6">
        <div className="w-9 h-9 lg:w-10 lg:h-10 rounded-lg bg-red-50 flex items-center justify-center">
          <AlertTriangle
            size={17}
            className="text-red-500"
            aria-hidden="true"
          />
        </div>
        <h3 className="text-lg font-semibold text-slate-800">
          Erreurs à éviter
        </h3>
      </div>

      {editorial.length > 0 && (
        <div className="gamme-editorial text-sm text-slate-600 leading-relaxed space-y-3 mb-5 [&_a]:underline [&_a]:underline-offset-2">
          {editorial.map((block, i) => (
            <div key={i} dangerouslySetInnerHTML={{ __html: block }} />
          ))}
        </div>
      )}

      <div className={`flex flex-col gap-2.5 lg:grid ${columns} lg:gap-3`}>
        {items.map((e, i) => (
          <Reveal key={i} delay={i * 60}>
            <div className="flex items-center gap-3 bg-white border border-red-100 rounded-[18px] px-4 py-3.5 shadow-[0_6px_18px_rgba(15,23,42,0.05)] hover:border-red-200 hover:shadow-lg transition-all group">
              <div className="w-8 h-8 rounded-lg bg-red-50 flex items-center justify-center shrink-0 group-hover:bg-red-500 transition-colors">
                <X
                  size={14}
                  className="text-red-500 group-hover:text-white transition-colors"
                  aria-hidden="true"
                />
              </div>
              <span className="text-[13px] text-slate-700 font-normal leading-snug font-body">
                {e}
              </span>
            </div>
          </Reveal>
        ))}
      </div>
    </Section>
  );
}
