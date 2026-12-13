/**
 * DiagnosticEngine Controller — API REST
 *
 * POST /api/diagnostic-engine/analyze      → Evidence Pack
 * GET  /api/diagnostic-engine/systems      → Systemes analysables
 * GET  /api/diagnostic-engine/symptoms     → Symptomes par systeme
 * GET  /api/diagnostic-engine/sessions     → Historique sessions (admin)
 * GET  /api/diagnostic-engine/sessions/:id → Session par UUID
 */
import {
  Controller,
  BadRequestException,
  NotFoundException,
  ServiceUnavailableException,
  Post,
  Get,
  Body,
  ConflictException,
  Query,
  Param,
  Res,
  Inject,
  Logger,
  UseGuards,
} from '@nestjs/common';
import type { Response } from 'express';
import { AuthenticatedGuard } from '@auth/authenticated.guard';
import { IsAdminGuard } from '@auth/is-admin.guard';
import { DiagnosticEngineOrchestrator } from './diagnostic-engine.orchestrator';
import { DiagnosticEngineDataService } from './diagnostic-engine.data-service';
import { MaintenanceCalculatorService } from './services/maintenance-calculator.service';
import { loadDeclarableOperations } from './engines/maintenance-intelligence.engine';
import { DiagnosticContentService } from './services/diagnostic-content.service';
import {
  VEHICLE_CONTEXT_PORT,
  type VehicleContextPort,
} from './ports/vehicle-context.port';
import {
  keepKnownMotorisation,
  mapAnalyzeInputToVehicleContextPayload,
} from './vehicle-context-mapping';
import { FeatureFlagsService } from '../../config/feature-flags.service';
// V1A.0 — Intent Resolution layer
import { DiagnosticResolutionPipelineService } from './services/diagnostic-resolution-pipeline.service';
import { OutcomeEmitterService } from './services/outcome-emitter.service';
import { hasVehicleContext, resolveHandoffTarget } from './handoff-target';
import {
  HandoffInputSchema,
  type AnalyzeResponseV1A0,
} from './types/analyze-response.schema';
import {
  MaintenanceCalendarQuerySchema,
  MaintenanceAlertsQuerySchema,
} from './types/maintenance-calendar.schema';
import { z } from 'zod';
import {
  EvidencePackSchema,
  type EvidencePack,
} from './types/evidence-pack.schema';

// Check the stored contract without projecting away historical metadata.
const SavedDiagnosticSessionSchema = z.object({
  id: z.string().uuid(),
  created_at: z.string().datetime({ offset: true }),
  result: EvidencePackSchema,
});

@Controller('api/diagnostic-engine')
export class DiagnosticEngineController {
  private readonly logger = new Logger(DiagnosticEngineController.name);

  constructor(
    private readonly orchestrator: DiagnosticEngineOrchestrator,
    private readonly dataService: DiagnosticEngineDataService,
    private readonly maintenanceCalculator: MaintenanceCalculatorService,
    private readonly diagnosticContent: DiagnosticContentService,
    @Inject(VEHICLE_CONTEXT_PORT)
    private readonly vehicleContext: VehicleContextPort,
    // V1A.0 — Intent Resolution layer (composition pure)
    private readonly intentPipeline: DiagnosticResolutionPipelineService,
    private readonly outcomeEmitter: OutcomeEmitterService,
    private readonly featureFlags: FeatureFlagsService,
  ) {}

  /**
   * GET /api/diagnostic-engine/wizard-steps
   * GET /api/diagnostic-engine/safety-config
   * GET /api/diagnostic-engine/vocab-clusters
   * GET /api/diagnostic-engine/signs
   * GET /api/diagnostic-engine/faq
   * GET /api/diagnostic-engine/controles-mensuels
   *
   * ADR-032 D1+D5 — contenu UI servi depuis submodule git wiki/.
   * Source unique : `backend/content/automecanik-wiki/wiki/{diagnostic,support}/<slug>.md`.
   */
  @Get('wizard-steps')
  getWizardSteps() {
    return this.wikiContent(this.diagnosticContent.getWizardSteps());
  }

