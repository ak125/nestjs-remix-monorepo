import { Home, Package, ShoppingCart, Stethoscope, User } from "lucide-react";
import { useEffect, useRef } from "react";
import { Link, useLocation } from "react-router";

import { openCartSidebar } from "~/hooks/useCartSidebar";
import { useRootCart } from "~/hooks/useRootData";

const LINK_ITEMS = [
  { icon: Home, label: "Accueil", href: "/", match: (p: string) => p === "/" },
  {
    icon: Package,
    label: "Catalogue",
    href: "/#catalogue",
    match: (p: string) => p.startsWith("/pieces"),
  },
  {
    icon: Stethoscope,
    label: "Diagnostic",
    href: "/diagnostic-auto",
    match: (p: string) => p.startsWith("/diagnostic"),
  },
  {
    icon: User,
    label: "Compte",
    href: "/account/dashboard",
    match: (p: string) => p.startsWith("/account"),
  },
];

const itemClass = (active: boolean) =>
  `flex-auto min-[360px]:min-w-11 flex flex-col items-center gap-0.5 py-2 text-xs tracking-tight max-[359px]:tracking-tighter font-semibold transition-all relative ${active ? "text-cta-700" : "text-slate-600"}`;

/**
 * Action rangée dans la barre du bas (sous lg) : la barre réserve en permanence
 * deux places de 44 px (pr-22 : Haut et Contact). Rien ne couvre le contenu et aucun
 * bouton ne se décale pendant le défilement.
 * Dès lg, la barre disparaît : l'appelant ajoute ses classes flottantes `lg:`.
 */
export const DOCKED_ACTION_CLASS =
  "docked-action fixed bottom-0 z-50 w-11 flex flex-col items-center gap-0.5 pt-2 pb-[calc(0.5rem+max(6px,env(safe-area-inset-bottom)))] text-xs tracking-tight font-semibold text-slate-600 lg:p-0 lg:justify-center";

function ActiveIndicator() {
  return (
    <span className="absolute top-0 left-[20%] w-[60%] h-[2.5px] bg-cta-700 rounded-b" />
  );
}

export default function BottomNav() {
  const navRef = useRef<HTMLElement>(null);
  const location = useLocation();
  const cartData = useRootCart();
  const itemCount = cartData?.summary?.total_items || 0;
  const isCartActive = location.pathname.startsWith("/cart");

  // Expose la hauteur réelle via CSS variable (même pattern que --navbar-height dans Navbar)
  // Hauteur entière, marge et bordure comprises : sans elles, le menu recouvrait
  // le bas des boutons de MobileBottomBar.
  // Avant cette mesure : valeur par défaut de global.css, liée à data-bottom-nav.
  useEffect(() => {
    const nav = navRef.current;
    if (!nav) return;
    const observer = new ResizeObserver(() => {
      document.documentElement.style.setProperty(
        "--bottom-nav-height",
        `${nav.offsetHeight}px`,
      );
    });
    observer.observe(nav, { box: "border-box" });
    return () => observer.disconnect();
  }, []);

  return (
    <nav
      ref={navRef}
      data-bottom-nav
      aria-label="Navigation mobile"
      className="fixed bottom-0 left-0 right-0 z-50 bg-white border-t border-slate-200 shadow-lg shadow-black/5 flex pr-22 lg:hidden"
      style={{ paddingBottom: "max(6px, env(safe-area-inset-bottom))" }}
    >
      {LINK_ITEMS.map((n) => {
        const Icon = n.icon;
        const isActive = n.match(location.pathname);
        return (
          <Link
            key={n.label}
            to={n.href}
            prefetch="intent"
            aria-current={isActive ? "page" : undefined}
            className={`no-style no-visited ${itemClass(isActive)}`}
          >
            {isActive && <ActiveIndicator />}
            <Icon size={20} strokeWidth={isActive ? 2.5 : 1.5} />
            {n.label}
          </Link>
        );
      })}

      {/* Panier — ouvre le sidebar (meme UX que le header) */}
      <button
        type="button"
        onClick={openCartSidebar}
        aria-label="Ouvrir le panier"
        className={itemClass(isCartActive)}
      >
        {isCartActive && <ActiveIndicator />}
        <span className="relative">
          <ShoppingCart size={20} strokeWidth={isCartActive ? 2.5 : 1.5} />
          {itemCount > 0 && (
            <span className="absolute -top-1.5 -right-2.5 min-w-[18px] h-[18px] px-0.5 bg-cta rounded-full text-xs tracking-tight font-bold flex items-center justify-center text-black">
              {itemCount > 99 ? "99+" : itemCount}
            </span>
          )}
        </span>
        Panier
      </button>
    </nav>
  );
}
