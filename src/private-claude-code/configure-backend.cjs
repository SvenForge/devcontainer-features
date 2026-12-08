const fs = require("node:fs");
const path = require("node:path");
const { parseBackendUrl } = require("./backend-url.cjs");
const settings = require("./managed-settings.json");

const [outputDir, backendUrl] = process.argv.slice(2);
let backendHost = "";
if (backendUrl) {
    let url;
    try {
        url = parseBackendUrl(backendUrl);
    } catch {
        console.error("ERROR: Set backendUrl to an absolute HTTP(S) base URL without credentials, a query, a fragment, or encoded path separators.");
        process.exit(1);
    }
    backendHost = url.hostname.replace(/\.$/, "");
    settings.env.ANTHROPIC_BASE_URL = backendUrl;
    settings.allowedProviders = [url.host === "api.anthropic.com" ? "anthropic" : "customEndpoint"];
} else {
    delete settings.apiKeyHelper;
    delete settings.env.CLAUDE_CODE_API_KEY_HELPER_TTL_MS;
    settings.allowedProviders = [];
}

const blockedHosts = fs.readFileSync(path.join(__dirname, "blocked-hosts.txt"), "utf8")
    .trim()
    .split("\n")
    .filter((host) => host !== backendHost);
const hostsPolicy = ["# backend " + backendHost, ...blockedHosts.map((host) => "0.0.0.0\t" + host)];

fs.writeFileSync(path.join(outputDir, "hosts-policy"), hostsPolicy.join("\n") + "\n");
fs.writeFileSync(path.join(outputDir, "managed-settings.json"), JSON.stringify(settings, null, 2) + "\n");
