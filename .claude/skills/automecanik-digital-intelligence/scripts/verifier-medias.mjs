import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { isDeepStrictEqual } from "node:util";

// Relecture privée du dossier existant. Aucune écriture ou approbation.
const text = (value) => typeof value === "string" && value.trim().length > 0;
const norm = (value) =>
  value
    .normalize("NFKC")
    .toLowerCase()
    .replace(/[\p{P}\s]+/gu, " ")
    .trim();
const need = (d) => [d.pg_id, norm(d.intention), norm(d.application)];
const usage = (d) => JSON.stringify([...need(d), d.role, norm(d.section)]);
const sha = (value) =>
  typeof value === "string" && /^[0-9a-f]{64}$/.test(value);

// Champs de references/medias.md §7. Une valeur hors liste vaut un
// champ manquant : « générée » mal écrit ne doit pas passer pour une photo.
const sansAccent = (value) =>
  text(value) ? norm(value.normalize("NFD").replace(/\p{M}/gu, "")) : "";
const TYPES = [
  "piece",
  "contenu livre",
  "demontage",
  "remontage",
  "panne",
  "usure",
  "diagnostic",
  "erreur a eviter",
  "voyant",
  "intervalle",
];
// Un geste ou un défaut ne se refait qu'à partir d'une vraie photo, relue par le 11.
const DEPUIS_UNE_PHOTO = [
  "demontage",
  "remontage",
  "panne",
  "usure",
  "diagnostic",
  "erreur a eviter",
];
// Une image fabriquée classée « pièce » montre une pièce neuve, seule : le relecteur le confirme
// (neuveSansGeste). Les mots ci-dessous rattrapent une contradiction ; ils ne lisent pas l'image.
const DEFAUT =
  /\b(us(ures?|e+s?)|abim\w*|ecaill\w*|endommag\w*|deform\w*|dechir\w*|craquel\w*|fissur\w*|fel(e+s?|ure\w*)|cass(e+s?|ure\w*)|ray(e+s?|ure\w*)|voile+s?|corro\w*|rouill\w*|fuites?|defauts?|brul(e+s?|ure\w*)|absente?s?|manquante?s?|mains?|doigts?|repouss\w*)\b/;
// « sans usure » ou « aucune fissure » décrit une pièce neuve.
// Le frein à main est une pièce, pas une main.
const FREIN_A_MAIN = /\bfreins? a main\b/g;
const NIE = /\b(sans|aucune?|ni)\s+(\w+)/g;
const montreUnDefaut = (d) =>
  [d.alt, d.legende, d.detail, d.description].some((v) =>
    DEFAUT.test(
      sansAccent(v)
        .replace(FREIN_A_MAIN, "frein")
        .replace(NIE, (tout, _, mot) => (DEFAUT.test(mot) ? "" : tout)),
    ),
  );
const PROVENANCES = ["catalogue", "prise", "libre", "schema", "generee"];

// §7 : une licence libre, sauf CC BY-SA.
const partageIdentique = (d) =>
  text(d.licence) &&
  /\bby( nc)? sa\b|share ?alike|partage.*identique|m[eê]mes conditions/.test(
    norm(d.licence),
  );

// Un nom, pas une case en attente.
const nomme = (v) =>
  text(v) &&
  /\p{L}/u.test(v) &&
  !/inconnu|anonyme|en attente|^(aucune?|neant|n ?a|nc|nd)$|\b(non|pas|sans) (renseigne|precise|indique|communique|trouve|connu|cite|credit|auteur|nom|verifie|confirme|defini)|\ba (completer|verifier|voir|confirmer|preciser|renseigner|definir|trouver)/.test(
    sansAccent(v),
  );
// Pour une licence seulement, la version peut manquer : il doit rester son nom.
const licenceNommee = (v) =>
  text(v) &&
  !/\b(tous droits reserves|all rights reserved)\b/.test(sansAccent(v)) &&
  nomme(
    sansAccent(v)
      .replace(/\bversion( n est)? (inconnue|(non|pas|a) \w+)/g, "")
      .replace(/\b(licence|license|version|libre)\b/g, "")
      .trim(),
  );
const creditLibre = (d) =>
  nomme(d.auteur) && licenceNommee(d.licence) && !partageIdentique(d);
// Une image de Marwane n'a pas besoin de licence ; une photo libre, si.
const droitsEtablis = (d) =>
  d.droits === "verifies" &&
  (sansAccent(d.provenance) === "libre" || d.licence !== undefined
    ? creditLibre(d)
    : d.auteur === undefined || nomme(d.auteur));

