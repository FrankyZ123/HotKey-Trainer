#!/bin/bash

# HotKey Trainer Setup Script
# Portable installation script with better error handling

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Setup logging
LOG_FILE="setup.log"
echo "Setup started at $(date)" > "$LOG_FILE"

# Helper functions
log() {
    echo "$1" | tee -a "$LOG_FILE"
}

print_status() {
    echo -e "${BLUE}[INFO]${NC} $1" | tee -a "$LOG_FILE"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1" | tee -a "$LOG_FILE"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1" | tee -a "$LOG_FILE"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1" | tee -a "$LOG_FILE"
}

# Check OS
check_os() {
    if [[ "$OSTYPE" != "darwin"* ]]; then
        print_error "This tool only works on macOS"
        exit 1
    fi
    
    # Check macOS version (10.14+ required for some Hammerspoon features)
    os_version=$(sw_vers -productVersion)
    print_status "Detected macOS $os_version"
}

# Check Python
check_python() {
    if command -v python3 &> /dev/null; then
        python_version=$(python3 --version 2>&1 | awk '{print $2}')
        print_success "Python 3 found: $python_version"
    else
        print_error "Python 3 is required but not found"
        print_status "Please install Python 3.6 or later"
        exit 1
    fi
}

# Check Hammerspoon
check_hammerspoon() {
    local hammerspoon_paths=(
        "/Applications/Hammerspoon.app"
        "$HOME/Applications/Hammerspoon.app"
        "/System/Applications/Hammerspoon.app"
    )
    
    local found=false
    for path in "${hammerspoon_paths[@]}"; do
        if [ -d "$path" ]; then
            print_success "Hammerspoon found at: $path"
            found=true
            break
        fi
    done
    
    if [ "$found" = false ]; then
        print_error "Hammerspoon not installed"
        echo ""
        echo "Please install Hammerspoon using one of these methods:"
        echo ""
        echo "  Option 1: Homebrew (recommended)"
        echo "    brew install --cask hammerspoon"
        echo ""
        echo "  Option 2: Direct download"
        echo "    https://github.com/Hammerspoon/hammerspoon/releases/latest"
        echo ""
        read -p "Would you like to install via Homebrew now? (y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            if command -v brew &> /dev/null; then
                print_status "Installing Hammerspoon via Homebrew..."
                brew install --cask hammerspoon
                print_success "Hammerspoon installed!"
            else
                print_error "Homebrew not found. Please install manually."
                exit 1
            fi
        else
            exit 1
        fi
    fi
}

# Create required directories
create_directories() {
    print_status "Creating required directories..."
    
    mkdir -p ~/.hammerspoon
    mkdir -p ~/hotkey-trainer
    
    print_success "Directories created"
}

# Install trainer module
install_module() {
    print_status "Installing trainer module..."
    
    if [ ! -f "trainer.lua" ]; then
        print_error "trainer.lua not found in current directory"
        exit 1
    fi
    
    cp trainer.lua ~/.hammerspoon/hotkey_trainer.lua
    print_success "Trainer module installed"
}

# Configure Hammerspoon
configure_hammerspoon() {
    local init_file="$HOME/.hammerspoon/init.lua"
    
    # Backup existing config
    if [ -f "$init_file" ]; then
        local backup_file="${init_file}.backup.$(date +%Y%m%d_%H%M%S)"
        cp "$init_file" "$backup_file"
        print_success "Backed up existing config to: $(basename "$backup_file")"
    fi
    
    # Check if already configured
    if grep -q "hotkey_trainer" "$init_file" 2>/dev/null; then
        print_success "Trainer already configured in Hammerspoon"
    else
        print_status "Adding trainer to Hammerspoon config..."
        
        # Add with clear separation
        {
            echo ""
            echo "-- ============================================"
            echo "-- HotKey Trainer Module"
            echo "-- Toggle with Cmd+Shift+Minus"
            echo "-- ============================================"
            echo "require('hotkey_trainer')"
        } >> "$init_file"
        
        print_success "Trainer added to Hammerspoon config"
    fi
}

# Set permissions
set_permissions() {
    print_status "Setting file permissions..."
    
    local scripts=("test.py" "quiz.py" "run_trainer.sh" "setup.sh")
    
    for script in "${scripts[@]}"; do
        if [ -f "$script" ]; then
            chmod +x "$script"
            print_success "Made $script executable"
        else
            print_warning "$script not found"
        fi
    done
}

