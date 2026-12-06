#!/bin/sh
# AI Engineering Studio - macOS shared shell helpers (sourced by install/uninstall/doctor).
# Status: Owner-tested package scripts, not clean-machine verified. POSIX sh; no bashisms; no external deps
# beyond the base system tools (awk, grep, sed, uname, tr).
# This file is meant to be sourced, never executed directly.

AES_MARKETPLACE="ai-engineering-studio"
AES_MIN_CLAUDE="2.1.334"
AES_ORCHESTRATOR="engineering-orchestrator"
AES_ALL_MODULES="mechanical electronics control verification"

# Exit codes shared by the three scripts.
AES_EX_OK=0
AES_EX_FAIL=1
AES_EX_USAGE=2
AES_EX_NO_CLAUDE=3
AES_EX_OLD_CLAUDE=4
AES_EX_BAD_SOURCE=5
AES_EX_MISSING_DEP=6
AES_EX_STEP_FAILED=7

AES_DRY_RUN=0
AES_CLAUDE=""

aes_say() { printf '%s\n' "$*"; }
aes_warn() { printf 'WARN   %s\n' "$*" >&2; }
aes_err() { printf 'ERROR  %s\n' "$*" >&2; }
aes_info() { printf 'INFO   %s\n' "$*"; }
aes_die() {
  aes_code="$1"
  shift
  aes_err "$*"
  exit "$aes_code"
}

# Status line used by the doctor and the dependency report: STATUS then label then detail.
aes_status() {
  printf '[%-10s] %s\n' "$1" "$2"
}

# --- module names -----------------------------------------------------------------------------
# short name or full plugin name -> plugin name (empty output = unknown)
aes_module_plugin() {
  case "$1" in
    mechanical | mechanical-engineering) printf '%s' "mechanical-engineering" ;;
    electronics | electronics-engineering) printf '%s' "electronics-engineering" ;;
    control | control-systems) printf '%s' "control-systems" ;;
    verification | engineering-verification) printf '%s' "engineering-verification" ;;
    *) printf '' ;;
  esac
}

# plugin name -> short module name
aes_plugin_module() {
  case "$1" in
    mechanical-engineering) printf '%s' "mechanical" ;;
    electronics-engineering) printf '%s' "electronics" ;;
    control-systems) printf '%s' "control" ;;
    engineering-verification) printf '%s' "verification" ;;
    *) printf '' ;;
  esac
}

# Normalise a comma-separated module list to a space-separated list of SHORT names, de-duplicated,
# in canonical order. "all" expands to every module, "none" to the empty list.
# Prints the list on stdout; returns 1 and prints the offending token on stderr for an unknown name.
aes_normalize_modules() {
  aes_in="$(printf '%s' "$1" | tr 'A-Z,' 'a-z ')"
  aes_sel=""
  for aes_tok in $aes_in; do
    case "$aes_tok" in
      all) aes_sel="$AES_ALL_MODULES" ;;
      none) ;;
      *)
        aes_p="$(aes_module_plugin "$aes_tok")"
        if [ -z "$aes_p" ]; then
          printf 'unknown module: %s\n' "$aes_tok" >&2
          return 1
        fi
        aes_sel="$aes_sel $(aes_plugin_module "$aes_p")"
        ;;
    esac
  done
  aes_out=""
  for aes_m in $AES_ALL_MODULES; do
    case " $aes_sel " in
      *" $aes_m "*) aes_out="$aes_out $aes_m" ;;
    esac
  done
  printf '%s' "${aes_out# }"
}

# aes_plugin_deps FILE -> space-separated names from the "dependencies" array of a plugin.json
# (plain string entries only; prints nothing when there is no such array)
aes_plugin_deps() {
  tr -d '\r\n' <"$1" 2>/dev/null |
    sed -n 's/.*"dependencies"[[:space:]]*:[[:space:]]*\[\([^]]*\)\].*/\1/p' |
    tr -d '" \t' | tr ',' ' '
}

# --- versions ---------------------------------------------------------------------------------
# aes_ver_ge A B  -> exit 0 when A >= B (both x.y.z)
aes_ver_ge() {
  awk -v a="$1" -v b="$2" 'BEGIN {
    split(a, x, "."); split(b, y, ".")
    for (i = 1; i <= 3; i++) {
      xi = x[i] + 0; yi = y[i] + 0
      if (xi > yi) exit 0
      if (xi < yi) exit 1
    }
    exit 0
  }'
}

