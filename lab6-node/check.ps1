# Verifie le lab 6 : le noeud lab-worker doit etre Ready, le service web6 doit tourner avec 2 pods prets,
# le pod statique doit tourner, et le cluster doit correspondre aux manifestes du depot.
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$ns = 'lab6'
$script:allOk = $true

function Show($label, $pass) {
    if ($pass) { Write-Host "[OK] $label" -ForegroundColor Green }
    else { Write-Host "[KO] $label" -ForegroundColor Red; $script:allOk = $false }
}
function Warn($label) { Write-Host "[!!] $label" -ForegroundColor Yellow }

# 1. Le noeud lab-worker est Ready
$node = (kubectl get node lab-worker -o json 2>$null | ConvertFrom-Json)
$nodeReady = $false
if ($node) {
    $r = ($node.status.conditions | Where-Object { $_.type -eq 'Ready' }).status
    $nodeReady = ($r -eq 'True')
}
Show "le noeud lab-worker est Ready" $nodeReady

# 2. Le service web6 a 2 pods prets
$web = @((kubectl get pods -n $ns -l app=web6 -o json | ConvertFrom-Json).items)
$webReady = ($web.Count -eq 2) -and (@($web | Where-Object {
    (($_.status.conditions | Where-Object { $_.type -eq 'Ready' }).status) -eq 'True'
}).Count -eq 2)
Show "les 2 pods de web6 sont prets" $webReady

# 3. Le pod statique tourne (son pod miroir a le nom du pod suivi du nom du noeud)
$static = (kubectl get pod lab6-static-lab-worker -n $ns -o json 2>$null | ConvertFrom-Json)
$staticReady = $false
if ($static) {
    $r = ($static.status.conditions | Where-Object { $_.type -eq 'Ready' }).status
    $staticReady = ($r -eq 'True')
}
Show "le pod statique lab6-static tourne sur lab-worker" $staticReady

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

if ($allOk) { Write-Host "`nLab 6 valide." -ForegroundColor Green }
else { Write-Host "`nLab 6 non valide : continue l'enquete." -ForegroundColor Yellow }
