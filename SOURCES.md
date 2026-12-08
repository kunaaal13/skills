# Sources

Every skill is vendored from a pinned commit. "Verbatim" means the files match that commit exactly.

## Pins

| Source | Pinned commit |
|---|---|
| [mattpocock/skills](https://github.com/mattpocock/skills) | `9169c92c5e536f285f006f878095963b4afc675e` |
| [backnotprop/pstack](https://github.com/backnotprop/pstack) (mirror of cursor/plugins/pstack) | `16c0dd4f8ba0b3a56e73216298948df6950f2d55` |

## Skills

| Skill | Source path | Status |
|---|---|---|
| `pr` | mattpocock/skills `skills/engineering/pr` | verbatim |
| `diagnosing-bugs` | mattpocock/skills `skills/engineering/diagnosing-bugs` | verbatim |
| `writing-for-agents` | mattpocock/skills `skills/productivity/writing-for-agents` | verbatim |
| `create-verification-skill`, `correct`, `technical-writing`, `unslop`, `how`, `why`, `in-your-own-words`, `principle-prove-it-works`, `principle-fix-root-causes`, `principle-test-behavior-not-implementation`, `principle-type-system-discipline`, `principle-encode-lessons-in-structure`, `typescript-best-practices` | backnotprop/pstack `skills/<name>` | verbatim |
| `no-prose` | backnotprop/pstack `skills/no-prose` | **patched** |
| `reflect` | backnotprop/pstack `skills/reflect` | **patched** |
| `how`, `interrogate`, `arena`, `blast-radius`, `maintain-verification-skill` | backnotprop/pstack `skills/<name>` | **patched** (spawn policy) |

## Local patches

- **`no-prose`**: the link to the Eval playbook pointed into pstack's `poteto-mode` skill, which is not installed here. Copied that playbook (`skills/poteto-mode/playbooks/eval.md` at the pin) to `skills/no-prose/references/eval.md` and pointed the link there.
- **`reflect`**: for harnesses other than Cursor it sent the agent to the `poteto-mode` skill to find the session transcript. Replaced that with the Claude Code transcript location inline.

## Spawn policy

Upstream skills spawn subagents and git worktrees by default. These patches make the cheap path the default and gate the expensive one:

- **`how`**: answers in the current session. A read-only subagent only when the question spans roughly more than 10 files or a whole subsystem, or the user asks.
- **`interrogate`**: one adversary, run in the current session. Repros that run or change the repo's code use a git worktree, not the user's tree. Subagent fan-out (2 adversaries by default) only when the user asks or the scope is large or hard to reverse.
- **`arena`**: runs only when the user asks. 2 candidates by default (was 3), one git worktree per candidate, and no cross-judge unless asked or the candidates cannot be separated.
- **`blast-radius`**: no longer suggests an `arena` for big changes. It does so only when the user asks for a second opinion.
- **`no-prose`**: stops after the audit (Steps 1 and 2). The blinded ablation eval (Step 3) runs only when asked by name.
- **`maintain-verification-skill`**: reads source itself with 3 or fewer feature files, otherwise subagents in batches of at most 3 (was all at once).

- **Worktrees (`arena`, `interrogate`)**: worktrees are the preferred isolation, but the skills must ask the user before creating any, record every worktree and branch they create (`wt/<slug>-<n>`), and clean up end to end when the task is done or abandoned: check for untaken work, `git worktree remove`, delete the branch, `git worktree prune`, then verify nothing remains. They never touch worktrees they did not create. The shared `## Worktrees` section appears in both skills and must stay identical.

To tune the thresholds, edit the sentences these patches added; each is one or two lines.

## Known caveats

- `arena` and `interrogate` read model choices from a pstack settings file that this repo does not ship. Without it they use built-in defaults, which include a non-Claude model. In Claude Code that entry runs on the session model, so the review is less independent than their descriptions suggest.
- `create-verification-skill` writes a project skill to the harness's skill folder; check the path it picks (`.claude/skills/verify-<app>/` in Claude Code).
- `agents/openai.yaml` files are Codex metadata and have no effect in Claude Code.