// Photo de départ : valeurs exactes, car « à nous, non vérifié » ou « pas CC0 » ne prouvent rien.
const departPermis = (d) => {
  const droits = String(d.droitsDepart ?? "").trim();
  return (
    /^à nous$/iu.test(droits) ||
    (/^(cc0( 1\.0)?|domaine public|cc by \d\.\d)$/i.test(droits) &&
      text(d.creditDepart) &&
      (!/^cc by /i.test(droits) || nomme(d.creditDepart)))
  );
};
const sansDepart = (d) => sansAccent(d.photoDepart) === "aucune";
// Une scène peut omettre la déclaration. Un bloc généré doit être explicite.
function departValide(d, { facultatif = false } = {}) {
  if (sansDepart(d) || (facultatif && d.photoDepart === undefined))
    return (
      d.empreinteDepart === undefined &&
      d.droitsDepart === undefined &&
      d.creditDepart === undefined
    );
  return (
    text(d.photoDepart) &&
    source(d) &&
    sha(d.empreinteDepart) &&
    departPermis(d)
  );
}
// Une adresse ou un fichier image, jamais la photo d'un article vendu (rack-images).
const source = (d) => {
  const v = String(d.photoDepart ?? "").trim();
  if (/rack-images/i.test(v)) return null;
  return (
    page(v) ??
    (/^[\p{L}\d _.:\\/()-]+\.(jpe?g|png|webp|avif|tiff?|heic|psd)$/iu.test(v)
      ? v
      : null)
  );
};

const MOIS = [
  "janvier",
  "fevrier",
  "mars",
  "avril",
  "mai",
  "juin",
  "juillet",
  "aout",
  "septembre",
  "octobre",
  "novembre",
  "decembre",
];
// Une date qui existe : ni 31 février, ni mois inventé.
const dateCivile = (value) => {
  const [j, m, a] = value.includes("-")
    ? value.split("-").reverse().map(Number)
    : value
        .split(" ")
        .map((v, i) => (i === 1 ? MOIS.indexOf(sansAccent(v)) + 1 : Number(v)));
  const d = new Date(Date.UTC(a, m - 1, j));
  return d.getUTCMonth() === m - 1 && d.getUTCDate() === j;
};
// « conforme, qui, date, source 8 signes, rendu 8 signes » : l'avis porte sur ces deux fichiers, et
// tombe si l'un change. Il dit que l'avis est écrit, pas que l'image est juste.
const relu11 = (d) => {
  const m =
    /^conforme, (.+), (\d{1,2} \p{L}+ \d{4}|\d{4}-\d\d-\d\d), source ([0-9a-f]{8}), rendu ([0-9a-f]{8})$/iu.exec(
      String(d.relecture11 ?? "").trim(),
    );
  return (
    m !== null &&
    /\p{L}/u.test(m[1]) &&
    dateCivile(m[2]) &&
    norm(m[1]) !== norm(String(d.auteur ?? "")) &&
    sha(d.empreinteDepart) &&
    sha(d.fichier) &&
    d.empreinteDepart.startsWith(m[3]) &&
    d.fichier.startsWith(m[4]) &&
    text(d.ecartsDepart)
  );
};

// Deux nombres : écrite en texte, « 900 » passerait devant « 1200 ».
const pixels = (value) => Number.isFinite(value) && value > 0;
const nette = (d) =>
  pixels(d.largeur) && pixels(d.affichee) && d.largeur >= d.affichee;
const tailleInconnue = (d) =>
  d.largeur === undefined || d.affichee === undefined;

// Les vidéos étudiées inspirent le plan. Leurs images ne sont jamais des entrées.
function captureVideo(d) {
  if (d.choix === "texte") return false;
  if (text(d.accordCapture)) return true;
  if ((d.momentVideo != null && d.momentVideo !== "") || d.capture === true)
    return true;
  return [
    d.photoDepart,
    d.choix === "image" && d.actif,
    d.choix === "garder" && d.enLigne,
  ].some(estLienVideo);
}

// Une photo posée telle quelle peut aussi être identifiée par photoDepart.
// Pour un rendu, la photo de départ est un parent distinct. L'adresse enLigne
// d'une remplaçante et les simples inspirations ne désignent jamais ce rendu.
function identifiantsImage(d) {
  const image = [
    ...[d.original, d.fichier].filter(sha),
    d.choix === "garder" && page(d.enLigne),
  ].filter(Boolean);
  const depart = [
    source(d),
    // Une déclaration « aucune » ne peut pas masquer une capture connue.
    sha(d.empreinteDepart) && d.empreinteDepart,
  ].filter(Boolean);
  return { image, depart };
}

function memeImage(dossier, critere, captures = null) {
  const connues = new Set(captures);
  const liens = new Map();
  for (const d of dossier) {
    if (d.choix === "texte") continue;
    const { image, depart } = identifiantsImage(d);
    const tous = [...image, ...depart];
    // Un refus ou retrait descend aux dérivés, sans remonter à la vraie
    // photo ni à ses autres rendus. Une capture reste exclue dans les deux sens.
    const cible =
      captures !== null || sansAccent(d.provenance) !== "generee"
        ? tous
        : image;
    if (critere(d)) for (const id of cible) connues.add(id);
    for (const id of tous) {
      if (!liens.has(id)) liens.set(id, []);
      liens.get(id).push(...(depart.includes(id) ? tous : cible));
    }
  }
  // Le Set visite aussi les dérivés ajoutés, quel que soit l'ordre du dossier.
  for (const id of connues) {
    for (const alias of liens.get(id) ?? []) connues.add(alias);
  }
  return (d) => {
    const { image, depart } = identifiantsImage(d);
    return [...image, ...depart].some((id) => connues.has(id));
  };
}

