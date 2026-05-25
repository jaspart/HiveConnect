#!/bin/bash

echo "Enter your GitHub Personal Access Token (PAT):"
read -s GITHUB_TOKEN

if [ -z "$GITHUB_TOKEN" ]; then
  echo "Error: No token provided."
  exit 1
fi

echo "Adding GitHub MCP server..."
# Using a simpler format without the double-dash to avoid parsing issues
gemini mcp add -s user -e "GITHUB_PERSONAL_ACCESS_TOKEN=$GITHUB_TOKEN" "github" "docker" "run" "-i" "--rm" "-e" "GITHUB_PERSONAL_ACCESS_TOKEN" "ghcr.io/github/github-mcp-server:latest"

if [ $? -eq 0 ]; then
  echo "Success! GitHub MCP server added."
  echo "Now go back to the chat and type: /mcp reload"
else
  echo "Failed to add GitHub MCP server. Make sure Docker Desktop is open and running."
fi
