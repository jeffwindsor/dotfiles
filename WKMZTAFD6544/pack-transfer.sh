#!/bin/bash
# Pack credentials, tool settings and Claude history/memory into one archive for the new laptop.
# Paths are stored relative to $HOME. Restore on the new laptop with unpack-transfer.sh.
set -u

SOURCE="${SOURCE:-$HOME/Source}"
archive="$HOME/transfer-$(date +%Y-%m-%d).tar.gz"
list=$(mktemp)

add() {
  if [ -e "$HOME/$1" ]; then
    echo "$1" >> "$list"
  else
    echo "missing, skipped: ~/$1"
  fi
}

# Adds each file under $1 (a path under Source) that its git repo does not track,
# so restoring never overwrites files that come back with a clone.
add_untracked() {
  local path="$1"
  find "$path" -type f -not -name .DS_Store | while read -r f; do
    if ! git -C "$(dirname "$f")" ls-files --error-unmatch "$f" >/dev/null 2>&1; then
      echo "${f#$HOME/}" >> "$list"
    fi
  done
}

# --- Credentials and tool settings ---
add .ssh
add .aws
add .kube
add .cjdev
add .gitconfig.local
add .zshrc.local
add tnsnames.ora
add login.sql
add .devdb.json
add .sqldeveloper

# --- Claude: global history and memory ---
add .claude/projects
add .claude/history.jsonl
add .claude/plans
add .claude/brainstorms
add .claude.json

# --- Claude: per-folder config under Source that git does not carry ---
# Covers the gitignored dotfiles CLAUDE.md, gitignored .claude files in cloned repos,
# and .claude folders that sit outside any repo.
find "$SOURCE" \( -name node_modules -o -path "*/.tests" -o -path "*/.gitlab-ci-local" \) -prune -o \( -name .claude -o -name CLAUDE.md -o -name CLAUDE.local.md \) -print 2>/dev/null | while read -r p; do
  add_untracked "$p"
done
add_untracked "$SOURCE/gitlab.cj.dev/training/.serena"

# --- Other AI tools ---
add .codex
add .agents
add .pi

tar -czpf "$archive" -C "$HOME" -T "$list"
rm -f "$list"
echo "wrote $archive ($(du -h "$archive" | cut -f1))"
echo "Contains private keys and credentials: move it directly, then delete it."
