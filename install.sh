#!/usr/bin/env sh
# Options: --get-node (download Node.js without asking), and everything install.mjs accepts.
set -eu
DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd); BIN=$DIR/setup; SETUP=$DIR/setup/install.mjs
# The installer people get keeps everything in setup/; the source checkout has install.mjs next to this file.
[ -f "$SETUP" ] || { SETUP=$DIR/install.mjs; BIN=$DIR/.claude/qa-agent/bin; }
[ -f "$SETUP" ] && [ -f "$BIN/find-node.sh" ] || { echo "Some files are missing next to install.sh. Extract the whole ZIP first." >&2; exit 1; }
. "$BIN/find-node.sh"; qa_find_node "$BIN"
if [ -z "$QA_NODE" ]; then
  if [ -n "$QA_NODE_OLD" ]; then echo "This Node.js is too old (22.12 or newer is needed): $QA_NODE_OLD"; else echo "Node.js was not found on this computer."; fi
  answer=n; [ "${1:-}" != --get-node ] || answer=y
  if [ $# -eq 0 ] && [ -t 0 ]; then printf 'Download the official Node.js now, for this agent only (no sudo)? [y/N] '; read -r answer || answer=n; fi
  case "$answer" in y|Y|yes|YES) sh "$BIN/get-node.sh" && qa_find_node "$BIN" ;; esac
fi
if [ -z "$QA_NODE" ]; then
  echo "Install Node.js LTS from https://nodejs.org/ and run install.sh again. Nothing was installed." >&2
  echo "Node.js in another folder: QA_NODE=/path/to/node sh install.sh" >&2
  exit 1
fi
echo "Using Node.js: $QA_NODE"
exec "$QA_NODE" "$SETUP" "$@"
