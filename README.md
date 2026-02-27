# Heartbeat Monitor - Client Agent

Lightweight system monitoring agent that sends device health metrics to AWS S3.

## Features

- System metrics (CPU, memory, disk, battery)
- AWS S3 integration
- Automatic background service
- macOS and Linux support
- Easy configuration

## Quick Start

### 1. Install Dependencies
```bash
pip3 install boto3 psutil
```

### 2. Configure AWS Credentials
```bash
aws configure
# Enter your AWS Access Key, Secret Key, and Region
```

### 3. Run Setup
```bash
python3 heartbeat.py --setup
```

**You'll be asked:**
- S3 Bucket Name (e.g., `device-heartbeats-yourname`)
- Device ID (default: your hostname)
- AWS Region (default: `us-east-1`)
- Heartbeat interval (default: `60` seconds)

### 4. Test It
```bash
python3 heartbeat.py --test
```

### 5. Install as Service
```bash
./scripts/install.sh
```

## Usage

### Manual Heartbeat
```bash
python3 heartbeat.py
```

### Test Mode (verbose output)
```bash
python3 heartbeat.py --test
```

### Custom Config Location
```bash
python3 heartbeat.py --config /path/to/config.json
```

### Check Service Status

**macOS:**
```bash
launchctl list | grep heartbeat
tail -f ~/.heartbeat/heartbeat.log
```

**Linux:**
```bash
sudo systemctl status heartbeat.timer
sudo journalctl -u heartbeat -f
```

### Stop Service

**macOS:**
```bash
launchctl stop com.heartbeat.monitor
```

**Linux:**
```bash
sudo systemctl stop heartbeat.timer
```

### Uninstall
```bash
./scripts/uninstall.sh
```

## Configuration

Config file location: `~/.heartbeat/config.json`
```json
{
  "bucket_name": "device-heartbeats-yourname",
  "device_id": "macbook-air-1",
  "region": "us-east-1",
  "interval_seconds": 60,
  "aws_profile": "default"
}
```

## Requirements

- Python 3.7+
- AWS credentials configured
- boto3 and psutil Python packages

## Troubleshooting

### "Config not found" error
```bash
python3 heartbeat.py --setup
```

### Permission errors on macOS
```bash
pip3 install boto3 psutil --break-system-packages
```

### Service not starting

Check logs:
- macOS: `~/.heartbeat/heartbeat-error.log`
- Linux: `sudo journalctl -u heartbeat -f`

### AWS credentials issues
```bash
aws configure
# or
export AWS_PROFILE=myprofile
```

### License

MIT