#!/usr/bin/env node
// Lecture des annees de motorisation sur TecDoc en ligne, depuis le PC Windows de l'owner.
// Mode d'emploi : README.md du meme dossier. Messages en ASCII : console Windows PowerShell 5.1.
// Ne lit, n'affiche et n'enregistre ni mot de passe, ni cookie, ni en-tete de requete.
import { appendFileSync, existsSync, mkdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join, resolve } from 'node:path';
import { createInterface } from 'node:readline';
import { parseArgs } from 'node:util';
import { champsPortant, ecrireCsv, estProfilParDefaut, etatDepuisJournal, extraireMotorisations, forme, gabaritUrl,
  ligneLue, ligneNonLue, lireCsv, resteALire } from './lib.mjs';

const ENTETE = ['marque', 'modele', 'modele_id', 'type_id', 'ktypnr', 'nom', 'puissance_ch', 'puissance_kw', 'carburant',
  'mois_debut_base', 'annee_debut_base', 'mois_fin_base', 'annee_fin_base', 'type_display', 'statut', 'motif',
  'mois_debut_tecdoc', 'annee_debut_tecdoc', 'mois_fin_tecdoc', 'annee_fin_tecdoc', 'marque_tecdoc', 'modele_tecdoc',
  'nom_tecdoc', 'ch_tecdoc', 'kw_tecdoc', 'puissance_concorde', 'type_cible', 'brut_debut', 'brut_fin', 'lu_le'];

const { values: o, positionals } = parseArgs({
  allowPositionals: true,
  options: {
    perimetre: { type: 'string', default: 'perimetre-motorisations.csv' },
    sortie: { type: 'string', default: 'resultats' },
    profil: { type: 'string', default: join(process.env.LOCALAPPDATA || homedir(), 'AutoMecanik', 'tecdoc-chrome') },
    base: { type: 'string', default: 'https://web.tecalliance.net/tecdoc/fr/home' },
    max: { type: 'string', default: '150' },
    'delai-min': { type: 'string', default: '6' },
    'delai-max': { type: 'string', default: '14' },
    'attente-max': { type: 'string', default: '25' },
    affichees: { type: 'boolean', default: false },
    'reprendre-non-lus': { type: 'boolean', default: false },
    guide: { type: 'boolean', default: false },
    'cle-id': { type: 'string' }, 'cle-debut': { type: 'string' }, 'cle-fin': { type: 'string' },
  },
});
const mode = positionals[0];
const arret = (m) => { console.error('ARRET : ' + m); process.exit(1); };
if (!['essai', 'lecture', 'bilan'].includes(mode)) arret('premier mot attendu : essai, lecture ou bilan.');
const nombre = (n, min) => { const v = Number(o[n]); if (!Number.isFinite(v) || v < min) arret('--' + n + ' : nombre >= ' + min + ' attendu.'); return v; };
const ESSAI_LOCAL = new URL(o.base).hostname === '127.0.0.1'; // site factice des tests, jamais TecDoc
const plancher = ESSAI_LOCAL ? 0 : 5;
const max = nombre('max', 1);
const dMin = nombre('delai-min', plancher);
const dMax = nombre('delai-max', dMin);
const attenteMax = nombre('attente-max', 1);

if (!existsSync(o.perimetre)) arret('fichier introuvable : ' + resolve(o.perimetre));
const perimetre = lireCsv(readFileSync(o.perimetre, 'utf8'));
if (!perimetre.length || !perimetre[0].ktypnr) arret('le CSV du perimetre doit avoir une colonne ktypnr.');
const parKtyp = new Map(perimetre.map((p) => [p.ktypnr, p]));
mkdirSync(o.sortie, { recursive: true });
const JOURNAL = join(o.sortie, 'lectures.jsonl');
const RESULTAT = join(o.sortie, 'annees-tecdoc.csv');
const ESSAI = join(o.sortie, 'essai.json');
const etat = existsSync(JOURNAL) ? etatDepuisJournal(readFileSync(JOURNAL, 'utf8')) : new Map();
const cles = { id: o['cle-id'], debut: o['cle-debut'], fin: o['cle-fin'] };
const maintenant = () => new Date().toISOString();

