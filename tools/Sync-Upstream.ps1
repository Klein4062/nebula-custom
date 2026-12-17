# Run on custom. Only the fork's master is pushed, never custom or upstream.
[CmdletBinding()]
param([switch] $Merge)

$ErrorActionPreference = 'Stop'

function Invoke-SyncGit {
  & git @args
  if ($LASTEXITCODE -ne 0) { throw "Git failed: git $args" }
}

function Assert-SyncRemote([string[]] $Urls, [string] $Repository) {
  $allowed = @("https://github.com/$Repository", "git@github.com:$Repository")
  if ($Urls.Count -ne 1 -or ($Urls[0] -replace '\.git/?$', '') -notin $allowed) {
    throw "Unexpected remote. Expected github.com/$Repository. Check git remote -v."
  }
}

Push-Location (Split-Path -Parent $PSScriptRoot)
try {
  if ((Invoke-SyncGit branch --show-current) -ne 'custom') { throw 'Switch to custom first.' }
  if (Invoke-SyncGit status --porcelain) { throw 'Commit or stash local changes first.' }
  Assert-SyncRemote (Invoke-SyncGit remote get-url upstream) 'NebulaModTeam/nebula'
  Assert-SyncRemote (Invoke-SyncGit remote get-url origin) 'Klein4062/nebula-custom'
  Assert-SyncRemote (Invoke-SyncGit remote get-url --push --all origin) 'Klein4062/nebula-custom'

  Invoke-SyncGit fetch --no-recurse-submodules upstream refs/heads/master:refs/remotes/upstream/master
  Invoke-SyncGit fetch --no-recurse-submodules origin refs/heads/master:refs/remotes/origin/master
  $tip = Invoke-SyncGit rev-parse refs/remotes/upstream/master
  $fork = Invoke-SyncGit rev-parse refs/remotes/origin/master
  $heads = Invoke-SyncGit for-each-ref '--format=%(objectname)' refs/heads/master refs/remotes/origin/master
  foreach ($ref in $heads) {
    git merge-base --is-ancestor $ref $tip
    if ($LASTEXITCODE -ne 0) { throw 'master has independent commits. Inspect before syncing.' }
  }

  # Git rejects non-fast-forward updates and a master checked out in another worktree.
  Invoke-SyncGit fetch --no-tags --no-recurse-submodules . refs/remotes/upstream/master:refs/heads/master
  if ($fork -ne $tip) {
    Invoke-SyncGit push origin "${tip}:refs/heads/master"
  }
  Write-Host "Synced master at $tip"

  if ($Merge) {
    Invoke-SyncGit merge --no-edit refs/remotes/upstream/master
    Invoke-SyncGit submodule update --init --recursive
    Write-Host 'Review and test custom locally before running git push origin custom.'
  } else {
    Write-Host 'custom is unchanged. Pending upstream commits:'
    Invoke-SyncGit rev-list --count HEAD..refs/remotes/upstream/master
  }
} finally {
  Pop-Location
}
