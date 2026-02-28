import common from '@ohos.app.ability.common'

export class AppContext {
  private static instance: AppContext | null = null
  private context: common.UIAbilityContext | null = null

  private constructor() {}

  static getInstance(): AppContext {
    if (!AppContext.instance) {
      AppContext.instance = new AppContext()
    }
    return AppContext.instance
  }

  setContext(context: common.UIAbilityContext): void {
    this.context = context
  }

  getContext(): common.UIAbilityContext | null {
    return this.context
  }
}
