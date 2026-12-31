/**
 * GuideErrors — section S5 : chaque erreur face à son bon geste. Un
 * interrupteur cache les bons gestes, à retrouver un par un.
 */

import { Check, EyeOff, X } from "lucide-react";
import { useState } from "react";
import {
  parseList,
  parseTable,
} from "~/components/blog/conseil/section-blocks";
import { type GammeConseil } from "~/components/blog/conseil/section-config";
import {
  Drawing,
  DRAWING_ASIDE,
  ITEM_TITLE,
  ItemProse,
  Prose,
  sectionCard,
} from "./GuideBlocks";
import { GuideCard } from "./GuideCard";
import { errorDrawings } from "./step-drawings";

const MARK = "mt-0.5 size-5 shrink-0 rounded-full p-1 text-white";

export function GuideErrors({ section }: { section: GammeConseil }) {
  const [hidden, setHidden] = useState(false);
  const [shown, setShown] = useState<number[]>([]);
  const list = parseTable(section.content) ?? parseList(section.content);
  if (!list)
    return (
      <GuideCard {...sectionCard(section)}>
        <div className="overflow-x-auto">
          <Prose html={section.content} />
        </div>
      </GuideCard>
    );

  const paired = list.items.every((item) => item.fix);
  const count = list.items.length;
  const drawings = errorDrawings(list.items.map((item) => item.title));
  return (
    <GuideCard {...sectionCard(section)}>
      <div className="space-y-4">
        <Prose html={list.before} />
        <div className="flex flex-wrap items-center justify-between gap-x-4">
          <p className="font-heading text-lg font-bold text-navy">
            {count} {count > 1 ? "erreurs fréquentes" : "erreur fréquente"}
          </p>
          {paired && (
            <button
              type="button"
              role="switch"
              aria-checked={hidden}
              onClick={() => {
                setHidden(!hidden);
                setShown([]);
              }}
              className="group inline-flex min-h-11 cursor-pointer items-center gap-2 rounded-lg text-sm font-semibold text-secondary hover:text-navy focus-visible:ring-2 focus-visible:ring-secondary"
            >
              <EyeOff aria-hidden="true" className="size-4" />
              Cacher les bons gestes
              <span
                aria-hidden="true"
                className="flex h-5 w-9 rounded-full bg-neutral-500 p-0.5 group-aria-checked:bg-success"
              >
                <span className="size-4 rounded-full bg-white transition-transform group-aria-checked:translate-x-4 motion-reduce:transition-none" />
              </span>
            </button>
          )}
        </div>
        <div className="overflow-hidden rounded-xl md:border md:border-neutral-100">
          {paired && (
            <div
              aria-hidden="true"
              className="flex gap-4 pb-2 font-heading font-bold md:grid md:grid-cols-2 md:gap-0 md:pb-0"
            >
              <p className="flex items-center gap-2 text-navy md:bg-error/10 md:px-4 md:py-3">
                <X className={`${MARK} mt-0 bg-error`} strokeWidth={4} />
                Erreur
              </p>
              <p className="flex items-center gap-2 text-navy md:bg-success/15 md:px-4 md:py-3">
                <Check className={`${MARK} mt-0 bg-success`} strokeWidth={4} />
                Bon geste
              </p>
            </div>
          )}
          <ul className="space-y-3 md:space-y-0 md:divide-y md:divide-neutral-100">
            {list.items.map((item, index) => (
              <li
                key={index}
                className={`overflow-hidden rounded-xl border border-neutral-100 md:rounded-none md:border-0 ${paired ? "md:grid md:grid-cols-2" : ""}`}
              >
                <div className="flex gap-3 p-4">
                  <X
                    aria-hidden="true"
                    className={`${MARK} bg-error`}
                    strokeWidth={4}
                  />
                  <div className="min-w-0 flex-1">
                    {drawings[index] && (
                      <Drawing
                        src={drawings[index]}
                        className={DRAWING_ASIDE}
                      />
                    )}
                    {item.title && <p className={ITEM_TITLE}>{item.title}</p>}
                    <ItemProse html={item.html} />
                  </div>{" "}
                </div>
                {item.fix && (
                  <div className="flex gap-3 bg-success/5 p-4">
                    <Check
                      aria-hidden="true"
                      className={`${MARK} bg-success`}
                      strokeWidth={4}
                    />
                    {hidden && !shown.includes(index) ? (
                      <button
                        type="button"
                        onClick={() => setShown([...shown, index])}
                        className="-my-2.5 min-h-11 cursor-pointer text-left text-sm font-semibold text-secondary underline underline-offset-2 hover:text-navy"
                      >
                        Voir le bon geste
                        <span className="sr-only">&nbsp;: {item.title}</span>
                      </button>
                    ) : (
                      <ItemProse html={item.fix} />
                    )}
                  </div>
                )}
              </li>
            ))}
          </ul>
        </div>
        <Prose html={list.after} />
      </div>
    </GuideCard>
  );
}
