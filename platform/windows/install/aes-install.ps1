<#
.SYNOPSIS
    AI Engineering Studio - Windows installer (native Windows x64).

.DESCRIPTION
    NOT TESTED on a native Windows x64 machine.

    Registers the extracted package as a Claude Code marketplace and installs the selected plugins.
    It never writes MCP server settings: MCP servers are optional templates that you merge yourself
    (see platform\windows\config-templates\README.md). It does not change the PowerShell execution policy.

    The engineering-orchestrator plugin is always installed. The script is idempotent and honours
    CLAUDE_CONFIG_DIR.

.PARAMETER Modules
    Comma separated: mechanical,electronics,control,verification | all | none.
    Without it the script asks one question per module (it stops when there is no interactive console).

.PARAMETER Scope
    user (default) or project. Project scope writes enabledPlugins into .claude\settings.json of -ProjectDir.

.PARAMETER ProjectDir
    Target project for -Scope project (default: current directory).

.PARAMETER Source
    Extracted package root (default: derived from this script location).

.PARAMETER ReplaceMarketplace
    Re-register the marketplace when it is registered from another folder.

.PARAMETER RequireDeps
    Treat a missing optional external tool (LTspice, MATLAB, SolidWorks, Codex) as an error.

.PARAMETER Validate
    Run "claude plugin validate --strict" on the package first.

.PARAMETER Yes
    Do not ask for confirmation.

.PARAMETER DryRun
    Print what would change; change nothing.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\platform\windows\install\aes-install.ps1 -Modules electronics,control -DryRun

    "-ExecutionPolicy Bypass" on the command line applies to that one process only and is not saved.
    Alternatively, in an open PowerShell window: Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned

.NOTES
    Exit codes: 0 ok, 1 failure, 2 usage, 3 claude CLI not found, 4 claude CLI too old, 5 package problem,
    6 missing dependency (-RequireDeps), 7 an install step failed.
#>
[CmdletBinding()]
param(
    [string]$Modules,
    [ValidateSet('user', 'project')]
    [string]$Scope = 'user',
    [string]$ProjectDir,
    [string]$Source,
    [switch]$ReplaceMarketplace,
    [switch]$RequireDeps,
    [switch]$Validate,
    [switch]$Yes,
    [switch]$DryRun
)

$ErrorActionPreference = 'Continue'
. (Join-Path (Join-Path $PSScriptRoot '..') 'lib\aes-common.ps1')
$script:AesDryRun = [bool]$DryRun

# ---- 1. environment checks (read-only) ------------------------------------------------------
if ($env:OS -ne 'Windows_NT') {
    Write-AesWarn 'this is the Windows package; the operating system does not look like Windows.'
}
$arch = $env:PROCESSOR_ARCHITEW6432
if (-not $arch) { $arch = $env:PROCESSOR_ARCHITECTURE }
if ($arch -ne 'AMD64') {
    Write-AesWarn ("the Windows package targets x64 (AMD64); detected '{0}'. Not tested there." -f $arch)
}

if (-not (Find-AesClaude)) {
    Stop-Aes $script:ExNoClaude "the 'claude' command was not found on PATH. Install Claude Code first, open a new PowerShell window and run this script again."
}
$claudeVer = Get-AesClaudeVersion
if ($null -eq $claudeVer) {
    Stop-Aes $script:ExOldClaude ("could not determine the Claude Code version ('claude --version' printed nothing usable). Minimum supported: {0}." -f $script:AesMinClaude)
}
if ($claudeVer -lt $script:AesMinClaude) {
    Stop-Aes $script:ExOldClaude ("Claude Code {0} is older than the minimum {1}. Update Claude Code and run this script again." -f $claudeVer, $script:AesMinClaude)
}
Write-AesInfo ("Claude Code {0} (minimum {1})" -f $claudeVer, $script:AesMinClaude)
if ($env:CLAUDE_CONFIG_DIR) {
    Write-AesInfo 'CLAUDE_CONFIG_DIR is set: plugins and marketplace settings go to that configuration directory.'
}

