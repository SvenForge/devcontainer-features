#!/bin/sh
set -eu

picker="$(node <<'NODE'
const { execSync } = require("node:child_process");
const { readFileSync } = require("node:fs");

async function discoverModels() {
    const settings = JSON.parse(readFileSync("/etc/claude-code/managed-settings.json", "utf8"));
    const backendUrl = settings.env?.ANTHROPIC_BASE_URL;
    if (!backendUrl) return;

    const modelsUrl = new URL(backendUrl);
    modelsUrl.pathname = modelsUrl.pathname.replace(/\/+$/, "") + "/v1/models";

    const authToken = process.env.ANTHROPIC_AUTH_TOKEN;
    const apiKey = process.env.ANTHROPIC_API_KEY;
    // Use the same credential helper as Claude Code for .env and DOTENV_FILE.
    const helperKey = !authToken && !apiKey && settings.apiKeyHelper
        ? execSync(settings.apiKeyHelper, { encoding: "utf8", stdio: ["ignore", "pipe", "ignore"] }).trim()
        : "";

    const headers = { "anthropic-version": "2023-06-01" };
    if (authToken || helperKey) headers.Authorization = "Bearer " + (authToken || helperKey);
    if (apiKey || helperKey) headers["x-api-key"] = apiKey || helperKey;

    const response = await fetch(modelsUrl, {
        headers,
        redirect: "error",
        signal: AbortSignal.timeout(5000),
    });
    if (!response.ok) {
        console.error("WARNING: Claude Code model discovery returned HTTP " + response.status + ".");
        return;
    }

    const { data } = await response.json();
    const ids = new Set(data.map(entry => entry?.id).filter(id => typeof id === "string" && id.trim()));
    const options = Array.from(ids, model => ({ model }));
    const picker = options.length ? { modelPicker: { options, replaceBuiltInOptions: true } } : {};
    console.log(JSON.stringify(picker, null, 2));
}

discoverModels().catch(() => {
    console.error("WARNING: Could not discover Claude Code backend models.");
    process.exitCode = 1;
});
NODE
)" || exit 0

[ -n "$picker" ] || exit 0

# Only the managed file write needs root when running as a non-root user.
if [ "$(id -u)" -eq 0 ]; then
    set --
else
    set -- sudo -n
fi

if ! printf '%s\n' "$picker" | "$@" /bin/sh -eu -c '
    destination=/etc/claude-code/managed-settings.d/private-claude-code-models.json
    temporary="$(mktemp "$destination.XXXXXX")"
    trap "rm -f -- \"$temporary\"" EXIT
    cat > "$temporary"
    chmod 0644 "$temporary"
    mv -f -- "$temporary" "$destination"
'; then
    printf '%s\n' 'WARNING: Could not write the managed Claude Code model picker.' >&2
fi
