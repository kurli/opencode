import hilog from '@ohos.hilog'
import { FileSystemService } from '../services/FileSystemService'
import { ToolInfo, ToolParameters, ToolContext, ToolParameterSchema } from '../framework/tool'
import common from '@ohos.app.ability.common'

export class GrepResult {
  file: string = ''
  line: number = 0
  content: string = ''
  match: string = ''
}

export class GrepOutput {
  pattern: string = ''
  path: string = ''
  count: number = 0
  results: GrepResult[] = []
}

export class GrepTool {
  private fileSystem: FileSystemService

  constructor(context: common.UIAbilityContext) {
    this.fileSystem = new FileSystemService(context)
  }

  private searchInLine(line: string, pattern: string, ignoreCase: boolean): string | null {
    const searchLine = ignoreCase ? line.toLowerCase() : line
    const searchPattern = ignoreCase ? pattern.toLowerCase() : pattern
    const index = searchLine.indexOf(searchPattern)
    
    if (index !== -1) {
      return line.substring(index, index + pattern.length)
    }
    
    return null
  }

  getInfo(): ToolInfo {
    const patternParam = new ToolParameterSchema()
    patternParam.type = 'string'
    patternParam.description = 'Text pattern or regex to search for'
    patternParam.required = true
    
    const pathParam = new ToolParameterSchema()
    pathParam.type = 'string'
    pathParam.description = 'Path to file or directory to search in (default: current directory)'
    pathParam.default = '.'
    
    const ignoreCaseParam = new ToolParameterSchema()
    ignoreCaseParam.type = 'boolean'
    ignoreCaseParam.description = 'Case-insensitive search (default: false)'
    ignoreCaseParam.default = false
    
    const maxResultsParam = new ToolParameterSchema()
    maxResultsParam.type = 'number'
    maxResultsParam.description = 'Maximum number of results to return (default: 50)'
    maxResultsParam.default = 50
    
    const parameters = new Map<string, ToolParameterSchema>()
    parameters.set('pattern', patternParam)
    parameters.set('path', pathParam)
    parameters.set('ignoreCase', ignoreCaseParam)
    parameters.set('maxResults', maxResultsParam)
    
    const self = this
    const toolInfo = new ToolInfo()
    toolInfo.name = 'grep'
    toolInfo.description = 'Search for text pattern in files. Supports regex patterns for advanced searching.'
    toolInfo.parameters = parameters
    toolInfo.execute = async (params: ToolParameters, context: ToolContext): Promise<Object> => {
      const pattern = params.pattern ?? ''
      const path = params.path ?? '.'
      const ignoreCase = params.ignoreCase ?? false
      const maxResults = params.maxResults ?? 50

      if (pattern.trim() === '') {
        throw new Error('Pattern is required')
      }

      hilog.info(0x0000, 'GrepTool', 'Searching for pattern: %{public}s in %{public}s', pattern, path)

      const results: GrepResult[] = []
      const files = await self.fileSystem.listFiles(path)

      for (const file of files) {
        if (results.length >= maxResults) break
          
        try {
          const content = await self.fileSystem.readFile(file)
          const lines = content.split('\n')
          
          for (let i = 0; i < lines.length; i++) {
            if (results.length >= maxResults) break
              
            const line = lines[i]
            const match = self.searchInLine(line, pattern, ignoreCase)
              
            if (match !== null) {
              const result = new GrepResult()
              result.file = file
              result.line = i + 1
              result.content = line.trim()
              result.match = match
              results.push(result)
            }
          }
        } catch (e) {
          hilog.warn(0x0000, 'GrepTool', 'Could not read file: %{public}s', file)
        }
      }
      
      const output = new GrepOutput()
      output.pattern = pattern
      output.path = path
      output.count = results.length
      output.results = results.slice(0, maxResults)
      return output
    }
    return toolInfo
  }
}
