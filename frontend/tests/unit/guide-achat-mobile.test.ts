/**
 * Boutons du blog : lisibles.
 * Plusieurs boutons « outline » étaient en blanc sur le fond blanc du variant, d'autres
 * dans une couleur trop pâle pour un fond blanc.
 */
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { buttonVariants } from "~/components/ui/button";
import { cn } from "~/lib/utils";

const read = (path: string) =>
  readFileSync(resolve(__dirname, "../../app", path), "utf8");

type Variant = NonNullable<Parameters<typeof buttonVariants>[0]>["variant"];

const buttonClasses = (source: string) =>
  [...source.matchAll(/<Button\b([^>]*)>/g)].map(([, props]) => {
    const variant = props.match(/variant="(\w+)"/)?.[1] as Variant;
    const className = props.match(/className="([^"]*)"/)?.[1] ?? "";
    return cn(buttonVariants({ variant }), className).split(" ");
  });

describe.each([
  "routes/blog-pieces-auto.guide-achat._index.tsx",
  "routes/blog-pieces-auto.auto._index.tsx",
  "routes/blog-pieces-auto.conseils._index.tsx",
  "components/blog/NewsletterCTA.tsx",
])("%s", (path) => {
  it("aucun bouton blanc sur blanc", () => {
    const buttons = buttonClasses(read(path));
    expect(buttons.length).toBeGreaterThan(0);
    const unreadable = buttons.filter(
      (classes) =>
        classes.some((c) => /^bg-(white|background)$/.test(c)) &&
        classes.some((c) =>
          /^text-(white|\w+-(50|[1-4]00)|green-[56]00|orange-[56]00)$/.test(c),
        ),
    );
    expect(unreadable.map((classes) => classes.join(" "))).toEqual([]);
  });
});