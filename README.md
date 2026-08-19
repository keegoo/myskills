# myskills

## digest — Podcast Research Digest

Turn a podcast episode into a structured research digest: extract the 3–5 most insightful topics, pull verbatim quotes, enrich with broader context, and recommend learning resources.

```bash
/digest 175
```

It downloads the episode via [rssget][dgt-1], transcribes it with a local
[whisper-server][dgt-2], then uses Claude Haiku to find key insights and Claude Sonnet
for deep enrichment. The final digest is printed as rendered Markdown to the
screen.

**Requirements:** `rssget`, `whisper-server`.

[dgt-1]: https://github.com/keegoo/rssget
[dgt-2]: https://github.com/ggml-org/whisper.cpp

## development-coach — Development Planning

Turn a requirement, feature idea, or vague concept into a clear, sequential development plan. The output is a single canonical artifact, `docs/development-plan.md`, with a goal, architecture, and `TASK-00N` tasks — each with acceptance criteria and verification steps — for a human to review and execute one task at a time.

```bash
/development-coach
```

## Install

Each skill is a directory containing `SKILL.md`:

```text
development-coach/SKILL.md
digest/SKILL.md
```

`install.sh` copies them into `~/.claude/skills/<name>/SKILL.md`, the standard location for third-party Claude Code skills.

```bash
~$ ./install.sh                     # Install all skills
~$ ./install.sh development-coach   # install a specific one
```

Then register the skills directory with Claude once:

```bash
claude config set skills_path ~/.claude/skills
```

After that, `/digest` and `/development-coach` appear in your Claude Code skill list. To update a skill later, re-run `./install.sh <skill>`.
