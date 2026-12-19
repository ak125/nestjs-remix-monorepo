/**
 * SommaireMobile — sommaire repliable de la page conseil, sous 1024 px.
 * À partir de 1024 px, le sommaire de la barre latérale (TableOfContents)
 * prend le relais. Liens d'ancre natifs : fonctionne sans JavaScript.
 */

import { ChevronDown, List } from "lucide-react";

interface SommaireMobileProps {
  sections: { title: string; anchor: string }[];
}

export function SommaireMobile({ sections }: SommaireMobileProps) {
  if (sections.length === 0) return null;

  return (
    <details className="group mb-6 rounded-xl border border-neutral-200 bg-white shadow-sm lg:hidden">
      <summary className="flex min-h-11 cursor-pointer list-none items-center gap-2 px-4 py-3 text-sm font-semibold text-navy [&::-webkit-details-marker]:[display:none]">
        <List className="h-4 w-4 shrink-0" aria-hidden="true" />
        Sommaire
        <ChevronDown
          className="ml-auto h-4 w-4 shrink-0 transition-transform group-open:rotate-180 motion-reduce:transition-none"
          aria-hidden="true"
        />
      </summary>
      <nav aria-label="Sommaire">
        <ol className="border-t border-neutral-100 px-2 py-2">
          {sections.map((section) => (
            <li key={section.anchor}>
              <a
                href={`#${section.anchor}`}
                className="flex min-h-11 items-center rounded-md px-2 py-1 text-sm text-neutral-600 hover:bg-neutral-50 hover:text-navy"
              >
                {section.title}
              </a>
            </li>
          ))}
        </ol>
      </nav>
    </details>
  );
}
