#!/bin/sh
# AI Engineering Studio - macOS uninstaller.
# Status: Owner-tested package scripts, not clean-machine verified.
#
# Removes only what aes-install.sh adds: plugins installed from the 'ai-engineering-studio' marketplace
# and, when nothing of ours is left, that marketplace registration. It never touches your project files,
# your .mcp.json, MCP servers you registered, or settings that are not ours.
#
# Usage: sh aes-uninstall.sh [--modules LIST] [--scope user|project] [--project-dir DIR]
#                            [--keep-marketplace] [--remove-marketplace] [--keep-data] [--force] [--source DIR]
#                            [--yes] [--dry-run]
# Without --modules every installed plugin of ours at the chosen scope is removed (orchestrator last).
# With --modules only those modules are removed and the orchestrator stays.
# Exit codes: 0 ok, 1 failure, 2 usage, 3 claude CLI not found, 7 a removal step failed.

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
AI Engineering Studio - macOS uninstaller

Usage: sh aes-uninstall.sh [options]

  --modules LIST          remove only these modules (mechanical,electronics,control,verification);
                          the orchestrator stays. Default: remove everything of ours at this scope.
  --scope user|project    scope to remove from (default: user)
  --project-dir DIR       project for --scope project (default: current directory)
  --keep-marketplace      never remove the marketplace registration
  --remove-marketplace    also remove the marketplace registration after a project-scope removal
                          (default for project scope: keep, because it is declared per user)
  --keep-data             keep each plugin's persistent data directory
  --force                 also remove a plugin that another installed plugin of ours depends on
                          (default: such a plugin is kept and reported)
  --source DIR            extracted package root, used only to read declared plugin dependencies
                          (default: derived from this script location)
  --yes                   do not ask for confirmation
  --dry-run               print what would be removed; change nothing
  --help                  show this text

Not touched: your own project files, .mcp.json, MCP servers you registered (remove them yourself with
'claude mcp remove <name>'), and anything not installed from the ai-engineering-studio marketplace.
EOF
}

MODULES=""
MODULES_SET=0
SCOPE="user"
PROJECT_DIR=""
KEEP_MKT=0
FORCE_REMOVE_MKT=0
KEEP_DATA=0
FORCE=0
SOURCE=""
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
    --keep-marketplace)
      KEEP_MKT=1
      shift
      ;;
    --remove-marketplace)
      FORCE_REMOVE_MKT=1
      shift
      ;;
    --keep-data)
      KEEP_DATA=1
      shift
      ;;
    --force)
      FORCE=1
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
if [ "$KEEP_MKT" = 1 ] && [ "$FORCE_REMOVE_MKT" = 1 ]; then
  aes_die "$AES_EX_USAGE" "--keep-marketplace and --remove-marketplace contradict each other"
fi

aes_find_claude || aes_die "$AES_EX_NO_CLAUDE" "the 'claude' command was not found on PATH; there is nothing the CLI can remove."

if [ "$SCOPE" = "project" ]; then
  [ -n "$PROJECT_DIR" ] || PROJECT_DIR="$(pwd -P)"
  PROJECT_ABS="$(aes_abs_dir "$PROJECT_DIR")" || aes_die "$AES_EX_USAGE" "project directory not found: $PROJECT_DIR"
else
  PROJECT_ABS="$(pwd -P)"
fi

SEL=""
if [ "$MODULES_SET" = 1 ]; then
  SEL="$(aes_normalize_modules "$MODULES")" || aes_die "$AES_EX_USAGE" "invalid --modules value. Valid: mechanical, electronics, control, verification, all."
  [ -n "$SEL" ] || aes_die "$AES_EX_USAGE" "--modules selected nothing to remove"
fi

cd "$PROJECT_ABS" || aes_die "$AES_EX_FAIL" "cannot enter $PROJECT_ABS"
AES_PAIRS="$(aes_installed_pairs)"

# ---- what is installed of ours at this scope --------------------------------------------------
TO_REMOVE=""
if [ "$MODULES_SET" = 1 ]; then
  for m in $SEL; do
    p="$(aes_module_plugin "$m")"
    if aes_is_installed "$p" "$SCOPE"; then TO_REMOVE="$TO_REMOVE $p"; fi
  done
else
  for m in $AES_ALL_MODULES; do
    p="$(aes_module_plugin "$m")"
    if aes_is_installed "$p" "$SCOPE"; then TO_REMOVE="$TO_REMOVE $p"; fi
  done
  if aes_is_installed "$AES_ORCHESTRATOR" "$SCOPE"; then TO_REMOVE="$TO_REMOVE $AES_ORCHESTRATOR"; fi
fi
TO_REMOVE="${TO_REMOVE# }"

