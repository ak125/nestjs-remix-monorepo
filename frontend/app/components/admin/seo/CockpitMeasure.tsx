/** Affichage commun des mesures du SEO Hub : une valeur absente se dit, jamais 0. */
import {
  type CockpitScore,
  type CockpitStatus,
  type Measure,
  type MeasureStatus,
} from "@repo/seo-types";
import { AlertTriangle } from "lucide-react";
import { cn } from "~/lib/utils";

const STATUS_LABEL: Record<MeasureStatus, string> = {
  verifie: "Vérifié",
  ancien: "Ancien",
  partiel: "Partiel",
  indisponible: "Indisponible",
  non_mesure: "Non mesuré",
};

export const COCKPIT_STATUS_LABEL: Record<CockpitStatus, string> = {
  HEALTHY: "Bon",
  WARNING: "À surveiller",
  CRITICAL: "Critique",
  UNKNOWN: "Non conclu",
};

export const formatScore = ({ min, max }: CockpitScore): string =>
  min === max ? `${max} %` : `${min} à ${max} %`;

const formatDate = (iso: string): string =>
  new Date(iso).toLocaleString("fr-FR", {
    dateStyle: "short",
    ...(iso.length > 10 && { timeStyle: "short" }),
    timeZone: "Europe/Paris",
  });

/** `measure` absent : la lecture entière a échoué, `cause` dit pourquoi. */
export function CockpitMeasure({
  measure,
  cause,
  className,
  detail = true,
}: {
  measure?: Measure | null;
  cause?: string | null;
  className?: string;
  detail?: boolean;
}) {
  const status: MeasureStatus = measure?.statut ?? "indisponible";
  const value = measure?.valeur;
  const why = measure?.cause ?? cause;
  return (
    <span data-statut={status} title={why ?? undefined}>
      <span
        className={cn(
          "font-bold",
          className,
          value == null && "text-base font-medium text-gray-500",
        )}
      >
        {value == null
          ? STATUS_LABEL[status]
          : `${value.toLocaleString("fr-FR")}${measure?.unite === "%" ? " %" : ""}`}
      </span>
      {detail && (
        <span className="block text-xs font-normal text-gray-500">
          {[
            value != null && status !== "verifie" && STATUS_LABEL[status],
            why,
            measure?.couverture,
            measure?.observe_le && `lu le ${formatDate(measure.observe_le)}`,
          ]
            .filter(Boolean)
            .join(" · ")}
        </span>
      )}
    </span>
  );
}

export function UnavailableNotice({
  title,
  cause,
}: {
  title: string;
  cause: string;
}) {
  return (
    <p
      role="status"
      className="flex items-center justify-center gap-2 py-6 text-sm text-amber-800"
    >
      <AlertTriangle className="h-5 w-5 shrink-0" aria-hidden />
      {title} : {cause}
    </p>
  );
}

export { formatDate as formatCockpitDate };
