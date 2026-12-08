#!/bin/sh
set -eu

if ! command -v node >/dev/null || ! command -v npm >/dev/null; then
    printf '%s\n' 'ERROR: The Node.js Feature must provide node and npm.' >&2
    exit 1
fi

# Install managed Claude Code settings
feature_dir="$(dirname "$0")"
managed_settings="$(mktemp)"
trap 'rm -f "$managed_settings"' EXIT
node -e '
    const fs = require("node:fs");
    const [templatePath, backendUrl] = process.argv.slice(1);
    const settings = JSON.parse(fs.readFileSync(templatePath, "utf8"));

    if (backendUrl) {
        settings.env.ANTHROPIC_BASE_URL = backendUrl;
    } else {
        delete settings.apiKeyHelper;
        delete settings.env.CLAUDE_CODE_API_KEY_HELPER_TTL_MS;
    }

    console.log(JSON.stringify(settings, null, 2));
' -- "$feature_dir/managed-settings.json" "${BACKENDURL:-}" > "$managed_settings"

install -d -o root -g root -m 0755 /etc/claude-code /etc/claude-code/managed-settings.d
install -o root -g root -m 0644 "$managed_settings" /etc/claude-code/managed-settings.json
if [ -n "${BACKENDURL:-}" ]; then
    install -o root -g root -m 0644 /dev/null /etc/claude-code/managed-settings.d/private-claude-code-models.lock
fi

claude_version="${VERSION:-latest}"
printf '%s\n' "Installing Claude Code CLI ($claude_version)..."
npm install -g "@anthropic-ai/claude-code@$claude_version"
claude --version

install -d /usr/local/share/private-claude-code
printf '%s\n' "$claude_version" > /usr/local/share/private-claude-code/version
chmod 644 /usr/local/share/private-claude-code/version
install -D -m 755 "$feature_dir/install-extension.sh" /usr/local/bin/private-claude-code-install-extension
install -D -m 755 "$feature_dir/discover-models.sh" /usr/local/bin/private-claude-code-discover-models
