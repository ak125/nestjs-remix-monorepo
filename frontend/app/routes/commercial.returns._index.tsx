/**
 * Réclamations des clients — espace commercial, lecture seule.
 * Route: /commercial/returns
 *
 * Source : GET /api/support/claims. L'API ne connaît pas de type « retour » :
 * un retour ou un remboursement voulu par le client se lit dans la résolution
 * qu'il souhaite. L'API réserve les actions de traitement aux administrateurs.
 */

import { Inbox } from "lucide-react";
import { useState } from "react";
import {
  type LoaderFunctionArgs,
  type MetaFunction,
  Link,
  redirect,
  useLoaderData,
} from "react-router";
import { Alert } from "~/components/ui/alert";
import { Badge, type BadgeProps } from "~/components/ui/badge";
import { Card, CardContent } from "~/components/ui/card";
import { Input } from "~/components/ui/input";
import { getInternalApiUrl } from "~/utils/internal-api.server";
import { logger } from "~/utils/logger";
import { createNoIndexMeta } from "~/utils/meta-helpers";
import { requireUser } from "../auth/unified.server";

export const meta: MetaFunction = () =>
  createNoIndexMeta("Réclamations - Commercial");

/** Champs affichés ; le reste de la réclamation ne quitte pas le serveur. */
interface ClaimRow {
  id: string;
  type: string;
  status: string;
  title: string;
  description: string;
  expectedResolution: string;
  customerName: string;
  customerEmail: string;
  orderId?: string;
  createdAt: string;
}

type LoaderData =
  | { state: "read"; claims: ClaimRow[]; capped: boolean }
  | { state: "unreadable"; reason: "forbidden" | "error" };

/** Plafond de lignes d'une lecture Supabase : au-delà, l'API coupe la liste. */
const API_ROW_CAP = 1000;

const TYPE_LABELS: Record<string, string> = {
  defective_product: "Produit défectueux",
  wrong_product: "Mauvais produit reçu",
  missing_product: "Produit manquant",
  delivery_issue: "Problème de livraison",
  billing_issue: "Problème de facturation",
  service_complaint: "Plainte service",
  other: "Autre",
};

const STATUS: Record<
  string,
  { label: string; variant: BadgeProps["variant"] }
> = {
  open: { label: "Ouverte", variant: "destructive" },
  investigating: { label: "En cours d'examen", variant: "default" },
  pending_customer: { label: "En attente client", variant: "secondary" },
  pending_supplier: { label: "En attente fournisseur", variant: "secondary" },
  resolved: { label: "Résolue", variant: "outline" },
  closed: { label: "Clôturée", variant: "outline" },
  rejected: { label: "Rejetée", variant: "outline" },
};

const DONE_STATUSES = ["resolved", "closed", "rejected"];

export async function loader({
  request,
  context,
}: LoaderFunctionArgs): Promise<LoaderData> {
  // Une requête .data peut viser cette route sans exécuter la route parente.
  const user = await requireUser({ context });
  if (!user.level || user.level < 3) throw redirect("/unauthorized");

  const unreadable = (
    reason: "forbidden" | "error",
    cause: string,
  ): LoaderData => {
    logger.warn(`[commercial] réclamations illisibles (${cause})`);
    return { state: "unreadable", reason };
  };

  try {
    const response = await fetch(getInternalApiUrl("/api/support/claims"), {
      headers: {
        Accept: "application/json",
        Cookie: request.headers.get("Cookie") || "",
      },
    });
    if (!response.ok) {
      const refused = response.status === 401 || response.status === 403;
      return unreadable(
        refused ? "forbidden" : "error",
        `HTTP ${response.status}`,
      );
    }

    const claims: unknown = await response.json();
    if (!Array.isArray(claims)) return unreadable("error", "format inattendu");

    return {
      state: "read",
      capped: claims.length >= API_ROW_CAP,
      claims: (claims as ClaimRow[]).map((claim) => ({
        id: claim.id,
        type: claim.type,
        status: claim.status,
        title: claim.title,
        description: claim.description,
        expectedResolution: claim.expectedResolution,
        customerName: claim.customerName,
        customerEmail: claim.customerEmail,
        orderId: claim.orderId,
        createdAt: claim.createdAt,
      })),
    };
  } catch (error) {
    return unreadable(
      "error",
      error instanceof Error ? error.name : "erreur inconnue",
    );
  }
}

