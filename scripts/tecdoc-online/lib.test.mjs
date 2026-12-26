// node --test scripts/tecdoc-online/lib.test.mjs (donnees fictives, aucun acces a TecDoc)
import assert from 'node:assert/strict';
import test from 'node:test';
import { champsPortant, controlePuissance, ecrireCsv, estProfilParDefaut, etatDepuisJournal, extraireMotorisations, forme,
  gabaritUrl, ligneLue, ligneNonLue, lireCsv, lireDate, resteALire } from './lib.mjs';

const attendu = { ktypnr: '900001', type_id: '70001', puissance_ch: '98', puissance_kw: '72', type_display: '1' };

test('CSV : aller-retour avec BOM, guillemets, point-virgule et CRLF', () => {
  const t = ecrireCsv(['a', 'b'], [{ a: 'x;y', b: 'dit "oui"' }, { a: '', b: 'z' }]);
  assert.deepEqual(lireCsv(t), [{ a: 'x;y', b: 'dit "oui"' }, { a: '', b: 'z' }]);
});

test('dates : formats connus, sinon null et jamais une annee devinee', () => {
  assert.deepEqual(lireDate('2002-11'), { annee: 2002, mois: 11 });
  assert.deepEqual(lireDate(200211), { annee: 2002, mois: 11 });
  assert.deepEqual(lireDate('2002-11-01'), { annee: 2002, mois: 11 });
  assert.deepEqual(lireDate('11/2002'), { annee: 2002, mois: 11 });
  assert.deepEqual(lireDate('2002'), { annee: 2002, mois: null });
  for (const v of [null, undefined, '', 0, '200213', 'env. 2002', '1802-01']) assert.equal(lireDate(v), null);
});

test('extraction : fiche imbriquee, moteur ecarte, fiche datee preferee a une reference nue', () => {
  const json = { data: { refs: [{ linkageTargetId: 900001 }], array: [
    { linkageTargetId: 900001, linkageTargetType: 'V', description: '1.4 16V', beginYearMonth: '2002-11', endYearMonth: '2008-02', horsePowerFrom: 98 },
    { linkageTargetId: 900002, linkageTargetType: 'M', beginYearMonth: '1999-01' }] } };
  const r = extraireMotorisations(json);
  assert.equal(r.length, 1);
  assert.deepEqual(r[0].debut, { annee: 2002, mois: 11 });
  assert.equal(ligneLue(attendu, r[0], 't').statut, 'lu');
});

test('extraction : noms de champs forces', () => {
  const [m] = extraireMotorisations({ veh: { numero: 900001, de: '2001-03', a: null } }, { id: 'numero', debut: 'de', fin: 'a' });
  assert.equal(m.debut.annee, 2001);
  assert.equal(ligneLue(attendu, m, 't').annee_fin_tecdoc, '');
});

test('date de debut absente ou date de fin illisible : lu_sans_date', () => {
  const [a] = extraireMotorisations({ carId: 900001 });
  assert.equal(ligneLue(attendu, a, 't').statut, 'lu_sans_date');
  const [b] = extraireMotorisations({ carId: 900001, beginYearMonth: '2001-01', endYearMonth: '??' });
  assert.equal(ligneLue(attendu, b, 't').statut, 'lu_sans_date');
});

test('puissance : concorde, ne concorde pas, inconnue', () => {
  assert.equal(controlePuissance(attendu, { ch_tecdoc: '99', kw_tecdoc: '' }), 'oui');
  assert.equal(controlePuissance(attendu, { ch_tecdoc: '150', kw_tecdoc: '110' }), 'non');
  assert.equal(controlePuissance(attendu, { ch_tecdoc: '', kw_tecdoc: '' }), 'inconnu');
});

test('reprise : ligne coupee ignoree, un echec n efface pas une lecture', () => {
  const lu = JSON.stringify({ ktypnr: '1', statut: 'lu' });
  const ko = JSON.stringify(ligneNonLue({ ktypnr: '1' }, 'x', 't'));
  const etat = etatDepuisJournal([lu, ko, JSON.stringify({ ktypnr: '2', statut: 'non_lu' }), '{"ktypnr":"3","sta'].join('\n'));
  assert.equal(etat.get('1').statut, 'lu');
  const p = ['1', '2', '3'].map((k) => ({ ktypnr: k, type_display: k === '3' ? '0' : '1' }));
  assert.deepEqual(resteALire(p, etat).map((x) => x.ktypnr), ['3']);
  assert.deepEqual(resteALire(p, etat, { reprendreNonLus: true }).map((x) => x.ktypnr), ['2', '3']);
  assert.deepEqual(resteALire(p, etat, { affichees: true, reprendreNonLus: true }).map((x) => x.ktypnr), ['2']);
});

test('adresse type : nombre isole et unique, refusee si elle porte un jeton', () => {
  assert.equal(gabaritUrl('https://h/v/900001/x', '900001'), 'https://h/v/{ktypnr}/x');
  assert.equal(gabaritUrl('https://h/v/19000012', '900001'), null);
  assert.equal(gabaritUrl('https://h/v/900001?token=abc', '900001'), null);
});

test('profil Chrome par defaut reconnu, dossier dedie accepte', () => {
  const local = ['C:', 'Users', 'x', 'AppData', 'Local'].join('\\');
  assert.equal(estProfilParDefaut(local + '\\Google\\Chrome\\User Data'), true);
  assert.equal(estProfilParDefaut(local + '\\Google\\Chrome\\User Data\\Profile 2'), true);
  assert.equal(estProfilParDefaut(local + '\\AutoMecanik\\tecdoc-chrome'), false);
});

test('releve d essai : des noms et des types, aucune valeur', () => {
  const json = { a: [{ n: 900001, s: 'secret' }] };
  assert.deepEqual(forme(json), { a: [{ n: 'number', s: 'string' }] });
  assert.deepEqual([...champsPortant(json, new Set(['900001']))], ['a[].n']);
});
