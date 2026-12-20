# Installs everything for the Keycase AI discovery agent (Windows):
# a Python environment in .venv, the Keycase SDK with discovery support, and the Chromium browser.
#
#   install.cmd                  # double-click, or run it in a terminal
#   install.cmd -Sdk <path>      # a local SDK checkout or .whl file instead (for SDK development)
#
# Safe to run again: it updates what is there.
param([string]$Sdk = "")
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

function Say($text) { Write-Host ""; Write-Host $text -ForegroundColor Cyan }
function Run($exe, [string[]]$arguments) {
    & $exe @arguments
    if ($LASTEXITCODE -ne 0) { throw "Failed: $exe $($arguments -join ' ')" }
}

Say "1/4 Looking for Python 3.10 or newer"
$python = $null
$candidates = @(@("py", "-3.13"), @("py", "-3.12"), @("py", "-3.11"), @("py", "-3.10"), @("py", "-3"), @("python"))
foreach ($c in $candidates) {
    $exe = $c[0]
    $pre = @($c | Select-Object -Skip 1)
    if (-not (Get-Command $exe -ErrorAction SilentlyContinue)) { continue }
    # a missing version makes py.exe write to stderr: with "Stop" that would end the script
    $ErrorActionPreference = "Continue"
    try { & $exe @pre -c "import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)" 2>$null; $ok = ($LASTEXITCODE -eq 0) } catch { $ok = $false }
    $ErrorActionPreference = "Stop"
    if ($ok) { $python = $c; break }
}
if (-not $python) {
    Write-Host "Python 3.10 or newer was not found."
    Write-Host "Install it from https://www.python.org/downloads/ (tick 'Add python.exe to PATH'),"
    Write-Host "or run: winget install Python.Python.3.12"
    Write-Host "Then open a new terminal and run install.cmd again."
    exit 1
}
$pyExe = $python[0]
$pyArgs = @($python | Select-Object -Skip 1)
Write-Host ("Using " + (& $pyExe @pyArgs --version))

Say "2/4 Creating the Python environment in .venv"
$venvPython = Join-Path $PSScriptRoot ".venv\Scripts\python.exe"
if (-not (Test-Path $venvPython)) { Run $pyExe ($pyArgs + @("-m", "venv", ".venv")) }
Run $venvPython @("-m", "pip", "install", "--quiet", "--upgrade", "pip")

Say "3/4 Installing the Keycase SDK with discovery support"
if ($Sdk -eq "") {
    Run $venvPython @("-m", "pip", "install", "--quiet", "--upgrade", "keycase-agent-sdk[discovery]>=0.2.0b7")
} elseif (Test-Path $Sdk -PathType Container) {
    Run $venvPython @("-m", "pip", "install", "--quiet", "--upgrade", "-e", "$Sdk[discovery]")
} else {
    Run $venvPython @("-m", "pip", "install", "--quiet", "--upgrade", "$Sdk[discovery]")
}
Run $venvPython @("-c", "import keycase_agent; print('Keycase SDK', keycase_agent.__version__)")

Say "4/4 Installing the Chromium browser for Playwright"
Run $venvPython @("-m", "playwright", "install", "chromium")

$createdEnv = $false
if (-not (Test-Path ".env")) {
    Copy-Item ".env.example" ".env"
    $createdEnv = $true
}

Say "Done."
if ($createdEnv) {
    Write-Host "Next: open .env (for example: notepad .env) and fill in HTTP_URL and AGENT_TOKEN (see README.md, install step 3)."
} else {
    Write-Host ".env is already there; your settings were kept."
}
Write-Host "Then start the agent with: start.cmd"
