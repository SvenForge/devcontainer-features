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
node - "$feature_dir" "$configuration" "${BACKENDURL:-}" "${DEFAULTMODEL:-}" "${MODELFILTERREGEX:-}" <<'NODE'
const fs = require("node:fs");
const path = require("node:path");
const [featureDir, outputDir, backendUrl, defaultModel, modelFilterRegex] = process.argv.slice(2);
const settings = require(path.resolve(featureDir, "managed-settings.json"));

let backendHost = "";
if (backendUrl) {
    let url;
    try {
        url = new URL(backendUrl);
        if (!/^https?:\/\/[^/]/i.test(backendUrl) || /[\s\\?#]/.test(backendUrl) ||
            url.username || url.password || /%2f|%5c/i.test(url.pathname)) {
            throw new Error("Invalid base URL.");
        }
    } catch {
        console.error("ERROR: Set backendUrl to an absolute HTTP(S) base URL without credentials, a query, a fragment, or encoded path separators.");
        process.exit(1);
    }
    try {
        new RegExp(modelFilterRegex);
    } catch {
        console.error("ERROR: Set modelFilterRegex to a valid JavaScript regular expression.");
        process.exit(1);
    }
    backendHost = url.hostname.replace(/\.$/, "");
    settings.env.ANTHROPIC_BASE_URL = backendUrl;
    settings.env.ANTHROPIC_DEFAULT_MODEL = defaultModel || "backend-models-unavailable";
    settings.modelPicker = {
        options: [{ model: "default", label: "Waiting for backend models" }],
        replaceBuiltInOptions: true
    };
    fs.writeFileSync(path.join(outputDir, "discovered-models.json"), "{}\n");
    fs.writeFileSync(path.join(outputDir, "model-discovery.json"),
        JSON.stringify({ defaultModel, modelFilterRegex }, null, 2) + "\n");
    settings.allowedProviders = [url.host === "api.anthropic.com" ? "anthropic" : "customEndpoint"];
} else {
    delete settings.apiKeyHelper;
    delete settings.env.CLAUDE_CODE_API_KEY_HELPER_TTL_MS;
    settings.allowedProviders = [];
}

const blockedHosts = fs.readFileSync(path.join(featureDir, "blocked-hosts.txt"), "utf8")
    .trim()
    .split("\n")
    .filter((host) => host !== backendHost);
const hostsPolicy = ["# backend " + backendHost, ...blockedHosts.map((host) => "0.0.0.0\t" + host)];

fs.writeFileSync(path.join(outputDir, "hosts-policy"), hostsPolicy.join("\n") + "\n");
fs.writeFileSync(path.join(outputDir, "managed-settings.json"), JSON.stringify(settings, null, 2) + "\n");
NODE

install -d -o root -g root -m 0755 /etc/claude-code /etc/claude-code/managed-settings.d "$feature_data_dir"
install -o root -g root -m 0644 "$configuration/managed-settings.json" /etc/claude-code/managed-settings.json
if [ -n "${BACKENDURL:-}" ]; then
    install -o root -g root -m 0644 /dev/null /etc/claude-code/managed-settings.d/private-claude-code-models.lock
    install -o root -g root -m 0644 "$configuration/discovered-models.json" /etc/claude-code/managed-settings.d/private-claude-code-models.json
    install -o root -g root -m 0644 "$configuration/model-discovery.json" "$feature_data_dir/"
fi
install -o root -g root -m 0644 "$configuration/hosts-policy" "$feature_data_dir/"
install -D -o root -g root -m 0755 "$feature_dir/check-backend.sh" /usr/local/bin/private-claude-code-check-backend
install -D -o root -g root -m 0755 "$feature_dir/read-backend-key.js" /usr/local/bin/private-claude-code-read-backend-key
install -D -o root -g root -m 0755 "$feature_dir/apply-hosts.sh" /usr/local/bin/private-claude-code-apply-hosts

claude_version="${VERSION:-latest}"
printf '%s\n' "Installing Claude Code CLI ($claude_version)..."
npm install -g "@anthropic-ai/claude-code@$claude_version"
claude --version

printf '%s\n' "$claude_version" > "$feature_data_dir/version"
chmod 644 "$feature_data_dir/version"
install -D -m 755 "$feature_dir/install-extension.sh" /usr/local/bin/private-claude-code-install-extension
install -D -m 755 "$feature_dir/discover-models.sh" /usr/local/bin/private-claude-code-discover-models
