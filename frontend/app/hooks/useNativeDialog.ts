/**
 * useNativeDialog — drawer/modal via l'élément natif <dialog> (top-layer).
 *
 * Pourquoi : ouvrir un Radix Dialog/Sheet exécute synchronement sa machinerie
 * (react-remove-scroll + FocusScope qui LISENT le layout → reflow forcé) sur le
 * thread principal pendant l'interaction → INP élevé (mesuré ~208-304ms @6x sur
 * /pieces/, cause du flag CrUX "INP > 500ms mobile"). L'élément natif <dialog>
 * rend en **top layer** (hors flux document, pas de reflow), avec focus-trap,
 * Échap et aria-modal **natifs** (pas de JS à exécuter). Mesuré : -54% @6x.
 *
 * Le contenu doit être rendu en permanence dans le <dialog> (display:none tant
 * que fermé) pour que `showModal()` soit quasi-instantané (aucun render React au
 * clic). Scroll-lock = une seule écriture `body.overflow` (pas de lecture → pas
 * de thrash).
 *
 * Accessibilité fournie par la plateforme : focus-trap, Échap (event `close`),
 * `aria-modal`, restauration du focus, inert background.
 */
import { useCallback, useEffect, useRef } from "react";

interface UseNativeDialogOptions {
  /** Appelé quand le dialog se ferme (Échap natif, clic backdrop, ou close()). */
  onClose?: () => void;
  /**
   * Ouvre après la prochaine image affichée, pas pendant le toucher.
   * `showModal()` rend le reste du document inerte : le navigateur recalcule
   * alors toute la page (environ 700 ms sur un téléphone lent, page de pièces).
   * Exécuté dans le toucher, ce calcul fige l'écran ; différé, le toucher répond
   * d'abord.
   */
  afterPaint?: boolean;
}

export function useNativeDialog({
  onClose,
  afterPaint = false,
}: UseNativeDialogOptions = {}) {
  const ref = useRef<HTMLDialogElement>(null);
  // Annule une ouverture différée qui n'a pas encore eu lieu.
  const cancelPending = useRef<(() => void) | null>(null);
  // Quand mousedown et mouseup ciblent des éléments différents, le navigateur
  // dispatch le click sur leur ancêtre commun — qui EST le <dialog> si un geste
  // commence dans le contenu et relâche sur le backdrop/gutter (ex. sélection
  // de texte qui déborde). Sans ce garde, la sélection fermerait le dialog.
  const pointerDownOnBackdrop = useRef(false);

  const lockScroll = (locked: boolean) => {
    if (typeof document !== "undefined") {
      document.body.style.overflow = locked ? "hidden" : "";
    }
  };

  const open = useCallback(() => {
    const show = () => {
      cancelPending.current = null;
      const d = ref.current;
      if (d?.isConnected && !d.open) {
        d.showModal();
        lockScroll(true);
      }
    };
    if (!afterPaint) return show();
    if (cancelPending.current) return;
    let timer: ReturnType<typeof setTimeout> | undefined;
    // rAF s'exécute avant l'affichage de l'image, setTimeout juste après.
    const frame = requestAnimationFrame(() => {
      timer = setTimeout(show, 0);
    });
    cancelPending.current = () => {
      cancelAnimationFrame(frame);
      clearTimeout(timer);
      cancelPending.current = null;
    };
  }, [afterPaint]);

  const close = useCallback(() => {
    cancelPending.current?.();
    const d = ref.current;
    if (d?.open) d.close(); // déclenche l'event `close` → onClose ci-dessous
  }, []);

  // Garantit le déverrouillage du scroll si le composant disparaît pendant l'ouverture.
  useEffect(
    () => () => {
      cancelPending.current?.();
      lockScroll(false);
    },
    [],
  );

  /** Props à étaler sur l'élément <dialog>. */
  const dialogProps = {
    ref,
    onClose: () => {
      lockScroll(false);
      onClose?.();
    },
    onPointerDown: (e: React.PointerEvent<HTMLDialogElement>) => {
      pointerDownOnBackdrop.current = e.target === ref.current;
    },
    // Clic sur le backdrop (la cible est l'élément <dialog> lui-même) = fermeture,
    // seulement si le geste a AUSSI commencé sur le backdrop (cf. garde ci-dessus).
    onClick: (e: React.MouseEvent<HTMLDialogElement>) => {
      if (e.target === ref.current && pointerDownOnBackdrop.current) close();
    },
  };

  return { ref, open, close, dialogProps };
}
