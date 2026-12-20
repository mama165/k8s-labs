# Verifie le lab 5 : les deux services doivent tourner avec 2 pods prets chacun, rester stables,
# et le cluster doit correspondre aux manifestes du depot.
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$ns = 'lab5'
$script:allOk = $true

function Show($label, $pass) {
    if ($pass) { Write-Host "[OK] $label" -ForegroundColor Green }
    else { Write-Host "[KO] $label" -ForegroundColor Red; $script:allOk = $false }
}
function Warn($label) { Write-Host "[!!] $label" -ForegroundColor Yellow }

function Get-AppPods($app) {
    $items = (kubectl get pods -n $ns -l "app=$app" -o json | ConvertFrom-Json).items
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

# 1. Chaque service a 2 pods prets
$catalogue = Get-AppPods 'catalogue'
$paiement = Get-AppPods 'paiement'
$readyCat = All-Ready $catalogue
$readyPai = All-Ready $paiement
Show "les 2 pods de catalogue sont prets" $readyCat
Show "les 2 pods de paiement sont prets" $readyPai

# 2. Stabilite : aucun redemarrage pendant 30 secondes
$all = @($catalogue) + @($paiement)
if ($readyCat -and $readyPai) {
    $before = Get-Restarts $all
    Write-Host "     observation de la stabilite pendant 30 secondes..."
    Start-Sleep -Seconds 30
    $cat2 = Get-AppPods 'catalogue'
    $pai2 = Get-AppPods 'paiement'
    $after = Get-Restarts (@($cat2) + @($pai2))
    Show "les pods restent prets sans redemarrer pendant 30 secondes" ((All-Ready $cat2) -and (All-Ready $pai2) -and ($after -eq $before))
} else {
    Show "les pods restent prets sans redemarrer pendant 30 secondes (non teste : pods pas prets)" $false
}

# 3. Le cluster correspond aux manifestes du depot (diff emprunte a Git pour Windows)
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

if ($allOk) { Write-Host "`nLab 5 valide." -ForegroundColor Green }
else { Write-Host "`nLab 5 non valide : continue l'enquete." -ForegroundColor Yellow }
