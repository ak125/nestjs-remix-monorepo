import { SearchCheck } from "lucide-react";
import { Link } from "react-router";

/**
 * Diagnostic proposé au-dessus du sélecteur, sur le fond navy du haut de page R1.
 * Sur mobile, une seule ligne de 44 px : à 390×844 le sélecteur finit au ras de
 * la barre du bas, une ligne de plus en cacherait les boutons.
 */
export default function GammeDiagnosticCTA() {
  return (
    <div className="mb-1.5 flex items-center justify-between gap-2 px-2 text-white sm:mb-4 sm:gap-6 sm:rounded-2xl sm:border sm:border-white/20 sm:bg-white/5 sm:p-4">
      <div className="min-w-0">
        <h2 className="font-heading text-sm font-bold leading-tight sm:text-lg">
          Comprendre un symptôme
        </h2>
        <p className="mt-1 hidden text-sm leading-relaxed text-slate-200 sm:block">
          Un bruit, un voyant, un changement de comportement ? Le diagnostic
          vous oriente avant l’achat, sans confirmer une panne ni choisir une
          pièce à votre place. Gratuit, 2 min.
        </p>
      </div>
      {/* Un seul élément interactif : le lien stylé en bouton (un <button> dans un <a> est invalide).
          Fond cta, texte navy, survol cta-hover : jetons du design system (principe P44,
          compléments 6 et 18). */}
      <Link
        to="/diagnostic-auto"
        className="no-visited relative flex min-h-11 shrink-0 items-center justify-center gap-2 overflow-hidden rounded-2xl bg-cta px-3 py-2 text-sm font-bold text-navy shadow-lg shadow-cta/25 transition-all hover:bg-cta-hover hover:shadow-xl focus-visible:outline-white focus-visible:ring-2 focus-visible:ring-white focus-visible:ring-offset-2 focus-visible:ring-offset-navy motion-reduce:transition-none sm:min-h-12 sm:px-6 sm:text-base"
      >
        <span
          aria-hidden="true"
          className="absolute inset-0 animate-shimmer bg-gradient-to-r from-white/0 via-white/[0.12] to-white/0 motion-reduce:animate-none!"
        />
        <SearchCheck
          aria-hidden="true"
          // eslint-disable-next-line no-restricted-syntax -- icône masquée exprès sous 360 px, pour garder le bouton sur une ligne
          className="hidden h-5 w-5 min-[360px]:block"
        />
        Lancer le diagnostic
      </Link>
    </div>
  );
}
