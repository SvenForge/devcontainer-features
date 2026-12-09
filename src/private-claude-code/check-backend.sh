#!/bin/sh
set -eu

node <<'NODE'
function deny(message) {
    console.error(message);
    process.exit(2);
}

try {
    const { env } = require("/etc/claude-code/managed-settings.json");
    if (!env.ANTHROPIC_BASE_URL) {
        deny("Set backendUrl in the Private Claude Code Feature and rebuild the devcontainer.");
    }

    const disabled = new Set(["", "0", "false", "no", "off"]);
    const alternateProvider = Object.keys(env).find((name) =>
        name.startsWith("CLAUDE_CODE_USE_") &&
        !disabled.has((process.env[name] || "").trim().toLowerCase())
    );
    if (alternateProvider) {
        deny("Disable " + alternateProvider + " to use the configured backendUrl.");
    }

    const value = process.env.ANTHROPIC_BASE_URL;
    const url = new URL(value);
    const backend = new URL(env.ANTHROPIC_BASE_URL);
    const basePath = backend.pathname.replace(/\/+$/, "");
    if (!/^https?:\/\/[^/]/i.test(value) || /[\s\\?#]/.test(value) ||
        url.username || url.password || /%2f|%5c/i.test(url.pathname) ||
        url.origin !== backend.origin ||
        (url.pathname !== basePath && !url.pathname.startsWith(basePath + "/"))) {
        deny("Use the configured backendUrl or an API subpath on the same origin.");
    }
} catch {
    deny("Check that ANTHROPIC_BASE_URL is a valid base URL and that backendUrl is configured in the Feature.");
}
NODE
