# Verifie le lab 4 : le deploiement 'api' doit demarrer, rester stable, servir sa configuration,
# et le cluster doit correspondre aux manifestes du depot.
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$ns = 'lab4'
$script:allOk = $true

function Show($label, $pass) {
    if ($pass) { Write-Host "[OK] $label" -ForegroundColor Green }
    else { Write-Host "[KO] $label" -ForegroundColor Red; $script:allOk = $false }
}
function Warn($label) { Write-Host "[!!] $label" -ForegroundColor Yellow }

function Get-ApiPods {
    $items = (kubectl get pods -n $ns -l app=api -o json | ConvertFrom-Json).items
    @($items | Where-Object { -not $_.metadata.deletionTimestamp })
}
function Get-Restarts($pods) {
    $sum = 0
    foreach ($p in $pods) { foreach ($c in @($p.status.containerStatuses)) { if ($c) { $sum += $c.restartCount } } }
    $sum
}
function All-Ready($pods) {
    if ($pods.Count -ne 2) { return $false }
    foreach ($p in $pods) {
        $r = ($p.status.conditions | Where-Object { $_.type -eq 'Ready' }).status
        if ($r -ne 'True') { return $false }
    }
    $true
}

# 1. Le deploiement est disponible avec 2 pods prets
$pods = Get-ApiPods
$ready = All-Ready $pods
Show "les 2 pods de api sont prets" $ready

# 2. Stabilite : aucun redemarrage pendant 30 secondes
if ($ready) {
    $before = Get-Restarts $pods
    Write-Host "     observation de la stabilite pendant 30 secondes..."
    Start-Sleep -Seconds 30
    $pods2 = Get-ApiPods
    $after = Get-Restarts $pods2
    Show "les pods restent prets sans redemarrer pendant 30 secondes" ((All-Ready $pods2) -and ($after -eq $before))
} else {
    Show "les pods restent prets sans redemarrer pendant 30 secondes (non teste : pods pas prets)" $false
}

# 3. L'application sert bien le contenu de sa configuration
$body = kubectl exec deploy/api -n $ns -- wget -qO- -T 2 http://localhost:8080 2>$null
Show "l'application repond avec le contenu de sa configuration" (("$body").Trim() -eq 'bonjour-depuis-api')

# 4. Le cluster correspond aux manifestes du depot (diff emprunte a Git pour Windows)
$oldPath = $env:Path
$git = Get-Command git -ErrorAction SilentlyContinue
$gitBins = @()
if ($git) { $gitBins += Join-Path (Split-Path (Split-Path $git.Source -Parent) -Parent) 'usr\bin' }
$gitBins += 'C:\Program Files\Git\usr\bin'
$diffDir = $gitBins | Where-Object { Test-Path (Join-Path $_ 'diff.exe') } | Select-Object -First 1
if ($diffDir) { $env:Path = "$diffDir;$env:Path" }
try {
    kubectl diff -f (Join-Path $here 'manifests') *> $null
    $code = $LASTEXITCODE
} finally {
    $env:Path = $oldPath
}
switch ($code) {
    0 { Show "le cluster correspond aux manifestes du depot" $true }
    1 { Show "le cluster correspond aux manifestes du depot (voir : kubectl diff -f manifests)" $false }
    default { Warn "comparaison impossible avec kubectl diff : verifie a la main que tes fichiers refletent tes corrections" }
}

if ($allOk) { Write-Host "`nLab 4 valide." -ForegroundColor Green }
else { Write-Host "`nLab 4 non valide : continue l'enquete." -ForegroundColor Yellow }