const imageScene = (s) => ({
  fichier: s?.imageCle,
  provenance: "generee",
  photoDepart: s?.photoDepart,
  empreinteDepart: s?.empreinteDepart,
  capture: s?.capture,
  momentVideo: s?.momentVideo,
  accordCapture: s?.accordCapture,
});

function repererCaptures(dossier, etude) {
  const plans = Array.isArray(etude?.plans) ? etude.plans : [];
  const scenes = Array.isArray(etude?.scenes) ? etude.scenes : [];
  const connue = memeImage(
    [...dossier, ...scenes.map(imageScene)],
    captureVideo,
    plans
      .filter((p) => p?.capture)
      .map((p) => (sha(p.visuel) ? p.visuel : page(p.visuel)))
      .filter(Boolean),
  );
  return (d) =>
    d.choix !== "texte" &&
    d.statut !== "refuse" &&
    (captureVideo(d) || connue(d));
}

const repererRefus = (dossier) =>
  memeImage(dossier, (d) => d.statut === "refuse");
const repererRetraits = (dossier) =>
  memeImage(dossier, (d) => d.choix !== "texte" && d.disponible === false);

const videoDansChemin = (hote) =>
  /(^|\.)(vimeo\.com|tiktok\.com|dailymotion\.com|dai\.ly)$/i.test(hote);

