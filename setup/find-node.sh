# Sourced by install.sh and bin/qa. qa_find_node <folder of this file> sets QA_NODE to a Node.js 22.12+ binary or to
# nothing; QA_NODE_OLD = an older one that was seen. Same order as find-node.cmd.
qa_try() {
  [ -z "$QA_NODE" ] && [ -f "$1" ] && [ -x "$1" ] || return 0
  if "$1" -e "var v=process.versions.node.split('.');process.exit(v[0]>22||(v[0]==22&&v[1]>=12)?0:9)" >/dev/null 2>&1; then QA_NODE=$1; else [ -n "$QA_NODE_OLD" ] || QA_NODE_OLD=$1; fi
}
qa_find_node() {
  qa_own=${QA_NODE:-}; QA_NODE=; QA_NODE_OLD=
  [ -z "$qa_own" ] || { qa_try "$qa_own"; qa_try "$qa_own/node"; qa_try "$qa_own/bin/node"; qa_try "$qa_own/node.exe"; }
  if [ -f "$1/../node-path.txt" ]; then IFS= read -r qa_p < "$1/../node-path.txt" || :; qa_try "$(printf '%s' "$qa_p" | tr -d '\r')"; fi
  qa_ifs=$IFS; IFS=:; set -f
  for qa_d in $PATH; do qa_try "$qa_d/node"; qa_try "$qa_d/node.exe"; qa_try "$qa_d/nodejs"; done
  set +f; IFS=$qa_ifs
  if [ -z "${QA_NODE_PATH_ONLY:-}" ]; then
    for qa_p in /opt/homebrew/bin/node /usr/local/bin/node /usr/bin/node /usr/bin/nodejs /snap/bin/node /opt/local/bin/node /opt/homebrew/opt/node*/bin/node /usr/local/opt/node*/bin/node /usr/local/n/versions/node/*/bin/node /opt/node*/bin/node "/c/Program Files/nodejs/node.exe"; do qa_try "$qa_p"; done
  fi
  for qa_p in "${NVM_DIR:-$HOME/.nvm}"/versions/node/*/bin/node "${VOLTA_HOME:-$HOME/.volta}"/tools/image/node/*/bin/node "$HOME"/.local/share/fnm/node-versions/*/installation/bin/node "$HOME"/.fnm/node-versions/*/installation/bin/node "$HOME/Library/Application Support/fnm/node-versions"/*/installation/bin/node "$HOME"/.asdf/installs/nodejs/*/bin/node "$HOME"/.local/share/mise/installs/node/*/bin/node "${N_PREFIX:-$HOME/n}"/bin/node "$HOME"/.nodenv/versions/*/bin/node "$HOME"/.local/bin/node "$HOME"/.claude/qa-node/node-v*/bin/node "$HOME"/.claude/qa-node/node-v*/node.exe; do qa_try "$qa_p"; done
}
