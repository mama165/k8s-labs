# Verifie le lab 7 : le client doit joindre api7 par son Service, et ne doit PAS joindre db7.
# Le cluster doit aussi correspondre aux manifestes du depot.
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$ns = 'lab7'
$script:allOk = $true

function Show($label, $pass) {
    if ($pass) { Write-Host "[OK] $label" -ForegroundColor Green }
    else { Write-Host "[KO] $label" -ForegroundColor Red; $script:allOk = $false }
}
function Warn($label) { Write-Host "[!!] $label" -ForegroundColor Yellow }

function Test-FromClient($url) {
    $body = kubectl exec deploy/client7 -n $ns -- wget -qO- -T 2 $url 2>$null
    return @{ Ok = ($LASTEXITCODE -eq 0); Body = ("$body").Trim() }
}

# 1. Le client joint l'API par son Service et obtient sa reponse
$api = Test-FromClient 'http://api7.lab7:8080'
Show "le client joint l'API par son Service (api7.lab7:8080)" ($api.Ok -and $api.Body -eq 'api7')

# 2. Le client ne joint PAS la base de donnees
$db = Test-FromClient 'http://db7.lab7:8080'
Show "le client ne joint pas la base de donnees db7" (-not $db.Ok)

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

if ($allOk) { Write-Host "`nLab 7 valide." -ForegroundColor Green }
else { Write-Host "`nLab 7 non valide : continue l'enquete." -ForegroundColor Yellow }
