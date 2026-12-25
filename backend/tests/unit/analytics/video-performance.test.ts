import { parseCsv } from '../../../../scripts/analytics/local-files';
import {
  analyzeVideos,
  main,
} from '../../../../scripts/analytics/video-performance';
import { UTMBuilderService } from '../../../src/modules/marketing/services/utm-builder.service';

// Mesures SYNTHÉTIQUES, à l'en-tête des anciens exports (16 colonnes).
const LEGACY = [
  'video_id,plateforme,format,gamme,hook,duree_sec,url_cible,date_publication,vues,retention_3s,retention_50,clics,sessions,add_to_cart,commentaires_utiles,notes',
  'test-001,youtube_shorts,piece-expliquee,gamme-test,"Un hook, avec virgule",40,,2026-01-01,1000,80,10,30,40,,3,',
  'test-002,tiktok,piece-expliquee,gamme-test,hook,40,,2026-01-01,29,10,10,0,0,0,0,',
].join('\n');
const long = (id: string, over: Record<string, string> = {}) => ({
  video_id: id,
  plateforme: 'youtube',
  gamme: 'gamme-test',
  duree_sec: '300',
  jalon: 'J28',
  vues: '500',
  impressions_miniature: '10000',
  ctr_miniature: '5',
  ...over,
});
const kpi = (
  v: ReturnType<typeof analyzeVideos>['videos'][number],
  nom: string,
) => v.kpis.find((k) => k.nom === nom);

describe('mesures vidéo', () => {
  it('lit un ancien export : J+7, colonne vide UNKNOWN, petit effectif non classé', () => {
    const { videos } = analyzeVideos(parseCsv(LEGACY));
    expect(videos[0]).toMatchObject({
      famille: 'court',
      jalon: 'J7',
      commandes_conservees: 'indisponible',
    });
    expect(kpi(videos[0], 'retention_3s')?.statut).toBe('STRONG');
    expect(kpi(videos[0], 'clics_sur_vues')).toMatchObject({
      valeur_pct: 3,
      statut: 'STRONG',
    });
    expect(kpi(videos[0], 'panier_sur_sessions')).toMatchObject({
      statut: 'UNKNOWN',
      motif: 'non mesuré',
    });
    expect(videos[0].action).toMatchObject({
      preuve: 'retention_50',
      statut: 'hypothèse à tester',
    });
    expect(kpi(videos[1], 'retention_3s')?.motif).toBe('insufficient_sample');
    expect(videos[1].action.statut).toContain('mesure insuffisante');
  });

  it('ne juge pas une vidéo longue sur les seuils des formats courts', () => {
    const [v] = analyzeVideos([long('l1', { retention_3s: '10' })]).videos;
    expect(kpi(v, 'retention_3s')).toMatchObject({
      valeur_pct: 10,
      statut: 'UNKNOWN',
    });
    expect(v.action.levier).toBeNull();
  });

  it('compare une vidéo longue à ses semblables, même jalon seulement', () => {
    const rows = [
      long('l1', { ctr_miniature: '2' }),
      long('l2'),
      long('l3'),
      long('l4'),
    ];
    const [v] = analyzeVideos(rows).videos;
    expect(v.action).toMatchObject({
      levier: 'titre et miniature',
      preuve: 'ctr_miniature',
    });
    const mixed = analyzeVideos([
      rows[0],
      rows[1],
      rows[2],
      long('l4', { jalon: 'J7' }),
    ]).videos[0];
    expect(kpi(mixed, 'ctr_miniature')?.statut).toBe('UNKNOWN');
  });

  it('ne compte pas deux fois un export recopié et signale un faux Short', () => {
    const report = analyzeVideos([
      long('l1'),
      long('l1'),
      long('l2', { plateforme: 'youtube_shorts' }),
    ]);
    expect(report.doublons).toBe(1);
    expect(report.videos).toHaveLength(2);
    expect(report.videos[1].alertes[0]).toContain('au-delà d’un Short');
  });

  it('garde deux attributions pour un Short et une vidéo longue de la même gamme', () => {
    const { videos } = analyzeVideos([
      long('test-long', { sessions: '40', add_to_cart: '4' }),
      {
        ...long('test-court', { sessions: '50', add_to_cart: '1' }),
        plateforme: 'youtube_shorts',
        duree_sec: '40',
      },
    ]);
    expect(
      videos.map((v) => kpi(v, 'panier_sur_sessions')?.denominateur),
    ).toEqual([40, 50]);
    // Canal et support viennent du constructeur existant ; la campagne du README est video_id.
    const { utm_source, utm_medium } = new UTMBuilderService().buildParams({
      week_iso: '2026-W01',
      pillar: 'conseil' as never,
      gamme_alias: 'gamme-test',
      channel: 'youtube',
    });
    expect([utm_source, utm_medium]).toEqual(['youtube', 'social']);
  });

  it('refuse une cible réseau', () => {
    expect(() => main(['--mesures', 'https://exemple.test/v.csv'])).toThrow(
      /réseau/,
    );
  });
});
