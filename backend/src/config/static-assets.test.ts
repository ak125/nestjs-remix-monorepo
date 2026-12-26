import { spawnSync } from 'node:child_process';
import { promises as fs } from 'node:fs';
import * as os from 'node:os';
import * as nodePath from 'node:path';
import { Module } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import type { NestExpressApplication } from '@nestjs/platform-express';
import request from 'supertest';
import { serveStaticAssets } from './static-assets';

/**
 * Une page de la version N, gardée par Cloudflare, reste utilisable après la mise
 * en ligne de N+1 : le vrai script de déploiement range les fichiers de N, le vrai
 * câblage Express les sert. Seul `docker` est simulé.
 */
@Module({})
class EmptyModule {}

const SCRIPT = nodePath.resolve(
  __dirname,
  '../../../scripts/ci/prod-previous-assets.sh',
);
const DOCKER_STUB = `#!/usr/bin/env bash
case "$1" in
  inspect) [ -d "$STUB_ASSETS" ] ;;
  cp) cp -r "$STUB_ASSETS" "$3/" ;;
esac
`;

describe('serveStaticAssets', () => {
  let dir: string;
  const apps: NestExpressApplication[] = [];

  beforeEach(async () => {
    dir = await fs.mkdtemp(nodePath.join(os.tmpdir(), 'static-assets-'));
    await fs.writeFile(nodePath.join(dir, 'docker'), DOCKER_STUB, {
      mode: 0o755,
    });
  });

  afterEach(async () => {
    await Promise.all(apps.splice(0).map((app) => app.close()));
    await fs.rm(dir, { recursive: true, force: true });
  });

  /** build/client d'une version. */
  async function build(version: string, files: Record<string, string>) {
    const assets = nodePath.join(dir, version, 'assets');
    await fs.mkdir(assets, { recursive: true });
    for (const [name, content] of Object.entries(files)) {
      await fs.writeFile(nodePath.join(assets, name), content);
    }
    return nodePath.join(dir, version);
  }

  /** Ce que fait le déploiement juste avant d'arrêter la version en ligne. */
  function replace(version: string) {
    const run = spawnSync('bash', [SCRIPT], {
      cwd: dir,
      encoding: 'utf8',
      env: {
        ...process.env,
        PATH: `${dir}:${process.env.PATH}`,
        STUB_ASSETS: nodePath.join(dir, version, 'assets'),
      },
    });
    expect(run.stderr).toBe('');
    expect(run.status).toBe(0);
  }

  async function serve(publicDir: string) {
    const app = await NestFactory.create<NestExpressApplication>(EmptyModule, {
      logger: false,
    });
    serveStaticAssets(app, publicDir, nodePath.join(dir, 'previous-assets'));
    // La page, rendue plus loin dans la chaîne.
    app.use(
      (_req: unknown, res: { status(c: number): { send(b: string): void } }) =>
        res.status(200).send('page'),
    );
    await app.init();
    apps.push(app);
    return request(app.getHttpServer());
  }

  it('page de N après la mise en ligne de N+1 : tous ses scripts répondent 200', async () => {
    await build('n', { 'app-aaa.js': 'app N', 'commun-ccc.js': 'commun' });
    const next = await build('n1', {
      'app-bbb.js': 'app N+1',
      'commun-ccc.js': 'commun',
    });
    replace('n');
    const http = await serve(next);
    for (const [name, body] of [
      ['app-aaa.js', 'app N'],
      ['commun-ccc.js', 'commun'],
      ['app-bbb.js', 'app N+1'],
    ]) {
      const res = await http.get(`/assets/${name}`);
      expect([name, res.status, res.text]).toEqual([name, 200, body]);
      expect(res.headers['cache-control']).toBe(
        'public, max-age=31536000, immutable',
      );
      expect(res.headers['content-type']).toMatch(/javascript/);
    }
  });

  it('la version en ligne passe avant un fichier gardé du même nom', async () => {
    await build('n', { 'a-1.js': 'ancien' });
    const next = await build('n1', { 'a-1.js': 'en ligne' });
    replace('n');
    expect((await (await serve(next)).get('/assets/a-1.js')).text).toBe(
      'en ligne',
    );
  });

  it('script inconnu ou nettoyé après 48 h : 404 sans cache, sans rendre de page', async () => {
    await build('n', { 'app-aaa.js': 'app N' });
    await build('n1', { 'app-bbb.js': 'app N+1' });
    const last = await build('n2', { 'app-ccc.js': 'app N+2' });
    replace('n');
    const old = new Date(Date.now() - 49 * 3_600_000);
    await fs.utimes(
      nodePath.join(dir, 'previous-assets', 'app-aaa.js'),
      old,
      old,
    );
    replace('n1');
    const http = await serve(last);
    for (const name of ['app-aaa.js', 'inconnu-zzz.js']) {
      const res = await http.get(`/assets/${name}`);
      expect([name, res.status, res.headers['cache-control']]).toEqual([
        name,
        404,
        'no-store',
      ]);
      expect(res.text).not.toBe('page');
    }
    expect((await http.get('/assets/app-bbb.js')).status).toBe(200);
  });

  it('sans dossier gardé (DEV, PREPROD, premier déploiement) : scripts et pages servis', async () => {
    const http = await serve(await build('n', { 'app-aaa.js': 'app N' }));
    expect((await http.get('/assets/app-aaa.js')).status).toBe(200);
    expect((await http.get('/assets/absent.js')).status).toBe(404);
    expect((await http.get('/pieces/x.html')).text).toBe('page');
  });
});
