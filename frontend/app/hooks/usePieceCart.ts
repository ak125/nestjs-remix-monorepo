import { useCallback, useRef, useState } from "react";
import { toast } from "sonner";

import { type PieceData } from "~/types/pieces-route.types";
import { trackAddToCart } from "~/utils/analytics";
import { logger } from "~/utils/logger";
import { isSellable } from "~/utils/stock.utils";
import { useCart } from "./useCart";
import { openCartSidebar } from "./useCartSidebar";
import { useHydrated } from "./useHydrated";

export const ADD_ERROR =
  "Ajout au panier non confirmé. Vérifiez votre panier avant de réessayer.";

type Article = Pick<
  PieceData,
  "id" | "name" | "brand" | "price" | "stockStatus"
>;

export function usePieceCart(typeId?: number) {
  const { addToCart } = useCart();
  const pending = useRef(new Set<number>());
  const [loadingItems, setLoadingItems] = useState(new Set<number>());

  const addPiece = useCallback(
    async (piece: Article) => {
      const { id, name, brand, price } = piece;
      if (pending.current.has(id)) return;
      if (!isSellable(price, piece.stockStatus)) return false;
      pending.current.add(id);
      setLoadingItems(new Set(pending.current));
      try {
        if (!(await addToCart(id, 1, typeId, Math.round(price * 100))))
          return false;
      } catch (error) {
        logger.error("Erreur ajout panier", error);
        return false;
      } finally {
        pending.current.delete(id);
        setLoadingItems(new Set(pending.current));
      }
      // Un échec de la mesure ne doit jamais inviter à doubler un achat réussi.
      try {
        trackAddToCart({ id: String(id), name, price, brand }, 1);
      } catch (error) {
        logger.warn("Mesure de l'ajout indisponible", error);
      }
      return true;
    },
    [addToCart, typeId],
  );
  return { addPiece, loadingItems };
}

export function useListingCart(pieces: PieceData[], typeId?: number) {
  const { addPiece, loadingItems } = usePieceCart(typeId);
  const ready = useHydrated();
  // Le bouton d’ajout dépend de React. Une pièce hors vente reste indisponible.
  const isLoading = (piece: PieceData) =>
    loadingItems.has(piece.id) ||
    (!ready && isSellable(piece.price, piece.stockStatus));
  const handleAddToCart = useCallback(
    async (id: number) => {
      const piece = pieces.find((p) => p.id === id);
      if (!piece) return;
      const added = await addPiece(piece);
      if (added) {
        toast.success(`${piece.name} ajouté au panier`);
        openCartSidebar();
      } else if (added === false) {
        toast.error(ADD_ERROR);
      }
    },
    [pieces, addPiece],
  );
  return { handleAddToCart, isLoading };
}
