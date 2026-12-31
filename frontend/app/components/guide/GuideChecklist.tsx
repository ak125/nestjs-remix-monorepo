/**
 * GuideChecklist — section S6 : contrôles après le remontage, à cocher. Sans liste
 * claire dans le contenu reçu, le texte est affiché tel quel, sans case.
 */

import { Check, Clipboard, RotateCcw } from "lucide-react";
import { useId, useState } from "react";
import { toast } from "sonner";
import {
  type GuideItem,
  parseList,
} from "~/components/blog/conseil/section-blocks";
import { type GammeConseil } from "~/components/blog/conseil/section-config";
import {
  Drawing,
  DRAWING_ASIDE,
  ITEM_TITLE,
  ItemProse,
  Notice,
  Prose,
} from "./GuideBlocks";
import { GuideCard } from "./GuideCard";
import { ByMounting, mountingCard, type MountingChoice } from "./GuideMounting";
import { topicDrawings } from "./step-drawings";

/** Liste à cocher ; l'état reste dans la page, rien n'est enregistré. */
export function TickList({
  title,
  items,
  help = "Cochez chaque contrôle effectué.",
}: {
  title: string;
  items: GuideItem[];
  help?: string;
}) {
  const listId = useId();
  const [checked, setChecked] = useState<number[]>([]);
  const drawings = topicDrawings(items.map((item) => item.title));
  return (
    <div className="overflow-hidden rounded-xl border border-neutral-100">
      <div className="flex items-center justify-between gap-3 border-b-2 border-navy-100 bg-navy-50 px-4 py-3">
        <p className="font-heading text-lg font-bold text-navy">{title}</p>
        <output
          aria-live="polite"
          className="shrink-0 rounded-md bg-white px-2 py-1 text-sm font-bold tabular-nums text-navy"
        >
          {checked.length} / {items.length}
        </output>
      </div>
      <ul className="divide-y divide-neutral-100">
        {items.map((item, index) => (
          <li key={index} className="flex gap-3 px-4 py-3">
            <input
              type="checkbox"
              id={`${listId}-${index}`}
              className="mt-0.5 size-6 shrink-0 cursor-pointer accent-navy"
              checked={checked.includes(index)}
              onChange={(e) =>
                setChecked(
                  e.target.checked
                    ? [...checked, index]
                    : checked.filter((i) => i !== index),
                )
              }
            />
            <label
              htmlFor={`${listId}-${index}`}
              className="min-w-0 flex-1 cursor-pointer"
            >
              {drawings[index] && (
                <Drawing src={drawings[index]} className={DRAWING_ASIDE} />
              )}
              {item.title && (
                <span className={`block ${ITEM_TITLE}`}>{item.title}</span>
              )}
              <ItemProse
                html={item.fix ? `${item.html} → ${item.fix}` : item.html}
              />
            </label>
          </li>
        ))}
      </ul>
      <div className="flex flex-wrap items-center justify-between gap-x-3 border-t border-neutral-100 bg-neutral-50 px-4 py-1 text-sm text-neutral-600">
        <p>{help}</p>
        <button
          type="button"
          disabled={!checked.length}
          onClick={() => setChecked([])}
          className="inline-flex min-h-11 cursor-pointer items-center gap-2 font-medium hover:text-navy disabled:cursor-not-allowed"
        >
          <RotateCcw aria-hidden="true" className="size-4" />
          Tout décocher
        </button>
      </div>
    </div>
  );
}

/** Texte de la section, une ligne par paragraphe ou par contrôle. */
function checklistText(html: string) {
  const marked = html
    .replace(/<li\b[^>]*>/gi, "$&- ")
    .replace(/<\/(?:p|li|div|h[1-6])>|<br\s*\/?>/gi, "\n$&");
  const { body } = new DOMParser().parseFromString(marked, "text/html");
  return (body.textContent ?? "")
    .split("\n")
    .map((line) => line.replace(/\s+/g, " ").trim())
    .filter(Boolean)
    .join("\n");
}

function CopyChecklist({ html }: { html: string }) {
  const [copied, setCopied] = useState(false);
  const copy = async () => {
    try {
      await navigator.clipboard.writeText(checklistText(html));
    } catch {
      toast.error("Copie impossible sur ce navigateur");
      return;
    }
    setCopied(true);
    toast.success("Checklist copiée !", { duration: 2000 });
    setTimeout(() => setCopied(false), 2000);
  };
  const Icon = copied ? Check : Clipboard;
  return (
    <div className="flex justify-end">
      <button
        type="button"
        onClick={copy}
        className="inline-flex min-h-11 cursor-pointer items-center gap-2 rounded-lg border border-navy-100 bg-white px-4 text-sm font-medium text-navy hover:bg-navy-50"
      >
        <Icon aria-hidden="true" className="size-4" />
        {copied ? "Copié\u{a0}!" : "Copier la checklist"}
      </button>
    </div>
  );
}

function Checks({ html }: { html: string }) {
  const list = parseList(html);
  return (
    <div className="space-y-4">
      {list && list.items.length > 1 ? (
        <>
          <Prose html={list.before} />
          <TickList
            title="Mes contrôles après le remontage"
            items={list.items}
          />
          <Prose html={list.after} />
        </>
      ) : (
        <Prose html={html} />
      )}
      <CopyChecklist html={html} />
    </div>
  );
}

export function GuideChecklist({
  section,
  choice,
}: {
  section: GammeConseil;
  choice?: MountingChoice;
}) {
  return (
    <GuideCard {...mountingCard(section, choice)}>
      <ByMounting
        html={section.content}
        choice={choice}
        before={({ warning }) => warning && <Notice html={warning} />}
        render={(html) => <Checks html={html} />}
      />
    </GuideCard>
  );
}
