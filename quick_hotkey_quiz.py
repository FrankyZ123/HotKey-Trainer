#!/usr/bin/env python3
"""
Simple Hotkey Practice - Smart version with better trainer management
"""

import time
import sys
import os
import subprocess
from pathlib import Path

class HotkeyPractice:
    def __init__(self):
        self.capture_file = Path.home() / "hotkey-trainer" / "captured_keys.txt"
        self.last_position = 0
        
        # 10 shortcuts to practice - progressing from simple to complex
        self.shortcuts = [
            "cmd+n",           # Simple 2-key (new file/window)
            "shift+cmd+n",     # 3-key combo (new folder)
            "space",           # Single key (quick look/play)
            "cmd+delete",      # Modifier + special (delete line)
            "shift+cmd+.",     # Modifiers + punctuation (show hidden files)
            "cmd+w",           # Close tab/window
            "alt+cmd+escape",  # Force quit
            "cmd+shift+3",     # Screenshot entire screen
            "ctrl+cmd+space",  # Emoji picker
            "shift+cmd+/",     # Help menu search
        ]
    
    def clear_screen(self):
        """Clear terminal screen"""
        os.system('clear' if os.name == 'posix' else 'cls')
    
    def clear_capture_file(self):
        """Clear the capture file for a fresh start"""
        if self.capture_file.exists():
            with open(self.capture_file, 'w') as f:
                f.write("")
            self.last_position = 0
    
    def toggle_trainer(self):
        """Toggle the trainer using AppleScript"""
        # Send Cmd+Shift+- using AppleScript
        subprocess.run([
            'osascript', '-e',
            'tell application "System Events" to key code 27 using {command down, shift down}'
        ], capture_output=True)
        time.sleep(0.5)  # Give it time to toggle
    
    def ensure_trainer_on(self):
        """Make sure trainer is ON"""
        if not self.capture_file.exists():
            print("Activating trainer...")
            self.toggle_trainer()
            if self.capture_file.exists():
                print("✅ Trainer activated")
            else:
                print("⚠️  Please press Cmd+Shift+- to activate trainer")
                input("Press Enter when you see '🔴 Trainer ON'...")
    
    def ensure_trainer_off(self):
        """Make sure trainer is OFF"""
        if self.capture_file.exists():
            print("Deactivating trainer for menu...")
            self.toggle_trainer()
            time.sleep(0.3)
    
    def read_new_keys(self):
        """Read any new keys from capture file"""
        if not self.capture_file.exists():
            return []
            
        try:
            with open(self.capture_file, 'r') as f:
                f.seek(self.last_position)
                new_content = f.read()
                if new_content:
                    self.last_position = f.tell()
                    return [line.strip() for line in new_content.split('\n') if line.strip()]
        except:
            return []
        return []
    
    def normalize_keys(self, keys):
        """Normalize key combination for comparison"""
        # Handle single keys
        if '+' not in keys:
            return keys.strip().lower()
        
        # Split by + and sort modifiers, keep main key at end
        parts = keys.strip().lower().split('+')
        
        # Separate modifiers from main key
        modifiers = []
        main_key = parts[-1]
        
        for part in parts[:-1]:
            if part in ['cmd', 'shift', 'alt', 'ctrl', 'fn']:
                modifiers.append(part)
        
        # Sort modifiers and reconstruct
        modifiers.sort()
        if modifiers:
            return '+'.join(modifiers) + '+' + main_key
        return main_key
    
    def practice_shortcut(self, shortcut, number, total):
        """Practice a single shortcut"""
        # Make sure trainer is ON for practice
        self.ensure_trainer_on()
        
        self.clear_screen()
        self.clear_capture_file()
        
        print("=" * 50)
        print(f"PRACTICE {number}/{total}")
        print("=" * 50)
        print()
        print("Type this:")
        print()
        print(f"    🎯  {shortcut.upper()}")
        print()
        print("-" * 50)
        
        normalized_expected = self.normalize_keys(shortcut)
        
        # Wait for correct input
        done = False
        while not done:
            keys = self.read_new_keys()
            
            for key in keys:
                print(f"You typed: {key}", end="")
                normalized_key = self.normalize_keys(key)
                
                # Check if correct
                if normalized_key == normalized_expected:
                    print(" ✅")
                    done = True
                    break
                else:
                    # Only check complete key combos
                    if '+' in key or key.lower() in ['space', 'return', 'delete', 'tab', 'escape']:
                        print(" ❌ Try again")
                    else:
                        print()  # Just show single modifier keys without judgment
            
            time.sleep(0.05)
        
        time.sleep(0.5)  # Brief pause before next
    
    def run_practice(self):
        """Run the practice session"""
        self.clear_screen()
        print("=" * 50)
        print("HOTKEY PRACTICE")
        print("=" * 50)
        print()
        
        # Check if trainer is already on
        if self.capture_file.exists():
            print("✅ Trainer is already active!")
            print()
        else:
            print("The trainer needs to be activated for practice.")
            print("I'll do this automatically for you.")
            print()
            input("Press Enter to continue...")
            self.ensure_trainer_on()
        
        # Practice each shortcut
        for i, shortcut in enumerate(self.shortcuts, 1):
            self.practice_shortcut(shortcut, i, len(self.shortcuts))
        
        # Turn OFF trainer before showing final menu
        self.ensure_trainer_off()
        
        # Done!
        self.clear_screen()
        print("=" * 50)
        print("✅ PRACTICE COMPLETE!")
        print("=" * 50)
        print()
        print("You successfully typed all 10 shortcuts:")
        for i, s in enumerate(self.shortcuts, 1):
            print(f"  {i:2}. {s}")
        print()
        print("Great job! 🎉")
        print()
        print("Trainer has been turned OFF so you can type normally.")

def main():
    """Main entry point"""
    practice = HotkeyPractice()
    
    try:
        practice.run_practice()
    except KeyboardInterrupt:
        # Make sure to turn trainer off on exit
        print("\n\nPractice cancelled!")
        if practice.capture_file.exists():
            print("Turning off trainer...")
            practice.toggle_trainer()
        sys.exit(0)

if __name__ == "__main__":
    main()