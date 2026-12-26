"""Rattachement d'un mot-clé mesuré à une gamme et à un véhicule, sans deviner.

Module pur (bibliothèque standard, aucune base, aucun fichier) : l'importeur
import_seo_keywords_raw.py lui donne le référentiel lu en base et le modèle rendu
par la RPC match_keyword_text_to_vehicle_batch. Il rend un statut et un motif.

Gamme (la gamme vient de la fiche RAW, jamais du texte) :
  pertinent       le mot-clé nomme la gamme, et chaque autre mot est expliqué ;
  a_qualifier     gardé et traçable, hors exploitation automatique (terme incomplet,
                  autre gamme citée aussi, mot non reconnu) ;
  hors_perimetre  nomme une autre gamme sans nommer celle-ci, ou hors automobile.

Véhicule : un type_id n'est proposé seul que si le texte cite un modèle et au moins un
critère de motorisation, et qu'il ne reste qu'un seul type dans tout le référentiel.
Sinon les candidats sont gardés tels quels, avec leur statut.
"""
from __future__ import annotations

import re
import unicodedata
from dataclasses import dataclass, field

REGLES_VERSION = 1

# Mots sans information de gamme ni de véhicule.
MOTS_VIDES = frozenset(
    "a au aux avec d dans de des du en et l la le les ou par pour sans sur un une".split()
)
# Même liste que OUT_OF_SCOPE du collecteur RAW (_scripts/collect-expressions.py).
HORS_AUTO = frozenset(
    "velo velos vtt vtc moto motos motocross scooter quad tondeuse tracteur tractopelle "
    "motoculteur tractondeuse tronconneuse piscine aquarium climatisation trottinette "
    "voiturette vsp aixam ligier microcar harley yamaha kawasaki ducati ktm shimano sram "
    "magura rockrider".split()
)
POSITIONS = frozenset(
    "avant arriere av ar avd avg ard arg gauche droit droite gauches droites".split()
)
# Mots d'achat ou d'intention : ils qualifient la recherche, pas la pièce.
QUALIFICATIFS = frozenset(
    "prix tarif cout cher pas moins meilleur meilleure avis comparatif promo promotion achat "
    "acheter vente neuf neuve origine equivalent equivalence jeu lot kit paire piece pieces "
    "auto voiture vehicule changer changement remplacer remplacement montage monter demontage "
    "demonter controle controler test tester verifier nettoyer nettoyage comment quand "
    "pourquoi quel quelle quels quelles symptome symptomes usure use usee hs panne defaut "
    "defectueux defectueuse role fonctionnement duree vie marque casse cassee cassees casser "
    "reference references choisir garage forfait".split()
)
SYNONYMES_MARQUE = {"vw": "volkswagen", "mercedes benz": "mercedes", "alfa": "alfa romeo",
                    "range rover": "land rover"}

ENERGIES = {
    "diesel": "diesel hdi bluehdi hdif tdi sdi tddi tdci ecoblue multijet jtd jtdm cdi dci dti "
              "cdti crdi ddis did d4d td td5 vcdi ecotec_d",
    "essence": "essence tce thp gti vti tsi fsi tfsi puretech vtec vvti mpi gdi ecoboost",
    "hybride": "phev hybrid hybride",
    "electrique": "electrique electric bev ev",
    "gpl": "gpl lpg bifuel",
}
MOT_ENERGIE = {mot: nom for nom, mots in ENERGIES.items() for mot in mots.split()}
# type_fuel du référentiel → énergies compatibles (« Essence-Électrique » reste essence et hybride).
_FUEL = (("diesel", "diesel"), ("essence", "essence"), ("gpl", "gpl"))

# Précisions de véhicule que le référentiel ne permet pas de filtrer : elles sont
# reconnues, mais interdisent de conclure à un type unique.
PRECISIONS = frozenset(
    "phase ph sw break coupe cabriolet cabrio cc berline estate touring tourer variant avant "
    "rs sport gt gts st line 8v 12v 16v 20v 24v v6 v8 vr6 4x4 4motion quattro xdrive bva bvm "
    "turbo biturbo court long portes".split()
)
ROMAINS = {"i": "1", "ii": "2", "iii": "3", "iv": "4", "v": "5", "vi": "6", "vii": "7",
           "viii": "8", "ix": "9", "x": "10"}
