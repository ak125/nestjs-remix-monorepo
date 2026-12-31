import { afterEach, beforeEach, expect, it, vi } from "vitest";

import { keepClearOfBottomNav } from "~/utils/clear-bottom-nav";

let fire: (visible: boolean) => void = () => {};
let margin = "";
const hidden = () =>
  document.documentElement.hasAttribute("data-selector-under-nav");

beforeEach(() => {
  vi.stubGlobal(
    "IntersectionObserver",
    class {
      constructor(
        callback: (entries: { isIntersecting: boolean }[]) => void,
        options: { rootMargin: string },
      ) {
        margin = options.rootMargin;
        fire = (isIntersecting) => callback([{ isIntersecting }]);
      }
      observe() {}
      disconnect() {}
    },
  );
  vi.stubGlobal("innerHeight", 844);
  document.body.innerHTML = "<div id='cadre'></div><nav data-bottom-nav></nav>";
});
afterEach(() => {
  document.body.innerHTML = "";
  vi.restoreAllMocks();
  vi.unstubAllGlobals();
});
const frame = () => document.getElementById("cadre");
const navHeight = (px: number) =>
  vi.spyOn(HTMLElement.prototype, "offsetHeight", "get").mockReturnValue(px);

it("efface le menu du bas quand le sélecteur passe à sa hauteur, puis le rend", () => {
  navHeight(63);
  const stop = keepClearOfBottomNav(frame());
  // Bande surveillée : les 63 derniers pixels de l'écran.
  expect(margin).toBe("-781px 0px 0px 0px");
  fire(true);
  expect(hidden()).toBe(true);
  fire(false);
  expect(hidden()).toBe(false);
  fire(true);
  stop?.();
  expect(hidden()).toBe(false);
});

it("ne surveille rien quand le menu n'est pas affiché (ordinateur)", () => {
  navHeight(0);
  margin = "aucune";
  keepClearOfBottomNav(frame())?.();
  expect(margin).toBe("aucune");
  expect(hidden()).toBe(false);
});
