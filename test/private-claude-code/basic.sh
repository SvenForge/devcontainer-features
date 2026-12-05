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
const { env } = require("/etc/claude-code/managed-settings.json");

assert.equal(env.ANTHROPIC_BASE_URL, "https://gateway.example.com");
NODE

echo "Claude Code backend URL test passed!"
exit 0
