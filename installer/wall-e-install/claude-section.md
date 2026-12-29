<!-- wall-e:start - written by /wall-e-install, do not edit by hand -->
## Development workflow

**Every development in this project goes through the WALL-E workflow, with `/wall-e`.**

- Development → any change to what the application does or to its code: a new feature, a change, a bug
  fix, a refactor. Its size does not matter.
- When the human asks for one → invoke the `wall-e` skill at once, with their request as the argument, in
  their own words. Do not edit the code first, and do not ask whether to use the workflow.
- `/wall-e` updates the workflow by itself before it starts.
- Not a development → questions, explanations, reviews, git operations, releases, and files that are not
  part of the application. Do these directly.
- The only exception → the human says explicitly, for that request, to work without the workflow or to use
  another of its commands (`/wall-e-spec`, `/wall-e-analyse`, `/wall-e-plan`, `/wall-e-dev`).
- **Spec mode** → after `/wall-e-spec`, the next messages of the human refine the specification, with no need
  to repeat the command. Do not start `/wall-e` for them, until the human asks to develop the specification.
- This rule is for the main session, when a request arrives. The subagents of the workflow (`wall-e-*`), and
  the session that is already running one of its commands, go on with their own step.
<!-- wall-e:end -->
