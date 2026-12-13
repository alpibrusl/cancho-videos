# The few words a demo.sh is written in. Read by it with `. ../../kit/demo.sh`; plain POSIX sh.
#   say 'why'            a grey line
#   run 'command'        shows the command, runs it, shows everything it prints; it has to succeed
#   refused 'command'    the same, and it has to fail: the point of the step is the refusal
# Nothing is faked: the line shown is the line the shell runs. TYPE=1 (kit/record.sh) types it at a human speed and leaves time to read.
set -eu
OUT=$(mktemp -d); export OUT; trap 'rm -rf "$OUT"' EXIT       # where a demo puts what it builds
CANCHO_VERSION=0.1.2
TYPE=${TYPE:-}
if [ -t 1 ]; then dim='\033[2m' blue='\033[1;34m' off='\033[0m'; else dim='' blue='' off=''; fi
pause() { [ -z "$TYPE" ] || sleep "$1"; }
typed() {
  [ -n "$TYPE" ] || { printf '%s' "$1"; return; }
  left=$1; while [ -n "$left" ]; do rest=${left#?}; printf '%s' "${left%"$rest"}"; left=$rest; sleep 0.022; done
}
say() { printf "$dim# %s$off\n" "$1"; pause 1.3; }
show() {
  printf "$blue\$$off "; typed "$1"; pause 0.3; echo
  # the inner parentheses: a program ended by a signal makes the shell add a line with a process number, different every time
  code=0; (sh -c "$1" > "$OUT/.said" 2>&1; exit $?) 2> /dev/null || code=$?
  tr -d '\r' < "$OUT/.said"; [ "$code" = 0 ] || printf "${dim}exit %s$off\n" "$code"
  pause "$(awk 'END { t = 1.2 + NR * 0.32; print (t > 6 ? 6 : t) }' "$OUT/.said")"; echo
}
run() { show "$1"; [ "$code" = 0 ] || { echo "demo: expected this to work" >&2; exit 1; }; }
refused() { show "$1"; [ "$code" != 0 ] || { echo "demo: expected a refusal" >&2; exit 1; }; }
# versions 'command'...   the first step of a demo. Left out when the output is compared (kit/verify.sh): your Go may be newer than ours
versions() {
  case $(cancho --version 2>/dev/null) in *" $CANCHO_VERSION "*) ;; *)
    echo "This demo was made with cancho $CANCHO_VERSION. Install it:" >&2
    echo "  curl -fsSL https://raw.githubusercontent.com/alpibrusl/cancho/main/scripts/install.sh | sh -s $CANCHO_VERSION" >&2; exit 3 ;;
  esac
  [ -n "${NO_VERSIONS:-}" ] || { say 'The versions'; for v in "$@"; do run "$v"; done; }
}
say "The code: github.com/alpibrusl/cancho-videos, $(basename "$(dirname "$PWD")")/$(basename "$PWD")/demo.sh"
