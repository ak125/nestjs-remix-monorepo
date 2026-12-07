# v2 « simulation seule » : plus aucune voie autonome d'armement, dans aucun mode. La PR de
# self-heal reste ouverte par l'App (producteur normal : push sur main, planification, lancement
# manuel ; jamais un événement de PR), puis suit le circuit de fusion commun.
R = [
("""# The freshness gates DETECT the resulting drift but don't repair it, and neither
# is a REQUIRED status check, so drift can reach main ("green but wrong"). This
# workflow closes the source->projection loop by regenerating the two projections
# and landing them via an auto-merged PR. Ref audit §3.1.
""",
"""# The freshness gates DETECT the resulting drift but don't repair it, and neither
# is a REQUIRED status check, so drift can reach main ("green but wrong"). This
# workflow closes the source->projection loop by regenerating the two projections
# and proposing them in a PR. Ref audit §3.1.
#
# NO AUTO-MERGE (decision of 2026-12-07, merge-governance mandate, "simulation only"
# candidate): this workflow never arms auto-merge, whatever MERGE_ADMISSION_MODE holds
# (absent, observation, simulation, invalid or `enforce`). Its PR follows the common merge
# circuit (merge-circuits.yml); arming is not delegated to any workflow.
"""),
("""# checks never run and it can never merge. The fix is a GitHub App identity: a PR
# opened with an App installation token DOES trigger CI, its freshness gates go
# GREEN (the PR carries the fresh projections), the 13 required checks pass
# (JSON-only diff), and native auto-merge lands it — no branch-protection bypass
# needed, least privilege.
""",
"""# checks never run and it can never merge. The fix is a GitHub App identity: a PR
# opened with an App installation token DOES trigger CI, its freshness gates go
# GREEN (the PR carries the fresh projections) and the 13 required checks pass
# (JSON-only diff) — no branch-protection bypass needed, least privilege.
"""),
("""# "Allow auto-merge" must stay enabled in repo settings (already used here).
""",
""),
("""# Least privilege: the workflow's own token only reads (checkout). All writes
# (open PR, enable auto-merge) use the short-lived GitHub App installation token.
""",
"""# Least privilege: the workflow's own token only reads (checkout). The only write
# (open/update the PR) uses the short-lived GitHub App installation token.
"""),
("""    name: Regenerate deps.json + modernization inventory, open auto-merge PR
""",
"""    name: Regenerate deps.json + modernization inventory, open self-heal PR
"""),
("""      # ---- Identity available: open (or update) an auto-merged self-heal PR ----
""",
"""      # ---- Identity available: open (or update) the self-heal PR (never armed) ----
"""),
("""            Deterministic, scope-guarded (4 files), derived from `package.json`
            (ADR-058/062) — safe to auto-merge.
""",
"""            Deterministic, scope-guarded (4 files), derived from `package.json`
            (ADR-058/062). Not armed for auto-merge: it follows the common merge circuit.
"""),
("""      - name: Enable auto-merge on the self-heal PR
        if: steps.cpr.outputs.pull-request-number != '' && steps.identity.outputs.mode != 'none'
        env:
          GH_TOKEN: ${{ steps.app-token.outputs.token || secrets.SELF_HEAL_TOKEN }}
          PR_NUMBER: ${{ steps.cpr.outputs.pull-request-number }}
        run: gh pr merge "$PR_NUMBER" --auto --squash

""",
""),
]
