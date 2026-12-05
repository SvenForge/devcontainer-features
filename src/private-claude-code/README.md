
# Private Claude Code (private-claude-code)

Installs Claude Code with a private backend setup.

## Example Usage

```json
"features": {
    "registry.gitlab.com/svenforge/devcontainer-features/private-claude-code:0": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Claude Code CLI and VS Code extension version (latest or an exact release). | string | latest |

# Using Claude Code in devcontainers

## Version

Set `version` to a release published for both the CLI and the VS Code extension. The CLI installs during the build, and the extension installs when VS Code attaches. The default `latest` installs the latest release of each.

```json
"features": {
    "registry.gitlab.com/svenforge/devcontainer-features/private-claude-code:0": {
        "version": "2.1.311"
    }
}
```

## Requirements

This feature requires Node.js and npm to be available in the container. You need to either:

1. Use a base container image that includes Node.js, or
2. Add the Node.js feature to your devcontainer.json
3. Let this feature attempt to install Node.js automatically (best-effort, works on Debian/Ubuntu, Alpine, Fedora, RHEL, and CentOS)

Note: When auto-installing Node.js, a compatible LTS version (Node.js 18.x) will be used.

## Recommended configuration

For most setups, we recommend explicitly adding both features:

```json
"features": {
    "ghcr.io/devcontainers/features/node:1": {},
    "registry.gitlab.com/svenforge/devcontainer-features/private-claude-code:0": {}
}
```

## Using with containers that already have Node.js

If your container already has Node.js installed (for example, a container based on a Node.js image or one using nvm), you can use the Claude Code feature directly without adding the Node.js feature:

```json
"features": {
    "registry.gitlab.com/svenforge/devcontainer-features/private-claude-code:0": {}
}
```

## Using with nvm

When using with containers that have nvm pre-installed, you can use the Claude Code feature directly, and it will use the existing Node.js installation.



---

_Note: This file was auto-generated from the [devcontainer-feature.json](devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
