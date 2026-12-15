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

if ($Q -in 'all', 'q1') {
    $img = Get-K 'q1' 'web' '{.spec.containers[0].image}'
    $phase = Get-K 'q1' 'web' '{.status.phase}'
    Show 'q1 : pod web avec nginx:1.27' ($img -eq 'nginx:1.27') "image trouvee : '$img'"
    Show 'q1 : pod web en Running' ($phase -eq 'Running') "phase : '$phase'"
}

if ($Q -in 'all', 'q3') {
    $img = Get-K 'q3' 'api' '{.spec.containers[0].image}'
    $label = Get-K 'q3' 'api' '{.metadata.labels.app}'
    $port = Get-K 'q3' 'api' '{.spec.containers[0].ports[0].containerPort}'
    Show 'q3 : pod api avec httpd:2.4' ($img -eq 'httpd:2.4') "image trouvee : '$img'"
    Show 'q3 : label app=api' ($label -eq 'api') "label app : '$label'"
    Show 'q3 : containerPort 80 declare' ($port -eq '80') "containerPort : '$port'"
    Show 'q3 : fichier q3-api.yaml present' (Test-Path (Join-Path (Get-Location) 'q3-api.yaml')) "lance check.ps1 depuis le dossier du lab"
}

if ($Q -in 'all', 'q4') {
    $img = Get-K 'q4' 'broken' '{.spec.containers[0].image}'
    $phase = Get-K 'q4' 'broken' '{.status.phase}'
    Show 'q4 : pod broken corrige (nginx:1.27)' ($img -eq 'nginx:1.27') "image actuelle : '$img'"
    Show 'q4 : pod broken en Running' ($phase -eq 'Running') "phase : '$phase'"
}

if ($Q -in 'all', 'q5') {
    $cfg = Get-K 'q5' 'crash' '{.spec.containers[0].env[?(@.name=="CONFIG")].value}'
    $ready = Get-K 'q5' 'crash' '{.status.containerStatuses[0].ready}'
    Show 'q5 : variable CONFIG=prod definie' ($cfg -eq 'prod') "CONFIG : '$cfg'"
    Show 'q5 : conteneur pret' ($ready -eq 'true') "ready : '$ready'"
}

if ($Q -in 'all', 'q6') {
    $names = Get-K 'q6' 'duo' '{.spec.containers[*].name}'
    $ready = Get-K 'q6' 'duo' '{.status.containerStatuses[*].ready}'
    $count = if ($names) { ($names -split ' ').Count } else { 0 }
    Show 'q6 : pod duo avec 2 conteneurs' ($count -eq 2) "conteneurs : '$names'"
    Show 'q6 : les 2 conteneurs prets' ($ready -eq 'true true') "ready : '$ready'"
}
