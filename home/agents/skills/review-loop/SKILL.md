---
name: review-loop
description: >
  Review a change and fix what is worth fixing, in a loop: a fresh context reviews with
  /code-review (plus /security-review when the change is security-sensitive) and only reports,
  you judge each finding, fix, and run the checks, then review again until a round has nothing
  new worth fixing, at most five rounds. Use when asked to review and fix in a loop, "review
  until clean", or to run /code-review repeatedly on some changes. work-ticket, work-stack, and
  work-feature use it for their review step.
argument-hint: "[max rounds] [low|medium|high|xhigh|max] [paths, --commit <sha>, or --from <ref> --to <ref>] [-B <background file>] [--commit-rounds]"
---

# Review and fix in a loop

Review the change named in `$ARGUMENTS`, fix what is worth fixing, and review again, until a
round has nothing new worth fixing or the round cap is hit. Each review runs in a fresh context
that only reports, never in yours; you judge and fix.

`/code-review` always returns findings, even on clean code, and each review comments on the
previous round's fixes. A loop that waits for an empty review never ends. So the loop ends on
your judgment ("nothing new here is worth fixing"), not on an empty review, and later rounds
hold the loop's own code to a higher bar.

## Inputs

- **Max rounds:** a leading number in the arguments, else 5.
- **Level:** `low`, `medium`, `high`, `xhigh`, or `max` in the arguments, else `high`. Every
  round's `/code-review` runs at it; higher levels find more and cost more tokens per round.
- **Scope:** paths, `--commit <sha>`, or `--from <ref> --to <ref>`. With none, the workspace
  (staged, unstaged, and untracked). If the working tree holds unrelated work, narrow the scope
  to the files that belong to the change and say which you excluded.
- **Background:** the file given with `-B` (usually acceptance criteria). Without one, write a
  sentence or two on what the change does to a file in the scratchpad and use that.
- **`--commit-rounds`:** commit each round's fixes in the repo's commit style, with messages
  that follow the `no-slop` skill. Without it, do not stage or commit.

## Permissions

Allowed without asking: editing files in scope, running the project's checks, invoking the
review skills, and spawning the review subagent. Ask first: changes outside the scope, and
anything that changes the design or scope of the change.

## 1. Before the first round

- **Target.** Turn the scope into `/code-review` args: `<from>...<to>` for a range,
  `<sha>^...<sha>` for a commit, the paths for paths, nothing for the workspace. That target
  is for round 1 only.
