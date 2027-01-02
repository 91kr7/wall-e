# Convention — Static check

A linter reads the code without running it. It is fast, and it gives the same answer every time. It finds what the
tests do not see: functions too complex, security patterns, unused code. It does not replace any test.

## The command

- One row in the section **Commands** of `.wall-e/.archi` → `Static check`, with the quiet command.
- It reads the source code of the whole project. Test files and generated code are left out.
- The findings that were there before are in the baseline file of the tool: they do not fail the command.
- The tool has no baseline → the command takes `<files>`, and only the findings on the lines that the batch
  changed count.
- The human does not want it → the row says `none, decision of the human, <date>`.

## The rule

- **The exit code decides**: 0 passes, anything else blocks the batch. Nobody judges whether a finding matters.
- Fix a finding with the smallest change, then build again.
- Old findings stay in the baseline. Nobody fixes them in passing → convention `minimal-intervention.md`.
- A finding is wrong → turn off that rule for that line only, with the reason in the same line, and report it.
- The baseline only gets shorter. A change removes an old finding → remove its entry too, e.g. with
  `--prune-suppressions` of ESLint.
- Only the human decides to add entries to the baseline, or to turn off a rule for the whole project.

## By role

- **Developer** → runs it after the green build. Development ends when both pass.
- **Orchestrator** → runs the same command in gate G4, and takes care of the setup.
- **Architect** → writes the row in `.archi`, and does the setup on a static check request.

## Setup (orchestrator)

Once for each project, when `.archi` has no `Static check` row:

1. **Ask the human** at the start of the run: it adds a development dependency and a configuration to their
   project. Recommend it, and name the tool.
2. **No** → write the row with their decision, and commit it with the next step. Never ask again.
3. **Yes** → on the branch of the cycle and before its next batch, launch `wall-e-architect` with a **static check
   request**: the tool and the date.
4. Check its work: only dependencies, configuration, baseline and `.archi` changed. The build is green, and the
   static check exits with 0.
5. **Commit** it alone: `wall-e: add the static check`.
6. The setup fails → undo its files, go on without the check, and say so in the final report.

## Tools to propose

Prefer a tool that the project already has.

| Stack | Tool |
|-------|------|
| TypeScript, JavaScript | ESLint with `typescript-eslint` and `eslint-plugin-sonarjs`; for React also `eslint-plugin-react-hooks` |
| PHP | PHPStan; for WordPress also PHPCS with the WordPress rules, which check the escaping of the output |
| Kotlin, Android | detekt |
| Java | PMD |
| Python | Ruff |

- Start from the recommended rules of the tool, without the rules of pure style and formatting.
