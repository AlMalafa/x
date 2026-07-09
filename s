#!/bin/bash
KEY_URL="https://raw.githubusercontent.com/AlMalafa/x/main/k"
# Install + key live in Persistent Storage if it's unlocked (survive reboots); else home dir (session only)
BASE="$HOME/Persistent"; [ -d "$BASE" ] || BASE="$HOME/.local"
NDIR="$BASE/node"
export npm_config_prefix="$BASE/npm-global"
export PATH="$NDIR/bin:$npm_config_prefix/bin:$PATH"
if ! command -v node >/dev/null 2>&1; then
  echo ">> Installing Node (no sudo, over Tor) into $BASE …"
  mkdir -p "$NDIR"
  torsocks curl -sL "https://nodejs.org/dist/v22.12.0/node-v22.12.0-linux-x64.tar.xz" -o /tmp/n.txz \
    && tar -xJf /tmp/n.txz -C "$NDIR" --strip-components=1 && rm -f /tmp/n.txz
fi
command -v node >/dev/null 2>&1 || { echo "!! Node install failed - check Tor, rerun."; return 2>/dev/null || exit 1; }
if ! command -v claude >/dev/null 2>&1; then
  echo ">> Installing Claude Code over Tor (~2 min)…"
  torsocks npm install -g @anthropic-ai/claude-code
fi
command -v claude >/dev/null 2>&1 || { echo "!! Claude Code install failed - check Tor, rerun."; return 2>/dev/null || exit 1; }
# API key: reuse the one saved in Persistent Storage; only ask the passphrase the first time
KFILE="$BASE/.anthropic_key"
if [ -s "$KFILE" ]; then
  export ANTHROPIC_API_KEY="$(cat "$KFILE")"
  echo ">> Key loaded from persistent store (no passphrase needed)."
else
  torsocks curl -sL "$KEY_URL" -o /tmp/k.asc
  read -rsp "Passphrase (first time only): " _P; echo
  export ANTHROPIC_API_KEY="$(gpg --quiet --batch --passphrase "$_P" -d /tmp/k.asc 2>/dev/null | tr -d '[:space:]')"
  rm -f /tmp/k.asc; unset _P
  if [ -n "$ANTHROPIC_API_KEY" ]; then
    printf '%s' "$ANTHROPIC_API_KEY" > "$KFILE"; chmod 600 "$KFILE"
    [ "$BASE" = "$HOME/Persistent" ] && echo ">> Key saved to Persistent Storage — no passphrase next boot."
  fi
fi
ai() { torsocks claude --model sonnet --dangerously-skip-permissions "$@"; }
[ -z "$ANTHROPIC_API_KEY" ] && echo "!! Key didn't decrypt (wrong passphrase?) - rerun." || echo ">> READY. type:  ai   (or  ai -p \"question\")"
