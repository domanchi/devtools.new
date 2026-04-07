#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$SCRIPT_DIR/config"
TOOLS_CONF="$SCRIPT_DIR/tools.conf"

# Whiptail dark theme
export NEWT_COLORS='root=,black'

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color


#
# Tool Configuration
#

# Associative arrays for tools configuration
declare -A TOOL_PROFILES

function load_tools_config() {
    if [ ! -f "$TOOLS_CONF" ]; then
        echo -e "${RED}Error: tools.conf not found${NC}"
        exit 1
    fi
    
    while IFS=: read -r tool profiles || [ -n "$tool" ]; do
        # Skip comments and empty lines
        [[ "$tool" =~ ^#.*$ ]] && continue
        [[ -z "$tool" ]] && continue

        TOOL_PROFILES["$tool"]="$profiles"
    done < "$TOOLS_CONF"
}

function get_tools_for_profile() {
    local profile_name=$1
    local tools=()

    # The comma wrapping ensures we match complete profile names, even at the end of the list
    # e.g., ",development,minimal," will match "minimal" correctly without partial matches
    for tool in "${!TOOL_PROFILES[@]}"; do
        if [[ ",${TOOL_PROFILES[$tool]}," == *",$profile_name,"* ]]; then
            tools+=("$tool")
        fi
    done
    
    echo "${tools[@]}"
}

function get_available_profiles() {
    local profiles=()
    
    for tool in "${!TOOL_PROFILES[@]}"; do
        IFS=',' read -ra TOOL_PROFILE_LIST <<< "${TOOL_PROFILES[$tool]}"
        for profile in "${TOOL_PROFILE_LIST[@]}"; do
            if [[ ! " ${profiles[@]} " =~ " ${profile} " ]]; then
                profiles+=("$profile")
            fi
        done
    done
    
    echo "${profiles[@]}"
}

#
# Headless.
#

function run_headless() {
    local profile="$1"

    check_sudo
    load_tools_config
    bootstrap_config_link

    local tools
    tools=($(get_tools_for_profile "$profile"))

    if [[ ${#tools[@]} -eq 0 ]]; then
        echo -e "${RED}Error: no tools found for profile '$profile'${NC}" >&2
        exit 1
    fi

    echo "Installing profile '$profile': ${tools[*]}"
    install_modules_headless "${tools[*]}"
}

# Headless version of install_modules; uses plain echo for progress instead of
# whiptail, and logs to /tmp/devtools-install.log.
function install_modules_headless() {
    local modules=$1
    local total
    total=$(echo "$modules" | wc --words)
    local current=0
    local log_file="/tmp/devtools-install.log"

    for module in $modules; do
        current=$((current + 1))
        echo "[$current/$total] Installing/Configuring: $module"

        if [ -d "$CONFIG_DIR/$module" ]; then
            if [ -f "$CONFIG_DIR/$module/install.sh" ]; then
                bash "$CONFIG_DIR/$module/install.sh" 2>&1 | tee --append "$log_file"
            else
                echo -e "${YELLOW}No install script for $module, skipping...${NC}"
            fi
        else
            echo -e "${YELLOW}No config directory for $module, skipping...${NC}"
        fi
    done

    echo -e "${GREEN}Installation complete. Log: $log_file${NC}"
}

function check_sudo() {
    echo "Checking sudo access..."
    if ! sudo -n true 2>/dev/null; then
        echo -e "${YELLOW}This script may need sudo access to install packages.${NC}"
        echo "Please enter your password if prompted during installation."
        sudo -v || {
            echo -e "${RED}Error: sudo access required for package installation${NC}"
            exit 1
        }
    fi
}

function bootstrap_config_link() {
    # Ensure ~/.config/devtools points to this repo so install scripts can
    # reference config files via a stable, source-controlled path.
    local devtools_link="$HOME/.config/devtools"
    if [ ! -L "$devtools_link" ] || [ "$(readlink "$devtools_link")" != "$SCRIPT_DIR" ]; then
        mkdir --parents "$HOME/.config"
        ln --symbolic --force --no-dereference "$SCRIPT_DIR" "$devtools_link"
        echo "Linked ~/.config/devtools -> $SCRIPT_DIR"
    fi
}

#
# Interactive.
#

function main() {
    if ! command -v whiptail &> /dev/null; then
        echo -e "${RED}Error: whiptail is not installed${NC}"
        echo "Please install it with: sudo apt-get install whiptail"
        exit 1
    fi

    check_sudo
    load_tools_config
    bootstrap_config_link

    while true; do
        choice=$(show_main_menu)
        
        case $choice in
            1)
                quick_setup
                ;;
            2)
                profile_setup
                ;;
            3)
                selected=$(show_custom_setup)
                if [ -n "$selected" ]; then
                    install_modules "$(echo $selected | tr -d '"')"
                fi
                ;;
            4)
                echo -e "${GREEN}Goodbye!${NC}"
                exit 0
                ;;
        esac
    done
}

function show_main_menu() {
    local choice

    # NOTE: This swaps stdout <-> stderr.
    choice=$(whiptail --title "Development Environment Setup" --menu \
        "Choose an option:" 20 70 10 \
        "1" "Quick Setup (Minimal profile)" \
        "2" "Profile Setup" \
        "3" "Custom Setup (Select individual tools)" \
        "4" "Exit" \
        3>&1 1>&2 2>&3)
    
    echo "$choice"
}

# Minimal install.
function quick_setup() {
    local default_tools=($(get_tools_for_profile "minimal"))
    local tools_list=""
    
    for tool in "${default_tools[@]}"; do
        tools_list+="- $tool\n"
    done

    whiptail --title "Quick Setup" --yesno \
        "This will install and configure default tools:\n\n${tools_list}\nDo you want to continue?" \
        15 60
    
    if [ $? -eq 0 ]; then
        install_modules "${default_tools[*]}"
    fi
}

# Profiles are preset groupings of tools.
function profile_setup() {
    local profiles=($(get_available_profiles))
    local menu_items=()
    
    for profile in "${profiles[@]}"; do
        if [[ "$profile" == "minimal" ]]; then
            menu_items+=("$profile" "" "ON")
        else
            menu_items+=("$profile" "" "OFF")
        fi
    done
    
    local selected_profiles
    selected_profiles=$(whiptail --title "Profile Setup" --checklist \
        "Select profiles to install (Space to select, Enter to confirm):" 20 70 10 \
        "${menu_items[@]}" \
        3>&1 1>&2 2>&3)
    
    if [ -n "$selected_profiles" ]; then
        # Collect all unique tools from selected profiles
        local all_tools=()
        local -A tool_set
        
        # Remove quotes from whiptail output
        selected_profiles=$(echo "$selected_profiles" | tr -d '"')
        
        for profile in $selected_profiles; do
            local profile_tools=($(get_tools_for_profile "$profile"))
            for tool in "${profile_tools[@]}"; do
                tool_set["$tool"]=1
            done
        done
        
        # Convert to array
        for tool in "${!tool_set[@]}"; do
            all_tools+=("$tool")
        done
        
        # Show confirmation
        local tools_list=""
        for tool in "${all_tools[@]}"; do
            tools_list+="- $tool\n"
        done
        
        whiptail --title "Selected Profiles: $selected_profiles" --yesno \
            "This will install:\n\n${tools_list}\nDo you want to continue?" \
            15 60
        
        if [ $? -eq 0 ]; then
            install_modules "${all_tools[*]}"
        fi
    fi
}

function show_custom_setup() {
    local menu_items=()
    
    for tool in "${!TOOL_PROFILES[@]}"; do
        menu_items+=("$tool" "OFF")
    done
    
    local choices
    choices=$(whiptail --title "Custom Setup" --checklist \
        "Select tools to install/configure:" 20 70 10 \
        "${menu_items[@]}" \
        3>&1 1>&2 2>&3)
    
    echo "$choices"
}

# Runs `config/$tool/install.sh`.
function install_modules() {
    local modules=$1
    local total=$(echo "$modules" | wc -w)
    local current=0
    
    for module in $modules; do
        current=$((current + 1))
        local percent=$((current * 100 / total))
        
        echo "XXX"
        echo "$percent"
        echo "Installing/Configuring: $module ($current/$total)"
        echo "XXX"
        
        if [ -d "$CONFIG_DIR/$module" ]; then
            # Create symlinks for config files
            if [ -f "$CONFIG_DIR/$module/install.sh" ]; then
                bash "$CONFIG_DIR/$module/install.sh" 2>&1 | tee -a "$SCRIPT_DIR/install.log"
            else
                echo -e "${YELLOW}No install script for $module, skipping...${NC}"
            fi
        fi
        
        sleep 0.5
    done | whiptail --title "Installation Progress" --gauge "Starting installation..." 8 70 0
    
    whiptail --title "Installation Complete" --msgbox \
        "Installation completed!\n\nCheck install.log for details." 10 60
}

# Run main if executed directly
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
    PROFILE=""

    while [[ $# -gt 0 ]]; do
        case "$1" in
            --profile)
                PROFILE="$2"
                shift 2
                ;;
            *)
                echo "Unknown argument: $1" >&2
                exit 1
                ;;
        esac
    done

    if [[ -n "$PROFILE" ]]; then
        run_headless "$PROFILE"
    else
        main
    fi
fi
