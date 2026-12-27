"""Contrats de la préparation automatique. Aucun accès à la base partagée."""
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
    lignes = {i: (i, "", i, {}, accord["initial"], accord["plan"]) for i in range(43)}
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


def test_origine(monkeypatch):
    monkeypatch.setattr(p.imp, "_git", lambda *a: SimpleNamespace(stdout=b"file:///tmp/faux"))
    with pytest.raises(p.imp.Refus, match="origine_inattendue"):
        p.imp.preparer_main(Path("."))
