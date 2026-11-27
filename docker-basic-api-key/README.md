# Description

A simple example of running a Bertil Agent in a Docker container, using an Anthropic API key.

The image is based on Alpine Linux and contains Java, Node, git, the Claude Code CLI,
the agent jar and `claude-settings.json`. Each container is one agent on its own random
port between 20000 and 29999.

Usage is billed per API call to the Anthropic Console account that owns the key.

# Step by step guide

1. Make sure Docker is running.

2. Build the image:

   ```
   ./create_image_basic.sh
   ```

3. Create an API key at https://console.anthropic.com/settings/keys

4. Save the key in a file named `secret.anthropic` in this folder:

   ```
   printf '%s' 'sk-ant-api03-...' > secret.anthropic
   ```

   Files named `secret.*` are ignored by git, so the key is never committed.

5. Start a container:

   ```
   ./create_container_basic.sh
   ```

   It prints the container name and port, for example
   `bertil-docker-basic-api-key-25823` on `http://localhost:25823`.

6. Talk to the agent, using the port from step 5:

   ```
   URL="http://localhost:25823/?rid=00000000-0000-0000-0000-000000000000&method="
   AUTH="Authorization: Bearer password1234"

   curl -H "$AUTH" "${URL}status"
   curl -H "$AUTH" -X POST -d '{"text": "Hey, how are you?"}' "${URL}input"
   curl -H "$AUTH" -X POST "${URL}output"
   ```

   Wait until `status` says `CLAUDE_IDLE` before sending `input`, and again before
   reading `output`, or the newest answer is not there yet.

7. Follow the logs, or stop and remove the container:

   ```
   docker logs --follow bertil-docker-basic-api-key-25823
   docker rm --force bertil-docker-basic-api-key-25823
   ```
