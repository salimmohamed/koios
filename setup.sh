#!/usr/bin/env bash
set -euo pipefail

echo "🏛️  Koios Setup"
echo "==============="
echo ""

# Check Node.js
if ! command -v node &>/dev/null; then
  echo "❌ Node.js is required (v22+). Install it first."
  exit 1
fi
echo "✅ Node.js $(node --version)"

# Check AWS CLI
if ! command -v aws &>/dev/null; then
  echo "❌ AWS CLI is required. Install it first."
  exit 1
fi

if aws sts get-caller-identity &>/dev/null; then
  echo "✅ AWS credentials configured"
else
  echo "❌ AWS credentials not configured. Run 'aws configure' first."
  exit 1
fi

# Install OpenClaw
if ! command -v openclaw &>/dev/null; then
  echo "📦 Installing OpenClaw..."
  npm install -g openclaw@latest
else
  echo "✅ OpenClaw $(openclaw --version)"
fi

# Create workspace directories
echo "📁 Setting up workspace..."
mkdir -p ~/.openclaw/workspace/skills/school-agent
mkdir -p ~/.openclaw/workspace/auth
mkdir -p ~/.openclaw/workspace/classes
mkdir -p ~/.openclaw/workspace/daily-briefs
mkdir -p ~/.openclaw/workspace/memory
mkdir -p ~/.openclaw/agents/main/sessions

# Copy workspace files
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
echo "📋 Copying workspace files..."
cp "$SCRIPT_DIR/IDENTITY.md" ~/.openclaw/workspace/
cp "$SCRIPT_DIR/SOUL.md" ~/.openclaw/workspace/
cp "$SCRIPT_DIR/AGENTS.md" ~/.openclaw/workspace/
cp "$SCRIPT_DIR/USER.md" ~/.openclaw/workspace/
cp "$SCRIPT_DIR/TOOLS.md" ~/.openclaw/workspace/
cp "$SCRIPT_DIR/HEARTBEAT.md" ~/.openclaw/workspace/
cp "$SCRIPT_DIR/MEMORY.md" ~/.openclaw/workspace/
cp "$SCRIPT_DIR/skills/school-agent/SKILL.md" ~/.openclaw/workspace/skills/school-agent/

# Detect AWS region
AWS_REGION=$(aws configure get region 2>/dev/null || echo "us-east-1")
echo "🌎 Using AWS region: $AWS_REGION"

# Write OpenClaw config
if [ ! -f ~/.openclaw/openclaw.json ]; then
  echo "⚙️  Writing OpenClaw config..."
  cat > ~/.openclaw/openclaw.json << EOF
{
  "models": {
    "providers": {
      "amazon-bedrock": {
        "baseUrl": "https://bedrock-runtime.${AWS_REGION}.amazonaws.com",
        "api": "bedrock-converse-stream",
        "auth": "aws-sdk",
        "models": [
          {
            "id": "us.anthropic.claude-sonnet-4-6",
            "name": "Claude Sonnet 4.6 (Bedrock)",
            "input": ["text", "image"],
            "contextWindow": 200000,
            "maxTokens": 8192
          }
        ]
      }
    }
  },
  "agents": {
    "defaults": {
      "model": {
        "primary": "amazon-bedrock/us.anthropic.claude-sonnet-4-6"
      },
      "workspace": "~/.openclaw/workspace",
      "memorySearch": {
        "enabled": false
      }
    }
  },
  "gateway": {
    "port": 18789,
    "mode": "local",
    "bind": "loopback",
    "auth": {
      "mode": "none"
    }
  }
}
EOF
  chmod 600 ~/.openclaw/openclaw.json
else
  echo "⚙️  OpenClaw config already exists, skipping"
fi

# Write .env
if [ ! -f ~/.openclaw/.env ]; then
  echo "AWS_REGION=${AWS_REGION}" > ~/.openclaw/.env
fi

# Copy .gitignore to workspace
cp "$SCRIPT_DIR/.gitignore" ~/.openclaw/workspace/.gitignore 2>/dev/null || true

echo ""
echo "✅ Koios is ready!"
echo ""
echo "Start the gateway:"
echo "  openclaw gateway install    # install as background service"
echo "  openclaw gateway            # or run in foreground"
echo ""
echo "Talk to Koios:"
echo "  openclaw agent --local --session-id main --message \"Hey Koios, here are my Canvas cookies: ...\""
echo ""
echo "Or open the dashboard:"
echo "  http://127.0.0.1:18789/"
