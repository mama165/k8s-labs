# Lab 10 - Application Go conteneurisee : reutilise le cluster 'lab' (le cree avec Calico s'il n'existe pas),
# nettoie les labs precedents, construit l'image de statusd, la charge dans kind et deploie le lab.
# Relancable a tout moment. Pour repartir de l'etat initial : git restore lab10-go-app, puis relancer.
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$calicoConfig = Join-Path $here '..\cluster\kind-calico.yaml'
$calicoManifest = 'https://raw.githubusercontent.com/projectcalico/calico/v3.28.2/manifests/calico.yaml'
$image = 'statusd:lab10'
$state = Join-Path $here '.lab10-state.json'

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

# Le control plane doit etre sain (le lab 9 a pu laisser le scheduler en panne)
kubectl wait --for=condition=Ready pod -l component=kube-scheduler -n kube-system --timeout=60s *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Le kube-scheduler n'est pas pret : termine ou relance le lab 9 avant celui-ci." -ForegroundColor Red
    exit 1
}

Write-Host "Nettoyage des labs precedents..."
kubectl delete namespace lab7 lab8 lab9 lab10 --ignore-not-found --wait=true
kubectl delete pv pv-archive8 --ignore-not-found --wait=true

Write-Host "Construction de l'image $image..."
docker build -t $image (Join-Path $here 'app')
if ($LASTEXITCODE -ne 0) { Write-Host "Echec du docker build" -ForegroundColor Red; exit 1 }
kind load docker-image $image --name lab
if ($LASTEXITCODE -ne 0) { Write-Host "Echec du chargement de l'image dans kind" -ForegroundColor Red; exit 1 }

$imageId = (docker image inspect $image --format '{{.Id}}')
@{ start = (Get-Date).ToString('o'); imageId = $imageId } | ConvertTo-Json | Set-Content -Encoding utf8 $state

kubectl apply -f (Join-Path $here 'manifests')
kubectl rollout status deploy/echo10 -n lab10 --timeout=120s | Out-Null

Write-Host ""
Write-Host "Lab 10 pret. Ouvre questions.md : le chrono de 30 minutes demarre maintenant ($(Get-Date -Format 'HH:mm'))." -ForegroundColor Green
