#!/bin/sh
# AI Engineering Studio - macOS installer (Apple Silicon target; zsh and bash users run it with sh).
# Status: Owner-tested package scripts, not clean-machine verified.
#
# Registers the extracted package as a Claude Code marketplace and installs the selected plugins.
# It never writes MCP server settings: MCP servers are optional templates that you merge yourself
# (see platform/macos/config-templates/README.md).
#
# Usage: sh aes-install.sh [--modules LIST] [--scope user|project] [--project-dir DIR]
#                          [--source DIR] [--replace-marketplace] [--require-deps] [--validate]
#                          [--yes] [--dry-run] [--help]
#   LIST = comma separated: mechanical,electronics,control,verification | all | none
#          (the orchestrator plugin is always installed)
# Exit codes: 0 ok, 1 failure, 2 usage, 3 claude CLI not found, 4 claude CLI too old,
#             5 package/source problem, 6 missing dependency (with --require-deps), 7 an install step failed.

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
AI Engineering Studio - macOS installer

Usage: sh aes-install.sh [options]

  --modules LIST          mechanical,electronics,control,verification | all | none
                          (engineering-orchestrator is always installed). Without this option the
                          script asks interactively; without a terminal it stops.
  --scope user|project    where the plugins are enabled (default: user)
  --project-dir DIR       target project for --scope project (default: current directory)
  --source DIR            extracted package root (default: derived from this script location)
  --replace-marketplace   re-register the marketplace when it is registered from another folder
  --require-deps          treat a missing optional external tool (LTspice, MATLAB, ...) as an error
  --validate              run "claude plugin validate --strict" on the package first
  --yes                   do not ask for confirmation
  --dry-run               print what would change; change nothing
  --help                  show this text

Honours CLAUDE_CONFIG_DIR. Idempotent: running it again skips what is already installed.
Windows is a separate package (platform/windows).
EOF
}

MODULES=""
MODULES_SET=0
SCOPE="user"
PROJECT_DIR=""
SOURCE=""
REPLACE_MKT=0
REQUIRE_DEPS=0
DO_VALIDATE=0
ASSUME_YES=0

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
    --scope)
      [ $# -ge 2 ] || aes_die "$AES_EX_USAGE" "--scope needs a value"
      SCOPE="$2"
      shift 2
      ;;
    --scope=*)
      SCOPE="${1#--scope=}"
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
    --source)
      [ $# -ge 2 ] || aes_die "$AES_EX_USAGE" "--source needs a value"
      SOURCE="$2"
      shift 2
      ;;
    --source=*)
      SOURCE="${1#--source=}"
      shift
      ;;
    --replace-marketplace)
      REPLACE_MKT=1
      shift
      ;;
    --require-deps)
      REQUIRE_DEPS=1
      shift
      ;;
    --validate)
      DO_VALIDATE=1
      shift
      ;;
    --yes | -y)
      ASSUME_YES=1
      shift
      ;;
    --dry-run)
      AES_DRY_RUN=1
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

case "$SCOPE" in
  user | project) ;;
  *) aes_die "$AES_EX_USAGE" "--scope must be 'user' or 'project' (got '$SCOPE')" ;;
esac

# ---- 1. environment checks (read-only) -------------------------------------------------------
if [ "$(uname -s)" != "Darwin" ]; then
  aes_warn "this is the macOS package; detected a different operating system ($(uname -s))"
fi
if [ "$(uname -m)" != "arm64" ]; then
  aes_warn "the macOS package targets Apple Silicon (arm64); detected $(uname -m). Not tested there."
fi

if ! aes_find_claude; then
  aes_die "$AES_EX_NO_CLAUDE" "the 'claude' command was not found on PATH. Install Claude Code first (https://code.claude.com/docs), open a new terminal and run this script again."
fi
CLAUDE_VER="$(aes_claude_version)"
if [ -z "$CLAUDE_VER" ]; then
  aes_die "$AES_EX_OLD_CLAUDE" "could not determine the Claude Code version ('claude --version' printed nothing usable). Minimum supported: $AES_MIN_CLAUDE."
fi
if ! aes_ver_ge "$CLAUDE_VER" "$AES_MIN_CLAUDE"; then
  aes_die "$AES_EX_OLD_CLAUDE" "Claude Code $CLAUDE_VER is older than the minimum $AES_MIN_CLAUDE. Update Claude Code and run this script again."
