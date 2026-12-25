/**
 * SourcesDisclaimer — pied d'article : signature, date et réserve d'usage.
 */

import { FileText } from "lucide-react";

interface SourcesDisclaimerProps {
  /** Signatures reçues par section, citées une seule fois pour la page. */
  sources: string[];
  meta: string;
  /** La page donne une valeur de couple ou d'intervalle. */
  hasValues: boolean;
}

export function SourcesDisclaimer({
  sources,
  meta,
  hasValues,
}: SourcesDisclaimerProps) {
  return (
    <div className="my-6 flex items-start gap-2 text-sm text-neutral-600">
      <FileText aria-hidden="true" className="mt-0.5 size-4 shrink-0" />
      <div className="space-y-1">
        <p>
          {sources.length > 0 && <>Sources&nbsp;: {sources.join(" · ")}. </>}
          {meta}
        </p>
        <p>
          {hasValues
            ? "Les valeurs de couple et les intervalles de remplacement sont donnés à titre indicatif. Seules les valeurs du constructeur de votre véhicule font foi\u{a0}: consultez son manuel ou un professionnel avant toute intervention."
            : "Consultez le manuel de votre véhicule ou un professionnel qualifié avant toute intervention."}
        </p>
      </div>
    </div>
  );
}
