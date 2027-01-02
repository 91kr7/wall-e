---
name: wall-e-install
description: "Installs the WALL-E workflow (spec-driven) in the current project, or updates it: downloads its files from GitHub into .claude, and writes in CLAUDE.md that every development goes through /wall-e. Use only when the human asks to install, set up or reinstall the WALL-E workflow in a project."
---

# /wall-e-install — Install the WALL-E workflow in a project

It does two things only: it downloads the workflow, and it creates or updates `CLAUDE.md`. From then on any
development goes through `/wall-e`, which by itself updates the workflow and prepares the project.
This skill is not part of the workflow: it lives in `~/.claude/skills/`.

## Steps

1. **Check the project** → it must be a git repository. If not, ask the human whether to run `git init`.
   Run `git status --porcelain` and remember which files already had changes: they are not yours.
2. **Install** → run `bash ~/.claude/skills/wall-e-install/install.sh` from the project. Act on its output:

   | Line | Action |
   |------|--------|
   | `current`, `updated` | The workflow is in place: go on |
   | `local-changes` | The files listed differ from GitHub, and nothing was installed. See "Files that differ" |
   | `uncommitted` | The files listed hold edits that are in no commit. Tell the human, and stop |
   | `failed`, `skipped` | Nothing was installed. Give the reason, and stop |
   | `claude-md broken` | The markers `wall-e:start` and `wall-e:end` in the file are not one pair. Show them, and ask before you repair them |
   | `ignored` | Git ignores that path, so the workflow cannot commit it. Propose the change to `.gitignore` |
   | `old` | The project still has the workflow under its old name. After step 4, see "Migration from sdd" |

3. **Read the whole `CLAUDE.md`** → a rule in it that contradicts the new section, e.g. "make small fixes
   directly" → show it to the human, and let them choose. Never change their text on your own.
4. **Commit** → only the files of the installation: those listed by the script, `.claude/wall-e/version`,
   `CLAUDE.md`, `.gitignore` if you changed it. Subject: `wall-e: install the workflow`. On the
   current branch, with no push. Follow the rules of the project on commit messages. A file that already
   had changes at step 1 → do not commit it: tell the human. The workflow needs a clean working tree.
5. **Migrate**, only with the line `old` → see "Migration from sdd".
6. **Report**, in short → what was installed, what changed in `CLAUDE.md`, what is left to the human. Say
   that the rule holds from the next session, or from now if they ask for a development in this one. Do not
   run `/wall-e-init`, and do not study the project: `/wall-e` does it at the first development.

## Migration from sdd

The workflow was called sdd before, and kept its artifacts in `.sdd/`. WALL-E reads only `.wall-e/`: without
the migration it does not see the past analyses, plans and records, and the old commands stay beside the new.

`migrate.sh` removes the old copy of the workflow, renames `.sdd/` to `.wall-e/`, and corrects the references
in the whole project. Run `bash ~/.claude/skills/wall-e-install/migrate.sh --check` to see what it will do.

1. Compare each old file of the workflow with the one that replaces it (`sdd-auto.md` → `wall-e.md`,
   `sdd-tester.md` → `wall-e-tester.md`, `.claude/sdd/` → `.claude/wall-e/`). Tell the human, in plain words, which rules exist
   **only in the old copy**: they are lost with it. The changes of name do not count. None → say so.
2. A cycle is open, i.e. a plan has a batch not `certified` → advise the human to finish it first.
3. **Ask** before you migrate. An old file is not tracked by git → say that it cannot be recovered.
4. After their yes, run `bash ~/.claude/skills/wall-e-install/migrate.sh`:
   - `migrated` → read `git diff --cached` outside `.wall-e/`: every change must be a reference to the
     folders or a name. The change of a string that the application uses → tell the human. Then run the build
     of the project, if it has one, and commit what is staged: `wall-e: migrate from sdd`.
   - `refused` → nothing was changed. Give the reason. Uncommitted changes → the human commits them first,
     never you.
5. Other branches still have `.sdd/` → tell the human: at their next merge git follows the rename, but new
   files there can bring `.sdd/` back.

## Files that differ

The project has its own copy of the workflow, older or edited by hand.

- Get the latest release → `git clone https://github.com/91kr7/wall-e.git` in a temporary folder, then check
  out its highest tag `vX.Y.Z`. No tag → stay on `main`. Compare the files listed with it.
- Tell the human, in plain words, which rules exist **only in the project**. A copy that is only older has
  none: say so.
- Ask: replace them all with the latest version (recommended when nothing would be lost), or keep the files
  that differ and install the rest. Then run the script again, with `--overwrite` or `--keep`.
- `.claude/commands/wall-e.md` is among the files that differ → `--keep` is not possible: an old
  `/wall-e` does not update the workflow. Replace them all. The rules worth keeping go into the source
  repository, not back into the project: tell the human which ones.
