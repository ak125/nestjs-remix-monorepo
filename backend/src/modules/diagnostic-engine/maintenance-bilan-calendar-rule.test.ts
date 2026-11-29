/**
 * C-2 (mandat GE, complément 3) — le bilan d'entretien et la liste des
 * opérations qu'un conducteur peut déclarer prennent leurs opérations et leurs
 * intervalles dans la règle du calendrier : RPC kg_get_smart_maintenance_schedule
 * appelée par MaintenanceCalculatorService, carburant dérivé de
 * auto_type.type_fuel.
 *
 * Seules les bornes distantes sont remplacées, par les réponses servies en DEV
 * le 2026-11-29 (fixture) : réponse de la RPC pour chaque carburant, ligne
 * auto_type, référentiel __diag_maintenance_operation. Le controller, le
 * moteur de bilan et MaintenanceCalculatorService tournent réellement.
 */
import { readFileSync } from 'fs';
import { join } from 'path';
import { DiagnosticEngineController } from './diagnostic-engine.controller';
import { MaintenanceIntelligenceEngine } from './engines/maintenance-intelligence.engine';
import { MaintenanceCalculatorService } from './services/maintenance-calculator.service';
import { AnalyzeMaintenanceInputSchema } from './types/diagnostic-input.schema';

type ServedItem = {
  rule_alias: string;
  rule_label: string;
  maintenance_priority: string | null;
  km_interval: number | null;
  month_interval: number | null;
  applies_to_fuel: string | null;
};
const served = JSON.parse(
  readFileSync(
    join(
      __dirname,
      '__tests__/fixtures/maintenance-calendar-dev-20261129.json',
    ),
    'utf8',
  ),
) as {
  auto_type_fuel: Record<string, string>;
  schedule_by_fuel: Record<string, ServedItem[]>;
  diag_operations: {
    slug: string;
    label: string;
    description: string | null;
  }[];
};

// Ligne renvoyée par la RPC sans p_current_km (défaut 0) : le service la
// neutralise ensuite (statut unknown, applicabilité unverified).
const rpcRow = (item: ServedItem) => ({
  ...item,
  km_remaining: item.km_interval,
  status: item.km_interval === null ? 'time_only' : 'ok',
});

function setup() {
  const service = Object.create(
    MaintenanceCalculatorService.prototype,
  ) as MaintenanceCalculatorService;
  const rpc = jest.fn(
    async (name: string, params: { p_fuel_type: string | null }) => {
      if (name !== 'kg_get_smart_maintenance_schedule')
        return { data: [], error: null };
      const rows =
        served.schedule_by_fuel[String(params.p_fuel_type).toLowerCase()];
      return rows
        ? { data: rows.map(rpcRow), error: null }
        : { data: null, error: { message: 'carburant non enregistré' } };
    },
  );
  let requestedType = '';
  const typeQuery = {
    select: () => typeQuery,
    eq: (_column: string, value: string) => {
      requestedType = value;
      return typeQuery;
    },
    maybeSingle: async () => ({
      data: served.auto_type_fuel[requestedType]
        ? { type_fuel: served.auto_type_fuel[requestedType] }
        : null,
      error: null,
    }),
  };
  Object.assign(service, {
    callRpc: rpc,
    supabase: { from: () => typeQuery },
    logger: { error: jest.fn() },
    diagnosticContent: { getControlesMensuels: () => null },
  });
  const data = {
    // L'endpoint servi n'expose pas les intervalles du référentiel.
    getMaintenanceOperations: jest.fn().mockResolvedValue(
      served.diag_operations.map((operation, index) => ({
        id: index + 1,
        ...operation,
        interval_km_min: null,
        interval_km_max: null,
        interval_months_min: 12,
        interval_months_max: 24,
        severity_if_overdue: 'moderate',
        normal_wear_km_min: null,
        normal_wear_km_max: null,
        related_gamme_slug: null,
        related_pg_id: null,
      })),
    ),
  };
  const controller = new DiagnosticEngineController(
    {} as never,
    data as never,
    service,
    {} as never,
    {} as never,
    {} as never,
    {} as never,
    {} as never,
  );
  const engine = new MaintenanceIntelligenceEngine(data as never, service);
  return { controller, engine, rpc, data };
}

const declared = async (typeId: string) => {
  const { controller } = setup();
  return (await controller.getMaintenanceOperations(typeId)) as {
    operations: { slug: string; label: string }[];
    interval_source?: string;
  };
};

const assessInput = (
  vehicle: Record<string, unknown>,
  records: { operation_slug: string }[],
) =>
  AnalyzeMaintenanceInputSchema.parse({
    intent_type: 'maintenance_check',
    vehicle_context: vehicle,
    usage_context: { maintenance_records: records },
  });

