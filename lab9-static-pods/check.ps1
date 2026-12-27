# Verifie le lab 9 : le composant du control plane en panne doit tourner a nouveau,
# les pods de app9 doivent etre places et disponibles, et le dossier des manifestes statiques doit etre propre.
$ns = 'lab9'
$cp = 'lab-control-plane'
$script:allOk = $true

function Show($label, $pass) {
    if ($pass) { Write-Host "[OK] $label" -ForegroundColor Green }
    else { Write-Host "[KO] $label" -ForegroundColor Red; $script:allOk = $false }
}

# 1. Tous les pods statiques du control plane sont prets
foreach ($c in 'etcd', 'kube-apiserver', 'kube-controller-manager', 'kube-scheduler') {
    $ready = kubectl get pod -n kube-system -l component=$c -o jsonpath='{.items[0].status.containerStatuses[0].ready}' 2>$null
    Show "le pod statique $c est pret" ("$ready" -eq 'true')
}

# 2. Les pods de l'application sont places sur un noeud et disponibles
$avail = kubectl get deploy app9 -n $ns -o jsonpath='{.status.availableReplicas}' 2>$null
Show "le deploiement app9 a ses 2 repliques disponibles" ("$avail" -eq '2')

# 3. Le dossier des manifestes statiques ne contient que les quatre fichiers attendus
$files = @(docker exec $cp sh -c "ls -1 /etc/kubernetes/manifests" 2>$null)
$expected = @('etcd.yaml', 'kube-apiserver.yaml', 'kube-controller-manager.yaml', 'kube-scheduler.yaml')
$extra = @($files | Where-Object { $_ -and ($expected -notcontains $_) })
$missing = @($expected | Where-Object { $files -notcontains $_ })
Show "le dossier des manifestes statiques contient exactement les 4 fichiers attendus" (($extra.Count -eq 0) -and ($missing.Count -eq 0))

if ($allOk) { Write-Host "`nLab 9 valide." -ForegroundColor Green }
else { Write-Host "`nLab 9 non valide : continue l'enquete." -ForegroundColor Yellow }
