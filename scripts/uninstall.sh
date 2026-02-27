#!/bin/bash
# Uninstall Heartbeat Monitor

set -e

echo "🗑️  Uninstalling Heartbeat Monitor..."

# Detect OS
if [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macos"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    OS="linux"
fi

if [ "$OS" == "macos" ]; then
    PLIST="$HOME/Library/LaunchAgents/com.heartbeat.monitor.plist"
    
    if [ -f "$PLIST" ]; then
        launchctl unload "$PLIST" 2>/dev/null || true
        rm "$PLIST"
        echo "✅ LaunchAgent removed"
    fi
    
elif [ "$OS" == "linux" ]; then
    sudo systemctl stop heartbeat.timer 2>/dev/null || true
    sudo systemctl disable heartbeat.timer 2>/dev/null || true
    sudo rm -f /etc/systemd/system/heartbeat.service
    sudo rm -f /etc/systemd/system/heartbeat.timer
    sudo systemctl daemon-reload
    echo "✅ Systemd service removed"
fi

# Optionally remove config and logs
read -p "Remove config and logs? [y/N] " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -rf "$HOME/.heartbeat"
    echo "✅ Config and logs removed"
fi

echo "✨ Uninstall complete!"
