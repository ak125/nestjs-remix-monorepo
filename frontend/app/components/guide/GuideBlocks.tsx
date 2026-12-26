/**
 * Blocs communs aux sections du guide R3 : texte éditorial, lignes à icône,
 * symptômes à déplier. Les icônes décorent, elles ne portent aucune information.
 */

import {
  Activity,
  Battery,
  Check,
  ChevronDown,
  CircleDollarSign,
  CircleDot,
  Disc,
  Droplets,
  Fan,
  Fuel,
  Gauge,
  Hexagon,
  type LucideIcon,
  OctagonAlert,
  Plug,
  ScanLine,
  Settings,
  SlidersHorizontal,
  Timer,
  TriangleAlert,
  Volume2,
  Wind,
  Wrench,
} from "lucide-react";
import {
  type GuideItem,
  type GuideList,
} from "~/components/blog/conseil/section-blocks";
import {
  type GammeConseil,
  SECTION_LABELS,
} from "~/components/blog/conseil/section-config";
import { HtmlContent } from "~/components/seo/HtmlContent";
import { topicDrawings } from "./step-drawings";

/** Texte éditorial reçu en HTML, sans style pour les listes numérotées. */
export const PROSE_BASE = `text-base leading-relaxed text-neutral-700 [overflow-wrap:anywhere]
  [&_p]:mb-3 [&_p:last-child]:mb-0 [&_strong]:font-semibold [&_strong]:text-navy [&_b]:font-semibold [&_b]:text-navy
  [&_a]:font-medium [&_a]:text-secondary [&_a]:underline [&_a]:underline-offset-2 [&_a:hover]:text-navy
  [&_ul]:my-3 [&_ul]:list-disc [&_ul]:space-y-2 [&_ul]:pl-5 [&_li]:marker:text-cta-700
  [&_h3]:mb-2 [&_h3]:mt-5 [&_h3]:font-heading [&_h3]:text-lg [&_h3]:font-bold [&_h3]:text-navy
  [&_:is(h4,h5,h6)]:mb-2 [&_:is(h4,h5,h6)]:mt-5 [&_:is(h4,h5,h6)]:font-heading [&_:is(h4,h5,h6)]:text-base [&_:is(h4,h5,h6)]:font-bold [&_:is(h4,h5,h6)]:text-navy
  [&_blockquote]:mb-3 [&_blockquote]:rounded-xl [&_blockquote]:border [&_blockquote]:border-warning/40 [&_blockquote]:bg-warning/10 [&_blockquote]:px-4 [&_blockquote]:py-3 [&_blockquote]:text-navy
  [&_table]:my-3 [&_table]:w-full [&_table]:[overflow-wrap:normal] max-lg:[&_table]:block max-lg:[&_table]:overflow-x-auto [&_th]:bg-neutral-50 [&_th]:p-3 [&_th]:text-left [&_th]:text-sm [&_th]:text-navy
  [&_td]:border-t [&_td]:border-neutral-100 [&_td]:p-3 [&_td]:align-top`;

/** Texte éditorial courant : les étapes gardent leurs numéros. */
export const PROSE = `${PROSE_BASE} [&_ol]:my-3 [&_ol]:list-decimal [&_ol]:space-y-2 [&_ol]:pl-6 [&_ol>li]:pl-1`;

/** Titre d'une ligne dans une section. */
export const ITEM_TITLE = "font-heading text-base font-bold text-navy";

export function Prose({
  html,
  className = "",
}: {
  html: string;
  className?: string;
}) {
  return html ? (
    <HtmlContent html={html} className={`${PROSE} ${className}`} />
  ) : null;
}

/** Encart d'attention, avec son pictogramme. */
export const Notice = ({ html }: { html: string }) => (
  <div className="flex gap-3 rounded-xl border border-warning/40 bg-warning/10 px-4 py-3 text-navy">
    <TriangleAlert
      aria-hidden="true"
      className="mt-0.5 size-5 shrink-0 text-cta-700"
    />
    <Prose html={html} className="min-w-0 flex-1" />
  </div>
);

