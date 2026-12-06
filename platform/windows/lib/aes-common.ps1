# AI Engineering Studio - Windows shared PowerShell helpers (dot-sourced by install/uninstall/doctor).
# NOT TESTED on a native Windows x64 machine. Written for Windows PowerShell 5.1 and PowerShell 7+;
# ASCII only; no PowerShell 7-only syntax. This file is meant to be dot-sourced, not run directly.

Set-StrictMode -Version 2.0

$script:AesMarketplace = 'ai-engineering-studio'
$script:AesMinClaude = [version]'2.1.334'
$script:AesOrchestrator = 'engineering-orchestrator'
$script:AesAllModules = @('mechanical', 'electronics', 'control', 'verification')
$script:AesClaude = $null
$script:AesDryRun = $false

# Exit codes shared by the three scripts.
$script:ExOk = 0
$script:ExFail = 1
$script:ExUsage = 2
$script:ExNoClaude = 3
$script:ExOldClaude = 4
$script:ExBadSource = 5
$script:ExMissingDep = 6
$script:ExStepFailed = 7

function Write-AesInfo { param([string]$Message) Write-Host ('INFO   ' + $Message) }
function Write-AesWarn { param([string]$Message) Write-Host ('WARN   ' + $Message) -ForegroundColor Yellow }
function Write-AesErr { param([string]$Message) Write-Host ('ERROR  ' + $Message) -ForegroundColor Red }
function Write-AesStatus {
    param([string]$Status, [string]$Message)
    Write-Host ('[{0,-10}] {1}' -f $Status, $Message)
}

# Print an error and leave the calling script with the given exit code.
function Stop-Aes {
    param([int]$Code, [string]$Message)
    Write-AesErr $Message
    exit $Code
}

# ---- module names -------------------------------------------------------------------------
function Get-AesModulePlugin {
    param([string]$Name)
    switch ($Name.ToLowerInvariant()) {
        { $_ -in @('mechanical', 'mechanical-engineering') } { return 'mechanical-engineering' }
        { $_ -in @('electronics', 'electronics-engineering') } { return 'electronics-engineering' }
        { $_ -in @('control', 'control-systems') } { return 'control-systems' }
        { $_ -in @('verification', 'engineering-verification') } { return 'engineering-verification' }
        default { return $null }
    }
}

function Get-AesPluginModule {
    param([string]$Plugin)
    switch ($Plugin) {
        'mechanical-engineering' { return 'mechanical' }
        'electronics-engineering' { return 'electronics' }
        'control-systems' { return 'control' }
        'engineering-verification' { return 'verification' }
        default { return $null }
    }
}

# Comma/space separated list -> array of SHORT module names in canonical order, de-duplicated.
# 'all' = every module, 'none' = empty. Returns $null and sets $script:AesBadModule on an unknown name.
function ConvertTo-AesModuleList {
    param([string]$List)
    $script:AesBadModule = $null
    $selected = @()
    $tokens = @($List -split '[,\s]+' | Where-Object { $_ -ne '' })
    foreach ($t in $tokens) {
        $low = $t.ToLowerInvariant()
        if ($low -eq 'all') { $selected = @($script:AesAllModules); continue }
        if ($low -eq 'none') { continue }
        $p = Get-AesModulePlugin $low
        if (-not $p) { $script:AesBadModule = $t; return $null }
        $selected += (Get-AesPluginModule $p)
    }
    $ordered = @()
    foreach ($m in $script:AesAllModules) { if ($selected -contains $m) { $ordered += $m } }
    return , $ordered
}

# Path of a plugin's plugin.json inside an extracted package.
function Get-AesPluginJsonPath {
    param([string]$PackageRoot, [string]$Plugin)
    $p = Join-Path $PackageRoot 'plugins'
    $p = Join-Path $p $Plugin
    $p = Join-Path $p '.claude-plugin'
    return (Join-Path $p 'plugin.json')
}

# Plain string entries of the "dependencies" array of a plugin.json (empty array when none or unreadable).
function Get-AesPluginDependencies {
    param([string]$PluginJson)
    if (-not (Test-Path -LiteralPath $PluginJson)) { return @() }
    try {
        $j = Get-Content -LiteralPath $PluginJson -Raw | ConvertFrom-Json
    } catch {
        return @()
    }
    if ($null -eq $j -or -not $j.PSObject.Properties['dependencies']) { return @() }
    return @($j.dependencies | Where-Object { $_ -is [string] })
}

# ---- claude CLI ---------------------------------------------------------------------------
function Find-AesClaude {
    $override = $env:AES_CLAUDE_BIN
    if ($override) {
        if (Test-Path -LiteralPath $override) { $script:AesClaude = $override; return $true }
        return $false
    }
    $cmd = Get-Command claude -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd) { $script:AesClaude = $cmd.Source; return $true }
    return $false
}

function Get-AesClaudeVersion {
    $out = & $script:AesClaude --version 2>$null
    $text = ($out | Out-String)
    if ($text -match '(\d+\.\d+\.\d+)') { return [version]$Matches[1] }
    return $null
}

# Read-only claude call (always runs, also in dry-run mode). Returns the output lines.
function Invoke-AesClaudeRead {
    param([string[]]$CliArgs)
    $out = & $script:AesClaude @CliArgs 2>$null
    return $out
}

# State-changing claude call: only printed in dry-run mode. Returns $true on success.
function Invoke-AesClaudeWrite {
    param([string[]]$CliArgs)
    if ($script:AesDryRun) {
        Write-Host ('DRY-RUN  would run: claude ' + ($CliArgs -join ' '))
        return $true
    }
    & $script:AesClaude @CliArgs | Out-Host
    return ($LASTEXITCODE -eq 0)
}

