import UIAbility from '@ohos.app.ability.UIAbility'
import AbilityConstant from '@ohos.app.ability.AbilityConstant'
import Want from '@ohos.app.ability.Want'
import hilog from '@ohos.hilog'
import window from '@ohos.window'
import { AppContext } from '../services/AppContext'

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(0x0000, 'OpenCode', 'EntryAbility onCreate called')
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(0x0000, 'OpenCode', 'EntryAbility onWindowStageCreate called')
    
    // Store context in singleton
    AppContext.getInstance().setContext(this.context)
    
    windowStage.loadContent('pages/IndexPage')
  }

  onWindowStageDestroy(): void {
    hilog.info(0x0000, 'OpenCode', 'EntryAbility onWindowStageDestroy')
  }

  onDestroy(): void {
    hilog.info(0x0000, 'OpenCode', 'EntryAbility onDestroy')
  }

  onForeground(): void {
    hilog.info(0x0000, 'OpenCode', 'EntryAbility onForeground')
  }

  onBackground(): void {
    hilog.info(0x0000, 'OpenCode', 'EntryAbility onBackground')
  }
}
