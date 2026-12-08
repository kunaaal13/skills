---
name: arena
description: "Spawn N parallel candidates at the same task, pick a base, graft the strongest parts of the losers into it. Use for /arena, 'arena this', 'throw it in the arena', or when one attempt at a non-trivial artifact would lock in the wrong shape."
disable-model-invocation: true
---

# Arena

**Spawn policy.** Run an arena only when the user asks for one by name or asks for several independent attempts. Default to 2 candidates, a git worktree per candidate (after asking, see Worktrees below), and no cross-judge. Go beyond that only when the user asks, or when Phase D cannot separate the candidates.

Open a todolist with one entry per phase (Frame, Fan out, Cross-judge, Pick, Graft, Verify, Clean up) before launching anything.

## Phase A: Frame

Every candidate gets the same prompt, so the prompt is the contract.

1. State the artifact each candidate is producing.
2. Derive the rubric, 3-6 concrete gradeable criteria for what success looks like on *this* task. It is the picker's tool in Phase D. Candidates only see the task.
3. Pick the runners from the `arena runners` line in the pstack settings file (`~/.cursor/rules/pstack-models.mdc` in Cursor, `~/.claude/rules/pstack-models.md` in Claude Code, `~/.agents/pstack-models.md` in other harnesses), by default `claude-fable-5-2-high`, `claude-opus-5-5-high-fast`, and `gemini-4-neon-xhigh`. Use the first two unless the user asked for more. An `auto` or `inherit-parent` entry is the parent model, so omit `model` and spawn a general-purpose subagent (`generalPurpose` in Cursor). If your subagent tool rejects a slug, use the nearest valid slug of the same family from its error message or your harness's model list, or drop the seat, keep at least two runners, and say so. Families go by prefix, and the longest match wins: `claude-fable-*`, `claude-*`, and `gemini-*`, after dropping a leading `cursor-`. Any other slug's family is its text before the first hyphen. Spawn more for multiple design directions, and repeat one model when the work is generation-bound, not judgment-sensitive. Pick each subagent's reasoning level per the Subagents section of the **poteto-mode** skill.
4. Give each candidate its own output location: a git worktree, created only as the Worktrees section below says, per the **separate-before-serializing-shared-state** principle skill. If the user declines worktrees, use `/tmp/arena-<slug>/candidate-<n>/`.

## Phase B: Fan out

Spawn all N subagents in one message with `run_in_background: true`, each with the task, the path to the shared grounding, its own output path, and instructions to produce the artifact and a short rationale naming the alternatives it considered and what it rejected.

If a candidate produces no output, proceed with N-1 and note the dropout.

## Phase C: Cross-judge

Skip this phase unless the user asked for a judge or Phase D cannot separate the candidates. After all Phase B candidates complete, spawn one readonly judge from the `arena cross-judge pool` line in the pstack settings file (`~/.cursor/rules/pstack-models.mdc` in Cursor, `~/.claude/rules/pstack-models.md` in Claude Code, `~/.agents/pstack-models.md` in other harnesses), by default `claude-opus-5-5-high-fast`, `gemini-4-neon-xhigh`. The judge is never from the parent's vendor, and Fable counts as Claude for that check, so use the first entry from another vendor. An `auto` or `inherit-parent` entry is the parent model. If you do not know the parent's model, use the first real slug and say that the vendor check did not run. If your subagent tool rejects a slug, use the nearest valid slug of the same family from its error message or your harness's model list, then the next such entry, or skip the judge, and say so. While you read in Phase D, the judge scores each candidate, by path label, on each rubric criterion and recommends a base.

## Phase D: Pick a base

Read every candidate end to end before picking. Score each against the rubric criterion by criterion, not on holistic feel, and compare with the cross-judge when Phase C ran one. Agreement on the base confirms the pick. Disagreement means one of you is biased or the rubric was ambiguous. Read both rationales before deciding.

Pick the base a future maintainer can extend most easily without breaking invariants. When two feel tied, prefer the cleaner boundary or smaller API, per the Laziness Protocol.

## Phase E: Graft

Walk each losing candidate once more for what is worth porting into the base, usually one or two things per candidate, not most of it. Fold each graft in by hand, per the **redesign-from-first-principles** principle skill, so the result stays coherent under one mental model. Don't paste mechanically.

If the candidates converge on one shape, that is strong agreement. Note it and ship the consensus shape. No graft is needed. If they wildly diverge, Phase A was under-specified. Reframe and re-run rather than averaging the divergence.

## Phase F: Verify

Verify the synthesized artifact like any other output, per the **prove-it-works** principle skill. If verification finds a problem the arena missed, either Phase A was wrong (re-frame and re-run) or a candidate caught it and you missed the graft (go back to Phase E). Don't paper over it.

## Phase G: Clean up

When the artifact is verified and reported, or the user abandons the run, remove every worktree, branch and scratch directory this run created, as the Worktrees section below says.

## Outputs

One synthesized artifact, with a short synthesis note alongside naming the base and why, the cross-judge's verdict or that Phase C skipped the judge, each graft with its source candidate, what was rejected and why, any convergence or dropouts, and the verification result. Add one line for the cleanup result.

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
