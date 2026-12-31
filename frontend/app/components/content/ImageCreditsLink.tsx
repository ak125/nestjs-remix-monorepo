import { Link } from "react-router";

/** Ancre des crédits d'une gamme dans les mentions légales. */
export const imageCreditsId = (pgId: number | string) =>
  `credits-photos-${pgId}`;

/**
 * Lien discret de bas de page vers les auteurs des photos de la gamme.
 * Les noms ne sont ni affichés ni transmis ici : la page des mentions légales les lit en base.
 */
export function ImageCreditsLink({
  pgId,
  shown = false,
}: {
  pgId: number | string;
  /** Une photo de la page a un auteur à citer. */
  shown?: boolean;
}) {
  if (!shown) return null;
  return (
    <p className="mt-6 text-center text-xs text-neutral-600">
      <Link
        to={`/mentions-legales#${imageCreditsId(pgId)}`}
        className="inline-flex min-h-11 items-center px-3 underline underline-offset-2 hover:text-navy focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-secondary"
      >
        Crédits photos
      </Link>
    </p>
  );
}