# --- claude CLI -------------------------------------------------------------------------------
aes_find_claude() {
  if [ -n "${AES_CLAUDE_BIN:-}" ]; then
    if [ -x "$AES_CLAUDE_BIN" ]; then
      AES_CLAUDE="$AES_CLAUDE_BIN"
      return 0
    fi
    return 1
  fi
  AES_CLAUDE="$(command -v claude 2>/dev/null || true)"
  [ -n "$AES_CLAUDE" ]
}

# prints the x.y.z version of the claude CLI (empty when it cannot be determined)
aes_claude_version() {
  "$AES_CLAUDE" --version 2>/dev/null | awk '{ for (i = 1; i <= NF; i++) if ($i ~ /^[0-9]+\.[0-9]+\.[0-9]+/) { print $i; exit } }'
}

# read-only claude call (always runs, also in dry-run mode)
aes_claude_read() {
  "$AES_CLAUDE" "$@"
}

# state-changing claude call: only printed in dry-run mode
aes_claude_write() {
  if [ "$AES_DRY_RUN" = 1 ]; then
    printf 'DRY-RUN  would run: claude'
    for aes_a in "$@"; do printf ' %s' "$aes_a"; done
    printf '\n'
    return 0
  fi
  "$AES_CLAUDE" "$@"
}

# "<plugin-id> <scope>" pairs of installed plugins (one per line). Project-scope entries are listed
# only when they belong to the current directory (the CLI also reports other projects' installs);
# "aes_installed_pairs all" lists every entry regardless of project.
aes_installed_pairs() {
  aes_here_p="$(pwd -P)"
  aes_here_l="$(pwd -L)"
  "$AES_CLAUDE" plugin list --json 2>/dev/null | awk -F'"' -v hp="$aes_here_p" -v hl="$aes_here_l" -v all="${1:-}" '
    function flush() {
      if (id != "" && (all == "all" || scope != "project" || pp == hp || pp == hl)) print id " " scope
      id = ""; scope = ""; pp = ""
    }
    /"id":/ { flush(); id = $4 }
    /"scope":/ { scope = $4 }
    /"projectPath":/ { pp = $4 }
    END { flush() }'
}

# aes_is_installed PLUGIN SCOPE  (uses a pre-computed pair list in $AES_PAIRS)
aes_is_installed() {
  printf '%s\n' "$AES_PAIRS" | grep -qx "$1@$AES_MARKETPLACE $2"
}

# "<marketplace-name> <path>" pairs of configured directory marketplaces
aes_marketplace_pairs() {
  "$AES_CLAUDE" plugin marketplace list --json 2>/dev/null | awk -F'"' '/"name":/ { n = $4 } /"path":/ { print n " " $4 }'
}

aes_marketplace_registered_path() {
  aes_marketplace_pairs | awk -v m="$AES_MARKETPLACE" '$1 == m { sub(/^[^ ]+ /, ""); print; exit }'
}

# --- interaction ------------------------------------------------------------------------------
aes_is_tty() { [ -t 0 ] && [ -t 1 ]; }

# aes_confirm "question"  -> exit 0 on yes
aes_confirm() {
  printf '%s [y/N] ' "$1"
  read -r aes_ans || return 1
  case "$aes_ans" in
    y | Y | yes | YES | Yes) return 0 ;;
    *) return 1 ;;
  esac
}

# --- paths ------------------------------------------------------------------------------------
# aes_abs_dir DIR -> absolute physical path of an existing directory (empty output when missing)
aes_abs_dir() {
  [ -d "$1" ] || return 1
  (cd "$1" 2>/dev/null && pwd -P)
}

# --- external tool detection (read-only; used by installer and doctor) -------------------------
aes_have_ltspice() { [ -d "/Applications/LTspice.app" ]; }

aes_find_matlab() {
  for aes_d in /Applications/MATLAB_*.app; do
    if [ -d "$aes_d" ]; then
      printf '%s' "$(basename "$aes_d" .app)"
      return 0
    fi
  done
  if command -v matlab >/dev/null 2>&1; then
    printf '%s' "matlab (on PATH)"
    return 0
  fi
  return 1
}

aes_have_parallels() {
  [ -d "/Applications/Parallels Desktop.app" ] || command -v prlctl >/dev/null 2>&1
}

aes_have_codex() { command -v codex >/dev/null 2>&1; }
