# Mandat HY — gestes de l'owner

Bloc pour le poste (`C:\Users\Marwane\am-patches`, Windows PowerShell). Il est en ASCII, sans `&&`,
s'arrête au premier échec et se colle d'un seul tenant. **Il n'a pas été exécuté sur le DEV** :
PowerShell n'y est pas installé.

## 1. Commiter et pousser les patches

Préalable : la PR du module est fusionnée. Les patches sont alors dans `main`, et le 05 trouve sa base.
Le commit est signé si la signature est réglée sur le poste ; la dernière ligne affiche l'état de la
signature (« G » ou « U » = signé, « N » = non signé, « E » = signature non vérifiable sur le poste).

```powershell
& {
  $R = 'C:\Users\Marwane\am-patches'
  $D = Join-Path $R 'docs\audit\mandat-hy-train-app\patches'
  $B = 'feat/merge-train-hy-activation'
  $M = 'feat(ci): train de fusion par l App, accord lie au diff (mandat HY)'
  $L = @(
    @('01-circuits-accord-reporte.patch', '1b3355321a2e8e2ce252762516397c9fe368444ef90065100402c40db24cd0fc'),
    @('02-relais-accord-reporte.patch', 'b9bd4940cefbb65186de362757b6efc448b5191ce23195307b12c674b0e946cb'),
    @('03-merge-train.patch', '36547bd60f37ca94badfeb7e2593b19c9795850285b6d5245923098a86c08d39'),
    @('04-codeowners-module.patch', '9f47633faa2dec3b405261bb4e543b9c0b8d6326518b3425b77892b036f7b964'),
    @('05-tests-workflows.patch', 'a3b547d8d53aa73d006ec883290b0ea94fb110c69cc001839dd6140ee9434bfa')
  )
  git -C $R fetch origin
  if ($LASTEXITCODE -ne 0) { Write-Host 'ARRET : fetch'; return }
  git -C $R switch -c $B origin/main
  if ($LASTEXITCODE -ne 0) { Write-Host 'ARRET : switch'; return }
  foreach ($e in $L) {
    $P = Join-Path $D $e[0]
    if (-not (Test-Path -LiteralPath $P)) { Write-Host ('ARRET : absent : ' + $e[0]); return }
    $h = (Get-FileHash -Algorithm SHA256 -LiteralPath $P).Hash.ToLower()
    if ($h -ne $e[1]) { Write-Host ('ARRET : sha256 different : ' + $e[0]); return }
    git -C $R apply --index --check $P
    if ($LASTEXITCODE -ne 0) { Write-Host ('ARRET : apply --check : ' + $e[0]); return }
    git -C $R apply --index $P
    if ($LASTEXITCODE -ne 0) { Write-Host ('ARRET : apply : ' + $e[0]); return }
  }
  git -C $R commit -S -m $M -- .github/workflows/merge-circuits.yml .github/workflows/merge-circuits-relais.yml .github/workflows/merge-train.yml .github/CODEOWNERS scripts/ci/merge-circuit.test.mjs
  if ($LASTEXITCODE -ne 0) { Write-Host 'ARRET : commit'; return }
  git -C $R push -u origin $B
  if ($LASTEXITCODE -ne 0) { Write-Host 'ARRET : push'; return }
  git -C $R log -1 --format='%H %G?'
  Write-Host ('OK : branche poussee : ' + $B)
}
```

## 2. Ouvrir, approuver et fusionner la PR des patches

- Ouverture par une session agent, pour que l'owner puisse approuver : l'auteur d'une PR ne peut pas
  approuver la sienne.
- Circuit élevé : approbation sur la tête. **Sa fusion met le train en service.**

## 3. Première mise à jour

```bash
gh run list -R ak125/nestjs-remix-monorepo --workflow merge-train.yml --limit 5
gh run view <id> -R ak125/nestjs-remix-monorepo
```

À constater, sur une PR approuvée et en retard : le plan la choisit, l'App la met à jour, le circuit
tourne sur la nouvelle tête et garde l'accord, l'App arme, GitHub fusionne. Puis, sur une PR approuvée
à laquelle on ajoute un commit : l'accord est annulé et le check du circuit reste rouge.

La permission `workflows` de l'App n'est à examiner que si une PR sort avec un refus de GitHub.

## 4. Arrêt

```bash
gh workflow disable merge-train.yml -R ak125/nestjs-remix-monorepo
```

Ce geste arrête les mises à jour. La règle d'accord reporté reste dans les circuits ; pour la retirer
aussi, annuler le commit des patches par une PR.

## 5. Après l'activation

Une session régénère `audit/runtime-entrypoints.json` (`npm run audit:inventory`) dans une PR à part.
