# Clona (ou atualiza) os projetos reais usados nas práticas para .\apps  (PowerShell)
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
New-Item -ItemType Directory -Force apps | Out-Null
foreach ($repo in "site-darcilene","Fisio-Gestor","simples-estoque","api-atendimento-docimiciliar") {
  if (Test-Path "apps/$repo/.git") { Write-Host ">> atualizando $repo"; git -C "apps/$repo" pull --ff-only }
  else { Write-Host ">> clonando $repo"; git clone --depth 1 "https://github.com/Alessandro-Franca01/$repo.git" "apps/$repo" }
}
