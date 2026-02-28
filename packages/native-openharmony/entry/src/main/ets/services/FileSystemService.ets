import hilog from '@ohos.hilog'
import fs from '@ohos.file.fs'
import util from '@ohos.util'
import common from '@ohos.app.ability.common'

export class FileSystemService {
  private context: common.UIAbilityContext

  constructor(context: common.UIAbilityContext) {
    this.context = context
  }

  async readFile(path: string): Promise<string> {
    try {
      hilog.info(0x0000, 'OpenCode FileSystem', `Reading file: ${path}`)
      
      const filesDir = this.context.filesDir
      const fullPath = `${filesDir}/${path}`
      
      const fileStat = await fs.stat(fullPath)
      if (!fileStat.isFile()) {
        throw new Error(`Not a file: ${path}`)
      }
      
      const file = fs.openSync(fullPath, fs.OpenMode.READ_ONLY)
      const buffer = new ArrayBuffer(fileStat.size)
      fs.readSync(file.fd, buffer)
      fs.closeSync(file)
      
      const decoder = new util.TextDecoder('utf-8')
      const content = decoder.decodeWithStream(new Uint8Array(buffer))
      
      return content
    } catch (error) {
      hilog.error(0x0000, 'OpenCode FileSystem', `Read error: ${error}`)
      throw new Error(`Failed to read file: ${path}`)
    }
  }

  async writeFile(path: string, content: string): Promise<void> {
    try {
      hilog.info(0x0000, 'OpenCode FileSystem', `Writing file: ${path}`)
      
      const filesDir = this.context.filesDir
      const fullPath = `${filesDir}/${path}`
      
      const dirPath = fullPath.substring(0, fullPath.lastIndexOf('/'))
      await fs.mkdir(dirPath)
      
      const encoder = new util.TextEncoder()
      const uint8Array = encoder.encodeInto(content)
      
      const file = fs.openSync(fullPath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE)
      fs.writeSync(file.fd, uint8Array)
      fs.closeSync(file)
      
      hilog.info(0x0000, 'OpenCode FileSystem', `File written successfully: ${path}`)
    } catch (error) {
      hilog.error(0x0000, 'OpenCode FileSystem', `Write error: ${error}`)
      throw new Error(`Failed to write file: ${path}`)
    }
  }

  async listFiles(path: string): Promise<string[]> {
    try {
      hilog.info(0x0000, 'OpenCode FileSystem', `Listing directory: ${path}`)
      
      const filesDir = this.context.filesDir
      let fullPath = filesDir
      
      if (path && path !== '.') {
        fullPath = `${filesDir}/${path}`
      }
      
      hilog.info(0x0000, 'OpenCode FileSystem', `Full path: ${fullPath}`)
      
      const fileStat = await fs.stat(fullPath)
      if (!fileStat.isDirectory()) {
        hilog.error(0x0000, 'OpenCode FileSystem', `Not a directory: ${path}`)
        throw new Error(`Not a directory: ${path}`)
      }
      
      const files = await fs.listFile(fullPath)
      hilog.info(0x0000, 'OpenCode FileSystem', `Files found: ${JSON.stringify(files)}`)
      return files
    } catch (error) {
      hilog.error(0x0000, 'OpenCode FileSystem', `List error: ${error}`)
      return []
    }
  }

  async getFileStats(path: string): Promise<fs.Stat> {
    try {
      const filesDir = this.context.filesDir
      const fullPath = `${filesDir}/${path}`
      return await fs.stat(fullPath)
    } catch (error) {
      hilog.error(0x0000, 'OpenCode FileSystem', `Stat error: ${error}`)
      throw new Error(`Failed to get file stats: ${path}`)
    }
  }

  async deleteFile(path: string): Promise<void> {
    try {
      hilog.info(0x0000, 'OpenCode FileSystem', `Deleting file: ${path}`)
      
      const filesDir = this.context.filesDir
      const fullPath = `${filesDir}/${path}`
      
      await fs.unlink(fullPath)
      hilog.info(0x0000, 'OpenCode FileSystem', `File deleted successfully: ${path}`)
    } catch (error) {
      hilog.error(0x0000, 'OpenCode FileSystem', `Delete error: ${error}`)
      throw new Error(`Failed to delete file: ${path}`)
    }
  }
}