/** Texte placé avant une liste : une citation devient un encart d'attention. */
export function Lead({ html }: { html: string }) {
  const quote = /^\s*<blockquote>([\s\S]*?)<\/blockquote>([\s\S]*)$/i.exec(
    html,
  );
  if (!quote) return <Prose html={html} />;
  return (
    <>
      <Notice html={quote[1]} />
      <Prose html={quote[2].trim()} />
    </>
  );
}

/** Texte d'une ligne de liste : la saisie d'origine commence souvent en minuscule. */
export const ItemProse = ({ html }: { html: string }) => (
  <Prose html={html} className="first-letter:uppercase" />
);

/** En-tête de carte d'une section R3 : rang, surtitre du type, titre reçu. */
export const sectionCard = (section: GammeConseil) =>
  ({
    title: section.title,
    anchor: section.anchor,
    number: section.number,
    label: SECTION_LABELS[section.sectionType ?? ""],
    image: section.image,
    moreImages: section.moreImages,
    tone: "navy",
  }) as const;

const TOPICS: [RegExp, LucideIcon][] = [
  [/prix|co[ûu]t|combien (?:vaut|payer)/i, CircleDollarSign],
  [/voyant|témoin|temoin|pression/i, Gauge],
  [/bruit|sifflement|grincement|claquement|couinement/i, Volume2],
  [/vibration|à-coup|tremblement/i, Activity],
  [/fréquence|tous les|intervalle|durée|kilom|quand|combien de temps/i, Timer],
  [/erreur|risque|danger/i, TriangleAlert],
  [/soi.même|garage|outil/i, Wrench],
  [/joint/i, CircleDot],
  [/bouchon|visserie/i, Hexagon],
  [/serrage/i, Settings],
  // Un liquide nommé par la ligne ; « fuite » seule garde le pictogramme neutre.
  [/vidange|liquide|fluide|huile/i, Droplets],
  [/choisir|différence|adaptable/i, SlidersHorizontal],
  [/référence|compatible/i, ScanLine],
  [/habitacle/i, Fan],
  [/\bair\b/i, Wind],
  [/carburant|essence|diesel/i, Fuel],
  [/batterie/i, Battery],
  [/bougie|faisceau/i, Plug],
  [/frein|disque/i, Disc],
];

export const topicIcon = (text: string, fallback: LucideIcon) =>
  TOPICS.find(([pattern]) => pattern.test(text))?.[1] ?? fallback;

export function IconBadge({ icon: Icon }: { icon: LucideIcon }) {
  return (
    <span
      aria-hidden="true"
      className="flex size-11 shrink-0 items-center justify-center rounded-full bg-navy-50 text-navy"
    >
      <Icon className="size-5" />
    </span>
  );
}

/** Dessin de la maquette, à la place d'un pictogramme. Décoratif. */
export const Drawing = ({
  src,
  className = "size-11 shrink-0",
}: {
  src: string;
  className?: string;
}) => (
  <img
    src={src}
    alt=""
    width={56}
    height={56}
    loading="lazy"
    className={`object-contain ${className}`}
  />
);

/** Dessin que le texte contourne : la colonne reste large sur téléphone. */
export const DRAWING_ASIDE = "float-right mb-1 ml-3 size-14";

/** Correctif ou contrôle donné par la ligne, jamais déduit. */
function ItemFix({ html }: { html: string }) {
  return (
    <div className="mt-2 flex gap-2">
      <Check
        aria-hidden="true"
        className="mt-1 size-4 shrink-0 text-success"
        strokeWidth={3}
      />
      <ItemProse html={html} />
    </div>
  );
}

function ItemText({ item }: { item: GuideItem }) {
  return (
    <div className="min-w-0 flex-1">
      {item.title && <p className={ITEM_TITLE}>{item.title}</p>}
      <ItemProse html={item.html} />
    </div>
  );
}

