#!/bin/sh
set -eu

if [ "${REMOTE_CONTAINERS:-}" != true ] && [ -z "${VSCODE_IPC_HOOK_CLI:-}" ]; then
    exit 0
fi

version="$(cat /usr/local/share/private-claude-code/version)"
extension=anthropic.claude-code
if [ "$version" != latest ]; then
    extension="$extension@$version"
fi

if [ -n "${VSCODE_IPC_HOOK_CLI:-}" ]; then
    for cli in code code-insiders; do
        if command -v "$cli" >/dev/null 2>&1; then
            exec "$cli" --install-extension "$extension" --force
        fi
    done
fi

# The attach hook may run outside the integrated terminal. Find the launcher
# alongside the running server's Node.js binary, including on shared volumes.
for process_executable in /proc/[0-9]*/exe; do
    [ -O "${process_executable%/exe}" ] || continue
    executable="$(readlink "$process_executable" 2>/dev/null)" || continue
    case "$executable" in
        */node)
            for cli in "${executable%/node}"/bin/code-server "${executable%/node}"/bin/code-server-insiders; do
                if [ -x "$cli" ]; then
                    exec "$cli" --install-extension "$extension" --force
                fi
            done
            ;;
    esac
done

printf '%s\n' 'ERROR: Could not find the VS Code Server to install the Claude Code extension.' >&2
exit 1
