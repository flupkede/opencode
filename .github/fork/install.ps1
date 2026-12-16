# Installs Filip's opencode fork build (ACP fixes) side-by-side with the official opencode:
# the binary goes to $HOME\.opencode\fork\opencode-acp.exe and the install skill to
# $HOME\.config\opencode\skills\install-acp-fork. Nothing on PATH and no official install
# is touched. Zed's agent_servers must point at the printed absolute path.
#
# Latest release:
#   irm https://github.com/flupkede/opencode/releases/latest/download/install.ps1 | iex
# Pinned release:
#   & ([scriptblock]::Create((irm https://github.com/flupkede/opencode/releases/download/fork-vX.Y.Z/install.ps1))) -Version fork-vX.Y.Z
param(
  [string]$Version = "latest",
  [string]$Repository = "flupkede/opencode",
  [string]$InstallDir = (Join-Path $HOME ".opencode\fork")
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

$asset = "opencode-windows-x64.exe"
$base = if ($Version -eq "latest") {
  "https://github.com/$Repository/releases/latest/download"
} else {
  "https://github.com/$Repository/releases/download/$Version"
}

$temp = Join-Path ([IO.Path]::GetTempPath()) "opencode-fork-install"
New-Item -ItemType Directory -Force -Path $temp | Out-Null
try {
  Invoke-WebRequest "$base/$asset" -OutFile (Join-Path $temp $asset)
  Invoke-WebRequest "$base/SHA256SUMS" -OutFile (Join-Path $temp "SHA256SUMS")

  $line = Get-Content (Join-Path $temp "SHA256SUMS") | Where-Object { ($_ -split '\s+')[-1] -eq $asset }
  if (-not $line) { throw "SHA256SUMS has no entry for $asset" }
  $expected = ($line -split '\s+')[0].ToLower()
  $actual = (Get-FileHash -Algorithm SHA256 (Join-Path $temp $asset)).Hash.ToLower()
  if ($actual -ne $expected) { throw "SHA256 mismatch for ${asset}: expected $expected, got $actual" }

  New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
  $dest = Join-Path $InstallDir "opencode-acp.exe"
  try {
    Move-Item -Force (Join-Path $temp $asset) $dest
  } catch {
    throw "Could not replace $dest — the fork agent is probably still running (Zed). Close Zed or stop opencode-acp, then re-run the installer. ($_)"
  }

  $skillDir = Join-Path $HOME ".config\opencode\skills\install-acp-fork"
  New-Item -ItemType Directory -Force -Path $skillDir | Out-Null
  Invoke-WebRequest "$base/SKILL.md" -OutFile (Join-Path $skillDir "SKILL.md")

  Write-Host "Installed $($dest) (SHA256 verified)."
  Write-Host ""
  Write-Host "Zed ($env:APPDATA\Zed\settings.json):"
  Write-Host '"agent_servers": {'
  Write-Host '  "OpenCode (fork)": {'
  Write-Host ('    "command": "{0}",' -f ($dest -replace '\\', '/'))
  Write-Host '    "args": ["acp"]'
  Write-Host '  }'
  Write-Host '}'
  Write-Host ""
  Write-Host "Sign in first: & '$dest' auth login"
  Write-Host "Never run '$dest' upgrade: it would replace the fork build with the official release."
} finally {
  Remove-Item $temp -Recurse -Force -ErrorAction SilentlyContinue
}
