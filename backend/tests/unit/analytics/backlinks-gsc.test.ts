import * as fs from 'fs';
import * as os from 'os';
import * as path from 'path';

import {
  addSnapshot,
  main,
  readLinksExport,
  summarize,
  toMarketingImport,
  type History,
} from '../../../../scripts/analytics/backlinks-gsc';

// Fichiers SYNTHÉTIQUES : aucun export réel, aucun domaine réel tiers.
const base = { propriete: 'exemple-boutique.fr', date: '2027-01-04' };
const read = (text: string, over = {}) =>
  readLinksExport(Buffer.from(text, 'utf8'), { ...base, ...over });
const empty: History = { version: 1, instantanes: [] };
const SITES = 'Site,Linking pages,Target pages\nforum.test,12,3\nblog.test,0,1';
const SAMPLES =
  'Linking page,Last crawled\nhttps://forum.test/a,2026-12-20\nhttps://blog.test/b,2026-12-21';

describe('liens entrants : type de fichier', () => {
  it.each([
    [SITES, 'domaines'],
    [
      'Target page,Incoming links,Linking sites\nhttps://exemple-boutique.fr/a,5,2',
      'pages_cibles',
    ],
    ['Rank,Link text\n1,pièces auto', 'ancres'],
    [SAMPLES, 'exemples'],
    [
      'Linking page,Target URL (if different)\nhttps://forum.test/a,https://www.exemple-boutique.fr/c',
      'exemples_avec_cible',
    ],
    ['Site;Pages d’origine;Pages cibles\nforum.test;1 234;3', 'domaines'],
    [
      'Page de renvoi\tDernière exploration\nhttps://forum.test/a\t2026-12-20',
      'exemples',
    ],
  ])('reconnaît %j', (text, type) => {
    const snapshot = read(text);
    expect(snapshot.type).toBe(type);
    expect(snapshot.rejets).toEqual([]);
  });

  it('rejette une page cible hors de la propriété', () => {
    const s = read(
      'Target page,Incoming links\nhttps://ailleurs.test/a,5\nhttps://exemple-boutique.fr/b,2',
    );
    expect(s.lignes.map((l) => l.cle)).toEqual([
      'https://exemple-boutique.fr/b',
    ]);
    expect(s.rejets[0].motif).toMatch(/hors de la propriété/);
  });

  it('refuse un en-tête inconnu en le nommant, et un export vide', () => {
    expect(() => read('Site,Autorité\nforum.test,40')).toThrow(/Autorité/);
    expect(() => read('Site,Linking pages\n')).toThrow(/sans ligne/);
    expect(() => read('Rank\n1')).toThrow(/non reconnu/);
  });

  it('lit UTF-16 et Windows-1252 comme UTF-8', () => {
    const text = 'Texte du lien\npièces détachées';
    const utf16 = Buffer.concat([
      Buffer.from([0xff, 0xfe]),
      Buffer.from(text, 'utf16le'),
    ]);
    for (const bytes of [utf16, Buffer.from(text, 'latin1')]) {
      expect(readLinksExport(bytes, base).lignes[0].cle).toBe(
        'pièces détachées',
      );
    }
  });
});