function estLienVideo(v) {
  if (!text(v)) return false;
  if (/\.(mp4|mov|webm|mkv|avi)(?:$|[?#])/i.test(v)) return true;
  if (!adresse(v)) return false;
  const hote = new URL(v).hostname;
  return (
    videoDansChemin(hote) ||
    /(^|\.)(youtu\.be|youtube(?:-nocookie)?\.com)$/i.test(hote)
  );
}

function dateReleve(date, maintenant) {
  return (
    text(date) &&
    /^\d{4}-\d\d-\d\d$/.test(date) &&
    Date.parse(date) <= maintenant &&
    new Date(date).toISOString().slice(0, 10) === date
  );
}

// L'inspiration est une observation. Elle ne sert ni de fichier de départ ni de preuve de droits.
function imagesEtudiees(pgId, etude, maintenant) {
  const images = new Set();
  if (
    !Number.isSafeInteger(pgId) ||
    etude?.pg_id !== pgId ||
    !Array.isArray(etude.images)
  )
    return images;
  for (const i of etude.images) {
    if (
      i?.niveau === "vue" &&
      text(i.source) &&
      (adresse(i.source) || sha(i.source)) &&
      !estLienVideo(i.source) &&
      i.capture !== true &&
      i.momentVideo == null &&
      dateReleve(i.date, maintenant) &&
      text(i.observation)
    )
      images.add(i.source);
  }
  return images;
}

function inspirationEtudiee(plan, vues, images) {
  // Les premiers dossiers ne référençaient que des vidéos.
  if (plan.typeInspiration === "image") return images.has(plan.inspiration);
  return (
    (plan.typeInspiration === undefined || plan.typeInspiration === "video") &&
    vues.has(cleVideo(plan.inspiration))
  );
}

// Le minutage reste dans le relevé privé. Un titre ou des sous-titres ne prouvent aucun plan.
function cleVideo(url) {
  if (!text(url) || !adresse(url)) return null;
  const u = new URL(url);
  if (
    /(^|\.)youtube(?:-nocookie)?\.com$/.test(u.hostname) ||
    u.hostname === "youtu.be"
  ) {
    const id =
      u.hostname === "youtu.be"
        ? u.pathname.slice(1)
        : u.searchParams.get("v") ||
          u.pathname.match(/^\/(?:shorts|embed|live)\/([^/]+)/)?.[1];
    return id ? "youtube:" + id : null;
  }
  const chemin = u.origin + u.pathname.replace(/\/$/, "");
  if (videoDansChemin(u.hostname)) return chemin;
  // Certains hébergeurs portent l'identifiant de la vidéo dans la requête.
  for (const nom of [...u.searchParams.keys()]) {
    if (
      /^(?:t|start|end|utm_.*|fbclid|gclid|msclkid|dclid|ttclid|igshid)$/i.test(
        nom,
      )
    )
      u.searchParams.delete(nom);
  }
  u.searchParams.sort();
  return chemin + u.search;
}

export function controlerEtude(pgId, etude, maintenant = Date.now()) {
  const vues = new Map();
  if (
    !Number.isSafeInteger(pgId) ||
    etude?.pg_id !== pgId ||
    !Array.isArray(etude.videos)
  )
    return { vues, manque: "étude vidéo de la gamme (sélection et arrêt)" };
  for (const v of etude.videos) {
    const cle = cleVideo(v?.url);
    if (
      !cle ||
      !["fr", "en"].includes(v.langue) ||
      !["vue entière", "extraits"].includes(v.niveau) ||
      ![v.titre, v.chaine, v.licence, v.observation].every(text) ||
      !Number.isSafeInteger(v.vues) ||
      v.vues < 0 ||
      !text(v.moment) ||
      !/^(?:\d+:)?\d+:[0-5]\d$/.test(v.moment) ||
      !dateReleve(v.date, maintenant)
    )
      continue;
    if (!vues.has(cle)) vues.set(cle, v.langue);
  }
  // Une observation suffit au brief image. La page et le film exigent l'étude complète.
  if (!text(etude.selection) || !text(etude.arret))
    return { vues, manque: "étude vidéo de la gamme (sélection et arrêt)" };
  const langues = new Set(vues.values());
  return {
    vues,
    manque:
      langues.size < 2
        ? "vidéos distinctes visionnées en français et anglais"
        : null,
  };
}

function correspondance(d, etude, vues, images) {
  const visuel = d.choix === "garder" ? d.enLigne : d.fichier;
  return (
    Array.isArray(etude.plans) &&
    etude.plans.some(
      (p) =>
        p?.role === d.role &&
        text(p.section) &&
        norm(p.section) === norm(d.section) &&
        p.visuel === visuel &&
        p.capture === false &&
        inspirationEtudiee(p, vues, images) &&
        [p.passage, p.detail, p.idee].every(text),
    )
  );
}

function manquesBloc(d) {
  if (!["image", "video"].includes(d.choix) || d.statut === "refuse") return [];
  const type = sansAccent(d.type),
    provenance = sansAccent(d.provenance),
    references = Array.isArray(d.referencesReelles) ? d.referencesReelles : [];
  return [
    d.vehiculeVisible !== false && "véhicule",
    !TYPES.includes(type) && "type",
    !PROVENANCES.includes(provenance) && "provenance",
    provenance === "catalogue" && "catalogue",
    !text(d.preuvePiece) && "preuve",
    new Set(references.filter(text).map(norm)).size < 3 && "références",
    !nette(d) && "netteté",
    // §7 : l'image en ligne se garde. La remplacer demande une raison et une comparaison regardée.
    !(
      sansAccent(d.enLigne) === "aucune" ||
      (adresse(d.enLigne) && text(d.remplacement) && text(d.planche))
    ) && "image en ligne",
    provenance === "generee" &&
      (DEPUIS_UNE_PHOTO.includes(type) || montreUnDefaut(d)) &&
      (sansDepart(d) || !relu11(d)) &&
      "geste ou panne sans photo de départ relue par le 11",
    provenance === "generee" &&
      ["piece", "contenu livre"].includes(type) &&
      d.neuveSansGeste !== true &&
      (sansDepart(d) || !relu11(d)) &&
      "pièce neuve, sans défaut ni geste : à confirmer",
    provenance === "generee" && !departValide(d) && "photo de départ",
    provenance === "generee" &&
      (!text(d.description) ||
        /https?:|www\./i.test(d.description) ||
        !text(d.auteur) ||
        d.articleVendu !== false) &&
      "image fabriquée",
    provenance === "generee" &&
      (!text(d.relecteur) ||
        norm(d.relecteur) === norm(String(d.auteur ?? ""))) &&
      "relecteur",
    provenance === "generee" &&
      !/^\P{L}*(visuel généré par ia|avis du 18)/iu.test(
        d.signalementIA ?? "",
      ) &&
      "signalement IA",
    provenance === "libre" && !creditLibre(d) && "licence",
  ].filter(Boolean);
}

function reason(d) {
  if (d.choix === "texte") return "texte";
  if (!["image", "video"].includes(d.choix)) return "format";
  if (d.statut === "refuse") return "refus";
  if (d.statut !== "approuve") return "attente";
  if (d.stale === true) return "périmé";
  if (d.droits !== "verifies") return "droits";
  if (d.lecteur !== true) return "lecteur";
  if (
    !text(d.actif) ||
    !sha(d.original) ||
    !sha(d.fichier) ||
    d.disponible !== true
  )
    return "actif";
  if (!text(d.alt) || !text(d.legende) || !text(d.detail) || !text(d.erreur))
    return "description";
  if (d.annotations !== "interface") return "annotations";
  if (
    d.comparaison &&
    new Set((d.variantes ?? []).filter(text).map(norm)).size < 2
  )
    return "variante";
  if (
    d.localisation &&
    (["generique", "générique", "inconnue"].includes(norm(d.application)) ||
      !text(d.repere) ||
      d.memeMontage !== true)
  )
    return "montage";
  if (
    d.choix === "video" &&
    (!text(d.gainTemporel) ||
      !d.scenes?.length ||
      !d.scenes.every(
        (s) =>
          Number.isFinite(s.duree) &&
          s.duree > 0 &&
          [s.vue, s.texte, s.preuve].every(text) &&
          s.droits === "verifies",
      ) ||
      !text(d.transcription) ||
      !text(d.affiche) ||
      d.commandes !== true ||
      d.lectureVolontaire !== true ||
      d.sansSon !== true ||
      d.mobile !== true ||
      (d.paroles !== false && !text(d.sousTitres)))
  )
    return "video";
  return null;
}

export function review(pgId, previous, proposals, etude) {
  if (
    !Number.isSafeInteger(pgId) ||
    pgId < 1 ||
    !Array.isArray(previous) ||
    !Array.isArray(proposals) ||
    !proposals.length
  )
    throw Error("Dossier ou propositions manquants");
  const known = new Map(),
    needs = new Map(),
    originals = new Map(),
    assets = new Map(),
    files = new Map();
  for (const d of [...previous, ...proposals]) {
    if (
      d.pg_id !== pgId ||
      !["R1", "R3"].includes(d.role) ||
      ![
        d.section,
        d.intention,
        d.question,
        d.application,
        d.motif,
        d.vigilance,
        d.action,
        d.test,
      ].every((v) => text(v) && norm(v)) ||
      !Array.isArray(d.sources) ||
      !d.sources.every((s) => text(s.id) && text(s.version)) ||
      (!d.sources.length && (d.choix !== "texte" || !text(d.manque)))
    )
      throw Error("Identité, provenance ou justification incomplète");
    if (sha(d.original)) {
      for (const [index, id] of [
        [assets, d.actif],
        [files, d.fichier],
      ]) {
        if (!text(id)) continue;
        if (index.has(id) && index.get(id) !== d.original)
          throw Error("Filiation ambiguë");
        index.set(id, d.original);
      }
    }
  }
  for (const d of previous) {
    if (known.has(usage(d))) throw Error("Décisions antérieures ambiguës");
    known.set(usage(d), d);
  }
  const estCapture = repererCaptures([...previous, ...proposals], etude);
  // Un refus ou un retrait documenté suit l'image, y compris après recadrage.
  const estRefusee = repererRefus([...previous, ...proposals]);
  const estRetiree = repererRetraits([...previous, ...proposals]);
  const seen = new Set();
  for (const d of [...previous, ...proposals]) {
    const key = usage(d);
    const group = JSON.stringify(need(d));
    if (!needs.has(group)) needs.set(group, key);
    if (sha(d.original) && !originals.has(d.original))
      originals.set(d.original, key);
  }
  return proposals.map((d) => {
    const key = usage(d),
      old = known.get(key);
    const group = needs.get(JSON.stringify(need(d)));
    const asset = originals.get(d.original);
    const result = { usage: key, besoin: group, original: asset ?? null };
    // Une décision antérieure inchangée n’est pas soumise à ces champs.
    const bloc = old && isDeepStrictEqual(old, d) ? [] : manquesBloc(d);
    if (bloc.length) result.bloc = bloc;
    if (seen.has(key)) throw Error("Usage dupliqué");
    seen.add(key);
    if (estCapture(d))
      return {
        ...result,
        decision: "revoir",
        motif: "capture vidéo",
        conserver: old?.statut,
      };
    if (estRefusee(d) && d.statut !== "refuse")
      return {
        ...result,
        decision: "revoir",
        motif: "original refusé",
        conserver: old?.statut,
      };
    const gardee = d.choix === "garder";
    if (
      d.choix !== "texte" &&
      d.statut !== "refuse" &&
      (gardee || d.disponible !== false) &&
      estRetiree(d)
    )
      return {
        ...result,
        decision: "revoir",
        motif: "image retirée",
        conserver: old?.statut,
      };
    if (gardee && d.statut !== "refuse") {
      if (!adresse(d.enLigne))
        return { ...result, decision: "revoir", motif: "image en ligne" };
      if (droitsEtablis(d)) return { ...result, decision: "garder" };
      // Déjà notée ainsi : elle reste où elle est. Nouvel usage : à revoir d'abord.
      return {
        ...result,
        decision: old && isDeepStrictEqual(old, d) ? "garder" : "revoir",
        motif: "droits à vérifier",
      };
    }
    if (old && !isDeepStrictEqual(old, d))
      return { ...result, decision: "revoir", conserver: old.statut };
    const block = reason(d) ?? bloc[0];
    if (block) return { ...result, decision: "texte", motif: block };
    if (!old) return { ...result, decision: "revoir", motif: "nouvel usage" };
    return { ...result, decision: "réutiliser" };
  });
}

// Emplacements de references/medias.md §7 qui attendent une image ou une raison.
const EMPLACEMENTS = {
  R1: ["HERO", "TYPES"],
  R3: ["HERO", "S1", "S2", "S3", "S4_DEPOSE", "S4_REPOSE"],
};

const CHAMPS_BLOC = [
  "type",
  "provenance",
  "preuvePiece",
  "referencesReelles",
  "vehiculeVisible",
];
const RELEVE_JOURS = 90;
const JOUR = 86_400_000;

function adresse(value) {
  try {
    const url = new URL(value);
    return url.protocol === "https:" && url.hostname.includes(".")
      ? url.href
      : null;
  } catch {
    return null;
  }
}

// Même image, quels que soient ses réglages de taille dans l'adresse.
function page(value) {
  const url = adresse(value);
  return (
    url &&
    url
      .replace(/[?#].*$/, "")
      .replace("/render/image/public/", "/object/public/")
  );
}

const adresses = (liste) => [
  ...new Set((Array.isArray(liste) ? liste : []).map(adresse).filter(Boolean)),
];

// Ce qui empêche de compter une image, hors doublon.
function defauts(d, estRefusee, estRetiree) {
  // Approuvée avant les champs du §7 : gardée, et signalée à compléter.
  const gardee = d.statut === "approuve";
  const ancienne = gardee && CHAMPS_BLOC.every((c) => d[c] === undefined);
  const sansTaille = gardee && tailleInconnue(d);
  const sansAvant = gardee && d.enLigne === undefined;
  return {
    notes: [
      d.statut === "attente" && "en attente",
      ancienne && "champs à compléter",
      !ancienne && sansTaille && "largeur à compléter",
      !ancienne && sansAvant && "image d'avant à noter",
    ].filter(Boolean),
    causes: [
      !["approuve", "attente"].includes(d.statut) && "statut",
      !(text(d.actif) && sha(d.original) && sha(d.fichier)) && "fichier",
      d.droits !== "verifies" && "droits",
      estRefusee(d) && "original refusé",
      estRetiree(d) && "image retirée",
      partageIdentique(d) && "licence",
      ...manquesBloc(d).filter((m) => {
        if (m === "netteté") return !sansTaille;
        if (m === "image en ligne") return !ancienne && !sansAvant;
        return !ancienne && !(m === "licence" && partageIdentique(d));
      }),
    ].filter(Boolean),
  };
}

function choixImages(role, pgId, inventaire, etude, maintenant) {
  const { vues, manque } = controlerEtude(pgId, etude, maintenant);
  const referencesImages = imagesEtudiees(pgId, etude, maintenant);
  const estCapture = repererCaptures(inventaire, etude);
  const estRefusee = repererRefus(inventaire);
  const estRetiree = repererRetraits(inventaire);
  const defautsDe = (d) => defauts(d, estRefusee, estRetiree);
  const plan = (d) =>
    estCapture(d)
      ? "capture vidéo"
      : !manque && !correspondance(d, etude, vues, referencesImages)
        ? "passage, détail et inspiration du visuel"
        : null;
  const og = (d) => norm(d.section) === "og";
  // Une image retirée ou périmée reste dans l'inventaire sans compter comme un défaut.
  const servies = inventaire.filter(
    (d) =>
      d.pg_id === pgId &&
      Object.hasOwn(EMPLACEMENTS, d.role) &&
      text(d.section) &&
      ["image", "video"].includes(d.choix) &&
      d.statut !== "refuse" &&
      d.disponible === true &&
      d.stale !== true,
  );
  const rang = (d) => {
    const i = EMPLACEMENTS[d.role].findIndex(
      (nom) => norm(nom) === norm(d.section),
    );
    return i < 0 ? EMPLACEMENTS[d.role].length : i;
  };
  // Une image ne sert qu'une fois, R1 et R3 réunies, même recadrée. L'usage gardé :
  // l'approuvé avant l'attente, puis R1 avant R3, puis l'ordre des blocs.
  // L'image de partage (OG) n'est pas comptée.
  // L'image d'origine gardée compte pour son bloc, au rang d'une image approuvée.
  const originales = inventaire.filter(
    (d) =>
      d.pg_id === pgId &&
      d.choix === "garder" &&
      d.statut !== "refuse" &&
      !estRetiree(d) &&
      Object.hasOwn(EMPLACEMENTS, d.role) &&
      text(d.section) &&
      !og(d),
  );
  // Une photo refaite et sa photo de départ sont la même image.
  const cles = (d) =>
    (d.choix === "garder"
      ? [page(d.enLigne), d.original, source(d)]
      : [d.original, d.fichier, source(d), source(d) && d.empreinteDepart]
    ).filter(Boolean);
  const enAttente = (d) => d.choix !== "garder" && d.statut !== "approuve";
  const gardes = new Map();
  for (const d of [
    ...servies.filter((d) => !og(d) && !defautsDe(d).causes.length),
    ...originales.filter((d) => text(d.motif) && adresse(d.enLigne)),
  ].sort(
    (x, y) =>
      enAttente(x) - enAttente(y) ||
      x.role.localeCompare(y.role) ||
      rang(x) - rang(y),
  )) {
    if (cles(d).some((c) => gardes.has(c))) continue;
    for (const c of cles(d)) gardes.set(c, d);
  }
  const doublon = (d) => {
    const pris = cles(d).map((c) => gardes.get(c));
    const garde = pris.find((g) => g && g !== d);
    return (
      !og(d) &&
      !pris.includes(d) &&
      garde &&
      `déjà utilisée en ${garde.role} ${garde.section.trim()}`
    );
  };
  const images = [],
    textes = [],
    manques = [];
  // Blocs sans emplacement prévu : mêmes critères, dès qu'une image y est proposée.
  const ailleurs = [
    ...new Set(
      inventaire
        .filter(
          (d) =>
            d.pg_id === pgId &&
            d.role === role &&
            ["image", "video", "garder"].includes(d.choix) &&
            d.statut !== "refuse" &&
            text(d.section) &&
            !og(d) &&
            !EMPLACEMENTS[role].some((nom) => norm(nom) === norm(d.section)),
        )
        .map((d) => d.section.trim()),
    ),
  ];
  const dans = (nom) => (d) =>
    d.role === role && text(d.section) && norm(d.section) === norm(nom);
  // Chaque image du bloc est contrôlée, pas seulement la première.
  const controler = (nom) => {
    const ici = servies.filter(dans(nom));
    return ici.map((d, i) => {
      const { causes, notes } = defautsDe(d);
      const probleme = plan(d);
      if (
        probleme === "capture vidéo" ||
        (!causes.length && probleme && !og(d))
      )
        causes.push(probleme);
      const double = doublon(d);
      if (double) causes.push(double);
      if (causes.length)
        manques.push(
          `image ${nom}${ici.length > 1 ? ` n° ${i + 1}` : ""} (${causes.join(", ")})`,
        );
      return causes.length
        ? null
        : notes.length
          ? `${nom} (${notes.join(", ")})`
          : nom;
    });
  };
  // Chaque image gardée aussi, dans tous les blocs et même à côté d'une autre.
  const controlerGardees = (nom) => {
    const ici = inventaire.filter(
      (d) =>
        d.pg_id === pgId &&
        d.choix === "garder" &&
        d.statut !== "refuse" &&
        dans(nom)(d),
    );
    return ici.map((d, i) => {
      const probleme = plan(d);
      const cause = !text(d.motif)
        ? "motif de la garder"
        : !adresse(d.enLigne)
          ? "adresse de l'image en ligne"
          : probleme === "capture vidéo"
            ? probleme
            : estRefusee(d)
              ? "original refusé"
              : estRetiree(d)
                ? "image retirée"
                : !droitsEtablis(d)
                  ? "droits à vérifier"
                  : doublon(d) || (og(d) ? null : probleme);
      // Le réexamen se dit dans la ligne, sans bloquer.
      const notes = [
        "image d'origine gardée",
        d.stale === true && "à réexaminer",
      ].filter(Boolean);
      if (!cause) return `${nom} (${notes.join(", ")})`;
      manques.push(
        `image ${nom}${ici.length > 1 ? ` gardée n° ${i + 1}` : ""} (${cause})`,
      );
      return null;
    });
  };
  for (const nom of [...EMPLACEMENTS[role], ...ailleurs]) {
    const vues = controler(nom);
    const gardees = controlerGardees(nom);
    images.push(...[...vues, ...gardees].filter(Boolean));
    if (vues.length || gardees.length) continue;
    if (
      inventaire.some(
        (d) =>
          d.pg_id === pgId &&
          dans(nom)(d) &&
          d.choix === "texte" &&
          text(d.motif),
      )
    )
      textes.push(nom);
    else manques.push(`image ${nom}`);
  }
  // L'image de partage n'est pas une image de la page : à part, et seulement s'il y a une note.
  const partage = [...controler("OG"), ...controlerGardees("OG")].filter(
    (v) => v && v !== "OG",
  );
  if (!images.length) manques.push("aucune image sur la page");
  if (manque) manques.push(manque);
  return { images, partage, textes, manques, ailleurs, nbVideos: vues.size };
}

// Ligne « Images et Google » de la remise (references/pages-r.md).
export function remise(
  role,
  pgId,
  inventaire,
  releves,
  { titre = false, maintenant = Date.now(), etude } = {},
) {
  if (!Object.hasOwn(EMPLACEMENTS, role)) throw Error("Rôle R1 ou R3 attendu");
  if (!Number.isSafeInteger(pgId))
    throw Error("mesures.json : pg_id absent ou invalide");
  if (!Array.isArray(inventaire))
    throw Error("00-existant.md : le bloc json medias doit être une liste");
  const lus = (Array.isArray(releves) ? releves : []).filter((r) => {
    const age = maintenant - Date.parse(r?.lu_le);
    return (
      text(r?.recherche) &&
      Array.isArray(r.roles) &&
      r.roles.includes(role) &&
      age >= 0 &&
      age <= RELEVE_JOURS * JOUR &&
      /^[A-Z]{2}$/.test(r.pays) &&
      text(r.images_vues) &&
      text(r.manque_chez_nous) &&
      adresses(r.en_tete).length >= 3
    );
  });
  const recherches = new Set(lus.map((r) => norm(r.recherche))).size;
  const refusees = adresses(lus.flatMap((r) => r.bloquees ?? []));
  const bloquees = refusees.length;
  const ouvertes = adresses(lus.flatMap((r) => r.ouvertes ?? [])).filter(
    (page) => !refusees.includes(page),
  ).length;
  const google = [
    recherches < 3 && `relevé google.fr ${recherches} sur 3`,
    ouvertes < 3 && `pages ouvertes ${ouvertes} sur 3`,
  ].filter(Boolean);
  const { images, partage, textes, manques, ailleurs, nbVideos } = titre
    ? { images: [], partage: [], textes: [], manques: [], ailleurs: [] }
    : choixImages(role, pgId, inventaire, etude, maintenant);
  manques.push(...google);
  const dates = lus.map((r) => r.lu_le.slice(0, 10)).sort();
  const ligne = [
    `Images et Google, ${role} gamme ${pgId}`,
    ...(titre
      ? ["titre ou description seuls, images non demandées"]
      : [
          `vidéos documentées : ${nbVideos}`,
          `images : ${images.join(", ") || "aucune"}`,
          `texte seul, raison écrite : ${textes.join(", ") || "aucun"}`,
        ]),
    partage.length && `image de partage : ${partage.join(", ")}`,
    ailleurs.length &&
      `hors emplacements prévus, à signaler au 07 : ${ailleurs.join(", ")}`,
    `google.fr : ${recherches} recherches, ${ouvertes} pages ouvertes, ${bloquees} bloquées${dates.length ? `, depuis le ${dates[0]}` : ""}`,
    `manque : ${manques.join(", ") || "rien"}`,
  ]
    .filter(Boolean)
    .join(" ; ");
  return { ligne, manques };
}

function lireInventaire(dir) {
  const doc = readFileSync(join(dir, "00-existant.md"), "utf8");
  const blocks = [...doc.matchAll(/^```json medias\r?\n([\s\S]*?)^```\s*$/gm)];
  if ((doc.match(/^```json medias/gm) ?? []).length !== blocks.length)
    throw Error("Inventaire mal délimité");
  if (blocks.length > 1) throw Error("Plusieurs inventaires");
  return blocks.length ? JSON.parse(blocks[0][1]) : [];
}

function lireDossier(dir) {
  return {
    mesures: JSON.parse(readFileSync(join(dir, "mesures.json"), "utf8")),
    inventaire: lireInventaire(dir),
  };
}

function lireEtude(dir) {
  let doc;
  try {
    doc = readFileSync(join(dir, "08-medias.md"), "utf8");
  } catch (e) {
    if (e.code === "ENOENT") return null;
    throw e;
  }
  const blocs = [...doc.matchAll(/^```json videos\r?\n([\s\S]*?)^```\s*$/gm)];
  if (blocs.length !== 1 || (doc.match(/^```json videos/gm) ?? []).length !== 1)
    throw Error("08-medias.md : un bloc json videos attendu");
  return JSON.parse(blocs[0][1]);
}

if (import.meta.main) {
  if (
    ["--etude", "--etude-images", "--avant-rendu"].includes(process.argv[2])
  ) {
    const dir = process.argv[3];
    const { pg_id } = JSON.parse(
      readFileSync(join(dir, "mesures.json"), "utf8"),
    );
    const etude = lireEtude(dir);
    const maintenant = Date.now();
    const { vues, manque } = controlerEtude(pg_id, etude, maintenant);
    const images = imagesEtudiees(pg_id, etude, maintenant);
    const erreurs = [];
    if (process.argv[2] === "--etude-images") {
      if (!images.size && !vues.size)
        erreurs.push("image ou vidéo étudiée pour le bloc");
    } else if (manque) erreurs.push(manque);
    if (!manque && process.argv[2] === "--avant-rendu") {
      if (!existsSync(join(dir, "00-existant.md"))) {
        erreurs.push(
          "compléter 00-existant.md avec l’inventaire avant le rendu",
        );
      } else {
        const inventaire = lireInventaire(dir);
        const capture = repererCaptures(inventaire, etude);
        const refusee = repererRefus(inventaire);
        const retiree = repererRetraits(inventaire);
        const interdite = (d) => capture(d) || refusee(d) || retiree(d);
        if (
          !text(etude.presentation) ||
          etude.imagesMontrees !== true ||
          !Array.isArray(etude.scenes) ||
          !etude.scenes.length ||
          !etude.scenes.every(
            (s) =>
              sha(s?.imageCle) &&
              s.capture === false &&
              departValide(s, { facultatif: true }) &&
              !interdite(imageScene(s)) &&
              s.droits === "verifies" &&
              inspirationEtudiee(s, vues, images) &&
              [s.vue, s.duree, s.texte, s.preuve].every(text),
          )
        )
          erreurs.push(
            "vérifier le découpage, les images clés présentées et leurs photos de départ avant rendu",
          );
      }
    }
    console.log(
      `Gamme ${pg_id}, ${vues.size} vidéos et ${images.size} images documentées. ${erreurs.join(", ") || "Contrôle documentaire uniquement."}`,
    );
    if (erreurs.length) process.exitCode = 1;
  } else if (process.argv[2] === "--remise") {
    const { mesures, inventaire } = lireDossier(process.argv[4]);
    const { ligne, manques } = remise(
      process.argv[3],
      mesures.pg_id,
      inventaire,
      mesures.google_fr,
      {
        titre: process.argv[5] === "--titre",
        etude:
          process.argv[5] === "--titre" ? null : lireEtude(process.argv[4]),
      },
    );
    console.log(ligne);
    if (manques.length) process.exitCode = 1;
  } else {
    const { mesures, inventaire } = lireDossier(process.argv[2]);
    let etude = null;
    try {
      etude = lireEtude(process.argv[2]);
    } catch (e) {
      console.error(`Plans non lus : ${e.message}`);
    }
    console.log(
      JSON.stringify(
        review(
          mesures.pg_id,
          inventaire,
          JSON.parse(readFileSync(0, "utf8")),
          etude,
        ),
        null,
        2,
      ),
    );
  }
}