function ConvertFrom-AesJsonOutput {
    param($Lines)
    $text = ($Lines | Out-String).Trim()
    if (-not $text) { return @() }
    $start = $text.IndexOf('[')
    if ($start -lt 0) { return @() }
    try {
        $parsed = $text.Substring($start) | ConvertFrom-Json
    } catch {
        return @()
    }
    if ($null -eq $parsed) { return @() }
    return @($parsed)
}

function Get-AesNormalPath {
    param([string]$Path)
    if (-not $Path) { return '' }
    $p = $Path.Replace('/', '\')
    try { $p = [System.IO.Path]::GetFullPath($p) } catch { }
    return $p.TrimEnd('\')
}

# Installed plugin entries (objects with Id and Scope). Project-scope entries are returned only when they
# belong to the current directory (the CLI also reports other projects' installs); -All returns everything.
function Get-AesInstalled {
    param([switch]$All)
    $items = ConvertFrom-AesJsonOutput (Invoke-AesClaudeRead @('plugin', 'list', '--json'))
    $here = Get-AesNormalPath (Get-Location).Path
    $result = @()
    foreach ($i in $items) {
        $id = $i.PSObject.Properties['id']
        if (-not $id) { continue }
        $scope = ''
        if ($i.PSObject.Properties['scope']) { $scope = [string]$i.scope }
        if (-not $All -and $scope -eq 'project') {
            $pp = ''
            if ($i.PSObject.Properties['projectPath']) { $pp = Get-AesNormalPath ([string]$i.projectPath) }
            if ($pp -ine $here) { continue }
        }
        $result += [pscustomobject]@{ Id = [string]$i.id; Scope = $scope }
    }
    return , $result
}

function Test-AesInstalled {
    param($Installed, [string]$Plugin, [string]$Scope)
    $wanted = $Plugin + '@' + $script:AesMarketplace
    foreach ($e in $Installed) { if ($e.Id -eq $wanted -and $e.Scope -eq $Scope) { return $true } }
    return $false
}

# Path registered for our marketplace, or $null
function Get-AesRegisteredMarketplacePath {
    $items = ConvertFrom-AesJsonOutput (Invoke-AesClaudeRead @('plugin', 'marketplace', 'list', '--json'))
    foreach ($m in $items) {
        if ($m.PSObject.Properties['name'] -and $m.name -eq $script:AesMarketplace) {
            if ($m.PSObject.Properties['path']) { return [string]$m.path }
            return ''
        }
    }
    return $null
}

# ---- interaction --------------------------------------------------------------------------
function Test-AesInteractive {
    if (-not [Environment]::UserInteractive) { return $false }
    try { if ([Console]::IsInputRedirected) { return $false } } catch { return $false }
    return $true
}

function Confirm-Aes {
    param([string]$Question)
    $a = Read-Host ($Question + ' [y/N]')
    return ($a -match '^(y|yes)$')
}

# ---- detection of external tools (read-only) ------------------------------------------------
function Find-AesLtspice {
    $cands = @()
    if ($env:LOCALAPPDATA) { $cands += (Join-Path (Join-Path $env:LOCALAPPDATA 'Programs\ADI\LTspice') 'LTspice.exe') }
    if ($env:ProgramFiles) { $cands += (Join-Path (Join-Path $env:ProgramFiles 'ADI\LTspice') 'LTspice.exe') }
    $pf86 = ${env:ProgramFiles(x86)}
    if ($pf86) { $cands += (Join-Path (Join-Path $pf86 'LTC\LTspiceXVII') 'XVIIx64.exe') }
    foreach ($c in $cands) { if (Test-Path -LiteralPath $c) { return $c } }
    return $null
}

function Find-AesMatlab {
    if ($env:ProgramFiles) {
        $root = Join-Path $env:ProgramFiles 'MATLAB'
        if (Test-Path -LiteralPath $root) {
            $dirs = @(Get-ChildItem -LiteralPath $root -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending)
            foreach ($d in $dirs) {
                if (Test-Path -LiteralPath (Join-Path (Join-Path $d.FullName 'bin') 'matlab.exe')) { return ('MATLAB ' + $d.Name) }
            }
        }
    }
    if (Get-Command matlab -ErrorAction SilentlyContinue) { return 'matlab (on PATH)' }
    return $null
}

function Find-AesSolidWorks {
    $pf = $env:ProgramFiles
    if ($pf) {
        $exe = Join-Path (Join-Path (Join-Path $pf 'SOLIDWORKS Corp') 'SOLIDWORKS') 'SLDWORKS.exe'
        if (Test-Path -LiteralPath $exe) { return 'SOLIDWORKS (Program Files)' }
    }
    $key = Get-ChildItem 'HKLM:\SOFTWARE\SolidWorks' -ErrorAction SilentlyContinue |
        Where-Object { $_.PSChildName -match '^SOLIDWORKS 20\d\d$' } | Select-Object -First 1
    if ($key) { return ('SOLIDWORKS registry entry ' + $key.PSChildName) }
    return $null
}

function Find-AesPython {
    foreach ($name in @('python3', 'python', 'py')) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $cmd) { continue }
        try {
            $out = (& $cmd.Source --version 2>&1 | Out-String).Trim()
            if ($LASTEXITCODE -eq 0 -and $out -match '^Python\s+\d') { return ($name + ' ' + ($out -replace '^Python\s+', '')) }
        } catch { }
    }
    return $null
}

function Find-AesCodex {
    $cmd = Get-Command codex -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $cmd) { return $null }
    try {
        $v = (& $cmd.Source --version 2>$null | Select-Object -First 1)
        if ($v) { return [string]$v }
    } catch { }
    return '(version not readable)'
}
