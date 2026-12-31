import { ConfigService } from '@nestjs/config';
import { AiContentController } from '../ai-content.controller';
import { AiContentService } from '../ai-content.service';
import { R1MediaSlotSchema } from '../../../config/page-contract-r1.schema';
import { R3MediaSlotSchema } from '../../../config/page-contract-r3.schema';

import { buildPrompt } from './content-templates';
import { GenerateContentSchema } from '../dto/generate-content.dto';

const types = [
  'seo_content_R1',
  'r1_intent_lock',
  'r1_serp_pack',
  'r1_section_copy',
  'r1_gatekeeper',
  'seo_content_R3',
];
describe.each(types)('%s', (type) => {
  it.each(['améliore cet article', 'prépare un visuel'])(
    'applique la revue à "%s"',
    (prompt) => {
      const dto = GenerateContentSchema.parse({ type, prompt });
      const { system, user } = buildPrompt(
        dto.type,
        {
          prompt,
          gammeName: 'Filtre à huile',
          draft: '<p>Vérifier le montage.</p>',
          ragContent: 'EXCLU',
          ragCitationsUsed: ['EXCLU'],
        },
        dto.tone,
      );
      expect(system).toContain('Examen média interne');
      expect(system).toContain(
        type.endsWith('R3') ? '#diagnostic-rapide' : 'sélecteur',
      );
      expect(system).toContain('transcription');
      expect(user).not.toMatch(/EXCLU|Examen média interne|<img|<video/);
      if (type.startsWith('seo_content'))
        expect(system).toContain('UNIQUEMENT avec le HTML');
      else expect(system).toMatch(/JSON/);
    },
  );
});
it('laisse le hors périmètre intact', () => {
  expect(
    buildPrompt('generic', { prompt: 'analyse technique' }).system,
  ).not.toContain('Examen média');
});

it('rejette les vidéos hors contrat de slot image', () => {
  for (const schema of [R1MediaSlotSchema, R3MediaSlotSchema]) {
    expect(
      schema.safeParse({ type: 'video', src: 'data:video/mp4;base64,invalid' })
        .success,
    ).toBe(false);
  }
});

const mockReceived = jest.fn();
jest.mock('../providers/anthropic.provider', () => ({
  AnthropicProvider: class {
    async generateContent(system: string, user: string) {
      mockReceived(system, user);
      if (!system.includes('Examen média interne'))
        throw Error('Instruction absente');
      if (user.includes('svg-test'))
        return '<p>Contrôle</p><svg><image href="media.svg"/></svg>';
      if (user.includes('style-test'))
        return '<p style="background:url(media.svg)">Contrôle</p>';
      if (user.includes('srcset-test'))
        return '<img src="ok" srcset="nouvelle 2x">';
      if (user.includes('css-test'))
        return '<style>p{background:url(media.svg)}</style>';
      if (user.includes('alt-test')) return '<img title="a>b" src="autre">';
      if (user.includes('historique'))
        return '<p>Relu</p><img alt="historique" src="ok">';
      if (user.includes('markdown-lien'))
        return '<p>Contrôle ![note] (voir) [guide](/guide)</p>';
      if (user.includes('markdown-long'))
        return `<p>${'!['.repeat(150_000)}</p>`;
      if (user.includes('markdown-image'))
        return '<p>Contrôle ![a ![schéma](media.webp)</p>';
      if (user.includes('interne')) return '06-remise.md';
      if (user.includes('insertion'))
        return '<p>Contrôle</p><img src="nouveau">';
      return '<p>Contrôle</p>';
    }
  },
}));
it.each(['seo_content_R1', 'seo_content_R3'] as const)(
  'contrôle le retour du fournisseur isolé pour %s',
  async (type) => {
    const service = new AiContentService(
      new ConfigService({
        ANTHROPIC_API_KEY: 'fixture',
        AI_PROVIDER: 'anthropic',
      }),
    );
    const generate = (draft: string) =>
      service.generateContent({
        type,
        prompt: 'améliore cet article',
        context: { draft },
        useCache: false,
      });
    await expect(generate('<p>Contrôle</p>')).resolves.toMatchObject({
      content: '<p>Contrôle</p>',
    });
    await expect(
      generate('<p>Avant</p><img alt="historique" src="ok">'),
    ).resolves.toMatchObject({
      content: '<p>Relu</p><img alt="historique" src="ok">',
    });
    for (const invalid of [
      '<p>svg-test</p>',
      '<p>style-test</p>',
      '<img src="ok" srcset="srcset-test 2x">',
      '<style>p{background:url(css-test)}</style>',
      '<img title="a>b" src="alt-test">',
      '<p>markdown-image</p>',
      'interne',
      'insertion',
      '<p>Contrôle</p><img src="existant">',
    ]) {
      const result = generate(invalid);
      await expect(result).rejects.toThrow(/Revue média/);
      await expect(result).rejects.toMatchObject({ status: 422 });
    }
  },
);

