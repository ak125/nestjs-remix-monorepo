/**
 * GuideFaq — Dedicated S8 FAQ accordion with schema.org-friendly markup.
 * Uses native <details>/<summary> from the HTML content, styled for the guide design system.
 */

import { HelpCircle } from "lucide-react";
import {
  type GammeConseil,
  normalizeFaqHtml,
} from "~/components/blog/conseil/section-config";
import { HtmlContent } from "~/components/seo/HtmlContent";
import { GuideCard } from "./GuideCard";

interface GuideFaqProps {
  section: GammeConseil;
}

export function GuideFaq({ section }: GuideFaqProps) {
  const html = normalizeFaqHtml(section.content);

  return (
    <GuideCard
      title={section.title}
      anchor={section.anchor}
      icon={HelpCircle}
      label="Questions fréquentes"
      tone="navy"
      bodyBg="bg-neutral-50"
      sources={section.sources}
    >
      <div className="faq-accordion space-y-3">
        <HtmlContent
          html={html}
          className={`text-sm text-neutral-600 leading-relaxed [&_details]:rounded-lg [&_details]:border [&_details]:border-neutral-200 [&_details]:bg-white [&_details]:overflow-hidden [&_details]:transition-all motion-reduce:[&_details]:transition-none [&_details[open]]:shadow-sm [&_details[open]]:border-navy/40 [&_summary]:cursor-pointer [&_summary]:min-h-11 [&_summary]:px-4 [&_summary]:py-3 [&_summary]:flex [&_summary]:items-center [&_summary]:gap-2 [&_summary]:font-medium [&_summary]:text-navy [&_summary]:hover:bg-neutral-50 [&_summary]:transition-colors [&_summary]:list-none [&_summary::-webkit-details-marker]:hidden [&_details>p]:px-4 [&_details>p]:pb-4 [&_details>p]:pt-0 [&_details>p]:text-neutral-600 [&_details>p]:leading-relaxed [&_details>p]:border-t [&_details>p]:border-neutral-100 [&_details>p]:mt-0 [&_details>p]:pt-3 [&_a]:text-cta-700 [&_a]:underline [&_a]:underline-offset-2 [&_a:hover]:text-cta-800 [&_strong]:font-semibold [&_strong]:text-navy`}
          trackLinks={true}
        />
      </div>
    </GuideCard>
  );
}
