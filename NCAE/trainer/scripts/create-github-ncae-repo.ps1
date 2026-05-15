<#
.SYNOPSIS
  Creates https://github.com/duskdemon83/NCAE if it does not exist yet.

.EXAMPLE
  $env:GITHUB_TOKEN = "ghp_..."   # classic PAT with repo scope, or fine-grained with Contents+Administration
  .\NCAE\trainer\scripts\create-github-ncae-repo.ps1
#>
[CmdletBinding()]
param(
  [string]$Owner = "duskdemon83",
  [string]$Repo = "NCAE",
  [string]$Token = $env:GITHUB_TOKEN
)

$ErrorActionPreference = "Stop"
if ([string]::IsNullOrWhiteSpace($Token)) {
  throw "Set GITHUB_TOKEN to a PAT with repo create permission (see script header)."
}

$uri = "https://api.github.com/repos/$Owner/$Repo"
$headers = @{
  Accept                 = "application/vnd.github+json"
  Authorization          = "Bearer $Token"
  "X-GitHub-Api-Version" = "2022-11-28"
}

try {
  $null = Invoke-RestMethod -Uri $uri -Headers $headers -Method Get
  Write-Host "Repository $Owner/$Repo already exists."
  exit 0
} catch {
  if ($_.Exception.Response.StatusCode.value__ -ne 404) {
    throw
  }
}

$body = @{
  name        = $Repo
  description = "NCAE lab: service subfolders (web, DNS, mail, DB, Mikrotik, trainer)"
  private     = $false
  auto_init   = $false
} | ConvertTo-Json

Invoke-RestMethod -Uri "https://api.github.com/user/repos" -Headers $headers -Method Post -Body $body -ContentType "application/json"
Write-Host "Created https://github.com/$Owner/$Repo â€” run: git push -u origin main"
