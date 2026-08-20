#!/usr/bin/env bash
# SPDX-FileCopyrightText: © 2026 Outis Labs
# SPDX-License-Identifier: MIT
#
# Drive the on-demand remote build server (docs/development-workflow.md,
# PLAN.md T2 infrastructure note). Lifecycle: up -> build -> down.
# "down" snapshots and deletes, so idle cost is snapshot storage only;
# "up" restores from the newest snapshot when one exists.
#
# Requires: hcloud CLI with an active context for the project, and the
# SSH key created at setup. No secrets in this script or its repository.
set -euo pipefail

NAME=${BUILDER_NAME:-phryktoria-builder}
# ccx33 fits the default 8-dedicated-vCPU account limit; move to ccx43 via
# BUILDER_TYPE once the account qualifies for a limit increase, if needed.
TYPE=${BUILDER_TYPE:-ccx33}
LOCATION=${BUILDER_LOCATION:-fsn1}
BASE_IMAGE=${BUILDER_IMAGE:-ubuntu-24.04}
SSH_KEY_NAME=${BUILDER_SSH_KEY:-phryktoria-builder}
SSH_KEY_FILE=${BUILDER_SSH_KEY_FILE:-$HOME/.ssh/phryktoria-builder}
LABEL="phryktoria=builder"
SSH_OPTS=(-i "$SSH_KEY_FILE" -o StrictHostKeyChecking=accept-new
          -o UserKnownHostsFile="$HOME/.ssh/known_hosts.phryktoria")
HERE=$(cd "$(dirname "$0")" && pwd)

die() { echo "remote-build: $*" >&2; exit 1; }
need() { command -v "$1" >/dev/null || die "$1 not found in PATH"; }
need hcloud

server_ip() { hcloud server ip "$NAME" 2>/dev/null || true; }

latest_snapshot() {
  hcloud image list --type snapshot --selector "$LABEL" \
    -o noheader -o columns=id,created 2>/dev/null | sort -k2 | tail -1 | awk '{print $1}'
}

wait_ssh() {
  local ip=$1 tries=60
  until ssh "${SSH_OPTS[@]}" -o ConnectTimeout=5 "root@$ip" true 2>/dev/null; do
    tries=$((tries - 1)); [ "$tries" -gt 0 ] || die "SSH to $ip never came up"
    sleep 5
  done
}

cmd_up() {
  if [ -n "$(server_ip)" ]; then
    echo "already up at $(server_ip)"; return
  fi
  # every create is a new machine identity (cloud-init regenerates host keys,
  # IPs get reused) — start the builder's dedicated known_hosts fresh
  : > "$HOME/.ssh/known_hosts.phryktoria"
  local snap fresh=0
  snap=$(latest_snapshot)
  if [ -n "$snap" ]; then
    echo "creating $NAME ($TYPE, $LOCATION) from snapshot $snap"
    hcloud server create --name "$NAME" --type "$TYPE" --location "$LOCATION" \
      --image "$snap" --ssh-key "$SSH_KEY_NAME" --label "$LABEL" >/dev/null
  else
    echo "creating $NAME ($TYPE, $LOCATION) from $BASE_IMAGE (first boot: will bootstrap)"
    hcloud server create --name "$NAME" --type "$TYPE" --location "$LOCATION" \
      --image "$BASE_IMAGE" --ssh-key "$SSH_KEY_NAME" --label "$LABEL" >/dev/null
    fresh=1
  fi
  local ip; ip=$(server_ip)
  echo "waiting for SSH at $ip ..."
  wait_ssh "$ip"
  if [ "$fresh" -eq 1 ]; then
    echo "bootstrapping ..."
    ssh "${SSH_OPTS[@]}" "root@$ip" 'bash -s' < "$HERE/builder-bootstrap.sh"
  else
    ssh "${SSH_OPTS[@]}" "root@$ip" \
      'runuser -u builder -- git -C /build/phryktoria pull --ff-only'
  fi
  echo "up at $ip — billing is running; remember: $0 down"
}

cmd_build() {
  local kas_file=${1:-kas/phryktoria-rpi5-dev.yml}
  local ip; ip=$(server_ip); [ -n "$ip" ] || die "not up (run: $0 up)"
  local log="/build/logs/build-$(date +%Y%m%d-%H%M%S).log"
  # bitbake refuses to run as root: the build runs as the "builder" user
  ssh "${SSH_OPTS[@]}" "root@$ip" \
    "runuser -u builder -- tmux has-session -t build 2>/dev/null && exit 42;
     runuser -u builder -- tmux new-session -d -s build \
     \"bash -lc 'cd /build/phryktoria && git pull --ff-only && kas build $kas_file 2>&1 | tee $log'\"" \
    || { [ $? -eq 42 ] && die "a build session is already running (use: $0 log / $0 shell)"; }
  echo "build started in tmux session 'build', logging to $log"
  echo "follow with: $0 log"
}

cmd_log() {
  local ip; ip=$(server_ip); [ -n "$ip" ] || die "not up"
  ssh "${SSH_OPTS[@]}" "root@$ip" \
    'tail -n 40 -f "$(ls -t /build/logs/*.log 2>/dev/null | head -1)"'
}

cmd_shell() {
  local ip; ip=$(server_ip); [ -n "$ip" ] || die "not up (run: $0 up)"
  ssh -t "${SSH_OPTS[@]}" "root@$ip" \
    'runuser -u builder -- tmux attach -t build 2>/dev/null || bash -l'
}

cmd_fetch() {
  local ip; ip=$(server_ip); [ -n "$ip" ] || die "not up"
  mkdir -p artifacts/images
  rsync -az --info=progress2 -e "ssh ${SSH_OPTS[*]}" \
    "root@$ip:/build/phryktoria/build/tmp/deploy/images/" artifacts/images/
  echo "artifacts in artifacts/images/"
}

cmd_status() {
  echo "=== server ==="; hcloud server list --selector "$LABEL"
  echo "=== snapshots ==="; hcloud image list --type snapshot --selector "$LABEL"
  if [ -n "$(server_ip)" ]; then
    echo "NOTE: the server exists, so billing is running (also while powered off)."
  fi
}

cmd_down() {
  local ip; ip=$(server_ip); [ -n "$ip" ] || die "not up — nothing to do"
  if ssh "${SSH_OPTS[@]}" "root@$ip" \
       'runuser -u builder -- tmux has-session -t build 2>/dev/null'; then
    die "a build session is still running; finish or kill it first ($0 shell)"
  fi
  echo "snapshotting (this can take a few minutes) ..."
  hcloud server shutdown "$NAME" >/dev/null; sleep 10
  hcloud server create-image --type snapshot "$NAME" \
    --description "$NAME $(date +%Y-%m-%d-%H%M)" --label "$LABEL" >/dev/null
  # keep only the newest snapshot to cap storage cost
  local keep; keep=$(latest_snapshot)
  hcloud image list --type snapshot --selector "$LABEL" -o noheader -o columns=id \
    | grep -v "^$keep$" | xargs -r -n1 hcloud image delete >/dev/null || true
  hcloud server delete "$NAME" >/dev/null
  echo "server deleted; snapshot $keep retained. Billing stopped (snapshot storage only)."
}

case "${1:-}" in
  up)     cmd_up ;;
  build)  shift; cmd_build "$@" ;;
  log)    cmd_log ;;
  shell)  cmd_shell ;;
  fetch)  cmd_fetch ;;
  status) cmd_status ;;
  down)   cmd_down ;;
  *) echo "usage: $0 {up|build [kas-file]|log|shell|fetch|status|down}"; exit 2 ;;
esac
