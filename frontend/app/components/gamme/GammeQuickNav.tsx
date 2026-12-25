import { Award, BookOpen, Car, HelpCircle, ShieldCheck } from "lucide-react";

// Ordre = ordre des sections de la page R1 (variante C ; même suite que la liste ci-dessous)
const SECTIONS = [
  { id: "bien-choisir", label: "Bien choisir", icon: ShieldCheck },
  // Libellé fourni par la page : il suit le contenu affiché (buildOfferLabels).
  { id: "qualite-prix", label: "", icon: Award },
  { id: "faq", label: "FAQ", icon: HelpCircle },
  { id: "reference", label: "Véhicule", icon: Car },
  { id: "aller-plus-loin", label: "Voir aussi", icon: BookOpen },
];

export default function GammeQuickNav({
  hasChoice = true,
  hasFaq = true,
  hasMore = true,
  offerLabel,
}: {
  hasChoice?: boolean;
  hasFaq?: boolean;
  /** « Aller plus loin » est affiché. */
  hasMore?: boolean;
  /** Bouton du bloc « marques » ; null quand le bloc n'est pas affiché. */
  offerLabel: string | null;
}) {
  return (
    <nav
      aria-label="Navigation rapide"
      className="bg-white border-b border-slate-100 py-3"
    >
      <div className="max-w-7xl mx-auto px-page">
        <div className="flex items-center gap-2 overflow-x-auto lg:justify-center scrollbar-hide">
          {/* Cibles tactiles ≥ 44 px (min-h-11) ; survol sans déplacement si reduced-motion (complément 2) */}
          {SECTIONS.filter(
            (s) =>
              (s.id !== "bien-choisir" || hasChoice) &&
              (s.id !== "qualite-prix" || offerLabel) &&
              (s.id !== "faq" || hasFaq) &&
              (s.id !== "aller-plus-loin" || hasMore),
          ).map((s) => {
            const Icon = s.icon;
            return (
              <button
                key={s.id}
                type="button"
                onClick={(event) => {
                  // Défilement instantané si l'utilisateur demande moins d'animations (complément 3).
                  // « instant » et non « auto » : root.tsx (useScrollBehavior) met scroll-behavior: smooth sur <html>.
                  const reduce = window.matchMedia(
                    "(prefers-reduced-motion: reduce)",
                  ).matches;
                  const target = document.getElementById(s.id);
                  if (!target) return;
                  // Les sections hors écran ne mesurent que 700 px tant que le
                  // navigateur ignore leur contenu. Mesurer le chemin avant le
                  // saut demandé, sans alourdir le premier affichage de R1.
                  const page =
                    event.currentTarget.closest("nav")?.parentElement;
                  for (const section of page?.querySelectorAll<HTMLElement>(
                    ":scope > .cv-auto",
                  ) ?? []) {
                    section.style.contentVisibility = "visible";
                    if (section.contains(target)) break;
                  }
                  // Sur un trajet long, des images intermédiaires peuvent
                  // disparaître en cours d’animation et déplacer la cible.
                  const far =
                    Math.abs(target.getBoundingClientRect().top) >
                    window.innerHeight;
                  target.scrollIntoView({
                    behavior: reduce || far ? "instant" : "smooth",
                    block: "start",
                  });
                }}
                className="flex items-center gap-1.5 min-h-11 px-4 py-2 bg-white border border-slate-200 rounded-[18px] text-[12px] font-semibold text-blue-900 whitespace-nowrap shadow-sm hover:border-blue-200 hover:text-blue-600 hover:bg-blue-50 hover:-translate-y-0.5 transition-all cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-primary motion-reduce:transition-none motion-reduce:hover:translate-y-0"
              >
                <Icon size={13} aria-hidden="true" />{" "}
                {s.id === "qualite-prix" ? offerLabel : s.label}
              </button>
            );
          })}
        </div>
      </div>
    </nav>
  );
}
