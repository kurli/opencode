import hilog from '@ohos.hilog'
import web_webview from '@ohos.web.webview'
import { TerminalService } from '../services/TerminalService'
import { FileSystemService } from '../services/FileSystemService'
import { StorageService } from '../services/StorageService'
import { ClipboardService } from '../services/ClipboardService'
import { PlatformService } from '../services/PlatformService'
import common from '@ohos.app.ability.common'
import { ToolRegistry } from '../framework/ToolRegistry'
import { AgentRegistry } from '../framework/AgentRegistry'
import { BashTool } from '../tools/BashTool'
import { ReadTool } from '../tools/ReadTool'
import { WriteTool } from '../tools/WriteTool'
import { GlobTool } from '../tools/GlobTool'
import { GrepTool } from '../tools/GrepTool'
import { SkillTool } from '../tools/SkillTool'
import type { ToolContext, CustomAbortSignal } from '../framework/tool'
import type { AgentInfo } from '../framework/agent'

interface BridgeRequest {
  id: string
  method: string
  params?: Record<string, Object>
  sessionID?: string
}

interface BridgeResponse {
  id: string
  result?: Object | string | null
  error?: string
}

interface SuccessResult {
  success: boolean
}

interface ProcessResult {
  pid: number
}

export class BridgeHandler {
  private webController: web_webview.WebviewController
  private context: common.UIAbilityContext
  private fileSystem: FileSystemService
  private storage: StorageService

  constructor(webController: web_webview.WebviewController, context: common.UIAbilityContext) {
    this.webController = webController
    this.context = context
    this.fileSystem = new FileSystemService(context)
    this.storage = new StorageService(context)
    this.storage.init().catch((error: Error) => {
      hilog.error(0x0000, 'OpenCode Bridge', `Storage init error: ${error}`)
    })

    this.initializeToolsAndAgents()
  }

  private async initializeToolsAndAgents(): Promise<void> {
    try {
      const bashTool = new BashTool()
      ToolRegistry.register(bashTool.getInfo())

      const readTool = new ReadTool(this.context)
      ToolRegistry.register(readTool.getInfo())

      const writeTool = new WriteTool(this.context)
      ToolRegistry.register(writeTool.getInfo())

      const globTool = new GlobTool(this.context)
      ToolRegistry.register(globTool.getInfo())

      const grepTool = new GrepTool(this.context)
      ToolRegistry.register(grepTool.getInfo())

      const skillTool = new SkillTool(this.context)
      ToolRegistry.register(await skillTool.getInfo())

      const buildAgent = AgentRegistry.get('build')
      if (buildAgent) {
        AgentRegistry.register(buildAgent)
      }

      const planAgent = AgentRegistry.get('plan')
      if (planAgent) {
        AgentRegistry.register(planAgent)
      }

      const generalAgent = AgentRegistry.get('general')
      if (generalAgent) {
        AgentRegistry.register(generalAgent)
      }

      hilog.info(0x0000, 'OpenCode Bridge', `Initialized ${ToolRegistry.list().length} tools and ${AgentRegistry.list().length} agents`)
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Bridge', `Failed to initialize tools and agents: ${error}`)
    }
  }

  handleMessage(message: string): void {
    hilog.info(0x0000, 'OpenCode Bridge', `Raw message: ${message}`)
    try {
      const request: BridgeRequest = JSON.parse(message) as BridgeRequest
      const id = request.id
      const method = request.method
      const params = request.params

      hilog.info(0x0000, 'OpenCode Bridge', `Parsed method: ${method}`)

      if (method === 'tool.execute') {
        this.handleToolRequest(id, params as Record<string, Object>)
      } else {
        this.handleLegacyRequest(id, method, params)
      }
    } catch (error) {
      let errMsg = 'Unknown error'
      if (error instanceof Error) {
        errMsg = error.message
      } else if (typeof error === 'string') {
        errMsg = error
      }
      hilog.error(0x0000, 'OpenCode Bridge', `Failed to parse message: ${errMsg}`)
    }
  }

  private async handleToolRequest(id: string, params?: Record<string, Object>): Promise<void> {
    try {
      const toolName = params?.['tool'] as string ?? ''
      const toolParams = params?.['params'] as Record<string, Object> ?? {}
      const sessionID = params?.['sessionID'] as string | undefined
      const messageID = params?.['messageID'] as string | undefined

      if (!toolName) {
        throw new Error('Tool name is required')
      }

      const tool = ToolRegistry.get(toolName)
      if (!tool) {
        throw new Error(`Unknown tool: ${toolName}`)
      }

      const abortSignal: CustomAbortSignal = {
        aborted: false
      }

      const context: ToolContext = {
        sessionID: sessionID ?? '',
        messageID,
        abort: abortSignal
      }

      hilog.info(0x0000, 'OpenCode Bridge', `Executing tool: ${toolName}`)
      const result = await tool.execute(toolParams as Record<string, Object>, context)
      
      this.sendResponse(id, result, undefined)
    } catch (error) {
      const errMsg = error instanceof Error ? error.message : 'Unknown error'
      hilog.error(0x0000, 'OpenCode Bridge', `Tool execution error: ${errMsg}`)
      this.sendResponse(id, undefined, errMsg)
    }
  }

  private sendResponse(id: string, result?: Object | string | null, error?: string): void {
    const response: BridgeResponse = {
      id: id,
      result: result,
      error: error
    }

    const script: string = `window.postMessage(${JSON.stringify(response)}, '*')`
    this.webController.runJavaScript(script)
  }

