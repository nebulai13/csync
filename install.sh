#!/bin/bash
# csync installer for macOS zsh

set -e

INSTALL_DIR="${CSYNC_INSTALL_DIR:-$HOME/.local/bin}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CSYNC_PATH="$SCRIPT_DIR/csync"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}╔═══════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║         csync Installer for zsh           ║${NC}"
echo -e "${CYAN}╚═══════════════════════════════════════════╝${NC}"
echo ""

# Check if csync exists
if [[ ! -f "$CSYNC_PATH" ]]; then
    echo -e "${RED}Error: csync not found at $CSYNC_PATH${NC}"
    exit 1
fi

# Ensure csync is executable
chmod +x "$CSYNC_PATH"

# Create install directory
mkdir -p "$INSTALL_DIR"

# Create symlink
echo -e "${YELLOW}Installing csync to $INSTALL_DIR...${NC}"
ln -sf "$CSYNC_PATH" "$INSTALL_DIR/csync"

# Detect shell config file
SHELL_RC="$HOME/.zshrc"
if [[ ! -f "$SHELL_RC" ]]; then
    touch "$SHELL_RC"
fi

# Check if PATH already includes install dir
if ! grep -q "$INSTALL_DIR" "$SHELL_RC" 2>/dev/null; then
    echo -e "${YELLOW}Adding $INSTALL_DIR to PATH in $SHELL_RC...${NC}"
    
    cat >> "$SHELL_RC" << EOF

# csync - Directory Sync Tool
export PATH="\$PATH:$INSTALL_DIR"
EOF
    
    echo -e "${GREEN}✓ Added to PATH${NC}"
else
    echo -e "${GREEN}✓ PATH already configured${NC}"
fi

# Add shell completions for zsh
COMPLETION_DIR="$HOME/.zsh/completions"
mkdir -p "$COMPLETION_DIR"

cat > "$COMPLETION_DIR/_csync" << 'EOF'
#compdef csync

_csync() {
    local -a opts
    opts=(
        '-h[Show help]'
        '--help[Show help]'
        '-v[Show version]'
        '--version[Show version]'
        '-a[Analyze directories only]'
        '--analyze[Analyze directories only]'
        '-c[Compare directories]'
        '--compare[Compare directories]'
        '-s[Sync directories]'
        '--sync[Sync directories]'
        '-n[Dry-run preview]'
        '--dry-run[Dry-run preview]'
        '-d[Delete directory after sync]:directory:_files -/'
        '--delete[Delete directory after sync]:directory:_files -/'
        '-D[Mark directories for deletion after sync]:directory:_files -/'
        '-f[Force without prompts]'
        '--force[Force without prompts]'
        '-l[Show logs]'
        '--logs[Show logs]'
        '-j[Show journal]'
        '--journal[Show journal]'
        '*:directory:_files -/'
    )
    _arguments $opts
}

_csync "$@"
EOF

# Add completion loading to zshrc if not present
if ! grep -q "fpath.*\.zsh/completions" "$SHELL_RC" 2>/dev/null; then
    cat >> "$SHELL_RC" << EOF

# csync completions
fpath=(\$HOME/.zsh/completions \$fpath)
autoload -Uz compinit && compinit
EOF
    echo -e "${GREEN}✓ Added zsh completions${NC}"
else
    echo -e "${GREEN}✓ Completions already configured${NC}"
fi

echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║         Installation Complete!            ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════╝${NC}"
echo ""
echo -e "To start using csync, run:"
echo -e "  ${CYAN}source ~/.zshrc${NC}"
echo ""
echo -e "Or open a new terminal window."
echo ""
echo -e "${YELLOW}Usage examples:${NC}"
echo -e "  csync ~/dir1 ~/dir2              # Interactive mode"
echo -e "  csync -s ~/dir1 ~/dir2           # Sync directories"
echo -e "  csync -s ~/dir1 ~/dir2 -D ~/dir3 # Sync all, delete dir3"
echo -e "  csync -s ~/dir1 -D ~/dir2        # Sync dir2→dir1, delete dir2"
echo -e "  csync -n ~/dir1 ~/dir2           # Dry-run preview"
echo ""
