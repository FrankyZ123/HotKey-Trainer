# 🎮 HotKey Trainer

A macOS keyboard shortcut training tool that helps you practice and master hotkeys by temporarily intercepting keystrokes. Perfect for learning new shortcuts without accidentally triggering system commands!

For a demonstration of it works, click [here](https://www.loom.com/share/de9faaebecec407b8c86d43201039d28?sid=8886b8a2-1f62-43ae-820e-9068c077a770)!

![macOS](https://img.shields.io/badge/macOS-10.14+-blue)
![Python](https://img.shields.io/badge/Python-3.6+-green)
![Hammerspoon](https://img.shields.io/badge/Hammerspoon-0.9.90+-orange)
![License](https://img.shields.io/badge/License-MIT-yellow)

## ✨ Features

- **Safe Practice Mode**: Blocks actual keystrokes while training, preventing accidental command execution
- **Real-time Key Viewer**: See exactly what keys you're pressing as you type
- **Interactive Quiz**: Practice 10 common macOS shortcuts with immediate feedback
- **Simple Toggle**: Quick on/off with `⌘⇧-` (Cmd+Shift+Minus)
- **Zero Dependencies**: Uses only Hammerspoon and Python standard library

## 🚀 Quick Start

```bash
# Clone the repository
git clone https://github.com/yourusername/hotkey-trainer.git
cd hotkey-trainer

# Run the setup
./setup.sh

# Start training!
./run_trainer.sh
```

## 📋 Prerequisites

- **macOS** 10.14 or later
- **Python 3.6+** (comes pre-installed on macOS)
- **[Hammerspoon](https://www.hammerspoon.org/)** - Free and open-source macOS automation tool
  - [Download Latest Release](https://github.com/Hammerspoon/hammerspoon/releases/latest)
  - Or install via Homebrew: `brew install --cask hammerspoon`

## 📦 Installation

### 1. Install Hammerspoon

**Option A: Direct Download**
- Download from [Hammerspoon Releases](https://github.com/Hammerspoon/hammerspoon/releases/latest)
- Drag `Hammerspoon.app` to your Applications folder
- Launch Hammerspoon and grant accessibility permissions when prompted

**Option B: Homebrew**
```bash
brew install --cask hammerspoon
```

### 2. Setup HotKey Trainer

```bash
# Make setup script executable (if needed)
chmod +x setup.sh

# Run setup
./setup.sh
```

The setup script will:
- Install the trainer module to `~/.hammerspoon/`
- Configure Hammerspoon to load the module
- Create necessary directories
- Set up file permissions

### 3. Reload Hammerspoon

After setup, reload Hammerspoon's configuration:
- Click the Hammerspoon menu bar icon
- Select "Reload Config"
- You should see "HotKey Trainer Ready" notification

## 🎯 Usage

### Starting the Trainer

```bash
./run_trainer.sh
```

You'll see a menu with two options:

### Option 1: Real-time Key Viewer
Perfect for testing and understanding what keys you're pressing:

1. Select option 1 from the menu
2. The trainer activates automatically (keys are blocked)
3. Type any keys to see them displayed in real-time
4. Press `Ctrl+C` to stop

**Example output:**
```
cmd+c
shift+cmd+n
alt+tab
space
```

### Option 2: Interactive Practice Quiz
Practice 10 common macOS shortcuts:

1. Select option 2 from the menu
2. Follow the on-screen prompts to type each shortcut
3. Get immediate feedback (✅ correct / ❌ try again)
4. Complete all 10 to finish

**Shortcuts you'll practice:**
- `Cmd+N` - New window/file
- `Shift+Cmd+N` - New folder
- `Space` - Quick Look/Play
- `Cmd+Delete` - Delete line
- `Shift+Cmd+.` - Show hidden files
- And 5 more!

### Manual Toggle

You can manually toggle the trainer on/off anytime with:
- **Toggle:** `⌘⇧-` (Cmd+Shift+Minus)
- **Status indicators:**
  - 🔴 Trainer ON - Keys blocked
  - 🟢 Trainer OFF - Keys normal

## 🛠 How It Works

1. **Hammerspoon Integration**: Uses Hammerspoon's event tap API to intercept keyboard events at a low level
2. **Key Capture**: When trainer is ON, all keystrokes (except the toggle combo) are captured and logged
3. **Real-time Communication**: Lua module writes to a file that Python scripts monitor for instant feedback
4. **Safe Practice**: Prevents captured keys from reaching applications, allowing risk-free practice

## 📁 Project Structure

```
hotkey-trainer/
├── setup.sh          # Installation script
├── run_trainer.sh    # Main launcher script
├── trainer.lua       # Hammerspoon module (core functionality)
├── test.py          # Real-time key viewer
├── quiz.py          # Interactive practice quiz
├── README.md        # This file
└── LICENSE          # MIT License
```

## 🔧 Troubleshooting

### Trainer won't activate
- Ensure Hammerspoon has Accessibility permissions:
  - System Preferences → Security & Privacy → Privacy → Accessibility
  - Check ✅ Hammerspoon

### "Hammerspoon not installed" error
- Verify Hammerspoon is in `/Applications/`
- If installed elsewhere, update the path in `setup.sh`

### Keys aren't being captured
- Check if trainer is ON (look for 🔴 indicator)
- Try manually toggling with `⌘⇧-`
- Reload Hammerspoon config

### Permission denied errors
```bash
chmod +x setup.sh run_trainer.sh test.py quiz.py
```

## 🎨 Customization

### Changing the Toggle Shortcut

Edit `trainer.lua` line ~50:
```lua
-- Change from Cmd+Shift+- to your preference
hs.hotkey.bind({"cmd", "shift"}, "-", function()
```

### Adding Practice Shortcuts

Edit `quiz.py` line ~15:
```python
self.shortcuts = [
    "cmd+n",
    "your+shortcut+here",
    # Add more...
]
```

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [Hammerspoon](https://www.hammerspoon.org/) for the amazing automation framework
- The macOS community for shortcut conventions
- All contributors and users of this tool

## 💡 Future Ideas

- [ ] Custom shortcut sets for different applications
- [ ] Progress tracking and statistics
- [ ] Multiple difficulty levels
- [ ] Export/import custom practice sets
- [ ] Sound feedback for correct/incorrect attempts
- [ ] Visual overlay showing pressed keys
- [ ] Support for application-specific shortcuts

## ❓ FAQ

**Q: Will this interfere with my normal keyboard usage?**
A: Only when the trainer is ON (🔴). You can toggle it off instantly with `⌘⇧-`.

**Q: Can I use this to spy on keystrokes?**
A: No. The tool only captures keys when explicitly activated and shows a clear visual indicator. It's designed for personal training only.

**Q: Does it work with external keyboards?**
A: Yes! It captures all keyboard input regardless of the source.

**Q: Can I practice shortcuts for specific apps?**
A: Currently it focuses on system-wide shortcuts, but you can customize the quiz shortcuts in `quiz.py`.

## 📧 Contact

Questions or suggestions? Open an issue on GitHub!

---

Made with ❤️ for the macOS community
