# Lab 3 - Services : reutilise le cluster 'lab' a deux noeuds (le cree si besoin) et remet le lab a zero.
# Peut etre relance a tout moment pour repartir de l'etat initial.
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$config = Join-Path $here '..\cluster\kind-2nodes.yaml'

$clusters = @(kind get clusters 2>$null)
if ($clusters -notcontains 'lab') {
    Write-Host "Cluster 'lab' absent : creation a deux noeuds..."
    kind create cluster --name lab --config $config
    if ($LASTEXITCODE -ne 0) { Write-Host "Echec de la creation du cluster" -ForegroundColor Red; exit 1 }
}

kubectl config use-context kind-lab | Out-Null
$nodes = @(kubectl get nodes --no-headers 2>$null)
if ($nodes.Count -lt 2) {
    Write-Host "Le cluster 'lab' n'a pas deux noeuds : recreation..."
    kind delete cluster --name lab
    kind create cluster --name lab --config $config
    if ($LASTEXITCODE -ne 0) { Write-Host "Echec de la creation du cluster" -ForegroundColor Red; exit 1 }
}

Write-Host "Remise a zero des namespaces lab3 et front..."
kubectl delete namespace lab3 front --ignore-not-found --wait=true
kubectl apply -f (Join-Path $here 'manifests')

Write-Host ""
Write-Host "Lab 3 pret. Ouvre questions.md." -ForegroundColor Green
