#!/bin/sh
# AI Engineering Studio - macOS diagnostics (read-only).
# Status: Owner-tested package scripts, not clean-machine verified.
#
# Reports what is present on this Mac. Every line is FOUND, MISSING or UNVERIFIED.
# It changes nothing: no installs, no settings writes, no MCP server is started, no VM is queried.
#
# Usage: sh aes-doctor.sh [--modules LIST] [--project-dir DIR] [--strict] [--help]
#   LIST defaults to the modules whose plugin is installed (all four when none is installed).
# Exit codes: 0 no required item missing, 1 a required item is missing (claude CLI too old or unreadable,
#             orchestrator plugin not installed; with --strict also a missing external tool of a selected
#             module), 2 usage, 3 claude CLI not found.

set -u

# zsh users may start this file as "zsh aes-*.sh": switch to POSIX sh behaviour (word splitting etc.)
if [ -n "${ZSH_VERSION:-}" ]; then
  emulate sh
fi

AES_SELF_DIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd -P)" || {
  printf 'ERROR  cannot resolve script location\n' >&2
  exit 1
}
# shellcheck source=../lib/aes-common.sh
. "$AES_SELF_DIR/../lib/aes-common.sh" || {
  printf 'ERROR  cannot load lib/aes-common.sh (package incomplete?)\n' >&2
  exit 5
}

usage() {
  cat <<'EOF'
AI Engineering Studio - macOS diagnostics (read-only)

Usage: sh aes-doctor.sh [--modules LIST] [--project-dir DIR] [--strict] [--help]

  --modules LIST      mechanical,electronics,control,verification | all
                      (default: modules whose plugin is installed; all when none is)
  --project-dir DIR   project whose .mcp.json is inspected and whose project-scope plugins are listed
                      (default: current directory)
  --strict            also exit 1 when an external tool of a selected module is missing
EOF
}

MODULES=""
MODULES_SET=0
PROJECT_DIR=""
STRICT=0
while [ $# -gt 0 ]; do
  case "$1" in
    --modules)
      [ $# -ge 2 ] || aes_die "$AES_EX_USAGE" "--modules needs a value"
      MODULES="$2"
      MODULES_SET=1
      shift 2
      ;;
    --modules=*)
      MODULES="${1#--modules=}"
      MODULES_SET=1
      shift
      ;;
    --project-dir)
      [ $# -ge 2 ] || aes_die "$AES_EX_USAGE" "--project-dir needs a value"
      PROJECT_DIR="$2"
      shift 2
      ;;
    --project-dir=*)
      PROJECT_DIR="${1#--project-dir=}"
      shift
      ;;
    --strict)
      STRICT=1
      shift
      ;;
    --help | -h)
      usage
      exit "$AES_EX_OK"
      ;;
    *)
      aes_err "unknown option: $1"
      usage >&2
      exit "$AES_EX_USAGE"
      ;;
  esac
done

REQUIRED_MISSING=0
TOOL_MISSING=0

aes_say "AI Engineering Studio doctor (macOS)"
aes_say "Legend: FOUND = detected now; MISSING = not detected; UNVERIFIED = cannot be checked by this script."
aes_say ""

# ---- system ----------------------------------------------------------------------------------
aes_say "System"
aes_status INFO "$(uname -s) $(uname -m)"
if [ "$(uname -m)" != "arm64" ]; then
  aes_status UNVERIFIED "this package targets Apple Silicon (arm64); other architectures are untested"
fi
if command -v python3 >/dev/null 2>&1; then
  aes_status FOUND "python3 $(python3 --version 2>&1 | awk '{ print $2 }')"
else
  aes_status MISSING "python3 (plugin helper scripts and hooks that use it will not run)"
fi

# ---- claude CLI ------------------------------------------------------------------------------
aes_say ""
aes_say "Claude Code"
if ! aes_find_claude; then
  aes_status MISSING "claude CLI not on PATH"
  aes_say ""
  aes_say "Install Claude Code, open a new terminal and run this script again."
  exit "$AES_EX_NO_CLAUDE"
fi
CLAUDE_VER="$(aes_claude_version)"
if [ -z "$CLAUDE_VER" ]; then
  aes_status UNVERIFIED "claude CLI found but its version could not be read"
  REQUIRED_MISSING=$((REQUIRED_MISSING + 1))
elif aes_ver_ge "$CLAUDE_VER" "$AES_MIN_CLAUDE"; then
  aes_status FOUND "claude $CLAUDE_VER (minimum $AES_MIN_CLAUDE)"
else
  aes_status MISSING "claude $CLAUDE_VER is older than the minimum $AES_MIN_CLAUDE"
  REQUIRED_MISSING=$((REQUIRED_MISSING + 1))
fi
if [ -n "${CLAUDE_CONFIG_DIR:-}" ]; then
  aes_status INFO "CLAUDE_CONFIG_DIR is set (a non-default configuration directory is in use)"
fi

if [ -z "$PROJECT_DIR" ]; then PROJECT_DIR="$(pwd -P)"; fi
PROJECT_ABS="$(aes_abs_dir "$PROJECT_DIR")" || aes_die "$AES_EX_USAGE" "project directory not found: $PROJECT_DIR"
cd "$PROJECT_ABS" || aes_die "$AES_EX_FAIL" "cannot enter the project directory"

