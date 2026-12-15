# Remet une seule question a zero. Exemple : .\reset.ps1 q4
param([Parameter(Mandatory = $true)][string]$Q)
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$file = Join-Path $here "manifests\$Q.yaml"
if (-not (Test-Path $file)) { Write-Host "Question inconnue : $Q" -ForegroundColor Red; exit 1 }

kubectl delete namespace $Q --wait=true
kubectl apply -f $file
Write-Host "Question $Q remise a zero." -ForegroundColor Green
