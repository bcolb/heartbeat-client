#!/bin/bash
# Install Heartbeat Monitor as a system service

set -e

echo "🚀 Installing Heartbeat Monitor..."

# Detect OS
if [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macos"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    OS="linux"
else
    echo "❌ Unsupported OS: $OSTYPE"
    exit 1
fi

# Check if config exists
CONFIG_FILE="$HOME/.heartbeat/config.json"
if [ ! -f "$CONFIG_FILE" ]; then
    echo "❌ Config not found. Run setup first:"
    echo "   python3 heartbeat.py --setup"
    exit 1
fi

# Check Python dependencies
echo "📦 Checking Python dependencies..."
python3 -c "import boto3, psutil" 2>/dev/null || {
    echo "Installing dependencies..."
    pip3 install boto3 psutil --break-system-packages 2>/dev/null || \
    pip3 install boto3 psutil --user
}

# Get absolute paths
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PYTHON_PATH=$(which python3)
HEARTBEAT_PATH="$SCRIPT_DIR/heartbeat.py"

# Make script executable
chmod +x "$HEARTBEAT_PATH"

# Read interval from config
INTERVAL=$(python3 -c "import json; print(json.load(open('$CONFIG_FILE'))['interval_seconds'])")

if [ "$OS" == "macos" ]; then
    echo "🍎 Installing macOS LaunchAgent..."
    
    PLIST="$HOME/Library/LaunchAgents/com.heartbeat.monitor.plist"
    
    cat > "$PLIST" << PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.heartbeat.monitor</string>
    
    <key>ProgramArguments</key>
    <array>
        <string>$PYTHON_PATH</string>
        <string>$HEARTBEAT_PATH</string>
    </array>
    
    <key>StartInterval</key>
    <integer>$INTERVAL</integer>
    
    <key>RunAtLoad</key>
    <true/>
    
    <key>StandardOutPath</key>
    <string>$HOME/.heartbeat/heartbeat.log</string>
    
    <key>StandardErrorPath</key>
    <string>$HOME/.heartbeat/heartbeat-error.log</string>
    
    <key>EnvironmentVariables</key>
    <dict>
        <key>PATH</key>
        <string>/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>
    </dict>
</dict>
</plist>
PLIST
    
    # Load LaunchAgent
    launchctl unload "$PLIST" 2>/dev/null || true
    launchctl load "$PLIST"
    
    echo "✅ LaunchAgent installed and started"
    echo ""
    echo "📊 Status: launchctl list | grep heartbeat"
    echo "📝 Logs: tail -f ~/.heartbeat/heartbeat.log"
    echo "🛑 Stop: launchctl stop com.heartbeat.monitor"
    echo "🔄 Restart: launchctl unload $PLIST && launchctl load $PLIST"
    
elif [ "$OS" == "linux" ]; then
    echo "🐧 Installing systemd service..."
    
    SERVICE_FILE="/etc/systemd/system/heartbeat.service"
    USER=$(whoami)
    
    sudo tee "$SERVICE_FILE" > /dev/null << SERVICE
[Unit]
Description=Heartbeat Monitor Client
After=network.target

[Service]
Type=oneshot
User=$USER
ExecStart=$PYTHON_PATH $HEARTBEAT_PATH
StandardOutput=append:$HOME/.heartbeat/heartbeat.log
StandardError=append:$HOME/.heartbeat/heartbeat-error.log

[Install]
WantedBy=multi-user.target
SERVICE
    
    # Create timer
    TIMER_FILE="/etc/systemd/system/heartbeat.timer"
    
    sudo tee "$TIMER_FILE" > /dev/null << TIMER
[Unit]
Description=Heartbeat Monitor Timer
Requires=heartbeat.service

[Timer]
OnBootSec=1min
OnUnitActiveSec=${INTERVAL}sec

[Install]
WantedBy=timers.target
TIMER
    
    # Enable and start
    sudo systemctl daemon-reload
    sudo systemctl enable heartbeat.timer
    sudo systemctl start heartbeat.timer
    
    echo "✅ Systemd service installed and started"
    echo ""
    echo "📊 Status: sudo systemctl status heartbeat.timer"
    echo "📝 Logs: sudo journalctl -u heartbeat -f"
    echo "🛑 Stop: sudo systemctl stop heartbeat.timer"
    echo "🔄 Restart: sudo systemctl restart heartbeat.timer"
fi

echo ""
echo "✨ Installation complete!"
echo ""
echo "🧪 Test heartbeat:"
echo "   python3 heartbeat.py --test"
EOF