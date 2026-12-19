/**
 * SummarySnippet — "L'essentiel en N points"
 * Featured snippet block: numbered summary from conseil sections.
 * Placed after S1, before the lead. Only renders with >= 3 points.
 */

import { ListOrdered } from "lucide-react";
import { type GammeConseil, extractSummaryPoints } from "./section-config";

interface SummarySnippetProps {
  conseil: GammeConseil[] | null;
}

export function SummarySnippet({ conseil }: SummarySnippetProps) {
  const points = extractSummaryPoints(conseil);
  if (points.length === 0) return null;

  return (
    <div className="mb-8 rounded-xl border border-neutral-200 bg-white overflow-hidden shadow-sm">
      <div className="flex items-center gap-2 px-4 sm:px-5 py-3 bg-neutral-50 border-b border-neutral-200">
        <ListOrdered className="w-5 h-5 text-navy" />
        <h2 className="text-base font-bold text-navy">
          L&apos;essentiel en {points.length} points
        </h2>
      </div>
      <ol className="px-4 sm:px-5 py-4 space-y-3">
        {points.map((point, i) => (
          <li key={i} className="flex items-start gap-3">
            <span className="shrink-0 w-7 h-7 rounded-full bg-navy text-white text-sm font-bold flex items-center justify-center mt-0.5">
              {i + 1}
            </span>
            <div>
              <span className="text-[10px] font-semibold uppercase tracking-widest text-neutral-400">
                {point.label}
              </span>
              <p className="text-sm text-neutral-600 leading-relaxed">
                {point.text}
              </p>
            </div>
          </li>
        ))}
      </ol>
    </div>
  );
}
