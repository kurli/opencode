import hilog from '@ohos.hilog'
import { TerminalService } from '../services/TerminalService'
import { ToolInfo, ToolParameters, ToolContext, ToolParameterSchema } from '../framework/tool'

export class BashTool {
  getInfo(): ToolInfo {
    const commandParam = new ToolParameterSchema()
    commandParam.type = 'string'
    commandParam.description = 'The bash command to execute'
    commandParam.required = true
    
    const parameters = new Map<string, ToolParameterSchema>()
    parameters.set('command', commandParam)
    
    const toolInfo = new ToolInfo()
    toolInfo.name = 'bash'
    toolInfo.description = 'Execute a bash command in terminal. Use for running shell commands, scripts, and system operations.'
    toolInfo.parameters = parameters
    toolInfo.execute = async (params: ToolParameters, context: ToolContext): Promise<string> => {
      const command = params.command ?? ''

      if (command.trim() === '') {
        throw new Error('Command is required')
      }

      hilog.info(0x0000, 'BashTool', 'Executing command: %{public}s', command)
      const result = await TerminalService.executeCommand(command)
      return result ?? 'Command executed successfully (no output)'
    }
    return toolInfo
  }
}
