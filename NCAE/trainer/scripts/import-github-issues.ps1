<#
.SYNOPSIS
  Creates labels, milestones, and issues on GitHub from docs/backlog.md (mirrored here).

.DESCRIPTION
  Uses the GitHub REST API. Requires a token with **issues** and **contents** (read) on the repo,
  or classic **repo** scope for private repositories.

  Set environment variable GITHUB_TOKEN, or pass -Token.

.PARAMETER Owner
  GitHub organization or user name (e.g. duskd).

.PARAMETER Repo
  Repository name (e.g. ncae-trainer).

.PARAMETER DryRun
  If set, prints planned API calls without mutating GitHub.

.EXAMPLE
  $env:GITHUB_TOKEN = "ghp_..."   # or fine-grained PAT
  .\scripts\import-github-issues.ps1 -Owner myuser -Repo ncae-trainer
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)][string]$Owner,
  [Parameter(Mandatory = $true)][string]$Repo,
  [string]$Token = $env:GITHUB_TOKEN,
  [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$script:TrainerDryRun = $DryRun.IsPresent

if (-not $script:TrainerDryRun -and [string]::IsNullOrWhiteSpace($Token)) {
  throw "GITHUB_TOKEN is empty. Set it or pass -Token (not required when -DryRun)."
}
if ($script:TrainerDryRun -and [string]::IsNullOrWhiteSpace($Token)) {
  $Token = "dry-run-not-used"
}

$api = "https://api.github.com/repos/$Owner/$Repo"
$headers = @{
  Accept                 = "application/vnd.github+json"
  Authorization          = "Bearer $Token"
  "X-GitHub-Api-Version" = "2022-11-28"
}

function Invoke-GH {
  param(
    [string]$Method,
    [string]$Uri,
    [object]$Body = $null
  )
  $params = @{
    Uri     = $Uri
    Method  = $Method
    Headers = $headers
  }
  if ($null -ne $Body) {
    $params.ContentType = "application/json"
    $params.Body = ($Body | ConvertTo-Json -Depth 20 -Compress)
  }
  if ($script:TrainerDryRun) {
    Write-Host "DRY $Method $Uri body=$($params.Body)"
    return $null
  }
  return Invoke-RestMethod @params
}

function Ensure-Label {
  param([string]$Name, [string]$Color, [string]$Description)
  if ($script:TrainerDryRun) {
    Write-Host "DRY label: $Name"
    return
  }
  $uri = "$api/labels"
  $body = @{ name = $Name; color = $Color; description = $Description }
  try {
    Invoke-GH -Method Post -Uri $uri -Body $body | Out-Null
    Write-Host "Created label $Name"
  } catch {
    if ($_.Exception.Response.StatusCode.value__ -eq 422) {
      Write-Host "Label exists (skip): $Name"
    } else {
      throw
    }
  }
}

function Get-MilestonesMap {
  if ($script:TrainerDryRun) { return @{} }
  $list = Invoke-GH -Method Get -Uri "$api/milestones?state=all&per_page=100"
  $map = @{}
  foreach ($m in $list) {
    $map[$m.title] = $m.number
  }
  return $map
}

function Ensure-Milestone {
  param([string]$Title, [string]$Description)
  if ($script:TrainerDryRun) {
    Write-Host "DRY milestone: $Title"
    return 1
  }
  $map = Get-MilestonesMap
  if ($map.ContainsKey($Title)) {
    Write-Host "Milestone exists (skip): $Title (#$($map[$Title]))"
    return $map[$Title]
  }
  $uri = "$api/milestones"
  $body = @{ title = $Title; description = $Description; state = "open" }
  $created = Invoke-GH -Method Post -Uri $uri -Body $body
  Write-Host "Created milestone $($created.title) (#$($created.number))"
  return $created.number
}

function Get-ExistingIssueTitles {
  $titles = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  $page = 1
  $maxPages = 100
  while ($page -le $maxPages) {
    $uri = "$api/issues?state=all&per_page=100&page=$page"
    $batch = Invoke-GH -Method Get -Uri $uri
    if ($null -eq $batch) { break }
    $items = @($batch)
    if ($items.Count -eq 0) { break }
    foreach ($it in $items) {
      if ($null -eq $it) { continue }
      if ($it.pull_request) { continue }
      [void]$titles.Add($it.title)
    }
    if ($items.Count -lt 100) { break }
    $page++
  }
  if ($page -gt $maxPages) {
    Write-Warning "Stopped listing issues after $maxPages pages (safety cap)."
  }
  return $titles
}

function New-Issue {
  param(
    [string]$Title,
    [string]$Body,
    [string[]]$Labels,
    [Nullable[int]]$Milestone
  )
  $payload = @{ title = $Title; body = $Body; labels = $Labels }
  if ($null -ne $Milestone) {
    $payload.milestone = $Milestone
  }
  $created = Invoke-GH -Method Post -Uri "$api/issues" -Body $payload
  Write-Host "Created issue #$($created.number): $Title"
}

# --- Labels (epics)
foreach ($row in @(
    @{ n = "epic:E-01"; c = "0E8A16"; d = "Scenario runtime MVP" },
    @{ n = "epic:E-02"; c = "1D76DB"; d = "Inject scheduler" },
    @{ n = "epic:E-03"; c = "5319E7"; d = "Scenario pack library" },
    @{ n = "epic:E-04"; c = "B60205"; d = "Safety, reset, snapshots" },
    @{ n = "epic:E-05"; c = "FBCA04"; d = "Coach / team reporting" }
  )) {
  Ensure-Label -Name $row.n -Color $row.c -Description $row.d
}

# Sprint + type labels
foreach ($s in 1..5) {
  Ensure-Label -Name "sprint:$s" -Color "FEF2C0" -Description "Sprint $s"
}
foreach ($row in @(
    @{ n = "type:story"; c = "C2E0C6"; d = "User story" },
    @{ n = "type:task"; c = "D4C5F9"; d = "Engineering task" },
    @{ n = "type:docs"; c = "F9D0C4"; d = "Documentation" }
  )) {
  Ensure-Label -Name $row.n -Color $row.c -Description $row.d
}

# --- Milestones (sprints)
$milestoneNum = @{}
foreach ($s in 1..5) {
  $title = "Sprint $s"
  $desc = switch ($s) {
    1 { "Foundation + smoke scenario" }
    2 { "Doctor + list + schema hardening" }
    3 { "First timeline inject" }
    4 { "Availability + hardening packs" }
    5 { "Reporting + seeds" }
    Default { "" }
  }
  $milestoneNum[$s] = Ensure-Milestone -Title $title -Description $desc
}

if ($script:TrainerDryRun) {
  $existing = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
} else {
  $existing = Get-ExistingIssueTitles
}

$issues = @(
  @{ id = "S1-I-001"; sprint = 1; epic = "E-01"; issueType = "story"; title = "Add Python package scaffold + README"; ac = @("`pip install -e .` installs `trainer` console script") },
  @{ id = "S1-I-002"; sprint = 1; epic = "E-01"; issueType = "story"; title = "Parse ``scenario.yaml`` minimal schema"; ac = @("Invalid YAML fails with exit 2 and clear message") },
  @{ id = "S1-I-003"; sprint = 1; epic = "E-01"; issueType = "story"; title = "Implement ``trainer list``"; ac = @("Lists ``tutorial-01`` from bundled scenarios dir") },
  @{ id = "S1-I-004"; sprint = 1; epic = "E-01"; issueType = "story"; title = "Implement ``trainer run tutorial-01``"; ac = @("Runs validators; prints PASS/FAIL summary") },
  @{ id = "S1-I-005"; sprint = 1; epic = "E-01"; issueType = "story"; title = "Bundle ``tutorial-01`` with noop check"; ac = @("Validator exits 0; documented in README (``checks/ok.py`` and optional ``checks/ok.sh`` on Linux)") },

  @{ id = "S2-I-001"; sprint = 2; epic = "E-01"; issueType = "story"; title = "``trainer doctor`` command"; ac = @("Checks Python, PyYAML, scenarios path") },
  @{ id = "S2-I-002"; sprint = 2; epic = "E-04"; issueType = "story"; title = "Scenario path sandbox"; ac = @("Rejects traversal paths by default") },
  @{ id = "S2-I-003"; sprint = 2; epic = "E-01"; issueType = "task"; title = "Schema version field + validation"; ac = @("Warn on unknown ``schema_version``") },
  @{ id = "S2-I-004"; sprint = 2; epic = "E-04"; issueType = "docs"; title = "Document VM snapshot workflow"; ac = @("Linked from README") },

  @{ id = "S3-I-001"; sprint = 3; epic = "E-02"; issueType = "story"; title = "Timeline inject MVP"; ac = @("One delayed shell inject before validators") },
  @{ id = "S3-I-002"; sprint = 3; epic = "E-02"; issueType = "task"; title = "Inject audit log to state dir"; ac = @("Append-only JSON lines") },

  @{ id = "S4-I-001"; sprint = 4; epic = "E-03"; issueType = "story"; title = "Scenario: availability drill"; ac = @("systemd unit stop inject + recovery checks") },
  @{ id = "S4-I-002"; sprint = 4; epic = "E-03"; issueType = "story"; title = "Scenario: simple hardening drill"; ac = @("Permission/firewall delta with checks") },

  @{ id = "S5-I-001"; sprint = 5; epic = "E-05"; issueType = "story"; title = "``--report-json`` stable schema"; ac = @("Documented JSON v1") },
  @{ id = "S5-I-002"; sprint = 5; epic = "E-05"; issueType = "story"; title = "``--seed`` for RNG / inject order"; ac = @("Same seed → same order in golden test") }
)

foreach ($row in $issues) {
  $fullTitle = "$($row.id): $($row.title)"
  if ($existing.Contains($fullTitle)) {
    Write-Host "Issue exists (skip): $fullTitle"
    continue
  }

  $acLines = ($row.ac | ForEach-Object { "- $_" }) -join "`n"
  $body = @"
## Acceptance criteria

$acLines

## Tracker

| Field | Value |
|-------|-------|
| Backlog ID | $($row.id) |
| Epic | $($row.epic) |
| Type | $($row.issueType) |
| Sprint | $($row.sprint) |

_Generated by ``scripts/import-github-issues.ps1`` from ``docs/backlog.md``._
"@

  $labels = @(
    "epic:$($row.epic)",
    "sprint:$($row.sprint)",
    "type:$($row.issueType)"
  )

  $ms = $milestoneNum[$row.sprint]
  if ($script:TrainerDryRun) {
    Write-Host "DRY issue: $fullTitle labels=$($labels -join ',') milestone=$ms"
    continue
  }
  New-Issue -Title $fullTitle -Body $body -Labels $labels -Milestone $ms
}

Write-Host "Done."
