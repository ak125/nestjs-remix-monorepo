import { ArrowUpRight, BookOpen } from "lucide-react";
import { Link } from "react-router";

import { type BlogArticle } from "~/components/home/constants";
import { Section, SectionHeader } from "~/components/layout";

// Ressources gardées sur l'accueil par décision de l'owner (question 23, 22 déc.
// 2026) : écart nommé à P55, limité à ces deux adresses.
const RESOURCES = [
  { to: "/blog-pieces-auto/guide-achat", label: "Guides d'achat" },
  { to: "/reference-auto", label: "Références techniques" },
];

// Section « Conseils » de l'accueil (direction V9/V10, mandat KO) : quatre
// articles réels en grille. Le fichier garde son nom d'origine ; ce n'est plus
// un carrousel.
export default function BlogCarousel({
  articles,
}: {
  articles: BlogArticle[];
}) {
  const items = articles.slice(0, 4);
  if (items.length === 0) return null;

  return (
    <Section variant="white" spacing="md" id="conseils">
      <SectionHeader
        title="Conseils"
        linkText="Voir tous les conseils"
        linkHref="/blog-pieces-auto/conseils"
      />
      <ul className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-4 lg:gap-4">
        {items.map((article) => (
          <li key={article.link + article.t}>
            <Link
              to={article.link}
              className="group flex h-full min-h-24 overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-sm hover:shadow-md motion-safe:transition-shadow focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-cta-dark lg:flex-col"
            >
              <div className="flex w-24 shrink-0 items-center justify-center bg-slate-100 lg:h-36 lg:w-full">
                {article.img ? (
                  <img
                    src={article.img}
                    alt=""
                    width={400}
                    height={300}
                    loading="lazy"
                    className="h-full w-full object-contain p-2"
                  />
                ) : (
                  <BookOpen
                    aria-hidden="true"
                    className="size-8 text-slate-400"
                  />
                )}
              </div>
              <div className="flex min-w-0 flex-1 items-start justify-between gap-2 p-3 lg:p-4">
                <div className="min-w-0">
                  <p className="text-xs font-semibold uppercase tracking-wide text-slate-600">
                    {article.tag}
                  </p>
                  <h3 className="mt-1 line-clamp-3 font-heading text-sm font-semibold leading-snug text-slate-900 lg:text-base">
                    {article.t}
                  </h3>
                </div>
                <ArrowUpRight
                  aria-hidden="true"
                  className="size-4 shrink-0 text-slate-500 group-hover:text-cta-dark"
                />
              </div>
            </Link>
          </li>
        ))}
      </ul>
      <ul
        aria-label="Autres ressources"
        className="mt-3 flex flex-wrap gap-x-6 lg:mt-4"
      >
        {RESOURCES.map(({ to, label }) => (
          <li key={to}>
            <Link
              to={to}
              className="inline-flex min-h-11 items-center gap-1.5 rounded-lg text-sm font-semibold text-navy underline underline-offset-4 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-cta-dark"
            >
              {label}
              <ArrowUpRight aria-hidden="true" className="size-4 shrink-0" />
            </Link>
          </li>
        ))}
      </ul>
    </Section>
  );
}
