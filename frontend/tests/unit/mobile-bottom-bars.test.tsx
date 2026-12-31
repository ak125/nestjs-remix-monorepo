import { act, cleanup, render } from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import BottomNav from "~/components/layout/BottomNav";
import ContactLink from "~/components/layout/ContactLink";
import {
  MobileBottomBar,
  MobileBottomBarSpacer,
} from "~/components/layout/MobileBottomBar";

/**
 * Mandat IC-10 : le menu du bas coupait les boutons de la barre d'actions. Sa
 * hauteur était publiée sans sa marge ni sa bordure. Le lien « Contact » est
 * rangé dans le menu du bas (bottom-nav-places.test.tsx) et ne change la hauteur
 * d'aucune barre.
 */
vi.mock("~/hooks/useRootData", () => ({ useRootCart: () => null }));

let notify: (() => void)[] = [];
beforeEach(() => {
  notify = [];
  vi.stubGlobal(
    "ResizeObserver",
    class {
      callback: ResizeObserverCallback;
      constructor(callback: ResizeObserverCallback) {
        this.callback = callback;
      }
      observe(target: Element) {
        notify.push(() =>
          this.callback(
            [{ target, contentRect: { height: 54 } } as ResizeObserverEntry],
            this as unknown as ResizeObserver,
          ),
        );
      }
      unobserve() {}
      disconnect() {}
    },
  );
  vi.spyOn(HTMLElement.prototype, "offsetHeight", "get").mockReturnValue(61);
});
afterEach(() => {
  cleanup();
  document.documentElement.removeAttribute("style");
  vi.restoreAllMocks();
  vi.unstubAllGlobals();
});

const measure = () => act(() => notify.forEach((run) => run()));
const published = (name: string) =>
  document.documentElement.style.getPropertyValue(name);

describe("Barres du bas sur mobile", () => {
  it("le menu publie sa hauteur entière, marge et bordure comprises", () => {
    const Stub = createRoutesStub([{ path: "/", Component: BottomNav }]);
    render(<Stub />);
    measure();
    expect(published("--bottom-nav-height")).toBe("61px");
  });

  it("la barre d'actions publie la sienne, puis la retire avec elle", () => {
    const { unmount } = render(<MobileBottomBar>Payer</MobileBottomBar>);
    measure();
    expect(published("--mobile-bottom-bar-height")).toBe("61px");
    unmount();
    expect(published("--mobile-bottom-bar-height")).toBe("");
  });

  it("la réserve de fin de page suit la hauteur de la barre", () => {
    const { container } = render(<MobileBottomBarSpacer />);
    expect(container.innerHTML).toContain("var(--mobile-bottom-bar-height");
  });

  it("le lien « Contact » laisse les hauteurs publiées inchangées", () => {
    const Stub = createRoutesStub([
      {
        path: "/",
        Component: () => (
          <>
            <MobileBottomBar>Payer</MobileBottomBar>
            <BottomNav />
            <ContactLink docked />
          </>
        ),
      },
    ]);
    const { getByLabelText } = render(<Stub />);
    measure();
    // Deux barres mesurées, pas une de plus : le lien est posé sur le menu.
    expect(notify).toHaveLength(2);
    expect(published("--bottom-nav-height")).toBe("61px");
    expect(published("--mobile-bottom-bar-height")).toBe("61px");
    expect(
      getByLabelText("Navigation mobile").contains(
        getByLabelText("Nous écrire : formulaire de contact"),
      ),
    ).toBe(false);
  });
});
