/**
 * MobileBottomBar - Sticky bottom bar for mobile CTAs
 *
 * Pattern: Fixed bottom bar visible only on mobile (md:hidden)
 * Used on Cart, Checkout, PLP for key actions in thumb zone.
 *
 * Features:
 * - Safe area padding (iPhone notch/home indicator)
 * - High z-index (above content, below modals)
 * - Slot-based content for flexibility
 *
 * @example
 * // Cart page
 * <MobileBottomBar>
 *   <Button className="flex-1">Commander (3 articles)</Button>
 * </MobileBottomBar>
 *
 * @example
 * // PLP with filter trigger
 * <MobileBottomBar>
 *   <FilterTrigger onClick={openFilters} activeCount={2} />
 *   <SortSelect value={sort} onChange={setSort} />
 * </MobileBottomBar>
 */

import { memo, useEffect, useRef } from "react";
import { cn } from "~/lib/utils";

export interface MobileBottomBarProps {
  children: React.ReactNode;
  /** Additional classes */
  className?: string;
  /** Show border top. Default: true */
  border?: boolean;
  /** Background style. Default: 'solid' */
  variant?: "solid" | "blur";
}

export const MobileBottomBar = memo(function MobileBottomBar({
  children,
  className,
  border = true,
  variant = "solid",
}: MobileBottomBarProps) {
  const barRef = useRef<HTMLDivElement>(null);

  // Expose la hauteur réelle (même pattern que --bottom-nav-height) : la réserve
  // de fin de page et les boutons flottants (--floating-bottom) la suivent.
  useEffect(() => {
    const bar = barRef.current;
    // La barre porte le bouton « Payer » : sans mesure possible, elle s'affiche.
    if (!bar || typeof ResizeObserver === "undefined") return;
    const root = document.documentElement.style;
    const observer = new ResizeObserver(() => {
      root.setProperty("--mobile-bottom-bar-height", `${bar.offsetHeight}px`);
    });
    observer.observe(bar, { box: "border-box" });
    return () => {
      observer.disconnect();
      root.removeProperty("--mobile-bottom-bar-height");
    };
  }, []);

  return (
    <div
      ref={barRef}
      className={cn(
        // Base: fixed bottom, full width, only on mobile
        "fixed left-0 right-0 z-[45]",
        "md:hidden",
        // Padding, au moins la zone de l'indicateur iPhone en bas
        "px-4 pt-3 pb-[max(--spacing(3),env(safe-area-inset-bottom,0px))]",
        // Background
        variant === "solid" && "bg-white",
        variant === "blur" && "bg-white/95 backdrop-blur-xs",
        // Border
        border && "border-t border-gray-200",
        // Shadow for elevation
        "shadow-[0_-2px_10px_rgba(0,0,0,0.1)]",
        className,
      )}
      // Positionnement dynamique : se place au-dessus du BottomNav via CSS variable
      // --bottom-nav-height est défini par BottomNav via ResizeObserver (même pattern que --navbar-height),
      // avec une valeur par défaut dans global.css avant hydratation
      // Fallback 0px pour les pages sans BottomNav
      style={{ bottom: "var(--bottom-nav-height, 0px)" }}
      role="toolbar"
      aria-label="Actions"
    >
      <div className="flex items-center gap-3">{children}</div>
    </div>
  );
});

/**
 * MobileBottomBarSpacer - Adds padding to prevent content from being hidden
 *
 * Add this at the bottom of your page content when using MobileBottomBar
 * to ensure the last content isn't hidden behind the fixed bar.
 */
export const MobileBottomBarSpacer = memo(function MobileBottomBarSpacer({
  className,
}: {
  className?: string;
}) {
  return (
    <div
      className={cn("md:hidden", className)}
      // Hauteur dynamique : BottomNav + MobileBottomBar (~64px avant sa mesure)
      style={{
        height:
          "calc(var(--bottom-nav-height, 0px) + var(--mobile-bottom-bar-height, 4rem))",
      }}
      aria-hidden="true"
    />
  );
});
