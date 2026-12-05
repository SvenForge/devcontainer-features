# [Dev Container Features](https://gitlab.com/svenforge/devcontainer-features.git)

This repository contains the following [Dev Container Features](https://containers.dev/implementors/features/):

- `src/private-claude-code`: The Claude Code CLI feature


## Getting started

### Usage

To use this feature in your devcontainer, add it to your `devcontainer.json` file:

```json
"features": {
    "registry.gitlab.com/svenforge/devcontainer-features/private-claude-code:0": {}
}
```

The feature automatically depends on Node.js and will install it if not already present.

### Development

Use the [development repository](https://gitlab.com/sventerprise/devcontainer-features.git) to obtain development changes and contribute branches.

You can build and test the feature using the [dev container CLI](https://github.com/devcontainers/cli):

```bash
# Test the feature
devcontainer features test -f private-claude-code .

# Regenerate the feature's README.md after changing its devcontainer-feature.json or NOTES.md
devcontainer features generate-docs -p ./src -r registry.gitlab.com -n svenforge/devcontainer-features
```

The CI/CD pipeline of [svenforge/devcontainer-features](https://gitlab.com/svenforge/devcontainer-features) publishes new feature versions from `main` to its container registry.
Increase the `version` in `devcontainer-feature.json` to release a change.

## Documentation

<!-- toctree-start -->
_TODO: Link or add documentation._
<!-- toctree-end -->

## Contributing

_TODO: Explain how to ask questions, report problems, and propose changes._

### Maintainer

* [Sven Krummen](mailto:sven@nichtgerade.de) - @krum_sv

## License

Please see: [LICENSE.md](./LICENSE.md)

This repository is a fork of [anthropics/devcontainer-features](https://github.com/anthropics/devcontainer-features).
Parts originating from the upstream repository remain subject to its [license](https://github.com/anthropics/devcontainer-features/blob/main/LICENSE).
