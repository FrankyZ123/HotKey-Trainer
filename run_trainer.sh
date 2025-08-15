#!/bin/bash

# Colors for better output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
TRAINER_FILE="$HOME/.hammerspoon/hotkey_trainer.lua"
CAPTURE_FILE="$HOME/hotkey-trainer/captured_keys.txt"
TRAINER_DIR="$HOME/hotkey-trainer"

# Function to print colored messages
print_status() {
    echo -e "${BLUE}[STATUS]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Function to check if Hammerspoon is running
is_hammerspoon_running() {
    pgrep -x "Hammerspoon" > /dev/null
}

# Function to reload Hammerspoon config
reload_hammerspoon() {
    print_status "Reloading Hammerspoon configuration..."
    
    # First ensure Hammerspoon is running
    if ! is_hammerspoon_running; then
        print_warning "Hammerspoon not running, starting it first..."
        open -a Hammerspoon
        sleep 3  # Give it more time to start up completely
    fi
    
    # Try multiple methods to reload Hammerspoon
    # Method 1: Using hs CLI if available (suppress IPC error)
    if command -v hs &> /dev/null; then
        print_status "Using hs CLI to reload..."
        hs -c "hs.reload()" 2>/dev/null
        if [ $? -eq 0 ]; then
            print_success "Hammerspoon configuration reloaded via CLI"
            sleep 1
            return 0
        fi
    fi
    
    # Method 2: Using AppleScript with better error handling
    print_status "Using AppleScript to reload..."
    osascript <<EOF 2>/dev/null
tell application "Hammerspoon"
    activate
end tell

tell application "System Events"
    tell process "Hammerspoon"
        -- Try to click the menubar icon and reload
        try
            click menu bar item 1 of menu bar 2
            delay 0.2
            click menu item "Reload Config" of menu 1 of menu bar item 1 of menu bar 2
        on error
            -- Fallback: use keyboard shortcut if menu method fails
            keystroke "r" using {command down, control down, shift down}
        end try
    end tell
end tell
EOF
    
    if [ $? -eq 0 ]; then
        print_success "Hammerspoon configuration reloaded via AppleScript"
        sleep 1
        return 0
    fi
    
    # Method 3: Direct reload using URL scheme
    print_status "Trying URL scheme reload..."
    open -g "hammerspoon://reload"
    if [ $? -eq 0 ]; then
        print_success "Hammerspoon configuration reloaded via URL scheme"
        sleep 1
        return 0
    fi
    
    # Method 4: Manual instruction as last resort
    print_warning "Automatic reload failed. Please manually reload Hammerspoon:"
    echo "         Option 1: Click Hammerspoon menu bar icon → 'Reload Config'"
    echo "         Option 2: Use Hammerspoon Console → type: hs.reload()"
    echo ""
    read -p "Press Enter after manually reloading Hammerspoon..."
    print_success "Continuing with manual reload"
    return 0
}

# Function to ensure trainer is OFF before starting
ensure_trainer_off() {
    print_status "Ensuring trainer is in OFF state..."
    
    # Clean up any leftover capture file first
    rm -f "$CAPTURE_FILE"
    
    # Small delay to ensure file system updates
    sleep 0.2
    
    print_success "Trainer is OFF and ready"
}

# Function to activate trainer
activate_trainer() {
    print_status "Activating HotKey Trainer (Cmd+Shift+-)..."
    
    # Make sure the app is focused for keyboard shortcuts to work
    osascript -e 'tell application "Terminal" to activate' 2>/dev/null
    sleep 0.2
    
    # Send Cmd+Shift+- using AppleScript (keycode 27 is -)
    osascript -e 'tell application "System Events" to key code 27 using {command down, shift down}' 2>/dev/null
    
    sleep 1  # Give it more time to activate
    
    # Check if trainer activated by looking for the capture file
    if [ -f "$CAPTURE_FILE" ]; then
        print_success "Trainer activated (🔴 Keys are being captured)"
        return 0
    else
        print_warning "Automatic activation failed. Please press Cmd+Shift+- manually."
        echo "         You should see '🔴 Trainer ON' notification"
        read -p "Press Enter after you see the notification..."
        
        if [ -f "$CAPTURE_FILE" ]; then
            print_success "Trainer is now active"
            return 0
        else
            print_error "Trainer still not active. Please check Hammerspoon console for errors."
            return 1
        fi
    fi
}

# Function to deactivate trainer
deactivate_trainer() {
    print_status "Deactivating HotKey Trainer..."
    
    # Make sure Terminal is focused
    osascript -e 'tell application "Terminal" to activate' 2>/dev/null
    sleep 0.2
    
    # Send Cmd+Shift+- to toggle off
    osascript -e 'tell application "System Events" to key code 27 using {command down, shift down}' 2>/dev/null
    
    sleep 1
    
    # Verify it's off by checking if capture file was removed
    if [ ! -f "$CAPTURE_FILE" ]; then
        print_success "Trainer deactivated (🟢 Keys are normal)"
    else
        print_warning "Trainer might still be active. Press Cmd+Shift+- to toggle off."
        read -p "Press Enter after deactivating..."
    fi
}

# Function to run the test/practice
run_test() {
    local test_choice=$1
    
    case $test_choice in
        1)
            print_status "Starting real-time key viewer..."
            echo ""
            echo "==========================================="
            echo "  REAL-TIME KEY VIEWER"
            echo "==========================================="
            echo "  🔴 TRAINER IS ACTIVE"
            echo "  Your keystrokes will appear below"
            echo "  Press Ctrl+C to stop"
            echo "==========================================="
            echo ""
            # Run test.py but suppress its initial instructions since trainer is already on
            python3 test.py 2>/dev/null | tail -n +4
            ;;
        2)
            print_status "Starting hotkey practice quiz..."
            echo ""
            print_warning "Note: The quiz will ask you to activate the trainer"
            echo "         It will handle trainer toggling as needed"
            echo ""
            # For the quiz, deactivate trainer first so user can interact with prompts
            if [ -f "$CAPTURE_FILE" ]; then
                deactivate_trainer
            fi
            python3 quick_hotkey_quiz.py
            ;;
        *)
            print_error "Invalid choice"
            ;;
    esac
}

