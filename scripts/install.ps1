<#
.SYNOPSIS
  Install the gcse-worksheet-skill into a coding agent's skills directory.

.DESCRIPTION
  Windows PowerShell equivalent of scripts/install.sh.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts/install.ps1

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts/install.ps1 -Target claude

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts/install.ps1 -Target ./my-skills -DryRun
#>
[CmdletBinding()]
param(
  [string]$Target = 'cursor',
  [switch]$DryRun,
  [switch]$Help
)

$ErrorActionPreference = 'Stop'
$SkillName = 'gcse-worksheet-skill'
$RepoRoot = Split-Path -Parent $PSScriptRoot

function Show-Usage {
  @"
Usage: install.ps1 [-Target <cursor|claude|codex|PATH>] [-DryRun] [-Help]

Install the gcse-worksheet-skill into a coding agent's skills directory.

Options:
  -Target TARGET         cursor, claude, codex, or a directory path (default: cursor).
                           cursor -> ~/.cursor/skills
                           claude -> ~/.claude/skills
                           codex  -> ~/.codex/skills
  -DryRun                Show what would be installed without writing anything.
  -Help                  Show this help and exit.

The skill is installed as <target>/gcse-worksheet-skill/, containing SKILL.md,
references/, examples/, scripts/render_html.py, and scripts/plot_svg.py. If that folder already exists, it is replaced with
the version from this repository.
"@
}

function Stop-WithError([string]$Message) {
  [Console]::Error.WriteLine("install.ps1: error: $Message")
  exit 1
}

if ($Help) { Show-Usage; exit 0 }

if ([string]::IsNullOrWhiteSpace($Target)) { Stop-WithError '-Target must not be empty' }

$HomeDir = $HOME
if ([string]::IsNullOrEmpty($HomeDir)) { $HomeDir = $env:USERPROFILE }

switch -CaseSensitive ($Target) {
  'cursor' { $TargetDir = Join-Path (Join-Path $HomeDir '.cursor') 'skills' }
  'claude' { $TargetDir = Join-Path (Join-Path $HomeDir '.claude') 'skills' }
  'codex'  { $TargetDir = Join-Path (Join-Path $HomeDir '.codex') 'skills' }
  default {
    if ($Target -like '*..*') { Stop-WithError "-Target path must not contain '..': $Target" }
    $TargetDir = $Target
  }
}
if (@('cursor', 'claude', 'codex') -ccontains $Target -and [string]::IsNullOrEmpty($HomeDir)) {
  Stop-WithError 'home directory is not set; pass an explicit -Target path'
}

if ((Test-Path -LiteralPath $TargetDir) -and -not (Test-Path -LiteralPath $TargetDir -PathType Container)) {
  Stop-WithError "target exists and is not a directory: $TargetDir"
}

if (-not (Test-Path -LiteralPath (Join-Path $RepoRoot 'SKILL.md') -PathType Leaf)) {
  Stop-WithError 'missing source file: SKILL.md'
}
if (-not (Test-Path -LiteralPath (Join-Path $RepoRoot 'references') -PathType Container)) {
  Stop-WithError 'missing source directory: references/'
}

$repoFull = (Resolve-Path -LiteralPath $RepoRoot).ProviderPath.TrimEnd('\', '/')
if (Test-Path -LiteralPath $TargetDir -PathType Container) {
  $targetFull = (Resolve-Path -LiteralPath $TargetDir).ProviderPath.TrimEnd('\', '/')
  if ($targetFull -ieq $repoFull) { Stop-WithError 'target is this repository; choose another directory' }
  $sep = [System.IO.Path]::DirectorySeparatorChar
  if ($targetFull.StartsWith($repoFull + $sep, [System.StringComparison]::OrdinalIgnoreCase)) {
    Stop-WithError 'target is inside this repository; choose another directory'
  }
}

$Dest = Join-Path $TargetDir $SkillName
if (Test-Path -LiteralPath $Dest -PathType Container) {
  $destFull = (Resolve-Path -LiteralPath $Dest).ProviderPath.TrimEnd('\', '/')
  if ($destFull -ieq $repoFull) { Stop-WithError 'destination is this repository; choose another directory' }
}

$exists = (Test-Path -LiteralPath $Dest)
if ($DryRun) {
  if ($exists) { "would replace $SkillName -> $Dest/" } else { "would install $SkillName -> $Dest/" }
  "dry run: 1 skill, target $TargetDir (nothing written)"
  exit 0
}

New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null

if ($exists) {
  $item = Get-Item -LiteralPath $Dest -Force
  if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
    Stop-WithError "refusing to replace link: $Dest"
  }
  if (-not $item.PSIsContainer) { Stop-WithError "destination exists and is not a directory: $Dest" }
  Remove-Item -LiteralPath $Dest -Recurse -Force
}

New-Item -ItemType Directory -Force -Path $Dest | Out-Null
Copy-Item -LiteralPath (Join-Path $RepoRoot 'SKILL.md') -Destination $Dest -Force
Copy-Item -LiteralPath (Join-Path $RepoRoot 'references') -Destination $Dest -Recurse -Force
if (Test-Path -LiteralPath (Join-Path $RepoRoot 'examples') -PathType Container) {
  Copy-Item -LiteralPath (Join-Path $RepoRoot 'examples') -Destination $Dest -Recurse -Force
}
$Renderer = Join-Path $RepoRoot 'scripts/render_html.py'
if (Test-Path -LiteralPath $Renderer -PathType Leaf) {
  $DestScripts = Join-Path $Dest 'scripts'
  New-Item -ItemType Directory -Force -Path $DestScripts | Out-Null
  Copy-Item -LiteralPath $Renderer -Destination $DestScripts -Force
}
$Plotter = Join-Path $RepoRoot 'scripts/plot_svg.py'
if (Test-Path -LiteralPath $Plotter -PathType Leaf) {
  $DestScripts = Join-Path $Dest 'scripts'
  New-Item -ItemType Directory -Force -Path $DestScripts | Out-Null
  Copy-Item -LiteralPath $Plotter -Destination $DestScripts -Force
}
if (-not (Test-Path -LiteralPath (Join-Path $Dest 'SKILL.md') -PathType Leaf)) {
  Stop-WithError "installed copy is missing SKILL.md: $Dest"
}

"installed $SkillName -> $Dest/"
"done: 1 skill installed into $TargetDir"
