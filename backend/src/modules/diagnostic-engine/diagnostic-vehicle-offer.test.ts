import { EventEmitter2 } from '@nestjs/event-emitter';
import { FeatureFlagsService } from '../../config/feature-flags.service';
import {
  DiagnosticEngineDataService,
  type DiagSymptomCauseLink,
  type DiagSafetyRule,
} from './diagnostic-engine.data-service';
import { DiagnosticEngineOrchestrator } from './diagnostic-engine.orchestrator';
import { DiagnosticProvenanceService } from './services/diagnostic-provenance.service';
import { HypothesisScoringEngine } from './engines/hypothesis-scoring.engine';
import {
  CatalogOrientationEngine,
  type CatalogGuardResult,
} from './engines/catalog-orientation.engine';
import { RiskSafetyEngine } from './engines/risk-safety.engine';
import type { VehicleOfferCheck } from './ports/vehicle-offer.port';

/**
 * Offre avant lien R2 : le moteur annonce, pour chaque famille suggérée, si
 * une offre vendable existe pour le véhicule identifié. Le résultat ne propose
 * le lien véhicule (R2) que sur 'available' ; tout autre état mène à la page
 * de la famille (R1).
 */
const vehicle = { brand: 'Test', model: 'Test', mileage_km: 100000 };
const input = (vehicleContext: Record<string, unknown> = vehicle) => ({
  intent_type: 'diagnostic_symptom',
  system_scope: 'freinage',
  vehicle_context: vehicleContext,
  signal_input: { signal_mode: 'symptom_slugs', primary_signal: 'noise' },
});
const identified = { ...vehicle, type_id: 19052 };
const link: DiagSymptomCauseLink = {
  id: 1,
  symptom_id: 1,
  cause_id: 1,
  relative_score: 90,
  evidence_for: ['e1'],
  evidence_against: [],
  requires_verification: false,
  active: true,
  cause: {
    id: 1,
    slug: 'brake_pads_worn',
    label: 'Test',
    system_id: 1,
    cause_type: 'wear_related',
    description: null,
    verification_method: null,
    urgency: 'basse',
    active: true,
  },
};
const rule: DiagSafetyRule = {
  id: 1,
  system_id: 1,
  rule_slug: 'brake_long_trip_warning',
  condition_description: 'Contrôle',
  risk_flag: 'test',
  urgency: 'moyenne',
  blocks_catalog: false,
  active: true,
};

function orchestrator(checkSellableOffers: jest.Mock) {
  const data = {
    getScoredCausesForSymptoms: jest.fn().mockResolvedValue([link]),
    getSafetyRules: jest.fn().mockResolvedValue([rule]),
    getGammeIdsWithCataloguePage: jest.fn(
      async (ids: number[]) => new Set(ids),
    ),
    saveSession: jest.fn().mockResolvedValue(null),
    getActiveSystems: jest.fn().mockResolvedValue([]),
  };
  const signal = {
    interpret: jest.fn().mockResolvedValue({
      system_confirmed: true,
      system_slug: 'freinage',
      system_label: 'Freinage',
      resolved_symptom_slugs: ['noise'],
      symptom_labels: { noise: 'Bruit' },
      unresolved_signals: [],
      signal_quality: 'high',
    }),
  };
  const maintenance = {
    assess: jest.fn().mockResolvedValue({
      recommendations: [],
      maintenance_links: [],
      overdue_count: 0,
    }),
  };
  const engine = new DiagnosticEngineOrchestrator(
    data as unknown as DiagnosticEngineDataService,
    signal as never,
    new HypothesisScoringEngine(),
    new RiskSafetyEngine(),
    new CatalogOrientationEngine(),
    maintenance as never,
    { shadowCompare: jest.fn() } as never,
    new DiagnosticProvenanceService(
      data as unknown as DiagnosticEngineDataService,
      new FeatureFlagsService({ get: () => undefined } as never),
      new EventEmitter2(),
    ),
    { checkSellableOffers } as never,
  );
  return { engine, data, checkSellableOffers };
}

const offers = (...checks: VehicleOfferCheck[]) =>
  jest.fn().mockResolvedValue(checks);

async function analyse(
  f: ReturnType<typeof orchestrator>,
  vehicleContext: Record<string, unknown> = identified,
) {
  const result = await f.engine.analyze(input(vehicleContext));
  const pack = result.data?.evidence.evidence_pack;
  if (!pack) throw new Error('analyse sans evidence_pack');
  return pack;
}

const NOT_VERIFIED = /Disponibilité des pièces pour ce véhicule non vérifiée/;

