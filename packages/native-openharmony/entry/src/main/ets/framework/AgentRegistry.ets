import hilog from '@ohos.hilog'
import { AgentInfo } from './agent'

export class AgentRegistry {
  private static agents: Map<string, AgentInfo> = new Map()

  static register(agent: AgentInfo): void {
    if (AgentRegistry.agents.has(agent.name)) {
      hilog.warn(0x0000, 'AgentRegistry', `Agent ${agent.name} already registered, overwriting`)
    }
    AgentRegistry.agents.set(agent.name, agent)
    hilog.info(0x0000, 'AgentRegistry', `Registered agent: ${agent.name}`)
  }

  static unregister(name: string): void {
    AgentRegistry.agents.delete(name)
    hilog.info(0x0000, 'AgentRegistry', `Unregistered agent: ${name}`)
  }

  static get(name: string): AgentInfo | undefined {
    return AgentRegistry.agents.get(name)
  }

  static list(): AgentInfo[] {
    return Array.from(AgentRegistry.agents.values())
  }

  static primaryAgents(): AgentInfo[] {
    return AgentRegistry.list().filter(a => a.mode === 'primary')
  }

  static subAgents(): AgentInfo[] {
    return AgentRegistry.list().filter(a => a.mode === 'subagent')
  }

  static has(name: string): boolean {
    return AgentRegistry.agents.has(name)
  }

  static clear(): void {
    AgentRegistry.agents.clear()
    hilog.info(0x0000, 'AgentRegistry', 'Cleared all agents')
  }

  static defaultAgent(): AgentInfo | undefined {
    const primaries = AgentRegistry.primaryAgents()
    return primaries.length > 0 ? primaries[0] : undefined
  }
}
