---
name: self-improvement-plus
description: "Injects self-improvement-plus reminder with smart search and auto-promotion"
metadata: {"openclaw":{"emoji":"🚀","events":["agent:bootstrap"]}}
---

# Self-Improvement-Plus Hook

Injects an enhanced reminder during agent bootstrap with smart search and auto-promotion capabilities.

## What It Does

- Fires on `agent:bootstrap` (before workspace files are injected)
- Adds a reminder block to check `.learnings-plus/` for relevant entries
- Prompts the agent to:
  - Log corrections, errors, and discoveries
  - Use smart search for knowledge retrieval
  - Auto-promote learnings to knowledge base
  - Perform health checks

## Configuration

No configuration needed. Enable with:

```bash
openclaw hooks enable self-improvement-plus
```