# Premiers mots de noms de modèles trop généraux pour désigner un modèle à eux seuls.
TROP_GENERAUX = frozenset(
    "serie classe class grand grande new nouveau nouvelle super le la l pro sport pick mark "
    "classic coupe cabriolet wagon break berline city space point range land type".split()
)


def sans_accents(texte: str) -> str:
    texte = re.sub(r"[‘’‛'\-_]", " ", texte.lower())
    texte = "".join(c for c in unicodedata.normalize("NFD", texte) if unicodedata.category(c) != "Mn")
    return re.sub(r"\s+", " ", texte).strip()


def jetons(texte: str) -> list[str]:
    """Mots d'un texte normalisé ; « 1,6 » vaut « 1.6 », « 4 l » et « 2l » restent tels quels."""
    texte = re.sub(r"(\d),(\d)", r"\1.\2", sans_accents(texte))
    return re.findall(r"\d+\.\d+|[a-z0-9]+", texte)


def singulier(mot: str) -> str:
    return mot[:-1] if len(mot) > 3 and mot[-1] in "sx" else mot


def mots_coeur(nom: str) -> frozenset[str]:
    return frozenset(singulier(m) for m in jetons(nom) if m not in MOTS_VIDES and len(m) >= 3)


@dataclass(frozen=True)
class Type:
    type_id: int
    modele_id: int
    energies: frozenset[str]
    cylindree: int | None  # centilitres arrondis : 160 = 1.6 l
    puissance: int | None
    affiche: bool


@dataclass
class Referentiel:
    """Lecture figée du référentiel. types couvre aussi les types non affichés."""

    gammes_vendues: dict[int, str]               # pg_display='1', pg_level 1 ou 2
    gammes_affichees: dict[int, str]             # pg_display='1'
    alias_gamme: dict[int, list[str]]            # config/rag-alias-expansions.yaml
    marques: dict[int, str]                      # marques automobiles affichées
    modeles: dict[int, tuple[str, int]]          # modele_id → (nom, marque_id)
    types: list[Type]
    marques_equipement: list[str]
    _formes: dict[tuple[str, ...], set[int]] = field(default_factory=dict, repr=False)
    _exacts: set[tuple[str, ...]] = field(default_factory=set, repr=False)
    _codes: dict[str, set[int]] = field(default_factory=dict, repr=False)
    _types_par_modele: dict[int, list[Type]] = field(default_factory=dict, repr=False)

    def __post_init__(self) -> None:
        for t in self.types:
            self._types_par_modele.setdefault(t.modele_id, []).append(t)
        for modele_id, (nom, marque_id) in self.modeles.items():
            if marque_id not in self.marques or modele_id not in self._types_par_modele:
                continue
            base = tuple(jetons(re.sub(r"\(.*?(\)|$)", " ", nom)))
            for code in re.findall(r"[A-Z0-9]+", " ".join(re.findall(r"\(([^)]*)", nom.upper()))):
                if len(code) >= 2 and re.search(r"\d", code) and re.search(r"[A-Z]", code):
                    self._codes.setdefault(code.lower(), set()).add(modele_id)
            for forme in self._variantes(base):
                self._exacts.add(forme)
                for fin in range(1, len(forme) + 1):
                    self._formes.setdefault(forme[:fin], set()).add(modele_id)
        self._marques_texte = {tuple(jetons(nom)): mid for mid, nom in self.marques.items()}
        for texte, nom in SYNONYMES_MARQUE.items():
            cible = self._marques_texte.get(tuple(jetons(nom)))
            if cible is not None:
                self._marques_texte[tuple(jetons(texte))] = cible
        self._equipement = {tuple(jetons(n)) for n in self.marques_equipement if jetons(n)}

    @staticmethod
    def _variantes(base: tuple[str, ...]) -> set[tuple[str, ...]]:
        """Mêmes formes que la RPC : nom, chiffres romains en arabe, chiffre collé à la lettre."""
        if not base:
            return set()
        formes = {base, (base[0],) + tuple(ROMAINS.get(m, m) for m in base[1:])}
        for forme in list(formes):
            texte = " ".join(forme)
            formes.add(tuple(re.sub(r"(\d) ([a-z])\b", r"\1\2", texte).split()))
            # « rx 8 » et « rav 4 » s'écrivent aussi « rx8 » et « rav4 ».
            formes.add(tuple(re.sub(r"^([a-z]{1,3}) (\d{1,2})\b", r"\1\2", texte).split()))
            # « classe cls » se cherche aussi « cls ».
            if len(forme) > 1 and forme[0] == "classe" and len(forme[1]) > 1:
                formes.add(forme[1:])
        return formes


