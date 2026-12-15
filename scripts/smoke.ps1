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

$before = (rtk gain -f json | ConvertFrom-Json).summary.total_commands
& opencode run --auto -m $model "Call the shell tool with this command: $commandUnderTest  Then reply with just: DONE" | Out-Null
$after = (rtk gain -f json | ConvertFrom-Json).summary.total_commands

if ($after -le $before) {
  Fail "rtk did not process a command (before=$before after=$after)"
}

Write-Host "ok: rtk plugin rewrote a command (rtk count $before -> $after)"
