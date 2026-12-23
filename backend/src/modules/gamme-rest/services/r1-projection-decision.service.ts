/**
 * R1ProjectionDecisionService — décide si le corps éditorial d'une page gamme R1 est servi depuis
 * la fiche WIKI projetée ou reste celui servi aujourd'hui (mandat KR). Même forme que
 * `R3ProjectionDecisionService`.
 *
 * Ordre, chaque étape franchie avant la suivante :
 *   1. réglage `SEO_PROJECTION_READ_V1` ;
 *   2. paire `R1_ROUTER@gamme:<alias>` dans `SEO_PROJECTION_READ_CANARY` ;
 *   3. lecture de la projection active pour les trois rôles de la fiche que R1 reprend ;
 *   4. composition (`composeR1WikiBody`, table unique) ;
 *   5. contrôle des sujets du socle R1 (`checkR1Topics`, mandat ME). Une fiche plus courte ou portant
 *      moins de questions n'est plus refusée : elle laisse un avertissement au journal.
 *
 * Réglage éteint ou paire absente : aucun appel RPC. Les deux réglages sont éteints par défaut.
 *
 * Le verdict porte sur le corps entier : jamais un mélange de sections de la fiche et du corps
 * servi. Tout repli porte une cause typée et une ligne de journal ; un repli ne vide jamais la
 * page, l'appelant garde son corps.
 */
import { Injectable, Logger } from '@nestjs/common';
import { FeatureFlagsService } from '@config/feature-flags.service';
import {
  checkR1Topics,
  composeR1WikiBody,
  measureR1ServedBody,
  R1_RENDER_CONTRACT_VERSION,
  R1_WIKI_SOURCE_ROLES,
  type R1InvalidEntry,
  type R1TopicCheck,
  type R1TopicRefusal,
  type R1TopicVerdict,
} from '@modules/seo-projection/projection-r1.wiki';
import { SeoProjectionReaderService } from '@modules/seo-projection/seo-projection-reader.service';

/** Rôle de la paire canary qui ouvre la lecture R1 pour une gamme. */
export const R1_PROJECTION_ROLE = 'R1_ROUTER' as const;

/**
 * Suffixes du segment de clé du cache de réponse gamme. Lecture R1 éteinte : suffixe vide, les
 * clés existantes sont inchangées. Lecture allumée : les réponses vont sous d'autres clés, si bien
 * qu'éteindre le réglage rend aussitôt les réponses d'avant.
 */
export const R1_PROJECTION_CACHE_SUFFIXES = ['', '.r1p1'] as const;

export type R1ProjectionStatus = 'READY_FOR_RENDER' | 'FALLBACK';
export type R1ServedBodySource = 'legacy' | 'projection';

export type R1FallbackReason =
  | 'MASTER_OFF'
  | 'NOT_ALLOWLISTED'
  | 'RPC_ERROR'
  | 'RPC_EXCEPTION'
  | 'PROJECTION_ABSENT'
  | 'MAPPER_INVALID'
  | 'MAPPER_INCOMPLETE'
  | R1TopicRefusal;

interface R1ProjectionDecisionBase {
  entityKey: string;
  projectionRole: typeof R1_PROJECTION_ROLE;
  mappedCount: number;
  invalidCount: number;
  /** Texte visible du corps servi et de la fiche composée, même mesure. */
  servedTextChars: number;
  wikiTextChars: number;
  servedFaqQuestions: number;
  wikiFaqQuestions: number;
  /** Sujets du socle et qui y répond ; vide si le contrôle n'a pas été atteint. */
  topics: R1TopicVerdict[];
  /** Ids des sujets sans réponse. */
  unansweredTopics: string[];
  /** Précautions du corps servi que la fiche ne reprend pas. */
  lostPrecautions: string[];
}

/** Fiche retenue : `html` remplace le corps servi, en entier. */
export interface R1ProjectionReady extends R1ProjectionDecisionBase {
  projectionStatus: 'READY_FOR_RENDER';
  servedBodySource: 'projection';
  fallbackReason: null;
  html: string;
}

/** Repli : l'appelant garde son corps. Aucun HTML de la fiche n'est porté. */
export interface R1ProjectionFallback extends R1ProjectionDecisionBase {
  projectionStatus: 'FALLBACK';
  servedBodySource: 'legacy';
  fallbackReason: R1FallbackReason;
}

export type R1ProjectionDecision = R1ProjectionReady | R1ProjectionFallback;

