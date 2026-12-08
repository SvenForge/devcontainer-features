const { parseBackendUrl, isWithinBackend } = require("./backend-url.cjs");

function checkBackend() {
    const { env } = require("/etc/claude-code/managed-settings.json");
    if (!env.ANTHROPIC_BASE_URL) {
        return "Set backendUrl in the Private Claude Code Feature and rebuild the devcontainer.";
    }

    const disabledValues = new Set(["", "0", "false", "no", "off"]);
    const alternateProvider = Object.keys(env).find((name) =>
        name.startsWith("CLAUDE_CODE_USE_") &&
        !disabledValues.has((process.env[name] || "").trim().toLowerCase())
    );
    if (alternateProvider) {
        return "Disable " + alternateProvider + " to use the configured backendUrl.";
    }

    const backend = parseBackendUrl(env.ANTHROPIC_BASE_URL);
    if (!isWithinBackend(parseBackendUrl(process.env.ANTHROPIC_BASE_URL), backend)) {
        return "Use the configured backendUrl or an API subpath on the same origin.";
    }
}

let message;
try {
    message = checkBackend();
} catch {
    message = "Check that ANTHROPIC_BASE_URL is a valid base URL and that backendUrl is configured in the Feature.";
}
if (message) {
    console.error(message);
    process.exitCode = 2;
}
