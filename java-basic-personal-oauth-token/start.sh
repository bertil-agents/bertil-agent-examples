#!/bin/bash

# -e: exit as soon as a command fails (e.g. secret.personal-oauth-token is missing)
# -u: treat unset variables as an error instead of an empty string
# -o pipefail: a pipeline fails if any command in it fails, not just the last one
set -euo pipefail

# Random port between 20000 and 29999
port=$((20000 + RANDOM % 10000))

# Agent configuration, passed to the Java process as environment variables
export BERTIL_AGENT_WEBSERVER_PORT="$port"
export BERTIL_AGENT_WEBSERVER_CORS_ALLOWED_ORIGIN="http://localhost:8080"
export BERTIL_AGENT_WEBSERVER_AUTH_TOKEN="password1234"
export BERTIL_AGENT_DESCRIPTION="Basic Bertil Agent"
export BERTIL_AGENT_MODEL_NAME="opus"
export BERTIL_AGENT_MODEL_EFFORT="medium"
export BERTIL_AGENT_INITIAL_PROMPT="Your name is Bertil-$port."

# Personal OAuth token from "claude setup-token", read from a local file so it never lands in the script
# Assign and export separately: "export X=$(cmd)" hides a failing cmd from -e
CLAUDE_CODE_OAUTH_TOKEN="$(cat secret.personal-oauth-token)"
export CLAUDE_CODE_OAUTH_TOKEN

# Show where the agent will be reachable
echo "Starting Bertil Agent on http://localhost:$port"

# Start the agent in the background so the script can send it a request,
# and stop it when the script exits (including Ctrl+C)
java -jar bertil_agent_3.jar &
java_pid=$!
trap 'kill "$java_pid" 2>/dev/null' EXIT

# Wait up to 60 seconds for Claude to finish the initial prompt and become idle
for _ in $(seq 60); do
  if curl --silent \
    --request POST \
    --header "Authorization: Bearer password1234" \
    --header "Content-Type: application/json" \
    --data '{}' \
    "http://localhost:$port/?rid=00000000-0000-0000-0000-000000000000&method=status" | grep --quiet CLAUDE_IDLE; then
    break
  fi
  sleep 1
done

# Send a first message to the agent
curl --silent --show-error \
  --request POST \
  --header "Authorization: Bearer password1234" \
  --header "Content-Type: application/json" \
  --data '{"text": "Hey, how are you?"}' \
  "http://localhost:$port/?rid=00000000-0000-0000-0000-000000000000&method=input"
echo ""

# Ask the agent for its current status
curl --silent --show-error \
  --request POST \
  --header "Authorization: Bearer password1234" \
  --header "Content-Type: application/json" \
  --data '{}' \
  "http://localhost:$port/?rid=00000000-0000-0000-0000-000000000000&method=status"
echo ""

# Ask the agent for its output
curl --silent --show-error \
  --request POST \
  --header "Authorization: Bearer password1234" \
  --header "Content-Type: application/json" \
  --data '{}' \
  "http://localhost:$port/?rid=00000000-0000-0000-0000-000000000000&method=output"
echo ""

# Keep running until the agent exits
wait "$java_pid"
