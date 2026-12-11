# v2 « simulation seule » : revue en lecture seule, verdict au résumé du run ; ni approbation,
# ni fusion, ni armement, ni commentaire, ni étiquette, dans aucun mode.
R = [
("""# Pour les patches / dev-minors / GitHub Actions, le job se skip et laisse
# l'auto-merge déterministe faire son travail.
""",
"""# Pour les patches / dev-minors / GitHub Actions, le job se skip : ces classes n'arment plus
# rien (dependabot-auto-merge.yml, décision du 2026-12-07) et suivent le circuit de fusion commun.
"""),
("""            echo "✅ Bump couvert par dependabot-auto-merge.yml — Claude review skipped."
""",
"""            echo "✅ Classe déterministe (dependabot-auto-merge.yml, résumé seul) — Claude review skipped."
"""),
("""#   - vars.CLAUDE_REVIEW_DRY_RUN  : commenter sans merger (true|false)
""",
"""# Décision du 2026-12-07 (mandat merge-governance, candidat « simulation seule ») : cette revue
# est en lecture seule. Elle n'approuve, ne fusionne, n'arme, ne commente ni n'étiquette rien ;
# son verdict est écrit au résumé du run. Jeton du workflow en lecture, passé explicitement à
# l'action (aucune permission id-token : pas d'autre jeton). vars.CLAUDE_REVIEW_DRY_RUN n'est plus
# lue. Une approbation par un bot n'est pas une preuve d'admission.
"""),
("""permissions:
  contents: read
  pull-requests: write
""",
"""permissions:
  contents: read
  pull-requests: read
"""),
("""      - name: Claude review
        if: steps.skip-check.outputs.skip == 'false'
        uses: anthropics/claude-code-action@v1
        with:
          claude_code_oauth_token: ${{ secrets.CLAUDE_CODE_OAUTH_TOKEN }}
          allowed_bots: "dependabot[bot]"
          claude_args: "--model claude-opus-5-5"
""",
"""      - name: Claude review
        id: review
        if: steps.skip-check.outputs.skip == 'false'
        continue-on-error: true # panne = verdict HOLD au résumé, jamais une action
        uses: anthropics/claude-code-action@v1
        with:
          claude_code_oauth_token: ${{ secrets.CLAUDE_CODE_OAUTH_TOKEN }}
          github_token: ${{ github.token }}
          allowed_bots: "dependabot[bot]"
          claude_args: >-
            --model claude-opus-5-5
            --allowedTools "Read,Grep,Glob,Bash(gh pr view:*),Bash(gh pr diff:*),Bash(grep:*)"
            --disallowedTools "Edit,Write,MultiEdit,NotebookEdit,WebFetch,WebSearch,Bash(gh pr merge:*),Bash(gh pr review:*),Bash(gh pr comment:*),Bash(gh pr edit:*),Bash(gh api:*)"
            --json-schema '{"type":"object","additionalProperties":false,"required":["verdict","reason"],"properties":{"verdict":{"enum":["GO","HOLD"]},"reason":{"type":"string","minLength":10,"maxLength":600}}}'
"""),
{"from": """            ACTIONS
""",
 "to": """        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
""",
 "new": """            OUTPUT (read-only review: never approve, merge, arm auto-merge, comment or label)
            Return the structured verdict only: `verdict` GO or HOLD, `reason` in one or two
            sentences. The verdict is written to the run summary, never to the PR.
"""},
("""        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
""",
"""        env:
          GH_TOKEN: ${{ github.token }}

      - name: Verdict au résumé (aucune écriture sur la PR)
        if: always() && steps.skip-check.outputs.skip == 'false'
        env:
          CONCLUSION: ${{ steps.review.outputs.conclusion }}
          STRUCTURED: ${{ steps.review.outputs.structured_output }}
        run: |
          set -euo pipefail
          verdict=HOLD
          reason="Revue Claude sans verdict exploitable (conclusion=${CONCLUSION:-absente})."
          if [ "$CONCLUSION" = "success" ] && jq -e . >/dev/null 2>&1 <<<"${STRUCTURED:-null}"; then
            v=$(jq -r '.verdict // ""' <<<"$STRUCTURED")
            r=$(jq -r '.reason // ""' <<<"$STRUCTURED" | tr '\\r\\n' '  ' | sed 's/@/(at)/g' | cut -c1-600)
            if [ "$v" = "GO" ] || [ "$v" = "HOLD" ]; then verdict="$v"; reason="$r"; fi
          fi
          echo "Revue Claude Dependabot : $verdict — $reason (aucune action sur la PR)." | tee -a "$GITHUB_STEP_SUMMARY"
"""),
]
