/**
 * Étapes séparées par montage (dépose, pose, contrôles). Le choix est commun à
 * toutes les sections de la page. Un montage que la fiche ne décrit pas est dit
 * absent : ses étapes ne sont jamais remplacées en silence par celles d'un autre.
 */

import { Link2 } from "lucide-react";
import { type ReactNode, useId } from "react";
import { parseMountings } from "~/components/blog/conseil/section-blocks";
import { type GammeConseil } from "~/components/blog/conseil/section-config";
import { ITEM_TITLE, Lead, Notice, sectionCard } from "./GuideBlocks";
import { mountingDrawing } from "./step-drawings";

export interface MountingChoice {
  /** Montage choisi sur la page ; vide tant que personne n'a choisi. */
  name?: string;
  onChange: (name: string) => void;
  /** Une section précédente pose déjà la question. */
  linked: boolean;
}

/** Montage affiché par une section : le choix du lecteur, sinon le premier décrit. */
const shownMounting = (names: string[], choice?: MountingChoice) =>
  choice?.name && names.includes(choice.name) ? choice.name : names[0];

const words = (text: string) =>
  text
    .normalize("NFD")
    .replace(/\p{M}/gu, "")
    .toLowerCase()
    .split(/[^a-z0-9]+/)
    .filter(Boolean);

/** Tous les mots du nom : « filtre à huile vissé » nomme « Filtre vissé », pas « Cartouche ». */
const isNamed = (name: string, alt: string) => {
  const said = new Set(words(alt));
  return words(name).every((word) => said.has(word));
};

/**
 * Carte d'une section à montages : ses photos suivent le choix du lecteur. Le texte
 * alternatif de la photo, saisi avec elle, dit quel montage elle montre ; une photo qui
 * n'en nomme aucun vaut pour tous. Sans photo pour un montage, la carte n'en a pas.
 */
export function mountingCard(section: GammeConseil, choice?: MountingChoice) {
  const card = sectionCard(section);
  const names = parseMountings(section.content)?.mountings.map((m) => m.name);
  if (!names || !card.image) return card;
  const shown = shownMounting(names, choice);
  const [image, ...moreImages] = [
    card.image,
    ...(card.moreImages ?? []),
  ].filter(({ alt }) => {
    const named = names.filter((name) => isNamed(name, alt));
    return !named.length || named.includes(shown);
  });
  return { ...card, image, moreImages };
}

/** Texte des étapes à l'écran : celui du montage affiché, sinon toute la section. */
export function shownSteps(html: string, choice?: MountingChoice) {
  const mountings = parseMountings(html)?.mountings;
  if (!mountings) return html;
  const shown = shownMounting(
    mountings.map(({ name }) => name),
    choice,
  );
  return mountings.find(({ name }) => name === shown)?.html ?? html;
}

export function ByMounting({
  html,
  choice,
  before,
  render,
  after,
}: {
  html: string;
  choice?: MountingChoice;
  /** Placé après le choix du montage, avant son contenu. */
  before?: (parts: { warning: string }) => ReactNode;
  render: (html: string) => ReactNode;
  after?: (parts: { warning: string; checklist: string }) => ReactNode;
}) {
  const group = useId();
  const parts = parseMountings(html);
  if (!parts) return render(html);

  const { mountings } = parts;
  const known = mountings.some(({ name }) => name === choice?.name);
  const selected = shownMounting(
    mountings.map(({ name }) => name),
    choice,
  );
  const single = mountings.length === 1;

  return (
    <div className="space-y-5">
      <Lead html={parts.before} />
      {single ? (
        <p className={ITEM_TITLE}>Montage décrit&nbsp;: {mountings[0].name}</p>
      ) : (
        <div>
          <div className="mb-3 flex flex-wrap items-center justify-between gap-x-4 gap-y-1">
            <p
              id={`${group}-label`}
              className="font-heading text-lg font-bold text-navy sm:text-xl"
            >
              {choice?.linked ? (
                "Votre montage"
              ) : (
                <>Quel est votre montage&nbsp;?</>
              )}
            </p>
            {choice?.linked && (
              <p className="flex items-center gap-2 text-sm font-medium text-secondary">
                <Link2 aria-hidden="true" className="size-4" />
                Même choix qu’au démontage
              </p>
            )}
          </div>
          <div
            role="radiogroup"
            aria-labelledby={`${group}-label`}
            className="grid grid-cols-2 gap-2.5"
          >
            {mountings.map(({ name, hint }) => {
              const art = mountingDrawing(name);
              return (
                <label
                  key={name}
                  className="relative flex min-h-11 cursor-pointer flex-col items-center gap-1 rounded-xl border border-neutral-200 p-3 text-center transition-colors hover:border-secondary has-[:checked]:border-secondary has-[:checked]:bg-navy-50 has-[:checked]:ring-1 has-[:checked]:ring-secondary has-[:focus-visible]:ring-2 has-[:focus-visible]:ring-offset-2 motion-reduce:transition-none sm:flex-row sm:gap-4 sm:pr-12 sm:text-left"
                >
                  {art && (
                    <img
                      src={art}
                      alt=""
                      width={72}
                      height={72}
                      loading="lazy"
                      className="size-16 shrink-0 sm:size-[4.5rem]"
                    />
                  )}
                  <span className="min-w-0">
                    <span className="block font-heading text-lg font-bold text-navy">
                      {name}
                    </span>
                    {hint && (
                      <span className="block text-sm leading-snug text-secondary">
                        {hint}
                      </span>
                    )}
                  </span>
                  <input
                    type="radio"
                    name={group}
                    value={name}
                    checked={name === selected}
                    onChange={() => choice?.onChange(name)}
                    className="absolute right-2 top-2 size-5 cursor-pointer accent-secondary focus-visible:outline-none sm:right-4 sm:top-1/2 sm:-translate-y-1/2"
                  />
                </label>
              );
            })}
          </div>
        </div>
      )}
      {choice?.name && !known && (
        <Notice html="<p>Ce guide ne décrit pas cette étape pour le montage choisi plus haut. Suivez la notice du véhicule.</p>" />
      )}
      {before?.(parts)}
      {mountings.map(({ name, html: steps }) => (
        <div key={name} hidden={name !== selected}>
          {!single && <h3 className="sr-only">{name}</h3>}
          {render(steps)}
        </div>
      ))}
      {after?.(parts)}
    </div>
  );
}
