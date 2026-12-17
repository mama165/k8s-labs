# Verifie les questions faisables automatiquement. Exemple : .\check.ps1   ou   .\check.ps1 q4
param([string]$Q = 'all')

function Get-K([string]$ns, [string]$pod, [string]$path) {
    $v = kubectl get pod $pod -n $ns -o "jsonpath=$path" 2>$null
    if ($LASTEXITCODE -ne 0) { return $null }
    return "$v"
}

function Show([string]$name, [bool]$ok, [string]$hint) {
    if ($ok) { Write-Host "[OK] $name" -ForegroundColor Green }
    else     { Write-Host "[KO] $name -> $hint" -ForegroundColor Red }
}

# Verifie qu'un pod existe, est Running, que tous ses conteneurs sont prets et qu'il ne redemarre pas
function Check-Healthy([string]$q, [string]$ns, [string]$pod) {
    $phase = Get-K $ns $pod '{.status.phase}'
    if ($null -eq $phase) { Show "$q : pod $pod existe" $false "pod introuvable dans le namespace $ns"; return }
    $ready = Get-K $ns $pod '{.status.containerStatuses[*].ready}'
    $restarts = Get-K $ns $pod '{.status.containerStatuses[*].restartCount}'
    $allReady = ($ready -ne '') -and (($ready -split ' ') -notcontains 'false')
    $noRestart = ($restarts -ne '') -and ((($restarts -split ' ') | Where-Object { [int]$_ -gt 0 }).Count -eq 0)
    Show "$q : pod $pod en Running" ($phase -eq 'Running') "phase : '$phase' (regarde k describe po $pod -n $ns)"
    Show "$q : conteneurs de $pod prets" $allReady "ready : '$ready'"
    # Un redemarrage ancien n'est pas une erreur en soi (veille du PC, redemarrage de Docker, changement d'image) :
    # on le signale sans le compter comme un echec, la sante actuelle etant verifiee par Running + prets
    if ($noRestart) { Write-Host "[OK] $q : $pod n'a jamais redemarre" -ForegroundColor Green }
    else { Write-Host "[!!] $q : $pod a redemarre $restarts fois -> regarde Last State dans k describe po $pod -n $ns" -ForegroundColor Yellow }
}

if ($Q -in 'all', 'q1') {
    $img = Get-K 'q1' 'web' '{.spec.containers[0].image}'
    Show 'q1 : pod web avec nginx:1.27' ($img -eq 'nginx:1.27') "image trouvee : '$img'"
    Check-Healthy 'q1' 'q1' 'web'
}

if ($Q -in 'all', 'q3') {
    $img = Get-K 'q3' 'api' '{.spec.containers[0].image}'
    $label = Get-K 'q3' 'api' '{.metadata.labels.app}'
    $port = Get-K 'q3' 'api' '{.spec.containers[0].ports[0].containerPort}'
    Show 'q3 : pod api avec httpd:2.4' ($img -eq 'httpd:2.4') "image trouvee : '$img'"
    Show 'q3 : label app=api' ($label -eq 'api') "label app : '$label'"
    Show 'q3 : containerPort 80 declare' ($port -eq '80') "containerPort : '$port'"
    Check-Healthy 'q3' 'q3' 'api'

    $file = Join-Path (Get-Location) 'q3-api.yaml'
    if (Test-Path $file) {
        $content = Get-Content $file -Raw
        Show 'q3 : fichier q3-api.yaml present' $true ''
        Show 'q3 : le fichier contient containerPort: 80' ($content -match 'containerPort:\s*80') "port absent du fichier : le pod a-t-il ete cree depuis ce fichier ?"
        Show 'q3 : le fichier contient le label app: api' ($content -match 'app:\s*api') "label absent du fichier"
        Show 'q3 : le fichier ne contient pas de status' (-not ($content -match '(?m)^status:\s*$')) "un manifeste ecrit a la main ne devrait pas contenir de status rempli"
    } else {
        Show 'q3 : fichier q3-api.yaml present' $false "lance check.ps1 depuis le dossier du lab, avec le fichier dedans"
    }
}

if ($Q -in 'all', 'q4') {
    $img = Get-K 'q4' 'broken' '{.spec.containers[0].image}'
    Show 'q4 : pod broken corrige (nginx:1.27)' ($img -eq 'nginx:1.27') "image actuelle : '$img'"
    Check-Healthy 'q4' 'q4' 'broken'
}

if ($Q -in 'all', 'q5') {
    # Lecture sans filtre JSONPath : Windows PowerShell 5.1 retire les guillemets doubles passes a kubectl
    $envNames = (Get-K 'q5' 'crash' '{.spec.containers[0].env[*].name}') -split ' '
    $envValues = (Get-K 'q5' 'crash' '{.spec.containers[0].env[*].value}') -split ' '
    $cfg = ''
    for ($i = 0; $i -lt $envNames.Count; $i++) { if ($envNames[$i] -eq 'CONFIG') { $cfg = $envValues[$i] } }
    Show 'q5 : variable CONFIG=prod definie' ($cfg -eq 'prod') "CONFIG : '$cfg'"
    Check-Healthy 'q5' 'q5' 'crash'
    $logs = kubectl logs crash -n q5 2>$null
    Show 'q5 : le programme demarre avec CONFIG=prod' ("$logs" -match 'CONFIG=prod') "logs : '$logs'"
}

if ($Q -in 'all', 'q6') {
    $names = Get-K 'q6' 'duo' '{.spec.containers[*].name}'
    $images = Get-K 'q6' 'duo' '{.spec.containers[*].image}'
    $count = if ($names) { ($names -split ' ').Count } else { 0 }
    Show 'q6 : pod duo avec 2 conteneurs' ($count -eq 2) "conteneurs : '$names'"
    Show 'q6 : conteneurs web et outil' (($names -split ' ') -contains 'web' -and ($names -split ' ') -contains 'outil') "noms : '$names'"
    Show 'q6 : images nginx:1.27 et busybox:1.36' (($images -split ' ') -contains 'nginx:1.27' -and ($images -split ' ') -contains 'busybox:1.36') "images : '$images'"
    Check-Healthy 'q6' 'q6' 'duo'
    if ($count -eq 2) {
        $page = kubectl exec duo -n q6 -c outil -- wget -qO- http://localhost 2>$null
        Show 'q6 : outil joint nginx via localhost' ("$page" -match 'Welcome to nginx') "la page nginx n'a pas ete recue depuis le conteneur outil"
    }
}