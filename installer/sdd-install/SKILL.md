---
name: sdd-install
description: "Installs the spec-driven workflow (sdd) in the current project, or updates it: downloads its files from GitHub into .claude, and writes in CLAUDE.md that every development goes through /sdd-auto. Use only when the human asks to install, set up or reinstall the sdd workflow in a project."
---

# /sdd-install — Install the spec-driven workflow in a project

It does two things only: it downloads the workflow, and it creates or updates `CLAUDE.md`. From then on any
development goes through `/sdd-auto`, which by itself updates the workflow and prepares the project.
This skill is not part of the workflow: it lives in `~/.claude/skills/`.

## Steps

1. **Check the project** → it must be a git repository. If not, ask the human whether to run `git init`.
   Run `git status --porcelain` and remember which files already had changes: they are not yours.
2. **Install** → run `bash ~/.claude/skills/sdd-install/install.sh` from the project. Act on its output:

   | Line | Action |
   |------|--------|
   | `current`, `updated` | The workflow is in place: go on |
   | `local-changes` | The files listed differ from GitHub, and nothing was installed. See "Files that differ" |
   | `uncommitted` | The files listed hold edits that are in no commit. Tell the human, and stop |
   | `failed`, `skipped` | Nothing was installed. Give the reason, and stop |
   | `claude-md broken` | The markers `sdd:start` and `sdd:end` in the file are not one pair. Show them, and ask before you repair them |
   | `ignored` | Git ignores that path, so the workflow cannot commit it. Propose the change to `.gitignore` |

3. **Read the whole `CLAUDE.md`** → a rule in it that contradicts the new section, e.g. "make small fixes
   directly" → show it to the human, and let them choose. Never change their text on your own.
4. **Commit** → only the files of the installation: those listed by the script, `.claude/sdd/version`,
   `CLAUDE.md`, `.gitignore` if you changed it. Subject: `sdd: install the workflow`. On the
   current branch, with no push. Follow the rules of the project on commit messages. A file that already
   had changes at step 1 → do not commit it: tell the human. The workflow needs a clean working tree.
5. **Report**, in short → what was installed, what changed in `CLAUDE.md`, what is left to the human. Say
   that the rule holds from the next session, or from now if they ask for a development in this one. Do not
   run `/sdd-init`, and do not study the project: `/sdd-auto` does it at the first development.

## Files that differ

The project has its own copy of the workflow, older or edited by hand.

- Get the latest version → `git clone --depth 1 https://github.com/91kr7/spec-driven-tool-for-human.git`
  in a temporary folder. Compare the files listed with it.
- Tell the human, in plain words, which rules exist **only in the project**. A copy that is only older has
  none: say so.
- Ask: replace them all with the latest version (recommended when nothing would be lost), or keep the files
  that differ and install the rest. Then run the script again, with `--overwrite` or `--keep`.
- `.claude/commands/sdd-auto.md` is among the files that differ → `--keep` is not possible: an old
  `/sdd-auto` does not update the workflow. Replace them all. The rules worth keeping go into the source
  repository, not back into the project: tell the human which ones.
