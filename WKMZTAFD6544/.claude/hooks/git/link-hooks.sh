#!/bin/sh
# Links every client-side git hook name in this directory to ./dispatch.
# Run once after cloning: sh ~/.claude/hooks/git/link-hooks.sh

HOOKS_DIR=$(cd "$(dirname "$0")" && pwd)

for name in \
  applypatch-msg pre-applypatch post-applypatch \
  pre-commit pre-merge-commit prepare-commit-msg commit-msg post-commit \
  pre-rebase post-checkout post-merge post-rewrite \
  pre-push pre-auto-gc reference-transaction push-to-checkout \
  post-index-change sendemail-validate
do
  ln -sf dispatch "$HOOKS_DIR/$name"
done