# package root
if (-not $Source) { $Source = Join-Path $PSScriptRoot '..\..\..' }
if (-not (Test-Path -LiteralPath $Source -PathType Container)) {
    Stop-Aes $script:ExBadSource "package folder not found: $Source"
}
$sourceAbs = (Resolve-Path -LiteralPath $Source).ProviderPath.TrimEnd('\')
$mktFile = Join-Path (Join-Path $sourceAbs '.claude-plugin') 'marketplace.json'
if (-not (Test-Path -LiteralPath $mktFile)) {
    Stop-Aes $script:ExBadSource "no .claude-plugin\marketplace.json under the package folder (is this the extracted package root?): $sourceAbs"
}
$mktText = Get-Content -LiteralPath $mktFile -Raw
if ($mktText -notmatch ('"name"\s*:\s*"' + [regex]::Escape($script:AesMarketplace) + '"')) {
    Stop-Aes $script:ExBadSource ("marketplace.json does not declare the marketplace '{0}'" -f $script:AesMarketplace)
}

# modules
if (-not $PSBoundParameters.ContainsKey('Modules')) {
    if ((Test-AesInteractive) -and -not $Yes) {
        Write-Host 'Select modules (the orchestrator is always installed):'
        $picked = @()
        foreach ($m in $script:AesAllModules) {
            if (Confirm-Aes ("  install module '{0}'?" -f $m)) { $picked += $m }
        }
        $Modules = ($picked -join ',')
    } else {
        Stop-Aes $script:ExUsage 'no -Modules given and no interactive console. Use e.g. -Modules mechanical,electronics,control,verification (or -Modules none).'
    }
}
$sel = ConvertTo-AesModuleList $Modules
if ($null -eq $sel) {
    Stop-Aes $script:ExUsage ("invalid -Modules value '{0}'. Valid: mechanical, electronics, control, verification, all, none." -f $script:AesBadModule)
}

$selectedPlugins = @()
foreach ($m in $sel) { $selectedPlugins += (Get-AesModulePlugin $m) }
foreach ($p in (@($script:AesOrchestrator) + $selectedPlugins)) {
    if (-not (Test-Path -LiteralPath (Get-AesPluginJsonPath $sourceAbs $p))) {
        Stop-Aes $script:ExBadSource "plugin '$p' is missing from the package (plugins\$p\.claude-plugin\plugin.json). Extract the archive again."
    }
}

# declared plugin dependencies (plugin.json "dependencies") are installed too: Claude Code would add them
# anyway, so the plan shows them and the dependency report covers them
$depPlugins = @()
$known = @($script:AesOrchestrator) + $selectedPlugins
$changed = $true
while ($changed) {
    $changed = $false
    foreach ($p in (@($script:AesOrchestrator) + $selectedPlugins + $depPlugins)) {
        foreach ($d in @(Get-AesPluginDependencies (Get-AesPluginJsonPath $sourceAbs $p))) {
            if ($known -notcontains $d) {
                if (-not (Test-Path -LiteralPath (Get-AesPluginJsonPath $sourceAbs $d))) {
                    Stop-Aes $script:ExBadSource "plugin '$p' depends on '$d', which is missing from the package. Extract the archive again."
                }
                $depPlugins += $d
                $known += $d
                $changed = $true
            }
        }
    }
}
# install order: orchestrator, then plugins that others depend on, then the rest
$allPlugins = @($selectedPlugins) + @($depPlugins)
$neededByOthers = @()
foreach ($p in (@($script:AesOrchestrator) + $allPlugins)) {
    $neededByOthers += @(Get-AesPluginDependencies (Get-AesPluginJsonPath $sourceAbs $p))
}
$plugins = @($script:AesOrchestrator)
foreach ($p in $allPlugins) { if ($neededByOthers -contains $p) { $plugins += $p } }
foreach ($p in $allPlugins) { if ($neededByOthers -notcontains $p) { $plugins += $p } }
# modules whose plugin gets installed (including dependencies) are the ones the dependency report covers
$sel = @($script:AesAllModules | Where-Object { $plugins -contains (Get-AesModulePlugin $_) })
if ($depPlugins.Count -gt 0) { Write-AesInfo ('also installing declared dependencies: ' + ($depPlugins -join ' ')) }

# project scope target
if ($Scope -eq 'project') {
    if (-not $ProjectDir) { $ProjectDir = (Get-Location).Path }
    if (-not (Test-Path -LiteralPath $ProjectDir -PathType Container)) {
        Stop-Aes $script:ExUsage "project directory not found: $ProjectDir"
    }
    $projectAbs = (Resolve-Path -LiteralPath $ProjectDir).ProviderPath.TrimEnd('\')
    if ($projectAbs -ieq $sourceAbs) {
        Stop-Aes $script:ExUsage 'the project directory is the package folder itself. Use your own project folder with -ProjectDir.'
    }
} else {
    $projectAbs = (Get-Location).Path
    if ($ProjectDir) { Write-AesWarn '-ProjectDir is ignored with -Scope user' }
}

# ---- 2. dependency report (read-only) -------------------------------------------------------
$missingDeps = 0
$py = Find-AesPython
if ($py) { Write-AesStatus 'FOUND' ("python ({0}) - used by plugin helper scripts" -f $py) }
else {
    Write-AesStatus 'MISSING' 'python - plugin helper scripts and hooks that use it will not run'
    $missingDeps++
}
foreach ($m in $sel) {
    switch ($m) {
        'mechanical' {
            $sw = Find-AesSolidWorks
            if ($sw) { Write-AesStatus 'FOUND' ("mechanical: {0}" -f $sw) }
            else {
                Write-AesStatus 'MISSING' 'mechanical: SolidWorks - only needed for CAD execution; planning and calculations work without it'
                $missingDeps++
            }
            Write-AesStatus 'UNVERIFIED' 'mechanical: SolidWorks detection uses documented install locations only'
        }
        'electronics' {
            $lt = Find-AesLtspice
            if ($lt) { Write-AesStatus 'FOUND' 'electronics: LTspice' }
            else {
                Write-AesStatus 'MISSING' 'electronics: LTspice - needed to run simulations; planning and review work without it'
                $missingDeps++
            }
        }
        'control' {
            $ml = Find-AesMatlab
            if ($ml) { Write-AesStatus 'FOUND' ("control: {0}" -f $ml) }
            else {
                Write-AesStatus 'MISSING' 'control: MATLAB - needed to run analyses; install it from MathWorks under your own licence'
                $missingDeps++
            }
        }
        'verification' {
            $cx = Find-AesCodex
            if ($cx) { Write-AesStatus 'FOUND' 'verification: Codex CLI (optional)' }
            else {
                Write-AesStatus 'MISSING' "verification: Codex CLI (optional) - without it the plugin reports 'independent review NOT performed'"
                $missingDeps++
            }
        }
    }
}
if ($missingDeps -gt 0 -and $RequireDeps) {
    Stop-Aes $script:ExMissingDep ("{0} dependency item(s) missing and -RequireDeps was given. Nothing was changed." -f $missingDeps)
}

# ---- 3. optional package validation (read-only) ---------------------------------------------
if ($Validate) {
    Write-AesInfo 'validating the package (claude plugin validate --strict)'
    $null = Invoke-AesClaudeRead @('plugin', 'validate', $sourceAbs, '--strict')
    if ($LASTEXITCODE -ne 0) {
        Stop-Aes $script:ExBadSource "package validation failed. Run 'claude plugin validate `"$sourceAbs`" --strict' to see why. Nothing was changed."
    }
    Write-AesInfo 'package validation passed'
}

# ---- 4. plan and confirmation ---------------------------------------------------------------
Write-Host ''
Write-Host 'Plan:'
Write-Host ("  marketplace : {0} (from the extracted package folder)" -f $script:AesMarketplace)
Write-Host ("  plugins     : {0}" -f ($plugins -join ' '))
if ($Scope -eq 'project') {
    Write-Host ("  scope       : project (writes enabledPlugins into .claude\settings.json of {0})" -f $projectAbs)
} else {
    Write-Host '  scope       : user'
}
if ($script:AesDryRun) { Write-Host '  mode        : DRY RUN (nothing is changed)' }
Write-Host ''
if (-not $script:AesDryRun -and -not $Yes -and (Test-AesInteractive)) {
    if (-not (Confirm-Aes 'Proceed?')) { Stop-Aes $script:ExFail 'cancelled; nothing was changed' }
}

# ---- 5. marketplace registration ------------------------------------------------------------
$regPath = Get-AesRegisteredMarketplacePath
if ($null -eq $regPath) {
    Write-AesInfo ("registering marketplace '{0}'" -f $script:AesMarketplace)
    if (-not (Invoke-AesClaudeWrite @('plugin', 'marketplace', 'add', $sourceAbs))) {
        Stop-Aes $script:ExStepFailed 'could not add the marketplace'
    }
} elseif ((Get-AesNormalPath $regPath) -ieq (Get-AesNormalPath $sourceAbs)) {
    Write-AesInfo ("marketplace '{0}' is already registered from this folder (skipped)" -f $script:AesMarketplace)
} elseif ($ReplaceMarketplace) {
    Write-AesInfo ("marketplace '{0}' is registered from another folder; re-registering (-ReplaceMarketplace)" -f $script:AesMarketplace)
    if (-not (Invoke-AesClaudeWrite @('plugin', 'marketplace', 'remove', $script:AesMarketplace))) {
        Stop-Aes $script:ExStepFailed 'could not remove the old marketplace registration'
    }
    if (-not (Invoke-AesClaudeWrite @('plugin', 'marketplace', 'add', $sourceAbs))) {
        Stop-Aes $script:ExStepFailed 'could not add the marketplace'
    }
} else {
    Stop-Aes $script:ExFail ("marketplace '{0}' is already registered from a different folder ({1}); nothing was installed. Re-run with -ReplaceMarketplace to point it at this package folder, or remove the old registration yourself." -f $script:AesMarketplace, $regPath)
}

# ---- 6. plugin installation -----------------------------------------------------------------
$failed = @()
Push-Location -LiteralPath $projectAbs
try {
    $installed = @(Get-AesInstalled)
    foreach ($p in $plugins) {
        if (Test-AesInstalled $installed $p $Scope) {
            Write-AesInfo ("{0} is already installed at scope '{1}' (skipped)" -f $p, $Scope)
            continue
        }
        Write-AesInfo ("installing {0}@{1} (scope: {2})" -f $p, $script:AesMarketplace, $Scope)
        $ok = Invoke-AesClaudeWrite @('plugin', 'install', ($p + '@' + $script:AesMarketplace), '--scope', $Scope)
        if (-not $ok) {
            Write-AesErr ("installing {0} failed" -f $p)
            $failed += $p
            if ($p -eq $script:AesOrchestrator) {
                Stop-Aes $script:ExStepFailed 'the orchestrator is required by the other plugins; stopping.'
            }
        }
    }
} finally {
    Pop-Location
}

# ---- 7. summary -----------------------------------------------------------------------------
Write-Host ''
if ($failed.Count -gt 0) {
    Write-AesErr ('failed: ' + ($failed -join ' '))
    Write-Host 'Fix the cause (see the messages above) and run this script again; completed steps are skipped.'
    exit $script:ExStepFailed
}
if ($script:AesDryRun) { Write-Host 'Dry run finished. Nothing was changed.' }
else { Write-Host 'Done. Start a new Claude Code session to load the plugins.' }
Write-Host 'Next steps:'
Write-Host '  - check the setup:   powershell -NoProfile -File platform\windows\diagnostics\aes-doctor.ps1'
Write-Host '  - MCP servers are NOT configured by this script. To connect LTspice, MATLAB or a CAD system, merge a'
Write-Host '    template from platform\windows\config-templates\ into your own project (read the README there).'
exit $script:ExOk
