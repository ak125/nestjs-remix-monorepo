/**
 * BlogSearchBar — Barre de recherche + filtre type
 */
import { Search } from "lucide-react";
import { useState, useEffect, useRef } from "react";
import { Form, Link, useFetcher } from "react-router";
import { Button } from "~/components/ui/button";
import { Input } from "~/components/ui/input";
import { type loader } from "~/routes/blog-pieces-auto._index";
import { getTypeLabel } from "./blog-helpers";

interface BlogSearchBarProps {
  searchQuery: string;
  selectedType: string;
}

export function BlogSearchBar({
  searchQuery,
  selectedType,
}: BlogSearchBarProps) {
  const { load, data } = useFetcher<typeof loader>();
  const [query, setQuery] = useState(searchQuery);
  const [type, setType] = useState(selectedType);
  const [open, setOpen] = useState(false);
  const input = useRef<HTMLInputElement>(null);
  const list = useRef<HTMLUListElement>(null);
  const term = query.trim();
  const params = new URLSearchParams({ q: term, type }).toString();
  const suggest = open && term.length >= 3;
  useEffect(() => {
    if (!suggest) return;
    const timer = setTimeout(() => {
      void load("/blog-pieces-auto?" + params);
    }, 300);
    return () => clearTimeout(timer);
  }, [suggest, params, load]);
  const matches =
    suggest &&
    data?.searchParams.query === term &&
    (data.searchParams.type ?? "") === type
      ? data.search?.results.slice(0, 5)
      : undefined;
  return (
    <section className="py-6 bg-white border-b">
      <div className="container mx-auto px-4">
        <div className="max-w-5xl mx-auto">
          <div className="bg-slate-50 rounded-xl p-4 border border-gray-200">
            <Form
              method="get"
              onSubmit={() => setOpen(false)}
              className="flex flex-col md:flex-row md:items-start gap-3"
            >
              <div
                className="flex-1 relative min-w-0"
                onBlur={(event) => {
                  if (!event.currentTarget.contains(event.relatedTarget))
                    setOpen(false);
                }}
                onKeyDown={(event) => {
                  if (event.key === "Escape") {
                    setOpen(false);
                    input.current?.focus();
                    return;
                  }
                  if (
                    !matches?.length ||
                    !["ArrowDown", "ArrowUp"].includes(event.key)
                  )
                    return;
                  const links = Array.from(
                    list.current?.querySelectorAll("a") ?? [],
                  );
                  const index = links.findIndex(
                    (link) => link === document.activeElement,
                  );
                  event.preventDefault();
                  if (event.key === "ArrowDown")
                    links[(index + 1) % links.length]?.focus();
                  else if (index > 0) links[index - 1]?.focus();
                  else input.current?.focus();
                }}
              >
                <div className="relative">
                  <Search
                    aria-hidden="true"
                    className="pointer-events-none absolute left-4 top-1/2 transform -translate-y-1/2 text-gray-400 w-5 h-5"
                  />
                  <Input
                    ref={input}
                    autoComplete="off"
                    onChange={(event) => {
                      setQuery(event.target.value);
                      setOpen(true);
                    }}
                    onClick={() => {
                      if (term !== searchQuery) setOpen(true);
                    }}
                    name="q"
                    maxLength={120}
                    type="text"
                    defaultValue={searchQuery}
                    aria-label="Rechercher dans le blog"
                    placeholder="Titre, pièce ou constructeur"
                    className="w-full pl-12 pr-4 py-4 rounded-xl border-0 text-gray-900 bg-white/90 focus:bg-white focus:ring-2 focus:ring-blue-500 transition-all text-lg"
                  />
                </div>
                {!!matches?.length && (
                  <ul
                    ref={list}
                    aria-label="Suggestions du blog"
                    className="mt-2 divide-y rounded-lg bg-white border"
                  >
                    {matches.map((item) => (
                      <li key={item.href}>
                        <Link
                          className="block px-3 py-2 hover:bg-blue-50 focus:bg-blue-50 focus-visible:ring-2"
                          to={item.href}
                          state={{ blogSearch: "?" + params }}
                        >
                          <span className="block text-xs text-slate-600">
                            {getTypeLabel(item.type)}
                          </span>
                          <span className="text-sm font-medium text-blue-800">
                            {item.title}
                          </span>
                        </Link>
                      </li>
                    ))}
                  </ul>
                )}
              </div>

              <select
                onChange={(event) => {
                  setType(event.target.value);
                  setOpen(false);
                }}
                name="type"
                defaultValue={selectedType}
                aria-label="Type de contenu"
                className="min-w-0 px-6 py-4 rounded-xl border-0 text-gray-900 bg-white/90 focus:bg-white focus:ring-2 focus:ring-blue-500 transition-all"
              >
                <option value="">Tous les types</option>
                <option value="advice">Conseils</option>
                <option value="guide">Guides</option>
                <option value="constructeur">Constructeurs</option>
                <option value="glossaire">Glossaire</option>
              </select>

              <Button
                type="submit"
                size="lg"
                className="bg-gradient-to-r from-orange-500 to-orange-600 hover:from-orange-600 hover:to-orange-700 px-8 py-4 rounded-xl text-lg font-semibold"
              >
                <Search className="w-5 h-5 mr-2" />
                Rechercher
              </Button>
            </Form>
          </div>
        </div>
      </div>
    </section>
  );
}
