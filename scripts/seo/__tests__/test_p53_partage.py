"""Contrats de la préparation automatique. Aucun accès à la base partagée."""
import os
import sys
from pathlib import Path
from types import SimpleNamespace

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import p53_partage as p  # noqa: E402


@pytest.fixture
def accord(monkeypatch):
    monkeypatch.setattr(p.time, "time", lambda: 1000)
    return dict(hote=p.HOTE, initial=p.imp.ANCRE_RAW, plan="a"*64, expiration=1500, suivre=False)


def initial(accord):
    exports = [(SimpleNamespace(acceptees=range(700)), {}) for _ in range(42)]
    exports.append((SimpleNamespace(acceptees=range(912)), {}))
    p.autoriser(accord, SimpleNamespace(commit=p.imp.ANCRE_RAW), "a"*64, exports, {})


def test_initial(accord):
    initial(accord)


@pytest.mark.parametrize("champ,valeur", [("hote", "autre"), ("plan", "b"*64), ("initial", "c"*40),
                                         ("suivre", "false"), ("expiration", 1000), ("option", 1)])
def test_accord_invalide(accord, champ, valeur):
    with pytest.raises(p.imp.Refus):
        initial({**accord, champ: valeur})


def test_suivi(accord):
    lignes = {i: (i, accord["initial"], accord["plan"]) for i in range(43)}
    args = (SimpleNamespace(commit="d"*40), "e"*64, [(object(), {})], lignes)
    with pytest.raises(p.imp.Refus, match="suivi_non_autorise"):
        p.autoriser(accord, *args)
    accord["suivre"] = True
    p.autoriser(accord, *args)
    del lignes[42]
    with pytest.raises(p.imp.Refus, match="socle_non_approuve"):
        p.autoriser(accord, *args)


def test_aucune_surcharge(monkeypatch):
    monkeypatch.setenv("PGHOSTADDR", "127.0.0.1")
    with pytest.raises(p.imp.Refus, match="surcharge_postgres"):
        p.connecter()


@pytest.fixture(autouse=True)
def git_neutre(monkeypatch):
    for k in list(os.environ):
        if k.startswith("GIT_"):
            monkeypatch.delenv(k)


def test_suivi_premature(accord):
    with pytest.raises(p.imp.Refus, match="lot_initial_non_approuve"):
        initial({**accord, "suivre": True})


def test_surcharge_git(monkeypatch):
    monkeypatch.setenv("GIT_DIR", "/tmp/autre")
    with pytest.raises(p.imp.Refus, match="surcharge_git"):
        p.imp.tete_distante(Path("."))


def test_accord_expire_avant_recu(accord, monkeypatch, tmp_path):
    chemin = tmp_path / "accord.json"
    chemin.write_text(p.json.dumps({**accord, "expiration": 999}))
    monkeypatch.setattr(p, "protege", lambda _: chemin)
    monkeypatch.setattr(sys, "argv", ["pilote", ".", "--mode", "automatique"])
    with pytest.raises(p.imp.Refus, match="accord_invalide"):
        p.main()


def test_origine(monkeypatch):
    monkeypatch.setattr(p.imp, "_git", lambda *a: SimpleNamespace(stdout=b"file:///tmp/faux"))
    with pytest.raises(p.imp.Refus, match="origine_inattendue"):
        p.imp.preparer_main(Path("."))


@pytest.mark.parametrize("imbrique", [False, True])
def test_attributs_avant_extraction(monkeypatch, imbrique):
    sha = "9" * 40
    monkeypatch.setattr(p.imp, "tete_distante", lambda depot: sha)

    def git(depot, commande, *args):
        sortie = b""
        if commande == "rev-parse":
            sortie = sha.encode()
        if commande == "ls-tree" and not imbrique and args[0] == sha:
            sortie = b"100644 blob autre\t.gitattributes"
        if commande == "ls-tree" and args[0] == "-rz":
            sortie = b"100644 blob autre\tmanifests/.gitattributes\0"
        return SimpleNamespace(stdout=sortie)

    monkeypatch.setattr(p.imp, "_git", git)
    monkeypatch.setattr(p.imp, "lire_lot", lambda *a: pytest.fail("extraction inattendue"))
    with pytest.raises(p.imp.Refus, match="attributs_raw"):
        p.imp.preparer_main(Path("."))


def test_mauvais_lien_a_insertion(monkeypatch):
    ligne = dict(ligne=4, keyword="test", keyword_normalise="test", volume=0, volume_statut="zero")
    export = SimpleNamespace(pg_id=1, acceptees=[ligne], interpretations=[None])
    monkeypatch.setattr(p.imp, "_interpretation", lambda _: [])
    monkeypatch.setattr(p.imp, "_lignes", lambda *a: [(4, "test", "test", None, 0, "zero", {}, 1, 72)])
    p.rapprocher(None, export, 1, {4: 72})
    with pytest.raises(p.imp.Refus, match="liens_differents"):
        p.rapprocher(None, export, 1, {4: 73})


@pytest.mark.parametrize("ancien,nouveau", [(1, True), (0, False), (1, 1.0), (None, False)])
def test_types_manifeste(ancien, nouveau):
    fiche = {"schema_version": 1, "cible": {"ids": [ancien]}}
    assert p.meme_valeur(fiche, {"cible": {"ids": [ancien]}, "schema_version": 1})
    assert not p.meme_valeur(fiche, {**fiche, "cible": {"ids": [nouveau]}})


def test_type_mesure_mensuelle(monkeypatch):
    mois = {"2026-01": 0}
    ligne = dict(ligne=4, keyword="test", keyword_normalise="test", volume=0, volume_statut="zero",
                 volumes_mensuels=mois)
    export = SimpleNamespace(pg_id=1, acceptees=[ligne], interpretations=[None])
    monkeypatch.setattr(p.imp, "_interpretation", lambda _: [])
    mesures = {"volumes_mensuels": mois.copy()}
    monkeypatch.setattr(p.imp, "_lignes", lambda *a: [(4, "test", "test", None, 0, "zero", mesures, 1, None)])
    p.rapprocher(None, export, 1)
    mesures["volumes_mensuels"]["2026-01"] = False
    with pytest.raises(p.imp.Refus, match="mesures_differentes"):
        p.rapprocher(None, export, 1)


@pytest.mark.parametrize("champ", ["part_impressions_annonces", "part_impressions_naturelles",
                                   "position_naturelle", "dans_le_compte", "dans_le_plan"])
def test_mesure_facultative_omise(monkeypatch, champ):
    ligne = dict(ligne=4, keyword="test", keyword_normalise="test", volume=0, volume_statut="zero")
    ligne[champ] = "1.50" if champ == "position_naturelle" else "valeur"
    export = SimpleNamespace(pg_id=1, acceptees=[ligne], interpretations=[None])
    monkeypatch.setattr(p.imp, "_interpretation", lambda _: [])
    mesures = {champ: ligne[champ]}
    monkeypatch.setattr(p.imp, "_lignes", lambda *a: [(4, "test", "test", None, 0, "zero", mesures, 1, None)])
    p.rapprocher(None, export, 1)
    mesures.clear()
    with pytest.raises(p.imp.Refus, match="mesures_differentes"):
        p.rapprocher(None, export, 1)