describe('liens entrants : ce que le fichier ne dit pas', () => {
  it('ne fabrique aucun lien depuis un total', () => {
    const snapshot = read(SITES);
    expect(snapshot.lignes.every((l) => l.source_url === undefined)).toBe(true);
    expect(toMarketingImport(addSnapshot(empty, snapshot).history)).toEqual([]);
  });

  it('tient un zéro pour inconnu et garde les milliers français et anglais', () => {
    const snapshot = read(
      'Site;Liens entrants\na.test;0\nb.test;1 234\nc.test;1,234\nd.test;',
    );
    expect(snapshot.lignes.map((l) => l.liens)).toEqual([
      null,
      1234,
      1234,
      null,
    ]);
    expect(snapshot.zeros_ambigus).toBe(1);
  });

  it('n’importe un exemple que si sa page cible est connue', () => {
    const without = addSnapshot(empty, read(SAMPLES)).history;
    expect(toMarketingImport(without)).toEqual([]);
    const pageCible = 'https://exemple-boutique.fr/p';
    const links = toMarketingImport(
      addSnapshot(empty, read(SAMPLES, { pageCible })).history,
    );
    expect(links).toHaveLength(2);
    expect(links[0]).toMatchObject({
      target_url: pageCible,
      status: 'pending',
      link_type: null,
    });
  });

  it('sépare les domaines du propriétaire et rejette avec un motif', () => {
    const snapshot = read(
      'Linking page\nhttps://blog.exemple-boutique.fr/a\nhttps://autre.test/b\nhttps://faux-exemple-boutique.fr/c\nforum.test',
      { domainesPropres: ['autre.test'] },
    );
    expect(
      snapshot.lignes.map((l) => [l.source_domaine, l.domaine_propre]),
    ).toEqual([
      ['autre.test', true],
      ['blog.exemple-boutique.fr', true],
      ['faux-exemple-boutique.fr', false],
    ]);
    expect(snapshot.rejets).toEqual([
      { ligne: 5, motif: 'page source sans adresse web complète' },
    ]);
  });

  it('compte la ligne recopiée et rejette la ligne contradictoire', () => {
    const snapshot = read('Site,Linking pages\na.test,2\na.test,2\na.test,9');
    expect(snapshot).toMatchObject({
      doublons: 1,
      lignes: [{ pages_source: 2 }],
    });
    expect(snapshot.rejets[0].motif).toMatch(/valeurs différentes/);
  });
});

describe('liens entrants : historique', () => {
  it('n’ajoute rien au deuxième import identique, garde les dates', () => {
    const first = addSnapshot(empty, read(SAMPLES));
    const again = addSnapshot(first.history, read(SAMPLES));
    expect(again).toEqual({ history: first.history, ajoute: false });
    const later = addSnapshot(
      first.history,
      read('Linking page,Last crawled\nhttps://forum.test/a,2027-01-20', {
        date: '2027-02-01',
      }),
    );
    expect(later.history.instantanes).toHaveLength(2);
    const [report] = summarize(later.history);
    expect(report).toMatchObject({
      releves: ['2027-01-04', '2027-02-01'],
      absents_du_dernier_releve: 1,
      jamais_vus_avant: 0,
    });
    expect(report.lecture).toMatch(/n’est pas un lien perdu/);
  });

  it('refuse un autre contenu à la même date', () => {
    const { history } = addSnapshot(empty, read(SITES));
    expect(() => addSnapshot(history, read(SITES + '\nneuf.test,1,1'))).toThrow(
      /pas remplacé/,
    );
  });

  it('par la commande : fichier brut intact, relance sans effet, dépôt refusé', () => {
    const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'liens-'));
    const source = path.join(dir, 'liens.csv');
    const file = path.join(dir, 'historique.json');
    fs.writeFileSync(source, SAMPLES);
    const argv = (historique: string) => [
      ...['--export', source, '--date', base.date],
      ...['--propriete', base.propriete, '--historique', historique],
    ];
    expect(main(argv(file))).toContain('instantané ajouté');
    const written = fs.readFileSync(file, 'utf8');
    expect(main(argv(file))).toContain('déjà présent');
    expect(fs.readFileSync(file, 'utf8')).toBe(written);
    expect(fs.readFileSync(source, 'utf8')).toBe(SAMPLES);
    expect(fs.readdirSync(dir).sort()).toEqual([
      'historique.json',
      'liens.csv',
    ]);
    expect(() => main(argv(path.join(__dirname, 'h.json')))).toThrow(/public/);
    expect(() => main(argv('https://exemple.test/h.json'))).toThrow(/réseau/);
    fs.rmSync(dir, { recursive: true });
  });
});
