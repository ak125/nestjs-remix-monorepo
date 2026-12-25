/**
 * Textes des mails d'annulation, de remboursement et de rupture : modèles du
 * bloc « Écrire au client » (mandat CG), puis, en fin de fichier, mails
 * automatiques (mandat NQ-2). Tous les textes sont ici, et seulement ici.
 *
 * Texte brut, prérempli avec la commande (numéro, date, lignes, montant),
 * modifiable avant l'aperçu. Structure reprise du skill
 * `order-rupture-equivalence` (§7 proposition, §8 annulation). Les textes
 * restent à relire par l'owner : ce fichier ne contient aucune donnée client.
 *
 * Un passage à écrire à la main est marqué `[À COMPLÉTER : …]` ; l'envoi est
 * refusé tant qu'il en reste un.
 *
 * Annuler la commande, annuler le paiement et rembourser sont trois faits
 * distincts. Les deux modèles qui affirment le sort du paiement sont bloqués
 * tant que l'état d'encaissement enregistré ne le prouve pas. Cet état ne porte
 * aucun montant quand il vaut « annulé » ou « remboursé » : le montant
 * remboursé reste à écrire à la main, jamais repris du total de la commande.
 * Sans preuve, « suite du paiement à préciser » laisse ce passage à écrire.
 */
import type { CancellationOrigin } from '../events/order.events';
import { textFromCents } from './order-billing.calc';

export const PLACEHOLDER_MARK = '[À COMPLÉTER';

export const CUSTOMER_MAIL_TEMPLATES = [
  'cancel-payment-voided',
  'cancel-refunded',
  'cancel-payment-to-specify',
  'stock-out-equivalent',
  'ask-vehicle-or-reference',
  'free',
] as const;

export type CustomerMailTemplate = (typeof CUSTOMER_MAIL_TEMPLATES)[number];

const CUSTOMER_MAIL_TEMPLATE_LABELS: Record<CustomerMailTemplate, string> = {
  'cancel-payment-voided': 'Annulation — paiement annulé avant encaissement',
  'cancel-refunded': 'Annulation — remboursement fait dans Paybox',
  'cancel-payment-to-specify': 'Annulation — suite du paiement à préciser',
  'stock-out-equivalent': 'Rupture — équivalent proposé',
  'ask-vehicle-or-reference':
    "Demande d'immatriculation ou de référence de la pièce",
  free: 'Message libre',
};

export interface CustomerMailContext {
  orderId: string;
  orderDate: string | null;
  customerFirstName: string | null;
  customerLastName: string | null;
  lines: Array<{
    name: string | null;
    brand: string | null;
    reference: string | null;
    quantity: string | number | null;
  }>;
}

/** État d'encaissement enregistré, ou null s'il ne prouve rien. */
export type PaymentProof = 'cancelled' | 'refunded' | null;

const REQUIRED_PROOF: Partial<Record<CustomerMailTemplate, PaymentProof>> = {
  'cancel-payment-voided': 'cancelled',
  'cancel-refunded': 'refunded',
};

const CANCELLATION_TEMPLATES: readonly CustomerMailTemplate[] = [
  'cancel-payment-voided',
  'cancel-refunded',
  'cancel-payment-to-specify',
];

/**
 * Motif du blocage d'un modèle, ou null s'il est utilisable. Une commande payée
 * ne passe pas au statut « annulée » par le bouton : un paiement enregistré
 * annulé ou remboursé suffit alors à permettre un texte d'annulation.
 */
export function templateBlockedReason(
  template: CustomerMailTemplate,
  proof: PaymentProof,
  orderCancelled: boolean,
): string | null {
  if (!CANCELLATION_TEMPLATES.includes(template)) return null;
  if (!orderCancelled && !proof) return "Cette commande n'est pas annulée";
  const required = REQUIRED_PROOF[template];
  if (!required || required === proof) return null;
  return required === 'cancelled'
    ? "Aucune annulation de paiement n'est enregistrée sur cette commande"
    : "Aucun remboursement n'est enregistré sur cette commande";
}

/** Modèle à ouvrir après une annulation : sans preuve, le paiement reste à préciser. */
export function templateAfterCancellation(
  proof: PaymentProof,
): CustomerMailTemplate {
  if (proof === 'cancelled') return 'cancel-payment-voided';
  if (proof === 'refunded') return 'cancel-refunded';
  return 'cancel-payment-to-specify';
}

interface PrefilledCustomerMail {
  template: CustomerMailTemplate;
  label: string;
  subject: string;
  body: string;
}