describe('offre vendable vérifiée avant le lien véhicule (R2)', () => {
  test('véhicule identifié : chaque famille suggérée est vérifiée pour ce véhicule', async () => {
    const f = orchestrator(offers({ pg_id: 402, state: 'available' }));

    const pack = await analyse(f);

    expect(f.checkSellableOffers).toHaveBeenCalledTimes(1);
    expect(f.checkSellableOffers).toHaveBeenCalledWith(19052, [402]);
    expect(pack.catalog_guard).toMatchObject({
      ready_for_catalog: true,
      suggested_gammes: [
        expect.objectContaining({ pg_id: 402, vehicle_offer: 'available' }),
      ],
    });
    expect(pack.factual_inputs_missing).not.toContainEqual(
      expect.stringMatching(NOT_VERIFIED),
    );
  });

  test('aucune offre vendable : la famille reste suggérée, annoncée sans offre, sans dégradation', async () => {
    const f = orchestrator(offers({ pg_id: 402, state: 'none' }));

    const pack = await analyse(f);

    expect(pack.catalog_guard).toMatchObject({
      ready_for_catalog: true,
      suggested_gammes: [
        expect.objectContaining({ pg_id: 402, vehicle_offer: 'none' }),
      ],
    });
    expect(pack.factual_inputs_missing).not.toContainEqual(
      expect.stringMatching(NOT_VERIFIED),
    );
  });

  test.each([
    ['le port répond unknown', offers({ pg_id: 402, state: 'unknown' })],
    ['le port ne répond pas pour la famille', offers()],
    ['le port échoue', jest.fn().mockRejectedValue(new Error('rm down'))],
  ])(
    'vérification impossible (%s) : unknown, signalée, sans faire échouer l’analyse',
    async (_label, port) => {
      const f = orchestrator(port);

      const pack = await analyse(f);

      expect(pack.catalog_guard).toMatchObject({
        ready_for_catalog: true,
        suggested_gammes: [
          expect.objectContaining({ pg_id: 402, vehicle_offer: 'unknown' }),
        ],
      });
      expect(pack.factual_inputs_missing).toContainEqual(
        expect.stringMatching(NOT_VERIFIED),
      );
    },
  );

  test.each([
    ['sans type_id', vehicle],
    ['type_id nul', { ...vehicle, type_id: 0 }],
  ])(
    'véhicule non identifié (%s) : aucune lecture d’offre, aucun état annoncé',
    async (_label, vehicleContext) => {
      const f = orchestrator(offers({ pg_id: 402, state: 'available' }));

      const pack = await analyse(f, vehicleContext);

      expect(f.checkSellableOffers).not.toHaveBeenCalled();
      expect(pack.catalog_guard.suggested_gammes).toHaveLength(1);
      expect(pack.catalog_guard.suggested_gammes[0]).not.toHaveProperty(
        'vehicle_offer',
      );
      expect(pack.factual_inputs_missing).not.toContainEqual(
        expect.stringMatching(NOT_VERIFIED),
      );
    },
  );

  test('aucune famille à proposer : aucune lecture d’offre', async () => {
    const f = orchestrator(offers());
    f.data.getGammeIdsWithCataloguePage.mockResolvedValue(new Set<number>());

    const pack = await analyse(f);

    expect(f.checkSellableOffers).not.toHaveBeenCalled();
    expect(pack.catalog_guard.suggested_gammes).toEqual([]);
  });
});

describe('annotateVehicleOffers — annotation pure des familles suggérées', () => {
  const engine = new CatalogOrientationEngine();
  const guard: CatalogGuardResult = {
    ready_for_catalog: true,
    confidence_before_purchase: 'high',
    allowed_output_mode: 'catalog_reference_with_caution',
    reason: 'Motif initial',
    suggested_gammes: [402, 259].map((pg_id) => ({
      gamme_slug: 'gamme-' + pg_id,
      gamme_label: 'Gamme',
      pg_id,
      confidence: 'high' as const,
      from_hypothesis: 'brake_pads_worn',
    })),
  };

  test('chaque famille reçoit son état, le reste du résultat est inchangé', () => {
    const result = engine.annotateVehicleOffers(
      guard,
      new Map([
        [402, 'available'],
        [259, 'none'],
      ]),
    );

    expect(result).toMatchObject({
      ready_for_catalog: true,
      allowed_output_mode: 'catalog_reference_with_caution',
      reason: 'Motif initial',
    });
    expect(
      result.suggested_gammes.map((g) => [g.pg_id, g.vehicle_offer]),
    ).toEqual([
      [402, 'available'],
      [259, 'none'],
    ]);
    expect(guard.suggested_gammes[0]).not.toHaveProperty('vehicle_offer');
  });

  test('famille absente de la réponse, ou réponse indisponible : unknown', () => {
    expect(
      engine
        .annotateVehicleOffers(guard, new Map([[402, 'available']]))
        .suggested_gammes.map((g) => g.vehicle_offer),
    ).toEqual(['available', 'unknown']);
    expect(
      engine
        .annotateVehicleOffers(guard, null)
        .suggested_gammes.map((g) => g.vehicle_offer),
    ).toEqual(['unknown', 'unknown']);
  });
});
