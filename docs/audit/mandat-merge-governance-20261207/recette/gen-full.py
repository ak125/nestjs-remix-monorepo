#!/usr/bin/env python3
"""Diff unifié applicable par `git apply` entre le fichier de base et un candidat complet écrit hors
chemin gardé. usage : gen-full.py <base_root> <rel_path> <candidat> <patch>"""
import difflib, sys

base_root, rel, cand, patch = sys.argv[1:5]
src = open(f"{base_root}/{rel}", encoding="utf8").read()
out = open(cand, encoding="utf8").read()
if not src.endswith("\n") or not out.endswith("\n"):
    sys.exit("fin de fichier sans saut de ligne : non géré")
diff = difflib.unified_diff(src.splitlines(keepends=True), out.splitlines(keepends=True), f"a/{rel}", f"b/{rel}", n=3)
open(patch, "w", encoding="utf8").write(f"diff --git a/{rel} b/{rel}\n" + "".join(diff))
print(f"{rel} : {len(src.splitlines())} -> {len(out.splitlines())} lignes ; patch {patch}")
