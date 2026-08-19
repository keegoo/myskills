---
name: digest
description: >-
  Transcribe a podcast episode and produce a research digest — key insights,
  verbatim quotes, extended context, and learning recommendations.
  Usage: /digest <episode-number>
---

# /digest — Podcast Research Digest

Turn a podcast episode into a structured research digest: extract the 3–5 most
insightful topics, pull verbatim quotes, enrich with broader context, and
recommend learning resources.

## Prerequisites

- `rssget` configured with a feed (`rssget source <URL>` run once)
- `whisper-server` running locally on port 8080
- `ANTHROPIC_API_KEY` set in the environment

## Pipeline

### Phase 1 — Download

```bash
rssget fetch <episode-number>
```

The file lands at `~/Downloads/<podcast-title>/<number>-<title>.mp3`.

If the episode is already downloaded, skip the download and proceed with the
existing file. Use `rssget list` to confirm the episode exists in the cache.

### Phase 2 — Transcribe (via local whisper-server)

```bash
curl -s -F "file=@<path-to-mp3>" \
     -F "language=zh" \
     -F "response_format=text" \
     http://localhost:8080/inference \
     -o transcript.txt
```

If the whisper-server is not running, tell the user to start it:

```bash
whisper-server -m ~/workspace/ai.models/whisper-models/ggml-medium.bin --port 8080
```

The transcription takes ~5–15 minutes on M1 for a 1-hour episode. Show the user a
progress note. Read `transcript.txt` into the variable `TRANSCRIPT` for the next
phase.

### Phase 3 — Identify key insights (Haiku)

Send the following prompt to Claude Haiku (the fast, cheap tier). The transcript
is ~15–25k tokens for a 1-hour episode.

```
You are analyzing a podcast transcript. Your job is to find 3–5 ideas that are
genuinely insightful — novel arguments, contrarian takes, technical deep-dives,
or counterintuitive observations. Skip common knowledge, small talk,
introductions, and generic advice.

For each insight, output:

## Insight N: [One-line thesis capturing the core idea]

**What they said:**
> "[verbatim quote from the transcript]" — [speaker name if identifiable]

**Why it matters:**
[2–3 sentences connecting this to the broader AI/tech landscape. What makes it
counterintuitive, underappreciated, or ahead of its time?]

---

Podcast transcript:

###TRANSCRIPT###
```

Use the Haiku model for this pass (~$0.03). Keep the output in memory for
the next phase.

### Phase 4 — Deep enrichment (Sonnet/Opus, optional)

Ask the user: "I found N insights. Should I enrich these with deeper context and
learning resources, or is the digest above sufficient?"

If they say yes, send the following to Claude Sonnet:

```
Below are insights extracted from a podcast. For each insight, add two sections:

**Go deeper:**
Extended technical or historical context that explains WHY this insight holds up.
Draw from the model's own knowledge — related papers, historical precedents,
technical underpinnings. 3–5 sentences.

**Learn more:**
- 📄 [Specific paper or article title, and 1 sentence on why it's relevant]
- 📘 [Book recommendation, and 1 sentence on what it covers]
- 🎓 [Course, tutorial, or hands-on resource]
- 🔗 [Relevant project, repo, or tool]

Keep resources specific and high-quality. Don't list generic Wikipedia links or
introductory textbooks unless they're genuinely the best resource. Prefer primary
sources (original papers, author talks) over secondary summaries.

Insights:

###INSIGHTS###
```

Use Sonnet for this pass (~$0.10–$0.20).

### Phase 5 — Deliver

Print the final digest as rendered Markdown directly to the user. Do not save
it to disk — the output is ephemeral. If the user wants to keep it, they can
copy it or ask you to save it.

## Output format

The final digest looks like this:

```markdown
# Digest: <podcast-title> #<episode-number> — <episode-title>

**Date:** <pub-date>
**Source:** <feed-url>

---

## Insight 1: [thesis]

**What they said:**
> "verbatim quote..."

**Why it matters:**
Context and significance.

**Go deeper:**
Extended technical/historical context.

**Learn more:**
- 📄 Paper
- 📘 Book
- 🎓 Course

---

## Insight 2: ...

---

*Generated from a <duration>-minute episode. Transcription via whisper-server,
enrichment via Claude.*
```

## Edge cases

- **No insights found:** The episode may be too generic. Tell the user: "This
  episode didn't surface any specific, actionable insights. It's more of a
  general discussion. Want a straightforward summary instead?"
- **Transcript too long:** If the transcript exceeds 100k tokens, split into
  chunks, run Haiku on each, then deduplicate overlapping insights.
- **whisper-server error:** If the curl call fails, check that the server is
  running (`curl http://localhost:8080/health`). If not, offer to start it.
- **Episode already processed:** The skill no longer saves digests to disk, so
  duplicates aren't an issue. If the user asks to re-process the same episode,
  just re-run the pipeline — it's always fresh.
