#!/bin/bash

set -e

# Optional: Import test library
source dev-container-features-test-lib

# Feature-specific tests
check "node version" node --version
check "npm version" npm --version
check "claude cli installed" command -v claude
check "claude version" claude --version
check "default Claude Code authentication" node -e '
    const assert = require("node:assert/strict");
    const settings = require("/etc/claude-code/managed-settings.json");

    assert.equal(settings.apiKeyHelper, undefined);
    assert.deepEqual(settings.allowedProviders, []);
'

check "default host blacklist" node -e '
    const assert = require("node:assert/strict");
    const fs = require("node:fs");
    const { spawnSync } = require("node:child_process");
    const settings = require("/etc/claude-code/managed-settings.json");

    const policy = fs.readFileSync("/usr/local/share/private-claude-code/hosts-policy", "utf8").trim().split("\n").slice(1);
    const hosts = fs.readFileSync("/etc/hosts", "utf8").split("\n");
    assert.equal(policy.length, 69);
    for (const mapping of policy) {
        assert.ok(hosts.includes(mapping), mapping);
    }

    const { command } = settings.hooks.UserPromptSubmit[0].hooks[0];
    const result = spawnSync("sh", ["-c", command], {
        env: { ...process.env, ANTHROPIC_BASE_URL: "http://127.0.0.1" },
        encoding: "utf8"
    });
    assert.equal(result.status, 2, result.stderr);
'

# Report results
reportResults
