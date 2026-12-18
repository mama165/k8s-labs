# Verifie le lab 3 : le client doit joindre l'application web de facon fiable,
# et le cluster doit correspondre aux manifestes du depot.
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$script:allOk = $true

function Show($label, $pass) {
    if ($pass) { Write-Host "[OK] $label" -ForegroundColor Green }
    else { Write-Host "[KO] $label" -ForegroundColor Red; $script:allOk = $false }
}
function Warn($label) { Write-Host "[!!] $label" -ForegroundColor Yellow }

# 1. Le client : les 20 dernieres tentatives doivent toutes reussir
$lines = @(kubectl logs deploy/client -n front --tail=20 2>$null | Where-Object { $_ -ne '' })
$ok = @($lines | Where-Object { $_ -match ' OK$' }).Count
Show "le client recoit des reponses ($ok OK sur les $($lines.Count) dernieres tentatives)" (($lines.Count -ge 20) -and ($ok -eq 20))
if ($lines.Count -lt 20) { Warn "moins de 20 lignes de logs : attends une vingtaine de secondes et relance" }

# 2. Les backends du Service : exactement les pods du Deployment web, avec un port resolu
$pods = (kubectl get pods -n lab3 -o json | ConvertFrom-Json).items
$expected = @($pods | Where-Object {
        $_.metadata.ownerReferences -and $_.metadata.ownerReferences[0].kind -eq 'ReplicaSet' -and
        $_.metadata.labels.app -eq 'web' -and $_.status.podIP
    } | ForEach-Object { $_.status.podIP } | Sort-Object)

$slices = (kubectl get endpointslices -n lab3 -l kubernetes.io/service-name=web -o json | ConvertFrom-Json).items
$actual = @()
foreach ($s in $slices) {
    if (-not $s.ports -or -not ($s.ports | Where-Object { $_.port })) { continue }
    foreach ($e in @($s.endpoints)) {
        if ($e -and $e.conditions.ready -ne $false) { $actual += $e.addresses }
    }
}
$actual = @($actual | Sort-Object)
$same = ($expected.Count -eq 3) -and (($expected -join ',') -eq ($actual -join ','))
Show "le Service web envoie le trafic aux bons backends, et uniquement a eux" $same

# 3. Le cluster correspond aux manifestes du depot
# kubectl diff a besoin d'un programme 'diff' : sous Windows, on emprunte celui de Git pour Windows,
# le temps de la verification seulement.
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

if ($allOk) { Write-Host "`nLab 3 valide." -ForegroundColor Green }
else { Write-Host "`nLab 3 non valide : continue l'enquete." -ForegroundColor Yellow }
