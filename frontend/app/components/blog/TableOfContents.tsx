import { ChevronRight } from "lucide-react";
import { useState, useEffect } from "react";

export interface TOCSection {
  level: number;
  title: string;
  anchor: string;
}

interface TableOfContentsProps {
  sections: TOCSection[];
  className?: string;
}

function readingOffset(navigation: Element | null) {
  // Sur mobile, seule la barre principale reste fixe. Navbar publie sa hauteur.
  const navbar =
    parseFloat(
      document.documentElement.style.getPropertyValue("--navbar-height"),
    ) || 0;
  const blog =
    navigation && window.getComputedStyle(navigation).position === "sticky"
      ? navigation.getBoundingClientRect().height
      : 0;
  return Math.max(navbar, blog) + 16;
}

/**
 * 📑 TableOfContents - Sommaire interactif avec scroll spy
 * Suit automatiquement la position de lecture et permet la navigation
 */
export function TableOfContents({
  sections,
  className = "",
}: TableOfContentsProps) {
  const [activeSection, setActiveSection] = useState<string>("");
  const [scrollPercent, setScrollPercent] = useState(0);

  useEffect(() => {
    const targets = sections
      .map(({ anchor }) => document.getElementById(anchor))
      .filter((target): target is HTMLElement => target !== null);
    const navigation = document.querySelector("[data-blog-navigation]");
    let frame = 0;
    const update = () => {
      frame = 0;
      const { scrollTop, scrollHeight, clientHeight } =
        document.documentElement;
      const distance = scrollHeight - clientHeight;
      const offset = readingOffset(navigation);
      let current = "";
      for (const target of targets) {
        if (target.getBoundingClientRect().top <= offset + 8)
          current = target.id;
      }
      setActiveSection(current);
      setScrollPercent(
        distance > 0
          ? Math.min(100, Math.round((scrollTop * 100) / distance))
          : 0,
      );
    };
    const schedule = () => {
      if (!frame) frame = requestAnimationFrame(update);
    };
    window.addEventListener("scroll", schedule, { passive: true });
    window.addEventListener("resize", schedule);
    update();
    return () => {
      window.removeEventListener("scroll", schedule);
      window.removeEventListener("resize", schedule);
      cancelAnimationFrame(frame);
    };
  }, [sections]);

  const handleClick = (anchor: string) => {
    const element = document.getElementById(anchor);
    if (!element) return;
    const offset = readingOffset(
      document.querySelector("[data-blog-navigation]"),
    );
    window.scrollTo({
      top: window.scrollY + element.getBoundingClientRect().top - offset,
      behavior: window.matchMedia("(prefers-reduced-motion: reduce)").matches
        ? "instant"
        : "smooth",
    });
  };

  if (sections.length === 0) return null;

  return (
    <nav
      className={`bg-white rounded-lg shadow-lg lg:max-h-[calc(100dvh-11rem)] lg:overflow-y-auto ${className}`}
    >
      <div className="p-6">
        <h3 className="text-lg font-semibold flex items-center gap-2 mb-4 text-gray-900">
          📑 Sommaire
        </h3>
        <div className="space-y-2">
          {sections.map((section) => {
            const isActive = activeSection === section.anchor;
            const isH2 = section.level === 2;

            return (
              <button
                key={section.anchor}
                type="button"
                aria-current={isActive ? "location" : undefined}
                onClick={() => handleClick(section.anchor)}
                className={`w-full text-left text-sm transition-all duration-200 ${isH2 ? "font-medium text-gray-900" : "ml-4 text-gray-600"} ${isActive ? "text-primary font-semibold bg-primary/10 -ml-2 pl-2 py-1 rounded-r-lg border-primary" : "hover:text-blue-600 hover:bg-gray-50 -ml-2 pl-2 py-1 rounded-r-lg"}`}
              >
                <span className="flex items-center gap-2">
                  {isActive && <ChevronRight className="w-4 h-4 shrink-0" />}
                  <span className="line-clamp-2">{section.title}</span>
                </span>
              </button>
            );
          })}
        </div>

        {/* Progress bar — scroll réel */}
        <div className="mt-6 pt-4 border-t border-gray-200">
          <div className="flex items-center justify-between text-xs text-gray-500 mb-2">
            <span>Progression</span>
            <span className="tabular-nums font-medium text-gray-700">
              {scrollPercent} %
            </span>
          </div>
          <div className="w-full bg-gray-200 rounded-full h-1.5">
            <div
              className="bg-primary h-1.5 rounded-full transition-all duration-150 ease-out"
              style={{ width: `${scrollPercent}%` }}
            />
          </div>
        </div>
      </div>
    </nav>
  );
}
