import { type AiMention } from "~/types/r1-images.types";

const LABELS: Record<AiMention, string> = {
  generee: "Visuel généré par IA",
  modifiee: "Photo modifiée par IA",
};

/** Mention d'IA : du texte visible, relié à l'image par `aria-describedby`. */
export function AiImageMention({ id, kind }: { id: string; kind: AiMention }) {
  return (
    <span id={id} className="block">
      {LABELS[kind]}
    </span>
  );
}