# Check Hammerspoon accessibility permissions
check_accessibility() {
    print_status "Checking accessibility permissions..."
    
    # This is macOS specific
    local hammerspoon_id="org.hammerspoon.Hammerspoon"
    
    # Try to check if Hammerspoon has accessibility access
    if osascript -e 'tell application "System Events" to return true' &>/dev/null; then
        print_status "Accessibility check passed"
    else
        print_warning "Hammerspoon may need accessibility permissions"
        echo ""
        echo "  To grant permissions:"
        echo "  1. Open System Preferences"
        echo "  2. Go to Security & Privacy → Privacy → Accessibility"
        echo "  3. Add and check ✅ Hammerspoon"
        echo ""
    fi
}

# Start or reload Hammerspoon
manage_hammerspoon() {
    if pgrep -x "Hammerspoon" > /dev/null; then
        print_status "Hammerspoon is running"
        
        # Try to reload config
        if command -v hs &> /dev/null; then
            print_status "Reloading Hammerspoon config..."
            hs -c "hs.reload()" 2>/dev/null && print_success "Config reloaded"
        else
            print_warning "Please manually reload Hammerspoon:"
            echo "  Click the Hammerspoon menu bar icon → 'Reload Config'"
        fi
    else
        print_status "Starting Hammerspoon..."
        open -a Hammerspoon 2>/dev/null && {
            sleep 2
            print_success "Hammerspoon started"
        } || {
            print_warning "Please start Hammerspoon manually"
        }
    fi
}

# Verify installation
verify_installation() {
    print_status "Verifying installation..."
    
    local all_good=true
    
    # Check if module is installed
    if [ -f "$HOME/.hammerspoon/hotkey_trainer.lua" ]; then
        print_success "✓ Trainer module installed"
    else
        print_error "✗ Trainer module not found"
        all_good=false
    fi
    
    # Check if scripts are executable
    if [ -x "test.py" ] && [ -x "quiz.py" ]; then
        print_success "✓ Python scripts are executable"
    else
        print_error "✗ Python scripts not executable"
        all_good=false
    fi
    
    # Check if Hammerspoon is configured
    if grep -q "hotkey_trainer" "$HOME/.hammerspoon/init.lua" 2>/dev/null; then
        print_success "✓ Hammerspoon configured"
    else
        print_error "✗ Hammerspoon not configured"
        all_good=false
    fi
    
    if [ "$all_good" = true ]; then
        print_success "Installation verified successfully!"
        return 0
    else
        print_error "Installation verification failed"
        return 1
    fi
}

# Main installation flow
main() {
    clear
    echo "╔════════════════════════════════════════╗"
    echo "║     🎮 HotKey Trainer Setup 🎮        ║"
    echo "╚════════════════════════════════════════╝"
    echo ""
    
    print_status "Starting setup process..."
    echo ""
    
    # Run checks
    check_os
    check_python
    check_hammerspoon
    
    echo ""
    
    # Install
    create_directories
    install_module
    configure_hammerspoon
    set_permissions
    
    echo ""
    
    # Post-install
    check_accessibility
    manage_hammerspoon
    
    echo ""
    
    # Verify
    if verify_installation; then
        echo ""
        echo "╔════════════════════════════════════════╗"
        echo "║        ✅ Setup Complete! ✅          ║"
        echo "╚════════════════════════════════════════╝"
        echo ""
        echo "To start using HotKey Trainer:"
        echo ""
        echo "  1. Make sure you see 'HotKey Trainer Ready' notification"
        echo "     (If not, reload Hammerspoon config)"
        echo ""
        echo "  2. Run the trainer:"
        echo "     ./run_trainer.sh"
        echo ""
        echo "  3. Toggle trainer manually:"
        echo "     Press ⌘⇧- (Cmd+Shift+Minus)"
        echo ""
        echo "Enjoy practicing your keyboard shortcuts! 🎉"
    else
        echo ""
        print_error "Setup completed with warnings"
        echo "Please check the errors above and run setup again if needed"
    fi
    
    echo ""
    log "Setup completed at $(date)"
}

# Run main function
main "$@"