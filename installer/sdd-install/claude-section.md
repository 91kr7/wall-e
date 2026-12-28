<!-- sdd:start - written by /sdd-install, do not edit by hand -->
## Development workflow

**Every development in this project goes through the spec-driven workflow, with `/sdd-auto`.**

- Development → any change to what the application does or to its code: a new feature, a change, a bug
  fix, a refactor. Its size does not matter.
- When the human asks for one → invoke the `sdd-auto` skill at once, with their request as the argument, in
  their own words. Do not edit the code first, and do not ask whether to use the workflow.
- `/sdd-auto` updates the workflow by itself before it starts.
- Not a development → questions, explanations, reviews, git operations, releases, and files that are not
  part of the application. Do these directly.
- The only exception → the human says explicitly, for that request, to work without the workflow or to use
  another of its commands (`/sdd-analyse`, `/sdd-plan`, `/sdd-dev`).
- This rule is for the main session, when a request arrives. The subagents of the workflow (`sdd-*`), and
  the session that is already running one of its commands, go on with their own step.
<!-- sdd:end -->
