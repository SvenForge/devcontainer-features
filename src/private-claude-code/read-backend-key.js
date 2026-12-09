#!/usr/bin/env node

const { readFileSync } = require("node:fs");
const { parseEnv } = require("node:util");

let contents;
try {
    contents = readFileSync(process.env.DOTENV_FILE || ".env", "utf8");
} catch (error) {
    if (error.code === "ENOENT") process.exit(0);
    console.error("ERROR: Could not read the Private Claude Code credential file.");
    process.exit(1);
}

// Older Node releases still support the credential lines used by this feature.
const credentials = typeof parseEnv === "function" ? parseEnv(contents) : Object.fromEntries(
    Array.from(contents.matchAll(/^(ANTHROPIC_AUTH_TOKEN|ANTHROPIC_API_KEY)=(.*)$/gm),
        ([, name, value]) => [name, value.trim().replace(/^(['"])(.*)\1$/, "$2")])
);
const token = credentials.ANTHROPIC_AUTH_TOKEN || credentials.ANTHROPIC_API_KEY;
if (token) process.stdout.write(token);
