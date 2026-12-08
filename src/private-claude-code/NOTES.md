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

With `backendUrl` set, the startup hook queries the backend's `/v1/models` endpoint. Set `ANTHROPIC_AUTH_TOKEN` in the workspace `.env`, or use `DOTENV_FILE` to point to a different file. Select a discovered model with `/model` on Claude Code 2.1.242 or later. The hook needs root or passwordless `sudo` to write the managed picker.

## Requirements

The Node.js Feature supplies Node.js and npm automatically. Use a base image supported by that Feature. [Node.js Feature OS support](https://github.com/devcontainers/features/tree/main/src/node#os-support)
