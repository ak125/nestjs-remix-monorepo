/**
 * SourcesDisclaimer — static footer line displayed below conseil sections.
 */

import { FileText } from "lucide-react";

export function SourcesDisclaimer() {
  return (
    <div className="mt-8 pt-6 border-t border-gray-200">
      <div className="flex items-start gap-2 text-xs text-gray-400">
        <FileText className="w-3.5 h-3.5 shrink-0 mt-0.5" />
        <p>
          Les valeurs de couple et les intervalles de remplacement sont donnés à
          titre indicatif. Seules les valeurs du constructeur de votre véhicule
          font foi : consultez son manuel ou un professionnel avant toute
          intervention.
        </p>
      </div>
    </div>
  );
}