  @Get('safety-config')
  getSafetyConfig() {
    return this.wikiContent(this.diagnosticContent.getSafetyConfig());
  }

  @Get('vocab-clusters')
  getVocabClusters() {
    return this.wikiContent(this.diagnosticContent.getVocabClusters());
  }

  @Get('signs')
  getSigns() {
    return this.wikiContent(this.diagnosticContent.getSigns());
  }

  @Get('faq')
  getFaq() {
    return this.wikiContent(this.diagnosticContent.getFaq());
  }

  @Get('controles-mensuels')
  getControlesMensuels() {
    return this.wikiContent(this.diagnosticContent.getControlesMensuels());
  }

  /**
   * Un contenu wiki absent ou illisible (déjà journalisé par
   * DiagnosticContentService) est une 503 : renvoyé tel quel, `null`
   * devenait une réponse 200 au corps vide, indiscernable d'un succès.
   */
  private wikiContent<T>(entry: T | null): T {
    if (entry === null) {
      throw new ServiceUnavailableException(
        'Ce contenu est temporairement indisponible.',
      );
    }
    return entry;
  }

  /**
   * GET /api/diagnostic-engine/maintenance-schedule
   *
   * ADR-032 D2/D3 — schedule fuel-aware par véhicule.
   */
  @Get('maintenance-operations')
  async getMaintenanceOperations(@Query('type_id') typeId?: string) {
    const parsed = MaintenanceCalendarQuerySchema.pick({
      type_id: true,
    }).safeParse({ type_id: typeId });
    if (!parsed.success)
      throw new BadRequestException('Motorisation (type_id) invalide.');
    try {
      // Même règle que le bilan : calendrier avec un type_id, sinon référentiel.
      const { source, operations } = await loadDeclarableOperations(
        parsed.data.type_id,
        this.dataService,
        this.maintenanceCalculator,
      );
      return {
        success: true,
        interval_source: source,
        applicability: 'unverified' as const,
        operations: operations.map(({ slug, label, description }) => ({
          slug,
          label,
          description,
        })),
      };
    } catch (error) {
      if (error instanceof NotFoundException) throw error;
      throw new ServiceUnavailableException(
        'Liste des opérations d’entretien indisponible',
      );
    }
  }

  @Get('maintenance-schedule')
  async maintenanceSchedule(
    @Query('type_id') typeId?: string,
    @Query('current_km') currentKm?: string,
    @Query('fuel_type') fuelType?: string,
  ) {
    const parsed = MaintenanceCalendarQuerySchema.safeParse({
      type_id: typeId,
      current_km: currentKm,
      fuel_type: fuelType,
    });
    if (!parsed.success)
      throw new BadRequestException(
        "Paramètres du calendrier d'entretien invalides.",
      );
    const tid = parsed.data.type_id ?? null;
    const km = parsed.data.current_km ?? null;
    const items = await this.maintenanceCalculator.getSchedule(
      tid,
      km,
      parsed.data.fuel_type ?? null,
    );
    return { success: true, type_id: tid, current_km: km, items };
  }

  /**
   * GET /api/diagnostic-engine/calendar
   *
   * ADR-032 D9 — endpoint agrégé pour calendrier-entretien.tsx.
   * Single fetch côté frontend (zéro hardcode des 3 sections : schedule,
   * alerts paliers, contrôles mensuels).
   */
  @Get('calendar')
  async maintenanceCalendar(
    @Query('type_id') typeId?: string,
    @Query('current_km') currentKm?: string,
    @Query('fuel_type') fuelType?: string,
  ) {
    const parsed = MaintenanceCalendarQuerySchema.safeParse({
      type_id: typeId,
      current_km: currentKm,
      fuel_type: fuelType,
    });
    if (!parsed.success)
      throw new BadRequestException(
        "Paramètres du calendrier d'entretien invalides.",
      );
    const tid = parsed.data.type_id ?? null;
    const km = parsed.data.current_km ?? null;
    return this.maintenanceCalculator.getCalendar(
      tid,
      km,
      parsed.data.fuel_type ?? null,
    );
  }

