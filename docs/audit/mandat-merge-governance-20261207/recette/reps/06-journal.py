R = [
("""  - **Élevé** : revue approuvante de l'owner enregistrée sur la tête, puis fusion par l'App
    (décision 120 : « Enregistrer la revue approuvante, puis laisser l'App fusionner ; ajouter
    `🚦 Circuit de fusion` aux checks requis de `main`. »). Ce circuit couvre les zones CODEOWNERS,
    tout risque `high`/`critical` de `ownership.yaml` et tout chemin non classé.
""",
"""  - **Élevé** : CI verte, DEUX revues techniques automatiques sur la tête, de fournisseurs
    distincts entre eux et de l'auteur effectif, et les contrôles propres au risque, sans
    approbation humaine systématique (décision du 2026-12-07, qui remplace sur ce point la
    décision 120). Ce circuit couvre les zones CODEOWNERS, tout risque `high`/`critical` de
    `ownership.yaml` et tout chemin non classé. Restent à l'owner, sans généralisation : les zones
    STOP de CLAUDE.md et toute PR qui change le mécanisme de fusion lui-même (protection
    indépendante du mécanisme). Son approbation n'est jamais l'une des deux revues, et elle ne
    rend jamais une porte verte à elle seule.

  Admission (décision du 2026-12-07) : la décision GO/HOLD est celle de
  `scripts/ci/merge-circuit.mjs --admit`, calculée par le relais (`merge-circuits-relais.yml`,
  code de `main`) sur des preuves relues par `--collect` et liées à la PR, à sa tête et à sa base
  exactes, au run et au producteur attendus. Une preuve absente, sautée, neutre, en cours, en
  échec, périmée, d'un autre producteur ou d'un autre job vaut HOLD, pour chacun des contrôles
  requis, `🚦 Circuit de fusion` compris (il est une preuve et n'appelle jamais l'admission). Le
  circuit est recalculé sans étiquette ; une étiquette `circuit:*` double ou contradictoire vaut
  HOLD. Le compte qui ouvre la PR, App comprise, n'est pas une preuve d'identité de développement :
  sans attestation authentifiée de provenance, moyen et élevé restent HOLD. Une PR ne déclare pas
  ses propres preuves : la politique et le code d'admission sont ceux de `main`.

  Simulation seule (décision du 2026-12-07) : aucun workflow n'arme ni ne désarme la fusion
  automatique, n'approuve, n'étiquette ni ne commente une PR, et aucun jeton d'App n'est demandé
  dans la chaîne de PR, quelle que soit la variable `MERGE_ADMISSION_MODE` (absente, invalide,
  observation, simulation ou autre) : le relais écrit l'action simulée au résumé du run, rien
  d'autre. Les voies autonomes d'armement de Dependabot (déterministe et revue Claude) et de
  self-heal sont retirées pour tous les modes. Une PR déjà armée le reste jusqu'à un acte de
  l'owner. L'activation réelle est bloquée ; ses motifs et ses conditions sont dans
  `docs/audit/mandat-merge-governance-20261207/rapport.md`.
"""),
("""  - `🚦 Circuit de fusion` n'est pas un check requis de `main` au relevé ; l'ajouter est un acte
    de l'owner. Le script de la porte ADR-124 et son test sont retirés du dépôt
    (décision 132).
""",
"""  - `🚦 Circuit de fusion` n'est pas un check requis de `main` au relevé ; l'ajouter est un acte
    de l'owner. Le script de la porte ADR-124 et son test sont retirés du dépôt
    (décision 132).
  - Admission du 2026-12-07 : L1 (présent). Code et banc inerte dans
    `scripts/ci/merge-circuit.mjs` et son test ; modifications des workflows (candidat simulation
    seule) et de ce journal en patches remis à l'owner
    (`docs/audit/mandat-merge-governance-20261207/rapport.md`), non appliquées. La porte élevée
    reste rouge tant qu'aucune deuxième revue automatique d'un autre fournisseur n'est produite
    avec un transport authentifié ; en observation réelle, moyen et élevé sont HOLD (provenance
    non attestée). Appliquer les patches retire l'armement automatique du circuit faible et de
    Dependabot aujourd'hui en service.
"""),
("""  (`--match-head-commit`). Le check requis `🧾 DoD self-evaluation present`
""",
"""  (`--match-head-commit`). L'admission du 2026-12-07 (P20) rend périmée toute preuve d'une autre
  tête ou d'une autre base (`STALE_HEAD`, `STALE_BASE`). Le check requis
  `🧾 DoD self-evaluation present`
"""),
]