type Measures = Pick<
  R1ProjectionDecisionBase,
  | 'mappedCount'
  | 'invalidCount'
  | 'servedTextChars'
  | 'wikiTextChars'
  | 'servedFaqQuestions'
  | 'wikiFaqQuestions'
  | 'topics'
  | 'unansweredTopics'
  | 'lostPrecautions'
>;

const NO_MEASURE: Measures = {
  mappedCount: 0,
  invalidCount: 0,
  servedTextChars: 0,
  wikiTextChars: 0,
  servedFaqQuestions: 0,
  wikiFaqQuestions: 0,
  topics: [],
  unansweredTopics: [],
  lostPrecautions: [],
};

/** Ce qui manque à la fiche, en clair, pour le journal. */
function describeRefusal(check: R1TopicCheck): string {
  const missing: string[] = [];
  if (check.unanswered.length > 0) {
    missing.push(
      `sujet sans réponse : ${check.unanswered.map((t) => t.label).join(', ')}`,
    );
  }
  if (!check.precautionsCleared) {
    missing.push(
      `${check.lostPrecautions.length} précaution(s) servie(s) absente(s) de la fiche, avis du département 11 à écrire`,
    );
  }
  if (!check.reviewProven) missing.push('relecture indépendante non prouvée');
  return missing.join(' ; ');
}

function toEntityKey(pgAlias: string): string {
  return `gamme:${pgAlias}`;
}

/**
 * Seule une section obligatoire absente fait une fiche « incomplète » ; tout autre défaut (bloc
 * hors contrat, collision, défaut futur) est un contrat invalide.
 */
export function classifyR1ComposeFallback(
  invalid: readonly R1InvalidEntry[],
): R1FallbackReason {
  const incompleteOnly =
    invalid.length > 0 &&
    invalid.every((entry) => entry.kind === 'required_section_missing');
  return incompleteOnly ? 'MAPPER_INCOMPLETE' : 'MAPPER_INVALID';
}

@Injectable()
export class R1ProjectionDecisionService {
  private readonly logger = new Logger(R1ProjectionDecisionService.name);

  constructor(
    private readonly reader: SeoProjectionReaderService,
    private readonly flags: FeatureFlagsService,
  ) {}

  /** La gamme est-elle ouverte à la lecture R1 ? Synchrone, aucun appel RPC. */
  isTargeted(pgAlias: string): boolean {
    return this.isTargetedKey(toEntityKey(pgAlias));
  }

  private isTargetedKey(entityKey: string): boolean {
    if (!this.flags.seoProjectionReadV1) return false;
    return this.flags.seoProjectionReadCanary.includes(
      `${R1_PROJECTION_ROLE}@${entityKey}`,
    );
  }

  /**
   * Segment de clé du cache de réponse : inchangé tant qu'aucune lecture R1 n'est allumée.
   * Un changement de la liste canary, réglage allumé, est vu au plus tard à l'expiration du cache.
   */
  cacheKeySegment(base: string): string {
    const reading =
      this.flags.seoProjectionReadV1 &&
      this.flags.seoProjectionReadCanary.some((token) =>
        token.startsWith(`${R1_PROJECTION_ROLE}@`),
      );
    return reading ? `${base}${R1_PROJECTION_CACHE_SUFFIXES[1]}` : base;
  }

