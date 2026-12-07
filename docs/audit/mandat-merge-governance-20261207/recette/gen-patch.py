#!/usr/bin/env python3
"""Produit un candidat hors chemin gardé par remplacements exacts (chacun unique) sur le fichier de
base de l'arbre de simulation, puis le diff unifié applicable par `git apply`.
usage : gen-patch.py <base_root> <rel_path> <replacements.py> <candidat> <patch>
Le fichier de remplacements définit R = [(ancien, nouveau), ...]."""
import difflib, runpy, sys

base_root, rel, reps, cand, patch = sys.argv[1:6]
src = open(f"{base_root}/{rel}", encoding="utf8").read()
out = src
for i, rep in enumerate(runpy.run_path(reps)["R"]):
    if isinstance(rep, dict):
        # Bloc de `from` (inclus) à `to` (exclu), chacun unique dans le fichier courant.
        for k in ("from", "to"):
            if out.count(rep[k]) != 1:
                sys.exit(f"remplacement {i} : borne {k} non unique ({out.count(rep[k])})\n---\n{rep[k][:200]}")
        a, b = out.index(rep["from"]), out.index(rep["to"])
        if b <= a:
            sys.exit(f"remplacement {i} : bornes inversées")
        out = out[:a] + rep["new"] + out[b:]
        continue
    old, new = rep
    n = out.count(old)
    if n != 1:
        sys.exit(f"remplacement {i} : {n} occurrence(s) de l'ancien texte (1 attendue)\n---\n{old[:200]}")
    out = out.replace(old, new)
open(cand, "w", encoding="utf8").write(out)
diff = difflib.unified_diff(src.splitlines(keepends=True), out.splitlines(keepends=True), f"a/{rel}", f"b/{rel}", n=3)
if not src.endswith("\n") or not out.endswith("\n"):
    sys.exit("fin de fichier sans saut de ligne : non géré")
open(patch, "w", encoding="utf8").write(f"diff --git a/{rel} b/{rel}\n" + "".join(diff))
print(f"{rel} : {len(src.splitlines())} -> {len(out.splitlines())} lignes ; patch {patch}")
