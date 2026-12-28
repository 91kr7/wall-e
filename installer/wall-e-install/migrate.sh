#!/usr/bin/env bash
# Moves a project from the old name of the workflow, sdd, to WALL-E:
#   - removes the old copy of the workflow: .claude/sdd, the sdd-* agents and commands
#   - renames the folder .sdd to .wall-e, with everything in it
#   - corrects every reference to those folders in the files of the project
#   - corrects the names of the commands and agents in CLAUDE.md and in the knowledge base
# Usage: migrate.sh [--check]     --check only says what there is to migrate
# The changes to tracked files are staged, not committed: `git reset --hard` undoes them.
# The first line of the output is the outcome, the next ones say what was done:
#   nothing | to-migrate | migrated | refused <reason>

NAMES='analyst|architect|developer|gemini-runner|planner|tester|analyse|auto|dev|init|plan'

refuse() { echo "refused $1"; exit 1; }
tracked() { [ -n "$(git ls-files -- "$1" | head -1)" ]; }

root=$(git rev-parse --show-toplevel 2>/dev/null) || refuse "not a git repository"
cd "$root" || refuse "not a git repository"

old=()
for name in ${NAMES//|/ }; do
  for path in ".claude/agents/sdd-$name.md" ".claude/commands/sdd-$name.md"; do
    [ -e "$path" ] && old+=("$path")
  done
done
[ -e .claude/sdd ] && old+=(.claude/sdd)

if [ ${#old[@]} = 0 ] && [ ! -e .sdd ]; then echo nothing; exit 0; fi
if [ "${1:-}" = --check ]; then
  echo to-migrate
  [ ${#old[@]} = 0 ] || printf 'remove %s\n' "${old[@]}"
  [ -e .sdd ] && echo "rename .sdd .wall-e"
  exit 0
fi
[ $# = 0 ] || refuse "unknown option $1"
[ -f .claude/commands/wall-e.md ] || refuse "WALL-E is not installed in this project"
[ -e .sdd ] && [ -e .wall-e ] && refuse "both .sdd and .wall-e exist"
[ -z "$(git status --porcelain --untracked-files=no)" ] || refuse "there are uncommitted changes"

echo migrated
for path in ${old[@]+"${old[@]}"}; do
  if tracked "$path"; then git rm -rq -- "$path"; fi
  rm -rf -- "$path"
  echo "removed $path"
done

if [ -e .sdd ]; then
  if tracked .sdd; then git mv .sdd .wall-e; else mv .sdd .wall-e; fi || { echo "failed: .sdd was not renamed"; exit 1; }
  echo "renamed .sdd .wall-e"
fi

# The text files to correct: those git knows or could add, the artifacts and the local settings even if ignored.
# Not the files of WALL-E: they name the old folder on purpose, and must stay equal to GitHub.
text_files() {
  git grep -lIzE --untracked '\.(claude/)?sdd' -- . ':!.claude/wall-e' ':!.claude/agents/wall-e-*' ':!.claude/commands/wall-e*'
  [ -d .wall-e ] && grep -rlIE --null '\.(claude/)?sdd' .wall-e
  for path in .claude/settings.json .claude/settings.local.json; do
    [ -f "$path" ] && printf '%s\0' "$path"
  done
}
# Applies a substitution to the files listed on the input, and prints those it changed.
# Never through a link. The file is written in place, so that its permissions stay.
correct() {
  perl -0 -ne '
    BEGIN { $names = shift @ARGV }
    chomp; next if $seen{$_}++ or -l $_ or !-f $_;
    open my $in, "<:raw", $_ or do { warn "not read: $_\n"; next };
    my $text = do { local $/; <$in> }; close $in;
    my $new = $text;
    $new =~ s{(?<![\w.])\.sdd(?![\w-])}{.wall-e}g;
    $new =~ s{\.claude/sdd(?![\w-])}{.claude/wall-e}g;
    # sdd-auto is the main command: it takes the name of the workflow alone.
    $new =~ s{(?<![\w-])sdd-($names)(?![\w-])}{$1 eq "auto" ? "wall-e" : "wall-e-$1"}ge if $names;
    next if $new eq $text;
    open my $out, ">:raw", $_ or do { warn "not written: $_\n"; next };
    print $out $new; close $out; print STDOUT "changed $_\n";
  ' "$1"
}
{
  text_files 2>/dev/null | correct ''
  # The rules still in use. The past analyses, plans and records keep the names they were written with.
  find CLAUDE.md .claude/CLAUDE.md .wall-e/knowledge-base -type f -name '*.md' -print0 2>/dev/null | correct "$NAMES"
} | sort -u

git add -u
