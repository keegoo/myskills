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

## Install

Skills are symlinked into `~/.claude/skills/`, the standard location for third-party Claude Code skills.

```bash
~$ ./install.sh        # Install all skills
~$ ./install.sh digest # install a specific one
```

Then register the skills directory with Claude once:

```bash
claude config set skills_path ~/.claude/skills
```

After that, `/digest` appears in your Claude Code skill list. The symlink means editing the skill in this repo is reflected immediately — no reinstall needed.