  /**
   * GET /api/diagnostic-engine/maintenance-alerts
   *
   * ADR-032 D7 — alertes regroupées par palier km ; sans `milestones`, les
   * paliers par défaut de la RPC s'appliquent.
   */
  @Get('maintenance-alerts')
  async maintenanceAlerts(
    @Query('fuel_type') fuelType?: string,
    @Query('milestones') milestones?: string,
  ) {
    const parsed = MaintenanceAlertsQuerySchema.safeParse({
      fuel_type: fuelType,
      milestones,
    });
    if (!parsed.success)
      throw new BadRequestException(
        "Paramètres des paliers d'entretien invalides.",
      );
    const result = await this.maintenanceCalculator.getAlerts(
      parsed.data.fuel_type ?? null,
      parsed.data.milestones,
    );
    return { success: true, milestones: result };
  }

  /**
   * POST /api/diagnostic-engine/analyze
   *
   * Main endpoint — accepts AnalyzeDiagnosticInput, returns EvidencePack.
   *
   * PR-B.4 : on success AND when the input carried vehicle identifiers
   * (`type_id` OR `brand`+`model`), persists the canonical `vehicle_ctx`
   * JWS cookie via VehicleContextPort. This is the R5→R1 funnel handoff
   * canalisé — downstream commerce loaders read the cookie on the next
   * navigation, no client-side mediation needed.
   */
  @Post('analyze')
  async analyze(
    @Body() body: unknown,
    @Res({ passthrough: true }) res: Response,
  ) {
    this.logger.log('POST /analyze');

    const result = await this.orchestrator.analyze(body);

    if (!result.success) {
      return {
        success: false,
        error: result.error,
        hint: 'Voir le schema AnalyzeInputSchema pour le format attendu.',
      };
    }

    await this.persistVehicleContextIfPresent(body, res);

    const baseResponse = {
      success: true,
      session_id: result.data!.session_id,
      ...result.data!.evidence,
    };

    // V1A.0 — Intent Resolution layer (additif, feature-flag gated)
    if (
      this.featureFlags.diagnosticPipelineV1Enabled &&
      result.data!.evidence.evidence_pack.analysis_kind !== 'maintenance'
    ) {
      const intentLayer = await this.computeIntentLayer(
        body,
        result.data!.session_id,
        result.data!.evidence,
      );
      if (intentLayer) {
        return { ...baseResponse, ...intentLayer };
      }
    }

    return baseResponse;
  }

  /**
   * V1A.0 — compose AnalyzeResponseV1A0 fields depuis EvidencePack.
   * Fire-and-forget : si pipeline throw (invariant violation), log + skip enrichment.
   */
  private async computeIntentLayer(
    body: unknown,
    sessionId: string | null,
    evidence: EvidencePack,
  ): Promise<Omit<AnalyzeResponseV1A0, 'session_id'> | null> {
    const vehicleContextPresent =
      typeof body === 'object' &&
      body !== null &&
      hasVehicleContext((body as Record<string, unknown>).vehicle_context);
    const symptomSlug = this.extractSymptomSlug(body);

    try {
      const response = await this.intentPipeline.resolve({
        sessionId,
        pack: evidence.evidence_pack,
        vehicleContextPresent,
        symptomSlug,
      });
      return {
        mode: response.mode,
        versions: response.versions,
        intent: response.intent,
        recommended_actions: response.recommended_actions,
        human_escalation: response.human_escalation,
      };
    } catch (err) {
      this.logger.warn(`Intent pipeline skipped: ${(err as Error).message}`);
      return null;
    }
  }

  private extractSymptomSlug(body: unknown): string | undefined {
    if (!body || typeof body !== 'object') return undefined;
    const si = (body as Record<string, unknown>).signal_input as
      | Record<string, unknown>
      | undefined;
    const primary = si?.primary_signal;
    return typeof primary === 'string' ? primary : undefined;
  }

