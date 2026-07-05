param(
    [Parameter(Mandatory = $true)]
    [string]$Branch,

    [Parameter(Mandatory = $true)]
    [string]$Message,

    [string]$Base = "main",
    [string]$Title = "",
    [string]$Body = "",
    [switch]$Merge,
    [switch]$DeleteBranch
)

$ErrorActionPreference = "Stop"

function Require-Command {
    param([string]$Name)

    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "'$Name' command was not found. Install it and make sure it is on PATH."
    }
}

Require-Command "git"
Require-Command "gh"

$repoRoot = git rev-parse --show-toplevel
Set-Location $repoRoot

$currentBranch = git branch --show-current
if ($currentBranch -ne $Branch) {
    $branchExists = git rev-parse --verify $Branch 2>$null
    if ($LASTEXITCODE -eq 0) {
        git switch $Branch
    } else {
        git fetch origin $Base
        git switch -c $Branch "origin/$Base"
    }
}

git status --short
if (-not (git status --porcelain)) {
    Write-Host "No changes to commit."
    exit 0
}

git add --all
git commit -m $Message
git push -u origin $Branch

if ([string]::IsNullOrWhiteSpace($Title)) {
    $Title = $Message
}

$existingPr = gh pr list --head $Branch --base $Base --json number --jq ".[0].number"
if ([string]::IsNullOrWhiteSpace($existingPr)) {
    gh pr create --base $Base --head $Branch --title $Title --body $Body
} else {
    Write-Host "PR already exists: #$existingPr"
}

if ($Merge) {
    if ($DeleteBranch) {
        gh pr merge $Branch --merge --delete-branch
    } else {
        gh pr merge $Branch --merge
    }
}
