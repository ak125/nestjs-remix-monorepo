/**
 * Sommaire numéroté de la page conseil : repliable sous 1024 px, fixe à côté de
 * l'article au-delà. Liens d'ancre natifs : fonctionne sans JavaScript, qui
 * n'ajoute que le repère de la section lue.
 */

import { ChevronDown, List } from "lucide-react";
import { useEffect, useState } from "react";

interface SommaireProps {
  sections: { title: string; anchor: string; number?: number }[];
  variant: "mobile" | "desktop";
}

function useCurrentAnchor(sections: SommaireProps["sections"], on: boolean) {
  const [current, setCurrent] = useState<string>();
  const anchors = sections.map((section) => section.anchor).join(" ");
  useEffect(() => {
    if (!on) return;
    const targets = anchors
      .split(" ")
      .map((anchor) => document.getElementById(anchor))
      .filter((el) => el !== null);
    const passed = new Set<string>();
    // La marge haute couvre tout le document : une section compte dès que son
    // début a franchi 40 % de l'écran, même après un saut en haut de page.
    const observer = new IntersectionObserver(
      (entries) => {
        for (const { target, isIntersecting } of entries) {
          if (isIntersecting) passed.add(target.id);
          else passed.delete(target.id);
        }
        setCurrent(targets.filter((el) => passed.has(el.id)).pop()?.id);
      },
      { rootMargin: "1000000px 0px -60% 0px" },
    );
    targets.forEach((el) => observer.observe(el));
    return () => observer.disconnect();
  }, [anchors, on]);
  return current ?? sections[0]?.anchor;
}

export function Sommaire({ sections, variant }: SommaireProps) {
  const desktop = variant === "desktop";
  const current = useCurrentAnchor(sections, desktop);
  if (sections.length === 0) return null;

  const links = (
    <ol className="p-2">
      {sections.map(({ title, anchor, number }) => (
        <li key={anchor}>
          <a
            href={"#" + anchor}
            aria-current={
              desktop && anchor === current ? "location" : undefined
            }
            className="flex min-h-11 items-center gap-3 rounded-lg px-3 py-1.5 text-sm font-medium text-navy hover:bg-neutral-50 focus-visible:ring-2 focus-visible:ring-secondary aria-[current]:bg-cta-100 aria-[current]:font-semibold"
          >
            {number && (
              <span
                aria-hidden="true"
                className="font-mono text-xs text-neutral-500"
              >
                {String(number).padStart(2, "0")}
              </span>
            )}
            {title}
          </a>
        </li>
      ))}
    </ol>
  );
  const box = "rounded-2xl border border-neutral-100 bg-white";
  const heading =
    "flex min-h-12 items-center gap-3 px-4 font-heading text-lg font-bold text-navy";

  if (desktop)
    return (
      <nav
        aria-label="Sommaire"
        className={`hidden max-h-[calc(100vh-6rem)] overflow-y-auto lg:block ${box}`}
      >
        <p className={`${heading} border-b border-neutral-100`}>
          <List aria-hidden="true" className="size-5" />
          Sommaire
        </p>
        {links}
      </nav>
    );
  return (
    <details className={`group mb-4 lg:hidden ${box}`}>
      <summary
        className={`${heading} cursor-pointer list-none [&::-webkit-details-marker]:hidden`}
      >
        <List aria-hidden="true" className="size-5" />
        Sommaire
        <ChevronDown
          aria-hidden="true"
          className="ml-auto size-5 transition-transform group-open:rotate-180 motion-reduce:transition-none"
        />
      </summary>
      <nav aria-label="Sommaire" className="border-t border-neutral-100">
        {links}
      </nav>
    </details>
  );
}
