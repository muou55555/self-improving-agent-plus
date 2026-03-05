# Self-Improving-Agent-Plus Configuration Guide

> **Customize and configure the self-improvement-plus system**

---

## Environment Variables

### Required

```bash
# Workspace path (default: ~/.openclaw/workspace-master)
export WORKSPACE=~/.openclaw/workspace-master

# Node path (required for topic-mapper.js)
export NODE_PATH=/home/ubuntu/.nvm/versions/node/v24.13.1/bin/node
```

### Optional

```bash
# Script directory (auto-detected from this file)
export SIAP_SCRIPT_DIR=~/.openclaw/skills/self-improving-agent-plus/scripts

# Learnings directory (auto-detected)
export SIAP_LEARNINGS_DIR=$WORKSPACE/.learnings-plus

# Knowledge directory (auto-detected)
export SIAP_KNOWLEDGE_DIR=$WORKSPACE/knowledge

# Log directory (default: /var/log/self-improving-plus)
export SIAP_LOG_DIR=/var/log/self-improving-plus

# Debug mode (default: false)
export SIAP_DEBUG=false
```

---

## Configuration Files

### 1. Topic Mapping (`topic-mapper.js`)

Edit `scripts/topic-mapper.js` to add or modify topics:

```javascript
const TOPIC_MAP = {
  'discord': {
    keywords: ['discord', 'bot', '频道', '@', 'mention'],
    paths: ['knowledge/global/discord-*.md'],
    agent: null
  },
  // Add your own topics here
  'custom-topic': {
    keywords: ['keyword1', 'keyword2'],
    paths: ['knowledge/custom/path/*.md'],
    agent: 'specific-agent'
  }
};
```

### 2. Index Thresholds

Edit `scripts/index-rebuild.sh` to customize indexing:

```bash
# Minimum confidence to index
MIN_CONFIDENCE=medium

# Exclude deprecated knowledge
EXCLUDE_DEPRECATED=true

# Include archived knowledge
INCLUDE_ARCHIVED=false
```

### 3. Lifecycle Settings

Edit `scripts/lifecycle-cleanup.sh` to customize archival:

```bash
# Days before archiving unused knowledge
CUTOFF_DAYS=90

# Auto-archive deprecated knowledge
AUTO_ARCHIVE_DEPRECATED=true

# Delete instead of archive
DELETE_INSTEAD_OF_ARCHIVE=false
```

### 4. Verification Settings

Edit `scripts/verify-command.sh` to customize verification:

```bash
# Verification timeout (seconds)
VERIFY_TIMEOUT=30

# Safe mode (don't execute destructive commands)
SAFE_MODE=true

# Commands to skip verification
SKIP_PATTERNS=("rm -rf" "mkfs" "dd if=")
```

---

## Cron Jobs

### Recommended Schedule

```bash
# Edit crontab
crontab -e

# Daily: Index update (midnight)
0 0 * * * ~/.openclaw/skills/self-improving-agent-plus/scripts/index-rebuild.sh >> /var/log/siap-index.log 2>&1

# Daily: Auto-verify (1 AM)
0 1 * * * ~/.openclaw/skills/self-improving-agent-plus/scripts/auto-verify.sh >> /var/log/siap-verify.log 2>&1

# Weekly: Clean pending (Sunday 2 AM)
0 2 * * 0 ~/.openclaw/skills/self-improving-agent-plus/scripts/cleanup-pending.sh >> /var/log/siap-cleanup.log 2>&1

# Monthly: Archive (1st 3 AM)
0 3 1 * * ~/.openclaw/skills/self-improving-agent-plus/scripts/lifecycle-cleanup.sh >> /var/log/siap-archive.log 2>&1

# Hourly: Health check (optional)
0 * * * * ~/.openclaw/skills/self-improving-agent-plus/scripts/health-check.sh >> /var/log/siap-health.log 2>&1
```

### Disable Specific Jobs

To disable specific jobs, comment them out in crontab:

```bash
# 0 0 * * * ~/.openclaw/skills/self-improving-agent-plus/scripts/index-rebuild.sh >> /var/log/siap-index.log 2>&1
```

