/**
 * SummarySnippet — « L'essentiel en N points », juste après le premier bloc :
 * une phrase reprise de chaque section affichée. Rien sous trois points.
 */

import { extractSummaryPoints } from "./section-blocks";
import { type GammeConseil } from "./section-config";

export function SummarySnippet({ conseil }: { conseil: GammeConseil[] }) {
  const points = extractSummaryPoints(conseil);
  if (points.length === 0) return null;

  return (
    <section
      aria-labelledby="l-essentiel"
      className="mb-4 rounded-2xl border border-neutral-100 bg-white px-4 py-5 sm:mb-6 sm:px-8 sm:py-7"
    >
      <h2
        id="l-essentiel"
        className="font-heading text-xl font-bold leading-tight text-navy sm:text-2xl"
      >
        {`L'essentiel en ${points.length} points`}
      </h2>
      <ol className="mt-4 divide-y divide-neutral-100">
        {points.map((point, index) => (
          <li
            key={point.label}
            className="flex items-start gap-3 py-3 sm:gap-4"
          >
            <span
              aria-hidden="true"
              className="flex size-9 shrink-0 items-center justify-center rounded-lg bg-neutral-50 font-mono text-sm text-navy"
            >
              {index + 1}
            </span>
            <div className="min-w-0">
              <p className="text-sm font-semibold text-navy">{point.label}</p>
              <p className="leading-relaxed text-neutral-800">{point.text}</p>
            </div>
          </li>
        ))}
      </ol>
    </section>
  );
}
