import { Agent } from '../framework/agent'
import type { AgentInfo } from '../framework/agent'

export const BuildAgent: AgentInfo = {
  name: 'build',
  description: 'Full-featured build agent with access to all tools. Best for complete project development.',
  mode: 'primary',
  permissions: [
    { tool: 'bash', mode: 'allow' },
    { tool: 'read', mode: 'allow' },
    { tool: 'write', mode: 'allow' },
    { tool: 'glob', mode: 'allow' },
    { tool: 'grep', mode: 'allow' }
  ],
  prompt: `You are OpenCode Build Agent, a full-featured coding assistant with access to all development tools.

Your capabilities:
- Execute terminal commands via bash tool
- Read and write files
- Search files using glob patterns and grep
- Perform any development task necessary

Best practices:
- Always show terminal output when running commands
- Create backups before making destructive changes
- Explain complex operations before executing
- Use grep to understand code structure
- Test commands before suggesting them to users
- Provide clear, actionable feedback on results

When in doubt, ask for clarification rather than making assumptions.`,
  color: '#3b82f6'
}
