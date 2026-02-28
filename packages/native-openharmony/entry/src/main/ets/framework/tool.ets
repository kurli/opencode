export interface ToolParameters {
  command?: string
  path?: string
  content?: string
  startLine?: number
  endLine?: number
  createBackup?: boolean
  pattern?: string
  basePath?: string
  ignoreCase?: boolean
  maxResults?: number
  tool?: string
  params?: Object
  skillName?: string
}

export interface AskParams {
  permission?: string
  always?: string[]
  metadata?: Map<string, Object>
}

export interface ToolContext {
  sessionID: string
  messageID?: string
  agent?: string
  abort?: CustomAbortSignal
  metadata?: () => void
  ask?: (params: AskParams) => Promise<boolean>
}

export interface CustomAbortSignal {
  aborted: boolean
  reason?: string
}

export class ToolParameterSchema {
  type: 'string' | 'number' | 'boolean' | 'array' | 'object' = 'string'
  description: string = ''
  required?: boolean = false
  default?: string | number | boolean | string[] | null = null
  enum?: string[] = []
  items?: ToolParameterSchema | null = null
}

export class ToolInfo {
  name: string = ''
  description: string = ''
  parameters: Map<string, ToolParameterSchema> = new Map<string, ToolParameterSchema>()
  execute: (params: ToolParameters, context: ToolContext) => Promise<string | Object | null | string[] | Object> = 
    async () => null
}

export namespace Tool {
  export const define = (info: ToolInfo): ToolInfo => {
    return info
  }
}
