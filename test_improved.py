#!/usr/bin/env python3
"""Real-time key capture viewer - Smart version"""

import time
import sys
import os
from pathlib import Path

capture_file = Path.home() / "hotkey-trainer" / "captured_keys.txt"

# Check if trainer is already active
if capture_file.exists():
    # Trainer is already on, skip instructions
    print("📍 Capturing keystrokes...")
    print("")
else:
    # Trainer is not on, show instructions
    print("Watching for keys...")
    print("Press Cmd+Shift+- to start capturing")
    print("Press Ctrl+C to quit\n")

# Open file and seek to end
last_position = 0
if capture_file.exists():
    # If file exists, start from current position to avoid showing old keys
    with open(capture_file, 'r') as f:
        f.seek(0, 2)  # Seek to end
        last_position = f.tell()

while True:
    try:
        if capture_file.exists():
            with open(capture_file, 'r') as f:
                f.seek(last_position)
                new_content = f.read()
                if new_content:
                    # Print without newline since content has it
                    sys.stdout.write(new_content)
                    sys.stdout.flush()
                last_position = f.tell()
        time.sleep(0.01)  # Check every 10ms for responsiveness
    except KeyboardInterrupt:
        break

print("\n✅ Done capturing!")