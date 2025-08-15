#!/bin/bash
echo "🎮 Setting up HotKey Trainer..."

# Check for Hammerspoon
if ! [ -d "/Applications/Hammerspoon.app" ]; then
    echo "❌ Please install Hammerspoon first"
    echo "   Download from: https://github.com/Hammerspoon/hammerspoon/releases"
    exit 1
fi

# Copy module to Hammerspoon directory
cp trainer.lua ~/.hammerspoon/hotkey_trainer.lua

# Add to Hammerspoon init if not already there
if ! grep -q "hotkey_trainer" ~/.hammerspoon/init.lua 2>/dev/null; then
    echo "" >> ~/.hammerspoon/init.lua
    echo "-- HotKey Trainer" >> ~/.hammerspoon/init.lua
    echo "require('hotkey_trainer')" >> ~/.hammerspoon/init.lua
fi

echo "✅ Setup complete!"
echo "   Reload Hammerspoon to activate"
echo "   Press ⌘⇧- to toggle training mode"
