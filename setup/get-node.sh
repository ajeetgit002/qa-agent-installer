#!/usr/bin/env sh
# Downloads the official portable Node.js into ~/.claude/qa-node (no sudo, PATH is not changed). Used only if its
# SHA-256 matches the list published by nodejs.org. QA_NODE_MIRROR = another download address.
set -eu
base=${QA_NODE_MIRROR:-https://nodejs.org/dist}; base=${base%/}
stop() { echo "Node.js could not be downloaded: $1" >&2; exit 1; }
case "$(uname -s)" in Linux) os=linux ;; Darwin) os=darwin ;; *) stop "on Windows run INSTALL.cmd" ;; esac
case "$(uname -m)" in x86_64|amd64) cpu=x64 ;; arm64|aarch64) cpu=arm64 ;; *) stop "there is no ready-made Node.js for $(uname -m)" ;; esac
[ ! -f /etc/alpine-release ] || stop "on Alpine run: apk add nodejs npm"
if command -v curl >/dev/null 2>&1; then get() { curl -fsSL "$1" -o "$2"; }
elif command -v wget >/dev/null 2>&1; then get() { wget -q "$1" -O "$2"; }
else stop "curl or wget is needed"; fi
if command -v sha256sum >/dev/null 2>&1; then sum() { sha256sum "$1" | cut -d' ' -f1; }
elif command -v shasum >/dev/null 2>&1; then sum() { shasum -a 256 "$1" | cut -d' ' -f1; }
else stop "sha256sum or shasum is needed to check the file"; fi
dir=$HOME/.claude/qa-node; mkdir -p "$dir"; tmp=$(mktemp -d "$dir/part-XXXXXX"); trap 'rm -rf "$tmp"' EXIT
get "$base/latest-v24.x/SHASUMS256.txt" "$tmp/sums" || stop "$base cannot be reached"
line=$(grep -E "node-v[0-9.]+-$os-$cpu\.tar\.gz\$" "$tmp/sums" | head -n 1) || stop "no $os $cpu download is listed"
want=${line%% *}; file=${line##* }
echo "Downloading $file from $base..."
get "$base/latest-v24.x/$file" "$tmp/$file" || stop "the download stopped"
[ "$(sum "$tmp/$file")" = "$want" ] || stop "the file is damaged or was changed on the way (wrong checksum)"
tar -xzf "$tmp/$file" -C "$tmp"; name=${file%.tar.gz}; rm -rf "${dir:?}/$name"; mv "$tmp/$name" "$dir/$name"
echo "Node.js is ready in $dir/$name"
