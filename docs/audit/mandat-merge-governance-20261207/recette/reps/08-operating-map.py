R = [
("""          - { workflow: ".github/workflows/dependency-graph-validate.yml" }
        evidence:
          - { path: "scripts/ci/merge-circuit.mjs" }
""",
"""          - { workflow: ".github/workflows/dependency-graph-validate.yml" }
        skills: ["code-review"]
        evidence:
          - { path: "scripts/ci/merge-circuit.mjs" }
          - { path: "scripts/ci/merge-circuit.test.mjs" }
          - { path: "docs/audit/mandat-merge-governance-20261207/rapport.md" }
        decisions: [72, 91, 120, 132]
        gaps:
          - "Aucun producteur d'attestation de l'identité de développement : moyen et élevé restent HOLD (AUTHOR_PROVENANCE_UNATTESTED) et « 🚦 Circuit de fusion » reste rouge, GO Claude compris."
          - "Aucune deuxième revue automatique d'un autre fournisseur sur la tête : le contrôleur Codex relit après fusion, en lecture seule, sans transport authentifié vers Actions."
          - "Candidat simulation seule du mandat merge-governance 2026-12-07 : aucun workflow n'arme ni ne désarme l'auto-fusion, quel que soit MERGE_ADMISSION_MODE ; l'activation exige une nouvelle décision de l'owner."
"""),
("""          - { workflow: ".github/workflows/dependency-registry-freshness.yml" }
        evidence:
          - { path: ".github/workflows/dependency-family-bump.yml" }
""",
"""          - { workflow: ".github/workflows/dependency-registry-freshness.yml" }
        evidence:
          - { path: ".github/workflows/dependency-family-bump.yml" }
        gaps:
          - "dependabot-auto-merge.yml classe seulement (candidat 2026-12-07) : une PR Dependabot n'est plus armée par ce workflow et suit le circuit de fusion P20 (fonction governance.merge-circuits)."
"""),
]
