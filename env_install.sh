#!/bin/bash
set -euo pipefail

# ============================================================
# env_install.sh - Dev environment setup script
# Sets up Python3, pip, and Jupyter on macOS or Linux.
# ============================================================

# --- Color codes for output ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # no color

# --- Defaults for CLI flags ---
DRY_RUN=false
VERBOSE=false
QUIET=false
UNINSTALL=false

LOG_FILE="env_install.log"

# -----------------------------------------------
# Pretty print helpers
# -----------------------------------------------

print_header() {
    # adds some visual spacing so output isn't a wall of text
    printf "\n"
    printf "========================================\n"
    printf "  %s\n" "$1"
    printf "========================================\n"
    printf "\n"
}

print_success() {
    if [ "$QUIET" = false ]; then
        printf "${GREEN}[OK]${NC} %s\n" "$1"
    fi
}

print_warn() {
    if [ "$QUIET" = false ]; then
        printf "${YELLOW}[WARN]${NC} %s\n" "$1"
    fi
}

print_error() {
    printf "${RED}[ERROR]${NC} %s\n" "$1" >&2
}

print_info() {
    if [ "$QUIET" = false ]; then
        printf "  -> %s\n" "$1"
    fi
}

print_verbose() {
    # only shows up with --verbose flag, useful for debugging
    if [ "$VERBOSE" = true ]; then
        printf "  [verbose] %s\n" "$1"
    fi
}

# -----------------------------------------------
# Logging
# -----------------------------------------------

log() {
    # timestamp every log entry so we can trace issues later
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] $1" >> "$LOG_FILE"
}

# -----------------------------------------------
# OS Detection
# -----------------------------------------------

detect_os() {
    print_header "Detecting Operating System"

    if [[ "$OSTYPE" == "darwin"* ]]; then
        OS="macos"
        print_success "Detected macOS"
        log "OS detected: macOS"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        OS="linux"
        print_success "Detected Linux"
        log "OS detected: Linux"
    else
        print_error "Unsupported OS: $OSTYPE"
        log "Unsupported OS: $OSTYPE"
        exit 1
    fi
}

# -----------------------------------------------
# Package install wrapper
# -----------------------------------------------

pkg_install() {
    # wraps the actual install command so dry-run works everywhere
    local package="$1"

    if [ "$DRY_RUN" = true ]; then
        print_warn "[DRY RUN] Would install: $package"
        log "[DRY RUN] Would install: $package"
        return 0
    fi

    print_info "Installing $package..."
    log "Installing $package"

    if [ "$OS" = "macos" ]; then
        brew install "$package"
    else
        sudo apt-get install -y "$package"
    fi
}

# -----------------------------------------------
# Python3 setup
# -----------------------------------------------

setup_python() {
    print_header "Python3 Setup"

    if command -v python3 &> /dev/null; then
        local py_version
        py_version=$(python3 --version 2>&1)
        print_success "Python3 already installed: $py_version"
        log "Python3 found: $py_version"
        print_verbose "Path: $(command -v python3)"
    else
        print_warn "Python3 not found, installing..."
        log "Python3 not found, attempting install"

        if [ "$OS" = "macos" ]; then
            pkg_install "python3"
        else
            # need to update package list first on linux
            if [ "$DRY_RUN" = false ]; then
                print_info "Updating apt package list..."
                sudo apt-get update -y
            fi
            pkg_install "python3"
        fi

        # verify it actually installed
        if [ "$DRY_RUN" = false ]; then
            if command -v python3 &> /dev/null; then
                print_success "Python3 installed: $(python3 --version 2>&1)"
                log "Python3 installed successfully"
            else
                print_error "Python3 installation failed"
                log "Python3 installation failed"
                exit 1
            fi
        fi
    fi
}

# -----------------------------------------------
# Pip verification
# -----------------------------------------------

setup_pip() {
    print_header "Pip Verification"

    if command -v pip3 &> /dev/null; then
        local pip_version
        pip_version=$(pip3 --version 2>&1)
        print_success "pip3 found: $pip_version"
        log "pip3 found: $pip_version"
    else
        print_warn "pip3 not found, installing..."
        log "pip3 not found"

        if [ "$DRY_RUN" = true ]; then
            print_warn "[DRY RUN] Would install pip3"
            return 0
        fi

        if [ "$OS" = "macos" ]; then
            # on mac, pip usually comes with python3 from brew
            # but just in case, try ensurepip
            python3 -m ensurepip --upgrade
        else
            sudo apt-get install -y python3-pip
        fi

        if command -v pip3 &> /dev/null; then
            print_success "pip3 installed successfully"
            log "pip3 installed"
        else
            print_error "Could not install pip3"
            log "pip3 install failed"
            exit 1
        fi
    fi
}

