import hilog from '@ohos.hilog'
import { FileSystemService } from '../services/FileSystemService'
import { ToolInfo, ToolParameters, ToolContext, ToolParameterSchema } from '../framework/tool'
import common from '@ohos.app.ability.common'

export class ReadTool {
  private fileSystem: FileSystemService

  constructor(context: common.UIAbilityContext) {
    this.fileSystem = new FileSystemService(context)
  }

  getInfo(): ToolInfo {
    const pathParam = new ToolParameterSchema()
    pathParam.type = 'string'
    pathParam.description = 'Path to file to read'
    pathParam.required = true
    
    const startLineParam = new ToolParameterSchema()
    startLineParam.type = 'number'
    startLineParam.description = 'Starting line number (1-indexed, optional)'
    
    const endLineParam = new ToolParameterSchema()
    endLineParam.type = 'number'
    endLineParam.description = 'Ending line number (1-indexed, optional)'
    
    const parameters = new Map<string, ToolParameterSchema>()
    parameters.set('path', pathParam)
    parameters.set('startLine', startLineParam)
    parameters.set('endLine', endLineParam)
    
    const self = this
    const toolInfo = new ToolInfo()
    toolInfo.name = 'read'
    toolInfo.description = 'Read contents of a file. Supports reading entire files or specific line ranges.'
    toolInfo.parameters = parameters
    toolInfo.execute = async (params: ToolParameters, context: ToolContext): Promise<string> => {
      const path = params.path ?? ''
      const startLine = params.startLine
      const endLine = params.endLine

      if (path.trim() === '') {
        throw new Error('File path is required')
      }

      hilog.info(0x0000, 'ReadTool', 'Reading file: %{public}s', path)
      let content = await self.fileSystem.readFile(path)

      if (startLine !== undefined || endLine !== undefined) {
        const lines = content.split('\n')
        const start = startLine !== undefined ? Math.max(1, startLine) - 1 : 0
        const end = endLine !== undefined ? Math.min(lines.length, endLine) : lines.length
        content = lines.slice(start, end).join('\n')
      }

      return content
    }
    return toolInfo
  }
}
