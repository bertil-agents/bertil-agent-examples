#!/bin/bash

# -e: exit as soon as a command fails
# -u: treat unset variables as an error instead of an empty string
# -o pipefail: a pipeline fails if any command in it fails, not just the last one
set -euo pipefail

# Build from this script's folder, so it works from anywhere
cd "$(dirname "$0")"

docker build --tag bertil-docker-basic-personal-oauth-token:latest .
