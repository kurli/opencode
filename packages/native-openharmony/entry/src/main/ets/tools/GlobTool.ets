import hilog from '@ohos.hilog'
import { FileSystemService } from '../services/FileSystemService'
import { ToolInfo, ToolParameters, ToolContext, ToolParameterSchema } from '../framework/tool'
import common from '@ohos.app.ability.common'

export class GlobTool {
  private fileSystem: FileSystemService

  constructor(context: common.UIAbilityContext) {
    this.fileSystem = new FileSystemService(context)
  }

  private matchPattern(filename: string, pattern: string): boolean {
    const regex = this.globToRegex(pattern)
    return regex.test(filename)
  }

  private globToRegex(pattern: string): RegExp {
    const regexStr: string = pattern
      .replace('.', '\\.')
      .replace('*', '.*')
      .replace('?', '.')
    return new RegExp(regexStr, 'i')
  }

  getInfo(): ToolInfo {
    const patternParam = new ToolParameterSchema()
    patternParam.type = 'string'
    patternParam.description = 'Glob pattern to match files (e.g., "*.ts", "**/*.js", "src/**/*.ets")'
    patternParam.required = true
    
    const basePathParam = new ToolParameterSchema()
    basePathParam.type = 'string'
    basePathParam.description = 'Base directory to search from (default: current directory)'
    basePathParam.default = '.'
    
    const parameters = new Map<string, ToolParameterSchema>()
    parameters.set('pattern', patternParam)
    parameters.set('basePath', basePathParam)
    
    const self = this
    const toolInfo = new ToolInfo()
    toolInfo.name = 'glob'
    toolInfo.description = 'Find files matching a pattern. Supports glob patterns like *.ts, **/*.js, etc.'
    toolInfo.parameters = parameters
    toolInfo.execute = async (params: ToolParameters, context: ToolContext): Promise<string[]> => {
      const pattern = params.pattern ?? ''
      const basePath = params.basePath ?? '.'
      
      if (pattern.trim() === '') {
        throw new Error('Pattern is required')
      }

      hilog.info(0x0000, 'GlobTool', 'Searching for pattern: %{public}s in %{public}s', pattern, basePath)
      
      const matches: string[] = []
      const files = await self.fileSystem.listFiles(basePath)
      
      for (const file of files) {
        if (self.matchPattern(file, pattern)) {
          matches.push(file)
        }
      }
      
      return matches
    }
    return toolInfo
  }
}
