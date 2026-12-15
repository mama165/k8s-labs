# Lab 1 - Pods : recree un cluster kind vierge et prepare les namespaces q1 a q6
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "Suppression de l'ancien cluster 'lab' (s'il existe)..."
kind delete cluster --name lab

Write-Host "Creation d'un cluster 'lab' vierge..."
kind create cluster --name lab
if ($LASTEXITCODE -ne 0) { Write-Host "Echec de la creation du cluster" -ForegroundColor Red; exit 1 }

Write-Host "Preparation des questions..."
kubectl apply -f (Join-Path $here 'manifests')

Write-Host ""
Write-Host "Lab 1 pret. Ouvre questions.md et commence par la question 1." -ForegroundColor Green
