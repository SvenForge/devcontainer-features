#!/bin/sh
set -eu

if [ "$(id -u)" -ne 0 ]; then
    if ! command -v sudo >/dev/null 2>&1; then
        printf '%s\n' 'ERROR: Private Claude Code needs root or noninteractive sudo to update /etc/hosts.' >&2
        exit 1
    fi
    exec sudo -n -- /usr/local/bin/private-claude-code-apply-hosts
fi

updated_hosts="$(mktemp)"
trap 'rm -f "$updated_hosts"' EXIT

awk '
    BEGIN {
        begin = "# BEGIN Private Claude Code host blacklist"
        end = "# END Private Claude Code host blacklist"
    }
    FILENAME == ARGV[1] {
        if (FNR == 1) {
            backend = $3
        } else {
            blocked[$2] = 1
            order[++count] = $2
        }
        next
    }
    $0 == begin { managed = 1; next }
    $0 == end { managed = 0; next }
    managed { next }
    {
        line = $0
        sub(/#.*/, "", line)
        field_count = split(line, fields)
        for (i = 2; i <= field_count; i++) {
            alias = tolower(fields[i])
            host = alias
            sub(/\.$/, "", host)
            address = fields[1]
            sink = (address == "0.0.0.0" || address == "::")

            if ((host in blocked && !sink) || (host == backend && sink)) {
                printf "ERROR: Conflicting /etc/hosts mapping for %s. Update the devcontainer host configuration.\n", alias > "/dev/stderr"
                conflict = 1
            }
            if (address == "0.0.0.0") {
                mapped[alias] = 1
            }
        }
        print
    }
    END {
        if (managed) {
            print "ERROR: Incomplete Private Claude Code blacklist block in /etc/hosts." > "/dev/stderr"
        }
        if (conflict || managed) {
            exit 1
        }
        print begin
        for (i = 1; i <= count; i++) {
            host = order[i]
            if (!(host in mapped)) {
                printf "0.0.0.0\t%s\n", host
            }
        }
        print end
    }
' /usr/local/share/private-claude-code/hosts-policy /etc/hosts > "$updated_hosts"

# Docker mounts /etc/hosts as a file, so keep its inode.
if ! cmp -s "$updated_hosts" /etc/hosts; then
    cat "$updated_hosts" > /etc/hosts
fi