/** Liste reçue, une ligne par élément, avec le texte qui l'entoure. */
export function ItemRows({
  list,
  icon,
}: {
  list: GuideList;
  icon: LucideIcon;
}) {
  // Sans intitulé sur chaque ligne, une liste à puces se lit mieux que des rangées.
  const titled = !list.ordered && list.items.every((item) => item.title);
  const List = list.ordered ? "ol" : "ul";
  return (
    <div className="space-y-4">
      <Prose html={list.before} />
      <List className={titled ? "divide-y divide-neutral-100" : "space-y-3"}>
        {list.items.map((item, index) => (
          <li
            key={index}
            className={titled ? "flex gap-4 py-4 first:pt-0" : "flex gap-3"}
          >
            {titled ? (
              <IconBadge icon={topicIcon(item.title ?? "", icon)} />
            ) : list.ordered ? (
              <span
                aria-hidden="true"
                className="min-w-6 shrink-0 font-mono leading-relaxed text-cta-700"
              >
                {index + 1}.
              </span>
            ) : (
              <span
                aria-hidden="true"
                className="mt-2.5 size-2 shrink-0 rounded-full bg-cta"
              />
            )}
            <div className="min-w-0 flex-1">
              <ItemText item={item} />
              {item.fix && <ItemFix html={item.fix} />}
            </div>
          </li>
        ))}
      </List>
      <Prose html={list.after} />
    </div>
  );
}

/** Consigne d'arrêt écrite dans le texte reçu : jamais déduite. */
const STOP =
  /s['’]arrêter|arrêtez-vous|ne (?:pas|plus) (?:rouler|redémarrer|reprendre la route)|ne (?:roulez|redémarrez) (?:pas|plus)/i;

/**
 * Symptômes : ceux qui demandent l'arrêt passent en tête, en alerte. Pour les
 * autres, la cause reste visible et le contrôle documenté se déplie.
 */
export function SymptomRows({
  list,
  icon,
}: {
  list: GuideList;
  icon: LucideIcon;
}) {
  const urgent = list.items.filter((item) =>
    STOP.test(`${item.html} ${item.fix ?? ""}`),
  );
  const others = list.items.filter((item) => !urgent.includes(item));
  const drawings = topicDrawings(others.map((item) => item.title));
  return (
    <div className="space-y-4">
      <Prose html={list.before} />
      {urgent.map((item, index) => (
        <div
          key={index}
          className="flex gap-4 rounded-xl border border-error/40 bg-error/5 p-4"
        >
          <OctagonAlert
            aria-hidden="true"
            className="mt-0.5 size-8 shrink-0 text-error"
          />
          <div className="min-w-0 flex-1">
            <p className="text-sm font-bold uppercase tracking-wide text-error">
              Arrêt en sécurité
            </p>
            <ItemText item={item} />
            {item.fix && <ItemFix html={item.fix} />}
          </div>
        </div>
      ))}
      {others.length > 0 && (
        <div className="divide-y divide-neutral-100 rounded-xl border border-neutral-100">
          {others.map((item, index) => {
            const row = (
              <>
                {drawings[index] ? (
                  <Drawing src={drawings[index]} />
                ) : (
                  <IconBadge icon={topicIcon(item.title ?? "", icon)} />
                )}
                <ItemText item={item} />
              </>
            );
            const layout = "flex items-center gap-4 px-4 py-3";
            return item.fix ? (
              <details key={index} className="group">
                <summary
                  className={`${layout} cursor-pointer list-none rounded-xl hover:bg-neutral-50 [&::-webkit-details-marker]:hidden`}
                >
                  {row}
                  <ChevronDown
                    aria-hidden="true"
                    className="size-7 shrink-0 rounded-full bg-navy-50 p-1.5 text-secondary transition-transform group-open:rotate-180 motion-reduce:transition-none"
                  />
                </summary>
                <div className="px-4 pb-4 sm:pl-19">
                  <ItemFix html={item.fix} />
                </div>
              </details>
            ) : (
              <div key={index} className={layout}>
                {row}
              </div>
            );
          })}
        </div>
      )}
      <Prose html={list.after} />
    </div>
  );
}
