/**
 * ConseilSections — Dispatcher for S1-S8 conseil sections.
 * Routes each sectionType to its Guide design system component.
 * Fallback: reading card for S1, S2, S3 (and any future types).
 */

import { useState } from "react";
import {
  GuideChecklist,
  GuideErrors,
  GuideFaq,
  GuideParts,
  GuideSteps,
  GuideText,
  MiniDiagnosticTable,
  SoftCTA,
} from "~/components/guide";
import { annotateGlossaryTerms } from "~/components/guide/GlossaryTooltip";
import { GarageCallout } from "./GarageCallout";
import { type GammeConseil } from "./section-config";
import { SummarySnippet } from "./SummarySnippet";

interface ConseilSectionsProps {
  sections: GammeConseil[];
  pgAlias?: string;
  pgId?: number;
  /** Cible de l'encart « guide d'achat », décidée par le backend (ADR-103 D5) ; null = pas d'encart. */
  buyingGuideHref?: string | null;
}

export function ConseilSections({
  sections,
  pgAlias,
  pgId,
  buyingGuideHref,
}: ConseilSectionsProps) {
  // Montage choisi par le lecteur : un seul choix pour la dépose, la pose et les contrôles.
  const [mounting, setMounting] = useState<string>();
  const firstChoice = sections.findIndex((section) =>
    section.content.includes("<section data-mounting"),
  );

  function renderSection(section: GammeConseil, index: number) {
    const choice = {
      name: mounting,
      onChange: setMounting,
      linked: index > firstChoice,
    };
    switch (section.sectionType) {
      case "S1":
      case "S2":
        return <GuideText section={section} />;
      case "S2_DIAG":
        return <MiniDiagnosticTable section={section} />;
      case "S4_DEPOSE":
      case "S4_REPOSE":
        return <GuideSteps section={section} choice={choice} />;
      case "S5":
        return <GuideErrors section={section} />;
      case "S6":
        return <GuideChecklist section={section} choice={choice} />;
      case "S_GARAGE":
        return <GarageCallout section={section} />;
      case "S7":
        return (
          <GuideParts
            showCatalogue={false}
            section={section}
            pgAlias={pgAlias}
            pgId={pgId}
          />
        );
      case "S8":
        return <GuideFaq section={section} />;
      default:
        return (
          <GuideText
            section={{
              ...section,
              content: annotateGlossaryTerms(section.content),
            }}
          >
            {section.sectionType === "S3" && pgAlias && pgId && (
              <div className="mt-3 flex flex-col items-start [&>a]:min-h-11 [&>a]:text-secondary">
                <SoftCTA
                  label="Vérifier la compatibilité avec votre véhicule"
                  href={`/pieces/${pgAlias}-${pgId}.html`}
                  variant="inline"
                />
                {buyingGuideHref && (
                  <SoftCTA
                    label="Consulter notre guide d'achat complet"
                    href={buyingGuideHref}
                    variant="inline"
                  />
                )}
              </div>
            )}
          </GuideText>
        );
    }
  }

  return (
    <>
      {sections.map((section, index) => (
        <div key={index}>
          {renderSection(section, index)}
          {index === 0 && <SummarySnippet conseil={sections} />}
        </div>
      ))}
    </>
  );
}
