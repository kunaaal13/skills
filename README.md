# skills

A small, pinned set of agent skills for day-to-day engineering work with coding agents: code review, debugging, verification testing, and writing docs and agent instructions.

Most skills here are vendored from other people's open-source repositories at an exact commit, so they only change when this repo does. A few carry small local patches. See [SOURCES.md](SOURCES.md) for where every skill comes from and what was changed.

## Install

Uses the [`skills` CLI](https://skills.sh). This installs the real files into `~/.agents/skills` and symlinks them into Claude Code:

```sh
bunx skills add kunaaal13/skills -g -a universal claude-code -y
```

Install only some skills with `-s`, for example `-s pr diagnosing-bugs`. Update with `bunx skills update -g`.

## What's inside

| Group | Skills |
|---|---|
| Review and debugging | `diagnosing-bugs`, `blast-radius`, `interrogate`, `arena` |
| PRs and writing | `pr`, `technical-writing`, `unslop`, `no-prose`, `writing-for-agents` |
| Verification | `create-verification-skill`, `maintain-verification-skill`, `principle-prove-it-works` |
| Engineering principles | `principle-fix-root-causes`, `principle-test-behavior-not-implementation`, `principle-type-system-discipline`, `principle-encode-lessons-in-structure`, `typescript-best-practices` |
| Understanding and process | `how`, `why`, `reflect`, `correct`, `in-your-own-words` |

Most are manual: you run them as slash commands. Some skills call each other (`interrogate` uses `arena`, `no-prose` uses `principle-encode-lessons-in-structure`), so install them together.

## Checking upstream

```sh
scripts/check-upstream.sh
```

Lists vendored files that changed upstream since the pinned commit. Nothing is pulled in automatically. Review the upstream diff, then copy changes over by hand and update the pin in `SOURCES.md`.

## Credits and licenses

Everything here comes from MIT-licensed projects. The original license texts are in [`third-party-licenses/`](third-party-licenses/):

- [mattpocock/skills](https://github.com/mattpocock/skills) by Matt Pocock
- [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan (poteto), via the [backnotprop/pstack](https://github.com/backnotprop/pstack) mirror

`pr` also credits Dex Horthy and HumanLayer's `show-me` skill, see `skills/pr/CREDITS.md`. Local patches and these repo files are MIT, see [LICENSE](LICENSE).
