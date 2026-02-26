#Requires -Version 5.0
<# Test suite for import-dotenv module #>

$testCount = 0
$passCount = 0

function Assert-Equal {
    param([string]$Actual, [string]$Expected, [string]$Message)
    if ($Actual -eq $Expected) {
        Write-Host "  OK $Message" -ForegroundColor Green
        return 1
    } else {
        Write-Host "  FAIL $Message" -ForegroundColor Red
        Write-Host "    Expected: '$Expected'" -ForegroundColor Red
        Write-Host "    Got:      '$Actual'" -ForegroundColor Red
        return 0
    }
}

function Cleanup-Env {
    Get-ChildItem Env:* | Where-Object { $_.Name -match '^(KEY|TEST|VAR|BASE|DOUBLE|SINGLE)' } | Remove-Item -ErrorAction SilentlyContinue
}

Write-Host "import-dotenv Module Test Suite`n" -ForegroundColor Cyan

$tempDir = Join-Path $env:TEMP ('import-dotenv-test-' + (Get-Random))
New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

Remove-Module import-dotenv -ErrorAction SilentlyContinue
Import-Module (Resolve-Path './import-dotenv.psd1').Path -Force 2>$null

# TEST 1
Write-Host '=== Basic Variable Loading ===' -ForegroundColor Cyan
$envFile = Join-Path $tempDir '.env'
@'
KEY1=VAL
KEY2=value with spaces
'@ | Set-Content $envFile -Encoding UTF8

Cleanup-Env
Push-Location $tempDir; Import-DotEnv; Pop-Location
$passCount += Assert-Equal $Env:KEY1 'VAL' 'Simple value'
$passCount += Assert-Equal $Env:KEY2 'value with spaces' 'Value with spaces'
$testCount += 2

# TEST 2
Write-Host "`n=== Variable Substitution ===" -ForegroundColor Cyan
@'
BASE=hello
VAR1=$BASE
VAR2=${BASE}_world
'@ | Set-Content $envFile -Encoding UTF8

Cleanup-Env
Push-Location $tempDir; Import-DotEnv; Pop-Location
$passCount += Assert-Equal $Env:VAR1 'hello' 'Simple substitution'
$passCount += Assert-Equal $Env:VAR2 'hello_world' 'Braced substitution'
$testCount += 2

# TEST 3
Write-Host "`n=== Quote Handling ===" -ForegroundColor Cyan
@'
DOUBLE="$BASE"
SINGLE='$BASE'
'@ | Set-Content $envFile -Encoding UTF8

Cleanup-Env
$Env:BASE = 'value'
Push-Location $tempDir; Import-DotEnv; Pop-Location
$passCount += Assert-Equal $Env:DOUBLE 'value' 'Double quotes enable expansion'
$passCount += Assert-Equal $Env:SINGLE '$BASE' 'Single quotes are literal'
$testCount += 2

# TEST 4
Write-Host "`n=== Multiline Values ===" -ForegroundColor Cyan
@'
MULTI="line1
line2
line3"
WITH_ESCAPE="test with \" quote"
'@ | Set-Content $envFile -Encoding UTF8

Cleanup-Env
Push-Location $tempDir; Import-DotEnv; Pop-Location
$passCount += Assert-Equal $Env:MULTI "line1`nline2`nline3" 'Multiline with newlines'
$passCount += Assert-Equal $Env:WITH_ESCAPE 'test with " quote' 'Escaped quotes'
$testCount += 2

# TEST 5
Write-Host "`n=== Variable Removal ===" -ForegroundColor Cyan
$Env:REMOVE_ME = 'should be deleted'
@'
REMOVE_ME=
KEEP_ME=value
'@ | Set-Content $envFile -Encoding UTF8

Push-Location $tempDir; Import-DotEnv; Pop-Location
if ([string]::IsNullOrEmpty($Env:REMOVE_ME)) { Write-Host '  OK Empty value removes variable' -ForegroundColor Green; $passCount++ } else { Write-Host '  FAIL Variable not removed' -ForegroundColor Red }
$passCount += Assert-Equal $Env:KEEP_ME 'value' 'Non-empty value kept'
$testCount += 2

# TEST 6
Write-Host "`n=== Recursive Expansion ===" -ForegroundColor Cyan
@'
A=alpha
B=$A
C=$B
D=$C
'@ | Set-Content $envFile -Encoding UTF8

Cleanup-Env
Push-Location $tempDir; Import-DotEnv; Pop-Location
$passCount += Assert-Equal $Env:A 'alpha' 'Base variable'
$passCount += Assert-Equal $Env:B 'alpha' 'One level expansion'
$passCount += Assert-Equal $Env:C 'alpha' 'Two level expansion'
$passCount += Assert-Equal $Env:D 'alpha' 'Three level expansion'
$testCount += 4

# TEST 7
Write-Host "`n=== Real-World Scenario ===" -ForegroundColor Cyan
@'
DATABASE_HOST=localhost
DATABASE_PORT=5432
DATABASE_URL=postgresql://$DATABASE_HOST:$DATABASE_PORT/mydb
'@ | Set-Content $envFile -Encoding UTF8

Cleanup-Env
Push-Location $tempDir; Import-DotEnv; Pop-Location
$passCount += Assert-Equal $Env:DATABASE_HOST 'localhost' 'Database host'
$passCount += Assert-Equal $Env:DATABASE_PORT '5432' 'Database port'
$passCount += Assert-Equal $Env:DATABASE_URL 'postgresql://localhost:5432/mydb' 'Composed URL'
$testCount += 3

# TEST 8
Write-Host "`n=== Actual Project ===" -ForegroundColor Cyan
Copy-Item '.env' $envFile -Force
Cleanup-Env
Push-Location $tempDir; Import-DotEnv; Pop-Location
$passCount += Assert-Equal $Env:KEY1 'VAL' 'KEY1 loads'
$passCount += Assert-Equal $Env:KEY3 'VAL' 'KEY3 substitutes correctly'
if ($Env:KEY5 -match 'VAL' -and $Env:KEY5 -match 'hello') { Write-Host '  OK KEY5 concatenation' -ForegroundColor Green; $passCount++ } else { Write-Host '  FAIL KEY5' -ForegroundColor Red }
$testCount += 3

# Cleanup
Cleanup-Env
Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue

# Summary
Write-Host "`n==============================" -ForegroundColor Cyan
Write-Host "Results: $passCount / $testCount tests passed" -ForegroundColor $(if ($passCount -eq $testCount) { 'Green' } else { 'Red' })
Write-Host "==============================" -ForegroundColor Cyan

if ($passCount -eq $testCount) {
    Write-Host 'All tests passed!' -ForegroundColor Green
    exit 0
} else {
    exit 1
}
