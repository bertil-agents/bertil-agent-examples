# Base image from Docker Hub: Node 22 on Alpine Linux
FROM node:22-alpine

# Install git at image build time (Alpine's package manager is apk)
RUN apk add --no-cache git

# Install OpenJDK 21 (LTS) at image build time
RUN apk add --no-cache openjdk21


# Add Anthropic's apk repository (stable channel) at image build time:
# first the signing key, so apk trusts the packages, then the repository URL
RUN wget -O /etc/apk/keys/claude-code.rsa.pub https://downloads.claude.ai/keys/claude-code.rsa.pub
RUN echo "https://downloads.claude.ai/claude-code/apk/stable" >> /etc/apk/repositories
# Install Claude Code CLI at image build time (it needs bash)
RUN apk add --no-cache bash claude-code


# Working directory inside the image (also where containers start)
WORKDIR /agent

# Copy the app from image_data/ into /agent at image build time
COPY image_data/bertil_agent_3.jar .
COPY image_data/claude-settings.json .


# Runs at container start, not at image build time (exec form: java is the main process)
CMD ["java", "-jar", "bertil_agent_3.jar"]
