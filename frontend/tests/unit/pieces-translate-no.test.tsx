/**
 * Tests — `translate="no"` sur les sous-arbres interactifs de la route R2
 * /pieces (pattern PR #1187, étendu suite à l'incident Sentry PROD 2026-07-10 :
 * NotFoundError `removeChild` sur /pieces/sonde-de-refroidissement-…, pile
 * 100 % reconciler React = mutation DOM externe par la traduction navigateur).
 *
 * La traduction auto (Chrome / Google Translate) re-parente les nœuds texte
 * dans des `<font>` ; au re-render suivant (clic filtre/tri, load-more), React
 * appelle `removeChild` sur un nœud déplacé → DOMException code 8, et
 * l'ErrorBoundary de la route remplace TOUTE la page produit par une carte 500.
 * Marquer les sous-arbres interactifs non-traduisibles supprime la cause ; la
 * prose (titres, descriptions, FAQ) reste traduisible.
 * Cf. audit/sentry-prod-links-undefined-and-removechild-triage-2026-07-14.md.
 */

import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";

import { GoogleSignInButton } from "~/components/auth/GoogleSignInButton";
import { PiecesFilterSidebar } from "~/components/pieces/PiecesFilterSidebar";
import { PiecesGroupedDisplay } from "~/components/pieces/PiecesGroupedDisplay";
import { PiecesToolbar } from "~/components/pieces/PiecesToolbar";
import { type PiecesFilters } from "~/types/pieces-route.types";

// Vues lourdes hors sujet (cartes produit) — le test cible uniquement les blocs
// load-more / indicateur de pagination du wrapper.
vi.mock("~/components/pieces/PiecesGridView", () => ({
  PiecesGridView: () => null,
}));
vi.mock("~/components/pieces/PiecesListView", () => ({
  PiecesListView: () => null,
}));

const noop = () => {};

const FILTERS: PiecesFilters = {
  brands: [],
  priceRange: "all",
  quality: "all",
  availability: "all",
  searchText: "",
};

describe('translate="no" — sous-arbres interactifs R2 (anti removeChild)', () => {
  it('PiecesToolbar : la racine porte translate="no" (compteur pièce{s} re-rendu à chaque filtre)', () => {
    const { container } = render(
      <PiecesToolbar
        viewMode="grid"
        setViewMode={noop}
        sortBy="name"
        setSortBy={noop}
        filteredCount={2}
        minPrice={12.5}
        selectedPiecesCount={0}
      />,
    );

    const root = container.firstElementChild as HTMLElement;
    expect(root).not.toBeNull();
    expect(root.getAttribute("translate")).toBe("no");
  });

  it('PiecesGroupedDisplay : blocs load-more + indicateur de pagination portent translate="no"', () => {
    // 21 pièces > INITIAL_VISIBLE_COUNT (20) → hasMore=true → les deux blocs
    // conditionnels (« Charger N produits de plus » + « Affichage de X sur Y »)
    // sont rendus — les surfaces exactes du crash load-more.
    const pieces = Array.from({ length: 21 }, (_, i) => ({ id: i + 1 }));
    const { container } = render(
      <PiecesGroupedDisplay
        groupedPieces={[{ filtre_gamme: "Plaquettes", pieces }]}
        activeFilters={FILTERS}
        viewMode="grid"
        vehicleModele="Passat III"
        vehicleMarque="Volkswagen"
        selectedPieces={[]}
        onSelectPiece={noop}
      />,
    );

    const marked = container.querySelectorAll('[translate="no"]');
    expect(marked.length).toBeGreaterThanOrEqual(2);
    const texts = Array.from(marked).map((el) => el.textContent ?? "");
    expect(texts.some((t) => t.includes("de plus"))).toBe(true);
    expect(texts.some((t) => t.includes("Affichage de"))).toBe(true);
  });

  it('PiecesFilterSidebar : la racine porte translate="no" (compteur résultat{s} + badges)', () => {
    const { container } = render(
      <PiecesFilterSidebar
        activeFilters={FILTERS}
        setActiveFilters={noop}
        uniqueBrands={["BOSCH", "VALEO"]}
        piecesCount={3}
        resetAllFilters={noop}
      />,
    );

    const root = container.firstElementChild as HTMLElement;
    expect(root).not.toBeNull();
    expect(root.getAttribute("translate")).toBe("no");
  });
});

/**
 * Simule la traduction automatique de Chrome : chaque texte non vide qui n'est
 * pas sous un ancêtre translate="no" est déplacé dans deux <font> imbriqués.
 * Le nœud texte n'est alors plus enfant direct de son parent React.
 */
function simulateBrowserTranslation(root: HTMLElement) {
  const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
  const texts: Text[] = [];
  while (walker.nextNode()) texts.push(walker.currentNode as Text);
  for (const text of texts) {
    if (!text.nodeValue?.trim()) continue;
    if (text.parentElement?.closest('[translate="no"]')) continue;
    const outer = document.createElement("font");
    const inner = document.createElement("font");
    outer.appendChild(inner);
    text.parentNode?.replaceChild(outer, text);
    inner.appendChild(text);
  }
}

describe('translate="no" — bouton « Se connecter avec Google » (anti insertBefore)', () => {
  // Sentry PROD 2026-12-22 sur /login : NotFoundError `insertBefore`. Au clic,
  // l'icône Google est remplacée par le spinner, que React insère avant le
  // texte du bouton ; si ce texte a été déplacé dans un <font> par la
  // traduction, l'insertion échoue et l'ErrorBoundary remplace la page.
  it("après traduction de la page, le clic affiche « Redirection... » sans planter", () => {
    const { container } = render(
      <GoogleSignInButton clientId="test-client-id" />,
    );
    simulateBrowserTranslation(container);

    fireEvent.click(screen.getByRole("button"));

    const button = screen.getByRole("button");
    expect(button.textContent).toContain("Redirection...");
  });
});
