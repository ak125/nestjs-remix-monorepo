// Logique pure de la lecture des annees de motorisation sur TecDoc en ligne.
// Aucune entree/sortie ici : tout est testable sans navigateur ni compte.

const CLES_ID = ['linkagetargetid', 'carid', 'ktypnr', 'ktypno', 'ktyp'];
const CLES_DEBUT = ['beginyearmonth', 'yearofconstrfrom', 'constructionfrom'];
const CLES_FIN = ['endyearmonth', 'yearofconstrto', 'constructionto'];
const CLES_TYPE = ['linkagetargettype', 'linkagetargetsubtype', 'cartype'];
const CLES_NOM = ['description', 'typename', 'cartypename', 'fulldescription'];
const CLES_MODELE = ['vehiclemodelseriesname', 'modelname', 'modeldesc'];
const CLES_MARQUE = ['mfrname', 'manuname', 'manufacturername'];
const CLES_CH = ['horsepowerfrom', 'powerhpfrom', 'powerhp'];
const CLES_KW = ['kilowattsfrom', 'powerkwfrom', 'powerkw'];
// Moteurs, poids lourds, essieux : leurs numeros peuvent etre egaux a un KTYPNR sans etre la meme cible.
const TYPES_EXCLUS = new Set(['M', 'O', 'C', 'T', 'A', 'K']);

export function lireCsv(texte) {
  const s = texte.replace(/^﻿/, '');
  const lignes = [];
  let champ = '';
  let ligne = [];
  let cite = false;
  for (let i = 0; i < s.length; i++) {
    const c = s[i];
    if (cite) {
      if (c === '"' && s[i + 1] === '"') { champ += '"'; i++; }
      else if (c === '"') cite = false;
      else champ += c;
    } else if (c === '"') cite = true;
    else if (c === ';') { ligne.push(champ); champ = ''; }
    else if (c === '\n') { ligne.push(champ.replace(/\r$/, '')); lignes.push(ligne); ligne = []; champ = ''; }
    else champ += c;
  }
  if (champ !== '' || ligne.length) { ligne.push(champ); lignes.push(ligne); }
  const [entete, ...reste] = lignes;
  return reste.filter((l) => l.some((v) => v !== ''))
    .map((l) => Object.fromEntries(entete.map((h, i) => [h, l[i] ?? ''])));
}