---

## Hooks Configuration

### Enable/Disable Hook

```bash
# Enable hook
openclaw hooks enable self-improvement-plus

# Disable hook
openclaw hooks disable self-improvement-plus

# Check status
openclaw hooks list

# View available hooks
openclaw hooks available
```

### Custom Hook Content

Edit `hooks/openclaw/handler.js` to customize the reminder:

```javascript
const REMINDER_CONTENT = `
## Custom Reminder 🚀

Your custom reminder content here.
`.trim();
```

---

## Agent Configuration

### Agent-Specific Knowledge

Each agent has isolated knowledge in `knowledge/agents/<agent>/`:

```
knowledge/agents/
├── master/          # Master agent knowledge
├── tech/            # Tech agent knowledge
├── data/            # Data agent knowledge
├── writer/          # Writer agent knowledge
├── life/            # Life agent knowledge
└── finance/         # Finance agent knowledge
```

### Adding New Agents

```bash
# Create agent directory
mkdir -p ~/.openclaw/workspace/knowledge/agents/new-agent

# Create index
cat > ~/.openclaw/workspace/knowledge/agents/new-agent/.index.json << 'EOF'
{
  "version": "1.0",
  "last_updated": "2025-03-05T00:00:00Z",
  "total_count": 0,
  "entries": []
}
EOF

# Update topic-mapper.js for new agent topics
```

---

## Knowledge File Configuration

### Metadata Fields

All knowledge files support these metadata fields:

```yaml
---
knowledge_id: "category-topic-XXX"
title: "Knowledge Title"
author: "agent-name"
created_at: "YYYY-MM-DDTHH:MM:SSZ"
updated_at: "YYYY-MM-DDTHH:MM:SSZ"
category: "env|discord|monitoring|..."
tags: ["tag1", "tag2", "tag3"]
priority: "high|medium|low"
confidence: "high|medium|low"
status: "active|archived|deprecated"
last_used_at: "YYYY-MM-DDTHH:MM:SSZ"
usage_count: 0
agent: "agent-name"
source: ".learnings-plus/LEARNINGS.md#L10-25"

verification:
  status: "unverified|verified|failed"
  verified_by: "manual|verify-command.sh|auto-verify.sh"
  verified_at: "YYYY-MM-DDTHH:MM:SSZ"
  verified_method: "manual|exec_test|fact_check|ai_review"
  notes: "Verification notes"
---
```

### Status Values

- `active` - Currently in use
- `archived` - Moved to archived directory
- `deprecated` - Outdated, not recommended

### Verification Methods

- `manual` - Manually verified by human
- `exec_test` - Command execution test
- `fact_check` - Fact validation
- `ai_review` - AI-assisted review

---

## Logging

### Log Locations

```bash
# Default log directory
/var/log/self-improving-plus/

# Log files
siap-index.log         # Index rebuild logs
siap-verify.log        # Verification logs
siap-cleanup.log       # Cleanup logs
siap-archive.log       # Archive logs
siap-health.log        # Health check logs
```

### Custom Log Directory

```bash
export SIAP_LOG_DIR=/custom/path/to/logs
```

### Log Rotation

Configure logrotate for automatic log rotation:

```bash
# Create logrotate config
sudo tee /etc/logrotate.d/self-improving-plus << 'EOF'
/var/log/self-improving-plus/*.log {
    daily
    rotate 7
    compress
    delaycompress
    missingok
    notifempty
    create 0640 root root
}
EOF
```

---

## Debug Mode

Enable debug mode for verbose output:

```bash
export SIAP_DEBUG=true

# Run any script with debug output
~/.openclaw/skills/self-improving-agent-plus/scripts/smart-search.sh "test"
```

Debug mode will show:
- Detailed execution steps
- Intermediate results
- Error stack traces
- Timing information

---

## Performance Tuning

### Search Optimization

Edit `scripts/smart-search.sh` to tune search:

