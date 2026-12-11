#!/usr/bin/env bash
# Régénère les patches 02-08 sous $MG_DIR/patches à partir des sources de la recette
# ($MG_DIR/reps, $MG_DIR/candidats), sur la base BASE (chemins gardés : jamais écrits, le patch
# est produit hors du chemin gardé puis prouvé par apply-check).
#   02, 03, 04a : candidats complets (gen-full) ; 04b, 04c, 05-08 : remplacements (gen-patch).
#   07 : la projection skills.registry.json est ajoutée par sim-gov.sh (script du dépôt).
set -euo pipefail
. "$(dirname "$0")/commun.sh"
R=$M/reps; C=$M/candidats; P=$M/patches; S=$M/sortie
mkdir -p "$P" "$S"
bash "$M/sim-wf-init.sh" "$REPO" "$BASE" >/dev/null
B=$M/simulation/wf
python3 -I "$M/gen-full.py" "$B" $W/merge-circuits.yml "$C/merge-circuits.yml.candidat" "$P/02-merge-circuits.patch"
python3 -I "$M/gen-full.py" "$B" $W/merge-circuits-relais.yml "$C/merge-circuits-relais.yml.candidat" "$P/03-relais.patch"
python3 -I "$M/gen-full.py" "$B" $W/dependabot-auto-merge.yml "$C/dependabot-auto-merge.yml.candidat" "$S/04a.patch"
python3 -I "$M/gen-patch.py" "$B" $W/registry-deps-self-heal.yml "$R/04b-registry-self-heal.py" "$S/registry-deps-self-heal.yml" "$S/04b.patch"
python3 -I "$M/gen-patch.py" "$B" $W/dependabot-claude-review.yml "$R/04c-dependabot-claude-review.py" "$S/dependabot-claude-review.yml" "$S/04c.patch"
cat "$S/04a.patch" "$S/04b.patch" "$S/04c.patch" > "$P/04-chemins-alternatifs.patch"
python3 -I "$M/gen-patch.py" "$B" scripts/ci/merge-circuit.test.mjs "$R/05-tests.py" "$S/merge-circuit.test.mjs" "$P/05-tests-workflows.patch"
# Journal, skills et carte : extraits de BASE (lecture des objets git, aucun checkout).
D=$M/simulation/docs
rm -rf "$D"; mkdir -p "$D"
git -C "$REPO" archive "$BASE" .claude/governance/journal-des-principes.md .claude/skills/code-review/SKILL.md \
  .claude/skills/code-auto-review/SKILL.md .spec/00-canon/ai-registry/agent-operating-map.yaml | tar -x -C "$D"
python3 -I "$M/gen-patch.py" "$D" .claude/governance/journal-des-principes.md "$R/06-journal.py" "$S/journal-des-principes.md" "$P/06-journal-p20-p22.patch"
python3 -I "$M/gen-patch.py" "$D" .claude/skills/code-review/SKILL.md "$R/07a-skill-code-review.py" "$S/code-review.SKILL.md" "$S/07a.patch"
python3 -I "$M/gen-patch.py" "$D" .claude/skills/code-auto-review/SKILL.md "$R/07b-skill-code-auto-review.py" "$S/code-auto-review.SKILL.md" "$S/07b.patch"
python3 -I "$M/gen-patch.py" "$D" .spec/00-canon/ai-registry/agent-operating-map.yaml "$R/08-operating-map.py" "$S/agent-operating-map.yaml" "$P/08-carte-departements.patch"
rm -f "$S"/04?.patch
