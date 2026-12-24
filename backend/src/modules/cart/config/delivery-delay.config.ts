/**
 * Délais de livraison — SOURCE UNIQUE de la date estimée affichée au client.
 *
 * Décisions de Marwane du 24 décembre 2026 (mandat IC-10, question 176) :
 * expédition sous 24 à 48 h, puis 1 à 3 jours ouvrés en métropole et 3 à 5 en
 * Corse. Aucun délai n'a été donné pour Monaco : aucune date n'y est annoncée.
 *
 * Le délai de transport de chaque destination est porté par la table des
 * territoires (`shipping-calculator.service.ts`), sur la même ligne que le port.
 */
export interface BusinessDays {
  min: number;
  max: number;
}

/** « Expédié sous 24-48h ». */
const DISPATCH_BUSINESS_DAYS: Readonly<BusinessDays> = { min: 1, max: 2 };

export const TRANSIT_BUSINESS_DAYS = {
  metropole: { min: 1, max: 3 },
  corse: { min: 3, max: 5 },
} as const satisfies Record<string, BusinessDays>;

/** Premier et dernier jours de livraison attendus, au format AAAA-MM-JJ. */
export interface DeliveryEstimate {
  from: string;
  to: string;
}

const DAY_MS = 86_400_000;

const isoDay = (time: number): string =>
  new Date(time).toISOString().slice(0, 10);

/** Fériés à date fixe, en MM-JJ. */
const FIXED_HOLIDAYS: ReadonlySet<string> = new Set([
  ...['01-01', '05-01', '05-08', '07-14', '08-15', '11-01', '11-11', '12-25'],
]);

/** Lundi de Pâques, Ascension, lundi de Pentecôte : jours après Pâques. */
const EASTER_OFFSETS: ReadonlySet<number> = new Set([1, 39, 50]);

/** Dimanche de Pâques, calendrier grégorien (algorithme de Meeus). */
function easterSunday(year: number): number {
  const a = year % 19;
  const b = Math.floor(year / 100);
  const c = year % 100;
  const d = b - Math.floor(b / 4) - Math.floor((8 * b + 13) / 25);
  const h = (19 * a + d + 15) % 30;
  const l = (32 + 2 * (b % 4) + 2 * Math.floor(c / 4) - h - (c % 4)) % 7;
  const m = Math.floor((a + 11 * h + 22 * l) / 451);
  const n = h + l - 7 * m + 114;
  return Date.UTC(year, Math.floor(n / 31) - 1, (n % 31) + 1);
}

/** Ni samedi, ni dimanche, ni jour férié national. */
function isBusinessDay(time: number): boolean {
  const date = new Date(time);
  if (date.getUTCDay() === 0 || date.getUTCDay() === 6) return false;
  if (FIXED_HOLIDAYS.has(isoDay(time).slice(5))) return false;
  const sinceEaster = (time - easterSunday(date.getUTCFullYear())) / DAY_MS;
  return !EASTER_OFFSETS.has(sinceEaster);
}

function addBusinessDays(time: number, days: number): number {
  let result = time;
  for (let left = days; left > 0; ) {
    result += DAY_MS;
    if (isBusinessDay(result)) left--;
  }
  return result;
}

/** Jour en cours à Paris, à minuit UTC : le calcul ignore l'heure et le fuseau. */
function todayInParis(now: Date): number {
  return Date.parse(
    new Intl.DateTimeFormat('en-CA', { timeZone: 'Europe/Paris' }).format(now),
  );
}

export function estimateDelivery(
  transit: BusinessDays,
  now: Date = new Date(),
): DeliveryEstimate {
  const today = todayInParis(now);
  return {
    from: isoDay(
      addBusinessDays(today, DISPATCH_BUSINESS_DAYS.min + transit.min),
    ),
    to: isoDay(
      addBusinessDays(today, DISPATCH_BUSINESS_DAYS.max + transit.max),
    ),
  };
}
