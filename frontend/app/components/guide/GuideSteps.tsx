/**
 * GuideSteps — Numbered step-by-step procedure (S4_DEPOSE / S4_REPOSE).
 * Le compteur porte sur la section entière : une note entre deux listes ne
 * fait pas repartir la numérotation à 1.
 */

import { parseList, plainText } from "~/components/blog/conseil/section-blocks";
import {
  type GammeConseil,
  type GammeConseilImage,
  normalizeStepHtml,
} from "~/components/blog/conseil/section-config";
import { SectionImage } from "~/components/content/SectionImage";
import { HtmlContent } from "~/components/seo/HtmlContent";
import {
  Drawing,
  DRAWING_ASIDE,
  ITEM_TITLE,
  ItemProse,
  Lead,
  Notice,
  Prose,
  PROSE_BASE,
} from "./GuideBlocks";
import { GuideCard } from "./GuideCard";
import { TickList } from "./GuideChecklist";
import {
  ByMounting,
  mountingCard,
  type MountingChoice,
  shownSteps,
} from "./GuideMounting";
import { stepDrawings } from "./step-drawings";

const NUMBER =
  "flex size-8 shrink-0 items-center justify-center rounded-full bg-navy font-mono text-sm text-white";

// La numérotation repart à chaque sous-titre (deux procédures) et continue quand
// une simple note coupe la même procédure en plusieurs listes.
const RAW_STEPS = `[counter-reset:step] [&_:is(h3,h4,h5,h6)]:[counter-set:step_0] [&_ol]:list-none [&_ol>li]:relative [&_ol>li]:border-t [&_ol>li]:border-neutral-100 [&_ol>li:first-child]:border-t-0 [&_ol>li]:py-4 [&_ol>li]:pl-12 [&_ol>li]:[counter-increment:step]
  [&_ol>li]:before:absolute [&_ol>li]:before:left-0 [&_ol>li]:before:top-3.5 [&_ol>li]:before:flex [&_ol>li]:before:size-8 [&_ol>li]:before:items-center [&_ol>li]:before:justify-center [&_ol>li]:before:rounded-full [&_ol>li]:before:bg-navy [&_ol>li]:before:font-mono [&_ol>li]:before:text-sm [&_ol>li]:before:text-white [&_ol>li]:before:content-[counter(step)]`;

function StepList({
  html,
  photos,
}: {
  html: string;
  photos: GammeConseilImage[];
}) {
  const list = parseList(html);
  if (!list)
    return (
      <HtmlContent
        html={normalizeStepHtml(html)}
        className={`${PROSE_BASE} ${RAW_STEPS}`}
      />
    );
  // Trois colonnes quand la section est une courte suite d'étapes titrées.
  const short =
    list.items.length <= 3 && list.items.every((item) => item.title);
  const drawings = stepDrawings(
    list.items.map((item) => ({
      title: item.title,
      text: plainText(item.html),
    })),
  );
  return (
    <div className="space-y-4">
      <Lead html={list.before} />
      <ol
        className={`divide-y divide-neutral-100 ${short ? "sm:grid sm:grid-cols-3 sm:divide-x sm:divide-y-0" : ""}`}
      >
        {list.items.map((item, index) => {
          const shots = photos.filter(({ step }) => step === index + 1);
          return (
            <li
              key={index}
              className={`flex gap-3 py-4 first:pt-0 last:pb-0 sm:gap-4 ${short ? "sm:block sm:space-y-3 sm:px-4 sm:py-0 sm:first:pl-0 sm:last:pr-0" : ""}`}
            >
              <span aria-hidden="true" className={NUMBER}>
                {index + 1}
              </span>
              <div className="min-w-0 flex-1">
                {/* La photo de l'étape remplace son dessin. */}
                {!shots.length && drawings[index] && (
                  <Drawing
                    src={drawings[index]}
                    className={`${DRAWING_ASIDE} ${short ? "sm:float-none sm:mb-2 sm:ml-0 sm:size-20" : ""}`}
                  />
                )}
                {item.title && <p className={ITEM_TITLE}>{item.title}</p>}
                <ItemProse
                  html={item.fix ? `${item.html} → ${item.fix}` : item.html}
                />
                {shots.map((image) => (
                  <SectionImage
                    key={image.src}
                    hideOnError
                    src={image.src}
                    alt={image.alt}
                    caption={image.caption}
                    aiMention={image.aiMention}
                    aspectRatio={image.aspectRatio}
                    placement="full"
                    size="lg"
                    className="mb-0 mt-3 sm:[&_figcaption]:text-left sm:[&_img]:mx-0 sm:[&_img]:max-h-72 sm:[&_img]:[--photo-h:18rem]"
                  />
                ))}
              </div>
            </li>
          );
        })}
      </ol>
      <Prose html={list.after} />
    </div>
  );
}

export function GuideSteps({
  section,
  choice,
}: {
  section: GammeConseil;
  choice?: MountingChoice;
}) {
  const card = mountingCard(section, choice);
  const steps = shownSteps(section.content, choice);
  // Un numéro sans étape à l'écran ne fait pas disparaître la photo : elle reste sous le texte.
  const count = parseList(steps)?.items.length ?? 0;
  const inStep = ({ step }: GammeConseilImage) => !!step && step <= count;
  const photos = [card.image, ...(card.moreImages ?? [])].filter(
    (image) => !!image,
  );
  const [image, ...moreImages] = photos.filter((photo) => !inStep(photo));
  const stepPhotos = photos.filter(inStep);

  return (
    <GuideCard {...card} image={image} moreImages={moreImages}>
      <ByMounting
        html={section.content}
        choice={choice}
        render={(html) => (
          <StepList html={html} photos={html === steps ? stepPhotos : []} />
        )}
        after={({ warning, checklist }) => {
          const checks = parseList(checklist);
          return (
            <>
              {warning && <Notice html={warning} />}
              {checks ? (
                <TickList
                  title="Avant la remise en service"
                  items={checks.items}
                />
              ) : (
                <Prose html={checklist} />
              )}
            </>
          );
        }}
      />
    </GuideCard>
  );
}