/** Fuseau fixé : le serveur et le navigateur doivent écrire la même date. */
function formatClaimDate(value: string): string {
  const date = new Date(value);
  return Number.isNaN(date.getTime())
    ? "Date inconnue"
    : date.toLocaleDateString("fr-FR", { timeZone: "Europe/Paris" });
}

export default function CommercialClaims() {
  const result = useLoaderData() as LoaderData;

  return (
    <div className="space-y-6 p-4 sm:p-6">
      <div>
        <h1 className="text-2xl font-bold text-gray-900 sm:text-3xl">
          Réclamations des clients
        </h1>
        <p className="mt-1 text-gray-600">
          Demandes déposées depuis un compte client : produit, livraison,
          facturation ou autre. Un retour ou un remboursement voulu par le
          client figure dans «&nbsp;Résolution souhaitée&nbsp;». Consultation
          seule.
        </p>
      </div>

      {result.state === "unreadable" ? (
        <Alert variant="error" title="Réclamations illisibles">
          <p className="text-sm">
            {result.reason === "forbidden"
              ? "Votre compte n'a pas le droit de lire les réclamations, ou votre session a expiré. Reconnectez-vous ou demandez l'accès à un administrateur."
              : "Le service des réclamations n'a pas répondu correctement. Des demandes peuvent être en attente. Rechargez la page dans quelques minutes."}
          </p>
        </Alert>
      ) : result.claims.length === 0 ? (
        <Card>
          <CardContent className="p-8 text-center sm:p-12">
            <Inbox className="mx-auto mb-4 h-12 w-12 text-gray-400" />
            <h2 className="mb-2 text-lg font-medium text-gray-900">
              Aucune réclamation
            </h2>
            <p className="text-gray-600">
              Le service n'a renvoyé aucune demande. Si vous en attendez une,
              prévenez un administrateur : une panne de lecture de la base donne
              la même réponse.
            </p>
          </CardContent>
        </Card>
      ) : (
        <ClaimList claims={result.claims} capped={result.capped} />
      )}
    </div>
  );
}

