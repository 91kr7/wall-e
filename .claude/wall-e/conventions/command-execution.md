# Convention — Running commands (build and test)

Command output enters the agent's context and costs tokens: verbosity must be kept to a minimum.

## Rules

- Run builds and tests in the **least verbose variant** available; if `.archi` records the quiet
  commands, use those.
- Examples of quiet variants:
  - Maven → `mvn -q`
  - Gradle → `gradle -q`
  - Vitest → `vitest run --reporter=dot`
  - Jest → `jest --silent`
  - Karma/Angular → `ng test --watch=false` with a minimal reporter
  - Playwright → `--reporter=dot` (or `line`)
  - npm → `npm --silent run <script>`
- On failure → do NOT re-run everything in verbose mode: re-run **only the failing part** (the
  single test or module) with the detail you need.
- If the output is still long → filter it (e.g. `| tail`, `grep` on the errors) instead of reading
  it whole.

## Time limit and load

- **Every test run has a time limit** → `bash .claude/wall-e/with-limit.sh <seconds> <command>`. At the limit it
  stops the command with all its processes, and exits with 124.
- Which limit → about twice the usual duration. Unknown → 600 seconds for the tests of a batch, 2400 for a
  complete suite.
- Limit reached → do not repeat the same run. Find the test that hangs: run the files one by one.
- Nothing comes after the run in the same command, not even an `echo`: it would hide the exit code of the tests.
- Claude Code can move a long command to the background. The run goes on: wait for its end, never start it again.
- Never two complete suites at the same time. Never raise the number of workers that the project sets.
- Stop a process only by its PID, and only if you started it. Never by name or pattern.
- `.archi` or the knowledge base gives another way to run the tests → follow it.

## Who runs the tests

- **Only `wall-e-tester`**, in every phase: the full suites, the re-runs and a run on `main` included.
- The orchestrator reads the report and the diff. To confirm a result it resumes `wall-e-tester`, or
  launches it again, with the exact commands to run. It never starts a test itself.
- The build and the static check are not tests: the developer runs them, and the orchestrator can repeat them.

## Scope of execution: narrow during the batch, wider in its closing run

- While working on a module → run **only that module's tests** (idiomatic filters: `mvn -q
  -Dtest=...`, a path or pattern for Vitest/Jest, `--grep` for Playwright).
- **During the development of a batch, the e2e run stays on that batch** → only the e2e files
  written for it (by path or by title). Never the full e2e suite as an iteration loop.
- **Closing run of an intermediate batch** → the batch's own tests, plus those of any component the
  batch modified across module boundaries. Never the full e2e suite, never the whole unit suite: a
  full pass is costly and the plan's closing run proves again whatever it would prove.
- **Closing run of the last batch** → the **complete e2e suite and the whole unit/component suite**
  (all modules), once the batch's tests are green: it is the non-regression verdict over the entire
  plan.
- Which one is the last batch is decided and communicated by the **orchestrator** (`/wall-e-dev`): the
  subagent does not infer it on its own.
- If a wider run finds a failure outside the current module → it is a regression: fix it in a narrow
  scope and close with a new green run of the same breadth.