@dataclass(frozen=True)
class Interpretation:
    pertinence: str
    pertinence_motif: str | None
    vehicule: str
    vehicule_motif: str | None
    criteres: dict
    modele_ids: tuple[int, ...] = ()
    type_ids: tuple[int, ...] = ()


def _sequence(mots: list[str], cible: tuple[str, ...]) -> range | None:
    for i in range(len(mots) - len(cible) + 1):
        if tuple(mots[i:i + len(cible)]) == cible:
            return range(i, i + len(cible))
    return None


def energies_du_type(fuel: str | None) -> frozenset[str]:
    texte = sans_accents(fuel or "")
    trouvees = {nom for motif, nom in _FUEL if motif in texte}
    if "electrique" in texte:
        trouvees.add("hybride" if trouvees else "electrique")
    return frozenset(trouvees)


def _vehicule(ref: Referentiel, mots: list[str], modele_rpc: str | None, compatibles):
    """Rend (statut, motif, critères, modele_ids, type_ids, positions expliquées)."""
    pris: set[int] = set()
    criteres: dict = {}

    # « range rover » n'est pas la marque Rover : la plus longue écriture l'emporte.
    citees = [(plage, marque_id) for texte, marque_id in ref._marques_texte.items()
              if (plage := _sequence(mots, texte)) is not None]
    citees = [(p, m) for p, m in citees if not any(set(p) < set(autre) for autre, _ in citees)]
    marques = {m for _, m in citees}
    for plage, _ in citees:
        pris.update(plage)
    if len(marques) > 1:
        # « mini » ou « ds » sont aussi des noms de modèles d'une autre marque.
        noms = {ref.marques[m] for m in marques}
        if noms & {"MINI", "DS", "SMART"}:
            marques = {m for m in marques if ref.marques[m] not in {"MINI", "DS", "SMART"}}
    if marques:
        criteres["marque_ids"] = sorted(marques)

    # Motorisation : cylindrée, énergie, puissance.
    moteur_ici = [i for i, m in enumerate(mots) if m in MOT_ENERGIE]
    energies = {MOT_ENERGIE[mots[i]] for i in moteur_ici}
    pris.update(moteur_ici)
    cylindree = puissance = None
    plage_moteur: set[int] = set(moteur_ici)
    for i, mot in enumerate(mots):
        litre = re.fullmatch(r"(\d)\.(\d{1,2})", mot) or re.fullmatch(r"([23])()l", mot)
        if litre and 0.6 <= float(f"{litre[1]}.{litre[2] or 0}") <= 8.5:
            cylindree = round(float(f"{litre[1]}.{litre[2] or 0}") * 100)
            plage_moteur.add(i)
            if i + 1 < len(mots) and mots[i + 1] == "d":
                energies.add("diesel")
                plage_moteur.add(i + 1)
            elif i + 1 < len(mots) and mots[i + 1] == "l":
                plage_moteur.add(i + 1)
        elif (re.fullmatch(r"\d", mot) and i + 2 < len(mots) and re.fullmatch(r"\d", mots[i + 1])
              and mots[i + 2] in MOT_ENERGIE):
            # « 1 9 tdi » : cylindrée écrite sans séparateur.
            cylindree = int(mot) * 100 + int(mots[i + 1]) * 10
            plage_moteur.update((i, i + 1))
        cheval = re.fullmatch(r"(\d{2,3})(?:ch|cv|hp)", mot)
        if cheval or (re.fullmatch(r"\d{2,3}", mot) and i + 1 < len(mots)
                      and mots[i + 1] in {"ch", "cv", "hp"}):
            puissance = int(re.match(r"\d+", mot)[0])
            plage_moteur.add(i)
            if not cheval:
                plage_moteur.add(i + 1)
        elif re.fullmatch(r"\d{2,3}", mot) and i and mots[i - 1] in MOT_ENERGIE and int(mot) >= 40:
            puissance = int(mot)
            plage_moteur.add(i)
    pris |= plage_moteur
    for nom, valeur in (("cylindree", cylindree), ("puissance", puissance)):
        if valeur is not None:
            criteres[nom] = valeur
    if energies:
        criteres["energies"] = sorted(energies)

    # Modèle : la plus longue suite de mots qui commence un nom de modèle affiché.
    trouves: list[tuple[int, range, tuple[str, ...]]] = []
    for debut in range(len(mots)):
        for fin in range(len(mots), debut, -1):
            forme = tuple(mots[debut:fin])
            if forme not in ref._formes or set(range(debut, fin)) & plage_moteur:
                continue
            # « dacia sandero stepway » : cette suite est une Renault, « sandero » une Dacia.
            if len(forme) > 1 and marques and not any(
                    ref.modeles[m][1] in marques for m in ref._formes[forme]):
                continue
            if len(forme) == 1:
                mot = forme[0]
                if mot in TROP_GENERAUX or mot in MOTS_VIDES or mot in POSITIONS:
                    break
                if mot in QUALIFICATIFS or mot in HORS_AUTO or mot in PRECISIONS or len(mot) < 2:
                    break
                if (re.fullmatch(r"\d{1,2}", mot) or mot == "100") and not marques:
                    break  # « 12 volts » n'est pas une Renault 12
            trouves.append((debut, range(debut, fin), forme))
            break
    trouves = [t for t in trouves
               if not any(set(t[1]) < set(u[1]) for u in trouves)]
    # « classe b 180 » : un nombre qui suit un modèle déjà nommé n'est pas un second modèle.
    retenues: list[tuple[int, range, tuple[str, ...]]] = []
    for t in trouves:
        if retenues and (set(t[1]) & set(retenues[-1][1]) or t[2][0].isdigit()):
            continue
        retenues.append(t)
    trouves = retenues

    modeles: set[int] = set()
    for _, plage, forme in trouves:
        ids = ref._formes[forme]
        if marques and not any(ref.modeles[m][1] in marques for m in ids):
            return ("non_resolu", "marque_et_modele_incoherents", criteres, (), (), pris)
        ids = {m for m in ids if not marques or ref.modeles[m][1] in marques}
        # Deux suites distinctes ne s'accordent que si elles désignent des modèles communs.
        commun = modeles & ids if modeles else ids
        if not commun:
            pris.update(plage)
            return ("non_resolu", "plusieurs_modeles", criteres, (), (), pris)
        modeles = commun
        pris.update(plage)
    if trouves:
        criteres["modele"] = " ".join(" ".join(f) for _, _, f in trouves)

    for i, mot in enumerate(mots):
        porteurs = ref._codes.get(mot)
        if i in pris or not porteurs or not (modeles or marques):
            continue
        porteurs = {m for m in porteurs if (m in modeles if modeles else ref.modeles[m][1] in marques)}
        if porteurs:
            modeles = porteurs
            criteres["code_chassis"] = mot
            pris.add(i)

    precisions = {i for i, m in enumerate(mots) if m in PRECISIONS and i not in pris}
    if modeles or marques:
        for i in sorted(precisions):
            pris.add(i)
            if mots[i] in {"phase", "ph"} and i + 1 < len(mots) and mots[i + 1] in {"1", "2", "3", "4"}:
                pris.add(i + 1)
    else:
        precisions = set()

    moteur = bool(energies or cylindree or puissance)
    if len(energies) > 1:
        return ("non_resolu", "energies_contradictoires", criteres, tuple(sorted(modeles)), (), pris)
    if not modeles:
        if modele_rpc:
            # La RPC lit un modèle que ces règles écartent : désaccord gardé, rien n'est choisi.
            criteres["modele_rpc"] = modele_rpc
            return ("non_resolu", "modele_rpc_non_retenu", criteres, (), (), pris)
        if moteur:
            return ("motorisation_seule", None, criteres, (), (), pris)
        return ("marque_seule" if marques else "generique", None, criteres, (), (), pris)

    modele_ids = tuple(sorted(modeles))
    if modele_rpc:
        attendu = tuple(jetons(re.sub(r"\(.*?(\)|$)", " ", modele_rpc)))
        variantes = Referentiel._variantes(attendu)
        if not any(v in ref._formes and ref._formes[v] & modeles for v in variantes):
            criteres["modele_rpc"] = modele_rpc
            return ("non_resolu", "modele_rpc_different", criteres, modele_ids, (), pris)
    if not moteur:
        return ("modele_seul", None, criteres, modele_ids, (), pris)

    def convient(t: Type) -> bool:
        if energies and t.energies and not energies & t.energies:
            return False
        if cylindree is not None and t.cylindree is not None:
            ecart = 5 if cylindree % 10 else 0
            if abs(t.cylindree - cylindree) > ecart:
                return False
        if puissance is not None and t.puissance is not None and abs(t.puissance - puissance) > 3:
            return False
        return True

    retenus = [t for m in modele_ids for t in ref._types_par_modele.get(m, []) if convient(t)]
    affiches = sorted(t.type_id for t in retenus if t.affiche)
    if retenus and not affiches:
        return ("non_resolu", "types_non_affiches", criteres, modele_ids, (), pris)
    if not affiches:
        return ("incompatible", "motorisation_absente_du_modele", criteres, modele_ids, (), pris)
    vendus = sorted(compatibles(affiches))
    if not vendus:
        return ("incompatible", "aucune_piece_de_la_gamme", criteres, modele_ids, tuple(affiches), pris)
    if len(retenus) == 1 and not precisions:
        return ("unique", None, criteres, modele_ids, tuple(vendus), pris)
    motif = "precision_non_exploitee" if precisions and len(retenus) == 1 else None
    return ("candidats", motif, criteres, modele_ids, tuple(vendus), pris)


