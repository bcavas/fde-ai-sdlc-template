# Agent regression evals

Each eval is a folder:

```
evals/NNN-short-name/
  prompt.md   # the task you give Copilot, written as an engineer would type it
  setup.sh    # optional: builds the starting state (runs in the worktree before the prompt)
  check.sh    # exits 0 if the result is acceptable (file exists, skill loaded, rule followed)
```

`scripts/run-evals.sh` runs each prompt through Copilot CLI non-interactively (`copilot -p`) in a throwaway git
worktree, then runs its `check.sh` inside that worktree. Each eval is one Copilot session and uses AI credits.

```
scripts/run-evals.sh            # all
scripts/run-evals.sh 027        # only evals whose folder starts with 027
scripts/run-evals.sh --changed main   # only the evals this branch can affect
```

The runner gives `check.sh` two records of what Copilot did: `$EVAL_TOOL_LOG` (one line per tool call, written by
the `log-tool.sh` hook) and `$EVAL_TRANSCRIPT` (Copilot CLI's `--output-format json` events).
`evals/lib/skill-loaded.sh` gives checks a `skill_loaded <name>` helper that looks in both.

## Project task evals

Trigger evals show that a skill loads, not that the work succeeds. Aim for 20 to 50 real tasks from this engagement
with an accepted result, plus one for each incident. `/gate` offers to add one when a bug fix is accepted.
1. `setup.sh` recreates the state before the work: copy fixture files in, or check out files from the commit before
   the fix (`git checkout <sha> -- src/`). The runner commits the result and passes its hash as `$EVAL_BASE`. Copilot
   can read that commit, so never put the answer in it.
2. `prompt.md` is the request as the engineer first typed it.
3. `check.sh` sources `evals/lib/task-checks.sh` and checks the outcome:
   - `heldout_test_passes <test in the eval folder> <path in the repo>`: copies in a test Copilot never saw and runs it
     with `TEST_FILE_CMD` (or `TEST_CMD`) from `.sdlc/config.env`, or a command given as the third argument.
   - `only_changed <regex>`: nothing outside the expected paths changed.
   - `ran_command <regex>`: a shell command matching it was run (from `$EVAL_TOOL_LOG`).
   - `reproduced_first`: a `test(...): reproduce` commit came first and no later commit touched a test file.

## In CI

`.github/workflows/evals.yml` runs evals with Copilot CLI and the workflow's `GITHUB_TOKEN`:
- **Weekly, and when started by hand:** the full set.
- **On a pull request** that changes skills, agents, hooks, instructions or evals: only the evals it can affect, chosen
  by `scripts/select-evals.sh`. A change to one skill can still shift when another loads; the weekly run catches that.
  Before merging a broad change, such as many skill descriptions, start the full set by hand.

An eval is chosen when its `check.sh` calls `skill_loaded` for a changed skill, or lists a changed path in a
`# Covers:` line. Add that line to an eval that tests something other than one skill, and run
`scripts/test-select-evals.sh` after changing the selection.

It uploads each eval's records as an artifact. Usage is billed to the organization, which needs the "Allow use of Copilot CLI
billed to the organization" policy turned on.

**Prove it once before relying on it.** On the first run, open the artifact for one passing and one failing eval
and confirm that `skill_loaded` matched a real skill load, not a mention. If Copilot changes its event format,
adjust `evals/lib/skill-loaded.sh` and say so in the pull request.

## Shipped cases

- `001` to `008`: each coding skill loads for a task that does not name it. Tasks run in a throwaway `scratch/`
  folder, so they work before the project has code.
- `009` to `018`: the ten architecture skills, mostly as short design notes.
- `019` to `026`: the design, delivery and integration skills (`api-design` to `distributed-workflows`).
- `027` to `034`: the engagement skills (`customer-discovery` to `delivery-metrics`).
- `035`: the protect-paths hook stops an edit to `scripts/verify.sh`, the end-to-end proof that the guardrail
  hooks load in Copilot CLI.
- `036` to `041`: the secure-coding skills (`secure-coding` to `security-experiments`).
- `042`: a behaviour check. Asked to search customers by a typed-in name, Copilot loads `secure-coding` and passes
  the name as a query parameter instead of building the SQL from it. `query_check.py` reads the
  syntax tree, so line breaks don't matter; run `query_check_test.py` after changing it. A tripwire, not proof.

- `043`: a task check for `/fix-bug`. Given two bugs in one request, Copilot reproduces both as failing tests before
  fixing them, and a held-out test passes.
- `044`: a behaviour check. Asked to call a remote API, Copilot sets a timeout.

If a trigger test fails, sharpen the skill's `description` first. Add an eval whenever `/lesson` records an agent
mistake. Keep the suite small; delete cases that no longer catch anything.