  /**
   * POST /api/diagnostic-engine/handoff
   *
   * V1A.0 — Émet canonical event `diagnostic_resolution_outcome`
   * avec `outcome_type='action_clicked'` tagué `target_role`.
   *
   * Anti double-truth : pas d'event séparé `to_commerce` ou `to_human`,
   * dérivations runtime via `payload->>'target_role'`.
   *
   * Le client désigne l'élément cliqué ; la résolution est re-dérivée de la
   * session stockée et l'élément doit y figurer, sinon aucun event n'est écrit.
   */
  @Post('handoff')
  async handoff(@Body() body: unknown) {
    if (!this.featureFlags.diagnosticPipelineV1Enabled) {
      throw new NotFoundException();
    }
    const parse = HandoffInputSchema.safeParse(body);
    if (!parse.success) {
      throw new BadRequestException('Paramètres de handoff invalides.');
    }
    const input = parse.data;

    const session = await this.dataService.getSession(input.session_id);
    if (!session) {
      throw new NotFoundException('Session introuvable.');
    }

    const saved = SavedDiagnosticSessionSchema.safeParse(session);
    if (
      !saved.success ||
      saved.data.result.evidence_pack.analysis_kind === 'maintenance'
    ) {
      this.logger.warn('Handoff rejected: session has no intent resolution');
      throw new ConflictException(
        'Cette session n’a pas d’actions recommandées.',
      );
    }

    const vehicleContextPresent = hasVehicleContext(session.vehicle_context);
    let response: AnalyzeResponseV1A0;
    try {
      response = this.intentPipeline.compose({
        sessionId: saved.data.id,
        pack: saved.data.result.evidence_pack,
        vehicleContextPresent,
      });
    } catch (err) {
      this.logger.warn(`Handoff rejected: ${(err as Error).message}`);
      throw new ConflictException(
        'Cette session n’a pas d’actions recommandées.',
      );
    }

    const clicked = resolveHandoffTarget(response, input);
    if (!clicked) {
      this.logger.warn('Handoff rejected: element absent from the resolution');
      throw new ConflictException(
        'Action absente des recommandations de cette session.',
      );
    }

    await this.outcomeEmitter.emitActionClicked(
      response,
      clicked,
      vehicleContextPresent,
    );

    return { success: true };
  }

  /**
   * Maps the analyze input via the pure helper, then persists the JWS via
   * the port. Silent : malformed / partial / missing data → no-op (never
   * breaks the happy path of the diagnostic response). An input without
   * motorisation keeps the type_id already held for the same brand and
   * model (keepKnownMotorisation, mandat GE).
   */
  private async persistVehicleContextIfPresent(
    body: unknown,
    res: Response,
  ): Promise<void> {
    const payload = mapAnalyzeInputToVehicleContextPayload(body);
    if (payload === null) return;

    let existing: ReturnType<VehicleContextPort['get']> = null;
    try {
      existing = res.req ? this.vehicleContext.get(res.req) : null;
    } catch (err) {
      this.logger.warn(`vehicle_ctx read skipped: ${(err as Error).message}`);
    }

    try {
      await this.vehicleContext.persist(
        keepKnownMotorisation(existing, payload),
        res,
      );
    } catch (err) {
      this.logger.warn(
        `vehicle_ctx persist skipped: ${(err as Error).message}`,
      );
    }
  }

  /**
   * POST /api/diagnostic-engine/breakdown
   *
   * ADR-032 — endpoint urgence routière (panne immobilisante).
   * Alias de /analyze qui force `intent_type: 'breakdown'`. La valeur est
   * seulement enregistrée dans la session : aucun moteur ne la lit, donc
   * aucune priorisation de risque propre à la panne n'existe. Contrairement
   * à /analyze : pas de persistance du contexte véhicule ni de couche
   * d'intention V1A.
   */
  @Post('breakdown')
  async breakdown(@Body() body: unknown) {
    this.logger.log('POST /breakdown');

    const input = (body && typeof body === 'object' ? body : {}) as Record<
      string,
      unknown
    >;
    const result = await this.orchestrator.analyze({
      ...input,
      intent_type: 'breakdown',
    });

    if (!result.success) {
      return {
        success: false,
        error: result.error,
        hint: 'Voir le schema AnalyzeDiagnosticInput pour le format attendu (intent_type forcé à breakdown).',
      };
    }

    return {
      success: true,
      session_id: result.data!.session_id,
      ...result.data!.evidence,
    };
  }