  /**
   * @param servedHtml corps que la page sert aujourd'hui (`hero.content` avant maillage).
   * @param pageAnswers texte des blocs que la page affiche elle-même, par sujet du socle.
   */
  async decide(
    pgAlias: string,
    servedHtml: string,
    pageAnswers: Readonly<Record<string, readonly string[]>>,
  ): Promise<R1ProjectionDecision> {
    const entityKey = toEntityKey(pgAlias);

    if (!this.flags.seoProjectionReadV1) {
      return this.fallback(entityKey, 'MASTER_OFF', NO_MEASURE);
    }
    if (!this.isTargetedKey(entityKey)) {
      return this.fallback(entityKey, 'NOT_ALLOWLISTED', NO_MEASURE);
    }

    const served = measureR1ServedBody(servedHtml);
    const measures: Measures = {
      ...NO_MEASURE,
      servedTextChars: served.textChars,
      servedFaqQuestions: served.faqQuestions,
    };

    // Seul chemin vers la RPC : une lecture par rôle repris.
    const reads = await Promise.all(
      R1_WIKI_SOURCE_ROLES.map((role) =>
        this.reader.readActiveProjection(entityKey, role),
      ),
    );
    // Une lecture en échec sur un seul rôle écarte la fiche entière.
    const failed = reads.find(
      (read) =>
        read.envelope === null && read.degradeReason !== 'projection absente',
    );
    if (failed) {
      return this.fallback(
        entityKey,
        this.toReaderFallback(failed.degradeReason),
        measures,
      );
    }
    const envelopes = reads.flatMap((read) =>
      read.envelope === null ? [] : [read.envelope],
    );
    if (envelopes.length === 0) {
      return this.fallback(entityKey, 'PROJECTION_ABSENT', measures);
    }

    const body = composeR1WikiBody(
      envelopes.flatMap((envelope) =>
        Array.isArray(envelope.blocks) ? envelope.blocks : [],
      ),
    );
    measures.mappedCount = body.mapped.length;
    measures.invalidCount = body.invalid.length;
    measures.wikiTextChars = body.textChars;
    measures.wikiFaqQuestions = body.faqQuestions;

    if (!body.ready) {
      return this.fallback(
        entityKey,
        classifyR1ComposeFallback(body.invalid),
        measures,
      );
    }

    if (
      body.textChars < served.textChars ||
      body.faqQuestions < served.faqQuestions
    ) {
      this.logger.warn({
        msg: `${pgAlias}, R1 : fiche plus courte ou avec moins de questions que le corps servi ; avertissement sans effet sur la décision`,
        entity_key: entityKey,
        served_text_chars: served.textChars,
        wiki_text_chars: body.textChars,
        served_faq_questions: served.faqQuestions,
        wiki_faq_questions: body.faqQuestions,
      });
    }

    const check = checkR1Topics({
      body,
      servedHtml,
      pageAnswers,
      // Les `facts` sont ceux de la gamme : identiques dans chaque enveloppe.
      facts: envelopes[0].facts ?? [],
    });
    measures.topics = check.topics;
    measures.unansweredTopics = check.unanswered.map((topic) => topic.id);
    measures.lostPrecautions = check.lostPrecautions;
    if (check.refusal !== null) {
      return this.fallback(
        entityKey,
        check.refusal,
        measures,
        `${pgAlias}, R1 : ancien texte gardé. ${describeRefusal(check)}`,
      );
    }

    return this.emit({
      entityKey,
      projectionRole: R1_PROJECTION_ROLE,
      projectionStatus: 'READY_FOR_RENDER',
      servedBodySource: 'projection',
      fallbackReason: null,
      ...measures,
      html: body.html,
    });
  }

  /** Dégradation du lecteur → cause typée ; une chaîne inconnue est journalisée, jamais absorbée. */
  private toReaderFallback(degradeReason: string | null): R1FallbackReason {
    if (degradeReason?.startsWith('RPC exception')) return 'RPC_EXCEPTION';
    if (!degradeReason?.startsWith('RPC error')) {
      this.logger.warn({
        msg: 'dégradation du lecteur hors contrat connu, classée RPC_ERROR',
        degrade_reason: degradeReason,
      });
    }
    return 'RPC_ERROR';
  }

  private fallback(
    entityKey: string,
    fallbackReason: R1FallbackReason,
    measures: Measures,
    msg?: string,
  ): R1ProjectionDecision {
    const decision: R1ProjectionFallback = {
      entityKey,
      projectionRole: R1_PROJECTION_ROLE,
      projectionStatus: 'FALLBACK',
      servedBodySource: 'legacy',
      fallbackReason,
      ...measures,
    };
    return this.emit(decision, msg);
  }

  /** Point d'émission unique du journal de décision. */
  private emit(
    decision: R1ProjectionDecision,
    msg?: string,
  ): R1ProjectionDecision {
    this.logger.log({
      ...(msg ? { msg } : {}),
      entity_key: decision.entityKey,
      projection_role: decision.projectionRole,
      projection_status: decision.projectionStatus,
      served_body_source: decision.servedBodySource,
      fallback_reason: decision.fallbackReason,
      mapped_count: decision.mappedCount,
      invalid_count: decision.invalidCount,
      served_text_chars: decision.servedTextChars,
      wiki_text_chars: decision.wikiTextChars,
      served_faq_questions: decision.servedFaqQuestions,
      wiki_faq_questions: decision.wikiFaqQuestions,
      topics: Object.fromEntries(decision.topics.map((t) => [t.id, t.state])),
      unanswered_topics: decision.unansweredTopics,
      lost_precautions: decision.lostPrecautions,
      render_contract_version: R1_RENDER_CONTRACT_VERSION,
    });
    return decision;
  }
}
