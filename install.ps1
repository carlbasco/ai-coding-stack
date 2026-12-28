<#
.SYNOPSIS
  ai-coding-stack installer for Windows (PowerShell 5.1+ / 7+).

.DESCRIPTION
  Reads stack.conf, copies custom skills from this repo, and fetches curated
  skills from pinned upstream commits into your coding agent's global skills directory.

  Existing skills with the same name that were not installed by ai-coding-stack
  are moved to <agent dir>\.ai-coding-stack-backups\<timestamp>\ instead of deleted.

.PARAMETER Target
  Target coding agent skills directory:
    antigravity -> $HOME\.gemini\config\skills  (default)
    claude      -> $HOME\.claude\skills
    cursor      -> $HOME\.cursor\skills
    codex       -> $HOME\.agents\skills

.PARAMETER CustomOnly
  Install only custom skills from this repo (skip upstream fetch).

.PARAMETER IncludeOptional
  Also install skills that overlap the target agent's built-ins.

.PARAMETER Prune
  Move previously stack-owned skills removed from stack.conf into
  <agent dir>\.ai-coding-stack-backups\<timestamp>\ and drop them from the manifest.

.PARAMETER PruneDelete
  Permanently delete previously stack-owned skills removed from stack.conf and
  drop them from the manifest.

.PARAMETER DryRun
  Print planned actions without writing any files.

.EXAMPLE
  .\install.ps1 -DryRun
  .\install.ps1 -Target antigravity
  .\install.ps1 -Target antigravity -Prune
  .\install.ps1 -Target claude -CustomOnly
