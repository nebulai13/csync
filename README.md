# csync

A terminal-based directory comparison and synchronization tool using rsync. Keeps directories in sync by detecting the newest source and propagating changes to all targets.

## Features

- **Smart Sync**: Automatically detects the most recently modified directory and syncs to others
- **Conflict Detection**: Identifies files modified in multiple directories and offers merge options
- **Journaling**: Tracks current/future operations in JSON format
- **Logging**: Maintains detailed logs of past operations
- **Deletion Support**: Sync directories before safely removing them with `-D` flag
- **Dry-Run Mode**: Preview changes before executing
- **Interactive Mode**: Menu-driven interface for manual control

## Installation

### Quick Install (macOS/zsh)

```bash
git clone <repo-url> ~/csync
cd ~/csync
./install.sh
source ~/.zshrc
```

### Manual Install

```bash
# Make executable
chmod +x csync

# Option 1: Symlink to PATH
sudo ln -sf $(pwd)/csync /usr/local/bin/csync

# Option 2: Add to PATH in ~/.zshrc
echo 'export PATH="$PATH:/path/to/csync"' >> ~/.zshrc
source ~/.zshrc
```

### Dependencies

- `bash` (v4+)
- `rsync`
- `jq` (optional, for pretty journal output)

## Usage

```bash
csync [OPTIONS] <dir1> <dir2> [dir3...]
```

### Options

| Flag | Description |
|------|-------------|
| `-h, --help` | Show help message |
| `-v, --version` | Show version |
| `-a, --analyze` | Analyze directories only (no sync) |
| `-c, --compare` | Compare directories (show differences) |
| `-s, --sync` | Sync directories (newest → all) |
| `-n, --dry-run` | Preview sync without making changes |
| `-D <dir>` | Mark directory for deletion after sync |
| `-f, --force` | Skip confirmation prompts |
| `-l, --logs` | Show recent log files |
| `-j, --journal` | Show current journal |

### Examples

#### Interactive Mode (Recommended)
```bash
csync ~/projects/main ~/backup/projects
```

#### Analyze Directories
```bash
csync -a ~/dir1 ~/dir2 ~/dir3
```

#### Preview Sync (Dry-Run)
```bash
csync -n ~/source ~/backup
```

#### Sync All Directories
```bash
csync -s ~/dir1 ~/dir2 ~/dir3
```

#### Sync and Delete
```bash
# Sync dir1, dir2, dir3, then delete dir3
csync -s ~/dir1 ~/dir2 -D ~/dir3

# Sync dir2 to dir1, then delete dir2
csync -s ~/dir1 -D ~/dir2

# Sync and delete multiple directories
csync -s ~/main -D ~/old1 -D ~/old2
```

## How It Works

### Sync Logic

1. **Analysis**: Scans all provided directories for last modification time, file count, and total size
2. **Source Selection**: Identifies the newest directory (preferring non-deletion targets)
3. **Conflict Check**: Detects files modified in multiple directories within 24 hours
4. **Sync**: Uses rsync to transfer files from source to all targets
5. **Deletion**: Removes directories marked with `-D` (after sync completes)

### Conflict Resolution

When files are modified in multiple directories, csync offers:

1. **Individual Resolution**: Handle each conflict one by one
2. **Keep Source**: Overwrite all conflicts with source version
3. **Keep Target**: Overwrite source with target versions
4. **Keep Both**: Create backup copies with timestamp suffix
5. **Manual Merge**: Opens diff view in VS Code or vim

### Journaling vs Logging

| Journal | Log |
|---------|-----|
| Current/future state | Past operations |
| JSON format | Plain text |
| Active session only | Persisted history |
| `~/.csync/journal/` | `~/.csync/logs/` |

## Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `CSYNC_LOG_DIR` | `~/.csync/logs` | Log file directory |
| `CSYNC_JOURNAL_DIR` | `~/.csync/journal` | Journal file directory |
| `CSYNC_CONFIG_DIR` | `~/.csync` | Config directory |

### Custom Directories

```bash
csync --log-dir /custom/logs --journal-dir /custom/journal ~/dir1 ~/dir2
```

## File Locations

```
~/.csync/
├── logs/
│   ├── csync_20260208_120000.log      # Operation logs
│   └── journal_20260208_120000.json   # Archived journals
├── journal/
│   └── journal_current.json           # Active session journal
└── config/                            # Future: config files
```

## Journal Format

```json
{
  "session_id": "20260208_120000",
  "started_at": "2026-02-08T12:00:00Z",
  "status": "in_progress",
  "directories": [
    {
      "path": "/home/user/dir1",
      "last_modified": "2026-02-08 11:55:00",
      "file_count": 42,
      "total_size": "1.2G"
    }
  ],
  "planned_operations": [],
  "completed_operations": []
}
```

## Interactive Menu

When run without action flags, csync enters interactive mode:

```
═══════════════════════════════════════════════════════════════
                    CSYNC - OPTIONS
═══════════════════════════════════════════════════════════════
  1) Analyze directories (show status)
  2) Compare directories (show differences)
  3) Sync all (newest -> all others)
  4) Sync with dry-run (preview changes)
  5) Delete a directory (after sync)
  6) View logs
  7) View current journal
  q) Quit
═══════════════════════════════════════════════════════════════
```

## Troubleshooting

### "Directory does not exist"
Ensure all paths are valid and accessible.

### Conflicts not detected
Conflicts are only flagged when files differ AND were both modified within 24 hours.

### Permission denied
Check file permissions or run with appropriate privileges.

### rsync errors
Ensure rsync is installed: `brew install rsync` (macOS) or `apt install rsync` (Linux)

## License

MIT

## Contributing

Pull requests welcome. For major changes, please open an issue first.
