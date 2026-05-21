# claude-tmuxcre

**Create persistent tmux shortcuts from the command line.**

Register a project path, get a shell command to jump into it instantly with tmux. Shortcuts survive shell restarts.

## Quick Install

```bash
curl -fsSL https://raw.githubusercontent.com/lwjlume/claude-tmuxcre/main/install.sh | bash
```

Or clone and run:

```bash
git clone git@github.com:lwjlume/claude-tmuxcre.git
cd claude-tmuxcre
chmod +x install.sh
./install.sh
```

## Usage

```bash
# Register a shortcut
cre myproj ~/projects/myapp

# Jump into the project with tmux
myproj

# List all registered shortcuts
lsreg

# Unregister a shortcut
unreg myproj

# Kill the running tmux session for a shortcut
kill myproj
```

### How it works

| Command | Effect |
|---------|--------|
| `cre <name> <path>` | Register `<name>` pointing to `<path>`, auto-create the directory if missing |
| `<name>` | Open or attach to a tmux session named after the project path |
| `lsreg` | List all registered shortcuts with their tmux session status |
| `unreg <name>` | Remove a shortcut (also kills its tmux session) |
| `kill <name>` | Terminate the tmux session without unregistering |

Shortcuts are stored in `~/.project_shortcuts` and auto-loaded on every new shell.

## Files

```
~/.project_shortcuts   # Registry — one shortcut per line (name=path)
~/.cc_last             # Last opened project (internal, for cd integration)
```

## License

MIT