export function ecrireCsv(entete, objets) {
  const q = (v) => {
    const t = v === null || v === undefined ? '' : String(v);
    return /[;"\r\n]/.test(t) ? '"' + t.replace(/"/g, '""') + '"' : t;
  };
  const lignes = [entete.join(';'), ...objets.map((o) => entete.map((h) => q(o[h])).join(';'))];
  return '﻿' + lignes.join('\r\n') + '\r\n';
}

/** '2002-11', '200211', 200211, '2002-11-01', '11/2002', '2002' -> {annee, mois} ; sinon null. */
export function lireDate(v) {
  if (v === null || v === undefined || v === '' || v === 0 || v === '0') return null;
  const t = String(v).trim();
  let m = t.match(/^(\d{4})-(\d{2})(?:-\d{2}.*)?$/) || t.match(/^(\d{4})(\d{2})$/);
  let a; let mo;
  if (m) { a = +m[1]; mo = +m[2]; }
  else if ((m = t.match(/^(\d{1,2})[./](\d{4})$/))) { a = +m[2]; mo = +m[1]; }
  else if ((m = t.match(/^(\d{4})$/))) { a = +m[1]; mo = null; }
  else return null;
  if (a < 1900 || a > 2100 || (mo !== null && (mo < 1 || mo > 12))) return null;
  return { annee: a, mois: mo };
}

function prendre(index, cles) {
  for (const c of cles) {
    const v = index.get(c);
    if (v !== undefined && v !== null && typeof v !== 'object' && v !== '') return v;
  }
  return undefined;
}

/**
 * Motorisations presentes dans une reponse JSON. cles = {id, debut, fin} force un nom de champ
 * releve pendant l'essai. Une date absente ou illisible reste vide : jamais devinee.
 */
export function extraireMotorisations(json, cles = {}) {
  const ids = cles.id ? [cles.id.toLowerCase()] : CLES_ID;
  const debuts = cles.debut ? [cles.debut.toLowerCase()] : CLES_DEBUT;
  const fins = cles.fin ? [cles.fin.toLowerCase()] : CLES_FIN;
  const trouvees = new Map();
  const visiter = (n) => {
    if (n === null || typeof n !== 'object') return;
    if (Array.isArray(n)) { n.forEach(visiter); return; }
    const index = new Map(Object.entries(n).map(([k, v]) => [k.toLowerCase(), v]));
    const id = prendre(index, ids);
    const type = String(prendre(index, CLES_TYPE) ?? '');
    if (id !== undefined && /^\d+$/.test(String(id)) && !TYPES_EXCLUS.has(type.toUpperCase())) {
      const brutDebut = prendre(index, debuts);
      const brutFin = prendre(index, fins);
      const debut = lireDate(brutDebut);
      const fin = lireDate(brutFin);
      const m = {
        ktypnr: String(id),
        type_cible: type,
        marque_tecdoc: String(prendre(index, CLES_MARQUE) ?? ''),
        modele_tecdoc: String(prendre(index, CLES_MODELE) ?? ''),
        nom_tecdoc: String(prendre(index, CLES_NOM) ?? ''),
        ch_tecdoc: String(prendre(index, CLES_CH) ?? ''),
        kw_tecdoc: String(prendre(index, CLES_KW) ?? ''),
        debut, fin,
        brut_debut: brutDebut === undefined ? '' : String(brutDebut),
        brut_fin: brutFin === undefined ? '' : String(brutFin),
      };
      const deja = trouvees.get(m.ktypnr);
      // Une fiche avec date de debut l'emporte sur une simple reference au meme numero.
      if (!deja || (!deja.debut && m.debut)) trouvees.set(m.ktypnr, m);
    }
    Object.values(n).forEach(visiter);
  };
  visiter(json);
  return [...trouvees.values()];
}

/** Compare la puissance de la base a celle de TecDoc : garde contre une collision de numeros. */
export function controlePuissance(attendu, m) {
  const paires = [[attendu.puissance_ch, m.ch_tecdoc], [attendu.puissance_kw, m.kw_tecdoc]]
    .filter(([a, b]) => Number(a) > 0 && Number(b) > 0);
  if (!paires.length) return 'inconnu';
  return paires.some(([a, b]) => Math.abs(Number(a) - Number(b)) <= 2) ? 'oui' : 'non';
}

export function ligneLue(attendu, m, quand) {
  const base = { ...attendu, lu_le: quand, type_cible: m.type_cible, marque_tecdoc: m.marque_tecdoc,
    modele_tecdoc: m.modele_tecdoc, nom_tecdoc: m.nom_tecdoc, ch_tecdoc: m.ch_tecdoc, kw_tecdoc: m.kw_tecdoc,
    puissance_concorde: controlePuissance(attendu, m), brut_debut: m.brut_debut, brut_fin: m.brut_fin };
  if (!m.debut) return { ...base, statut: 'lu_sans_date', motif: 'date de debut absente ou illisible' };
  const finIllisible = m.brut_fin !== '' && m.brut_fin !== '0' && !m.fin;
  return { ...base, statut: finIllisible ? 'lu_sans_date' : 'lu',
    motif: finIllisible ? 'date de fin illisible' : '',
    mois_debut_tecdoc: m.debut.mois ?? '', annee_debut_tecdoc: m.debut.annee,
    mois_fin_tecdoc: m.fin?.mois ?? '', annee_fin_tecdoc: m.fin?.annee ?? '' };
}

/** "non_lu" ne veut jamais dire "absente de TecDoc" : ce classement se fait ensuite, sur preuve. */
export function ligneNonLue(attendu, motif, quand) {
  return { ...attendu, statut: 'non_lu', motif, lu_le: quand };
}

/** Derniere ligne par KTYPNR, sans qu'un echec n'efface une lecture reussie. */
export function etatDepuisJournal(texte) {
  const etat = new Map();
  for (const l of texte.split('\n')) {
    if (!l.trim()) continue;
    let o;
    try { o = JSON.parse(l); } catch { continue; } // derniere ligne coupee par un arret brutal
    const deja = etat.get(o.ktypnr);
    if (deja && deja.statut === 'lu' && o.statut !== 'lu') continue;
    etat.set(o.ktypnr, o);
  }
  return etat;
}

export function resteALire(perimetre, etat, { affichees = false, reprendreNonLus = false } = {}) {
  return perimetre.filter((p) => {
    if (affichees && p.type_display !== '1') return false;
    const e = etat.get(p.ktypnr);
    return !e || (reprendreNonLus && e.statut !== 'lu');
  });
}

/** Adresse type deduite d'une page de motorisation : le KTYPNR y figure comme nombre entier isole. */
export function gabaritUrl(url, ktypnr) {
  if (/[?&#;/](access_?token|token|session|sid|code|key|apikey)=/i.test(url)) return null;
  const re = new RegExp('(?<!\\d)' + ktypnr + '(?!\\d)', 'g');
  if ((url.match(re) || []).length !== 1) return null;
  return url.replace(re, '{ktypnr}');
}

/** Le dossier par defaut de Chrome est refuse par Chrome lui-meme depuis la version 136. */
export function estProfilParDefaut(dossier) {
  return /[\\/](Google[\\/]Chrome( Beta| Dev| SxS)?[\\/]User Data|google-chrome|Microsoft[\\/]Edge[\\/]User Data)([\\/]|$)/i
    .test(dossier);
}

/** Forme d'une reponse : noms de champs et types, sans aucune valeur. */
export function forme(v, niveau = 0) {
  if (v === null) return 'null';
  if (Array.isArray(v)) return v.length ? [forme(v[0], niveau + 1)] : [];
  if (typeof v !== 'object') return typeof v;
  if (niveau > 6) return 'objet';
  return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, forme(x, niveau + 1)]));
}

/** Cherche les KTYPNR attendus sous n'importe quel champ : sert a l'essai si les noms ont change. */
export function champsPortant(json, attendus, chemin = '', sortie = new Set()) {
  if (json === null || typeof json !== 'object') return sortie;
  for (const [k, v] of Object.entries(json)) {
    const c = Array.isArray(json) ? chemin + '[]' : (chemin ? chemin + '.' : '') + k;
    if (v !== null && typeof v === 'object') champsPortant(v, attendus, c, sortie);
    else if (attendus.has(String(v))) sortie.add(c);
  }
  return sortie;
}
