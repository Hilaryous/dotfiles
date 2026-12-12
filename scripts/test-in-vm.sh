#!/bin/bash
# Test ./install on a fresh, throwaway macOS VM using Tart (Apple Silicon only).
# `make test-vm` runs this.
#
#   scripts/test-in-vm.sh [--twice] [--no-apps] [--keep]
#
#   --twice     run ./install a second time to check idempotency
#   --no-apps   skip Brewfile.apps (GUI casks are large and slow)
#   --keep      leave the VM running/undeleted afterwards (for poking around)
#
# Env: TART_BASE_IMAGE overrides the base image (default below).
# The first run pulls a ~25 GB image into a cached local VM named $BASE_VM.
# Every run clones that cache into a disposable VM, so the base stays clean.
# The repo is copied in from a read-only share; nothing in the VM touches the host.
# Output is also written to a log file whose path is printed at the end.

# shellcheck disable=SC2016  # $HOME in single quotes is meant to expand inside the VM
set -u

IMAGE="${TART_BASE_IMAGE:-ghcr.io/cirruslabs/macos-tahoe-base:latest}"
BASE_VM="dotfiles-base"
VM="dotfiles-test-$$"
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_DIR="${TMPDIR:-/tmp}/dotfiles-vm-test"
LOG="$LOG_DIR/$(date +%Y%m%d-%H%M%S).log"

twice=0 keep=0 skip_apps=0
for arg in "$@"; do
  case "$arg" in
    --twice) twice=1 ;;
    --keep) keep=1 ;;
    --no-apps) skip_apps=1 ;;
    -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

if ! command -v tart >/dev/null; then
  cat >&2 <<'MSG'
Tart is not installed. It lives in the openai/tools tap (needs explicit trust):
  brew tap openai/tools
  brew trust --formula openai/tools/softnet openai/tools/tart
  brew install openai/tools/tart
MSG
  exit 1
fi

mkdir -p "$LOG_DIR"
exec > >(tee -a "$LOG") 2>&1
echo "Log: $LOG"

# shellcheck disable=SC2329  # invoked via trap
cleanup() {
  if [ "$keep" -eq 1 ]; then
    echo "Keeping VM '$VM'. Remove it with: tart stop $VM; tart delete $VM"
    return
  fi
  tart stop "$VM" >/dev/null 2>&1
  tart delete "$VM" >/dev/null 2>&1
}
trap cleanup EXIT

if ! tart list --quiet 2>/dev/null | grep -qx "$BASE_VM"; then
  echo "Creating cached base VM '$BASE_VM' from $IMAGE (first run downloads ~25 GB)..."
  tart clone "$IMAGE" "$BASE_VM" || { echo "Could not pull $IMAGE"; exit 1; }
fi

echo "Cloning '$BASE_VM' -> '$VM'..."
tart clone "$BASE_VM" "$VM" || exit 1

echo "Booting VM..."
tart run --no-graphics --no-audio --dir="dotfiles:$REPO:ro" "$VM" >/dev/null 2>&1 &

# Wait for the guest agent (tart exec) to come up
for _ in $(seq 1 90); do
  tart exec "$VM" true >/dev/null 2>&1 && break
  sleep 2
done
tart exec "$VM" true >/dev/null 2>&1 || { echo "VM never became ready"; exit 1; }

guest() { tart exec "$VM" bash -lc "$1"; }

# Copy the repo (read-only share -> writable copy). The base image's user has passwordless sudo.
guest 'rsync -a "/Volumes/My Shared Files/dotfiles/" "$HOME/dotfiles/"' || exit 1

install_cmd='cd "$HOME/dotfiles" && ./install'
[ "$skip_apps" -eq 1 ] && install_cmd='cd "$HOME/dotfiles" && DOTFILES_SKIP_APPS=1 ./install'

status=0
echo; echo "=== ./install (run 1) ==="
guest "$install_cmd" || status=1

if [ "$twice" -eq 1 ]; then
  echo; echo "=== ./install (run 2, idempotency) ==="
  guest "$install_cmd" || status=1
fi

echo; echo "=== make verify ==="
guest 'cd "$HOME/dotfiles" && bash scripts/verify.sh' || status=1

echo
if [ "$status" -eq 0 ]; then echo "VM test PASSED"; else echo "VM test FAILED (see log: $LOG)"; fi
exit "$status"