const kmNumber = (value: string) =>
  value === '' ? null : Number(value.replace(/\D/g, ''));
const monthNumber = (value: string) =>
  value === '' ? null : Number(value.replace(/\D/g, ''));

describe('C-2 : le bilan reprend la règle carburant du calendrier', () => {
  test('19047 (essence) ne reçoit pas les bougies de préchauffage', async () => {
    const list = await declared('19047');
    const slugs = list.operations.map((operation) => operation.slug);
    expect(slugs).not.toContain('glow_plug_replacement');
    expect(slugs).not.toContain('bougies-prechauffage');
    expect(
      list.operations.filter((operation) =>
        /préchauffage/i.test(operation.label),
      ),
    ).toEqual([]);
  });

  test.each(['19047', '19045'])(
    '%s reçoit les mêmes opérations que le calendrier',
    async (typeId) => {
      const { controller } = setup();
      const list = (await controller.getMaintenanceOperations(typeId)) as {
        operations: { slug: string; label: string }[];
        interval_source?: string;
      };
      const schedule = await controller.maintenanceSchedule(typeId);
      expect(list.interval_source).toBe('kg_get_smart_maintenance_schedule');
      expect(list.operations.map(({ slug, label }) => [slug, label])).toEqual(
        schedule.items.map((item) => [item.rule_alias, item.rule_label]),
      );
    },
  );

  test('pour une même opération, le bilan et GET /maintenance-schedule donnent le même intervalle', async () => {
    const { controller, engine } = setup();
    const schedule = await controller.maintenanceSchedule('19047');
    const input = assessInput(
      { type_id: 19047, mileage_km: 120000 },
      schedule.items.map((item) => ({ operation_slug: item.rule_alias })),
    );
    const result = await engine.assessSelected(
      input.vehicle_context,
      input.usage_context,
    );
    expect(result.recommendations).toHaveLength(schedule.items.length);
    for (const item of schedule.items) {
      const rec = result.recommendations.find(
        (r) => r.operation_slug === item.rule_alias,
      );
      expect(rec).toBeDefined();
      expect(kmNumber(rec!.interval_km)).toBe(item.km_interval);
      expect(monthNumber(rec!.interval_months)).toBe(item.month_interval);
      expect(rec!.applicability).toBe('unverified');
      expect(rec!.interval_source).toBe('kg_get_smart_maintenance_schedule');
    }
  });

  test('le diesel 19051 (Clio III 1.5 dCi 68 ch) reçoit les bougies de préchauffage', async () => {
    const { engine } = setup();
    const list = await declared('19051');
    expect(list.operations.map((operation) => operation.slug)).toContain(
      'bougies-prechauffage',
    );
    const input = assessInput({ type_id: 19051 }, [
      { operation_slug: 'bougies-prechauffage' },
    ]);
    const result = await engine.assessSelected(
      input.vehicle_context,
      input.usage_context,
    );
    expect(kmNumber(result.recommendations[0].interval_km)).toBe(100000);
  });

  test('le carburant vient de auto_type.type_fuel, jamais de la saisie du client', async () => {
    const { engine, rpc } = setup();
    const input = assessInput({ type_id: 19047, fuel: 'diesel' }, [
      { operation_slug: 'vidange-essence' },
    ]);
    const result = await engine.assessSelected(
      input.vehicle_context,
      input.usage_context,
    );
    expect(result.recommendations[0].operation_slug).toBe('vidange-essence');
    expect(rpc).toHaveBeenCalledWith(
      'kg_get_smart_maintenance_schedule',
      expect.objectContaining({ p_type_id: 19047, p_fuel_type: 'Essence' }),
      expect.anything(),
    );
  });

  test.each(['glow_plug_replacement', 'filtre_huile_replacement'])(
    'avec un type_id, un ancien identifiant %s est refusé au lieu d’être réinterprété',
    async (slug) => {
      const { engine } = setup();
      const input = assessInput({ type_id: 19047 }, [{ operation_slug: slug }]);
      await expect(
        engine.assessSelected(input.vehicle_context, input.usage_context),
      ).rejects.toThrow('Opération inconnue ou inactive');
    },
  );

  test('sans type_id, la liste reste le référentiel actuel, sans carburant inventé', async () => {
    const { controller, rpc } = setup();
    const list = (await controller.getMaintenanceOperations(undefined)) as {
      operations: { slug: string }[];
    };
    expect(list.operations.map((operation) => operation.slug)).toEqual(
      served.diag_operations.map((operation) => operation.slug),
    );
    expect(rpc).not.toHaveBeenCalled();
  });
});
