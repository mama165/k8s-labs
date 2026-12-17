# Lab 2 - Deployments : recree un cluster kind a deux noeuds et deploie 'web' dans le namespace lab2
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$config = Join-Path $here '..\cluster\kind-2nodes.yaml'

Write-Host "Suppression de l'ancien cluster 'lab' (s'il existe)..."
kind delete cluster --name lab

Write-Host "Creation d'un cluster 'lab' a deux noeuds..."
kind create cluster --name lab --config $config
if ($LASTEXITCODE -ne 0) { Write-Host "Echec de la creation du cluster" -ForegroundColor Red; exit 1 }

Write-Host "Preparation du lab..."
kubectl apply -f (Join-Path $here 'manifests')

Write-Host ""
Write-Host "Lab 2 pret. Ouvre questions.md et commence par la question 1." -ForegroundColor Green