# -----------------------------------------------
# Jupyter installation
# -----------------------------------------------

setup_jupyter() {
    print_header "Jupyter Notebook Setup"

    # check if jupyter is already there to avoid reinstalling
    if command -v jupyter &> /dev/null; then
        print_success "Jupyter already installed"
        print_verbose "Version: $(jupyter --version 2>&1 | head -1)"
        log "Jupyter already installed"
        return 0
    fi

    if [ "$DRY_RUN" = true ]; then
        print_warn "[DRY RUN] Would install Jupyter via pip"
        log "[DRY RUN] Would install jupyter"
        return 0
    fi

    print_info "Installing Jupyter notebook..."
    log "Installing jupyter notebook"
    pip3 install notebook

    if command -v jupyter &> /dev/null; then
        print_success "Jupyter installed successfully"
        log "Jupyter installed"
    else
        print_warn "Jupyter installed but not found in PATH — might need to restart your shell"
        log "Jupyter installed but not in PATH"
    fi
}

# -----------------------------------------------
# macOS health check
# -----------------------------------------------

macos_health_check() {
    if [ "$OS" != "macos" ]; then
        return 0
    fi

    print_header "macOS Health Check"

    if ! command -v brew &> /dev/null; then
        print_error "Homebrew is not installed! You need it for this script to work on macOS."
        print_info "Install it from https://brew.sh"
        log "Homebrew not found"
        exit 1
    fi

    print_info "Running brew doctor..."
    log "Running brew doctor"

    if [ "$DRY_RUN" = true ]; then
        print_warn "[DRY RUN] Would run brew doctor"
        return 0
    fi

    # brew doctor returns non-zero if there are warnings, which is fine
    # we just want to show the output, not fail on it
    if brew doctor 2>&1; then
        print_success "Homebrew is healthy"
        log "brew doctor: healthy"
    else
        print_warn "Homebrew has some warnings (see above). Usually not a big deal."
        log "brew doctor: warnings found"
    fi
}

# -----------------------------------------------
# Uninstall
# -----------------------------------------------

do_uninstall() {
    print_header "Uninstalling Dev Environment"

    # only remove what we installed — jupyter via pip
    if command -v jupyter &> /dev/null; then
        if [ "$DRY_RUN" = true ]; then
            print_warn "[DRY RUN] Would uninstall jupyter notebook"
        else
            print_info "Removing Jupyter notebook..."
            pip3 uninstall -y notebook
            print_success "Jupyter removed"
            log "Jupyter uninstalled"
        fi
    else
        print_info "Jupyter not installed, nothing to remove"
    fi

    # not removing python3/pip since the user probably wants those
    print_warn "Not removing Python3 or pip — those are probably needed for other stuff"
    log "Uninstall complete (kept python3 and pip)"
    print_success "Uninstall done"
}

# -----------------------------------------------
# Usage
# -----------------------------------------------

show_usage() {
    echo "Usage: $0 [options]"
    echo ""
    echo "Options:"
    echo "  --dry-run     Show what would be done without actually doing it"
    echo "  --verbose     Print extra debug info"
    echo "  --quiet       Only show errors"
    echo "  --uninstall   Remove installed packages"
    echo "  --help        Show this message"
}

# -----------------------------------------------
# Parse arguments
# -----------------------------------------------

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --dry-run)
                DRY_RUN=true
                shift
                ;;
            --verbose)
                VERBOSE=true
                shift
                ;;
            --quiet)
                QUIET=true
                shift
                ;;
            --uninstall)
                UNINSTALL=true
                shift
                ;;
            --help)
                show_usage
                exit 0
                ;;
            *)
                print_error "Unknown option: $1"
                show_usage
                exit 1
                ;;
        esac
    done

    # doesn't make sense to be verbose and quiet at the same time
    if [ "$VERBOSE" = true ] && [ "$QUIET" = true ]; then
        print_error "Can't use --verbose and --quiet together"
        exit 1
    fi
}

# -----------------------------------------------
# Main
# -----------------------------------------------

main() {
    parse_args "$@"

    log "=== Script started ==="
    log "Flags: dry_run=$DRY_RUN verbose=$VERBOSE quiet=$QUIET uninstall=$UNINSTALL"

    if [ "$DRY_RUN" = true ]; then
        print_warn "Running in DRY RUN mode — nothing will be installed"
    fi

    detect_os

    if [ "$UNINSTALL" = true ]; then
        do_uninstall
        exit 0
    fi

    # check brew first on macOS since setup_python needs it
    macos_health_check

    setup_python
    setup_pip
    setup_jupyter

    print_header "All Done!"
    print_success "Dev environment is set up and ready to go"
    log "=== Script finished successfully ==="
}

main "$@"
