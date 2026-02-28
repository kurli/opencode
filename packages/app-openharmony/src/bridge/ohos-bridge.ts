/**
 * OpenHarmony Bridge
 *
 * This module provides communication between the web application
 * and the OpenHarmony native layer through the WebView component.
 */

export interface OHOSBridgeMessage {
  id: string
  method: string
  params?: Record<string, unknown>
}

export interface OHOSBridgeResponse {
  id: string
  result?: unknown
  error?: string
}

class OHOSBridgeClass {
  private pendingRequests = new Map<string, { resolve: (value: unknown) => void; reject: (error: Error) => void }>()
  private messageId = 0

  constructor() {
    // Listen for messages from native OpenHarmony layer
    window.addEventListener("message", this.handleMessage.bind(this))
  }

  private generateMessageId(): string {
    return `msg_${++this.messageId}_${Date.now()}`
  }

  private handleMessage(event: MessageEvent): void {
    const response = event.data as OHOSBridgeResponse
    if (!response.id) return

    const pending = this.pendingRequests.get(response.id)
    if (pending) {
      if (response.error) {
        pending.reject(new Error(response.error))
      } else {
        pending.resolve(response.result)
      }
      this.pendingRequests.delete(response.id)
    }
  }

  private sendMessage(method: string, params?: Record<string, unknown>): Promise<unknown> {
    return new Promise((resolve, reject) => {
      const id = this.generateMessageId()
      const message: OHOSBridgeMessage = { id, method, params }

      this.pendingRequests.set(id, { resolve, reject })

      // Send message to native OpenHarmony layer
      // @ts-expect-error - OHOS specific API
      if (window.OHOSBridge && window.OHOSBridge.postMessage) {
        // @ts-expect-error - OHOS specific API
        window.OHOSBridge.postMessage(JSON.stringify(message))
      } else {
        // Fallback for development/testing
        console.warn("OHOSBridge not available, using mock implementation")
        this.handleMockMessage(method, params).then(resolve).catch(reject)
        this.pendingRequests.delete(id)
      }

      // Set timeout for request
      setTimeout(() => {
        if (this.pendingRequests.has(id)) {
          this.pendingRequests.delete(id)
          reject(new Error(`Request timeout: ${method}`))
        }
      }, 30000)
    })
  }

  private async handleMockMessage(method: string, params?: Record<string, unknown>): Promise<unknown> {
    // Mock implementation for development
    switch (method) {
      case "terminal.execute":
        return `Mock output for: ${params?.command || "unknown command"}`
      case "file.read":
        return `Mock file content for: ${params?.path || "unknown path"}`
      case "file.write":
        return null
      case "file.list":
        return ["file1.ts", "file2.js", "README.md"]
      case "process.start":
        return 12345
      case "process.kill":
        return null
      case "storage.get":
        return null
      case "storage.set":
        return null
      case "clipboard.read":
        return "Mock clipboard content"
      case "clipboard.write":
        return null
      case "notify":
        return null
      case "openLink":
        return null
      default:
        throw new Error(`Unknown method: ${method}`)
    }
  }

  // Terminal operations
  async terminalExecute(command: string): Promise<string> {
    const result = await this.sendMessage("terminal.execute", { command })
    return result as string
  }

  // File operations
  async fileRead(path: string): Promise<string> {
    const result = await this.sendMessage("file.read", { path })
    return result as string
  }

  async fileWrite(path: string, content: string): Promise<void> {
    await this.sendMessage("file.write", { path, content })
  }

  async fileList(path: string): Promise<string[]> {
    const result = await this.sendMessage("file.list", { path })
    return result as string[]
  }

  // Process management
  async processStart(command: string, args: string[]): Promise<number> {
    const result = await this.sendMessage("process.start", { command, args })
    return result as number
  }

  async processKill(pid: number): Promise<void> {
    await this.sendMessage("process.kill", { pid })
  }

  // Storage operations
  async storageGet(key: string): Promise<string | null> {
    const result = await this.sendMessage("storage.get", { key })
    return result as string | null
  }

  async storageSet(key: string, value: string): Promise<void> {
    await this.sendMessage("storage.set", { key, value })
  }

  // Clipboard operations
  async clipboardRead(): Promise<string> {
    const result = await this.sendMessage("clipboard.read")
    return result as string
  }

  async clipboardWrite(text: string): Promise<void> {
    await this.sendMessage("clipboard.write", { text })
  }

  // Platform operations
  async notify(title: string, description?: string, href?: string): Promise<void> {
    await this.sendMessage("notify", { title, description, href })
  }

  async openLink(url: string): Promise<void> {
    await this.sendMessage("openLink", { url })
  }
}

// Create singleton instance
export const OHOSBridge = new OHOSBridgeClass()

// Type declarations for OHOSBridge global object
declare global {
  interface Window {
    OHOSBridge?: {
      postMessage: (message: string) => void
    }
  }
}
