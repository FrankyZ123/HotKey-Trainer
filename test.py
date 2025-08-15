#!/usr/bin/env python3
"""Real-time key capture viewer"""

import time
import sys
from pathlib import Path

capture_file = Path.home() / "hotkey-trainer" / "captured_keys.txt"

print("Watching for keys...")
print("Press Cmd+Shift+- to start capturing")
print("Press Ctrl+C to quit\n")

# Open file and seek to end
last_position = 0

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

print("\nDone!")
