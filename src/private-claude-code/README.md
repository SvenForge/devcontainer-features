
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
| backendUrl | Base URL of the Anthropic-compatible backend allowed for Claude Code. | string | - |
| defaultModel | Backend model ID to use as Default when configured. Defaults to the first model that passes the discovery filter. | string | - |
| modelFilterRegex | JavaScript regular expression for discovered model IDs shown in the picker. An empty value includes every discovered model. | string | - |

# Using Claude Code in devcontainers

## Version

Set `version` to a release published for both the CLI and the VS Code extension. The CLI installs during the build for both VS Code and `devcontainer` CLI users. The extension installs when VS Code attaches. The default `latest` installs the latest release of each.

```json
"features": {
    "registry.gitlab.com/svenforge/devcontainer-features/private-claude-code:0": {
        "version": "2.1.311",
        "backendUrl": "https://gateway.example.com",
        "defaultModel": "alias-chat",
        "modelFilterRegex": "^alias-"
    }
}
```

## Backend model discovery

With `backendUrl` set, the startup hook queries the backend's `/v1/models` endpoint at startup and once a minute. It rereads `ANTHROPIC_AUTH_TOKEN` or `ANTHROPIC_API_KEY` from the workspace `.env` on each poll, including quoted values. Set `DOTENV_FILE` to use a different file.

Set `defaultModel` to the backend model ID to use as Default in new sessions. When omitted, the first discovered model that passes the filter becomes the default. Use `modelFilterRegex` to filter discovered IDs with a JavaScript regular expression such as `^alias-`. Omit the filter to include every discovered model.

The picker shows a waiting entry until discovery finds a matching model. Reopen `/model` after a refresh to see the current list and select a model. Model discovery requires Claude Code 2.1.242 or later.

The `vscode` user in `mcr.microsoft.com/devcontainers/base:ubuntu` already has passwordless `sudo`. For custom images, automatic discovery needs a remote user running as root or with passwordless `sudo` to write the system-wide picker. Use `--model <id>` to choose a model manually if the remote user lacks that access.

## Requirements

The Node.js Feature supplies Node.js and npm automatically. Use a base image supported by that Feature. [Node.js Feature OS support](https://github.com/devcontainers/features/tree/main/src/node#os-support)

## Backend and network safeguards

Set `backendUrl` to the HTTP(S) base URL of your Anthropic-compatible backend and rebuild the devcontainer. Supply the backend credential in the workspace `.env`. Configure a backend before starting a Claude Code model session.

On each container start, including Docker restarts, the Feature maps known public LLM and telemetry hosts to `0.0.0.0` in `/etc/hosts`. A configured backend is exempt if its hostname is on the list. Startup requires a writable hosts file and either root or noninteractive `sudo`. Resolve any conflicting Docker host mappings reported at startup.

The hosts file covers clients that use the container's resolver. The managed prompt hook checks the configured origin and base path. Apply any redirect policy at the gateway. Claude Code v2.1.285 and later also enforce the managed provider policy, and v2.1.295 and later block prompts on hook errors or timeouts.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/SvenForge/devcontainer-features/blob/main/src/private-claude-code/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