def interpreter(ref: Referentiel, pg_id: int, mot_cle: str, modele_rpc: str | None,
                compatibles) -> Interpretation:
    """compatibles(type_ids) rend ceux qui ont au moins une pièce de la gamme."""
    mots = jetons(mot_cle)
    coeur = mots_coeur(ref.gammes_affichees[pg_id])

    # « pre chauffage » : deux mots voisins qui forment un mot de la gamme.
    fusion: list[str] = []
    i = 0
    while i < len(mots):
        if i + 1 < len(mots) and singulier(mots[i] + mots[i + 1]) in coeur:
            fusion.append(mots[i] + mots[i + 1])
            i += 2
        else:
            fusion.append(mots[i])
            i += 1
    mots = fusion

    statut, motif, criteres, modele_ids, type_ids, pris = _vehicule(ref, mots, modele_rpc, compatibles)

    def rendre(pertinence: str, pourquoi: str | None) -> Interpretation:
        return Interpretation(pertinence, pourquoi, statut, motif, criteres, modele_ids, type_ids)

    hors = sorted({m for m in mots if m in HORS_AUTO})
    if "sans permis" in " ".join(mots):
        hors.append("sans permis")
    if hors:
        return rendre("hors_perimetre", "hors_auto:" + ",".join(hors))

    presents = {singulier(m) for m in mots}
    cite = coeur <= presents
    explique: set[str] = set(coeur)
    if not cite:
        for alias in ref.alias_gamme.get(pg_id, []):
            mots_alias = mots_coeur(alias)
            if not mots_alias or not mots_alias <= presents:
                continue
            # Un alias que porte aussi une autre gamme affichée ne prouve rien.
            if any(autre != pg_id and mots_alias <= mots_coeur(nom)
                   for autre, nom in ref.gammes_affichees.items()):
                continue
            cite = True
            explique |= mots_alias
            break

    autres = {autre: mots_coeur(nom) for autre, nom in ref.gammes_vendues.items() if autre != pg_id}
    autres = {a: c for a, c in autres.items()
              if c and c <= presents and not c <= coeur and not c <= QUALIFICATIFS | POSITIONS}
    autres = {a: c for a, c in autres.items() if not any(c < d for d in autres.values())}
    for marque in ref._equipement:
        plage = _sequence(mots, marque)
        if plage is not None:
            pris |= set(plage)
    connus = MOTS_VIDES | POSITIONS | QUALIFICATIFS
    restes = [m for i, m in enumerate(mots)
              if i not in pris and m not in connus and singulier(m) not in explique]
    if autres:
        # Hors périmètre seulement si l'autre gamme explique tout le mot-clé : dans
        # « cable bougie prechauffage », « cable » reste à qualifier.
        liste = ",".join(str(a) for a in sorted(autres)[:5])
        couvert = frozenset().union(*autres.values())
        ailleurs = not cite and all(singulier(m) in couvert for m in restes) and not (
            coeur & presents) - couvert
        return rendre("hors_perimetre" if ailleurs else "a_qualifier", f"autre_gamme:{liste}")
    if not cite:
        return rendre("a_qualifier", "terme_incomplet:" + ",".join(sorted(coeur - presents)))
    if restes:
        return rendre("a_qualifier", "terme_non_reconnu:" + ",".join(dict.fromkeys(restes)))
    return rendre("pertinent", None)