it('lit un retour Markdown sans coût quadratique ni faux rejet', async () => {
  const service = new AiContentService(
    new ConfigService({
      ANTHROPIC_API_KEY: 'fixture',
      AI_PROVIDER: 'anthropic',
    }),
  );
  const generate = (draft: string) =>
    service.generateContent({
      type: 'seo_content_R3',
      prompt: 'améliore cet article',
      context: { draft },
      useCache: false,
    });
  await expect(generate('<p>markdown-lien</p>')).resolves.toMatchObject({
    content: '<p>Contrôle ![note] (voir) [guide](/guide)</p>',
  });
  // Ancienne expression régulière : plusieurs secondes sur cette entrée.
  const start = performance.now();
  await generate('<p>markdown-long</p>');
  expect(performance.now() - start).toBeLessThan(1_000);
});

it.each(['seo_content_R1', 'seo_content_R3'] as const)(
  'demande un brouillon pour polir %s avant cache ou fournisseur',
  async (type) => {
    const service = new AiContentService(
      new ConfigService({
        ANTHROPIC_API_KEY: 'fixture',
        AI_PROVIDER: 'anthropic',
      }),
    );
    const get = jest.fn();
    service.setCacheService({ get } as unknown as Parameters<
      AiContentService['setCacheService']
    >[0]);
    mockReceived.mockClear();
    for (const draft of [undefined, '   ', 7]) {
      const result = service.generateContent({
        type,
        prompt: 'améliore cet article',
        context: { draft },
        useCache: true,
      });
      await expect(result).rejects.toMatchObject({ status: 400 });
      await expect(result).rejects.toThrow(/brouillon/i);
    }
    expect(get).not.toHaveBeenCalled();
    expect(mockReceived).not.toHaveBeenCalled();
  },
);

it.each([
  'r1_intent_lock',
  'r1_serp_pack',
  'r1_section_copy',
  'r1_gatekeeper',
] as const)(
  'refuse %s sans producteur WIKI, même avant le cache',
  async (type) => {
    const service = new AiContentService(
      new ConfigService({
        ANTHROPIC_API_KEY: 'fixture',
        AI_PROVIDER: 'anthropic',
      }),
    );
    const get = jest
      .fn()
      .mockResolvedValue({ content: 'ancienne réponse', metadata: {} });
    service.setCacheService({ get } as unknown as Parameters<
      AiContentService['setCacheService']
    >[0]);
    mockReceived.mockClear();
    const result = service.generateContent({
      type,
      prompt: 'améliore cet article',
      context: { ragContent: 'EXCLU', wikiContent: 'non vérifié' },
      useCache: true,
    });
    await expect(result).rejects.toThrow(/WIKI/);
    await expect(result).rejects.toMatchObject({ status: 422 });
    expect(mockReceived).not.toHaveBeenCalled();
    expect(get).not.toHaveBeenCalled();
  },
);

describe.each(['seo_content_R1', 'seo_content_R3'] as const)(
  'Entrée contrôleur %s',
  (type) => {
    it.each(['améliore cet article', 'prépare un visuel'])(
      'injecte la revue pour "%s", contrôle aussi les retours en cache',
      async (prompt) => {
        const service = new AiContentService(
          new ConfigService({
            ANTHROPIC_API_KEY: 'fixture',
            AI_PROVIDER: 'anthropic',
          }),
        );
        const controller = new AiContentController(service);
        const get = jest
          .fn()
          .mockResolvedValueOnce(null)
          .mockResolvedValueOnce({ content: '<p>Contrôle</p>', metadata: {} })
          .mockResolvedValueOnce({
            content: '<p style="background:url(autre)">Contrôle</p>',
            metadata: {},
          });
        const set = jest.fn();
        service.setCacheService({ get, set } as unknown as Parameters<
          AiContentService['setCacheService']
        >[0]);
        mockReceived.mockClear();
        const input = GenerateContentSchema.parse({
          type,
          prompt,
          context: { draft: '<p>Contrôle</p>', gammeName: 'Filtre à huile' },
        });
        const first = await controller.generateContent(input);
        expect(first.content).toBe('<p>Contrôle</p>');
        expect(mockReceived).toHaveBeenCalledWith(
          expect.stringContaining(
            type === 'seo_content_R3'
              ? 'Examen média interne R3_CONSEILS,'
              : 'Examen média interne R1_ROUTER,',
          ),
          expect.stringContaining('<p>Contrôle</p>'),
        );
        const next = await controller.generateContent(input);
        expect(next.metadata.cached).toBe(true);
        await expect(controller.generateContent(input)).rejects.toThrow(
          /Revue média/,
        );
        expect(mockReceived).toHaveBeenCalledTimes(1);
        expect(set).toHaveBeenCalledTimes(1);
      },
    );
  },
);
