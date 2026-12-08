---
name: interrogate
description: "Use for \"interrogate\", \"adversarial review\", \"multi-model review\", \"challenge this\", \"stress test this code\", \"find blind spots\", or \"tear this apart\". Adversaries try to break a change or design, and only findings proven by a run survive."
disable-model-invocation: true
---

# Interrogate

Adversaries try to break a change or a design. A finding survives only when a run proves it. Report the findings. Do not apply fixes.

## Frame

The scope is what the user names. Otherwise it is the branch diff from its merge base with the base branch, through the working tree. State the intent with the **in-your-own-words** skill, from the user's message, the commits, and the PR description. Ask the user when the intent is unclear.

## Fan out

Default to one adversary: you, in this session, following the brief below as your own instructions. Put repro scripts in a temp directory outside the user's tree. When a repro must run or change the repo's code, use a git worktree instead of the user's tree, created only as the Worktrees section below says. Fan out to subagents only when the user asks for several adversaries or a multi-model review, or the scope is large or hard to reverse (a migration, a dropped column, a changed wire format). Then run Phase A steps 3 and 4 and Phase B of the **arena** skill with four changes. Read the `interrogate reviewers` line in place of `arena runners`, and use 2 adversaries unless the user asked for more. Copy the scope's uncommitted changes into each worktree. Spawn each adversary as a general-purpose subagent. In place of the arena task and rationale, give each adversary the scope, the intent, and this brief:

> Break this change. Prove each finding with a run against the real code, such as a failing test, a repro script, or command output that shows the wrong behavior. For a design or plan, run a prototype or probe the current tree. Keep repros in your own worktree. Report each finding with a title, the exact command, the output it printed, and the output the intent requires. Leave out anything you did not run. That covers style, naming, structure, and risks that need a future change to matter. No findings is a valid result.

## Verify

Verify each finding per arena Phase F by rerunning its command. Keep a finding when the output shows the failure and the failure breaks the intent. Drop the rest. Merge findings that share a root cause.

Skip arena Phases C, D, and E. Adversaries find different failures, so the verdict keeps every verified finding, not one adversary's list.

## Output

- **Intent**: the restatement.
- **Findings**: for each verified finding, the command, its output, how it breaks the intent, and the adversaries that found it. Say "no verified findings" when none survive.
- **Dropped**: for each adversary, the count of dropped findings and why.
- **Cleanup**: the worktrees and branches you created and that they are gone, or that you created none.

## Worktrees

This applies to every git worktree this skill creates.

**Ask first.** Before creating any worktree, ask the user (`AskUserQuestion` in Claude Code, numbered options elsewhere). Say why one is needed, how many, the path (`../<repo>-wt/<slug>-<n>`) and the branch (`wt/<slug>-<n>`), and offer the alternative of working in the current tree or a scratch directory. One question covers every worktree for this task. Create none without a yes. On a no, use the alternative.

**Record what you create.** Write every worktree path and branch you create into the todolist. Clean up only those. Never touch a worktree you did not create.

**Clean up end to end when the task is done.** Done means the result is reported and anything wanted from a worktree has been merged, copied out, or discarded on the user's say-so. Also clean up when the user abandons the task. Do not clean up earlier, and do not leave it to the user. For each recorded worktree:

1. Run `git -C <path> status --porcelain` and `git log <base>..<branch>`. If either shows work nobody has taken, show it to the user and ask before discarding it.
2. Run `git worktree remove <path>`. Add `--force` only after step 1 is settled.
3. Run `git branch -D <branch>` for the branch you created.
4. Run `git worktree prune`, then delete the parent folder if it is empty.
5. Verify: `git worktree list` shows none of your paths, `git branch --list 'wt/<slug>*'` prints nothing, and the paths do not exist. Report the result in one line. If anything remains, say what and why.
