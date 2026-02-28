import router from '@ohos.router'
import web_webview from '@ohos.web.webview'
import { BridgeHandler } from '../bridge/BridgeHandler'
import { FileSystemService } from '../services/FileSystemService'
import { StorageService } from '../services/StorageService'
import { AppContext } from '../services/AppContext'
import common from '@ohos.app.ability.common'

interface BridgeProxyObject {
  postMessage: (message: string) => void
}

@Entry
@Component
struct IndexPage {
  @State webController: web_webview.WebviewController = new web_webview.WebviewController()
  @State message: string = 'Loading OpenCode...'
  private bridgeHandler: BridgeHandler | null = null
  private fileSystem: FileSystemService | null = null
  private storage: StorageService | null = null
  private proxyRegistered: boolean = false

  aboutToAppear(): void {
    this.setupMessageListener()
  }

  private initializeServices(): void {
    const context = AppContext.getInstance().getContext()
    if (context && !this.bridgeHandler) {
      this.bridgeHandler = new BridgeHandler(this.webController, context)
      this.fileSystem = new FileSystemService(context)
      this.storage = new StorageService(context)
      
      this.storage.init().catch(() => {})
    }
  }

  build() {
    Row() {
      Column() {
        Row() {
          Text('OpenCode AI Assistant')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
        }
        .width('100%')
        .height(60)
        .backgroundColor('#1f2937')
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)

        Stack() {
          Web({
            src: 'resource://rawfile/index.html',
            controller: this.webController
          })
            .width('100%')
            .height('100%')
            .javaScriptAccess(true)
            .fileAccess(true)
            .domStorageAccess(true)
            .mixedMode(MixedMode.All)
            .onControllerAttached(() => {
              if (!this.proxyRegistered) {
                this.setupMessageListener()
              }
            })
            .onPageBegin(() => {
              this.message = 'Loading OpenCode interface...'
              this.initializeServices()
            })
            .onProgressChange(() => {
            })
            .onPageEnd(() => {
              this.message = 'OpenCode loaded successfully!'
              
              setTimeout(() => {
                this.injectJSBridge()
              }, 100)
            })
            .onErrorReceive((event: Object) => {
              this.message = 'Error loading page'
            })

          if (this.message !== 'OpenCode loaded successfully!') {
            Column() {
              LoadingProgress()
                .width(50)
                .height(50)
                .color(0x317AFD)
              Text(this.message)
                .fontSize(16)
                .fontColor(Color.White)
                .margin({ top: 16 })
            }
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .width('100%')
            .height('100%')
            .backgroundColor('#111827')
          }
        }
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#111827')
  }

  private injectJSBridge(): void {
    const bridgeScript = `
      (function() {
        if (typeof window.OHOSBridge === 'undefined') {
          window.OHOSBridge = {
            postMessage: function(message) {
              if (typeof bridge !== 'undefined') {
                bridge.postMessage(message);
              }
            }
          };
          
          const readyEvent = new CustomEvent('bridgeReady', { detail: { native: true } });
          window.dispatchEvent(readyEvent);
          
          const event = new Object();
          event['type'] = 'bridge-ready';
          event['native'] = true;
          window.postMessage(event, '*');
        }
      })();
    `

    this.webController.runJavaScript(bridgeScript)
  }

  private setupMessageListener(): void {
    try {
      const self = this
      const bridgeProxy: BridgeProxyObject = {
        postMessage: (message: string): void => {
          if (self.bridgeHandler) {
            self.bridgeHandler.handleMessage(message)
          }
        }
      }

      this.webController.registerJavaScriptProxy(bridgeProxy, 'bridge', ['postMessage'])
      this.proxyRegistered = true
    } catch (error) {
    }
  }
}