# keep a plugin that another installed plugin of ours still depends on (Claude Code would remove it with only a warning)
if [ "$FORCE" = 0 ] && [ -n "$TO_REMOVE" ]; then
  [ -n "$SOURCE" ] || SOURCE="$AES_SELF_DIR/../../.."
  PKG_ABS="$(aes_abs_dir "$SOURCE")" || PKG_ABS=""
  if [ -z "$PKG_ABS" ] || [ ! -f "$PKG_ABS/.claude-plugin/marketplace.json" ]; then
    aes_warn "package folder not found; cannot check plugin dependencies before removing (use --source DIR)"
  else
    KEEP_MSG=""
    NEW_REMOVE=""
    for p in $TO_REMOVE; do
      needed_by=""
      for m in $AES_ALL_MODULES; do
        q="$(aes_module_plugin "$m")"
        [ "$q" = "$p" ] && continue
        case " $TO_REMOVE " in *" $q "*) continue ;; esac
        aes_is_installed "$q" "$SCOPE" || continue
        case " $(aes_plugin_deps "$PKG_ABS/plugins/$q/.claude-plugin/plugin.json") " in
          *" $p "*) needed_by="$needed_by $q" ;;
        esac
      done
      if [ -n "$needed_by" ]; then
        KEEP_MSG="$KEEP_MSG $p(needed by$needed_by)"
      else
        NEW_REMOVE="$NEW_REMOVE $p"
      fi
    done
    TO_REMOVE="${NEW_REMOVE# }"
    if [ -n "$KEEP_MSG" ]; then
      aes_warn "kept because other installed plugins depend on them:$KEEP_MSG (use --force to remove anyway)"
    fi
  fi
fi

if [ -z "$TO_REMOVE" ] && [ -z "${KEEP_MSG:-}" ]; then
  aes_info "no plugin of ours is installed at scope '$SCOPE' (nothing to remove)"
fi

aes_say ""
aes_say "Plan:"
if [ -n "$TO_REMOVE" ]; then
  aes_say "  remove plugins : $TO_REMOVE (scope: $SCOPE)"
fi
[ "$AES_DRY_RUN" = 1 ] && aes_say "  mode           : DRY RUN (nothing is changed)"
aes_say ""
if [ -n "$TO_REMOVE" ] && [ "$AES_DRY_RUN" = 0 ] && [ "$ASSUME_YES" = 0 ] && aes_is_tty; then
  aes_confirm "Proceed?" || aes_die "$AES_EX_FAIL" "cancelled; nothing was changed"
fi

# ---- removal ---------------------------------------------------------------------------------
FAILED=""
for p in $TO_REMOVE; do
  aes_info "removing $p@$AES_MARKETPLACE (scope: $SCOPE)"
  if [ "$KEEP_DATA" = 1 ]; then
    aes_claude_write plugin uninstall "$p@$AES_MARKETPLACE" --scope "$SCOPE" --keep-data || FAILED="$FAILED $p"
  else
    aes_claude_write plugin uninstall "$p@$AES_MARKETPLACE" --scope "$SCOPE" || FAILED="$FAILED $p"
  fi
done

# ---- marketplace registration -----------------------------------------------------------------
# Remove it only when no plugin of ours remains installed anywhere we can see (re-read after removal).
if [ "$KEEP_MKT" = 1 ]; then
  aes_info "keeping the marketplace registration (--keep-marketplace)"
elif [ "$SCOPE" = "project" ] && [ "$FORCE_REMOVE_MKT" = 0 ]; then
  aes_info "keeping the user-level marketplace registration (project scope; use --remove-marketplace to remove it)"
elif [ "$MODULES_SET" = 1 ] && [ "$FORCE_REMOVE_MKT" = 0 ]; then
  aes_info "keeping the marketplace registration (only some modules were removed)"
elif [ -n "$(aes_marketplace_registered_path)" ]; then
  # every install of ours the CLI knows about, including project-scope installs of other projects
  REMAINING="$(aes_installed_pairs all | awk -v m="@$AES_MARKETPLACE" 'index($1, m) { printf " %s(%s)", $1, $2 }')"
  if [ "$AES_DRY_RUN" = 1 ] && [ "$SCOPE" = "user" ]; then
    # nothing was removed in dry-run mode: subtract the user-scope plugins that would have been removed
    for pl in $TO_REMOVE; do
      REMAINING="$(printf '%s' "$REMAINING" | sed "s/ $pl@$AES_MARKETPLACE(user)//")"
    done
  fi
  if [ -n "$REMAINING" ] && [ "$FORCE_REMOVE_MKT" = 0 ]; then
    aes_info "keeping the marketplace registration; still installed:$REMAINING"
  else
    aes_info "removing marketplace '$AES_MARKETPLACE'"
    aes_claude_write plugin marketplace remove "$AES_MARKETPLACE" || FAILED="$FAILED marketplace"
  fi
else
  aes_info "marketplace '$AES_MARKETPLACE' is not registered (nothing to remove)"
fi

aes_say ""
if [ -n "$FAILED" ]; then
  aes_err "failed:$FAILED"
  exit "$AES_EX_STEP_FAILED"
fi
if [ "$AES_DRY_RUN" = 1 ]; then
  aes_say "Dry run finished. Nothing was changed."
else
  aes_say "Done. Start a new Claude Code session so the removal takes effect."
fi
aes_say "Not touched: your project files, your .mcp.json and any MCP servers you registered."
aes_say "To remove a server you registered yourself: claude mcp remove <name> --scope <scope>"
exit "$AES_EX_OK"