# ---- marketplace and plugins -----------------------------------------------------------------
aes_say ""
aes_say "Marketplace and plugins"
if [ -n "$(aes_marketplace_registered_path)" ]; then
  aes_status FOUND "marketplace $AES_MARKETPLACE is registered"
else
  aes_status MISSING "marketplace $AES_MARKETPLACE is not registered (run platform/macos/install/aes-install.sh)"
fi
AES_PAIRS="$(aes_installed_pairs)"
INSTALLED_MODULES=""
for p in $AES_ORCHESTRATOR mechanical-engineering electronics-engineering control-systems engineering-verification; do
  scopes="$(printf '%s\n' "$AES_PAIRS" | awk -v id="$p@$AES_MARKETPLACE" '$1 == id { printf "%s%s", sep, $2; sep = "," }')"
  if [ -n "$scopes" ]; then
    aes_status FOUND "plugin $p (scope: $scopes)"
    m="$(aes_plugin_module "$p")"
    [ -n "$m" ] && INSTALLED_MODULES="$INSTALLED_MODULES $m"
  elif [ "$p" = "$AES_ORCHESTRATOR" ]; then
    aes_status MISSING "plugin $p (required; install it with the installer)"
    REQUIRED_MISSING=$((REQUIRED_MISSING + 1))
  else
    aes_status MISSING "plugin $p (only needed if you want that module)"
  fi
done

if [ "$MODULES_SET" = 1 ]; then
  SEL="$(aes_normalize_modules "$MODULES")" || aes_die "$AES_EX_USAGE" "invalid --modules value."
else
  SEL="$(aes_normalize_modules "$INSTALLED_MODULES")"
  [ -n "$SEL" ] || SEL="$AES_ALL_MODULES"
fi

# ---- external tools per selected module ------------------------------------------------------
aes_say ""
aes_say "External tools (modules checked: ${SEL:-none})"
for m in $SEL; do
  case "$m" in
    mechanical)
      if aes_have_parallels; then
        aes_status FOUND "Parallels Desktop (needed only to reach a SolidWorks installation inside a Windows VM)"
      else
        aes_status MISSING "Parallels Desktop (needed only for the VM route to SolidWorks)"
        TOOL_MISSING=$((TOOL_MISSING + 1))
      fi
      aes_status UNVERIFIED "Windows 11 ARM VM and SolidWorks inside it: not queried; check in Parallels Desktop yourself"
      aes_status UNVERIFIED "CAD execution through MCP: unverified feature; requires your own SolidWorks licence and MCP server"
      ;;
    electronics)
      if aes_have_ltspice; then
        aes_status FOUND "LTspice (/Applications/LTspice.app)"
      else
        aes_status MISSING "LTspice (/Applications/LTspice.app)"
        TOOL_MISSING=$((TOOL_MISSING + 1))
      fi
      aes_status UNVERIFIED "LTspice MCP execution: experimental; no server is bundled"
      ;;
    control)
      if mv_found="$(aes_find_matlab)"; then
        aes_status FOUND "MATLAB ($mv_found)"
      else
        aes_status MISSING "MATLAB (/Applications/MATLAB_*.app or 'matlab' on PATH)"
        TOOL_MISSING=$((TOOL_MISSING + 1))
      fi
      aes_status UNVERIFIED "Simulink and toolboxes: not queried (starting MATLAB is not done by this script)"
      ;;
    verification)
      if aes_have_codex; then
        cv="$(codex --version 2>/dev/null | head -n 1)"
        aes_status FOUND "Codex CLI ${cv:-(version not readable)} (optional)"
      else
        aes_status MISSING "Codex CLI (optional): without it the plugin reports 'independent review NOT performed'"
      fi
      ;;
  esac
done
aes_status UNVERIFIED "Perplexity MCP (optional research skill): a user-installed server; not checked here"

# ---- MCP server entries in the project .mcp.json (file inspection only) -----------------------
aes_say ""
aes_say "MCP server entries in this project's .mcp.json (text inspection only; no server is started)"
MCPFILE="$PROJECT_ABS/.mcp.json"
if [ -f "$MCPFILE" ]; then
  for srv in cad ltspice matlab; do
    if grep -q "\"$srv\"[[:space:]]*:" "$MCPFILE"; then
      aes_status FOUND "entry named '$srv' present in .mcp.json (whether it starts is UNVERIFIED)"
    else
      aes_status MISSING "entry named '$srv' in .mcp.json (optional)"
    fi
  done
  if grep -q '<[A-Z][A-Z _-]*>' "$MCPFILE"; then
    aes_status MISSING ".mcp.json still contains <PLACEHOLDER> values from a template"
  fi
else
  aes_status MISSING ".mcp.json in the project directory (optional; templates are in platform/macos/config-templates)"
fi
aes_status UNVERIFIED "servers registered with 'claude mcp add' are not listed here; run 'claude mcp list' yourself (it starts them)"

# ---- result ----------------------------------------------------------------------------------
aes_say ""
if [ "$REQUIRED_MISSING" -gt 0 ]; then
  aes_say "Result: $REQUIRED_MISSING required item(s) missing."
  exit "$AES_EX_FAIL"
fi
if [ "$STRICT" = 1 ] && [ "$TOOL_MISSING" -gt 0 ]; then
  aes_say "Result: required items present; $TOOL_MISSING external tool(s) of selected modules missing (--strict)."
  exit "$AES_EX_FAIL"
fi
aes_say "Result: no required item missing. ($TOOL_MISSING external tool(s) of selected modules not found.)"
exit "$AES_EX_OK"
