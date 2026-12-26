# Lab 8 - Stockage : prepare le cluster 'lab' (le cree avec Calico s'il n'existe pas),
# nettoie les namespaces lab7 et lab8 et le PV de l'archive, puis remet le lab 8 a zero.
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$calicoConfig = Join-Path $here '..\cluster\kind-calico.yaml'
$calicoManifest = 'https://raw.githubusercontent.com/projectcalico/calico/v3.28.2/manifests/calico.yaml'

$clusters = @(kind get clusters 2>$null)
if ($clusters -notcontains 'lab') {
    Write-Host "Creation du cluster 'lab' (avec Calico)..." -ForegroundColor Yellow
    kind create cluster --name lab --config $calicoConfig
    if ($LASTEXITCODE -ne 0) { Write-Host "Echec de la creation du cluster" -ForegroundColor Red; exit 1 }
    kubectl config use-context kind-lab | Out-Null
    kubectl apply -f $calicoManifest
    kubectl rollout status ds/calico-node -n kube-system --timeout=300s
    kubectl wait --for=condition=Ready nodes --all --timeout=300s
}
kubectl config use-context kind-lab | Out-Null

Write-Host "Nettoyage des namespaces lab7 et lab8, et du PV de l'archive..."
kubectl delete namespace lab7 lab8 --ignore-not-found --wait=true
kubectl delete pv pv-archive8 --ignore-not-found --wait=true
kubectl apply -f (Join-Path $here 'manifests')
kubectl rollout status deploy/app8 -n lab8 --timeout=60s 2>$null

Write-Host ""
Write-Host "Lab 8 pret. Ouvre questions.md." -ForegroundColor Green
Write-Host "(app8 ne sera pas disponible tout de suite : c'est normal, c'est le point de depart du lab.)" -ForegroundColor DarkGray
