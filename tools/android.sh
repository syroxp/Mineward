#!/bin/sh
set -eu
exec "$(dirname "$0")/android-armv7.sh" "$@"
