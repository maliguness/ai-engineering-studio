<#
.SYNOPSIS
    AI Engineering Studio - Windows diagnostics (read-only, native Windows x64).

.DESCRIPTION
    NOT TESTED on a native Windows x64 machine.

    Reports what is present on this computer. Every line is FOUND, MISSING or UNVERIFIED (or INFO).
    It changes nothing: no installs, no settings writes, no MCP server is started. It does not change
    the PowerShell execution policy. No virtualization or macOS software is needed or checked.

.PARAMETER Modules
    mechanical,electronics,control,verification | all
    (default: modules whose plugin is installed; all when none is)

.PARAMETER ProjectDir
    Project whose .mcp.json is inspected and whose project-scope plugins are listed (default: current directory).

.PARAMETER Strict
    Also exit 1 when an external tool of a selected module is missing.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\platform\windows\diagnostics\aes-doctor.ps1

    "-ExecutionPolicy Bypass" on the command line applies to that one process only and is not saved.

.NOTES
    Exit codes: 0 no required item missing, 1 a required item is missing (claude CLI too old or unreadable,
    orchestrator plugin not installed; with -Strict also a missing external tool of a selected module),
    2 usage, 3 claude CLI not found.
#>
[CmdletBinding()]
param(
    [string]$Modules,
    [string]$ProjectDir,
    [switch]$Strict
)

$ErrorActionPreference = 'Continue'
. (Join-Path (Join-Path $PSScriptRoot '..') 'lib\aes-common.ps1')

$requiredMissing = 0
$toolMissing = 0

Write-Host 'AI Engineering Studio doctor (Windows)'
Write-Host 'Legend: FOUND = detected now; MISSING = not detected; UNVERIFIED = cannot be checked by this script.'
Write-Host ''

# ---- system ---------------------------------------------------------------------------------
Write-Host 'System'
$arch = $env:PROCESSOR_ARCHITEW6432
if (-not $arch) { $arch = $env:PROCESSOR_ARCHITECTURE }
Write-AesStatus 'INFO' ("Windows, processor architecture {0}, PowerShell {1}" -f $arch, $PSVersionTable.PSVersion)
if ($arch -ne 'AMD64') {
    Write-AesStatus 'UNVERIFIED' 'this package targets x64 (AMD64); other architectures are untested'
}
$py = Find-AesPython
if ($py) { Write-AesStatus 'FOUND' ("python ({0})" -f $py) }
else { Write-AesStatus 'MISSING' 'python (plugin helper scripts and hooks that use it will not run)' }
Write-AesStatus 'UNVERIFIED' 'which interpreter name the plugin hooks call (python3, python or py) is defined by the plugins and not checked here'

# ---- claude CLI -----------------------------------------------------------------------------
Write-Host ''
Write-Host 'Claude Code'
if (-not (Find-AesClaude)) {
    Write-AesStatus 'MISSING' 'claude CLI not on PATH'
    Write-Host ''
    Write-Host 'Install Claude Code, open a new PowerShell window and run this script again.'
    exit $script:ExNoClaude
}
$claudeVer = Get-AesClaudeVersion
if ($null -eq $claudeVer) {
    Write-AesStatus 'UNVERIFIED' 'claude CLI found but its version could not be read'
    $requiredMissing++
} elseif ($claudeVer -ge $script:AesMinClaude) {
    Write-AesStatus 'FOUND' ("claude {0} (minimum {1})" -f $claudeVer, $script:AesMinClaude)
} else {
    Write-AesStatus 'MISSING' ("claude {0} is older than the minimum {1}" -f $claudeVer, $script:AesMinClaude)
    $requiredMissing++
}
if ($env:CLAUDE_CONFIG_DIR) {
    Write-AesStatus 'INFO' 'CLAUDE_CONFIG_DIR is set (a non-default configuration directory is in use)'
}

