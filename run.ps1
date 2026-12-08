param(
    [string]$SqlServer = "localhost",
    [int]$Port = 8000
)

$ErrorActionPreference = "Stop"
$RepoPath = $PSScriptRoot
$RuntimeDir = Join-Path $RepoPath ".runtime"
$PhpDir = Join-Path $RuntimeDir "php"
$PhpExe = Join-Path $PhpDir "php.exe"
$PhpIni = Join-Path $PhpDir "php.ini"

Write-Host "=== Neuron Market Zero-Config Launcher ===" -ForegroundColor Cyan

# 1. Provision isolated portable PHP 8.2 + SQL Server drivers inside .runtime/
if (-not (Test-Path $PhpExe)) {
    Write-Host "[1/3] Downloading portable PHP 8.2 runtime..." -ForegroundColor Cyan
    New-Item -ItemType Directory -Path $PhpDir -Force | Out-Null

    $PhpZip = Join-Path $RuntimeDir "php.zip"
    $SqlZip = Join-Path $RuntimeDir "msphpsql.zip"
    $SqlExtract = Join-Path $RuntimeDir "msphpsql"

    Invoke-WebRequest -Uri "https://windows.php.net/downloads/releases/archives/php-8.2.12-nts-Win32-vs16-x64.zip" -OutFile $PhpZip
    Expand-Archive -Path $PhpZip -DestinationPath $PhpDir -Force

    Invoke-WebRequest -Uri "https://github.com/microsoft/msphpsql/releases/download/v5.11.0/Windows-8.2.zip" -OutFile $SqlZip
    Expand-Archive -Path $SqlZip -DestinationPath $SqlExtract -Force

    Get-ChildItem -Path $SqlExtract -Recurse -Filter "*_82_nts.dll" |
        Where-Object { $_.DirectoryName -match 'x64' } |
        Copy-Item -Destination (Join-Path $PhpDir "ext") -Force

    @"
extension_dir = "ext"
extension=pdo_sqlsrv
extension=sqlsrv
"@ | Set-Content $PhpIni

    Remove-Item $PhpZip, $SqlZip, $SqlExtract -Recurse -Force
    Write-Host "[OK] Portable PHP + SQL Server drivers ready." -ForegroundColor Green
} else {
    Write-Host "[1/3] Portable PHP runtime already cached." -ForegroundColor Yellow
}

# 2. Build or reset AI_FreelancingDB on local SQL Server
Write-Host "[2/3] Setting up AI_FreelancingDB on '$SqlServer'..." -ForegroundColor Cyan
if (Get-Command sqlcmd -ErrorAction SilentlyContinue) {
    $ResetQuery = "IF DB_ID('AI_FreelancingDB') IS NOT NULL BEGIN ALTER DATABASE AI_FreelancingDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE AI_FreelancingDB; END"
    sqlcmd -S $SqlServer -E -C -Q $ResetQuery

    foreach ($Script in @("Database - Table Creation.sql", "Data Insertion.sql", "Advanced_SQL_Development.sql")) {
        sqlcmd -S $SqlServer -E -C -i (Join-Path $RepoPath $Script)
    }
    Write-Host "[OK] Database AI_FreelancingDB built and seeded." -ForegroundColor Green
} else {
    Write-Host "[WARN] sqlcmd not found. Run the 3 .sql files in SSMS first." -ForegroundColor Yellow
}

# 3. Launch built-in PHP server and open browser
$Url = "http://localhost:$Port/portal.html"
Write-Host "[3/3] Starting server at $Url (Press Ctrl+C to stop)..." -ForegroundColor Green
Start-Process $Url
& $PhpExe -c $PhpIni -S "localhost:$Port" -t $RepoPath
