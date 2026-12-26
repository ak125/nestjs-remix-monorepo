/**
 * GuideFaq — Dedicated S8 FAQ accordion with schema.org-friendly markup.
 * Uses native <details>/<summary> from the HTML content, styled for the guide design system.
 */

import { ChevronsUpDown, HelpCircle } from "lucide-react";
import { useEffect, useRef, useState } from "react";
import {
  type GammeConseil,
  normalizeFaqHtml,
} from "~/components/blog/conseil/section-config";
import { HtmlContent } from "~/components/seo/HtmlContent";
import { IconBadge, PROSE, sectionCard, topicIcon } from "./GuideBlocks";
import { GuideCard } from "./GuideCard";

const ACCORDION = `${PROSE} [&_details]:border-b [&_details]:border-neutral-100 [&_details:last-of-type]:border-b-0
  [&_summary]:flex [&_summary]:min-h-14 [&_summary]:cursor-pointer [&_summary]:list-none [&_summary]:items-center [&_summary]:gap-4 [&_summary]:py-3 [&_summary]:font-heading [&_summary]:font-bold [&_summary]:text-navy [&_summary:hover]:text-secondary
  [&_summary::-webkit-details-marker]:hidden [&_summary_h3]:m-0 [&_summary_h3]:flex-1 [&_summary_h3]:text-base
  [&_summary]:after:flex [&_summary]:after:size-7 [&_summary]:after:shrink-0 [&_summary]:after:items-center [&_summary]:after:justify-center [&_summary]:after:rounded-full [&_summary]:after:bg-navy-50 [&_summary]:after:text-lg [&_summary]:after:text-secondary [&_summary]:after:content-['+'] [&_details[open]>summary]:after:content-['−']
  [&_details>:not(summary)]:pb-4 sm:[&_details>:not(summary)]:pl-15`;

// Décoration de la question seule, sans modifier les réponses ni le balisage FAQPage.
function summaryIcon(text: string) {
  return <IconBadge icon={topicIcon(text, HelpCircle)} />;
}

export function GuideFaq({ section }: { section: GammeConseil }) {
  const html = normalizeFaqHtml(section.content);
  const count = html.match(/<summary\b/gi)?.length ?? 0;
  const content = useRef<HTMLDivElement>(null);
  /** Toutes les questions sont ouvertes, une à une ou par le bouton. */
  const [allOpen, setAllOpen] = useState(false);

  // « toggle » ne remonte pas : il se lit en descendant vers la question.
  useEffect(() => {
    const box = content.current;
    if (!box) return;
    const sync = () => {
      const items = [...box.querySelectorAll("details")];
      setAllOpen(items.length > 0 && items.every((item) => item.open));
    };
    sync();
    box.addEventListener("toggle", sync, true);
    return () => box.removeEventListener("toggle", sync, true);
  }, [html]);

  function toggleAll() {
    content.current?.querySelectorAll("details").forEach((item) => {
      item.open = !allOpen;
    });
    setAllOpen(!allOpen);
  }

  const card = sectionCard(section);
  return (
    <GuideCard
      {...card}
      label={
        count > 1 && card.label
          ? `${card.label} · ${count} questions`
          : card.label
      }
      action={
        count > 1 ? (
          <button
            type="button"
            onClick={toggleAll}
            className="inline-flex min-h-11 shrink-0 cursor-pointer items-center gap-2 rounded-lg border border-white/30 bg-white/10 px-3 text-sm font-semibold hover:bg-white/20 focus-visible:ring-2 focus-visible:ring-white"
          >
            <ChevronsUpDown
              aria-hidden="true"
              className="hidden size-4 sm:block"
            />
            {allOpen ? "Tout replier" : "Tout déplier"}
          </button>
        ) : undefined
      }
    >
      <div ref={content}>
        <HtmlContent
          mode="guide-faq"
          summaryIcon={summaryIcon}
          html={html}
          className={ACCORDION}
        />
      </div>
    </GuideCard>
  );
}
