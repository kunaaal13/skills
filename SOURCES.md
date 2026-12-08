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
| `blast-radius`, `interrogate`, `arena`, `create-verification-skill`, `maintain-verification-skill`, `correct`, `technical-writing`, `unslop`, `how`, `why`, `in-your-own-words`, `principle-prove-it-works`, `principle-fix-root-causes`, `principle-test-behavior-not-implementation`, `principle-type-system-discipline`, `principle-encode-lessons-in-structure`, `typescript-best-practices` | backnotprop/pstack `skills/<name>` | verbatim |
| `no-prose` | backnotprop/pstack `skills/no-prose` | **patched** |
| `reflect` | backnotprop/pstack `skills/reflect` | **patched** |

## Local patches

- **`no-prose`**: the link to the Eval playbook pointed into pstack's `poteto-mode` skill, which is not installed here. Copied that playbook (`skills/poteto-mode/playbooks/eval.md` at the pin) to `skills/no-prose/references/eval.md` and pointed the link there.
- **`reflect`**: for harnesses other than Cursor it sent the agent to the `poteto-mode` skill to find the session transcript. Replaced that with the Claude Code transcript location inline.

## Known caveats

- `arena` and `interrogate` read model choices from a pstack settings file that this repo does not ship. Without it they use built-in defaults, which include a non-Claude model. In Claude Code that entry runs on the session model, so the review is less independent than their descriptions suggest.
- `create-verification-skill` writes a project skill to the harness's skill folder; check the path it picks (`.claude/skills/verify-<app>/` in Claude Code).
- `agents/openai.yaml` files are Codex metadata and have no effect in Claude Code.
