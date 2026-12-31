/**
 * GuideText — section de lecture du guide R3 (S1, S2, S3 et tout type futur) :
 * paragraphes, liste ou tableau de symptômes selon ce que l'API envoie.
 */

import { CircleCheck } from "lucide-react";
import { type ReactNode } from "react";
import {
  parseList,
  parseTable,
} from "~/components/blog/conseil/section-blocks";
import { type GammeConseil } from "~/components/blog/conseil/section-config";
import { ItemRows, Prose, sectionCard, SymptomRows } from "./GuideBlocks";
import { GuideCard } from "./GuideCard";
import { TickList } from "./GuideChecklist";

/** « À réunir avant de commencer : » annonce une liste de préparation. */
const PREPARATION =
  /<p>([^<.:]{0,20}(?:réunir|préparer|prévoir)[^<.:]{0,40}?)(?:\s|&nbsp;)*:<\/p>\s*$/i;

interface GuideTextProps {
  section: GammeConseil;
  children?: ReactNode;
}

export function GuideText({ section, children }: GuideTextProps) {
  const table = parseTable(section.content);
  const list = parseList(section.content);
  const preparation =
    section.sectionType === "S1" && list && PREPARATION.exec(list.before);
  return (
    <GuideCard {...sectionCard(section)}>
      {table?.kind === "symptoms" ? (
        <SymptomRows list={table} icon={CircleCheck} />
      ) : preparation ? (
        <div className="space-y-4">
          <Prose html={list.before.slice(0, preparation.index)} />
          <TickList
            title={preparation[1]}
            items={list.items}
            help="Cochez ce que vous avez réuni."
          />
          <Prose html={list.after} />
        </div>
      ) : list ? (
        <ItemRows list={list} icon={CircleCheck} />
      ) : (
        <div className="overflow-x-auto">
          <Prose html={section.content} />
        </div>
      )}
      {children}
    </GuideCard>
  );
}