- **Base.** Record where the change starts: `<from>` for a range, `<sha>^` for a commit, the
  current `HEAD` for paths and the workspace. From round 2 on, review everything from the base
  to the working tree (`git diff <base>` plus untracked files, limited to the scope's paths), so
  the loop's fixes are reviewed whether they are committed or not. A fixed range or commit
  target would miss them, and with `--commit-rounds` an empty workspace diff would end the loop
  without reviewing its own fixes.
- **Security-sensitive?** Decide from the diff whether the change touches authentication or
  authorization, sessions, tokens, secrets, or crypto; handles untrusted input (request
  parsing, uploads, file paths, deserialization); builds SQL, shell commands, HTML, or URLs from
  data; changes permission checks, network-facing endpoints, CORS, or infra and access config;
  handles personal data; or adds or upgrades dependencies. If so, round 1 also runs
  `/security-review`. Later rounds run it only if the previous round's fixes touched sensitive
  code. `/security-review` takes no target and reviews the branch's pending changes, so for a
  commit or range scope, name the commits and files in its args (or the brief) and keep only
  its findings in them.
- **Runners.** A review skill either forks into its own agent (the Skill tool result says so,
  for example with a `forked` status) or loads its instructions into your turn. Which one can
  change between versions of Claude Code, so find out instead of assuming: invoke each skill
  directly the first time and record how it ran. A Forked skill is already a fresh context, so
  keep invoking it directly; wrapping it in a subagent only adds an agent that relays its
  report. An Inline skill must not review in your context: stop reading its instructions and
  run it in the review subagent from then on.
- **Ledger.** Keep a list of every finding judged so far: location, a one-line gist, the
  verdict (Fixed, Skipped with reason, Asked), and the round. It is how you recognize repeats.

## 2. Each round

1. **Review.** Invoke each Forked (or not yet seen) skill directly with its args (for
   `code-review`: `<level> --max-findings default <target args>`; never `--fix` or
   `--comment`). When the target is not empty, append `(Background, not part of the target:
   <background file>; read it first. Report findings only.)`; with an empty target that text
   would be taken for the target, so leave it out. Put every Inline skill in one
   `general-purpose` subagent with the brief below, a new one each round so it reads the code
   fresh, and spawn none if no skill is Inline. If you were told to give the review subagent
   instructions (such as a by-hand fallback when a skill fails), give them to it, spawning it
   for them if needed. Wait for every result, including a fork's background notification, and
   do not review the same diff yourself meanwhile.
2. **Judge** each finding against the code, reading whatever it needs. First check it against
   the ledger: a finding that matches one already there (same location or same underlying
   issue, even reworded or moved a few lines) is a **Repeat**. Do not reopen it, unless it was
   Fixed and the fix demonstrably did not work.

   Verify each remaining finding before judging it. Read the flagged code and what it depends
   on (callers, effect deps, the module a test mocks). Unverified `/code-review` findings tend
   to be wrong in the same few ways:
   - **Real?** Trace the failure scenario through the code. It is a false positive if an
     earlier step makes it impossible (state cleared first, a guard upstream, an input that
     can't occur).
   - **In the change?** Check the line is added or changed in the scoped diff. A line only
     moved, or behavior that predates the change, is out of scope: Skip it, or Ask if it is a
     serious bug.
   - **Intended?** If a nearby comment or the background says the behavior is deliberate, Skip
     it, unless the design itself is worth questioning; then it is an Ask.
   - **Suggested fix correct?** Don't apply a reviewer's fix as written. Check it type-checks
     against the real types and keeps every path the original covered. A cast that looks
     unnecessary may be forced by a mock, and a one-line simplification may drop a case.

   Judge what survives:
   - **Fix:** correctness bugs, real vulnerabilities, missed edge cases, and missing tests. In
     round 1 also cheap, clear improvements.
   - **Skip:** false positives; cleanup, simplification, efficiency, and altitude suggestions
     after round 1; and suggestions that are out of scope or contradict repo conventions. Keep
     the reason.
   - **Ask:** anything that changes the design or scope. Collect these and ask once, at the end
     of the loop, unless an answer blocks the remaining work.

   From round 2 on, a finding about code you changed in an earlier round of this loop is Fix
   only if it is a correctness bug or a real vulnerability. Skip the rest as "loop-written, not
   worth another round".
3. **Stop** if nothing is new and judged Fix: every finding was a Repeat, a Skip, or an Ask.
   Five findings that are all repeats or not worth fixing is a clean round, not a reason to go
   again.
4. **Fix** each Fix finding in the style of the surrounding code. Then run the project's own
   checks for the touched files (lint, format, type check, and tests; follow `AGENTS.md` or
   `CLAUDE.md` for how), and fix any failure your fixes caused. When a fix changes runtime
   behavior and the app can be run, check it in the app.
5. **Commit** the round's fixes if `--commit-rounds` was given.
6. Start the next round, reviewing from the base to the working tree (see **Base**), so this
   round's fixes get reviewed too. After the last allowed round, stop even if findings remain,
   and list them.

## Subagent brief

For the round's Inline skills only. List each with its args (for `code-review`, the level and
target args; from round 2, the base-to-working-tree diff), add any instructions you were told
to give the subagent, and fill in the background file.

> Review this change and report findings only: do not edit files, commit, or post anything.
> The change is described in `<background file>`; read it first.
>
> Invoke each of these skills in turn, with the args given: `<skill: args>`, ... Do not pass
> `--fix` or `--comment`. If a skill forks into its own agent, wait for its report before you
> reply.
>
> If a skill reports findings through a tool, also include them in your final message. Return
> each finding as: source (the skill's name), `path:start_line[-end_line]`, category, what is
> wrong, and the concrete failure it causes. Say whether the review covered untracked files.

## 3. Report

In a few lines: how many rounds ran and why the loop stopped (nothing new worth fixing, or the
cap); each fix, with where it was and how it was verified; findings skipped (with reasons),
repeats, and findings left open; questions collected as Ask; whether `/security-review` ran and
why; how each review skill ran (Forked or Inline); and the results of the checks. When another
skill invoked this one, return the report to it for its own report.
