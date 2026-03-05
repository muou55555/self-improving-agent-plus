# Self-Improving-Agent-Plus

> **Enhanced self-improvement system with smart search, auto-promotion, and knowledge management**

---

## Quick Start

### 1. Install Hook

```bash
openclaw hooks enable self-improvement-plus
```

### 2. Verify Installation

```bash
# Check hook status
openclaw hooks list

# Test smart search
~/.openclaw/skills/self-improving-agent-plus/scripts/smart-search.sh "test query"

# Run health check
~/.openclaw/skills/self-improving-agent-plus/scripts/health-check.sh
```

### 3. Record Your First Learning

```markdown
## [LRN-20250305-001] First Learning

**Logged**: 2025-03-05T10:30:00Z
**Priority**: high
**Status**: pending
**Area**: infra
**Agent**: master-bot
**Confidence**: high

### Summary
How to use this system.

### Details
I learned that I should record important discoveries.

### Root Cause
Nothing went wrong, just a discovery.

### Solution
Use the enhanced template format.

### Scope
All future learnings.

### Lessons Learned
- Use proper metadata
- Include verification steps
- Mark confidence levels

### Verification Method
```bash
cat ~/.openclaw/workspace/.learnings-plus/LEARNINGS.md
```

### Metadata
- Source: discovery
- Tags: test, learning
- Confidence: high
```

---

## What Is This?

