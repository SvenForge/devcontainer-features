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

## Requirements

The Node.js Feature supplies Node.js and npm automatically. Use a base image supported by that Feature. [Node.js Feature OS support](https://github.com/devcontainers/features/tree/main/src/node#os-support)
