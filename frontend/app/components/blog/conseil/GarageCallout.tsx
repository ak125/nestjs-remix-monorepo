/**
 * GarageCallout — "Quand c'est mieux d'aller au garage"
 * Renders S_GARAGE sections in the shared guide card (en-tête navy).
 */

import { Car, Wrench } from "lucide-react";
import { GuideCard } from "~/components/guide/GuideCard";
import { HtmlContent } from "~/components/seo/HtmlContent";
import { type GammeConseil } from "./section-config";

interface GarageCalloutProps {
  section: GammeConseil;
}

export function GarageCallout({ section }: GarageCalloutProps) {
  return (
    <GuideCard
      title={section.title}
      anchor={section.anchor}
      icon={Car}
      label="Quand aller au garage"
      tone="navy"
    >
      <div className="inline-flex items-center gap-1.5 px-3 py-1 bg-neutral-50 border border-neutral-200 rounded-full text-xs font-semibold text-navy mb-4">
        <Wrench className="w-3 h-3" />
        Conseil professionnel
      </div>
      <HtmlContent
        html={section.content}
        className="text-sm text-neutral-600 leading-relaxed
          [&_p]:mb-3 [&_strong]:font-bold [&_strong]:text-navy
          [&_ul]:list-disc [&_ul]:pl-5 [&_li]:mb-1"
        trackLinks={true}
      />
    </GuideCard>
  );
}
