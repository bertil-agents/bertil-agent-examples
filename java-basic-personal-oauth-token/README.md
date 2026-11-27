# Description

A simple example of starting a Bertil Agent using Java and a personal Claude token.

The token is tied to your Claude subscription (Pro, Max, Team or Enterprise),
so usage counts against your plan instead of being billed per API call.

> **Only for your own local testing.** Under Claude Code's terms, deployed
> agents should use an API key (see `java-basic-api-key`). A personal
> plan credential must not be used for agents that serve others.

# Step by step guide

1. Generate a long-lived (1 year) token for your Claude account:

   ```
   claude setup-token
   ```

   Follow the login flow. When it finishes, it prints your OAuth token.

2. Save the token in a file named `secret.personal-oauth-token` in this folder:

   ```
   printf '%s' 'sk-ant-oat01-...' > secret.personal-oauth-token
   ```

   Files named `secret.*` are ignored by git, so the token is never committed.

3. Start the agent:

   ```
   bash start.sh
   ```

   The script picks a random port between 20000 and 29999, starts the agent,
   waits for Claude to be ready, then sends an `input`, a `status` and an
   `output` request.

4. Stop the agent with Ctrl+C.
