#!/usr/bin/env bash
# Claude Code notification hook — shows project name and makes notification clickable.
# Requires: terminal-notifier (brew install terminal-notifier)
# Falls back to osascript if terminal-notifier is not installed.

INPUT=$(cat)

MESSAGE=$(echo "$INPUT" | jq -r '.message // "Claude needs your attention"')
SESSION_ID=$(echo "$INPUT" | jq -r '.session_id // ""')
PROJECT=$(basename "$PWD")

# Build subtitle: "project • …last8ofSessionId"
if [ -n "$SESSION_ID" ] && [ "${#SESSION_ID}" -gt 8 ]; then
    SUBTITLE="$PROJECT  •  …${SESSION_ID: -8}"
else
    SUBTITLE="$PROJECT"
fi

# Detect which terminal emulator is active so the click focuses the right app.
detect_terminal_bundle_id() {
    local procs=("ghostty:com.mitchellh.ghostty" "kitty:net.kovidgoyal.kitty" "alacritty:io.alacritty" "wezterm:com.github.wez.wezterm" "Terminal:com.apple.Terminal")
    for entry in "${procs[@]}"; do
        local proc="${entry%%:*}"
        local bundle="${entry##*:}"
        if pgrep -ix "$proc" &>/dev/null; then
            echo "$bundle"
            return
        fi
    done
    echo "com.apple.Terminal"
}

if command -v terminal-notifier &>/dev/null; then
    BUNDLE_ID=$(detect_terminal_bundle_id)
    terminal-notifier \
        -title "Claude Code" \
        -subtitle "$SUBTITLE" \
        -message "$MESSAGE" \
        -sound "Glass" \
        -activate "$BUNDLE_ID" \
        -ignoreDnD
else
    osascript -e "display notification \"$MESSAGE\" with title \"Claude Code\" subtitle \"$SUBTITLE\" sound name \"Glass\""
fi
