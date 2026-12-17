# Verifie le lab 2 : le deploiement 'web' doit etre disponible avec sa sonde corrigee.
$ns = 'lab2'
$script:allOk = $true

function Show($label, $pass) {
    if ($pass) { Write-Host "[OK] $label" -ForegroundColor Green }
    else { Write-Host "[KO] $label" -ForegroundColor Red; $script:allOk = $false }
}

try {
    $d = kubectl get deploy web -n $ns -o json | ConvertFrom-Json
} catch {
    Write-Host "[KO] deployment 'web' introuvable dans $ns" -ForegroundColor Red
    exit 1
}

$available = ($d.status.conditions | Where-Object { $_.type -eq 'Available' }).status
$ready = $d.status.readyReplicas
$probePort = $d.spec.template.spec.containers[0].readinessProbe.httpGet.port
$containerPort = $d.spec.template.spec.containers[0].ports[0].containerPort

Show "deployment disponible (Available=True)" ($available -eq 'True')
Show "3 replicas prets" ($ready -eq 3)
Show "readinessProbe pointe sur le port du conteneur ($containerPort)" ($probePort -eq $containerPort)

if ($allOk) { Write-Host "`nLab 2 valide." -ForegroundColor Green }
else { Write-Host "`nLab 2 non valide : continue le diagnostic." -ForegroundColor Yellow }
