# apply-rulesets.ps1
# Actualiza (PUT) los rulesets existentes. Usar POST crearia duplicados.

$REPO = "UltrangLabs/Tracknner"
$API_VERSION = "2022-11-28"

$CORE_RULESET_ID = 25839061
$PHASE_RULESET_ID = 25839062

Write-Host "Actualizando ruleset para ramas Core (Production y Develop)..." -ForegroundColor Cyan
gh api `
  --method PUT `
  -H "Accept: application/vnd.github+json" `
  -H "X-GitHub-Api-Version: $API_VERSION" `
  /repos/$REPO/rulesets/$CORE_RULESET_ID `
  --input (Join-Path $PSScriptRoot "ruleset-core.json")

Write-Host "Actualizando ruleset para ramas de Fase..." -ForegroundColor Cyan
gh api `
  --method PUT `
  -H "Accept: application/vnd.github+json" `
  -H "X-GitHub-Api-Version: $API_VERSION" `
  /repos/$REPO/rulesets/$PHASE_RULESET_ID `
  --input (Join-Path $PSScriptRoot "ruleset-phase.json")

Write-Host "¡Rulesets aplicados con éxito!" -ForegroundColor Green