function ClaimList({
  claims,
  capped,
}: {
  claims: ClaimRow[];
  capped: boolean;
}) {
  const [search, setSearch] = useState("");
  const [status, setStatus] = useState("");
  const [type, setType] = useState("");

  const open = claims.filter((claim) => claim.status === "open").length;
  const done = claims.filter((claim) =>
    DONE_STATUSES.includes(claim.status),
  ).length;
  const counters = [
    { label: "Total", value: claims.length },
    { label: "Ouvertes", value: open },
    { label: "En cours", value: claims.length - open - done },
    { label: "Terminées", value: done },
  ];

  const needle = search.trim().toLocaleLowerCase("fr");
  const visible = claims.filter(
    (claim) =>
      (!status || claim.status === status) &&
      (!type || claim.type === type) &&
      (!needle ||
        [
          claim.id,
          claim.title,
          claim.orderId,
          claim.customerName,
          claim.customerEmail,
        ].some((field) => field?.toLocaleLowerCase("fr").includes(needle))),
  );

  return (
    <>
      <dl className="grid grid-cols-2 gap-4 lg:grid-cols-4">
        {counters.map((counter) => (
          <div
            key={counter.label}
            className="flex flex-col-reverse rounded-lg border bg-white p-4 text-center"
          >
            <dt className="text-sm text-gray-600">{counter.label}</dt>
            <dd className="text-2xl font-bold text-gray-900">
              {counter.value}
            </dd>
          </div>
        ))}
      </dl>
      {capped && (
        <p className="text-sm text-gray-600">
          Seules les {claims.length} demandes les plus récentes sont lues et
          comptées.
        </p>
      )}

      <div className="grid gap-4 md:grid-cols-3">
        <Input
          type="search"
          label="Rechercher"
          placeholder="Client, commande, titre"
          value={search}
          onChange={(event) => setSearch(event.target.value)}
        />
        <FilterSelect
          id="claim-status"
          label="Statut"
          allLabel="Tous les statuts"
          value={status}
          onChange={setStatus}
          options={Object.entries(STATUS).map(([value, { label }]) => [
            value,
            label,
          ])}
        />
        <FilterSelect
          id="claim-type"
          label="Type"
          allLabel="Tous les types"
          value={type}
          onChange={setType}
          options={Object.entries(TYPE_LABELS)}
        />
      </div>

      {visible.length === 0 ? (
        <p className="rounded-lg border bg-white p-8 text-center text-gray-600">
          Aucune des {claims.length} demandes ne correspond à ces critères.
        </p>
      ) : (
        <ul className="divide-y rounded-lg border bg-white">
          {visible.map((claim) => (
            <li
              key={claim.id}
              data-testid="claim-row"
              className="space-y-3 p-4 sm:p-6"
            >
              <div className="flex flex-wrap items-center gap-2">
                <Badge variant={STATUS[claim.status]?.variant ?? "outline"}>
                  {STATUS[claim.status]?.label ?? "Statut inconnu"}
                </Badge>
                <Badge variant="outline">
                  {TYPE_LABELS[claim.type] ?? "Type inconnu"}
                </Badge>
                <span className="text-sm text-gray-600">
                  Déposée le {formatClaimDate(claim.createdAt)}
                </span>
              </div>
              <div className="grid gap-3 md:grid-cols-3">
                <div className="min-w-0 break-words md:col-span-2">
                  <h2 className="text-base font-medium tracking-normal text-gray-900">
                    {claim.title}
                  </h2>
                  <p className="mt-1 text-sm text-gray-700">
                    <span className="font-medium">Résolution souhaitée : </span>
                    {claim.expectedResolution}
                  </p>
                  <details className="mt-1 text-sm text-gray-700">
                    <summary className="cursor-pointer py-1 text-primary underline">
                      Description du client
                    </summary>
                    <p className="whitespace-pre-line">{claim.description}</p>
                  </details>
                </div>
                <div className="min-w-0 text-sm break-words">
                  <p className="text-gray-900">{claim.customerName}</p>
                  <p className="text-gray-600">{claim.customerEmail}</p>
                  {claim.orderId && (
                    <Link
                      to={`/commercial/orders/${encodeURIComponent(claim.orderId)}`}
                      className="inline-block py-1 text-primary underline"
                    >
                      Commande {claim.orderId}
                    </Link>
                  )}
                </div>
              </div>
            </li>
          ))}
        </ul>
      )}
    </>
  );
}

function FilterSelect({
  id,
  label,
  allLabel,
  value,
  onChange,
  options,
}: {
  id: string;
  label: string;
  allLabel: string;
  value: string;
  onChange: (value: string) => void;
  options: [value: string, label: string][];
}) {
  return (
    <div className="space-y-1.5">
      <label
        htmlFor={id}
        className="text-sm font-medium leading-none text-foreground"
      >
        {label}
      </label>
      <select
        id={id}
        value={value}
        onChange={(event) => onChange(event.target.value)}
        className="h-11 w-full rounded-md border border-input bg-background px-3 text-base md:text-sm"
      >
        <option value="">{allLabel}</option>
        {options.map(([optionValue, optionLabel]) => (
          <option key={optionValue} value={optionValue}>
            {optionLabel}
          </option>
        ))}
      </select>
    </div>
  );
}