fi
aes_info "Claude Code $CLAUDE_VER (minimum $AES_MIN_CLAUDE)"
if [ -n "${CLAUDE_CONFIG_DIR:-}" ]; then
  aes_info "CLAUDE_CONFIG_DIR is set: plugins and marketplace settings go to that configuration directory."
fi

# package root
if [ -z "$SOURCE" ]; then
  SOURCE="$AES_SELF_DIR/../../.."
fi
SOURCE_ABS="$(aes_abs_dir "$SOURCE")" || aes_die "$AES_EX_BAD_SOURCE" "package folder not found: $SOURCE"
MKT_FILE="$SOURCE_ABS/.claude-plugin/marketplace.json"
[ -f "$MKT_FILE" ] || aes_die "$AES_EX_BAD_SOURCE" "no .claude-plugin/marketplace.json under the package folder (is this the extracted package root?): $SOURCE_ABS"
grep -q "\"name\"[[:space:]]*:[[:space:]]*\"$AES_MARKETPLACE\"" "$MKT_FILE" ||
  aes_die "$AES_EX_BAD_SOURCE" "marketplace.json does not declare the marketplace '$AES_MARKETPLACE'"

# modules
if [ "$MODULES_SET" = 0 ]; then
  if aes_is_tty && [ "$ASSUME_YES" = 0 ]; then
    aes_say "Select modules (the orchestrator is always installed):"
    MODULES=""
    for m in $AES_ALL_MODULES; do
      if aes_confirm "  install module '$m'?"; then MODULES="$MODULES $m"; fi
    done
  else
    aes_die "$AES_EX_USAGE" "no --modules given and no interactive terminal. Use e.g. --modules mechanical,electronics,control,verification (or --modules none)."
  fi
fi
SEL="$(aes_normalize_modules "$MODULES")" || aes_die "$AES_EX_USAGE" "invalid --modules value. Valid: mechanical, electronics, control, verification, all, none."

# every selected plugin must exist in the package
SELECTED_PLUGINS=""
for m in $SEL; do
  SELECTED_PLUGINS="$SELECTED_PLUGINS $(aes_module_plugin "$m")"
done
for p in $AES_ORCHESTRATOR $SELECTED_PLUGINS; do
  [ -f "$SOURCE_ABS/plugins/$p/.claude-plugin/plugin.json" ] ||
    aes_die "$AES_EX_BAD_SOURCE" "plugin '$p' is missing from the package (plugins/$p/.claude-plugin/plugin.json). Re-extract the archive."
done

# declared plugin dependencies (plugin.json "dependencies") are installed too: Claude Code would add them
# anyway, so the plan shows them and the dependency report covers them
DEP_PLUGINS=""
AES_KNOWN=" $AES_ORCHESTRATOR$SELECTED_PLUGINS "
aes_changed=1
while [ "$aes_changed" = 1 ]; do
  aes_changed=0
  for p in $AES_ORCHESTRATOR $SELECTED_PLUGINS $DEP_PLUGINS; do
    for d in $(aes_plugin_deps "$SOURCE_ABS/plugins/$p/.claude-plugin/plugin.json"); do
      case "$AES_KNOWN" in
        *" $d "*) ;;
        *)
          [ -f "$SOURCE_ABS/plugins/$d/.claude-plugin/plugin.json" ] ||
            aes_die "$AES_EX_BAD_SOURCE" "plugin '$p' depends on '$d', which is missing from the package. Re-extract the archive."
          DEP_PLUGINS="$DEP_PLUGINS $d"
          AES_KNOWN="$AES_KNOWN$d "
          aes_changed=1
          ;;
      esac
    done
  done
done
# install order: orchestrator, then plugins that others depend on, then the rest
ALL_PLUGINS="$SELECTED_PLUGINS$DEP_PLUGINS"
NEEDED_BY_OTHERS=" "
for p in $AES_ORCHESTRATOR $ALL_PLUGINS; do
  for d in $(aes_plugin_deps "$SOURCE_ABS/plugins/$p/.claude-plugin/plugin.json"); do
    NEEDED_BY_OTHERS="$NEEDED_BY_OTHERS$d "
  done
