import { DomainValidationException } from '@common/exceptions';
import type { VideoProduction } from '../types/video.types';
import {
  resolveTemplate,
  defaultTemplateForVideoType,
} from './templates/template-registry';

function record(value: unknown): value is Record<string, unknown> {
  return value !== null && typeof value === 'object' && !Array.isArray(value);
}

// C3d: the renderer owns the narrative schema. Never infer plans from script_text.
export function resolveVideoScenario(
  production: Pick<
    VideoProduction,
    'templateId' | 'scenario' | 'videoType' | 'masterAudioUrl'
  >,
) {
  const { scenario, videoType } = production;
  const templateId =
    production.templateId ?? defaultTemplateForVideoType(videoType);
  const template = resolveTemplate(templateId);
  const invalid = (message: string): never => {
    throw new DomainValidationException({ message, field: 'scenario' });
  };
  if (!template.supportedVideoTypes.includes(videoType))
    return invalid('Incompatible video type');
  if (template.compositionId !== 'SequencesCourtes') {
    if (scenario != null) return invalid('Unexpected scenario');
    return { templateId, template, props: null };
  }
  if (
    !record(scenario) ||
    scenario.schemaVersion !== 1 ||
    scenario.compositionId !== template.compositionId ||
    !record(scenario.props) ||
    Object.keys(scenario).some(
      (k) => !['schemaVersion', 'compositionId', 'props'].includes(k),
    )
  ) {
    return invalid('scenario_missing_or_invalid');
  }
  const { sequences, disclaimer } = scenario.props;
  if (
    production.masterAudioUrl ||
    !Array.isArray(sequences) ||
    !sequences.length ||
    Object.keys(scenario.props).some(
      (k) => !['sequences', 'disclaimer'].includes(k),
    ) ||
    (disclaimer !== undefined && typeof disclaimer !== 'string')
  ) {
    return invalid('Expected a silent preview with explicit sequences');
  }
  let nextFrame = 0;
  const plans = sequences.map((plan: unknown) => {
    if (
      !record(plan) ||
      typeof plan.startSec !== 'number' ||
      typeof plan.endSec !== 'number' ||
      !Number.isFinite(plan.startSec) ||
      !Number.isFinite(plan.endSec) ||
      plan.startSec < 0 ||
      plan.endSec <= plan.startSec ||
      (plan.imageKey !== undefined && plan.videoKey !== undefined) ||
      Object.keys(plan).some(
        (k) =>
          ![
            'startSec',
            'endSec',
            'items',
            'title',
            'warning',
            'imageKey',
            'videoKey',
            'focus',
          ].includes(k),
      ) ||
      // Le moteur de rendu porte les bornes du repère ; ici, seulement sa forme.
      (plan.focus !== undefined && (!record(plan.focus) || !plan.imageKey)) ||
      [plan.title, plan.warning, plan.imageKey, plan.videoKey].some(
        (v) => v !== undefined && (typeof v !== 'string' || !v.trim()),
      ) ||
      (plan.items !== undefined &&
        (!Array.isArray(plan.items) ||
          !plan.items.every((s: unknown) => typeof s === 'string' && s.trim())))
    ) {
      return invalid('Invalid short sequence');
    }
    const endFrame = Math.round(plan.endSec * 30);
    if (
      Math.round(plan.startSec * 30) !== nextFrame ||
      !Number.isSafeInteger(endFrame) ||
      endFrame <= nextFrame ||
      [plan.imageKey, plan.videoKey].some(
        (key) => typeof key === 'string' && !/^[a-zA-Z0-9_-]{1,96}$/.test(key),
      ) ||
      !(
        plan.title ||
        plan.imageKey ||
        plan.videoKey ||
        (Array.isArray(plan.items) && plan.items.length)
      )
    ) {
      return invalid('Invalid timeline, content or media key');
    }
    nextFrame = endFrame;
    return { ...plan, startSec: plan.startSec, endSec: plan.endSec };
  });
  return { templateId, template, props: { sequences: plans, disclaimer } };
}