function exporter() {
  const lignes = perimetre.filter((p) => etat.has(p.ktypnr)).map((p) => etat.get(p.ktypnr));
  try {
    writeFileSync(RESULTAT + '.tmp', ecrireCsv(ENTETE, lignes));
    renameSync(RESULTAT + '.tmp', RESULTAT);
  } catch (e) {
    console.log('CSV non mis a jour (' + e.code + ') : fermez-le dans Excel. Les lectures restent dans lectures.jsonl.');
  }
}
function noter(ligne) {
  const deja = etat.get(ligne.ktypnr);
  if (deja && deja.statut === 'lu') return false;
  if (deja && deja.statut === ligne.statut && ligne.statut !== 'lu' && !o['reprendre-non-lus']) return false;
  appendFileSync(JOURNAL, JSON.stringify(ligne) + '\n');
  etat.set(ligne.ktypnr, ligne);
  return true;
}
function bilan() {
  const n = { lu: 0, lu_sans_date: 0, non_lu: 0 };
  for (const p of perimetre) { const e = etat.get(p.ktypnr); if (e) n[e.statut]++; }
  const reste = perimetre.length - n.lu - n.lu_sans_date - n.non_lu;
  console.log('Perimetre ' + perimetre.length + ' | lues ' + n.lu + ' | sans date lisible ' + n.lu_sans_date +
    ' | non lues ' + n.non_lu + ' | pas encore tentees ' + reste);
}
if (mode === 'bilan') { exporter(); bilan(); process.exit(0); }

if (estProfilParDefaut(resolve(o.profil))) {
  arret('Chrome (version 136 et suivantes) refuse d etre pilote sur son dossier de profils habituel. ' +
    'Gardez le dossier dedie propose par defaut et connectez-vous a TecDoc une fois dans la fenetre ouverte.');
}
let gabarit = null;
if (mode === 'lecture' && !o.guide && existsSync(ESSAI)) gabarit = JSON.parse(readFileSync(ESSAI, 'utf8')).gabarit_url || null;
if (gabarit && new URL(gabarit).origin !== new URL(o.base).origin) arret('l adresse relevee pendant l essai n est pas sur TecDoc.');

const { chromium } = await import('playwright-core').catch(() => arret('playwright-core absent : refaire l etape 2 du mode d emploi.'));
mkdirSync(o.profil, { recursive: true });
const contexte = await chromium.launchPersistentContext(resolve(o.profil), {
  channel: 'chrome', headless: ESSAI_LOCAL, viewport: null, handleSIGINT: false,
}).catch((e) => arret('Chrome ne s ouvre pas. Fermez la fenetre TecDoc deja ouverte par cet outil. ' + String(e.message).split('\n')[0]));

let fini = false;
let refus = null;
const fermer = async () => { if (fini) return; fini = true; await contexte.close().catch(() => {}); };
process.on('SIGINT', async () => { console.log('\nArret demande. Relancez la meme commande pour reprendre.'); await fermer(); exporter(); bilan(); process.exit(0); });
contexte.on('close', () => { fini = true; });

const hoteBase = new URL(o.base).hostname;
const estTecDoc = (u) => { try { const x = new URL(u); return ESSAI_LOCAL ? x.hostname === hoteBase : x.hostname.endsWith('.tecalliance.net'); } catch { return false; } };
const estConnexion = (u) => { const x = new URL(u); return /(^|[./_-])(login|signin|auth|oauth2?|sso|okta|password|token)([./_-]|$)/i.test(x.hostname + x.pathname); };
const releve = { formes: {}, champs_portant_un_ktypnr: [], gabarit_url: null, motorisations_vues: 0, du_perimetre: 0 };
const vus = new Set();

async function surReponse(rep) {
  const url = rep.url();
  if (!estTecDoc(url) || estConnexion(url)) return;
  if (rep.status() === 429 || rep.status() === 403) { refus = 'TecDoc a repondu ' + rep.status() + ' sur ' + new URL(url).pathname; return; }
  if (!/json/i.test(rep.headers()['content-type'] || '')) return;
  let json;
  try { json = await rep.json(); } catch { return; }
  const motorisations = extraireMotorisations(json, cles);
  if (mode === 'essai') {
    const champs = [...champsPortant(json, new Set(parKtyp.keys()))];
    if (motorisations.length || champs.length) {
      releve.formes[new URL(url).pathname] = forme(json);
      releve.champs_portant_un_ktypnr = [...new Set([...releve.champs_portant_un_ktypnr, ...champs])];
    }
  }
  for (const m of motorisations) {
    vus.add(m.ktypnr);
    const attendu = parKtyp.get(m.ktypnr);
    if (!attendu) continue;
    const ligne = ligneLue(attendu, m, maintenant());
    if (noter(ligne)) {
      console.log('  ' + [attendu.marque, attendu.modele, attendu.nom, 'KTYPNR ' + m.ktypnr, ligne.statut,
        (ligne.annee_debut_tecdoc || '?') + '-' + (ligne.annee_fin_tecdoc || '')].join(' | '));
    }
  }
}
contexte.on('response', (r) => { surReponse(r).catch((e) => console.log('Reponse ignoree : ' + e.message)); });

const page = contexte.pages()[0] || await contexte.newPage();
await page.goto(o.base, { waitUntil: 'domcontentloaded', timeout: 60000 }).catch((e) => console.log('Page d accueil lente : ' + e.message.split('\n')[0]));

