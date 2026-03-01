# Heartbeat Monitor - Client Agent

Lightweight system monitoring agent that sends device health metrics to AWS S3.

## Features

- System metrics (CPU, memory, disk, battery)
- AWS S3 integration
- Automatic background service
- macOS and Linux support
- Easy configuration

## Quick Start

### 1. Install Dependencies (MacOS or Linux)

**Option A: System-wide install**
```bash
pip3 install -r requirements.txt
```

**Option B: Virtual environment (recommended)**
```bash
python3 -m venv .hc-venv
source .hc-venv/bin/activate
pip3 install -r requirements.txt
```

### 2. Configure AWS Credentials
You'll get this from the AWS IAM console.
```bash
aws configure
# Enter your AWS Access Key, Secret Key, and Region
```
#### If you don't already have AWS CLI tools setup, you'll need to install them

MacOS  with homebrew
```
brew install awscli
```

Instructions for AWS CLI on Mac/Windows/Linux available [here](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html).

### 3. Run Setup
```bash
python3 heartbeat.py --setup
```

**You'll be asked:**
- S3 Bucket Name (e.g., `device-heartbeats-yourname`)
- Device ID (default: your hostname)
- AWS Region (default: `us-east-1`)
- Heartbeat interval (default: `60` seconds)

Tip: For hostname you can open the python interpreter as follows to see what your current system hostname is.
```
python3
>>> import socket
>>> socket.gethostname
Machine-Name.local
```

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
pip3 install -r requirements.txt --break-system-packages
```
Or use a virtual environment (Option B above) to avoid this entirely.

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
