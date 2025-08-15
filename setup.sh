#!/bin/bash

echo "🎮 Setting up HotKey Trainer..."

# Check for Hammerspoon
if ! [ -d "/Applications/Hammerspoon.app" ]; then
    echo "❌ Hammerspoon not installed"
    echo ""
    echo "To install Hammerspoon:"
    echo "  1. Download from: https://github.com/Hammerspoon/hammerspoon/releases"
    echo "  2. Drag Hammerspoon.app to Applications folder"
    echo "  3. Run this setup again"
    exit 1
fi

# Create Hammerspoon config directory if needed
mkdir -p ~/.hammerspoon

# Copy module to Hammerspoon directory
echo "📦 Installing trainer module..."
cp trainer.lua ~/.hammerspoon/hotkey_trainer.lua

# Backup existing init.lua if it exists
if [ -f ~/.hammerspoon/init.lua ]; then
    cp ~/.hammerspoon/init.lua ~/.hammerspoon/init.lua.backup
    echo "📄 Backed up existing init.lua"
fi

# Add to Hammerspoon init if not already there
if ! grep -q "hotkey_trainer" ~/.hammerspoon/init.lua 2>/dev/null; then
    echo "" >> ~/.hammerspoon/init.lua
    echo "-- HotKey Trainer" >> ~/.hammerspoon/init.lua
    echo "require('hotkey_trainer')" >> ~/.hammerspoon/init.lua
    echo "✅ Added trainer to Hammerspoon config"
else
    echo "✅ Trainer already in Hammerspoon config"
fi

# Make Python scripts executable
chmod +x test.py quiz.py 2>/dev/null

# Make shell scripts executable
chmod +x run_trainer.sh 2>/dev/null

echo ""
echo "✅ Setup complete!"
echo ""
echo "To use HotKey Trainer:"
echo "  1. Reload Hammerspoon (click menu bar icon → 'Reload Config')"
echo "  2. Run: ./run_trainer.sh"
echo ""
echo "Manual toggle: Press ⌘⇧- to turn trainer on/off"
echo ""

# Offer to start Hammerspoon if not running
if ! pgrep -x "Hammerspoon" > /dev/null; then
    echo "Hammerspoon is not running."
    read -p "Start Hammerspoon now? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        open -a Hammerspoon
        echo "✅ Hammerspoon started"
    fi
fi