<#
.SYNOPSIS
    AI Engineering Studio - Windows uninstaller (native Windows x64).

.DESCRIPTION
    NOT TESTED on a native Windows x64 machine.

    Removes only what aes-install.ps1 adds: plugins installed from the 'ai-engineering-studio' marketplace
    and, when nothing of ours is left, that marketplace registration. It never touches your project files,
    your .mcp.json, MCP servers you registered, or settings that are not ours. It does not change the
    PowerShell execution policy.

    Without -Modules every installed plugin of ours at the chosen scope is removed (orchestrator last).
    With -Modules only those modules are removed and the orchestrator stays.

.PARAMETER Modules
    Remove only these modules (mechanical,electronics,control,verification | all).

.PARAMETER Scope
    user (default) or project.

.PARAMETER ProjectDir
    Project for -Scope project (default: current directory).

.PARAMETER KeepMarketplace
    Never remove the marketplace registration.

.PARAMETER RemoveMarketplace
    Also remove the marketplace registration after a project-scope removal
    (default for project scope: keep, because it is declared per user).

.PARAMETER KeepData
    Keep each plugin's persistent data directory.

.PARAMETER Force
    Also remove a plugin that another installed plugin of ours depends on
    (default: such a plugin is kept and reported).

.PARAMETER Source
    Extracted package root, used only to read declared plugin dependencies
    (default: derived from this script location).

.PARAMETER Yes
    Do not ask for confirmation.

.PARAMETER DryRun
    Print what would be removed; change nothing.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\platform\windows\uninstall\aes-uninstall.ps1 -DryRun

    "-ExecutionPolicy Bypass" on the command line applies to that one process only and is not saved.

.NOTES
    Exit codes: 0 ok, 1 failure, 2 usage, 3 claude CLI not found, 7 a removal step failed.
#>
[CmdletBinding()]
param(
    [string]$Modules,
    [ValidateSet('user', 'project')]
    [string]$Scope = 'user',
    [string]$ProjectDir,
    [switch]$KeepMarketplace,
    [switch]$RemoveMarketplace,
    [switch]$KeepData,
    [switch]$Force,
    [string]$Source,
    [switch]$Yes,
    [switch]$DryRun
)

$ErrorActionPreference = 'Continue'
. (Join-Path (Join-Path $PSScriptRoot '..') 'lib\aes-common.ps1')
$script:AesDryRun = [bool]$DryRun

if ($KeepMarketplace -and $RemoveMarketplace) {
    Stop-Aes $script:ExUsage '-KeepMarketplace and -RemoveMarketplace contradict each other'
}
if (-not (Find-AesClaude)) {
    Stop-Aes $script:ExNoClaude "the 'claude' command was not found on PATH; there is nothing the CLI can remove."
}

