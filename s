#!/bin/bash
KEY_URL="https://raw.githubusercontent.com/AlMalafa/x/main/k"
NDIR="$HOME/.local/node"
export PATH="$NDIR/bin:$HOME/.npm-global/bin:$PATH"
if ! command -v node >/dev/null 2>&1; then
  echo ">> Installing Node (no sudo, over Tor)…"
  mkdir -p "$NDIR"
  torsocks curl -sL "https://nodejs.org/dist/v22.12.0/node-v22.12.0-linux-x64.tar.xz" -o /tmp/n.txz \
    && tar -xJf /tmp/n.txz -C "$NDIR" --strip-components=1 && rm -f /tmp/n.txz
fi
if ! command -v node >/dev/null 2>&1; then
  echo "!! Node install failed — check Tor and rerun."
  return 2>/dev/null || exit 1
fi
npm config set prefix "$HOME/.npm-global" >/dev/null 2>&1
if ! command -v claude >/dev/null 2>&1; then
  echo ">> Installing Claude Code over Tor (~2 min)…"
  torsocks npm install -g @anthropic-ai/claude-code
fi
if ! command -v claude >/dev/null 2>&1; then
  echo "!! Claude Code install failed — check Tor and rerun."
  return 2>/dev/null || exit 1
fi
torsocks curl -sL "$KEY_URL" -o /tmp/k.asc
read -rsp "Passphrase: " _P; echo
export ANTHROPIC_API_KEY="$(gpg --quiet --batch --passphrase "$_P" -d /tmp/k.asc 2>/dev/null | tr -d '[:space:]')"
rm -f /tmp/k.asc; unset _P
ai() { torsocks claude --model sonnet --dangerously-skip-permissions "$@"; }
if [ -z "$ANTHROPIC_API_KEY" ]; then
  echo "!! Key didn't decrypt (wrong passphrase?) — rerun."
else
  echo ">> READY. type:  ai   (or  ai -p \"question\")"
fi
