#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
TRAINER_FILE="$HOME/.hammerspoon/hotkey_trainer.lua"
CAPTURE_FILE="$HOME/hotkey-trainer/captured_keys.txt"

# Simple status functions
print_status() { echo -e "${BLUE}[STATUS]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }

# Check if Hammerspoon is running
is_hammerspoon_running() {
    pgrep -x "Hammerspoon" > /dev/null
}

# Simple Hammerspoon reload
reload_hammerspoon() {
    print_status "Reloading Hammerspoon..."
    
    # Ensure Hammerspoon is running
    if ! is_hammerspoon_running; then
        print_warning "Starting Hammerspoon..."
        open -a Hammerspoon
        sleep 2
    fi
    
    # Use the hs CLI if available (most reliable)
    if command -v hs &> /dev/null; then
        hs -c "hs.reload()" 2>/dev/null && {
            print_success "Hammerspoon reloaded"
            sleep 1
            return 0
        }
    fi
    
    # Fallback to URL scheme
    open -g "hammerspoon://reload" 2>/dev/null && {
        print_success "Hammerspoon reloaded"
        sleep 1
        return 0
    }
    
    # Manual instruction if both fail
    print_warning "Please manually reload Hammerspoon (click menu bar icon → 'Reload Config')"
    read -p "Press Enter after reloading..."
}

# Toggle trainer on/off
toggle_trainer() {
    osascript -e 'tell application "System Events" to key code 27 using {command down, shift down}' 2>/dev/null
    sleep 0.5
}

# Ensure trainer is in desired state
ensure_trainer_state() {
    local desired_state=$1  # "on" or "off"
    
    if [ "$desired_state" = "off" ]; then
        # Clean up any leftover capture file
        rm -f "$CAPTURE_FILE"
        print_success "Trainer is OFF"
    else
        # Check if already on
        if [ -f "$CAPTURE_FILE" ]; then
            print_success "Trainer is already ON"
        else
            print_status "Activating trainer..."
            toggle_trainer
            
            if [ -f "$CAPTURE_FILE" ]; then
                print_success "Trainer activated (🔴 Keys are being captured)"
            else
                print_warning "Please press Cmd+Shift+- to activate trainer"
                read -p "Press Enter after you see '🔴 Trainer ON'..."
            fi
        fi
    fi
}

# Run selected test
run_test() {
    case $1 in
        1)
            print_status "Starting real-time key viewer..."
            echo ""
            echo "==========================================="
            echo "  REAL-TIME KEY VIEWER"
            echo "==========================================="
            echo ""
            python3 test.py
            ;;
        2)
            print_status "Starting hotkey practice quiz..."
            echo ""
            # Quiz manages its own trainer state
            ensure_trainer_state "off"
            python3 quiz.py
            ;;
        *)
            print_error "Invalid choice"
            ;;
    esac
}

# Cleanup on exit
cleanup() {
    echo ""
    print_status "Cleaning up..."
    
    # Ensure trainer is off
    if [ -f "$CAPTURE_FILE" ]; then
        toggle_trainer
        rm -f "$CAPTURE_FILE"
    fi
    
    print_success "Cleanup complete"
    echo "👋 Thanks for using HotKey Trainer!"
}

# Main script
main() {
    clear
    echo "==========================================="
    echo "     🎮 HOTKEY TRAINER SESSION 🎮"
    echo "==========================================="
    echo ""
    
    # Check prerequisites
    print_status "Checking prerequisites..."
    
    if [ ! -d "/Applications/Hammerspoon.app" ]; then
        print_error "Hammerspoon not installed"
        echo "       Install from: https://github.com/Hammerspoon/hammerspoon/releases"
        exit 1
    fi
    
    if [ ! -f "$TRAINER_FILE" ]; then
        print_error "Trainer module not found"
        echo "       Please run setup.sh first"
        exit 1
    fi
    
    if [ ! -f "test.py" ] || [ ! -f "quiz.py" ]; then
        print_error "Python scripts not found"
        exit 1
    fi
    
    print_success "Prerequisites OK"
    echo ""
    
    # Reload Hammerspoon to ensure fresh state
    reload_hammerspoon
    ensure_trainer_state "off"
    
    # Show menu
    echo ""
    echo "Choose an option:"
    echo "  1) Real-time key viewer"
    echo "  2) Hotkey practice quiz"
    echo "  3) Exit"
    echo ""
    read -p "Enter choice (1-3): " choice
    
    if [ "$choice" != "3" ]; then
        # Activate trainer for option 1 only
        if [ "$choice" = "1" ]; then
            ensure_trainer_state "on"
        fi
        
        echo ""
        run_test $choice
    fi
    
    echo ""
    read -p "Press Enter to exit..."
}

# Set up cleanup trap
trap cleanup EXIT INT TERM

# Run main
main