# [Dev Container Features](https://gitlab.com/svenforge/repo-template.git)

This repository contains the following [Dev Container Features](https://containers.dev/implementors/features/):

- `src/claude-code`: The Claude Code CLI feature


## Getting started

### Usage

To use this feature in your devcontainer, add it to your `devcontainer.json` file:

```json
"features": {
    "ghcr.io/anthropics/devcontainer-features/claude-code:1.0": {}
}
```

The feature automatically depends on Node.js and will install it if not already present.

### Development

Use the [development repository](https://gitlab.com/sventerprise/repo-template.git) to obtain development changes and contribute branches.

You can build and test the feature using the [dev container CLI](https://github.com/devcontainers/cli):

```bash
# Test the feature
devcontainer features test -f claude-code .

# Publish the feature
devcontainer feature publish -n anthropics/devcontainer-features .
```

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
