#!/usr/bin/env python3
"""
Simple Hotkey Practice - Just type what you see
"""

import time
import sys
import os
from pathlib import Path

class HotkeyPractice:
    def __init__(self):
        self.capture_file = Path.home() / "hotkey-trainer" / "captured_keys.txt"
        self.last_position = 0
        
        # 5 shortcuts to practice
        self.shortcuts = [
            "cmd+n",           # Simple 2-key
            "shift+cmd+n",     # 3-key combo
            "space",           # Single key
            "cmd+delete",      # Modifier + special
            "shift+cmd+.",     # Modifiers + punctuation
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
        print("I'll show you 5 keyboard shortcuts to type.")
        print("Type each one correctly to continue.")
        print()
        print("⚠️  First, activate the trainer: Cmd+Shift+-")
        print("   (You should see '🔴 Trainer ON')")
        print()
        input("Press Enter when trainer is ON...")
        
        # Practice each shortcut
        for i, shortcut in enumerate(self.shortcuts, 1):
            self.practice_shortcut(shortcut, i, len(self.shortcuts))
        
        # Done!
        self.clear_screen()
        print("=" * 50)
        print("✅ PRACTICE COMPLETE!")
        print("=" * 50)
        print()
        print("You successfully typed all 5 shortcuts:")
        for s in self.shortcuts:
            print(f"  • {s}")
        print()
        print("Great job! 🎉")

def main():
    """Main entry point"""
    practice = HotkeyPractice()
    
    try:
        practice.run_practice()
    except KeyboardInterrupt:
        print("\n\nPractice cancelled!")
        sys.exit(0)

if __name__ == "__main__":
    main()