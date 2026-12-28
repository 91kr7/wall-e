#!/usr/bin/env bash
# Installs the WALL-E workflow in the project of the current folder, or updates it.
# Usage: install.sh [--keep | --overwrite], passed on to the update script of the workflow.
# Output: the outcome of the update script, then, only if the workflow is in place:
#   claude-md created|updated|unchanged|broken <path>
#   ignored <path>   for each path of the workflow that git ignores
#   old              the project still has the workflow under its old name: see migrate.sh

export WALLE_SOURCE="${WALLE_SOURCE:-https://github.com/91kr7/wall-e.git}"
export GIT_TERMINAL_PROMPT=0
here=$(cd "$(dirname "$0")" && pwd)

fail() { echo "failed $1"; exit 1; }

root=$(git rev-parse --show-toplevel 2>/dev/null) || fail "not a git repository"
cd "$root" || fail "not a git repository"

work=$(mktemp -d) || fail "no temporary folder"
trap 'rm -rf "$work"' EXIT
git clone -q --depth 1 --branch main "$WALLE_SOURCE" "$work/source" 2>/dev/null || fail "GitHub cannot be reached"
[ -f "$work/source/.claude/wall-e/update.sh" ] || fail "the source does not have the workflow in .claude"

outcome=$(bash "$work/source/.claude/wall-e/update.sh" "$@")
echo "$outcome"
case "$outcome" in current* | updated*) ;; *) exit 1 ;; esac

# CLAUDE.md: only the text between the two markers is ours.
file=CLAUDE.md
[ ! -f CLAUDE.md ] && [ -f .claude/CLAUDE.md ] && file=.claude/CLAUDE.md
section="$here/claude-section.md"
if [ ! -f "$file" ]; then
  { printf '# Project instructions\n\n'; cat "$section"; } >"$file"
  echo "claude-md created $file"
else
  starts=$(grep -c '^<!-- wall-e:start' "$file")
  ends=$(grep -c '^<!-- wall-e:end' "$file")
  if [ "$starts" = 0 ] && [ "$ends" = 0 ]; then
    { cat "$file"; [ -z "$(tail -c 1 "$file")" ] || echo; echo; cat "$section"; } >"$work/new.md"
  elif [ "$starts" = 1 ] && [ "$ends" = 1 ]; then
    awk -v section="$section" '
      /^<!-- wall-e:start/ { while ((getline line < section) > 0) print line; inside = 1; next }
      /^<!-- wall-e:end/ && inside { inside = 0; next }
      !inside { print }
      END { exit inside }
    ' "$file" >"$work/new.md" || { echo "claude-md broken $file"; exit 1; }
  else
    echo "claude-md broken $file"; exit 1
  fi
  if cmp -s "$file" "$work/new.md"; then
    echo "claude-md unchanged $file"
  else
    cat "$work/new.md" >"$file"
    echo "claude-md updated $file"
  fi
fi

for path in .claude/agents/wall-e-tester.md .claude/commands/wall-e.md .claude/wall-e/version .wall-e/.archi "$file"; do
  git check-ignore -q --no-index "$path" && echo "ignored $path"
done
[ "$(bash "$here/migrate.sh" --check | head -1)" = to-migrate ] && echo old
exit 0
