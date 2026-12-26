/**
 * Feuille d'un document du compte : facture, avoir ou récapitulatif de commande
 * (mandat NB, modèle version 2). Affichage seul : textes et montants arrivent
 * prêts. Pour une facture ou un avoir, ce sont ceux du PDF.
 */

/** Vendeur, tel que le rend `GET /api/orders/:id/invoice`. */
export interface Seller {
  name: string;
  lines: string[];
  capital: string | null;
}

export interface SheetLine {
  label: string;
  detail?: string | null;
  tax?: string | null;
  quantity: string;
  unitTtc: string;
  totalTtc: string;
}

export interface SheetRow {
  label: string;
  value: string;
}

export interface BillingDocumentSheetProps {
  title: string;
  meta: SheetRow[];
  /** Absent si le backend n'a pas répondu : rien n'est inventé. */
  seller: Seller | null;
  parties: Array<{ title: string; lines: string[] }>;
  lines: SheetLine[];
  /** Détail qui mène au total (récapitulatif de commande). */
  before?: SheetRow[];
  totalTtc: string;
  /** Sous le total, plus discret : TVA et HT d'une facture. */
  after?: SheetRow[];
  settlement?: { strong: string; text?: string | null } | null;
  notes?: string[];
}

const CELL = "flex justify-between gap-4 sm:table-cell sm:py-3 sm:text-right";

function CellLabel({ children }: { children: string }) {
  return <span className="text-muted-foreground sm:hidden">{children}</span>;
}

export function BillingDocumentSheet({
  title,
  meta,
  seller,
  parties,
  lines,
  before = [],
  totalTtc,
  after = [],
  settlement,
  notes = [],
}: BillingDocumentSheetProps) {
  return (
    <article className="space-y-8 text-foreground">
      <header className="grid gap-6 sm:grid-cols-2">
        <div className="text-sm">
          <img
            src="/logo-automecanik-v2.svg"
            alt="AutoMecanik"
            width={222}
            height={50}
            className="mb-4 h-auto w-52"
          />
          {seller && (
            <address className="not-italic text-muted-foreground">
              <p className="font-semibold text-foreground">{seller.name}</p>
              {seller.lines.map((line) => (
                <p key={line}>{line}</p>
              ))}
            </address>
          )}
        </div>
        <div>
          <h1 className="mb-3 text-3xl font-bold">{title}</h1>
          <dl className="space-y-1 text-sm">
            {meta.map((row) => (
              <div key={row.label} className="flex justify-between gap-4">
                <dt className="text-muted-foreground">{row.label}</dt>
                <dd className="break-all text-right font-medium">
                  {row.value}
                </dd>
              </div>
            ))}
          </dl>
        </div>
      </header>

      <div className="grid gap-6 border-t border-border pt-6 sm:grid-cols-2">
        {parties.map((party) => (
          <section key={party.title} className="break-words text-sm">
            <h2 className="mb-1 text-base font-semibold tracking-normal">
              {party.title}
            </h2>
            {party.lines.map((line, i) => (
              <p key={i}>{line}</p>
            ))}
          </section>
        ))}
      </div>

      <table className="block w-full text-sm sm:table">
        <thead className="hidden sm:table-header-group">
          <tr className="border-b border-border text-muted-foreground">
            <th scope="col" className="py-2 text-left font-medium">
              Article
            </th>
            <th scope="col" className="py-2 text-right font-medium">
              Quantité
            </th>
            <th scope="col" className="py-2 text-right font-medium">
              Prix unitaire TTC
            </th>
            <th scope="col" className="py-2 text-right font-medium">
              Total TTC
            </th>
          </tr>
        </thead>
        <tbody className="block border-t border-border sm:table-row-group sm:border-t-0">
          {lines.map((line, i) => (
            <tr
              key={i}
              className="block space-y-1 border-b border-border py-3 sm:table-row sm:py-0"
            >
              <td className="block break-words sm:table-cell sm:py-3 sm:pr-4">
                <p className="font-semibold">{line.label}</p>
                {line.detail && <p>{line.detail}</p>}
                {line.tax && (
                  <p className="text-xs text-muted-foreground">{line.tax}</p>
                )}
              </td>
              <td className={CELL}>
                <CellLabel>Quantité</CellLabel>
                {line.quantity}
              </td>
              <td className={`${CELL} whitespace-nowrap`}>
                <CellLabel>Prix unitaire TTC</CellLabel>
                {line.unitTtc}
              </td>
              <td className={`${CELL} whitespace-nowrap font-semibold`}>
                <CellLabel>Total TTC</CellLabel>
                {line.totalTtc}
              </td>
            </tr>
          ))}
        </tbody>
      </table>

      <dl className="ml-auto w-full space-y-1 text-sm sm:w-80">
        {before.map((row) => (
          <div key={row.label} className="flex justify-between gap-4">
            <dt>{row.label}</dt>
            <dd>{row.value}</dd>
          </div>
        ))}
        <div className="flex items-baseline justify-between gap-4 py-2 text-2xl font-bold">
          <dt>Total TTC</dt>
          <dd className="whitespace-nowrap">{totalTtc}</dd>
        </div>
        {after.map((row) => (
          <div
            key={row.label}
            className="flex justify-between gap-4 text-muted-foreground"
          >
            <dt>{row.label}</dt>
            <dd>{row.value}</dd>
          </div>
        ))}
      </dl>

      {settlement && (
        <p className="rounded-lg bg-muted px-4 py-3 text-sm">
          <strong>{settlement.strong}</strong>
          {settlement.text ? ` ${settlement.text}` : null}
        </p>
      )}

      {(notes.length > 0 || seller?.capital) && (
        <footer className="space-y-1 text-xs text-muted-foreground">
          {notes.map((note) => (
            <p key={note}>{note}</p>
          ))}
          {seller?.capital && <p>{seller.capital}</p>}
        </footer>
      )}
    </article>
  );
}
