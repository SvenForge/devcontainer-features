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
'

# Report results
reportResults