if ($Scope -eq 'project') {
    if (-not $ProjectDir) { $ProjectDir = (Get-Location).Path }
    if (-not (Test-Path -LiteralPath $ProjectDir -PathType Container)) {
        Stop-Aes $script:ExUsage "project directory not found: $ProjectDir"
    }
    $projectAbs = (Resolve-Path -LiteralPath $ProjectDir).ProviderPath.TrimEnd('\')
} else {
    $projectAbs = (Get-Location).Path
}

$modulesSet = $PSBoundParameters.ContainsKey('Modules')
$sel = @()
if ($modulesSet) {
    $sel = ConvertTo-AesModuleList $Modules
    if ($null -eq $sel) {
        Stop-Aes $script:ExUsage ("invalid -Modules value '{0}'. Valid: mechanical, electronics, control, verification, all." -f $script:AesBadModule)
    }
    if (@($sel).Count -eq 0) { Stop-Aes $script:ExUsage '-Modules selected nothing to remove' }
}

$toRemove = @()
$failed = @()
Push-Location -LiteralPath $projectAbs
try {
    $installed = @(Get-AesInstalled)

    # ---- what is installed of ours at this scope ---------------------------------------------
    if ($modulesSet) {
        foreach ($m in $sel) {
            $p = Get-AesModulePlugin $m
            if (Test-AesInstalled $installed $p $Scope) { $toRemove += $p }
        }
    } else {
        foreach ($m in $script:AesAllModules) {
            $p = Get-AesModulePlugin $m
            if (Test-AesInstalled $installed $p $Scope) { $toRemove += $p }
        }
        if (Test-AesInstalled $installed $script:AesOrchestrator $Scope) { $toRemove += $script:AesOrchestrator }
    }
    # keep a plugin that another installed plugin of ours still depends on (Claude Code removes it with only a warning)
    $keptMsg = @()
    if (-not $Force -and $toRemove.Count -gt 0) {
        if (-not $Source) { $Source = Join-Path $PSScriptRoot '..\..\..' }
        $pkg = $null
        if (Test-Path -LiteralPath $Source -PathType Container) { $pkg = (Resolve-Path -LiteralPath $Source).ProviderPath }
        if (-not $pkg -or -not (Test-Path -LiteralPath (Join-Path (Join-Path $pkg '.claude-plugin') 'marketplace.json'))) {
            Write-AesWarn 'package folder not found; cannot check plugin dependencies before removing (use -Source DIR)'
        } else {
            $newRemove = @()
            foreach ($p in $toRemove) {
                $neededBy = @()
                foreach ($m in $script:AesAllModules) {
                    $q = Get-AesModulePlugin $m
                    if ($q -eq $p -or $toRemove -contains $q) { continue }
                    if (-not (Test-AesInstalled $installed $q $Scope)) { continue }
                    if (@(Get-AesPluginDependencies (Get-AesPluginJsonPath $pkg $q)) -contains $p) { $neededBy += $q }
                }
                if ($neededBy.Count -gt 0) { $keptMsg += ('{0}(needed by {1})' -f $p, ($neededBy -join ' ')) }
                else { $newRemove += $p }
            }
            $toRemove = @($newRemove)
            if ($keptMsg.Count -gt 0) {
                Write-AesWarn ('kept because other installed plugins depend on them: ' + ($keptMsg -join ' ') + ' (use -Force to remove anyway)')
            }
        }
    }
    if ($toRemove.Count -eq 0 -and $keptMsg.Count -eq 0) {
        Write-AesInfo ("no plugin of ours is installed at scope '{0}' (nothing to remove)" -f $Scope)
    }

    Write-Host ''
    Write-Host 'Plan:'
    if ($toRemove.Count -gt 0) { Write-Host ("  remove plugins : {0} (scope: {1})" -f ($toRemove -join ' '), $Scope) }
    if ($script:AesDryRun) { Write-Host '  mode           : DRY RUN (nothing is changed)' }
    Write-Host ''
    if ($toRemove.Count -gt 0 -and -not $script:AesDryRun -and -not $Yes -and (Test-AesInteractive)) {
        if (-not (Confirm-Aes 'Proceed?')) { Stop-Aes $script:ExFail 'cancelled; nothing was changed' }
    }

    # ---- removal -----------------------------------------------------------------------------
    foreach ($p in $toRemove) {
        Write-AesInfo ("removing {0}@{1} (scope: {2})" -f $p, $script:AesMarketplace, $Scope)
        $cli = @('plugin', 'uninstall', ($p + '@' + $script:AesMarketplace), '--scope', $Scope)
        if ($KeepData) { $cli += '--keep-data' }
        if (-not (Invoke-AesClaudeWrite $cli)) { $failed += $p }
    }

    # ---- marketplace registration ------------------------------------------------------------
    # Removed only when no plugin of ours remains installed anywhere the CLI reports (re-read after removal).
    if ($KeepMarketplace) {
        Write-AesInfo 'keeping the marketplace registration (-KeepMarketplace)'
    } elseif ($Scope -eq 'project' -and -not $RemoveMarketplace) {
        Write-AesInfo 'keeping the user-level marketplace registration (project scope; use -RemoveMarketplace to remove it)'
    } elseif ($modulesSet -and -not $RemoveMarketplace) {
        Write-AesInfo 'keeping the marketplace registration (only some modules were removed)'
    } elseif ($null -ne (Get-AesRegisteredMarketplacePath)) {
        $suffix = '@' + $script:AesMarketplace
        $remaining = @(Get-AesInstalled -All | Where-Object { $_.Id.EndsWith($suffix) })
        if ($script:AesDryRun -and $Scope -eq 'user') {
            # nothing was removed in dry-run mode: subtract the user-scope plugins that would have been removed
            $remaining = @($remaining | Where-Object { -not ($_.Scope -eq 'user' -and ($toRemove -contains $_.Id.Substring(0, $_.Id.Length - $suffix.Length))) })
        }
        if ($remaining.Count -gt 0 -and -not $RemoveMarketplace) {
            $names = ($remaining | ForEach-Object { '{0}({1})' -f $_.Id, $_.Scope }) -join ' '
            Write-AesInfo ("keeping the marketplace registration; still installed: {0}" -f $names)
        } else {
            Write-AesInfo ("removing marketplace '{0}'" -f $script:AesMarketplace)
            if (-not (Invoke-AesClaudeWrite @('plugin', 'marketplace', 'remove', $script:AesMarketplace))) { $failed += 'marketplace' }
        }
    } else {
        Write-AesInfo ("marketplace '{0}' is not registered (nothing to remove)" -f $script:AesMarketplace)
    }
} finally {
    Pop-Location
}

Write-Host ''
if ($failed.Count -gt 0) {
    Write-AesErr ('failed: ' + ($failed -join ' '))
    exit $script:ExStepFailed
}
if ($script:AesDryRun) { Write-Host 'Dry run finished. Nothing was changed.' }
else { Write-Host 'Done. Start a new Claude Code session so the removal takes effect.' }
Write-Host 'Not touched: your project files, your .mcp.json and any MCP servers you registered.'
Write-Host 'To remove a server you registered yourself: claude mcp remove <name> --scope <scope>'
exit $script:ExOk
