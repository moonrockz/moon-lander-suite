#!/bin/sh
set -eu
# Keep a CI validation run separate from the contributor's project list.
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
export HOME="$scratch" XDG_CONFIG_HOME="$scratch/config" XDG_DATA_HOME="$scratch/data" XDG_STATE_HOME="$scratch/state" XDG_CACHE_HOME="$scratch/cache"
mission-control project add . --instance suite-validation
mission-control workflow validate --instance suite-validation
