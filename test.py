#!/usr/bin/env python3
"""Real-time key capture viewer"""

import time
import sys
import os
from pathlib import Path

class KeyViewer:
    def __init__(self):
        self.capture_file = Path.home() / "hotkey-trainer" / "captured_keys.txt"
        self.last_position = 0
        
    def setup(self):
        """Setup initial state based on trainer status"""
        if self.capture_file.exists():
            # Trainer is already on
            print("🔍 Capturing keystrokes...")
            print("Press Ctrl+C to stop\n")
            
            # Start from end of existing file to avoid old keys
            with open(self.capture_file, 'r') as f:
                f.seek(0, 2)  # Seek to end
                self.last_position = f.tell()
        else:
            # Trainer is not on
            print("Watching for keys...")
            print("Press Cmd+Shift+- to start capturing")
            print("Press Ctrl+C to quit\n")
    
    def watch(self):
        """Main watch loop"""
        while True:
            try:
                if self.capture_file.exists():
                    with open(self.capture_file, 'r') as f:
                        f.seek(self.last_position)
                        new_content = f.read()
                        if new_content:
                            sys.stdout.write(new_content)
                            sys.stdout.flush()
                            self.last_position = f.tell()
                
                time.sleep(0.01)  # 10ms polling
                
            except KeyboardInterrupt:
                break
            except Exception as e:
                # Handle file access errors gracefully
                time.sleep(0.1)
                continue
    
    def cleanup(self):
        """Clean exit message"""
        if self.capture_file.exists():
            print("\n✅ Done capturing!")
        else:
            print("\nExited.")

def main():
    viewer = KeyViewer()
    viewer.setup()
    
    try:
        viewer.watch()
    finally:
        viewer.cleanup()

if __name__ == "__main__":
    main()