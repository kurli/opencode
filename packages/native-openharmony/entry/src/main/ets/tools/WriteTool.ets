import hilog from '@ohos.hilog'
import { FileSystemService } from '../services/FileSystemService'
import { ToolInfo, ToolParameters, ToolContext, ToolParameterSchema } from '../framework/tool'
import common from '@ohos.app.ability.common'

export class WriteToolResult {
  success: boolean = false
  message: string = ''
  bytes: number = 0
}

export class WriteTool {
  private fileSystem: FileSystemService

  constructor(context: common.UIAbilityContext) {
    this.fileSystem = new FileSystemService(context)
  }

  getInfo(): ToolInfo {
    const pathParam = new ToolParameterSchema()
    pathParam.type = 'string'
    pathParam.description = 'Path to file to write'
    pathParam.required = true
    
    const contentParam = new ToolParameterSchema()
    contentParam.type = 'string'
    contentParam.description = 'Content to write to file'
    contentParam.required = true
    
    const createBackupParam = new ToolParameterSchema()
    createBackupParam.type = 'boolean'
    createBackupParam.description = 'Create a backup before overwriting (default: true)'
    createBackupParam.default = true
    
    const parameters = new Map<string, ToolParameterSchema>()
    parameters.set('path', pathParam)
    parameters.set('content', contentParam)
    parameters.set('createBackup', createBackupParam)
    
    const self = this
    const toolInfo = new ToolInfo()
    toolInfo.name = 'write'
    toolInfo.description = 'Write content to a file. Creates new files or overwrites existing ones. Creates backup before overwriting.'
    toolInfo.parameters = parameters
    toolInfo.execute = async (params: ToolParameters, context: ToolContext): Promise<Object> => {
      const path = params.path ?? ''
      const content = params.content ?? ''
      const createBackup = params.createBackup ?? true

      if (path.trim() === '') {
        throw new Error('File path is required')
      }

      hilog.info(0x0000, 'WriteTool', 'Writing to file: %{public}s', path)

      if (createBackup) {
        try {
          const originalContent = await self.fileSystem.readFile(path)
          const timestamp = Date.now()
          await self.fileSystem.writeFile(`${path}.backup.${timestamp}`, originalContent)
          hilog.info(0x0000, 'WriteTool', 'Created backup: %{public}s', `${path}.backup.${timestamp}`)
        } catch (e) {
          hilog.warn(0x0000, 'WriteTool', 'Could not create backup: %{public}s', String(e))
        }
      }

      await self.fileSystem.writeFile(path, content)

      const result = new WriteToolResult()
      result.success = true
      result.message = `Successfully wrote to ${path}`
      result.bytes = content.length
      return result
    }
    return toolInfo
  }
}
