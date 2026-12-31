import { existsSync, readFileSync } from 'node:fs';
import { resolve } from 'node:path';

const source = (name: string) => readFileSync(resolve(__dirname, name), 'utf8');

describe('B4 – curation manuelle R1', () => {
  it('retire le lecteur RAG et les écritures de génération', () => {
    expect(existsSync(resolve(__dirname, 'rag-gamme-reader.service.ts'))).toBe(
      false,
    );
    expect(source('../admin.module.ts')).not.toMatch(/RagGammeReader/);
    const service = source('r1-image-prompt.service.ts');
    expect(service).not.toMatch(
      /generateForGamme|generateBatch|generateAll|markStale|clearStale|RagGammeReader|\.upsert\(|\.insert\(/,
    );
    for (const method of [
      'getPromptsForGamme',
      'approvePrompt',
      'setImageUrl',
      'uploadAndSetImage',
    ]) {
      expect(service).toContain('async ' + method + '(');
    }
  });

  it('conserve les gardes et uniquement le POST de dépôt manuel', () => {
    const controller = source(
      '../controllers/admin-r1-image-prompts.controller.ts',
    );
    expect(controller).toContain(
      '@UseGuards(AuthenticatedGuard, IsAdminGuard)',
    );
    expect(controller.match(/@Post\([^)]*\)/g)).toEqual([
      "@Post(':id/upload')",
    ]);
    expect(controller).toContain("@Get(':pgAlias')");
    expect(controller).toContain("@Patch(':id/approve')");
    expect(controller).toContain("@Patch(':id/set-image-url')");
  });

  it.each([
    'routes/admin.r1-images',
    'routes/admin.r1-qa',
    'routes/admin.keyword-planner',
    'components/admin/GammeActionBar',
  ])('aucune commande de génération dans %s', (file) => {
    expect(source('../../../../../frontend/app/' + file + '.tsx')).not.toMatch(
      /r1-image-prompts\/generate|onGenerateImages|generatePrompts|onRegenerate/,
    );
  });
});
