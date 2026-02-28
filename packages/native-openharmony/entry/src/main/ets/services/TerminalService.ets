import hilog from '@ohos.hilog'

export class TerminalService {
  static async executeCommand(command: string): Promise<string> {
    return new Promise<string>((resolve: (value: string) => void, reject: (reason: Error) => void) => {
      try {
        hilog.info(0x0000, 'OpenCode Terminal', `Executing: ${command}`)
        
        const mockOutput = TerminalService.getMockOutput(command)
        
        setTimeout(() => {
          resolve(mockOutput)
        }, 1000)
        
      } catch (error) {
        hilog.error(0x0000, 'OpenCode Terminal', `Error: ${error}`)
        const err = error instanceof Error ? error : new Error(String(error))
        reject(err)
      }
    })
  }

  private static getMockOutput(command: string): string {
    if (command.includes('ls')) {
      return 'file1.ts\nfile2.js\nREADME.md\ndirectory/'
    } else if (command.includes('pwd')) {
      return '/data/storage/el2/base/haps/entry/files'
    } else if (command.includes('whoami')) {
      return 'OpenCode'
    } else if (command.includes('date')) {
      return new Date().toString()
    } else {
      return `Command executed: ${command}`
    }
  }
}