const clavier = createInterface({ input: process.stdin });
const lignesClavier = [];
clavier.on('line', (l) => lignesClavier.push(l));
const pause = (ms) => new Promise((r) => setTimeout(r, ms));
const hasard = (a, b) => (a + Math.random() * (b - a)) * 1000;

if (mode === 'essai') {
  console.log('1. Connectez-vous a TecDoc dans la fenetre ouverte (le mot de passe n est ni lu ni enregistre).');
  console.log('2. Ouvrez a la main une motorisation de ce modele : ' + perimetre[0].marque + ' ' + perimetre[0].modele + '.');
  console.log('3. Quand elle est affichee, revenez ici, tapez fin puis Entree.');
  while (!fini && !lignesClavier.some((l) => l.trim().toLowerCase() === 'fin')) {
    for (const p of fini ? [] : contexte.pages()) {
      for (const k of vus) if (!releve.gabarit_url && parKtyp.has(k) && estTecDoc(p.url())) releve.gabarit_url = gabaritUrl(p.url(), k);
    }
    await pause(500);
  }
  releve.motorisations_vues = vus.size;
  releve.du_perimetre = [...vus].filter((k) => parKtyp.has(k)).length;
  writeFileSync(ESSAI, JSON.stringify(releve, null, 2));
  console.log('Motorisations reconnues : ' + releve.motorisations_vues + ', dont ' + releve.du_perimetre + ' du perimetre.');
  console.log(releve.gabarit_url ? 'Lecture automatique possible.' : 'Adresse type non trouvee : la lecture sera guidee (vous ouvrez les modeles).');
  if (!releve.du_perimetre) console.log('Rien de reconnu : ne lancez pas la lecture, renvoyez essai.json.');
} else {
  const filtre = { affichees: o.affichees, reprendreNonLus: o['reprendre-non-lus'] };
  const aLire = resteALire(perimetre, etat, filtre);
  console.log(aLire.length + ' motorisations a lire.');
  if (gabarit) {
    let pages = 0;
    let echecs = 0;
    for (const p of aLire) {
      if (fini || refus || pages >= max) break;
      if (etat.get(p.ktypnr)?.statut === 'lu') continue; // deja obtenue par la page d'une autre motorisation
      pages++;
      let motif = '';
      vus.clear();
      try { await page.goto(gabarit.replace('{ktypnr}', p.ktypnr), { waitUntil: 'domcontentloaded', timeout: 60000 }); }
      catch (e) { motif = 'page non chargee : ' + String(e.message).split('\n')[0]; }
      if (fini) break;
      if (!estTecDoc(page.url()) || estConnexion(page.url())) { refus = 'TecDoc demande une connexion : relancez "essai", connectez-vous, puis reprenez'; break; }
      const limite = Date.now() + attenteMax * 1000;
      while (!fini && !refus && !vus.has(p.ktypnr) && !motif && Date.now() < limite) await pause(250);
      if (fini || refus) break;
      if (vus.has(p.ktypnr)) echecs = 0;
      else { echecs++; noter(ligneNonLue(p, motif || 'page ouverte, motorisation non trouvee dans les reponses', maintenant())); }
      exporter();
      if (echecs >= 5) { refus = '5 pages de suite sans lecture : la page a peut-etre change, renvoyez essai.json et annees-tecdoc.csv'; break; }
      await pause(hasard(dMin, dMax));
      if (pages % 40 === 0 && !ESSAI_LOCAL) { console.log('Pause de quelques minutes.'); await pause(hasard(120, 300)); }
    }
    if (!refus && pages >= max) console.log('Limite de ' + max + ' pages atteinte pour cette session.');
  } else {
    console.log('Lecture guidee : ouvrez les modeles demandes, l outil note les annees affichees.');
    console.log('Entree = passer au modele suivant. Ctrl+C = arreter, la reprise est possible.');
    const modeles = [...new Set(aLire.map((p) => p.modele_id))];
    for (const id of modeles) {
      const du = aLire.filter((p) => p.modele_id === id);
      const manque = () => du.filter((p) => !['lu', 'lu_sans_date'].includes(etat.get(p.ktypnr)?.statut));
      if (fini || refus) break;
      if (!manque().length) continue;
      console.log('\nOuvrez : ' + du[0].marque + ' ' + du[0].modele + ' (' + manque().length + ' motorisations)');
      lignesClavier.length = 0;
      while (!fini && !refus && manque().length && !lignesClavier.length) await pause(500);
      if (!fini && !refus) for (const p of manque()) noter(ligneNonLue(p, 'modele passe en lecture guidee', maintenant()));
      exporter();
    }
  }
}
if (refus) console.log('ARRET : ' + refus + '.');
clavier.close();
await fermer();
exporter();
bilan();
process.exit(refus ? 1 : 0);
