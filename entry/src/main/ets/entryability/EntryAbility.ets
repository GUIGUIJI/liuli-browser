import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { webview } from '@kit.ArkWeb';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      const features: webview.BackForwardCacheSupportedFeatures = new webview.BackForwardCacheSupportedFeatures();
      features.nativeEmbed = true;
      features.mediaTakeOver = true;
      webview.WebviewController.enableBackForwardCache(features);
      webview.WebviewController.initializeWebEngine();
    } catch (e) {
    }
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.getMainWindow((err, win: window.Window) => {
      if (!err.code) {
        try {
          win.setWindowLayoutFullScreen(true).catch((e: BusinessError) => {
          });
          win.setWindowSystemBarProperties({
            statusBarColor: '#00000000',
            statusBarContentColor: '#171A22',
            navigationBarColor: '#00000000',
            navigationBarContentColor: '#FFFFFF'
          }).catch((e: BusinessError) => {
          });
        } catch (e) {
        }
      }
    });
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        console.error('GlassBrowser loadContent failed: ' + JSON.stringify(err));
      }
    });
  }

}
