# Description

A simple example of starting a Bertil Agent using Java and an Anthropic API key.

Usage is billed per API call to the Anthropic Console account that owns the key.

# Step by step guide

1. Create an API key at https://console.anthropic.com/settings/keys

2. Save the key in a file named `secret.anthropic` in this folder:

   ```
   printf '%s' 'sk-ant-api03-...' > secret.anthropic
   ```

   Files named `secret.*` are ignored by git, so the key is never committed.

3. Start the agent:

   ```
   bash start.sh
   ```

   The script picks a random port between 20000 and 29999, starts the agent,
   waits for Claude to be ready, then sends an `input`, a `status` and an
   `output` request.

4. Stop the agent with Ctrl+C.
