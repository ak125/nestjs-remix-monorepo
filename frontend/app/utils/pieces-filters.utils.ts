/**
 * 🎯 Utilitaires pour les filtres de pièces
 * Fonctions de conversion et validation centralisées
 */
import { type PieceData, type SortBy } from "../types/pieces-route.types";
import { isSellable } from "./stock.utils";

const pieceCollator = new Intl.Collator("fr", {
  numeric: true,
  sensitivity: "base",
});

type PricedPiece = Pick<PieceData, "price" | "stockStatus">;

/** Tranche de prix du filtre. `null` : pièce sans prix, dans aucune tranche. */
export function getPriceRange(
  piece: PricedPiece,
): "low" | "medium" | "high" | null {
  if (!isSellable(piece.price, piece.stockStatus)) return null;
  if (piece.price < 50) return "low";
  if (piece.price < 150) return "medium";
  return "high";
}

/** Tri par prix : une pièce sans prix va en fin de liste, dans les deux sens. */
function comparePrices(a: PricedPiece, b: PricedPiece, sens: 1 | -1): number {
  const aPriced = isSellable(a.price, a.stockStatus);
  const bPriced = isSellable(b.price, b.stockStatus);
  if (aPriced !== bPriced) return aPriced ? -1 : 1;
  return aPriced ? sens * (a.price - b.price) : 0;
}

/** Sort a newly filtered array, never the source catalogue. Shared by both views. */
export function sortPiecesInPlace(
  pieces: PieceData[],
  sortBy: SortBy,
): PieceData[] {
  switch (sortBy) {
    case "name":
      return pieces.sort((a, b) =>
        pieceCollator.compare(a.name || "", b.name || ""),
      );
    case "brand":
      return pieces.sort((a, b) =>
        pieceCollator.compare(a.brand || "", b.brand || ""),
      );
    case "price-asc":
      return pieces.sort((a, b) => comparePrices(a, b, 1));
    case "price-desc":
      return pieces.sort((a, b) => comparePrices(a, b, -1));
  }
}

/**
 * Convertit les étoiles (1-6) en note sur 10
 * Fonction unique pour garantir la cohérence entre affichage et filtrage
 *
 * @param stars - Nombre d'étoiles (1-6), optionnel
 * @returns Note sur 10 (0-10)
 *
 * @example
 * convertStarsToNote(6) // → 10
 * convertStarsToNote(3) // → 5
 * convertStarsToNote(undefined) // → 5 (valeur par défaut)
 */
export function convertStarsToNote(stars?: number): number {
  const safeStars = stars ?? 3; // Valeur par défaut: 3 étoiles = note moyenne
  return Math.round((safeStars / 6) * 10);
}

/**
 * Calcule la note moyenne à partir d'un tableau de pièces
 * Retourne la moyenne avec 1 décimale
 *
 * @param pieces - Tableau de pièces avec propriété stars
 * @returns Note moyenne sur 10 avec 1 décimale
 */
export function calculateAverageNote(
  pieces: Array<{ stars?: number }>,
): number {
  if (pieces.length === 0) return 0;

  const total = pieces.reduce((sum, piece) => {
    return sum + convertStarsToNote(piece.stars);
  }, 0);

  return Math.round((total / pieces.length) * 10) / 10;
}

/**
 * Valide si une position est disponible dans la liste
 *
 * @param position - Position à valider
 * @param availablePositions - Liste des positions disponibles
 * @returns true si la position est valide ou "all"
 */
export function isValidPosition(
  position: string | undefined,
  availablePositions: string[],
): boolean {
  if (!position || position === "all") return true;
  return availablePositions.includes(position);
}
