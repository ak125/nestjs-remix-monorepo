import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";

import { GuideCard } from "~/components/guide/GuideCard";

const photo = (name: string) => ({
  src: `https://exemple.test/${name}.webp`,
  alt: name,
  aspectRatio: "4:3" as const,
  loading: "lazy" as const,
});

const card = (props: object) =>
  renderToStaticMarkup(
    <GuideCard title="Pose" anchor="pose" tone="navy" {...props}>
      <p>Texte</p>
    </GuideCard>,
  );

describe("photos d'une carte de guide", () => {
  it("reste identique sans photo de plus", () => {
    const image = photo("pose");
    expect(card({ image, moreImages: undefined })).toBe(card({ image }));
    expect(card({ image, moreImages: [] })).toBe(card({ image }));
    expect(card({ image })).not.toContain("cqw");
  });

  it("donne la même hauteur à toutes, l'une sous l'autre sur téléphone", () => {
    const html = card({
      image: photo("pose"),
      moreImages: [photo("joint"), photo("couvercle")],
    });
    expect([...html.matchAll(/alt="(\w+)"/g)].map((m) => m[1])).toEqual([
      "pose",
      "joint",
      "couvercle",
    ]);
    // Hauteur commune, largeur libre : aucune photo recadrée ni déformée.
    expect(html).toContain("sm:[&amp;_img]:h-[32cqw]");
    expect(html).not.toContain("object-cover");
    // Photo pas encore arrivée : la légende ne s'écrit pas un mot par ligne.
    expect(html).toContain("sm:min-w-[32cqw]");
    expect(html.match(/<figure class="([^"]*)"/g)?.length).toBe(3);
    expect(new Set(html.match(/<figure class="([^"]*)"/g)).size).toBe(1);
  });
});
