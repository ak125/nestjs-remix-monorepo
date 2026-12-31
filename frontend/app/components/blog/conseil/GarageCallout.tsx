/**
 * GarageCallout — section S_GARAGE : les cas à confier à un professionnel.
 */

import { CircleAlert, Wrench } from "lucide-react";
import {
  ITEM_TITLE,
  ItemProse,
  Prose,
  sectionCard,
} from "~/components/guide/GuideBlocks";
import { GuideCard } from "~/components/guide/GuideCard";
import { parseList } from "./section-blocks";
import { type GammeConseil } from "./section-config";

export function GarageCallout({ section }: { section: GammeConseil }) {
  const list = parseList(section.content);
  return (
    <GuideCard {...sectionCard(section)}>
      {list ? (
        <div className="space-y-4">
          <Prose html={list.before} />
          <div className="overflow-hidden rounded-xl border border-cta-200">
            <p className="flex items-center gap-3 bg-cta-100 px-4 py-3 font-heading text-lg font-bold text-navy">
              <Wrench aria-hidden="true" className="size-6 text-cta-700" />
              Faire appel à un pro
            </p>
            <ul className="divide-y divide-neutral-100 px-4">
              {list.items.map((item, index) => (
                <li key={index} className="flex gap-3 py-3">
                  <CircleAlert
                    aria-hidden="true"
                    className="mt-0.5 size-5 shrink-0 text-cta-700"
                  />
                  <div className="min-w-0">
                    {item.title && <p className={ITEM_TITLE}>{item.title}</p>}
                    <ItemProse
                      html={item.fix ? `${item.html} → ${item.fix}` : item.html}
                    />
                  </div>
                </li>
              ))}
            </ul>
          </div>
          <Prose html={list.after} />
        </div>
      ) : (
        <Prose html={section.content} />
      )}
    </GuideCard>
  );
}
