# Lab 6 - Noeud et kubelet : reutilise le cluster 'lab' a deux noeuds (le cree si besoin),
# nettoie les namespaces des labs precedents et remet le lab 6 a zero.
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

Write-Host "Nettoyage des namespaces des labs precedents et remise a zero du lab 6..."
kubectl delete namespace lab2 lab3 front lab4 lab5 lab6 --ignore-not-found --wait=true
docker exec lab-worker systemctl start kubelet 2>$null | Out-Null
docker exec lab-worker rm -f /etc/kubernetes/manifests/lab6-static.yaml 2>$null | Out-Null
docker exec lab-worker rm -rf /etc/lab6-agent 2>$null | Out-Null
kubectl apply -f (Join-Path $here 'manifests')
docker cp (Join-Path $here 'static\lab6-static.yaml') lab-worker:/etc/kubernetes/manifests/lab6-static.yaml | Out-Null
docker exec lab-worker systemctl stop kubelet | Out-Null

Write-Host ""
Write-Host "Lab 6 pret. Ouvre questions.md." -ForegroundColor Green
