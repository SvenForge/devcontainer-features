
# Private Claude Code (private-claude-code)

Installs Claude Code with a private backend setup.

## Example Usage

```json
"features": {
    "ghcr.io/SvenForge/devcontainer-features/private-claude-code:0": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Claude Code CLI and VS Code extension version (latest or an exact release). | string | latest |
| backendUrl | Base URL of an Anthropic-compatible backend for Claude Code. | string | - |

# Using Claude Code in devcontainers

## Version

Set `version` to a release published for both the CLI and the VS Code extension. The CLI installs during the build for both VS Code and `devcontainer` CLI users. The extension installs when VS Code attaches. The default `latest` installs the latest release of each.

```json
"features": {
    "registry.gitlab.com/svenforge/devcontainer-features/private-claude-code:0": {
        "version": "2.1.311"
    }
}
```

## Backend model discovery

With `backendUrl` set, the startup hook queries the backend's `/v1/models` endpoint at startup and once a minute. It rereads `ANTHROPIC_AUTH_TOKEN` from the workspace `.env` on each poll. Set `DOTENV_FILE` to use a different file. Select a discovered model with `/model` on Claude Code 2.1.242 or later.

The `vscode` user in `mcr.microsoft.com/devcontainers/base:ubuntu` already has passwordless `sudo`. For custom images, automatic discovery needs a remote user running as root or with passwordless `sudo` to write the system-wide picker. Use `--model <id>` to choose a model manually if the remote user lacks that access.

## Requirements

The Node.js Feature supplies Node.js and npm automatically. Use a base image supported by that Feature. [Node.js Feature OS support](https://github.com/devcontainers/features/tree/main/src/node#os-support)


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/SvenForge/devcontainer-features/blob/main/src/private-claude-code/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
