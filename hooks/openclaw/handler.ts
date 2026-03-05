interface BootstrapFile {
  path: string;
  content: string;
  virtual: boolean;
}

interface EventContext {
  bootstrapFiles: BootstrapFile[];
}

interface Event {
  type: string;
  action: string;
  context?: EventContext;
}

const REMINDER_CONTENT = `
## Self-Improvement-Plus Reminder 🚀

After completing tasks, evaluate if any learnings should be captured:

**📝 Log when:**
- User corrects you → \`.learnings-plus/LEARNINGS.md\`
- Command/operation fails → \`.learnings-plus/ERRORS.md\`

**🔍 Smart Search:**
- Use \`~/.openclaw/skills/self-improving-agent-plus/scripts/smart-search.sh "query"\`

**🧹 Maintenance:**
- Check: \`health-check.sh\` for system health

Keep entries simple: date, title, what happened, what to do differently.
`.trim();

const handler = async (event: Event): Promise<void> => {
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

export default handler;