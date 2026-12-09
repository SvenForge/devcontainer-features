#!/bin/bash

set -e

exec bash "$(dirname "$0")/basic.sh" "alias-chat" "alias-instruct" "alias-chat"
