# Lab 7 - Reseau : prepare un cluster 'lab' a deux noeuds avec Calico (qui applique les NetworkPolicies),
# nettoie les namespaces des labs precedents et remet le lab 7 a zero.
# ATTENTION : si le cluster 'lab' n'utilise pas Calico, il est recree (tout son contenu est perdu).
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$calicoConfig = Join-Path $here '..\cluster\kind-calico.yaml'
$calicoManifest = 'https://raw.githubusercontent.com/projectcalico/calico/v3.28.2/manifests/calico.yaml'

$clusters = @(kind get clusters 2>$null)
$hasCluster = $clusters -contains 'lab'
$hasCalico = $false
if ($hasCluster) {
    kubectl config use-context kind-lab | Out-Null
    $ds = kubectl get ds calico-node -n kube-system --ignore-not-found -o name 2>$null
    $hasCalico = [bool]$ds
}

if (-not $hasCalico) {
    if ($hasCluster) {
        Write-Host "Le cluster 'lab' n'utilise pas Calico : il est recree pour le lab 7..." -ForegroundColor Yellow
        kind delete cluster --name lab
    }
    kind create cluster --name lab --config $calicoConfig
    if ($LASTEXITCODE -ne 0) { Write-Host "Echec de la creation du cluster" -ForegroundColor Red; exit 1 }
    kubectl config use-context kind-lab | Out-Null
    kubectl apply -f $calicoManifest
    kubectl rollout status ds/calico-node -n kube-system --timeout=300s
    kubectl wait --for=condition=Ready nodes --all --timeout=300s
}

Write-Host "Nettoyage des namespaces des labs precedents et remise a zero du lab 7..."
kubectl delete namespace lab2 lab3 front lab4 lab5 lab6 lab7 --ignore-not-found --wait=true
kubectl apply -f (Join-Path $here 'manifests')
kubectl rollout status deploy/api7 -n lab7 --timeout=120s
kubectl rollout status deploy/db7 -n lab7 --timeout=120s
kubectl rollout status deploy/client7 -n lab7 --timeout=120s

Write-Host ""
Write-Host "Lab 7 pret. Ouvre questions.md." -ForegroundColor Green