done
PLUGINS="$AES_ORCHESTRATOR"
for p in $ALL_PLUGINS; do
  case "$NEEDED_BY_OTHERS" in *" $p "*) PLUGINS="$PLUGINS $p" ;; esac
done
for p in $ALL_PLUGINS; do
  case "$NEEDED_BY_OTHERS" in *" $p "*) ;; *) PLUGINS="$PLUGINS $p" ;; esac
done
# modules whose plugin gets installed (including dependencies) are the ones the dependency report covers
SEL=""
for m in $AES_ALL_MODULES; do
  mp="$(aes_module_plugin "$m")"
  case " $PLUGINS " in
    *" $mp "*) SEL="$SEL $m" ;;
  esac
done
SEL="${SEL# }"
if [ -n "$DEP_PLUGINS" ]; then
  aes_info "also installing declared dependencies:$DEP_PLUGINS"
fi

# project scope target
if [ "$SCOPE" = "project" ]; then
  [ -n "$PROJECT_DIR" ] || PROJECT_DIR="$(pwd -P)"
  PROJECT_ABS="$(aes_abs_dir "$PROJECT_DIR")" || aes_die "$AES_EX_USAGE" "project directory not found: $PROJECT_DIR"
  if [ "$PROJECT_ABS" = "$SOURCE_ABS" ]; then
    aes_die "$AES_EX_USAGE" "the project directory is the package folder itself. Use your own project folder with --project-dir."
  fi
else
  PROJECT_ABS="$(pwd -P)"
  if [ -n "$PROJECT_DIR" ]; then
    aes_warn "--project-dir is ignored with --scope user"
  fi
fi

# ---- 2. dependency report (read-only) --------------------------------------------------------
MISSING_DEPS=0
dep_report() {
  # $1 = status word, $2 = text
  aes_status "$1" "$2"
}

if command -v python3 >/dev/null 2>&1; then
  dep_report FOUND "python3 (used by plugin helper scripts)"
else
  dep_report MISSING "python3 - plugin helper scripts and hooks that use it will not run"
  MISSING_DEPS=$((MISSING_DEPS + 1))
fi
for m in $SEL; do
  case "$m" in
    mechanical)
      if aes_have_parallels; then
        dep_report FOUND "mechanical: Parallels Desktop (only needed to reach a SolidWorks installation inside a Windows VM)"
      else
        dep_report MISSING "mechanical: Parallels Desktop - only needed for CAD execution through a Windows VM; the plugin works without it for planning and calculations"
        MISSING_DEPS=$((MISSING_DEPS + 1))
      fi
      dep_report UNVERIFIED "mechanical: SolidWorks inside the VM cannot be detected from macOS"
      ;;
    electronics)
      if aes_have_ltspice; then
        dep_report FOUND "electronics: LTspice"
      else
        dep_report MISSING "electronics: LTspice (/Applications/LTspice.app) - needed to run simulations; planning and review work without it"
        MISSING_DEPS=$((MISSING_DEPS + 1))
      fi
      ;;
    control)
      if mv_found="$(aes_find_matlab)"; then
        dep_report FOUND "control: MATLAB ($mv_found)"
      else
        dep_report MISSING "control: MATLAB - needed to run analyses; install it from MathWorks under your own licence"
        MISSING_DEPS=$((MISSING_DEPS + 1))
      fi
      ;;
    verification)
      if aes_have_codex; then
        dep_report FOUND "verification: Codex CLI (optional)"
      else
        dep_report MISSING "verification: Codex CLI (optional) - without it the plugin reports 'independent review NOT performed'"
        MISSING_DEPS=$((MISSING_DEPS + 1))
      fi
      ;;
  esac
done
if [ "$MISSING_DEPS" -gt 0 ] && [ "$REQUIRE_DEPS" = 1 ]; then
  aes_die "$AES_EX_MISSING_DEP" "$MISSING_DEPS dependency item(s) missing and --require-deps was given. Nothing was changed."
fi

# ---- 3. optional package validation (read-only) ----------------------------------------------
if [ "$DO_VALIDATE" = 1 ]; then
  aes_info "validating the package (claude plugin validate --strict)"
  if ! aes_claude_read plugin validate "$SOURCE_ABS" --strict >/dev/null 2>&1; then
    aes_die "$AES_EX_BAD_SOURCE" "package validation failed. Run 'claude plugin validate \"$SOURCE_ABS\" --strict' to see why. Nothing was changed."
  fi
  aes_info "package validation passed"