  private async handleLegacyRequest(id: string, method: string, params?: Record<string, Object>): Promise<void> {
    let result: Object | string | null | undefined = undefined
    let error: string | undefined = undefined

    try {
      switch (method) {
        case 'terminal.execute':
          const command = params?.['command'] as string ?? ''
          result = await this.terminalExecute(command)
          break

        case 'file.read':
          const readPath = params?.['path'] as string ?? ''
          result = await this.fileRead(readPath)
          break

        case 'file.write':
          const writePath = params?.['path'] as string ?? ''
          const writeContent = params?.['content'] as string ?? ''
          await this.fileWrite(writePath, writeContent)
          result = { success: true } as SuccessResult
          break

        case 'file.list':
          const listPath = params?.['path'] as string ?? ''
          result = await this.fileList(listPath)
          break

        case 'storage.get':
          const getKey = params?.['key'] as string ?? ''
          result = await this.storageGet(getKey)
          break

        case 'storage.set':
          const setKey = params?.['key'] as string ?? ''
          const setValue = params?.['value'] as string ?? ''
          await this.storageSet(setKey, setValue)
          result = { success: true } as SuccessResult
          break

        case 'clipboard.read':
          result = await this.clipboardRead()
          break

        case 'clipboard.write':
          const clipboardText = params?.['text'] as string ?? ''
          await this.clipboardWrite(clipboardText)
          result = { success: true } as SuccessResult
          break

        case 'notify':
          const notifyTitle = params?.['title'] as string ?? ''
          const notifyDesc = params?.['description'] as string | undefined
          const notifyHref = params?.['href'] as string | undefined
          await this.notify(notifyTitle, notifyDesc, notifyHref)
          result = { success: true } as SuccessResult
          break

        case 'openLink':
          const openUrl = params?.['url'] as string ?? ''
          await this.openLink(openUrl)
          result = { success: true } as SuccessResult
          break

        case 'process.start':
          const startCommand = params?.['command'] as string ?? ''
          const startArgs = params?.['args'] as string[] ?? []
          result = { pid: Math.floor(Math.random() * 10000) + 1000 } as ProcessResult
          break

        case 'process.kill':
          const killPid = params?.['pid'] as number ?? 0
          await this.processKill(killPid)
          result = { success: true } as SuccessResult
          break

        default:
          error = `Unknown method: ${method}`
      }
    } catch (err) {
      const errorMsg = err instanceof Error ? err.message : 'Unknown error'
      hilog.error(0x0000, 'OpenCode Bridge', `Method error: ${errorMsg}`)
      error = errorMsg
    }

    this.sendResponse(id, result, error)
  }

  private async terminalExecute(command: string): Promise<string> {
    try {
      const terminalModule = await import('../services/TerminalService')
      return await terminalModule.TerminalService.executeCommand(command)
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Bridge', `Terminal error: ${error}`)
      const err = error instanceof Error ? error : new Error(String(error))
      throw err
    }
  }

  private async fileRead(path: string): Promise<string> {
    try {
      return await this.fileSystem.readFile(path)
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Bridge', `File read error: ${error}`)
      const err = error instanceof Error ? error : new Error(String(error))
      throw err
    }
  }

  private async fileWrite(path: string, content: string): Promise<void> {
    try {
      await this.fileSystem.writeFile(path, content)
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Bridge', `File write error: ${error}`)
      const err = error instanceof Error ? error : new Error(String(error))
      throw err
    }
  }

  private async fileList(path: string): Promise<string[]> {
    try {
      return await this.fileSystem.listFiles(path)
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Bridge', `File list error: ${error}`)
      const err = error instanceof Error ? error : new Error(String(error))
      throw err
    }
  }

  private async storageGet(key: string): Promise<string | null> {
    try {
      return await this.storage.get(key)
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Bridge', `Storage get error: ${error}`)
      const err = error instanceof Error ? error : new Error(String(error))
      throw err
    }
  }

  private async storageSet(key: string, value: string): Promise<void> {
    try {
      await this.storage.set(key, value)
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Bridge', `Storage set error: ${error}`)
      const err = error instanceof Error ? error : new Error(String(error))
      throw err
    }
  }

  private async clipboardRead(): Promise<string> {
    try {
      return await ClipboardService.read()
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Bridge', `Clipboard read error: ${error}`)
      const err = error instanceof Error ? error : new Error(String(error))
      throw err
    }
  }

  private async clipboardWrite(text: string): Promise<void> {
    try {
      await ClipboardService.write(text)
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Bridge', `Clipboard write error: ${error}`)
      const err = error instanceof Error ? error : new Error(String(error))
      throw err
    }
  }

  private async notify(title: string, description?: string, href?: string): Promise<void> {
    try {
      await PlatformService.notify(title, description, href)
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Bridge', `Notify error: ${error}`)
      const err = error instanceof Error ? error : new Error(String(error))
      throw err
    }
  }

  private async openLink(url: string): Promise<void> {
    try {
      await PlatformService.openLink(url)
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Bridge', `Open link error: ${error}`)
      const err = error instanceof Error ? error : new Error(String(error))
      throw err
    }
  }

  private async processStart(command: string, args: string[]): Promise<Object> {
    hilog.info(0x0000, 'OpenCode Bridge', `Starting process: ${command}`)
    return { pid: Math.floor(Math.random() * 10000) + 1000 } as ProcessResult
  }

  private async processKill(pid: number): Promise<void> {
    hilog.info(0x0000, 'OpenCode Bridge', `Killing process: ${pid}`)
  }
}
