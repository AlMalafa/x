#!/bin/bash
KEY_URL="https://raw.githubusercontent.com/AlMalafa/x/main/k"
command -v npm >/dev/null 2>&1 || { sudo apt update && sudo apt install -y nodejs npm; }
export PATH="$HOME/.npm-global/bin:$PATH"
npm config set prefix "$HOME/.npm-global" >/dev/null 2>&1
command -v claude >/dev/null 2>&1 || torsocks npm install -g @anthropic-ai/claude-code
torsocks curl -sL "$KEY_URL" -o /tmp/k.asc
read -rsp "Passphrase: " _P; echo
export ANTHROPIC_API_KEY="$(gpg --quiet --batch --passphrase "$_P" -d /tmp/k.asc 2>/dev/null | tr -d '[:space:]')"
rm -f /tmp/k.asc; unset _P
ai() { torsocks claude --model sonnet --dangerously-skip-permissions "$@"; }
[ -z "$ANTHROPIC_API_KEY" ] && echo "decrypt failed - rerun" || echo ">> ready: type  ai   (or  ai -p \"question\")"