if (-not $ProjectDir) { $ProjectDir = (Get-Location).Path }
if (-not (Test-Path -LiteralPath $ProjectDir -PathType Container)) {
    Stop-Aes $script:ExUsage "project directory not found: $ProjectDir"
}
$projectAbs = (Resolve-Path -LiteralPath $ProjectDir).ProviderPath.TrimEnd('\')

Push-Location -LiteralPath $projectAbs
try {
    # ---- marketplace and plugins ------------------------------------------------------------
    Write-Host ''
    Write-Host 'Marketplace and plugins'
    if ($null -ne (Get-AesRegisteredMarketplacePath)) {
        Write-AesStatus 'FOUND' ("marketplace {0} is registered" -f $script:AesMarketplace)
    } else {
        Write-AesStatus 'MISSING' ("marketplace {0} is not registered (run platform\windows\install\aes-install.ps1)" -f $script:AesMarketplace)
    }
    $installed = @(Get-AesInstalled)
    $installedModules = @()
    $allPlugins = @($script:AesOrchestrator) + @($script:AesAllModules | ForEach-Object { Get-AesModulePlugin $_ })
    foreach ($p in $allPlugins) {
        $wanted = $p + '@' + $script:AesMarketplace
        $scopes = @($installed | Where-Object { $_.Id -eq $wanted } | ForEach-Object { $_.Scope })
        if ($scopes.Count -gt 0) {
            Write-AesStatus 'FOUND' ("plugin {0} (scope: {1})" -f $p, ($scopes -join ','))
            $mod = Get-AesPluginModule $p
            if ($mod) { $installedModules += $mod }
        } elseif ($p -eq $script:AesOrchestrator) {
            Write-AesStatus 'MISSING' ("plugin {0} (required; install it with the installer)" -f $p)
            $requiredMissing++
        } else {
            Write-AesStatus 'MISSING' ("plugin {0} (only needed if you want that module)" -f $p)
        }
    }

    if ($PSBoundParameters.ContainsKey('Modules')) {
        $sel = ConvertTo-AesModuleList $Modules
        if ($null -eq $sel) { Stop-Aes $script:ExUsage 'invalid -Modules value.' }
    } else {
        $sel = ConvertTo-AesModuleList ($installedModules -join ',')
        if (@($sel).Count -eq 0) { $sel = @($script:AesAllModules) }
    }

    # ---- external tools per selected module -------------------------------------------------
    Write-Host ''
    Write-Host ("External tools (modules checked: {0})" -f (@($sel) -join ' '))
    foreach ($m in $sel) {
        switch ($m) {
            'mechanical' {
                $sw = Find-AesSolidWorks
                if ($sw) { Write-AesStatus 'FOUND' $sw }
                else {
                    Write-AesStatus 'MISSING' 'SolidWorks (documented install locations and registry entry)'
                    $toolMissing++
                }
                Write-AesStatus 'UNVERIFIED' 'CAD execution through MCP: unverified feature; requires your own SolidWorks licence and MCP server'
            }
            'electronics' {
                $lt = Find-AesLtspice
                if ($lt) { Write-AesStatus 'FOUND' 'LTspice' }
                else {
                    Write-AesStatus 'MISSING' 'LTspice (checked: per-user and Program Files install locations)'
                    $toolMissing++
                }
                Write-AesStatus 'UNVERIFIED' 'LTspice MCP execution: experimental; no server is bundled'
            }
            'control' {
                $ml = Find-AesMatlab
                if ($ml) { Write-AesStatus 'FOUND' $ml }
                else {
                    Write-AesStatus 'MISSING' "MATLAB (Program Files\MATLAB\<release>\bin\matlab.exe or 'matlab' on PATH)"
                    $toolMissing++
                }
                Write-AesStatus 'UNVERIFIED' 'Simulink and toolboxes: not queried (starting MATLAB is not done by this script)'
            }
            'verification' {
                $cx = Find-AesCodex
                if ($cx) { Write-AesStatus 'FOUND' ("Codex CLI {0} (optional)" -f $cx) }
                else { Write-AesStatus 'MISSING' "Codex CLI (optional): without it the plugin reports 'independent review NOT performed'" }
            }
        }
    }
    Write-AesStatus 'UNVERIFIED' 'Perplexity MCP (optional research skill): a user-installed server; not checked here'

    # ---- MCP server entries in the project .mcp.json (file inspection only) -----------------
    Write-Host ''
    Write-Host "MCP server entries in this project's .mcp.json (text inspection only; no server is started)"
    $mcpFile = Join-Path $projectAbs '.mcp.json'
    if (Test-Path -LiteralPath $mcpFile) {
        $mcpText = Get-Content -LiteralPath $mcpFile -Raw
        foreach ($srv in @('cad', 'ltspice', 'matlab')) {
            if ($mcpText -match ('"' + $srv + '"\s*:')) {
                Write-AesStatus 'FOUND' ("entry named '{0}' present in .mcp.json (whether it starts is UNVERIFIED)" -f $srv)
            } else {
                Write-AesStatus 'MISSING' ("entry named '{0}' in .mcp.json (optional)" -f $srv)
            }
        }
        if ($mcpText -cmatch '<[A-Z][A-Z _-]*>') {
            Write-AesStatus 'MISSING' '.mcp.json still contains <PLACEHOLDER> values from a template'
        }
    } else {
        Write-AesStatus 'MISSING' '.mcp.json in the project directory (optional; templates are in platform\windows\config-templates)'
    }
    Write-AesStatus 'UNVERIFIED' "servers registered with 'claude mcp add' are not listed here; run 'claude mcp list' yourself (it starts them)"
} finally {
    Pop-Location
}

# ---- result ---------------------------------------------------------------------------------
Write-Host ''
if ($requiredMissing -gt 0) {
    Write-Host ("Result: {0} required item(s) missing." -f $requiredMissing)
    exit $script:ExFail
}
if ($Strict -and $toolMissing -gt 0) {
    Write-Host ("Result: required items present; {0} external tool(s) of selected modules missing (-Strict)." -f $toolMissing)
    exit $script:ExFail
}
Write-Host ("Result: no required item missing. ({0} external tool(s) of selected modules not found.)" -f $toolMissing)
exit $script:ExOk
