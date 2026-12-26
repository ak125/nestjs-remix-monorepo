import { Mail } from "lucide-react";
import { Link, useLocation } from "react-router";

import { DOCKED_ACTION_CLASS } from "~/components/layout/BottomNav";

const CONTACT_PATH = "/contact";

/** Barre pleine largeur, opaque, sur les pages sans BottomNav (sous lg). */
const OWN_BAR_CLASS =
  "fixed inset-x-0 bottom-0 z-50 min-h-15 flex items-center justify-center gap-2 border-t border-slate-200 bg-white pb-[env(safe-area-inset-bottom)] text-sm font-semibold text-slate-700 lg:inset-x-auto lg:min-h-0 lg:border-0 lg:p-0 max-lg:focus-visible:-outline-offset-4";

interface ContactLinkProps {
  /** La page affiche BottomNav : le lien y prend sa place réservée.
   * Sinon, il forme sa propre barre sous lg. */
  docked: boolean;
}

/**
 * Lien permanent vers le formulaire de contact : dans une barre du bas sous lg,
 * rond en bas à droite dès lg. Sans état ni chargement différé, il est présent
 * dès le rendu serveur.
 */
export default function ContactLink({ docked }: ContactLinkProps) {
  const { pathname } = useLocation();

  // Dans la barre, « Contact » occupe presque les 44 px de sa place : lettres
  // resserrées et pr-1.5 l'écartent du bord de l'écran.
  return (
    <>
      {/* Sans BottomNav, cette réserve en bas de page laisse voir les derniers
          textes au-dessus de la barre. */}
      {!docked && <div aria-hidden className="h-15 shrink-0 lg:hidden" />}
      <Link
        to={CONTACT_PATH}
        prefetch="intent"
        aria-label="Nous écrire : formulaire de contact"
        aria-current={pathname === CONTACT_PATH ? "page" : undefined}
        className={`no-style no-visited ${docked ? `${DOCKED_ACTION_CLASS} right-0 pr-1.5` : OWN_BAR_CLASS} aria-[current=page]:text-cta-700 aria-[current=page]:border-b-0 lg:right-6 lg:bottom-6 lg:w-14 lg:h-14 lg:bg-cta lg:hover:bg-cta-hover lg:text-black lg:aria-[current=page]:text-black lg:rounded-full lg:shadow-lg lg:hover:shadow-xl transition-all duration-300`}
      >
        <Mail aria-hidden className="w-5 h-5 lg:w-6 lg:h-6" />
        <span className="tracking-tighter lg:hidden">Contact</span>
      </Link>
    </>
  );
}
