# Description

A simple example of running a Bertil Agent in a Docker container, using a personal Claude token.

The image is based on Alpine Linux and contains Java, Node, git, the Claude Code CLI,
the agent jar and `claude-settings.json`. Each container is one agent on its own random
port between 20000 and 29999.

The token is tied to your Claude subscription (Pro, Max, Team or Enterprise),
so usage counts against your plan instead of being billed per API call.

> **Only for your own local testing.** Under Claude Code's terms, deployed
> agents should use an API key (see `docker-basic-api-key`). A personal
> plan credential must not be used for agents that serve others.

# Step by step guide

1. Make sure Docker is running.

2. Build the image:

   ```
   ./create_image_basic.sh
   ```

3. Generate a long-lived (1 year) token for your Claude account:

   ```
   claude setup-token
   ```

   Follow the login flow. When it finishes, it prints your OAuth token.

4. Save the token in a file named `secret.personal-oauth-token` in this folder:

   ```
   printf '%s' 'sk-ant-oat01-...' > secret.personal-oauth-token
   ```

   Files named `secret.*` are ignored by git, so the token is never committed.

5. Start a container:

   ```
   ./create_container_basic.sh
   ```

   It prints the container name and port, for example
   `bertil-docker-basic-personal-oauth-token-25823` on `http://localhost:25823`.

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
   docker logs --follow bertil-docker-basic-personal-oauth-token-25823
   docker rm --force bertil-docker-basic-personal-oauth-token-25823
   ```