function todo(what: string): string {
  return `${PLACEHOLDER_MARK} : ${what}]`;
}

/** « 17/11/2026 », heure de Paris ; date illisible ⇒ passage à compléter. */
function formatOrderDate(value: string | null): string {
  const d = value ? new Date(value) : null;
  if (!d || Number.isNaN(d.getTime())) return todo('date de la commande');
  return new Intl.DateTimeFormat('fr-FR', {
    timeZone: 'Europe/Paris',
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
  }).format(d);
}

function clean(v: string | null | undefined): string {
  return String(v ?? '')
    .replace(/\s+/g, ' ')
    .trim();
}

function lineText(line: CustomerMailContext['lines'][number]): string {
  const qty = clean(String(line.quantity ?? '')) || '1';
  const item = [clean(line.name), clean(line.brand)].filter(Boolean).join(' ');
  const ref = clean(line.reference);
  return `- ${qty} × ${item || todo('pièce')}${ref ? `, réf. ${ref}` : ''}`;
}

function greeting(ctx: CustomerMailContext): string {
  const name = [clean(ctx.customerFirstName), clean(ctx.customerLastName)]
    .filter(Boolean)
    .join(' ');
  return name ? `Bonjour ${name},` : 'Bonjour,';
}

/** « <intro> n° … du … : » puis les pièces, une par ligne. */
function orderRecap(
  ctx: CustomerMailContext,
  intro = 'Votre commande',
): string {
  const lines = ctx.lines.length
    ? ctx.lines.map(lineText).join('\n')
    : `- ${todo('pièces commandées')}`;
  return `${intro} n° ${ctx.orderId} du ${formatOrderDate(ctx.orderDate)} :\n${lines}`;
}

const SIGNATURE = "Cordialement,\nL'équipe AutoMecanik";
const APOLOGY = 'Nous vous prions de nous excuser pour ce contretemps.';

const CANCELLED = `Nous avons annulé cette commande. Motif : ${todo('motif, par exemple « notre fournisseur est en rupture de stock »')}.`;

function paragraphs(...parts: string[]): string {
  return parts.join('\n\n');
}

export function buildCustomerMail(
  template: CustomerMailTemplate,
  ctx: CustomerMailContext,
): PrefilledCustomerMail {
  const label = CUSTOMER_MAIL_TEMPLATE_LABELS[template];
  switch (template) {
    case 'cancel-payment-voided':
      return {
        template,
        label,
        subject: `Votre commande ${ctx.orderId} est annulée`,
        body: paragraphs(
          greeting(ctx),
          orderRecap(ctx),
          CANCELLED,
          'Votre paiement a été annulé avant encaissement : aucun montant ne sera prélevé.',
          APOLOGY,
          SIGNATURE,
        ),
      };
    case 'cancel-refunded':
      return {
        template,
        label,
        subject: `Votre commande ${ctx.orderId} : remboursement`,
        body: paragraphs(
          greeting(ctx),
          orderRecap(ctx),
          CANCELLED,
          `Un remboursement de ${todo('montant remboursé, lu dans Paybox')} a été fait sur le moyen de paiement utilisé pour cette commande.`,
          APOLOGY,
          SIGNATURE,
        ),
      };
    case 'cancel-payment-to-specify':
      return {
        template,
        label,
        subject: `Votre commande ${ctx.orderId} est annulée`,
        body: paragraphs(
          greeting(ctx),
          orderRecap(ctx),
          `Nous avons annulé cette commande. ${todo('motif, ou « à votre demande »')}`,
          todo("ce qu'il advient du paiement, vérifié dans Paybox ou PayPal"),
          todo(
            "excuses si l'annulation vient de nous, sinon supprimez ce passage",
          ),
          SIGNATURE,
        ),
      };
    case 'stock-out-equivalent': {
      return {
        template,
        label,
        subject: `Votre commande ${ctx.orderId} : une proposition pour votre pièce`,
        body: paragraphs(
          greeting(ctx),
          orderRecap(ctx),
          `La pièce que vous avez commandée n'est pas disponible chez notre fournisseur. ${todo('date de retour donnée par le fournisseur, ou supprimez ce passage')} Nous avons cherché un équivalent. ${todo("disponibilité et délai de l'équivalent, vérifiés aujourd'hui")}`,
          `NOTRE PROPOSITION\n${todo("marque et référence de l'équivalent, références d'origine constructeur communes, caractéristiques")}`,
          `VOTRE VÉHICULE\n${todo('véhicules couverts ; véhicules non couverts, suivis de « si vous roulez en <modèle>, ne payez pas et répondez à ce mail »')}`,
          `LE PRIX\n${todo('quantité × prix = total ; déjà réglé ; reste à régler')}`,
          `POUR ACCEPTER\n${todo(`sans supplément, « Répondez à ce mail pour accepter. » ; avec supplément, « Réglez le supplément par carte bancaire avec le lien reçu dans notre mail "Commande ${ctx.orderId} : supplément à valider". »`)}`,
          `Si cette proposition ne vous convient pas, répondez à ce mail : nous annulerons la commande. ${todo('suite prévue pour le paiement, vérifiée dans Paybox')}`,
          SIGNATURE,
        ),
      };
    }
    case 'ask-vehicle-or-reference':
      return {
        template,
        label,
        subject: `Votre commande ${ctx.orderId} : une précision pour vérifier la pièce`,
        body: paragraphs(
          greeting(ctx),
          orderRecap(ctx),
          "Avant d'expédier votre commande, nous voulons vérifier que la pièce correspond à votre véhicule. Pouvez-vous nous indiquer, en réponse à ce mail, l'immatriculation du véhicule ou la référence d'origine constructeur de la pièce ?",
          SIGNATURE,
        ),
      };
    case 'free':
      return {
        template,
        label,
        subject: `Votre commande ${ctx.orderId}`,
        body: paragraphs(greeting(ctx), todo('votre message'), SIGNATURE),
      };
  }
}

