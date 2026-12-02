#!/usr/bin/env bash
# AgentJail 5-Second Security Exposure Audit
# Checks if AI coding agents run with unrestricted root/host privileges

echo "========================================================"
echo "  🛡️  AgentJail: 5-Second macOS Agent Security Audit"
echo "========================================================"
echo ""

RISKS=0

# 1. Check current execution user
CURRENT_UID=$(id -u)
if [ "$CURRENT_UID" -eq 0 ]; then
    echo "❌ CRITICAL: Process is running as ROOT (UID 0)!"
    echo "   Any autonomous agent executing commands here has full system control."
    RISKS=$((RISKS + 1))
else
    echo "✓ Process user is non-root (UID $CURRENT_UID)"
fi

# 2. Check SSH key exposure
if [ -d "$HOME/.ssh" ] && [ -n "$(ls -A "$HOME/.ssh" 2>/dev/null)" ]; then
    echo "⚠️  EXPOSURE: Host SSH keys in ~/.ssh are directly readable!"
    echo "   A coding agent can read or exfiltrate private SSH keys."
    RISKS=$((RISKS + 1))
else
    echo "✓ No exposed SSH keys detected"
fi

# 3. Check Cloud & AWS credentials exposure
if [ -d "$HOME/.aws" ] || [ -f "$HOME/.env" ]; then
    echo "⚠️  EXPOSURE: Cloud/AWS credentials or root .env files detected in home directory!"
    RISKS=$((RISKS + 1))
else
    echo "✓ No exposed ~/.aws directory detected"
fi

# 4. Check Docker container isolation
if [ -f /.dockerenv ]; then
    echo "✓ Process is running INSIDE an isolated container"
else
    echo "⚠️  UNCONFINED: Running directly on macOS host with full hardware filesystem access!"
    RISKS=$((RISKS + 1))
fi

echo ""
echo "========================================================"
if [ "$RISKS" -gt 0 ]; then
    echo "🚨 RESULT: $RISKS High-Risk Exposure(s) Found!"
    echo "   Your autonomous agent is unconfined on your host Mac."
    echo ""
    echo "👉 Secure in 30 seconds with AgentJail:"
    echo "   GitHub: https://github.com/Voltarr/hermes-docker-traycer"
    echo "   Instant Bundle ($19): https://buy.stripe.com/bJecMX5g1eAZ7lC2Jm5os00"
else
    echo "🎉 RESULT: Safe & Sandboxed! Your agent is properly isolated."
fi
echo "========================================================"
