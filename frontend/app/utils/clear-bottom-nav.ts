/**
 * Le menu du bas (et ses boutons « Haut » et « Chat ») s'efface tant que le
 * sélecteur de véhicule passe à sa hauteur : il ne le recouvre ni à l'ouverture,
 * ni au défilement. À poser en `ref` sur le cadre du sélecteur ; le style est
 * dans global.css. Sans IntersectionObserver, le menu reste affiché.
 */
const under = new Set<Element>();

function publish() {
  document.documentElement.toggleAttribute(
    "data-selector-under-nav",
    under.size > 0,
  );
}

export function keepClearOfBottomNav(frame: HTMLElement | null) {
  if (!frame || typeof IntersectionObserver === "undefined") return;
  let observer: IntersectionObserver | undefined;

  const watch = () => {
    observer?.disconnect();
    under.delete(frame);
    // Hauteur nulle dès lg, où le menu n'est pas affiché.
    const nav = document.querySelector<HTMLElement>("[data-bottom-nav]");
    const height = nav?.offsetHeight ?? 0;
    if (height) {
      observer = new IntersectionObserver(
        ([entry]) => {
          if (entry.isIntersecting) under.add(frame);
          else under.delete(frame);
          publish();
        },
        { rootMargin: `${height - window.innerHeight}px 0px 0px 0px` },
      );
      observer.observe(frame);
    }
    publish();
  };

  watch();
  window.addEventListener("resize", watch);
  return () => {
    window.removeEventListener("resize", watch);
    observer?.disconnect();
    under.delete(frame);
    publish();
  };
}
