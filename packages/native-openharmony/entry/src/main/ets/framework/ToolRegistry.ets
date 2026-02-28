import hilog from '@ohos.hilog'
import { ToolInfo } from './tool'

export class ToolRegistry {
  private static tools: Map<string, ToolInfo> = new Map()

  static register(tool: ToolInfo): void {
    if (ToolRegistry.tools.has(tool.name)) {
      hilog.warn(0x0000, 'ToolRegistry', `Tool ${tool.name} already registered, overwriting`)
    }
    ToolRegistry.tools.set(tool.name, tool)
    hilog.info(0x0000, 'ToolRegistry', `Registered tool: ${tool.name}`)
  }

  static unregister(name: string): void {
    ToolRegistry.tools.delete(name)
    hilog.info(0x0000, 'ToolRegistry', `Unregistered tool: ${name}`)
  }

  static get(name: string): ToolInfo | undefined {
    return ToolRegistry.tools.get(name)
  }

  static list(): ToolInfo[] {
    return Array.from(ToolRegistry.tools.values())
  }

  static has(name: string): boolean {
    return ToolRegistry.tools.has(name)
  }

  static clear(): void {
    ToolRegistry.tools.clear()
    hilog.info(0x0000, 'ToolRegistry', 'Cleared all tools')
  }
}
