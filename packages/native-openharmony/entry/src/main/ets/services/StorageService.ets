import hilog from '@ohos.hilog'
import common from '@ohos.app.ability.common'
import data_preferences from '@ohos.data.preferences'

export class StorageService {
  private context: common.UIAbilityContext
  private preferences: data_preferences.Preferences | null = null

  constructor(context: common.UIAbilityContext) {
    this.context = context
  }

  async init(): Promise<void> {
    try {
      this.preferences = await data_preferences.getPreferences(this.context, 'OpenCode_Store')
      hilog.info(0x0000, 'OpenCode Storage', 'Storage initialized')
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Storage', `Init error: ${error}`)
      const err = error instanceof Error ? error : new Error(String(error))
      throw err
    }
  }

  async get(key: string): Promise<string | null> {
    try {
      if (!this.preferences) {
        await this.init()
      }
      
      const value = await this.preferences?.get(key, null)
      const result = value !== null && value !== undefined ? String(value) : null
      hilog.info(0x0000, 'OpenCode Storage', `Getting: ${key} = ${result}`)
      return result
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Storage', `Get error: ${error}`)
      return null
    }
  }

  async set(key: string, value: string): Promise<void> {
    try {
      if (!this.preferences) {
        await this.init()
      }

      await this.preferences?.put(key, value)
      await this.preferences?.flush()
      hilog.info(0x0000, 'OpenCode Storage', `Setting: ${key} = ${value}`)
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Storage', `Set error: ${error}`)
      const err = error instanceof Error ? error : new Error(String(error))
      throw err
    }
  }

  async delete(key: string): Promise<void> {
    try {
      if (!this.preferences) {
        await this.init()
      }

      await this.preferences?.delete(key)
      await this.preferences?.flush()
      hilog.info(0x0000, 'OpenCode Storage', `Deleted: ${key}`)
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Storage', `Delete error: ${error}`)
      const err = error instanceof Error ? error : new Error(String(error))
      throw err
    }
  }

  async clear(): Promise<void> {
    try {
      if (!this.preferences) {
        await this.init()
      }

      await this.preferences?.clear()
      await this.preferences?.flush()
      hilog.info(0x0000, 'OpenCode Storage', 'Cleared all storage')
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Storage', `Clear error: ${error}`)
      const err = error instanceof Error ? error : new Error(String(error))
      throw err
    }
  }

  async getAllKeys(): Promise<string[]> {
    try {
      if (!this.preferences) {
        await this.init()
      }

      const keys = await this.preferences?.getAll()
      return keys ? Object.keys(keys) : []
    } catch (error) {
      hilog.error(0x0000, 'OpenCode Storage', `GetAllKeys error: ${error}`)
      return []
    }
  }
}
