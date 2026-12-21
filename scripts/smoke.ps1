#!/usr/bin/env pwsh
#Requires -Version 5.1
# Smoke test: prove the opencode shell tool runs rtk-rewritten commands.
# Needs opencode + rtk installed, a logged-in provider, and network access, so
# it is not part of the CI gate. Override the model with OMOCHI_SMOKE_MODEL.

$ErrorActionPreference = 'Stop'

$commandUnderTest = 'git status --short .'
if ($env:OMOCHI_SMOKE_MODEL) {
  $model = $env:OMOCHI_SMOKE_MODEL
} else {
  $model = 'opencode/deepseek-v4.1-flash-free'  # free model; may need the workspace privacy opt-in
}

function Fail([string]$Message) {
  [Console]::Error.WriteLine("error: $Message")
  exit 1
}

foreach ($tool in 'opencode', 'rtk') {
  if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
    Fail "$tool not found in PATH"
  }
}

# Count only commands run in a fresh directory: the global count also moves
# when another agent uses rtk at the same time.
$workDir = New-Item -ItemType Directory -Path (Join-Path $env:TEMP ('omochi-smoke-' + [Guid]::NewGuid().ToString('N')))
Push-Location $workDir.FullName
try {
  git init -q
  & opencode run --auto -m $model "Call the shell tool with this command: $commandUnderTest  Then reply with just: DONE" | Out-Null
  $count = (rtk gain -p -f json | ConvertFrom-Json).summary.total_commands
} finally {
  Pop-Location
  Remove-Item -LiteralPath $workDir.FullName -Recurse -Force -ErrorAction SilentlyContinue
}

if (-not $count) {
  Fail 'rtk did not process a command'
}

Write-Host "ok: rtk plugin rewrote a command (rtk count $count)"
