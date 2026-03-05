/**
 * Self-Improvement-Plus Hook for OpenClaw
 */

const REMINDER_CONTENT = `
## Self-Improvement-Plus Reminder 🚀

After completing tasks, evaluate if any learnings should be captured:

**📝 Log when:**
- User corrects you → \`.learnings-plus/LEARNINGS.md\`
- Command/operation fails → \`.learnings-plus/ERRORS.md\`
- User wants missing capability → \`.learnings-plus/FEATURE_REQUESTS.md\`
- You discover your knowledge was wrong → \`.learnings-plus/LEARNINGS.md\`
- You find a better approach → \`.learnings-plus/LEARNINGS.md\`

**🔍 Smart Search:**
- Use \`~/.openclaw/skills/self-improving-agent-plus/scripts/smart-search.sh "query"\`
- Topic-aware automatic routing
- Faster and more accurate than global search

**📚 Auto-Promotion:**
- Weekly: \`analyze-patterns.sh\` extracts candidate knowledge
- Pending: Check \`.learnings-plus/pending/\` for review

**✅ Verification:**
- Use \`verify-command.sh\` to test executable commands
- Batch verify with \`auto-verify.sh\`

**🧹 Maintenance:**
- Daily: \`index-rebuild.sh\` updates indexes
- Check: \`health-check.sh\` for system health

Keep entries simple: date, title, what happened, what to do differently.
`.trim();

const handler = async (event) => {
  if (!event || typeof event !== 'object') return;
  if (event.type !== 'agent' || event.action !== 'bootstrap') return;
  if (!event.context || typeof event.context !== 'object') return;

  if (Array.isArray(event.context.bootstrapFiles)) {
    event.context.bootstrapFiles.push({
      path: 'SELF_IMPROVEMENT_PLUS_REMINDER.md',
      content: REMINDER_CONTENT,
      virtual: true,
    });
  }
};

module.exports = handler;
module.exports.default = handler;