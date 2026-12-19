/**
 * GuideChecklist — "Avant de commencer" (S1) or "Après montage" (S6).
 * variant="before" → liste d'information, s1-prose
 * variant="after" → liste de contrôle à copier, rodage-prose
 */

import { Info, ClipboardCheck, Clipboard, Check } from "lucide-react";
import { useState } from "react";
import { toast } from "sonner";
import {
  type GammeConseil,
  stripHtml,
} from "~/components/blog/conseil/section-config";
import { HtmlContent } from "~/components/seo/HtmlContent";
import { GuideCard } from "./GuideCard";

interface GuideChecklistProps {
  section: GammeConseil;
  variant: "before" | "after";
}

const CONFIG = {
  before: {
    icon: Info,
    label: "Avant de commencer",
    bodyBg: "bg-white",
    proseClass: "s1-prose",
    htmlClass: `text-sm text-neutral-600 leading-relaxed
      [&_p]:mb-3 [&_a]:text-cta-700 [&_a]:underline [&_a]:underline-offset-2 [&_a:hover]:text-cta-800
      [&_strong]:font-semibold [&_strong]:text-navy`,
  },
  after: {
    icon: ClipboardCheck,
    label: "Après montage",
    bodyBg: "bg-neutral-50",
    proseClass: "rodage-prose",
    htmlClass: `text-sm text-neutral-600 leading-relaxed
      [&_p]:mb-3 [&_strong]:font-semibold [&_strong]:text-navy`,
  },
} as const;

export function GuideChecklist({ section, variant }: GuideChecklistProps) {
  const c = CONFIG[variant];
  const [copied, setCopied] = useState(false);

  const handleCopy = () => {
    const text = stripHtml(section.content);
    navigator.clipboard.writeText(text);
    setCopied(true);
    toast.success("Checklist copiée !", { duration: 2000 });
    setTimeout(() => setCopied(false), 2000);
  };

  return (
    <GuideCard
      title={section.title}
      anchor={section.anchor}
      icon={c.icon}
      label={c.label}
      tone="navy"
      bodyBg={c.bodyBg}
      sources={section.sources}
      subHeader={
        variant === "after" ? (
          <div className="flex justify-end px-4 sm:px-5 py-2 bg-neutral-50 border-b border-neutral-100">
            <button
              type="button"
              onClick={handleCopy}
              className="inline-flex min-h-11 items-center gap-1.5 px-3 py-1.5 text-xs font-medium text-navy bg-white border border-neutral-200 rounded-md hover:bg-neutral-50 transition-colors motion-reduce:transition-none"
            >
              {copied ? (
                <Check className="w-3.5 h-3.5" />
              ) : (
                <Clipboard className="w-3.5 h-3.5" />
              )}
              {copied ? "Copié !" : "Copier la checklist"}
            </button>
          </div>
        ) : undefined
      }
    >
      <div className={c.proseClass}>
        <HtmlContent
          html={section.content}
          className={c.htmlClass}
          trackLinks={true}
        />
      </div>
    </GuideCard>
  );
}
