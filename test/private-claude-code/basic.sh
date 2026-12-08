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

node <<'NODE'
const assert = require("node:assert/strict");
const settings = require("/etc/claude-code/managed-settings.json");

assert.equal(settings.env.ANTHROPIC_BASE_URL, "http://api.openai.com:48211/gateway");
assert.equal(typeof settings.apiKeyHelper, "string");
assert.deepEqual(settings.allowedProviders, ["customEndpoint"]);
NODE

hosts_before="$(cat /etc/hosts)"
/usr/local/bin/private-claude-code-apply-hosts
test "$(cat /etc/hosts)" = "$hosts_before"
test "$(getent ahostsv4 api.anthropic.com | awk 'NR == 1 {print $1}')" = "0.0.0.0"
test "$(getent ahostsv4 api.openai.com | awk 'NR == 1 {print $1}')" = "127.0.0.1"

node "$(dirname "$0")/test-backend.cjs"