```bash
# Maximum results to return
MAX_RESULTS=3

# Minimum relevance score
MIN_SCORE=0.6

# Enable caching
ENABLE_CACHE=true

# Cache TTL (seconds)
CACHE_TTL=3600
```

### Index Optimization

Edit `scripts/index-rebuild.sh` to tune indexing:

```bash
# Parallel indexing
PARALLEL_JOBS=4

# Memory limit (MB)
MEMORY_LIMIT=512

# Incremental index
INCREMENTAL=true
```

---

## Security Settings

### Command Verification Safety

Edit `scripts/verify-command.sh` to enhance safety:

```bash
# Safe mode (don't execute dangerous commands)
SAFE_MODE=true

# Commands to always skip
DANGEROUS_PATTERNS=(
  "rm -rf /"
  "mkfs"
  "dd if=/dev/zero"
  ":(){ :|:& };:"
)

# Verification sandbox (optional)
USE_SANDBOX=true
SANDBOX_USER="sandbox"
```

### Permission Settings

```bash
# Restrict script permissions
chmod 755 ~/.openclaw/skills/self-improving-agent-plus/scripts/*.sh

# Restrict hook permissions
chmod 644 ~/.openclaw/skills/self-improving-agent-plus/hooks/openclaw/*.{js,ts,md}

# Secure log files
chmod 640 /var/log/self-improving-plus/*.log
```

---

## Integration with Other Skills

### Using with Memory Search

```bash
# Smart search uses memory_search internally
# Override default parameters
~/.openclaw/skills/self-improving-agent-plus/scripts/smart-search.sh \
  "query" \
  --limit 5 \
  --min-score 0.7 \
  --path "knowledge/agents/tech/"
```

### Using with ClawHub

Publish skills extracted from learnings:

```bash
# Extract skill from learning
~/.openclaw/skills/self-improving-agent-plus/scripts/extract-skill.sh \
  ~/.openclaw/workspace/.learnings-plus/LEARNINGS.md

# Publish to ClawHub
clawhub publish ~/.openclaw/skills/your-new-skill
```

---

## Backup and Restore

### Backup

```bash
# Backup learnings
tar -czf siap-learnings-backup-$(date +%Y%m%d).tar.gz \
  ~/.openclaw/workspace/.learnings-plus/

# Backup knowledge
tar -czf siap-knowledge-backup-$(date +%Y%m%d).tar.gz \
  ~/.openclaw/workspace/knowledge/

# Backup everything
tar -czf siap-full-backup-$(date +%Y%m%d).tar.gz \
  ~/.openclaw/skills/self-improving-agent-plus/ \
  ~/.openclaw/workspace/.learnings-plus/ \
  ~/.openclaw/workspace/knowledge/
```

### Restore

```bash
# Restore learnings
tar -xzf siap-learnings-backup-20250305.tar.gz -C ~/.openclaw/workspace/

# Restore knowledge
tar -xzf siap-knowledge-backup-20250305.tar.gz -C ~/.openclaw/workspace/
```

---

## Uninstallation

### Disable Hook

```bash
openclaw hooks disable self-improvement-plus
```

### Remove Files (Optional)

```bash
# Remove skill directory
rm -rf ~/.openclaw/skills/self-improving-agent-plus

# Remove learnings (backup first!)
# tar -czf siap-learnings-backup.tar.gz ~/.openclaw/workspace/.learnings-plus/
rm -rf ~/.openclaw/workspace/.learnings-plus

# Remove knowledge (backup first!)
# tar -czf siap-knowledge-backup.tar.gz ~/.openclaw/workspace/knowledge/
rm -rf ~/.openclaw/workspace/knowledge

# Remove logs
rm -rf /var/log/self-improving-plus/
rm -f /etc/logrotate.d/self-improving-plus

# Remove cron jobs
crontab -e  # Remove SIAP-related lines
```

---

## Support

For configuration issues:

1. Check logs in `/var/log/self-improving-plus/`
2. Run `health-check.sh` for diagnostics
3. Enable debug mode: `export SIAP_DEBUG=true`
4. Review `SKILL.md` for documentation