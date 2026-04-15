# Start ReachyConvoMate on the laptop (after the Reachy daemon is already running).
# Usage (from repo root or anywhere):
#   .\scripts\run-reachymate-laptop.ps1
#   .\scripts\run-reachymate-laptop.ps1 -Receptionist
param(
    [switch] $Receptionist
)

$ErrorActionPreference = "Stop"
$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $RepoRoot

$venvActivate = Join-Path $RepoRoot ".venv\Scripts\Activate.ps1"
if (-not (Test-Path $venvActivate)) {
    Write-Error "Missing $venvActivate — create a venv at the repo root (see docs/deploy-laptop-usb.md)."
}
. $venvActivate

$arguments = @("--gradio")
if ($Receptionist) {
    $arguments += @("--receptionist", "--head-tracker", "yolo")
}

reachy-convo-mate @arguments
