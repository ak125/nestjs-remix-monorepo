/**
 * video-performance.ts — lecture HORS LIGNE des mesures vidéo saisies à la main.
 *
 * Colonnes, jalons et limites : fafa-media-factory/manifests/metrics/README.md.
 * Seuils des formats courts : skill fafa-performance-analyzer. Aucune publication,
 * aucune écriture du CSV, aucune cause affirmée.
 *
 *   npx tsx scripts/analytics/video-performance.ts --mesures /chemin/video-performance.csv
 */
import { Refusal, parseArgs, readCsv, runCli } from './local-files';
import { wilsonUpper } from './opportunity-lens.logic';

type Row = Record<string, string>;
type Status = 'STRONG' | 'PASS' | 'FAIL' | 'UNKNOWN';
export interface Kpi {
  nom: string;
  valeur_pct: number | null;
  numerateur: number | null;
  denominateur: number | null;
  intervalle_95_pct: [number, number] | null;
  statut: Status;
  motif: string | null;
}

/** Plancher par groupe d'experimentReport, repris par fafa-performance-analyzer. */
export const MIN_DENOMINATOR = 30;
const MIN_REFERENCES = 3;
const SHORT_MAX_SEC = 180;

const num = (v?: string): number | null => {
  if (!v) return null;
  const n = Number(v.replace(',', '.'));
  return Number.isFinite(n) ? n : null;
};
const round = (n: number) => Math.round(n * 100) / 100;

interface Definition {
  nom: string;
  read: (r: Row) => {
    valeur: number | null;
    numerateur: number | null;
    denominateur: number | null;
  };
  /** Seuils V1 [PASS, STRONG], fixés pour les formats courts seulement. */
  short?: [number, number];
  levier: string;
}
const shown = (value: string, base: string) => (r: Row) => ({
  valeur: num(r[value]),
  numerateur: null,
  denominateur: num(r[base]),
});
const ratio = (top: string, base: string) => (r: Row) => {
  const [a, b] = [num(r[top]), num(r[base])];
  return {
    valeur: a !== null && b ? (a * 100) / b : null,
    numerateur: a,
    denominateur: b,
  };
};
const KPIS: Definition[] = [
  {
    nom: 'ctr_miniature',
    read: shown('ctr_miniature', 'impressions_miniature'),
    levier: 'titre et miniature',
  },
  {
    nom: 'part_recherche_youtube',
    read: ratio('vues_recherche', 'vues'),
    levier: 'titre et description',
  },
  {
    nom: 'retention_3s',
    read: shown('retention_3s', 'vues'),
    short: [50, 70],
    levier: 'démonstration : la montrer dès l’ouverture',
  },
  {
    nom: 'retention_50',
    read: shown('retention_50', 'vues'),
    short: [20, 35],
    levier: 'démonstration : resserrer le milieu',
  },
  {
    nom: 'clics_sur_vues',
    read: ratio('clics', 'vues'),
    short: [0.5, 2],
    levier: 'appel à l’action',
  },
  {
    nom: 'panier_sur_sessions',
    read: ratio('add_to_cart', 'sessions'),
    short: [1, 5],
    levier: 'page cible',
  },
];

const familyOf = (r: Row): 'long' | 'court' =>
  r.plateforme === 'youtube' ? 'long' : 'court';
/** Les anciens exports n'ont pas de jalon : leur relevé est défini à J+7. */
const milestoneOf = (r: Row): string => r.jalon || 'J7';

function median(values: number[]): number {
  const s = [...values].sort((a, b) => a - b);
  const mid = Math.floor(s.length / 2);
  return s.length % 2 ? s[mid] : (s[mid - 1] + s[mid]) / 2;
}

function kpiOf(def: Definition, r: Row, peers: Row[]): Kpi {
  const { valeur, numerateur, denominateur } = def.read(r);
  const base = {
    nom: def.nom,
    valeur_pct: valeur === null ? null : round(valeur),
    numerateur,
    denominateur,
    intervalle_95_pct:
      numerateur !== null && denominateur && numerateur <= denominateur
        ? ([
            round(
              100 * (1 - wilsonUpper(denominateur - numerateur, denominateur)),
            ),
            round(100 * wilsonUpper(numerateur, denominateur)),
          ] as [number, number])
        : null,
  };
  const unknown = (motif: string): Kpi => ({
    ...base,
    statut: 'UNKNOWN',
    motif,
  });
  if (valeur === null || denominateur === null) return unknown('non mesuré');
  if (denominateur < MIN_DENOMINATOR) return unknown('insufficient_sample');
  if (familyOf(r) === 'court' && def.short) {
    const [pass, strong] = def.short;
    const statut =
      valeur >= strong ? 'STRONG' : valeur >= pass ? 'PASS' : 'FAIL';
    return { ...base, statut, motif: 'seuils V1 des formats courts' };
  }
  const known = peers
    .map((p) => def.read(p))
    .filter(
      (p) => p.valeur !== null && (p.denominateur ?? 0) >= MIN_DENOMINATOR,
    )
    .map((p) => p.valeur as number);
  if (known.length < MIN_REFERENCES)
    return unknown('aucun seuil documenté ni assez de vidéos comparables');
  const reference = median(known);
  return {
    ...base,
    statut: valeur >= reference ? 'PASS' : 'FAIL',
    motif:
      'médiane de ' +
      known.length +
      ' vidéos de même format et même jalon : ' +
      round(reference) +
      ' %',
  };
}

export function analyzeVideos(input: Row[]) {
  const rows = [...new Map(input.map((r) => [JSON.stringify(r), r])).values()];
  const videos = rows.map((r) => {
    const peers = rows.filter(
      (p) =>
        p.video_id !== r.video_id &&
        p.plateforme === r.plateforme &&
        milestoneOf(p) === milestoneOf(r),
    );
    const kpis = KPIS.map((def) => kpiOf(def, r, peers));
    const failing = KPIS.filter((_, i) => kpis[i].statut === 'FAIL');
    const alertes: string[] = [];
    const duration = num(r.duree_sec);
    if (
      r.plateforme === 'youtube_shorts' &&
      duration !== null &&
      duration > SHORT_MAX_SEC
    ) {
      alertes.push(
        'durée au-delà d’un Short : relever sous la plateforme youtube',
      );
    }
    const orders = num(r.commandes_conservees);
    return {
      video_id: r.video_id,
      plateforme: r.plateforme,
      famille: familyOf(r),
      jalon: milestoneOf(r),
      gamme: r.gamme,
      kpis,
      duree_moyenne_sec: num(r.duree_moyenne_sec) ?? 'indisponible',
      commandes_conservees: orders ?? 'indisponible',
      alertes,
      action: failing.length
        ? {
            levier: failing[0].levier,
            preuve: failing[0].nom,
            statut: 'hypothèse à tester',
          }
        : {
            levier: null,
            preuve: null,
            statut: kpis.every((k) => k.statut === 'UNKNOWN')
              ? 'mesure insuffisante : aucune action'
              : 'aucun point faible mesuré : ne rien changer',
          },
    };
  });
  return {
    doublons: input.length - rows.length,
    limite:
      'comparaison observationnelle, jamais entre plateformes ou jalons différents ; aucune cause établie',
    videos,
  };
}

export function main(argv: string[]): string {
  const [file] = parseArgs(argv, ['mesures']).get('mesures') ?? [];
  if (!file) throw new Refusal('--mesures est requis');
  return JSON.stringify(analyzeVideos(readCsv(file)), null, 2);
}

if (require.main === module) runCli(main);
