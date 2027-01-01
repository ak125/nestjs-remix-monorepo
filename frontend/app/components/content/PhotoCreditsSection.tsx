import {
  ImageCredits,
  type GammePhotoCredits,
} from "~/components/content/ImageCredits";
import { imageCreditsId } from "~/components/content/ImageCreditsLink";

/** « Crédits photos » des mentions légales : une entrée par gamme, lue en base. */
export function PhotoCreditsSection({
  gammes,
}: {
  /** null = lecture impossible, à ne pas confondre avec « personne à citer ». */
  gammes: GammePhotoCredits[] | null;
}) {
  if (gammes?.length === 0) return null;
  return (
    <section
      aria-labelledby="credits-photos"
      className="mb-8 rounded-xl bg-white p-6 shadow-sm md:p-8"
    >
      <h2
        id="credits-photos"
        className="mb-4 scroll-mt-24 text-xl font-bold text-gray-900"
      >
        Crédits photos
      </h2>
      {gammes ? (
        <>
          <p className="mb-6 text-sm leading-relaxed text-gray-600">
            Les crédits ci-dessous indiquent les sources des images et, quand il
            est identifié, leur emplacement dans la page ou le guide. La mention
            «&nbsp;retouchée&nbsp;» peut désigner un recadrage, un ajustement de
            la lumière, un détourage ou la suppression de marques ou de textes.
            Citer une source ne signifie pas que son auteur approuve les
            retouches ou recommande AutoMecanik.
          </p>
          <ul className="space-y-6">
            {gammes.map(({ pgId, gamme, credits }) => (
              <li
                key={pgId}
                id={imageCreditsId(pgId)}
                className="scroll-mt-24 rounded-lg target:bg-blue-50 target:p-4"
              >
                <h3 className="mb-1 text-base font-semibold text-gray-900">
                  {gamme}
                </h3>
                <ImageCredits credits={credits} className="text-sm" />
              </li>
            ))}
          </ul>
        </>
      ) : (
        <p className="text-gray-600">
          Les crédits photos ne peuvent pas être affichés pour le moment.
        </p>
      )}
    </section>
  );
}
