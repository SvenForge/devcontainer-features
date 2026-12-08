#!/bin/sh
set -eu

if ! command -v node >/dev/null || ! command -v npm >/dev/null; then
    printf '%s\n' 'ERROR: The Node.js Feature must provide node and npm.' >&2
    exit 1
fi

# Install managed Claude Code settings and the container host blacklist.
feature_dir="$(dirname "$0")"
feature_data_dir=/usr/local/share/private-claude-code
configuration="$(mktemp -d)"
trap 'rm -rf "$configuration"' EXIT
node "$feature_dir/configure-backend.cjs" "$configuration" "${BACKENDURL:-}"

install -d -o root -g root -m 0755 /etc/claude-code "$feature_data_dir"
install -o root -g root -m 0644 "$configuration/managed-settings.json" /etc/claude-code/managed-settings.json
install -o root -g root -m 0644 "$configuration/hosts-policy" "$feature_dir/backend-url.cjs" "$feature_dir/check-backend.cjs" "$feature_data_dir/"
install -D -o root -g root -m 0755 "$feature_dir/apply-hosts.sh" /usr/local/bin/private-claude-code-apply-hosts

claude_version="${VERSION:-latest}"
printf '%s\n' "Installing Claude Code CLI ($claude_version)..."
npm install -g "@anthropic-ai/claude-code@$claude_version"
claude --version

printf '%s\n' "$claude_version" > "$feature_data_dir/version"
chmod 644 "$feature_data_dir/version"
install -D -m 755 "$feature_dir/install-extension.sh" /usr/local/bin/private-claude-code-install-extension
