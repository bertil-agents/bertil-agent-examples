#!/bin/bash

# -e: exit as soon as a command fails (e.g. secret.personal-oauth-token is missing)
# -u: treat unset variables as an error instead of an empty string
# -o pipefail: a pipeline fails if any command in it fails, not just the last one
set -euo pipefail

# Run from this script's folder, so secret.personal-oauth-token is found from anywhere
cd "$(dirname "$0")"

# Random port between 20000 and 29999
port=$((20000 + RANDOM % 10000))
name="bertil-docker-basic-personal-oauth-token-$port"

# Personal OAuth token from "claude setup-token", read from a local file so it never lands in the script.
# Exported and passed by name below (--env NAME without a value), so the token
# is not visible in the docker command line or the process list.
# Assign and export separately: "export X=$(cmd)" hides a failing cmd from -e
CLAUDE_CODE_OAUTH_TOKEN="$(cat secret.personal-oauth-token)"
export CLAUDE_CODE_OAUTH_TOKEN

args=(docker run --detach --init)
args+=(--name "$name")
args+=(--publish "$port:$port")

# Agent configuration
args+=(--env "BERTIL_AGENT_WEBSERVER_PORT=$port")
args+=(--env "BERTIL_AGENT_WEBSERVER_CORS_ALLOWED_ORIGIN=http://localhost:8080")
args+=(--env "BERTIL_AGENT_WEBSERVER_AUTH_TOKEN=password1234")
args+=(--env "BERTIL_AGENT_DESCRIPTION=Basic Bertil Agent")
args+=(--env "BERTIL_AGENT_MODEL_NAME=opus")
args+=(--env "BERTIL_AGENT_MODEL_EFFORT=medium")
args+=(--env "BERTIL_AGENT_INITIAL_PROMPT=Your name is Bertil-$port.")

args+=(--env CLAUDE_CODE_OAUTH_TOKEN)

# Print tool versions, joined with ; so a missing tool doesn't hide the others
args+=(--env "BERTIL_AGENT_STARTUP_COMMAND_1=cat /etc/alpine-release; node --version; git --version; claude --version; java --version")
# Claude authentication
args+=(--env "BERTIL_AGENT_STARTUP_COMMAND_2=claude auth status")

args+=(bertil-docker-basic-personal-oauth-token:latest)

"${args[@]}"

echo "Started $name on http://localhost:$port"
echo ""
echo "To follow the logs:"
echo "docker logs --follow $name"
echo ""
echo "To open a shell inside the container:"
echo "docker exec --interactive --tty $name sh"
echo ""
echo "To stop and remove the container:"
echo "docker rm --force $name"
