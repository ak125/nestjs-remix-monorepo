/**
 * Anciens importeurs de mots-clés : écriture refusée, et `--dry-run` qui n'écrit vraiment rien (P53).
 * Run: npx tsx --test scripts/seo/__tests__/refus-import-hors-raw.test.ts
 *
 * Les scripts parlent à un faux serveur local (127.0.0.1) qui note chaque requête : aucune base.
 */
import test from 'node:test';
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { createServer } from 'node:http';
import type { AddressInfo } from 'node:net';
import { tmpdir } from 'node:os';
import path from 'node:path';

const RACINE = path.resolve(__dirname, '../../..');
const GAMME = 'Filtre à huile';
const LECTURES_RPC = ['/rest/v1/rpc/match_keyword_text_to_vehicle_batch', '/rest/v1/rpc/count_vehicles_no_gamme'];

async function lancer(script: string, args: string[], motsEnBase: string[]) {
  const requetes: string[] = [];
  const serveur = createServer((req, res) => {
    const url = new URL(req.url ?? '/', 'http://127.0.0.1');
    requetes.push(`${req.method} ${url.pathname}`);
    let corps: unknown = [];
    if (url.pathname.endsWith('/pieces_gamme')) corps = { pg_id: 7, gamme_universelle: false };
    else if (url.pathname.endsWith('/__seo_keywords') && !Number(url.searchParams.get('offset')))
      corps = motsEnBase.map((keyword, i) => ({ id: i + 1, keyword, v_level: null, volume: 40, type_id: null }));
    req.resume();
    res.writeHead(200, { 'content-type': 'application/json' });
    res.end(JSON.stringify(corps));
  });
  await new Promise<void>((ok) => serveur.listen(0, '127.0.0.1', ok));
  const env = {
    ...process.env,
    SUPABASE_URL: `http://127.0.0.1:${(serveur.address() as AddressInfo).port}`,
    SUPABASE_SERVICE_ROLE_KEY: 'faux',
  };
  let sortie = '';
  const code = await new Promise<number | null>((ok) => {
    const enfant = spawn('npx', ['--no-install', 'tsx', path.join(RACINE, script), ...args], { cwd: RACINE, env });
    enfant.stdout.on('data', (d) => (sortie += d));
    enfant.stderr.on('data', (d) => (sortie += d));
    enfant.on('close', ok);
  });
  serveur.close();
  const ecritures = requetes.filter((r) => !r.startsWith('GET ') && !r.startsWith('HEAD ') && !LECTURES_RPC.some((l) => r === `POST ${l}`));
  return { code, sortie, requetes, ecritures };
}

function csv(t: { after: (f: () => void) => void }): string {
  const dossier = mkdtempSync(path.join(tmpdir(), 'refus-raw-'));
  t.after(() => rmSync(dossier, { recursive: true, force: true }));
  const fichier = path.join(dossier, 'local.csv');
  // Format de l'outil Google Ads : UTF-16 LE avec BOM, trois lignes d'en-tête, sept colonnes au moins.
  const entetes = ['Keyword Stats', 'période', 'Keyword\tCurrency\tAvg. monthly searches\ta\tb\tCompetition\tIndex'];
  const texte = [...entetes, 'filtre à huile clio 3\tUSD\t50\t\t\tFaible\t10'].join('\n');
  writeFileSync(fichier, Buffer.concat([Buffer.from([0xff, 0xfe]), Buffer.from(texte, 'utf16le')]));
  return fichier;
}

test('insert-missing-keywords --dry-run : un mot-clé nouveau, aucune écriture', async (t) => {
  const r = await lancer('scripts/insert-missing-keywords.ts', [csv(t), GAMME, '--dry-run'], []);
  assert.equal(r.code, 0, r.sortie);
  assert.match(r.sortie, /New keywords: 1/);
  assert.deepEqual(r.ecritures, []);
});

test('insert-missing-keywords --dry-run : aucun mot-clé nouveau, aucune écriture non plus', async (t) => {
  const r = await lancer('scripts/insert-missing-keywords.ts', [csv(t), GAMME, '--dry-run'], ['filtre à huile clio 3']);
  assert.equal(r.code, 0, r.sortie);
  assert.match(r.sortie, /New keywords: 0/);
  assert.deepEqual(r.ecritures, []);
});

test('import-keyword-volume --dry-run : aucune écriture', async (t) => {
  const r = await lancer('scripts/import-keyword-volume.ts', [csv(t), '7', '--dry-run'], ['filtre à huile clio 3']);
  assert.equal(r.code, 0, r.sortie);
  assert.match(r.sortie, /Updated: "filtre à huile clio 3"/);
  assert.deepEqual(r.ecritures, []);
});

for (const script of ['insert-missing-keywords.ts', 'import-keyword-volume.ts', 'import-keyword-json.ts']) {
  test(`${script} sans --dry-run : refus avant toute requête`, async (t) => {
    const r = await lancer(`scripts/${script}`, [csv(t), GAMME], []);
    assert.equal(r.code, 2, r.sortie);
    assert.deepEqual(r.requetes, []);
  });
}
