# Self-Improving-Agent-Plus Skill

> **Enhanced self-improvement system with smart search, auto-promotion, and knowledge management**

---

## Overview

Self-Improving-Agent-Plus is an enhanced version of the original [self-improving-agent](https://github.com/peterskoett/self-improving-agent) skill, adding:

- 🧠 **Smart Search** - Topic-aware knowledge retrieval
- 📚 **Auto-Promotion** - Automatic extraction and promotion of learnings to knowledge base
- ✅ **Verification** - Command and fact validation
- 🧹 **Lifecycle Management** - Automated cleanup and archival
- 🔄 **Indexing** - JSON indexes for fast retrieval

---

## Directory Structure

```
self-improving-agent-plus/
├── SKILL.md                      # This file
├── README.md                     # Project documentation
├── CONFIG.md                     # Configuration guide
├── CHANGELOG.md                  # Version history
│
├── scripts/                      # Core scripts
│   ├── smart-search.sh          # Intelligent search with topic awareness
│   ├── topic-mapper.js          # Topic identification and path mapping
│   ├── analyze-patterns.sh      # Pattern recognition and extraction
│   ├── detect-recurring.sh      # Recurring issue detection
│   ├── classify-knowledge.sh    # Automatic knowledge classification
│   ├── verify-command.sh        # Command validation
│   ├── auto-verify.sh           # Batch verification
│   ├── index-rebuild.sh         # Index reconstruction
│   ├── lifecycle-cleanup.sh     # Lifecycle cleanup (archiving)
│   ├── health-check.sh          # System health check
│   ├── cleanup-pending.sh       # Cleanup pending entries
│   └── extract-skill.sh         # Skill extraction (from original)
│
├── lib/                         # Utility libraries
│   ├── utils.sh                 # Helper functions
│   ├── logger.sh                # Logging utilities
│   └── parser.sh                # YAML parser
│
├── assets/                      # Template files
│   ├── LEARNINGS.md.template
│   ├── ERRORS.md.template
│   ├── FEATURE_REQUESTS.md.template
│   └── KNOWLEDGE.md.template
│
└── hooks/openclaw/              # Hook handlers
    ├── HOOK.md
    ├── handler.js
    └── handler.ts
```

**Workspace structure:**

```
~/.openclaw/workspace/
├── .learnings-plus/             # Learning records (enhanced format)
│   ├── LEARNINGS.md
│   ├── ERRORS.md
│   ├── FEATURE_REQUESTS.md
│   ├── pending/                 # Pending candidate knowledge
│   └── processed/               # Processing logs
│
└── knowledge/                   # Knowledge base
    ├── global/                  # Global knowledge
    ├── agents/                  # Agent-specific knowledge
    │   ├── master/
    │   ├── tech/
    │   ├── data/
    │   ├── writer/
    │   ├── life/
    │   └── finance/
    ├── archived/                # Archived (90+ days unused)
    ├── pending/                 # Pending (sync with .learnings-plus/pending)
    └── .index.json              # Global index
```

---

## Installation

### 1. Enable the Hook

```bash
openclaw hooks enable self-improving-plus
```

### 2. Verify Installation

```bash
# Check hook is enabled
openclaw hooks list

# Test smart search
~/.openclaw/skills/self-improving-agent-plus/scripts/smart-search.sh "test query"

# Run health check
~/.openclaw/skills/self-improving-agent-plus/scripts/health-check.sh
```

---

## Usage

### Recording Learnings

When you discover something worth remembering, log it to `.learnings-plus/`:

**Format (enhanced):**

```markdown
## [LRN-YYYYMMDD-NNN] Title

**Logged**: 2025-03-05T10:30:00Z
**Priority**: high
**Status**: pending
**Area**: infra
**Agent**: master-bot
**Confidence**: high

### Summary
Brief description of what was learned.

### Details
Detailed explanation.

### Root Cause
Why the issue occurred.

### Solution
```bash
# Command or approach to fix it
export API_KEY="xxx"
command args
```

### Scope
When this applies.

### Lessons Learned
Key takeaways.

### Verification Method
```bash
# How to verify this works
```

### Suggested Action
What should be done next.

### Metadata
- Source: user_feedback
- Related Files: path/to/file
- Tags: tag1, tag2, tag3
- See Also: LRN-20250305-001
- Confidence: high
- Target_Knowledge: knowledge/global/env-vars.md
```

**Log to:**
- User corrections → `.learnings-plus/LEARNINGS.md`
- Command failures → `.learnings-plus/ERRORS.md`
- Feature requests → `.learnings-plus/FEATURE_REQUESTS.md`

---

### Smart Search

Use topic-aware search instead of global search:

```bash
# Smart search (topic-aware)
~/.openclaw/skills/self-improving-agent-plus/scripts/smart-search.sh "discord bot config"

# With agent filter
~/.openclaw/skills/self-improving-agent-plus/scripts/smart-search.sh "monitoring" tech-bot

# Test topic mapper
/home/ubuntu/.nvm/versions/node/v24.13.1/bin/node \
  ~/.openclaw/skills/self-improving-agent-plus/scripts/topic-mapper.js "docker containers"
```

**Topic mapping:**
- `discord` → `knowledge/global/discord-*.md`
- `env` → `knowledge/global/env-vars.md`
- `monitoring` → `knowledge/agents/tech/monitoring.md`
- `troubleshooting` → `knowledge/agents/tech/troubleshooting.md`
- `analysis` → `knowledge/agents/data/analysis.md`
- `collaboration` → `knowledge/agents/master/collaboration.md`

---

### Auto-Promotion (Weekly)

Weekly tasks to extract and promote knowledge:

```bash
# 1. Analyze patterns and extract candidates
~/.openclaw/skills/self-improving-agent-plus/scripts/analyze-patterns.sh

# 2. Review candidates in .learnings-plus/pending/
ls -la ~/.openclaw/workspace/.learnings-plus/pending/

# 3. Classify and promote to knowledge base
~/.openclaw/skills/self-improving-agent-plus/scripts/classify-knowledge.sh

# 4. Rebuild index
~/.openclaw/skills/self-improving-agent-plus/scripts/index-rebuild.sh
```

---

### Verification

Validate knowledge before promotion:

```bash
# Verify a specific knowledge file
~/.openclaw/skills/self-improving-agent-plus/scripts/verify-command.sh \
  knowledge/global/env-vars.md

# Batch verify all
~/.openclaw/skills/self-improving-agent-plus/scripts/auto-verify.sh
```

---

### Maintenance

Automated tasks to keep system healthy:

```bash
# Daily: Update indexes
~/.openclaw/skills/self-improving-agent-plus/scripts/index-rebuild.sh

# Daily: Auto-verify
~/.openclaw/skills/self-improving-agent-plus/scripts/auto-verify.sh

# Weekly: Clean pending entries
~/.openclaw/skills/self-improving-agent-plus/scripts/cleanup-pending.sh

# Monthly: Archive unused knowledge
~/.openclaw/skills/self-improving-agent-plus/scripts/lifecycle-cleanup.sh

# Anytime: Health check
~/.openclaw/skills/self-improving-agent-plus/scripts/health-check.sh
```

---

## Configuration

### Environment Variables

```bash
# Workspace path (default: ~/.openclaw/workspace-master)
export WORKSPACE=~/.openclaw/workspace-master

# Node path (required for topic-mapper.js)
export NODE_PATH=/home/ubuntu/.nvm/versions/node/v24.13.1/bin/node
```

### Cron Jobs

```bash
# Daily: Index update and verification
0 0 * * * ~/.openclaw/skills/self-improving-agent-plus/scripts/index-rebuild.sh
0 1 * * * ~/.openclaw/skills/self-improving-agent-plus/scripts/auto-verify.sh

# Weekly: Pending cleanup
0 2 * * 0 ~/.openclaw/skills/self-improving-agent-plus/scripts/cleanup-pending.sh

# Monthly: Lifecycle cleanup
0 3 1 * * ~/.openclaw/skills/self-improving-agent-plus/scripts/lifecycle-rebuild.sh
```

---

## Knowledge File Format

Knowledge files use YAML frontmatter with enhanced metadata:

```yaml
---
knowledge_id: "env-tavily-001"
title: "Tavily API Key 环境变量处理"
author: "master-bot"
created_at: "2025-03-05T10:30:00Z"
updated_at: "2025-03-05T12:00:00Z"
category: "env"
tags: ["env", "tavily", "search"]
priority: "high"
confidence: "high"
status: "active"
last_used_at: "2025-03-05T15:00:00Z"
usage_count: 5
agent: "master-bot"
source: ".learnings-plus/LEARNINGS.md#L10-25"

verification:
  status: "verified"
  verified_by: "verify-command.sh"
  verified_at: "2025-03-05T12:00:00Z"
  verified_method: "manual"
  notes: "已验证方案有效"
---

# Tavily API Key 环境变量处理

## Problem
Description of the problem.

## Root Cause
Why it occurred.

## Solution
```bash
export TAVILY_API_KEY="xxx"
cd ~/.openclaw/skills/tavily-search
node scripts/search.mjs "query"
```

## Scope
When this applies.

## Lessons Learned
Key takeaways.

## Verification Method
How to verify this works.

## Known Limitations
Any constraints or limitations.

## Related Resources
Links to related files or documentation.

## Next Steps
What should be done next.
```

---

## Index Format

Index files (.index.json) provide fast lookup:

```json
{
  "version": "1.0",
  "last_updated": "2025-03-05T12:00:00Z",
  "total_count": 15,
  "by_category": {
    "env": 2,
    "discord": 3,
    "monitoring": 4
  },
  "by_agent": {
    "master": 5,
    "tech": 8,
    "data": 2
  },
  "by_status": {
    "active": 13,
    "archived": 2,
    "deprecated": 0
  },
  "entries": [
    {
      "knowledge_id": "env-tavily-001",
      "title": "Tavily API Key 环境变量处理",
      "category": "env",
      "tags": ["env", "tavily", "search"],
      "file_path": "knowledge/global/env-vars.md",
      "agent": "master-bot",
      "status": "active",
      "priority": "high",
      "confidence": "high",
      "last_used_at": "2025-03-05T15:00:00Z",
      "usage_count": 5,
      "verified": true
    }
  ]
}
```

---

## Hook Behavior

The hook injects a reminder on `agent:bootstrap` events:

**Injected content:**

```markdown
## Self-Improvement-Plus Reminder 🚀

After completing tasks, evaluate if any learnings should be captured:

**📝 Log when:**
- User corrects you → `.learnings-plus/LEARNINGS.md`
- Command/operation fails → `.learnings-plus/ERRORS.md`
- User wants missing capability → `.learnings-plus/FEATURE_REQUESTS.md`
- You discover your knowledge was wrong → `.learnings-plus/LEARNINGS.md`
- You find a better approach → `.learnings-plus/LEARNINGS.md`

**🔍 Smart Search:**
- Use `~/.openclaw/skills/self-improving-agent-plus/scripts/smart-search.sh "query"`
- Topic-aware automatic routing
- Faster and more accurate than global search

**📚 Auto-Promotion:**
- Weekly: `analyze-patterns.sh` extracts candidate knowledge
- Pending: Check `.learnings-plus/pending/` for review
- Approve: `classify-knowledge.sh` promotes to `knowledge/`

**✅ Verification:**
- Use `verify-command.sh` to test executable commands
- Batch verify with `auto-verify.sh`

**🧹 Maintenance:**
- Daily: `index-rebuild.sh` updates indexes
- Monthly: `lifecycle-cleanup.sh` archives unused knowledge
- Check: `health-check.sh` for system health

**🎯 Promote when pattern is proven:**
- Behavioral patterns → `SOUL.md`
- Workflow improvements → `AGENTS.md`
- Tool gotchas → `TOOLS.md`

Keep entries simple: date, title, what happened, what to do differently.
```

---

## Compatibility

### With Original Skill

- ✅ Fully compatible - can run both simultaneously
- ✅ Separate data directories (`.learnings/` vs `.learnings-plus/`)
- ✅ Separate hook commands (`/self-improvement` vs `/self-improvement-plus`)
- ✅ Optional migration tool available

### Migration (Optional)

```bash
# Migrate from original to plus
~/.openclaw/skills/self-improving-agent-plus/scripts/migrate-from-original.sh
```

---

## Troubleshooting

### Hook Not Working

```bash
# Check hook status
openclaw hooks list

# Re-enable hook
openclaw hooks disable self-improvement-plus
openclaw hooks enable self-improvement-plus

# Check hook files
ls -la ~/.openclaw/hooks/self-improvement-plus/
```

### Search Not Working

```bash
# Test topic mapper
/home/ubuntu/.nvm/versions/node/v24.13.1/bin/node \
  ~/.openclaw/skills/self-improving-agent-plus/scripts/topic-mapper.js "test"

# Check NODE_PATH
echo $NODE_PATH

# Verify knowledge files exist
ls -la ~/.openclaw/workspace/knowledge/
```

### Index Issues

```bash
# Rebuild index
~/.openclaw/skills/self-improving-agent-plus/scripts/index-rebuild.sh

# Check health
~/.openclaw/skills/self-improving-agent-plus/scripts/health-check.sh
```

---

## API Reference

### Scripts

| Script | Purpose | Frequency |
|--------|---------|-----------|
| `smart-search.sh` | Topic-aware search | On-demand |
| `topic-mapper.js` | Topic identification | Called by smart-search |
| `analyze-patterns.sh` | Pattern extraction | Weekly |
| `detect-recurring.sh` | Recurring detection | Weekly |
| `classify-knowledge.sh` | Auto-classification | Weekly |
| `verify-command.sh` | Command validation | On-demand |
| `auto-verify.sh` | Batch verification | Daily |
| `index-rebuild.sh` | Index update | Daily |
| `lifecycle-cleanup.sh` | Archival | Monthly |
| `health-check.sh` | System check | On-demand |
| `cleanup-pending.sh` | Pending cleanup | Weekly |

---

## Contributing

To add new features:

1. Add script to `scripts/`
2. Update `SKILL.md` documentation
3. Add tests if applicable
4. Update `CHANGELOG.md`

---

## License

MIT License - Same as original self-improving-agent skill.

---

## Credits

Based on [self-improving-agent](https://github.com/peterskoett/self-improving-agent) by peterskoett.

Enhanced with:
- Smart search with topic awareness
- Knowledge base with indexing
- Automated verification and lifecycle management
- Multi-agent support with isolation