# Track if cleanup has been done
CLEANUP_DONE=false

# Cleanup function
cleanup() {
    # Avoid double cleanup
    if [ "$CLEANUP_DONE" = true ]; then
        return
    fi
    CLEANUP_DONE=true
    
    echo ""
    print_status "Cleaning up..."
    
    # Make sure trainer is deactivated
    if [ -f "$CAPTURE_FILE" ]; then
        deactivate_trainer
    fi
    
    # Clean up capture directory
    rm -f "$CAPTURE_FILE"
    
    print_success "Cleanup complete"
    echo ""
    echo "👋 Thanks for using HotKey Trainer!"
}

# Trap cleanup on exit
trap cleanup EXIT INT TERM

# Main script
main() {
    clear
    echo "==========================================="
    echo "     🎮 HOTKEY TRAINER SESSION 🎮"
    echo "==========================================="
    echo ""
    
    # Check prerequisites
    print_status "Checking prerequisites..."
    
    # Check if Hammerspoon is installed
    if [ ! -d "/Applications/Hammerspoon.app" ]; then
        print_error "Hammerspoon is not installed"
        echo "       Please install from: https://github.com/Hammerspoon/hammerspoon/releases"
        exit 1
    fi
    
    # Check if trainer module exists
    if [ ! -f "$TRAINER_FILE" ]; then
        print_error "Trainer module not found at $TRAINER_FILE"
        echo "       Please run setup.sh first"
        exit 1
    fi
    
    # Check if Python scripts exist
    if [ ! -f "test.py" ] || [ ! -f "quick_hotkey_quiz.py" ]; then
        print_error "Python test scripts not found in current directory"
        exit 1
    fi
    
    # Check if Hammerspoon is running
    if ! is_hammerspoon_running; then
        print_warning "Hammerspoon is not running. Starting it..."
        open -a Hammerspoon
        sleep 3
        
        if ! is_hammerspoon_running; then
            print_error "Failed to start Hammerspoon"
            echo "       Please start Hammerspoon manually and try again"
            exit 1
        fi
    fi
    
    print_success "All prerequisites met"
    echo ""
    
    # Step 1: Reload Hammerspoon
    reload_hammerspoon
    
    # Step 2: Ensure trainer starts in OFF state
    ensure_trainer_off
    
    # Step 3: Show menu BEFORE activating trainer (so user can type)
    echo ""
    echo "==========================================="
    echo "  TRAINER MENU"
    echo "==========================================="
    echo ""
    echo "Choose what to do:"
    echo "  1) Real-time key viewer (test.py)"
    echo "  2) Hotkey practice quiz"
    echo "  3) Exit without training"
    echo ""
    read -p "Enter choice (1-3): " choice
    
    # Only activate trainer if user chose a training option
    if [ "$choice" != "3" ]; then
        echo ""
        # NOW activate trainer right before the test
        activate_trainer
        if [ $? -ne 0 ]; then
            print_error "Failed to activate trainer. Exiting..."
            exit 1
        fi
        
        echo ""
        run_test $choice
    else
        print_status "Exiting without training..."
    fi
    
    echo ""
    echo "==========================================="
    echo "  SESSION COMPLETE"
    echo "==========================================="
    echo ""
    read -p "Press Enter to end session and cleanup..."
}

# Run main function
main