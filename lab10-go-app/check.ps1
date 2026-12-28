# Verifie le lab 10 : statusd doit tourner, etre pret, et repondre de bout en bout que sa dependance est joignable.
# Le cluster doit aussi correspondre aux manifestes du depot, et l'image doit avoir ete reconstruite.
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$ns = 'lab10'
$image = 'statusd:lab10'
$state = Join-Path $here '.lab10-state.json'
$script:allOk = $true

function Show($label, $pass) {
    if ($pass) { Write-Host "[OK] $label" -ForegroundColor Green }
    else { Write-Host "[KO] $label" -ForegroundColor Red; $script:allOk = $false }
}
function Warn($label) { Write-Host "[!!] $label" -ForegroundColor Yellow }

# 1. L'image a ete reconstruite depuis le setup
if (Test-Path $state) {
    $s = Get-Content $state -Raw | ConvertFrom-Json
    $current = (docker image inspect $image --format '{{.Id}}' 2>$null)
    Show "l'image $image a ete reconstruite depuis le setup" (($current) -and ($current -ne $s.imageId))
} else {
    Warn "etat du setup introuvable : relance .\setup.ps1"
    $script:allOk = $false
}

# 2. Les deux deploiements sont disponibles
$echo = kubectl get deploy echo10 -n $ns -o jsonpath='{.status.availableReplicas}' 2>$null
Show "la dependance echo10 est disponible" ("$echo" -eq '1')
$avail = kubectl get deploy statusd -n $ns -o jsonpath='{.status.availableReplicas}' 2>$null
Show "le deploiement statusd a une replique disponible" ("$avail" -eq '1')

# 3. Le pod statusd est stable (pas de redemarrage depuis sa creation)
$restarts = kubectl get pod -n $ns -l app=statusd -o jsonpath='{.items[0].status.containerStatuses[0].restartCount}' 2>$null
Show "le pod statusd ne redemarre pas" ("$restarts" -eq '0')

# 4. De bout en bout, depuis un autre pod, via le Service
$ready = kubectl exec deploy/echo10 -n $ns -- wget -qO- -T 3 http://statusd.lab10.svc.cluster.local/readyz 2>$null
Show "statusd repond 'ready' sur /readyz via son Service" ("$ready" -match 'ready')
$status = kubectl exec deploy/echo10 -n $ns -- wget -qO- -T 3 http://statusd.lab10.svc.cluster.local/status 2>$null
$allUp = $false
try { $allUp = (($status | Out-String) | ConvertFrom-Json).all_up -eq $true } catch { }
Show "/status indique que toutes les dependances sont joignables" $allUp

# 5. Le cluster correspond aux manifestes du depot (diff emprunte a Git pour Windows)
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

# 6. Temps ecoule
if (Test-Path $state) {
    $elapsed = (Get-Date) - [datetime]::Parse($s.start)
    Write-Host ("`nTemps ecoule depuis le setup : {0} min" -f [math]::Floor($elapsed.TotalMinutes))
}

if ($allOk) { Write-Host "`nLab 10 valide. Passe au post-mortem dans questions.md." -ForegroundColor Green }
else { Write-Host "`nLab 10 non valide : continue l'enquete." -ForegroundColor Yellow }
