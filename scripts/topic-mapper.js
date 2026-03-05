#!/usr/bin/env node
/**
 * 话题识别和路径映射
 */

const TOPIC_MAP = {
  'discord': {
    keywords: ['discord', 'bot', '频道', '@', 'mention', 'snowflake'],
    paths: ['knowledge/global/discord-*.md', 'knowledge/global/*.md'],
    agent: null
  },
  'env': {
    keywords: ['环境变量', 'export', 'api key', 'token', 'env var'],
    paths: ['knowledge/global/env-vars.md'],
    agent: null
  },
  'monitoring': {
    keywords: ['监控', '系统负载', '性能', '日志', '资源'],
    paths: ['knowledge/agents/tech/monitoring.md'],
    agent: 'tech-bot'
  },
  'troubleshooting': {
    keywords: ['错误', '故障', '排查', 'debug', '错误处理'],
    paths: ['knowledge/agents/tech/troubleshooting.md'],
    agent: 'tech-bot'
  },
  'docker': {
    keywords: ['docker', '容器', '镜像', 'compose'],
    paths: ['knowledge/agents/tech/docker-management.md'],
    agent: 'tech-bot'
  },
  'analysis': {
    keywords: ['分析', '统计', '数据', '报告', '数据'],
    paths: ['knowledge/agents/data/analysis.md'],
    agent: 'data-bot'
  },
  'collaboration': {
    keywords: ['协作', '多 agent', '分派', '协调', '分配任务'],
    paths: ['knowledge/agents/master/collaboration.md'],
    agent: 'master-bot'
  }
};

function identifyTopics(message) {
  const topics = [];

  for (const [topic, config] of Object.entries(TOPIC_MAP)) {
    const matches = config.keywords.filter(keyword =>
      message.toLowerCase().includes(keyword.toLowerCase())
    );

    if (matches.length > 0) {
      topics.push({
        name: topic,
        matchCount: matches.length,
        confidence: matches.length / config.keywords.length,
        paths: config.paths,
        agent: config.agent
      });
    }
  }

  return topics.sort((a, b) => b.matchCount - a.matchCount);
}

function mapPaths(topics, agent) {
  const paths = [];

  for (const topic of topics) {
    if (topic.agent && topic.agent !== agent) {
      continue;
    }
    paths.push(...topic.paths);
  }

  return [...new Set(paths)];
}

if (require.main === module) {
  const query = process.argv[2];
  const agent = process.argv[3] || 'auto';

  const topics = identifyTopics(query);
  const paths = mapPaths(topics, agent);

  console.log(JSON.stringify({
    topics,
    paths,
    hasTopic: topics.length > 0
  }, null, 2));
}

module.exports = { identifyTopics, mapPaths, TOPIC_MAP };