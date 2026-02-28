import hilog from '@ohos.hilog'
import pasteboard from '@ohos.pasteboard'

export class ClipboardService {
  static async read(): Promise<string> {
    try {
      hilog.info(0x0000, 'OpenCode Clipboard', 'Reading clipboard')
      
      const systemPasteboard = pasteboard.getSystemPasteboard()
      const pasteData = await systemPasteboard.getPasteData()
      
      if (pasteData && pasteData.getRecordCount() > 0) {
        const record = pasteData.getRecordAt(0)
        const mimeType = record.mimeType
        if (mimeType === pasteboard.MIMETYPE_TEXT_PLAIN) {
          const text = pasteData.getPrimaryText()
          hilog.info(0x0000, 'OpenCode Clipboard', `Clipboard content: ${text}`)
          return text ?? ''
        }
      }
      
      return ''
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Clipboard', `Read error: ${error}`)
      throw new Error('Failed to read clipboard')
    }
  }

  static async write(text: string): Promise<void> {
    try {
      hilog.info(0x0000, 'OpenCode Clipboard', `Writing to clipboard: ${text}`)
      
      const systemPasteboard = pasteboard.getSystemPasteboard()
      const pasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, text)
      
      await systemPasteboard.setData(pasteData)
      
      hilog.info(0x0000, 'OpenCode Clipboard', 'Clipboard updated successfully')
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Clipboard', `Write error: ${error}`)
      throw new Error('Failed to write to clipboard')
    }
  }
}
