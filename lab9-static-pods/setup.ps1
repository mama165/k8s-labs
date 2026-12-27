# Lab 9 - Pods statiques du control plane : reutilise le cluster 'lab' (le cree avec Calico s'il n'existe pas),
# remet le control plane dans son etat d'origine, nettoie les namespaces des labs precedents,
# puis installe la panne du lab 9. Relancable a tout moment.
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$calicoConfig = Join-Path $here '..\cluster\kind-calico.yaml'
$calicoManifest = 'https://raw.githubusercontent.com/projectcalico/calico/v3.28.2/manifests/calico.yaml'
$cp = 'lab-control-plane'
$manifest = '/etc/kubernetes/manifests/kube-scheduler.yaml'
$backupDir = '/var/lib/lab9'
$backup = "$backupDir/kube-scheduler.yaml.orig"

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

# 1. Sauvegarde du manifeste d'origine (une seule fois), puis restauration pour repartir d'un etat sain
docker exec $cp sh -c "mkdir -p $backupDir && [ -f $backup ] || cp $manifest $backup"
docker exec $cp sh -c "find /etc/kubernetes/manifests -maxdepth 1 -type f ! -name 'etcd.yaml' ! -name 'kube-apiserver.yaml' ! -name 'kube-controller-manager.yaml' ! -name 'kube-scheduler.yaml' -delete"
docker exec $cp sh -c "cp $backup $manifest"
Write-Host "Attente du redemarrage du control plane..."
Start-Sleep -Seconds 15
kubectl wait --for=condition=Ready pod -l component=kube-scheduler -n kube-system --timeout=180s | Out-Null

# 2. Nettoyage des labs precedents
Write-Host "Nettoyage des namespaces des labs precedents et remise a zero du lab 9..."
kubectl delete namespace lab7 lab8 lab9 --ignore-not-found --wait=true
kubectl delete pv pv-archive8 --ignore-not-found --wait=true

# 3. Installation de la panne
docker exec $cp sh -c "sed -i 's#^\(\s*- --kubeconfig=/etc/kubernetes/scheduler\)\.conf\s*$#\1.config#' $manifest"
Start-Sleep -Seconds 10

# 4. L'application du lab
kubectl apply -f (Join-Path $here 'manifests')

Write-Host ""
Write-Host "Lab 9 pret. Ouvre questions.md." -ForegroundColor Green
Write-Host "(Les pods de app9 ne demarreront pas tout de suite : c'est le point de depart du lab.)" -ForegroundColor DarkGray
