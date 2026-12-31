import { resolveVideoScenario } from '../../src/modules/media-factory/render/video-scenario';
/**
 * Template Registry — Unit tests (P15b).
 *
 * Tests 3 pure functions: resolveTemplate, defaultTemplateForVideoType, listRegisteredTemplates.
 * No DI, no mocks — direct import.
 */

import {
  resolveTemplate,
  defaultTemplateForVideoType,
  listRegisteredTemplates,
} from '../../src/modules/media-factory/render/templates/template-registry';

describe('Template Registry', () => {
  describe('resolveTemplate', () => {
    it('should resolve test-card to TestCard composition', () => {
      const entry = resolveTemplate('test-card');
      expect(entry.compositionId).toBe('TestCard');
      expect(entry.displayName).toBe('Test Card (P6)');
      expect(entry.status).toBe('stable');
    });

    it('should resolve short-product-highlight to ShortProductHighlight', () => {
      const entry = resolveTemplate('short-product-highlight');
      expect(entry.compositionId).toBe('ShortProductHighlight');
      expect(entry.defaultResolution).toEqual({ width: 1080, height: 1920 });
      expect(entry.status).toBe('experimental');
    });

    it.each([
      'unknown-template-xyz',
      '',
      '   ',
      'constructor',
      'toString',
      '__proto__',
      null,
      undefined,
    ])(
      'rejects an absent or unregistered template %s instead of demo content',
      (templateId) => {
        expect(() => resolveTemplate(templateId)).toThrow(
          'An explicit registered video template is required',
        );
      },
    );
  });

  describe('defaultTemplateForVideoType', () => {
    it('should return short-product-highlight for short', () => {
      expect(defaultTemplateForVideoType('short')).toBe(
        'short-product-highlight',
      );
    });

    it('rejects an implicit demo template for film_gamme', () => {
      expect(() => defaultTemplateForVideoType('film_gamme')).toThrow(
        'An explicit video template is required for this format',
      );
    });

    it('rejects an implicit demo template for film_socle', () => {
      expect(() => defaultTemplateForVideoType('film_socle')).toThrow(
        'An explicit video template is required for this format',
      );
    });
  });

  describe('listRegisteredTemplates', () => {
    it('should return 4 registered templates', () => {
      const templates = listRegisteredTemplates();
      expect(templates).toHaveLength(4);
      expect(templates.map((t) => t.templateId).sort()).toEqual([
        'sequences-courtes',
        'short-braking-fact',
        'short-product-highlight',
        'test-card',
      ]);
    });

    it('should include all required properties on each entry', () => {
      const templates = listRegisteredTemplates();
      for (const t of templates) {
        expect(t).toHaveProperty('templateId');
        expect(t).toHaveProperty('compositionId');
        expect(t).toHaveProperty('displayName');
        expect(t).toHaveProperty('supportedVideoTypes');
        expect(t).toHaveProperty('defaultDurationFrames');
        expect(t).toHaveProperty('defaultResolution');
        expect(t).toHaveProperty('status');
        expect(Array.isArray(t.supportedVideoTypes)).toBe(true);
        expect(t.defaultResolution).toHaveProperty('width');
        expect(t.defaultResolution).toHaveProperty('height');
      }
    });
  });
});

describe('short preview inputs', () => {
  const production = {
    templateId: 'sequences-courtes',
    videoType: 'short' as const,
    masterAudioUrl: null,
  };
  const envelope = (s: object) => ({
    schemaVersion: 1,
    compositionId: 'SequencesCourtes',
    props: { sequences: [s] },
  });
  it.each([
    null,
    {},
    envelope({ startSec: 0, endSec: 1, videoKey: '../media' }),
    envelope({ startSec: 0, endSec: 1 }),
    envelope({ startSec: 1, endSec: 2, title: 'gap' }),
    envelope({ startSec: 0, endSec: 0.001, title: 'empty' }),
  ])('refuses missing or invalid scenario %j', (scenario) => {
    expect(() => resolveVideoScenario({ ...production, scenario })).toThrow();
  });
});
