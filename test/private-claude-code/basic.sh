#!/bin/bash

set -e

# Test if Claude CLI is installed
if ! command -v claude &> /dev/null; then
    echo "claude command not found"
    exit 1
fi

claude_version="$(claude --version)"
if [ "${claude_version%% *}" != "2.1.311" ]; then
    printf 'Expected Claude Code 2.1.311, got %s\n' "$claude_version"
    exit 1
fi

echo "Claude CLI installation test passed!"

hosts_before="$(cat /etc/hosts)"
/usr/local/bin/private-claude-code-apply-hosts
test "$(cat /etc/hosts)" = "$hosts_before"
test "$(getent ahostsv4 api.anthropic.com | awk 'NR == 1 {print $1}')" = "0.0.0.0"
test "$(getent ahostsv4 api.openai.com | awk 'NR == 1 {print $1}')" = "127.0.0.1"

node - "$@" <<'NODE'
const assert = require("node:assert/strict");
const { execFile, spawnSync } = require("node:child_process");
const dns = require("node:dns/promises");
const { once } = require("node:events");
const fs = require("node:fs");
const http = require("node:http");
const os = require("node:os");
const path = require("node:path");
const { promisify } = require("node:util");

const [configuredDefault, ...filteredModels] = process.argv.slice(2);
const backendModels = ["qwen/test-instruct", "alias-instruct", "alias-chat"];
const pickerModels = filteredModels.length ? filteredModels : backendModels;
const model = configuredDefault || pickerModels[0];
const settings = require("/etc/claude-code/managed-settings.json");
assert.equal(settings.env.ANTHROPIC_BASE_URL, "http://api.openai.com:48211/gateway");
assert.equal(typeof settings.apiKeyHelper, "string");
assert.deepEqual(settings.allowedProviders, ["customEndpoint"]);
assert.equal(settings.env.ANTHROPIC_DEFAULT_MODEL, configuredDefault || "backend-models-unavailable");
assert.deepEqual(settings.modelPicker, {
    options: [{ model: "default", label: "Waiting for backend models" }],
    replaceBuiltInOptions: true
});
const pickerPath = "/etc/claude-code/managed-settings.d/private-claude-code-models.json";
assert.deepEqual(require(pickerPath), {});


const backend = new URL(settings.env.ANTHROPIC_BASE_URL);
const run = promisify(execFile);

function testPromptHook() {
    const { command, onFailure } = settings.hooks.UserPromptSubmit[0].hooks[0];
    assert.equal(onFailure, "block");

    const checks = [
        [backend.href, "0", 0],
        [backend.href + "/team", "0", 0],
        ["", "0", 2],
        ["invalid URL", "0", 2],
        ["http://localhost:" + backend.port + backend.pathname, "0", 2],
        [backend.href + "-sibling", "0", 2],
        [backend.href, "1", 2]
    ];
    for (const [url, bedrock, expectedStatus] of checks) {
        const result = spawnSync("sh", ["-c", command], {
            env: {
                ...process.env,
                ...settings.env,
                ANTHROPIC_BASE_URL: url,
                CLAUDE_CODE_USE_BEDROCK: bedrock
            },
            input: "{}",
            encoding: "utf8"
        });
        assert.equal(result.status, expectedStatus, result.stderr || url);
    }
    console.log("Managed hook accepted the backend and its subpaths and rejected invalid configurations.");
}

async function testGateway() {
    const addresses = await dns.lookup(backend.hostname, { all: true });
    assert.ok(addresses.every(({ address }) => address === "127.0.0.1"), "Expected the fixture gateway on loopback");

    const stateDir = fs.mkdtempSync(path.join(os.tmpdir(), "claude-backend-test-"));
    const dotenvFile = path.join(stateDir, "credentials.env");
    const apiKey = "fixture-backend-token";
    fs.writeFileSync(dotenvFile, 'export ANTHROPIC_AUTH_TOKEN = "' + apiKey + '"\n', { mode: 0o600 });

    const reply = "The mock backend received the prompt.";
    const messagesRoute = backend.pathname + "/v1/messages";
    const modelsRoute = backend.pathname + "/v1/models";
    let messages = 0;
    const server = http.createServer(async (request, response) => {
        const pathname = request.url.split("?")[0];
        const discovery = request.method === "GET" && pathname === modelsRoute;
        const prompt = request.method === "POST" && pathname === messagesRoute;
        if (!discovery && !prompt) {
            response.writeHead(404).end();
            return;
        }

        if (request.headers.authorization !== "Bearer " + apiKey && request.headers["x-api-key"] !== apiKey) {
            response.writeHead(401).end();
            return;
        }
        if (discovery) {
            response.writeHead(200, { "Content-Type": "application/json" });
            response.end(JSON.stringify({ data: backendModels.map(id => ({ id })) }));
            return;
        }

        const body = [];
        for await (const chunk of request) body.push(chunk);
        if (JSON.parse(Buffer.concat(body).toString("utf8")).model !== model) {
            response.writeHead(400).end("Expected the backend default model.");
            return;
        }
        messages++;

        const message = {
            id: "msg_backend_fixture",
            type: "message",
            role: "assistant",
            model,
            content: [],
            stop_reason: null,
            stop_sequence: null,
            usage: { input_tokens: 1, output_tokens: 0 }
        };
        response.writeHead(200, { "Content-Type": "text/event-stream" });
        for (const event of [
            { type: "message_start", message },
            { type: "content_block_start", index: 0, content_block: { type: "text", text: "" } },
            { type: "content_block_delta", index: 0, delta: { type: "text_delta", text: reply } },
            { type: "content_block_stop", index: 0 },
            { type: "message_delta", delta: { stop_reason: "end_turn", stop_sequence: null }, usage: { output_tokens: 8 } },
            { type: "message_stop" }
        ]) {
            response.write("event: " + event.type + "\ndata: " + JSON.stringify(event) + "\n\n");
        }
        response.end();
    });

    try {
        server.listen(Number(backend.port), "127.0.0.1");
        await once(server, "listening");
        const env = {
            PATH: process.env.PATH,
            DOTENV_FILE: dotenvFile,
            CLAUDE_CONFIG_DIR: path.join(stateDir, "config"),
            CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC: "1",
            HTTP_PROXY: "http://127.0.0.1:1",
            HTTPS_PROXY: "http://127.0.0.1:1",
            NO_PROXY: backend.hostname
        };
        await run("/usr/local/bin/private-claude-code-discover-models", ["--refresh"], { cwd: stateDir, env });
        const discovered = JSON.parse(fs.readFileSync(pickerPath, "utf8"));
        assert.equal(discovered.env.ANTHROPIC_DEFAULT_MODEL, model);
        assert.deepEqual(discovered.modelPicker.options, pickerModels.map(model => ({ model })));

        const { stdout } = await run("claude", ["-p", "Say hello.", "--tools", ""], {
            cwd: stateDir,
            env,
            timeout: 45000
        });
        assert.ok(stdout.includes(reply), stdout);
        assert.ok(messages > 0, "Claude must send the prompt beneath backendUrl");
        console.log(reply);
    } finally {
        server.close();
        fs.rmSync(stateDir, { recursive: true, force: true });
    }
}

testPromptHook();
testGateway().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
NODE
