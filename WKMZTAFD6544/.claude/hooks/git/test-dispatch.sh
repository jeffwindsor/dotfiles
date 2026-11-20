#!/bin/sh
# Tests for the global git hook dispatcher in this directory.
# Run: sh ~/.claude/hooks/git/test-dispatch.sh
# Uses throwaway repos under a temp dir and passes core.hooksPath explicitly,
# so it does not depend on (or touch) the global git config.

HOOKS_DIR=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
FAILURES=0

git_t() {
  git -c core.hooksPath="$HOOKS_DIR" -c user.name=test -c user.email=test@example.com -c init.defaultBranch=main "$@"
}

pass() { echo "PASS: $1"; }
fail() { echo "FAIL: $1 -- $2"; FAILURES=$((FAILURES + 1)); }

new_repo() {
  git init -q --bare "$WORK/$1-remote.git"
  git_t init -q "$WORK/$1"
  git_t -C "$WORK/$1" remote add origin "$WORK/$1-remote.git"
  git_t -C "$WORK/$1" commit -q --allow-empty -m "first"
}

remote_has_main() {
  git -C "$WORK/$1-remote.git" rev-parse -q --verify refs/heads/main >/dev/null
}

# 1. Push from Claude Code is refused and nothing reaches the remote.
new_repo claude
CLAUDECODE=1 git_t -C "$WORK/claude" push -q origin main 2>"$WORK/claude.err"
status=$?
if [ "$status" -ne 0 ] && ! remote_has_main claude; then
  pass "push refused when CLAUDECODE=1"
else
  fail "push refused when CLAUDECODE=1" "exit=$status, remote has main=$(remote_has_main claude && echo yes || echo no)"
fi

# 2. Push from a normal terminal goes through.
new_repo human
env -u CLAUDECODE git -c core.hooksPath="$HOOKS_DIR" -C "$WORK/human" push -q origin main 2>"$WORK/human.err"
status=$?
if [ "$status" -eq 0 ] && remote_has_main human; then
  pass "push allowed without CLAUDECODE"
else
  fail "push allowed without CLAUDECODE" "exit=$status, stderr=$(cat "$WORK/human.err")"
fi

# 3. A repo's own hook (pre-commit) still runs through the dispatcher.
new_repo local
printf '#!/bin/sh\ntouch "%s/local-pre-commit-ran"\n' "$WORK" >"$WORK/local/.git/hooks/pre-commit"
chmod +x "$WORK/local/.git/hooks/pre-commit"
git_t -C "$WORK/local" commit -q --allow-empty -m "second"
if [ -f "$WORK/local-pre-commit-ran" ]; then
  pass "repo-local pre-commit is forwarded"
else
  fail "repo-local pre-commit is forwarded" "marker file not created"
fi

# 4. A repo's own pre-push still runs, with its stdin, when the push is allowed.
printf '#!/bin/sh\ncat >"%s/local-pre-push-stdin"\n' "$WORK" >"$WORK/local/.git/hooks/pre-push"
chmod +x "$WORK/local/.git/hooks/pre-push"
env -u CLAUDECODE git -c core.hooksPath="$HOOKS_DIR" -C "$WORK/local" push -q origin main 2>/dev/null
if grep -q "refs/heads/main" "$WORK/local-pre-push-stdin" 2>/dev/null; then
  pass "repo-local pre-push is forwarded with stdin"
else
  fail "repo-local pre-push is forwarded with stdin" "hook did not receive ref lines"
fi

# 5. A failing repo-local hook still blocks the git operation.
printf '#!/bin/sh\nexit 1\n' >"$WORK/local/.git/hooks/pre-commit"
git_t -C "$WORK/local" commit -q --allow-empty -m "third" 2>/dev/null
status=$?
if [ "$status" -ne 0 ]; then
  pass "repo-local hook failure is propagated"
else
  fail "repo-local hook failure is propagated" "commit succeeded"
fi

# 6. Setting up a new repo prints no errors from the dispatcher.
git_t init -q "$WORK/quiet" 2>"$WORK/quiet.err"
git_t -C "$WORK/quiet" commit -q --allow-empty -m "first" 2>>"$WORK/quiet.err"
if [ ! -s "$WORK/quiet.err" ]; then
  pass "new repo setup is quiet"
else
  fail "new repo setup is quiet" "stderr: $(head -1 "$WORK/quiet.err")"
fi

rm -rf "$WORK"
echo "$FAILURES failure(s)"
[ "$FAILURES" -eq 0 ]
