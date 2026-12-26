# Verifie le lab 8 : les deux PVC doivent etre Bound, app8 doit tourner et ecrire sur son volume de donnees.
# Le cluster doit aussi correspondre aux manifestes du depot.
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$ns = 'lab8'
$script:allOk = $true

function Show($label, $pass) {
    if ($pass) { Write-Host "[OK] $label" -ForegroundColor Green }
    else { Write-Host "[KO] $label" -ForegroundColor Red; $script:allOk = $false }
}
function Warn($label) { Write-Host "[!!] $label" -ForegroundColor Yellow }

# 1. Les deux claims sont lies a un volume
$data = kubectl get pvc data8 -n $ns -o jsonpath='{.status.phase}' 2>$null
Show "le PVC data8 est Bound" ("$data" -eq 'Bound')

$archive = kubectl get pvc archive8 -n $ns -o jsonpath='{.status.phase}' 2>$null
Show "le PVC archive8 est Bound" ("$archive" -eq 'Bound')

# 2. L'application tourne
$ready = kubectl get deploy app8 -n $ns -o jsonpath='{.status.availableReplicas}' 2>$null
Show "le deploiement app8 a une replique disponible" ("$ready" -eq '1')

# 3. L'application ecrit bien sur le volume de donnees
kubectl exec deploy/app8 -n $ns -- test -f /storage/ok.txt *> $null
Show "app8 a bien ecrit /storage/ok.txt" ($LASTEXITCODE -eq 0)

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

if ($allOk) { Write-Host "`nLab 8 valide." -ForegroundColor Green }
else { Write-Host "`nLab 8 non valide : continue l'enquete." -ForegroundColor Yellow }
