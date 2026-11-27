# Bertil Agent examples

A collection of examples showing how to run a Bertil Agent: the Claude Code CLI as an autonomous agent that other systems talk to over HTTP.

## Examples

| Example                                                                          | Authenticates with                       | Use for                     |
|----------------------------------------------------------------------------------|------------------------------------------|-----------------------------|
| [java-basic-api-key](java-basic-api-key/README.md)                               | Anthropic API key                        | Deployed agents             |
| [java-basic-personal-oauth-token](java-basic-personal-oauth-token/README.md)     | Personal token from `claude setup-token` | Your own local testing only |
| [docker-basic-api-key](docker-basic-api-key/README.md)                           | Anthropic API key                        | Deployed agents             |
| [docker-basic-personal-oauth-token](docker-basic-personal-oauth-token/README.md) | Personal token from `claude setup-token` | Your own local testing only |

The Java examples run the agent directly on your machine with `bash start.sh`, then send it a prompt and read the answer over HTTP.
The Docker examples build an image and run the agent in its own container.

## Requirements

- Java examples: Java, the `claude` CLI and `curl`
- Docker examples: Docker and `curl`
