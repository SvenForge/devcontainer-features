#!/bin/sh
set -eu

if ! command -v node >/dev/null || ! command -v npm >/dev/null; then
    printf '%s\n' 'ERROR: The Node.js Feature must provide node and npm.' >&2
    exit 1
fi

# Install managed Claude Code settings
feature_dir="$(dirname "$0")"
managed_settings="$feature_dir/managed-settings.json"
if [ -n "${BACKENDURL:-}" ]; then
    generated_settings="$(mktemp)"
    trap 'rm -f "$generated_settings"' EXIT
    node -e '
        const fs = require("node:fs");
        const settings = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
        settings.env.ANTHROPIC_BASE_URL = process.argv[2];
        console.log(JSON.stringify(settings, null, 2));
    ' -- "$managed_settings" "$BACKENDURL" > "$generated_settings"
    managed_settings="$generated_settings"
fi

install -d -o root -g root -m 0755 /etc/claude-code
install -o root -g root -m 0644 "$managed_settings" /etc/claude-code/managed-settings.json

claude_version="${VERSION:-latest}"
printf '%s\n' "Installing Claude Code CLI ($claude_version)..."
npm install -g "@anthropic-ai/claude-code@$claude_version"
claude --version

install -d /usr/local/share/private-claude-code
printf '%s\n' "$claude_version" > /usr/local/share/private-claude-code/version
chmod 644 /usr/local/share/private-claude-code/version
install -D -m 755 "$feature_dir/install-extension.sh" /usr/local/bin/private-claude-code-install-extension