fi

# ---- 4. plan and confirmation ----------------------------------------------------------------
aes_say ""
aes_say "Plan:"
aes_say "  marketplace : $AES_MARKETPLACE (from the extracted package folder)"
aes_say "  plugins     : $PLUGINS"
if [ "$SCOPE" = "project" ]; then
  aes_say "  scope       : project (writes enabledPlugins into .claude/settings.json of $PROJECT_ABS)"
else
  aes_say "  scope       : user"
fi
[ "$AES_DRY_RUN" = 1 ] && aes_say "  mode        : DRY RUN (nothing is changed)"
aes_say ""
if [ "$AES_DRY_RUN" = 0 ] && [ "$ASSUME_YES" = 0 ] && aes_is_tty; then
  aes_confirm "Proceed?" || aes_die "$AES_EX_FAIL" "cancelled; nothing was changed"
fi

# ---- 5. marketplace registration -------------------------------------------------------------
REG_PATH="$(aes_marketplace_registered_path)"
if [ -z "$REG_PATH" ]; then
  aes_info "registering marketplace '$AES_MARKETPLACE'"
  aes_claude_write plugin marketplace add "$SOURCE_ABS" || aes_die "$AES_EX_STEP_FAILED" "could not add the marketplace"
elif [ "$REG_PATH" = "$SOURCE_ABS" ]; then
  aes_info "marketplace '$AES_MARKETPLACE' is already registered from this folder (skipped)"
elif [ "$REPLACE_MKT" = 1 ]; then
  aes_info "marketplace '$AES_MARKETPLACE' is registered from another folder; re-registering (--replace-marketplace)"
  aes_claude_write plugin marketplace remove "$AES_MARKETPLACE" || aes_die "$AES_EX_STEP_FAILED" "could not remove the old marketplace registration"
  aes_claude_write plugin marketplace add "$SOURCE_ABS" || aes_die "$AES_EX_STEP_FAILED" "could not add the marketplace"
else
  aes_die "$AES_EX_FAIL" "marketplace '$AES_MARKETPLACE' is already registered from a different folder ($REG_PATH); nothing was installed. Re-run with --replace-marketplace to point it at this package folder, or remove the old registration yourself."
fi

# ---- 6. plugin installation ------------------------------------------------------------------
cd "$PROJECT_ABS" || aes_die "$AES_EX_FAIL" "cannot enter $PROJECT_ABS"
AES_PAIRS="$(aes_installed_pairs)"
FAILED=""
for p in $PLUGINS; do
  if aes_is_installed "$p" "$SCOPE"; then
    aes_info "$p is already installed at scope '$SCOPE' (skipped)"
    continue
  fi
  aes_info "installing $p@$AES_MARKETPLACE (scope: $SCOPE)"
  if ! aes_claude_write plugin install "$p@$AES_MARKETPLACE" --scope "$SCOPE"; then
    aes_err "installing $p failed"
    FAILED="$FAILED $p"
    if [ "$p" = "$AES_ORCHESTRATOR" ]; then
      aes_die "$AES_EX_STEP_FAILED" "the orchestrator is required by the other plugins; stopping."
    fi
  fi
done

# ---- 7. summary ------------------------------------------------------------------------------
aes_say ""
if [ -n "$FAILED" ]; then
  aes_err "failed:$FAILED"
  aes_say "Fix the cause (see the messages above) and run this script again; completed steps are skipped."
  exit "$AES_EX_STEP_FAILED"
fi
if [ "$AES_DRY_RUN" = 1 ]; then
  aes_say "Dry run finished. Nothing was changed."
else
  aes_say "Done. Start a new Claude Code session to load the plugins."
fi
aes_say "Next steps:"
aes_say "  - check the setup:   sh platform/macos/diagnostics/aes-doctor.sh"
aes_say "  - MCP servers are NOT configured by this script. To connect LTspice, MATLAB or a CAD system, merge a"
aes_say "    template from platform/macos/config-templates/ into your own project (read the README there)."
exit "$AES_EX_OK"
