#!/bin/sh
set -eu

if ! command -v node >/dev/null || ! command -v npm >/dev/null; then
    printf '%s\n' 'ERROR: The Node.js Feature must provide node and npm.' >&2
    exit 1
fi

# Install managed Claude Code settings
install -d -o root -g root -m 0755 /etc/claude-code
install -o root -g root -m 0644 "$(dirname "$0")/managed-settings.json" /etc/claude-code/

claude_version="${VERSION:-latest}"
printf '%s\n' "Installing Claude Code CLI ($claude_version)..."
npm install -g "@anthropic-ai/claude-code@$claude_version"
claude --version

install -d /usr/local/share/private-claude-code
printf '%s\n' "$claude_version" > /usr/local/share/private-claude-code/version
chmod 644 /usr/local/share/private-claude-code/version
install -D -m 755 "$(dirname "$0")/install-extension.sh" /usr/local/bin/private-claude-code-install-extension
