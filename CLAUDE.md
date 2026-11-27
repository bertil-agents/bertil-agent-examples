# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

Examples of running a Bertil Agent. Bertil Agent is a separate project (a Java 17 program) that turns the Claude Code CLI (`claude --print`, not the Agent SDK) into an agent other systems talk to over HTTP: one agent, one ongoing conversation, one prompt at a time, built for ephemeral containers. It is a proof of concept, so its API and configuration may change.

This repo has no source code to build. Each example folder ships a prebuilt, self-contained release jar (`bertil_agent_<version>.jar`) plus a `start.sh` that configures and runs it. `docker-basic-api-key` is the exception: `create_image_basic.sh` builds an Alpine image (from `Dockerfile` and `image_data/`), and `create_container_basic.sh` starts a detached container with the same `BERTIL_AGENT_*` settings, passing `ANTHROPIC_API_KEY` by name so the key stays off the command line. It sends no requests itself. `docker-basic-personal-oauth-token` is the same with `CLAUDE_CODE_OAUTH_TOKEN` instead; keep the two Docker examples identical apart from the credential and image/container names. `wip/` holds unfinished examples.

## Running an example

```
cd java-basic-api-key   # or java-basic-personal-oauth-token
bash start.sh
```

Requires Java, `curl`, and the `claude` CLI on the PATH. It does not exit on its own: it waits on the Java process until Ctrl+C. When running it non-interactively, put it in the background and kill it after the requests finish; the script's `EXIT` trap stops the agent.

There are no tests or linters. `bash -n start.sh` is the only static check. Every run uses real Claude usage, billed to whichever credential Claude Code authenticates with.

## How an example works

The agent is configured entirely through environment variables that `start.sh` exports before launching the jar. The server does not start when a required one is missing or invalid.

- Required: `BERTIL_AGENT_WEBSERVER_PORT`, `BERTIL_AGENT_WEBSERVER_AUTH_TOKEN`, `BERTIL_AGENT_WEBSERVER_CORS_ALLOWED_ORIGIN` (one `http(s)://` origin including port, no `*`), `BERTIL_AGENT_DESCRIPTION`, `BERTIL_AGENT_MODEL_NAME`, `BERTIL_AGENT_MODEL_EFFORT`.
- Optional: `BERTIL_AGENT_INITIAL_PROMPT` (first message of the conversation), `BERTIL_AGENT_STARTUP_COMMAND_1` … `_50` (run once through `sh`, in number order; gaps are fine; a failure is logged and the next one still runs). Every command line and its output is logged, so reference secrets as `$NAME`, never by value.
- Exactly one Claude credential, read from a `secret.*` file in the example folder. This is the only difference between the two Java examples:
  - `java-basic-api-key`: `secret.anthropic` → `ANTHROPIC_API_KEY` (wins over any machine login when set)
  - `java-basic-personal-oauth-token`: `secret.personal-oauth-token` (from `claude setup-token`) → `CLAUDE_CODE_OAUTH_TOKEN`

Keep the two `start.sh` scripts identical apart from the credential lines.

The jar looks for `claude-settings.json` in its working directory, and only that file applies (the machine's personal Claude settings are skipped). It uses auto mode because no one can answer permission prompts. Every prompt, answer, command line and raw Claude Code JSON goes to stdout and `logs/<sessionID>.txt`.

### Lifecycle and status

`INITIALIZING` → `INITIALIZING_STARTUP_COMMANDS` → `CLAUDE_STARTING` (health check, or the initial prompt) → `CLAUDE_IDLE`. A prompt moves it to `CLAUDE_WORKING` and back to `CLAUDE_IDLE`. `CLAUDE_FAIL` means Claude Code did not work at startup; the server keeps running to show it.

### HTTP API

One URL, `http://localhost:$port/?rid=<any uuid>&method=<method>`. Every request needs `Authorization: Bearer <BERTIL_AGENT_WEBSERVER_AUTH_TOKEN>` (otherwise HTTP 401). All JSON response values are strings.

- `status` (GET or POST): version, description, model, effort, initial prompt, status, start time, total turns and cost.
- `input` (POST `{"text": "..."}`): returns `{"status":"CLAUDE_WORKING"}` at once and runs the prompt in the background. HTTP 400 unless the status is `CLAUDE_IDLE`.
- `output` (POST): `{"responses":[...]}`, every answer in the conversation, oldest first. A new answer has arrived when the list grows.
- `uptime`: `ok`.

The web server comes up before Claude is ready, so `start.sh` polls `status` until `CLAUDE_IDLE` before sending `input`. Calling `output` right after `input` returns only earlier answers.

## Credentials and terms

Per Anthropic's Claude Code terms, deployed agents should use an API key (or a cloud provider such as Bedrock/Vertex). A personal plan credential, like the OAuth token example, is only for your own local testing, never for agents serving others.

## Secrets

`secret.*` files and `logs/*.txt` are gitignored, and `.claude/settings.json` denies `Read(**/secret.*)`. Never read, print or copy secret files; only `start.sh` reads them at runtime. When copying an example folder, exclude `secret.*` and `logs/`.
