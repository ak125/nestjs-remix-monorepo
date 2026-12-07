#!/usr/bin/env bash
# Patch 06 du journal (v2 simulation seule) hors chemin gardé (refus 5 déjà consigné), puis contrôle
# d'application sur 02daca6a8 (index temporaire ; le journal est inchangé depuis 1987098ab).
set -euo pipefail
M=/tmp/mg-20261207
WT=/opt/automecanik/app/.claude/worktrees/merge-governance-20261207
python3 -I $M/gen-patch.py "$WT" .claude/governance/journal-des-principes.md $M/reps/06-journal.py $M/candidats/journal-des-principes.md.candidat $M/patches/06-journal-p20-p22.patch
bash $M/apply-check.sh "$WT" 02daca6a8 $M/patches/06-journal-p20-p22.patch > $M/patches/06-apply-check.txt 2>&1
echo "apply-check rc=$?"; tail -2 $M/patches/06-apply-check.txt
sha256sum $M/patches/06-journal-p20-p22.patch