export function buildAllCustomerMails(
  ctx: CustomerMailContext,
): PrefilledCustomerMail[] {
  return CUSTOMER_MAIL_TEMPLATES.map((t) => buildCustomerMail(t, ctx));
}

// ── Mails automatiques (mandat NQ-2) ────────────────────────────────────────

/** Fait qui déclenche le mail ; un seul mail par commande et par nature. */
export type AutomaticMailFact =
  | { nature: 'cancelled-unpaid'; reason: string }
  | { nature: 'payment-voided' }
  | { nature: 'payment-refunded'; refundedAmountCents: number };

/** « Motif : … . », ou rien si le motif est vide. */
function reasonLine(reason: string): string[] {
  const text = clean(reason);
  if (!text) return [];
  return [`Motif : ${text}${/[.!?…]$/.test(text) ? '' : '.'}`];
}

/**
 * Mail automatique, en texte brut (échappé au rendu). À la demande du client :
 * ni motif, ni excuses, et une première phrase différente.
 */
export function buildAutomaticMail(
  fact: AutomaticMailFact,
  origin: CancellationOrigin,
  ctx: CustomerMailContext,
): { subject: string; body: string } {
  const asked = origin === 'customer';
  let subject: string;
  let intro: string;
  let payment: string;
  switch (fact.nature) {
    case 'cancelled-unpaid':
      subject = `Votre commande ${ctx.orderId} est annulée`;
      intro = asked
        ? 'À votre demande, nous avons annulé votre commande'
        : 'Nous avons annulé votre commande';
      payment =
        "Aucun paiement n'a été enregistré pour cette commande. Si vous pensez l'avoir réglée, répondez à ce mail.";
      break;
    case 'payment-voided':
      subject = `Votre commande ${ctx.orderId} est annulée, vous n'êtes pas débité`;
      intro = asked
        ? 'À votre demande, nous avons annulé votre commande'
        : 'Nous ne pouvons pas honorer votre commande';
      payment =
        "Votre paiement a été annulé avant d'être encaissé : aucun montant ne sera prélevé. Si votre banque affiche encore une opération en attente, elle disparaîtra sans action de votre part.";
      break;
    case 'payment-refunded': {
      const amount = `${textFromCents(fact.refundedAmountCents).replace('.', ',')} €`;
      subject = `Votre commande ${ctx.orderId} : remboursement de ${amount}`;
      intro = `${asked ? 'Suite à votre demande, nous' : 'Nous'} avons remboursé ${amount} pour votre commande`;
      payment =
        "Le remboursement est fait sur le moyen de paiement utilisé pour la commande. Son délai d'affichage sur votre compte dépend de votre banque.";
      break;
    }
  }
  const reason = fact.nature === 'cancelled-unpaid' ? fact.reason : '';
  return {
    subject,
    body: paragraphs(
      greeting(ctx),
      orderRecap(ctx, intro),
      ...(asked ? [] : reasonLine(reason)),
      payment,
      ...(asked ? [] : [APOLOGY]),
      SIGNATURE,
    ),
  };
}