Self-Improving-Agent-Plus is an enhanced version of the original [self-improving-agent](https://github.com/peterskoett/self-improving-agent) skill with the following additions:

- 🧠 **Smart Search** - Topic-aware knowledge retrieval for faster, more accurate results
- 📚 **Knowledge Base** - Structured storage with JSON indexing for fast lookups
- 🔄 **Auto-Promotion** - Weekly extraction of learnings to knowledge base
- ✅ **Verification** - Command and fact validation to prevent errors
- 🧹 **Lifecycle Management** - Automated cleanup and archival
- 👥 **Multi-Agent Support** - Isolated knowledge per agent with shared global knowledge

---

## Architecture

```
Capture Layer (.learnings-plus/)
    ↓ Auto-Promotion
Refinement Layer (scripts/analyze-patterns.sh)
    ↓ Classification
Storage Layer (knowledge/)
    ↓ Indexing
Retrieval Layer (scripts/smart-search.sh)
```

**Key Components:**

1. **Capture Layer** - Event-driven recording via hook
2. **Refinement Layer** - Pattern recognition and extraction
3. **Storage Layer** - Structured knowledge with indexing
4. **Retrieval Layer** - Topic-aware intelligent search
5. **Verification Layer** - Command and fact validation
6. **Maintenance Layer** - Automated cleanup and health checks

---

## Directory Structure

```
~/.openclaw/skills/self-improving-agent-plus/
├── SKILL.md                      # Main documentation
├── README.md                     # This file
├── CONFIG.md                     # Configuration guide
├── CHANGELOG.md                  # Version history
│
├── scripts/                      # Core scripts
│   ├── smart-search.sh          # Topic-aware search
│   ├── topic-mapper.js          # Topic identification
│   ├── analyze-patterns.sh      # Pattern extraction
│   ├── detect-recurring.sh      # Recurring detection
│   ├── classify-knowledge.sh    # Auto-classification
│   ├── verify-command.sh        # Command validation
│   ├── auto-verify.sh           # Batch verification
│   ├── index-rebuild.sh         # Index update
│   ├── lifecycle-cleanup.sh     # Archive cleanup
│   ├── health-check.sh          # System health
│   ├── cleanup-pending.sh       # Pending cleanup
│   └── extract-skill.sh         # Skill extraction
│
├── lib/                         # Utilities
│   ├── utils.sh
│   ├── logger.sh
│   └── parser.sh
│
├── assets/                      # Templates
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

**Workspace:**

```
~/.openclaw/workspace/
├── .learnings-plus/             # Raw learning records
│   ├── LEARNINGS.md
│   ├── ERRORS.md
│   ├── FEATURE_REQUESTS.md
│   ├── pending/                 # Candidate knowledge
│   └── processed/               # Processing logs
│
└── knowledge/                   # Knowledge base
    ├── global/                  # Shared knowledge
    ├── agents/                  # Agent-specific
    │   ├── master/
    │   ├── tech/
    │   ├── data/
    │   ├── writer/
    │   ├── life/
    │   └── finance/
    ├── archived/                # Old knowledge
    ├── pending/                 # Pending review
    └── .index.json              # Global index
```

---

## Usage

### Recording Learnings

When you discover something worth remembering:

1. **Choose the right file:**
   - User corrections → `.learnings-plus/LEARNINGS.md`
   - Command failures → `.learnings-plus/ERRORS.md`
   - Feature requests → `.learnings-plus/FEATURE_REQUESTS.md`

2. **Use the enhanced template:**
   - Copy from `assets/LEARNINGS.md.template`
   - Fill in all metadata fields
   - Include verification steps
   - Mark confidence level

3. **Set target knowledge:**
   - Suggest where this should go
   - Example: `knowledge/global/env-vars.md`

### Smart Search

Instead of global search, use topic-aware search:

```bash
# Basic search
~/.openclaw/skills/self-improving-agent-plus/scripts/smart-search.sh "discord bot"

# With agent filter
~/.openclaw/skills/self-improving-agent-plus/scripts/smart-search.sh "docker" tech-bot

# Test topic mapping
/home/ubuntu/.nvm/versions/node/v24.13.1/bin/node \
  ~/.openclaw/skills/self-improving-agent-plus/scripts/topic-mapper.js "test query"
```

**Supported topics:**
- `discord` → `knowledge/global/discord-*.md`
- `env` → `knowledge/global/env-vars.md`
- `monitoring` → `knowledge/agents/tech/monitoring.md`
- `troubleshooting` → `knowledge/agents/tech/troubleshooting.md`
- `analysis` → `knowledge/agents/data/analysis.md`
- `collaboration` → `knowledge/agents/master/collaboration.md`

### Auto-Promotion (Weekly)

```bash
# 1. Extract candidates
~/.openclaw/skills/self-improving-agent-plus/scripts/analyze-patterns.sh

# 2. Review candidates
ls ~/.openclaw/workspace/.learnings-plus/pending/

# 3. Promote to knowledge base
~/.openclaw/skills/self-improving-agent-plus/scripts/classify-knowledge.sh

# 4. Update index
~/.openclaw/skills/self-improving-agent-plus/scripts/index-rebuild.sh
```

### Verification

```bash
# Verify specific knowledge
~/.openclaw/skills/self-improving-agent-plus/scripts/verify-command.sh \
  knowledge/global/env-vars.md

# Batch verify all
~/.openclaw/skills/self-improving-agent-plus/scripts/auto-verify.sh
```

### Maintenance

```bash
# Daily: Update index
~/.openclaw/skills/self-improving-agent-plus/scripts/index-rebuild.sh

# Daily: Auto-verify
~/.openclaw/skills/self-improving-agent-plus/scripts/auto-verify.sh

# Weekly: Clean pending
~/.openclaw/skills/self-improving-agent-plus/scripts/cleanup-pending.sh

# Monthly: Archive unused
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
# Add to crontab: crontab -e

# Daily: Index update (midnight)
0 0 * * * ~/.openclaw/skills/self-improving-agent-plus/scripts/index-rebuild.sh >> /var/log/siap-index.log 2>&1

# Daily: Auto-verify (1 AM)
0 1 * * * ~/.openclaw/skills/self-improving-agent-plus/scripts/auto-verify.sh >> /var/log/siap-verify.log 2>&1

# Weekly: Clean pending (Sunday 2 AM)
0 2 * * 0 ~/.openclaw/skills/self-improving-agent-plus/scripts/cleanup-pending.sh >> /var/log/siap-cleanup.log 2>&1

# Monthly: Archive (1st 3 AM)
0 3 1 * * ~/.openclaw/skills/self-improving-agent-plus/scripts/lifecycle-cleanup.sh >> /var/log/siap-archive.log 2>&1
```

---

## Workflow Examples

### Example 1: Recording a Learning

**Scenario:** User corrects you about a command.

```markdown
## [LRN-20250305-001] Docker restart command

**Logged**: 2025-03-05T10:30:00Z
**Priority**: high
**Status**: pending
**Area**: infra
**Agent**: tech-bot
**Confidence**: high

### Summary
Docker restart should use `docker restart` not `docker container restart`.

### Details
User corrected that the shorter command is preferred.

### Root Cause
I was using the longer form unnecessarily.

### Solution
```bash
docker restart container_name
```

### Scope
All Docker restart operations.

### Lessons Learned
- Prefer shorter, idiomatic commands
- Check documentation for best practices

### Verification Method
```bash
docker restart test-container
# Should restart successfully
```

### Metadata
- Source: user_feedback
- Tags: docker, commands
- Confidence: high
- Target_Knowledge: knowledge/agents/tech/docker-management.md
```

### Example 2: Smart Search

**Scenario:** User asks about Discord bot configuration.

```bash
# Instead of global search:
memory_search "discord bot config"

# Use smart search:
~/.openclaw/skills/self-improving-agent-plus/scripts/smart-search.sh "discord bot config"
```

**Result:** Faster, more accurate results from `knowledge/global/discord-*.md`.

### Example 3: Weekly Promotion

**Scenario:** Weekly task to extract and promote knowledge.

```bash
# Extract candidates
~/.openclaw/skills/self-improving-agent-plus/scripts/analyze-patterns.sh

# Review pending
cat ~/.openclaw/workspace/.learnings-plus/pending/LRN-20250305-001.md

# Approve and promote
~/.openclaw/skills/self-improving-agent-plus/scripts/classify-knowledge.sh

# Update index
~/.openclaw/skills/self-improving-agent-plus/scripts/index-rebuild.sh
```

---

## Troubleshooting

### Hook Not Working

```bash
# Check status
openclaw hooks list

# Re-enable
openclaw hooks disable self-improvement-plus
openclaw hooks enable self-improvement-plus

# Check files
ls -la ~/.openclaw/hooks/self-improvement-plus/
```

### Search Not Working

```bash
# Test topic mapper
/home/ubuntu/.nvm/versions/node/v24.13.1/bin/node \
  ~/.openclaw/skills/self-improving-agent-plus/scripts/topic-mapper.js "test"

# Check NODE_PATH
echo $NODE_PATH

# Verify knowledge files
ls -la ~/.openclaw/workspace/knowledge/
```

### Index Issues

```bash
# Rebuild
~/.openclaw/skills/self-improving-agent-plus/scripts/index-rebuild.sh

# Check health
~/.openclaw/skills/self-improving-agent-plus/scripts/health-check.sh
```

### Script Permission Errors

```bash
# Make scripts executable
chmod +x ~/.openclaw/skills/self-improving-agent-plus/scripts/*.sh
```

---

## Compatibility

### With Original Skill

✅ **Fully compatible** - Can run both simultaneously:

| Aspect | Original | Plus |
|--------|----------|------|
| Hook command | `/self-improvement` | `/self-improvement-plus` |
| Data directory | `.learnings/` | `.learnings-plus/` |
| Knowledge base | ❌ No | ✅ Yes |
| Smart search | ❌ No | ✅ Yes |
| Auto-promotion | ❌ No | ✅ Yes |

### Migration (Optional)

```bash
# Migrate from original to plus
~/.openclaw/skills/self-improving-agent-plus/scripts/migrate-from-original.sh
```

---

## Contributing

To add features:

1. Create script in `scripts/`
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
- Knowledge base with JSON indexing
- Automated verification and lifecycle management
- Multi-agent support with isolation

---

## Support

For issues or questions:
1. Check `SKILL.md` for detailed documentation
2. Run `health-check.sh` to diagnose problems
3. Review logs in `.learnings-plus/processed/`
4. Check original self-improving-agent documentation