  /**
   * GET /api/diagnostic-engine/systems
   *
   * List the diagnostic systems that can be analysed
   */
  @Get('systems')
  async getSystems() {
    const systems = await this.orchestrator.getAnalysableSystems();
    return {
      success: true,
      count: systems.length,
      systems: systems.map((s) => ({
        slug: s.slug,
        label: s.label,
        description: s.description,
      })),
    };
  }

  /**
   * GET /api/diagnostic-engine/symptoms?system=freinage
   *
   * List available symptoms for a system. A missing parameter is a 400 and an
   * unknown or inactive system a 404, so an empty list only ever means an
   * active system without active symptoms.
   */
  @Get('symptoms')
  async getSymptoms(@Query('system') systemSlug?: string) {
    if (!systemSlug) {
      throw new BadRequestException(
        'Paramètre "system" requis (ex: ?system=freinage)',
      );
    }

    const system = await this.dataService.getSystemBySlug(systemSlug);
    if (!system) {
      throw new NotFoundException('Système de diagnostic inconnu ou inactif.');
    }

    const symptoms = await this.dataService.getSymptomsBySystem(systemSlug);
    return {
      success: true,
      system: systemSlug,
      count: symptoms.length,
      symptoms: symptoms.map((s) => ({
        slug: s.slug,
        label: s.label,
        description: s.description,
        urgency: s.urgency,
      })),
    };
  }

  /**
   * GET /api/diagnostic-engine/stats
   *
   * Dashboard stats (session counts, system coverage, knowledge base) — admin
   */
  @Get('stats')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  async getStats() {
    const stats = await this.dataService.getStats();
    return { success: true, ...stats };
  }

  /**
   * GET /api/diagnostic-engine/sessions
   *
   * List recent diagnostic sessions of every visitor — admin
   */
  @Get('sessions')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  async listSessions(@Query('limit') limit?: string) {
    const parsedLimit = Math.min(
      Math.max(parseInt(limit || '20', 10) || 20, 1),
      50,
    );
    const sessions = await this.dataService.listRecentSessions(parsedLimit);
    return {
      success: true,
      count: sessions.length,
      sessions: sessions.map((s) => ({
        id: s.id,
        system_scope: s.system_scope,
        vehicle: s.vehicle_context,
        created_at: s.created_at,
      })),
    };
  }

  /**
   * GET /api/diagnostic-engine/sessions/:id
   *
   * Retrieve a single diagnostic session by UUID (for revisiting results)
   */
  @Get('sessions/:id')
  async getSession(@Param('id') id: string) {
    // Basic UUID format validation
    if (
      !/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(
        id,
      )
    ) {
      return { success: false, error: 'Format UUID invalide.' };
    }

    const session = await this.dataService.getSession(id);
    if (!session) {
      return { success: false, error: 'Session introuvable.' };
    }

    if (
      !SavedDiagnosticSessionSchema.safeParse(session).success ||
      session.id.toLowerCase() !== id.toLowerCase()
    ) {
      this.logger.warn(
        'Saved diagnostic session rejected: invalid result or metadata',
      );
      return {
        success: false,
        error: 'Résultat sauvegardé illisible. Relancez une analyse.',
      };
    }

    return {
      success: true,
      session: {
        id: session.id,
        system_scope: session.system_scope,
        vehicle_context: session.vehicle_context,
        signal_input: session.signal_input,
        result: session.result,
        created_at: session.created_at,
      },
    };
  }
}