#>
[CmdletBinding()]
param(
  [ValidateSet("antigravity", "claude", "cursor", "codex")]
  [string]$Target = "antigravity",

  [switch]$CustomOnly,

  [switch]$IncludeOptional,

  [switch]$Prune,

  [switch]$PruneDelete,

  [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Fail([string]$Message) {
  [Console]::Error.WriteLine("Error: $Message")
  exit 1
}

if ($Prune -and $PruneDelete) {
  Fail "specify either -Prune or -PruneDelete, not both"
}
$PruneMode = if ($PruneDelete) { "delete" } elseif ($Prune) { "backup" } else { "none" }

$ConfigFile = Join-Path $PSScriptRoot "stack.conf"
if (-not (Test-Path -LiteralPath $ConfigFile)) {
  Fail "catalog file not found at $ConfigFile"
}

# Parse stack.conf into structured collections (shared single source of truth).
$CustomSkills = New-Object System.Collections.Generic.List[string]
$Repos = New-Object System.Collections.Generic.List[hashtable]
$RepoSkills = @{}
$PendingSkills = New-Object System.Collections.Generic.List[hashtable]
$BuiltinOverlaps = @{}
$SeenSkills = New-Object System.Collections.Generic.HashSet[string]

function Assert-SafeName([string]$Value, [string]$Kind) {
  if ([string]::IsNullOrWhiteSpace($Value) -or $Value -eq "." -or $Value -eq ".." -or $Value -notmatch '^[A-Za-z0-9._-]+$') {
    Fail "invalid $Kind name '$Value' in $ConfigFile"
  }
}

function Assert-RelPath([string]$Value, [string]$Kind) {
  if ([string]::IsNullOrWhiteSpace($Value) -or $Value.StartsWith("/") -or $Value.StartsWith("\") -or [System.IO.Path]::IsPathRooted($Value) -or $Value -match '^[A-Za-z]:' -or $Value -match '(^|[\\/])\.\.([\\/]|$)') {
    Fail "invalid $Kind path '$Value' in $ConfigFile"
  }
}

function Assert-CommitSha([string]$Value) {
  if ($Value -cnotmatch '^[0-9a-f]{40}$') {
    Fail "invalid pinned commit SHA '$Value' in $ConfigFile (expected 40 lowercase hex chars)"
  }
}

$ValidTargets = @("antigravity", "claude", "cursor", "codex")

$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
foreach ($RawLine in ([System.IO.File]::ReadAllText($ConfigFile, $Utf8NoBom) -split "`r?`n")) {
  $Line = $RawLine.Trim()
  if (-not $Line -or $Line.StartsWith("#")) { continue }
  $Parts = $Line -split "\|"
  switch ($Parts[0]) {
    "custom" {
      if ($Parts.Count -ne 2) { Fail "malformed custom record in ${ConfigFile}: $Line" }
      Assert-SafeName $Parts[1] "custom skill"
      if (-not $SeenSkills.Add($Parts[1])) { Fail "duplicate skill '$($Parts[1])' in $ConfigFile" }
      $CustomSkills.Add($Parts[1])
    }
    "repo" {
      if ($Parts.Count -ne 4 -or -not $Parts[2] -or -not $Parts[3]) { Fail "malformed repo record in ${ConfigFile}: $Line" }
      Assert-SafeName $Parts[1] "repo label"
      Assert-CommitSha $Parts[3]
      if ($RepoSkills.ContainsKey($Parts[1])) { Fail "duplicate repo label '$($Parts[1])' in $ConfigFile" }
      $Repos.Add(@{ Label = $Parts[1]; Repo = $Parts[2]; Ref = $Parts[3] })
      $RepoSkills[$Parts[1]] = [ordered]@{}
    }
    "skill" {
      if ($Parts.Count -ne 4) { Fail "malformed skill record in ${ConfigFile}: $Line" }
      Assert-SafeName $Parts[1] "repo label"
      Assert-SafeName $Parts[2] "skill"
      Assert-RelPath $Parts[3] "skill"
      if (-not $SeenSkills.Add($Parts[2])) { Fail "duplicate skill '$($Parts[2])' in $ConfigFile" }
      $PendingSkills.Add(@{ Repo = $Parts[1]; Name = $Parts[2]; Path = $Parts[3] })
    }
    "overlap" {
      if ($Parts.Count -ne 4 -or -not $Parts[1] -or -not $Parts[3]) { Fail "malformed overlap record in ${ConfigFile}: $Line" }
      if ($ValidTargets -notcontains $Parts[1]) { Fail "unsupported target '$($Parts[1])' in $ConfigFile (expected: antigravity, claude, cursor, codex)" }
      Assert-SafeName $Parts[2] "overlap skill"
      $BuiltinOverlaps["$($Parts[1]):$($Parts[2])"] = $Parts[3]
    }
    default {
      Fail "unknown record type '$($Parts[0])' in $ConfigFile"
    }
  }
}

foreach ($Entry in $PendingSkills) {
  if (-not $RepoSkills.ContainsKey($Entry.Repo)) {
    Fail "skill '$($Entry.Name)' references unknown repo '$($Entry.Repo)' in $ConfigFile"
  }
  $RepoSkills[$Entry.Repo][$Entry.Name] = $Entry.Path
}

# Paths use forward slashes: Windows accepts them everywhere, and it keeps the
# script runnable under pwsh on macOS/Linux for testing.
$ManifestName = ".ai-coding-stack.json"
$HomeDir = if ($env:USERPROFILE) { $env:USERPROFILE } else { $HOME }
$DestDir = switch ($Target) {
  "antigravity" { Join-Path $HomeDir ".gemini/config/skills" }
  "claude"      { Join-Path $HomeDir ".claude/skills" }
  "cursor"      { Join-Path $HomeDir ".cursor/skills" }
  "codex"       { Join-Path $HomeDir ".agents/skills" }
}
$ManifestPath = Join-Path $DestDir $ManifestName
$Timestamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
$BackupDir = Join-Path (Split-Path -Parent $DestDir) ".ai-coding-stack-backups/$Timestamp"

# Preflight before touching anything, so a missing tool never leaves a partial install.
if (-not $DryRun -and -not $CustomOnly -and -not (Get-Command git -ErrorAction SilentlyContinue)) {
  Fail "git is required to fetch upstream skills (or pass -CustomOnly)."
}

Write-Host "Target agent: $Target"
Write-Host "Destination: $DestDir"
if ($DryRun) { Write-Host "[dry-run] No files will be written." }

# Returns $true if a path exists on disk (including broken symlinks).
function Test-PathExists([string]$Path) {
  return $null -ne (Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue)
}

# Removes a file, directory, or symlink/junction safely on both PS 5.1 and PS 7+.
function Remove-ExistingPath([string]$Path) {
  $Item = Get-Item -LiteralPath $Path -Force
  if ($Item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
    if ($Item.PSIsContainer) {
      [System.IO.Directory]::Delete($Path)
    }
    else {
      [System.IO.File]::Delete($Path)
    }
  }
  else {
    Remove-Item -LiteralPath $Path -Recurse -Force
  }
}

# Skills recorded by a previous run are "owned" and can be replaced in place.
$PreviousEntries = New-Object System.Collections.Generic.List[pscustomobject]
if (Test-Path -LiteralPath $ManifestPath) {
  try {
    $ParsedManifest = [System.IO.File]::ReadAllText($ManifestPath, $Utf8NoBom) | ConvertFrom-Json
    if ($ParsedManifest -and ($ParsedManifest.PSObject.Properties.Name -contains "skills")) {
      foreach ($Item in @($ParsedManifest.skills)) {
        if (-not $Item) { continue }
        $PropNames = @($Item.PSObject.Properties.Name)
        if ($PropNames -notcontains "name" -or [string]::IsNullOrWhiteSpace("$($Item.name)")) { continue }
        $ItemName = "$($Item.name)"
        if ($ItemName -eq "." -or $ItemName -eq ".." -or $ItemName -notmatch '^[A-Za-z0-9._-]+$') {
          Write-Warning "Ignoring unsafe skill name '$ItemName' in $ManifestPath"
          continue
        }
        $PreviousEntries.Add([pscustomobject]@{
          name   = $ItemName
          source = if ($PropNames -contains "source") { "$($Item.source)" } else { "" }
          ref    = if ($PropNames -contains "ref") { "$($Item.ref)" } else { "" }
        })
      }
    }
  }
  catch {
    Write-Warning "Ignoring unreadable manifest at ${ManifestPath}: $_"
  }
}
$OwnedNames = New-Object System.Collections.Generic.HashSet[string]
foreach ($Entry in $PreviousEntries) { [void]$OwnedNames.Add($Entry.name) }

$ManifestEntries = New-Object System.Collections.ArrayList
# Stage lazily next to the skills dir (not in %TEMP%): Move-Item cannot move
# directories across drives, and a short path keeps deep upstream trees under MAX_PATH.
$TmpDir = $null

function Ensure-TmpDir {
  if (-not $script:TmpDir) {
    $Parent = Split-Path -Parent $DestDir
    New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    $script:TmpDir = Join-Path $Parent (".acs-tmp-" + [System.Guid]::NewGuid().ToString("N").Substring(0, 8))
    New-Item -ItemType Directory -Path $script:TmpDir -Force | Out-Null
  }
}

# Unified install pipeline for both custom and upstream skills.
function Install-Skill {
  param(
    [Parameter(Mandatory)][string]$SourcePath,
    [Parameter(Mandatory)][string]$Name,
    [Parameter(Mandatory)][string]$SourceLabel,
    [Parameter(Mandatory)][string]$Ref
  )

  $OverlapKey = "${Target}:${Name}"
  if (-not $IncludeOptional -and $BuiltinOverlaps.ContainsKey($OverlapKey)) {
    $Builtin = $BuiltinOverlaps[$OverlapKey]
    if ($DryRun) {
      Write-Host "  [dry-run] skip $Name ($Target has built-in $Builtin; pass -IncludeOptional to install)"
    }
    else {
      Write-Host "  [skip] $Name ($Target has built-in $Builtin; pass -IncludeOptional to install)"
    }
    return
  }

  if ((-not $DryRun -or $SourceLabel -eq "ai-coding-stack") -and -not (Test-Path -LiteralPath (Join-Path $SourcePath "SKILL.md"))) {
    Fail "'$Name' missing SKILL.md at $SourcePath"
  }

  $Dst = Join-Path $DestDir $Name
  $Owned = $OwnedNames.Contains($Name)
  $DstExists = Test-PathExists $Dst

  if ($DryRun) {
    if ($DstExists -and -not $Owned) {
      Write-Host "  [dry-run] back up existing $Name -> $(Join-Path $BackupDir $Name)"
    }
    Write-Host "  [dry-run] install $Name -> $Dst"
    return
  }

  Ensure-TmpDir
  $StageRoot = Join-Path $script:TmpDir "stage"
  New-Item -ItemType Directory -Path $StageRoot -Force | Out-Null
  $Staged = Join-Path $StageRoot $Name
  Copy-Item -LiteralPath $SourcePath -Destination $Staged -Recurse -Force

  New-Item -ItemType Directory -Path $DestDir -Force | Out-Null
  if ($DstExists) {
    if ($Owned) {
      Remove-ExistingPath $Dst
    }
    else {
      New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null
      $BackupDst = Join-Path $BackupDir $Name
      if (Test-PathExists $BackupDst) {
        $BackupDst = Join-Path $BackupDir ("$Name-" + [System.Guid]::NewGuid().ToString("N").Substring(0, 6))
      }
      $DstItem = Get-Item -LiteralPath $Dst -Force
      if ($DstItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
        if ($DstItem.PSIsContainer) {
          [System.IO.Directory]::Move($Dst, $BackupDst)
        }
        else {
          [System.IO.File]::Move($Dst, $BackupDst)
        }
      }
      else {
        Move-Item -LiteralPath $Dst -Destination $BackupDst
      }
      Write-Host "  [backup] existing $Name -> $BackupDst"
    }
  }
  Move-Item -LiteralPath $Staged -Destination $Dst
  Write-Host "  installed $Name"

  [void]$OwnedNames.Add($Name)
  [void]$ManifestEntries.Add([ordered]@{ name = $Name; source = $SourceLabel; ref = $Ref })
}

# Runs git with an explicit argument array (so flags like -C / --quiet are never
# parsed by PowerShell) and returns stdout. Native stderr must not trip "Stop" on PS 5.1.
function Invoke-Git([string[]]$GitArgs, [switch]$AllowFailure) {
  $PrevPreference = $ErrorActionPreference
  $ErrorActionPreference = "Continue"
  try { $Output = @(& git @GitArgs 2>&1) }
  finally { $ErrorActionPreference = $PrevPreference }
  $Stdout = @($Output | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] } | ForEach-Object { "$_" })
  if ($LASTEXITCODE -ne 0) {
    if ($AllowFailure) { return $null }
    $Output | ForEach-Object { [Console]::Error.WriteLine("$_") }
    throw "git $($GitArgs -join ' ') failed"
  }
  return ($Stdout -join "`n").Trim()
}

function Install-FromRepo([hashtable]$Upstream) {
  $Label = $Upstream.Label
  $Ref = $Upstream.Ref
  $Skills = $RepoSkills[$Label]

  Write-Host ""
  Write-Host "==> Fetching curated skills from $Label @ $($Ref.Substring(0, 7)) ($($Skills.Count))"
  if ($Skills.Count -eq 0) { return }

  $CloneDir = ""
  if (-not $DryRun) {
    Ensure-TmpDir
    $CloneDir = Join-Path $script:TmpDir "src/$Label"
    $SparsePaths = @($Skills.Values)
    try {
      Invoke-Git @("-c", "init.defaultBranch=main", "init", "--quiet", $CloneDir) | Out-Null
      Invoke-Git @("-C", $CloneDir, "remote", "add", "origin", $Upstream.Repo) | Out-Null
      Invoke-Git @("-C", $CloneDir, "fetch", "--quiet", "--depth", "1", "--filter=blob:none", "origin", $Ref) | Out-Null
      Invoke-Git (@("-C", $CloneDir, "sparse-checkout", "set", "--") + $SparsePaths) | Out-Null
      Invoke-Git @("-C", $CloneDir, "-c", "advice.detachedHead=false", "checkout", "--quiet", "FETCH_HEAD") | Out-Null
    }
    catch {
      Fail "failed to fetch $Label @ $Ref from $($Upstream.Repo)"
    }
    $Actual = Invoke-Git @("-C", $CloneDir, "rev-parse", "HEAD")
    if ($Actual -ne $Ref) { Fail "$Label checked out $Actual, expected pinned $Ref" }
  }

  foreach ($Name in $Skills.Keys) {
    $SkillPath = if ($CloneDir) { Join-Path $CloneDir $Skills[$Name] } else { $Skills[$Name] }
    Install-Skill -SourcePath $SkillPath -Name $Name -SourceLabel $Label -Ref $Ref
  }
}

$PrunedNames = New-Object System.Collections.Generic.HashSet[string]

function Move-ToBackup([string]$Path, [string]$Name) {
  New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null
  $BackupDst = Join-Path $BackupDir $Name
  if (Test-PathExists $BackupDst) {
    $BackupDst = Join-Path $BackupDir ("$Name-" + [System.Guid]::NewGuid().ToString("N").Substring(0, 6))
  }
  $Item = Get-Item -LiteralPath $Path -Force
  if ($Item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
    if ($Item.PSIsContainer) {
      [System.IO.Directory]::Move($Path, $BackupDst)
    }
    else {
      [System.IO.File]::Move($Path, $BackupDst)
    }
  }
  else {
    Move-Item -LiteralPath $Path -Destination $BackupDst
  }
  return $BackupDst
}

function Invoke-HandleStaleSkills {
  $Stale = New-Object System.Collections.Generic.List[string]
  foreach ($Old in $PreviousEntries) {
    if ($SeenSkills.Contains($Old.name)) { continue }
    if (-not (Test-PathExists (Join-Path $DestDir $Old.name))) { continue }
    $Stale.Add($Old.name)
  }
  if ($Stale.Count -eq 0) { return }

  if ($PruneMode -eq "none") {
    Write-Warning "$($Stale.Count) previously installed skill(s) were removed from stack.conf: $($Stale -join ', ')"
    Write-Warning "Re-run with -Prune (move to backup) or -PruneDelete (permanently delete) to clean them up."
    return
  }

  Write-Host ""
  Write-Host "==> Pruning removed stack skills ($($Stale.Count), mode: $PruneMode)"
  foreach ($Name in $Stale) {
    $Dst = Join-Path $DestDir $Name
    if ($DryRun) {
      if ($PruneMode -eq "backup") {
        Write-Host "  [dry-run] prune (backup) $Name -> $(Join-Path $BackupDir $Name)"
      }
      else {
        Write-Host "  [dry-run] prune (delete) $Name"
      }
      continue
    }
    if ($PruneMode -eq "backup") {
      $BackupDst = Move-ToBackup $Dst $Name
      Write-Host "  [prune:backup] $Name -> $BackupDst"
    }
    else {
      Remove-ExistingPath $Dst
      Write-Host "  [prune:delete] $Name"
    }
    [void]$PrunedNames.Add($Name)
  }
}

function Write-Manifest {
  # Carry over prior stack-owned entries still present on disk (e.g. during -CustomOnly).
  $InstalledNames = @($ManifestEntries | ForEach-Object { $_.name })
  $Lines = New-Object System.Collections.Generic.List[string]

  foreach ($Old in $PreviousEntries) {
    if ($InstalledNames -contains $Old.name) { continue }
    if ($PrunedNames.Contains($Old.name)) { continue }
    if (-not (Test-PathExists (Join-Path $DestDir $Old.name))) { continue }
    $Obj = [pscustomobject]@{ name = $Old.name; source = $Old.source; ref = $Old.ref }
    $Lines.Add(($Obj | ConvertTo-Json -Compress -Depth 3))
  }
  foreach ($Entry in $ManifestEntries) {
    $Obj = [pscustomobject]@{ name = $Entry.name; source = $Entry.source; ref = $Entry.ref }
    $Lines.Add(($Obj | ConvertTo-Json -Compress -Depth 3))
  }

  New-Item -ItemType Directory -Path $DestDir -Force | Out-Null
  $Body = ($Lines | ForEach-Object { "    $_" }) -join ",`n"
  $Json = "{`n  `"installer`": `"ai-coding-stack`",`n  `"target`": `"$Target`",`n  `"updated_at`": `"$Timestamp`",`n  `"skills`": [`n$Body`n  ]`n}`n"
  $TmpManifest = "$ManifestPath.tmp"
  [System.IO.File]::WriteAllText($TmpManifest, $Json, $Utf8NoBom)
  Move-Item -LiteralPath $TmpManifest -Destination $ManifestPath -Force
}

$LocalRef = "local"
if (Get-Command git -ErrorAction SilentlyContinue) {
  $Head = Invoke-Git @("-C", $PSScriptRoot, "rev-parse", "--verify", "--quiet", "HEAD") -AllowFailure
  if ($Head) { $LocalRef = $Head }
}

$ManifestWritten = $false
try {
  Write-Host ""
  Write-Host "==> Installing custom skills ($($CustomSkills.Count))"
  foreach ($Skill in $CustomSkills) {
    Install-Skill -SourcePath (Join-Path $PSScriptRoot "skills/$Skill") -Name $Skill -SourceLabel "ai-coding-stack" -Ref $LocalRef
  }

  if (-not $CustomOnly) {
    foreach ($Upstream in $Repos) { Install-FromRepo $Upstream }
  }

  Invoke-HandleStaleSkills

  if (-not $DryRun) {
    Write-Manifest
    $ManifestWritten = $true
  }
}
finally {
  # Record partial installs if an earlier step failed, so the next run
  # recognizes those skills as stack-owned instead of backing them up.
  if (-not $DryRun -and -not $ManifestWritten -and $ManifestEntries.Count -gt 0) {
    try { Write-Manifest }
    catch { Write-Warning "Failed to write manifest: $_" }
  }
  if ($script:TmpDir -and (Test-Path -LiteralPath $script:TmpDir)) {
    Remove-Item -LiteralPath $script:TmpDir -Recurse -Force
  }
}

Write-Host ""
if ($DryRun) {
  Write-Host "  [dry-run] write manifest -> $ManifestPath"
}
else {
  Write-Host "Manifest: $ManifestPath"
}

$CmdPrefix = if ($Target -eq "codex") { "$" } else { "/" }

Write-Host ""
if ($DryRun) {
  Write-Host "Dry run complete (no files written)."
}
elseif ($CustomOnly) {
  Write-Host "Done (custom skills only)."
}
else {
  Write-Host "Done! Run ${CmdPrefix}skill-help in your coding agent to verify, or ${CmdPrefix}init-agent-md inside a repo."
}
