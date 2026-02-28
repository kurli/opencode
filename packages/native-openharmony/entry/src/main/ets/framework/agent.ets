export interface AgentToolPermission {
  tool: string
  mode: 'allow' | 'ask' | 'deny'
}

export interface AgentOptions {
  steps?: number
  timeout?: number
  maxIterations?: number
}

export interface AgentModel {
  modelID: string
  providerID: string
}

export interface AgentInfo {
  name: string
  description?: string
  mode: 'subagent' | 'primary'
  permissions: AgentToolPermission[]
  model?: AgentModel
  prompt?: string
  options?: AgentOptions
  temperature?: number
  color?: string
}

export namespace Agent {
  export const define = (info: AgentInfo): AgentInfo => {
    return info
  }
}
