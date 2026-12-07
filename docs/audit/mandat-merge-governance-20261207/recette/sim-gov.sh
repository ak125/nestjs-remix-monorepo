#!/usr/bin/env bash
# Skills et carte des départements (patches 07, 08) dans un arbre complet jetable extrait de LOT
# (dépôt sans remote, hooks désactivés) : projection skills.registry.json régénérée par le script
# du dépôt et ajoutée au patch 07, puis contrôles du dépôt (mêmes commandes que la CI).
set -uo pipefail
. "$(dirname "$0")/commun.sh"
P=$M/patches; S=$M/sortie; F=$M/simulation/full
rm -rf "$F"; mkdir -p "$F"
git -C "$REPO" archive "$LOT" | tar -x -C "$F"
git -C "$F" init -q
git -C "$F" -c core.hooksPath=/dev/null add -A
git -C "$F" -c core.hooksPath=/dev/null -c user.name=simulation -c user.email=simulation@invalid commit -q -m "lot $LOT"
echo "arbre complet : $(git -C "$F" log --oneline -1) ; remotes : $(git -C "$F" remote -v | wc -l)"
git -C "$F" apply "$S/07a.patch" "$S/07b.patch" "$P/08-carte-departements.patch"; echo "apply 07a 07b 08 rc=$?"
( cd "$F" && NODE_PATH=$NM node scripts/governance/build-skills-registry.js > "$S/build-skills-registry.txt" 2>&1 )
echo "build-skills-registry rc=$? ($(tail -1 "$S/build-skills-registry.txt"))"
git -C "$F" diff -- .spec/00-canon/ai-registry/skills.registry.json > "$S/07c.patch"
cat "$S/07a.patch" "$S/07b.patch" "$S/07c.patch" > "$P/07-skills-revue.patch"
echo "projection registre : $(grep -c '^[-+] ' "$S/07c.patch") lignes changées"
echo "== fichiers modifiés dans l'arbre complet"; git -C "$F" status --porcelain
cd "$F" || exit 2
echo "== build-skills-registry --check"; NODE_PATH=$NM node scripts/governance/build-skills-registry.js --check; echo "rc=$?"
echo "== validate-skills-frontmatter --json"; NODE_PATH=$NM node scripts/governance/validate-skills-frontmatter.js --json > "$S/skills-report.json"; echo "rc=$?"
jq -c '{ok, totalSkills, failureCount}' "$S/skills-report.json"
jq -c '[.. | objects | select(has("path") and (.path|tostring|test("code-(auto-)?review")))] | .[0:2]' "$S/skills-report.json" | cut -c1-400
echo "== validate-agent-operating-map --contracts"; NODE_PATH=$NM node scripts/governance/validate-agent-operating-map.js --contracts > "$S/carte-contracts.txt" 2>&1; echo "rc=$?"
grep -E "governance|runtime|ERROR|error|✗|refus" "$S/carte-contracts.txt" | head -20
echo "== validate-agent-operating-map --self-test"; NODE_PATH=$NM node scripts/governance/validate-agent-operating-map.js --self-test > "$S/carte-self-test.txt" 2>&1; echo "rc=$?"
tail -3 "$S/carte-self-test.txt"
echo "== build-command-center-snapshot --check"; NODE_PATH=$NM node scripts/governance/build-command-center-snapshot.js --check; echo "rc=$?"
