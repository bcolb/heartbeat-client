#!/usr/bin/env python3
"""
Device Heartbeat Monitor - Client Agent
Sends system health metrics to AWS S3 for monitoring
"""
import boto3
import json
import time
import socket
import psutil
import argparse
import sys
from datetime import datetime
from pathlib import Path

# Configuration file path
CONFIG_FILE = Path.home() / '.heartbeat' / 'config.json'

def load_config():
    """Load configuration from file"""
    if not CONFIG_FILE.exists():
        print(f"Config file not found: {CONFIG_FILE}")
        print(f"Run: python3 heartbeat.py --setup")
        sys.exit(1)
    
    with open(CONFIG_FILE, 'r') as f:
        return json.load(f)

def save_config(config):
    """Save configuration to file"""
    CONFIG_FILE.parent.mkdir(parents=True, exist_ok=True)
    with open(CONFIG_FILE, 'w') as f:
        json.dump(config, f, indent=2)
    print(f"Configuration saved to {CONFIG_FILE}")

def setup_wizard():
    """Interactive setup wizard"""
    print("Heartbeat Monitor Setup")
    print("=" * 50)
    
    bucket_name = input("S3 Bucket Name: ").strip()
    device_id = input(f"Device ID (default: {socket.gethostname()}): ").strip() or socket.gethostname()
    region = input("AWS Region (default: us-east-1): ").strip() or "us-east-1"
    interval = input("Heartbeat interval in seconds (default: 60): ").strip() or "60"
    
    config = {
        "bucket_name": bucket_name,
        "device_id": device_id,
        "region": region,
        "interval_seconds": int(interval),
        "aws_profile": "default"
    }
    
    save_config(config)
    
    print("\n Setup complete!")
    print(f"Config saved to: {CONFIG_FILE}")
    print("\n Test your setup:")
    print(f"   python3 heartbeat.py --test")
    print("\n Install as service:")
    print(f"   ./scripts/install.sh")

def get_system_stats():
    """Gather system health metrics"""
    battery = psutil.sensors_battery()
    
    return {
        'timestamp': int(time.time()),
        'hostname': socket.gethostname(),
        'cpu_percent': round(psutil.cpu_percent(interval=1), 2),
        'memory_percent': round(psutil.virtual_memory().percent, 2),
        'disk_percent': round(psutil.disk_usage('/').percent, 2),
        'battery_percent': round(battery.percent, 2) if battery else 100.0,
        'plugged_in': battery.power_plugged if battery else True,
    }

def send_heartbeat(config, test_mode=False):
    """Send heartbeat to S3"""
    try:
        stats = get_system_stats()
        stats['device_id'] = config['device_id']
        
        # S3 client
        session = boto3.Session(
            profile_name=config.get('aws_profile', 'default'),
            region_name=config['region']
        )
        s3 = session.client('s3')
        
        # Key format: heartbeats/{device_id}/{timestamp}.json
        key = f"heartbeats/{config['device_id']}/{stats['timestamp']}.json"
        
        # Upload to S3
        s3.put_object(
            Bucket=config['bucket_name'],
            Key=key,
            Body=json.dumps(stats),
            ContentType='application/json'
        )
        
        timestamp = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        print(f"✓ Heartbeat sent at {timestamp}")
        
        if test_mode:
            print(f"\n System Stats:")
            print(f"   CPU: {stats['cpu_percent']}%")
            print(f"   Memory: {stats['memory_percent']}%")
            print(f"   Disk: {stats['disk_percent']}%")
            print(f"   Battery: {stats['battery_percent']}%")
            print(f"\n Uploaded to:")
            print(f"   s3://{config['bucket_name']}/{key}")
        
        return True
        
    except Exception as e:
        print(f"✗ Error: {e}", file=sys.stderr)
        return False

def main():
    parser = argparse.ArgumentParser(
        description='Device Heartbeat Monitor Client'
    )
    parser.add_argument(
        '--setup',
        action='store_true',
        help='Run interactive setup wizard'
    )
    parser.add_argument(
        '--test',
        action='store_true',
        help='Send test heartbeat and show details'
    )
    parser.add_argument(
        '--config',
        type=str,
        help=f'Path to config file (default: {CONFIG_FILE})'
    )
    
    args = parser.parse_args()
    
    # Override config file location if specified
    if args.config:
        global CONFIG_FILE
        CONFIG_FILE = Path(args.config)
    
    # Run setup wizard
    if args.setup:
        setup_wizard()
        return
    
    # Load config and send heartbeat
    config = load_config()
    success = send_heartbeat(config, test_mode=args.test)
    
    sys.exit(0 if success else 1)

if __name__ == '__main__':
    main()