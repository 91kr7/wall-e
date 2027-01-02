# WALL-E 🤖🌱

**W**orkflow **A**utomation & **LL**M Lifecycle **E**ngine: a spec-driven development workflow for
[Claude Code](https://code.claude.com/docs).

```text
      ___   ___
     ( o )=( o )
         | |
     ____|_|____
    |  WALL·E   |
  <=|  [=====]  |=>      "Directive?"
    |___________|
    (ooo)   (ooo)
```

In the film, WALL-E is the last robot at work on an abandoned Earth. For 700 years he takes a mountain of
mess, one piece at a time, and turns it into tidy cubes. Then he finds one small plant, and takes care of it.

This WALL-E does the same with software:

- the mess → a request in free text;
- the cubes → small batches, each one specified, built and tested;
- the plant → the application that works today, which nobody may break by accident.

## Quick start

You need [Claude Code](https://code.claude.com/docs), `git`, `bash` and `perl`.

**1. Get the installer**, once per computer:

```bash
git clone https://github.com/91kr7/wall-e.git
mkdir -p ~/.claude/skills
cp -R wall-e/installer/wall-e-install ~/.claude/skills/
```

**2. Install WALL-E in a project** → open Claude Code in the project, and type:

```text
/wall-e-install
```

It downloads the workflow into `.claude/`, and writes in `CLAUDE.md` that every development goes through
WALL-E.

**3. Give him a directive** → ask for what you want, in your own words. Or call him by name:

```text
/wall-e add a dark theme to the settings page
```

## What happens next

```mermaid
flowchart LR
    R([Request]) --> U[Update<br/>the workflow]
    U --> I[Prepare<br/>the project]
    I --> A[Analysis]
    A --> P[Plan]
    P --> D[Development]
    D --> T[Tests]
    T -- red --> D
    T -- green, next batch --> D
    T -- all green --> M([Merge into main])
```

1. **Update** → WALL-E compares himself with this repository, and updates the project if there is a newer
   version.
2. **Preparation**, only the first time → an empty project gets its skeleton. A project with code is
   described, and not changed.
3. **Analysis** → what you asked for, and why. No technical choice yet.
4. **Plan** → requirements that can be answered with yes or no, split into batches. One batch, one feature.
5. **Development** → the specification of each component first, then its code.
6. **Tests** → written from the requirements, never from the code. A red test goes back to the developer.
7. **Merge** into the local `main`, with no push, and a final report: what was done, and what behaves
   differently from before.

He works on his own, and stops to ask only for the decisions that are yours.

## The crew

Each step has its own agent. The one that writes the code never certifies it.

| Agent | Job | In the film he would be |
|-------|-----|-------------------------|
| `wall-e` | Leads the work and checks every step | WALL-E: curious, stubborn, never leaves a job half done |
| `wall-e-analyst` | Understands the request | EVE: scans everything, looks for the one thing that matters |
| `wall-e-architect` | Prepares the project | The Axiom: the ship must exist before the journey |
| `wall-e-planner` | Turns the analysis into batches | The compactor: big mess in, tidy cubes out |
| `wall-e-developer` | Writes specifications and code | WALL-E's hands |
| `wall-e-tester` | Finds what is wrong | M-O: *"Foreign contaminant!"* |
| You | Decide | The Captain |

There is one character that we left out on purpose: AUTO, the autopilot that stops listening to the Captain.
Here **a decision of the human always outranks one of the machine**, and it is remembered in the next cycles.

## Commands

| Command | What it does |
|---------|--------------|
| `/wall-e <request>` | The whole journey, from the request to the merge |
| `/wall-e` | Resumes the work left open |
| `/wall-e-fix <bug>` | Fixes a bug in a finished plan. No new analysis and no new plan |
| `/wall-e-look <request>` | Changes only the look: a colour, a font, a margin. No analysis and no plan |
| `/wall-e-init` | Prepares the project |
| `/wall-e-spec <rough text>` | Writes the specification with you, in as many rounds as you want |
| `/wall-e-analyse` | Writes the analysis of a request |
| `/wall-e-plan` | Turns an analysis into a plan |
| `/wall-e-dev` | Develops and tests the batches of a plan |
| `/wall-e-install` | Installs WALL-E in a project |

Most of the time you need only the first one, `/wall-e-fix` for the bugs and `/wall-e-look` for the small
touches. The commands for the single steps stop for your approval.

### Write the specification first

Start with a rough text, written or dictated:

```text
/wall-e-spec the export should also have the archived users, but only for the admin
```

- WALL-E reads the project, writes a clean specification in `.wall-e/analysis/`, and asks what is not clear.
- Keep writing to refine it. You type the command only once: it stays on until you start the development.
- In a new session, `/wall-e-spec` alone continues the open specification.
- When you like it → `/wall-e .wall-e/analysis/<file>.md`.

### Fix a bug

```text
/wall-e-fix the list stays empty when the connection comes back
```

- WALL-E finds the batch that built the function, and reopens it: the analysis and the plan stay as they are.
- First a test that fails because of the bug, then the fix, then the complete test suites, always.
- The function does what was decided, and you now want something else → it is not a bug: he passes the request
  to `/wall-e`.

### Change only the look

```text
/wall-e-look you forgot the new colour on the icon of the settings window
```

- WALL-E makes the change, looks for the same defect in the other themes and layouts, and shows you the
  screenshots.
- Then he asks which tests to run: the related ones, all of them, or none.
- It is only for **how things are drawn**. To remove a panel or to move a button is not a matter of look: he
  passes the request to `/wall-e`.

## House rules

- **Today's behavior stays**, unless you asked to change it.
- **One fact, one test, at one level.** No tests on colours and pixels, and no test that cannot fail.
- **The smallest change** that satisfies the requirement.
- **No new warnings.** A static check reads the code of every batch. He asks you once before he adds it to a
  project, and the old findings do not block the work.
- **Known defects are written down**, not forgotten: the register of the technical debt.
- **What you teach is kept** in the project, in the knowledge base.

## Where things are

In this repository:

| Path | Content |
|------|---------|
| `.claude/commands/` | The commands |
| `.claude/agents/` | The agents |
| `.claude/wall-e/conventions/` | The rules that the agents share |
| `.claude/wall-e/update.sh` | The update from GitHub |
| `.claude/wall-e/with-limit.sh` | Runs a command with a time limit |
| `installer/wall-e-install/` | The installer |

In your project, WALL-E keeps his collection in `.wall-e/`. In the film it is a truck full of lighters and
Rubik's cubes. Here it is:

| Path | Content |
|------|---------|
| `.wall-e/.archi` | The technologies and the commands of the project |
| `.wall-e/analysis/` | The analyses |
| `.wall-e/plans/` | The plans, with requirements and batches |
| `.wall-e/modules/` | The specification of each component |
| `.wall-e/gates/` | The log of every decision |
| `.wall-e/knowledge-base/` | What you taught |
| `.wall-e/tech-debt.md` | The defects left open on purpose |

## Updates

- **The workflow** updates itself to the latest release at every `/wall-e`. A release is a tag `vX.Y.Z` of this
  repository. With no release yet, he follows `main`. Files that you edited in the project are never
  replaced without asking. No network → he works with the version he has.
- **The installer** does not update itself. Pull this repository, and copy it again.

### Publish a release

What is on `main` reaches the projects only with a new tag:

```bash
git tag -a v1.0.0 -m "First release"
git push origin main v1.0.0
```

## Coming from `sdd`

This workflow was called `sdd`. Run `/wall-e-install` in a project that still uses the old name: after your
yes, it removes the old copy, renames `.sdd/` to `.wall-e/` and corrects the references.

---

*A fan tribute. WALL-E and the characters named here belong to Disney and Pixar, which have no connection with
this project. In the film, the name stands for Waste Allocation Load Lifter: Earth-Class.*
