import { AppColors } from '../common/AppColors';
import { SettingsSegmentBar } from './SettingsSegmentBar';

@Component
export struct WallpaperSettingsPage {
  @Prop wallpaperMode: string = '';
  @Prop wallpaperLabel: string = '';
  onSetWallpaper: (mode: string) => void = () => {};
  onPickCustomWallpaper: () => void = () => {};

  build() {
    Column() {
      Text('当前：' + this.wallpaperLabel)
        .fontSize(11)
        .fontColor(AppColors.TEXT_SECONDARY)
        .width('100%')
      Column() {
        SettingsSegmentBar({
          labels: ['渐变色', '灰白', '自定义图片'],
          selected: this.wallpaperMode === 'gray' ? 1 : (this.wallpaperMode === 'custom' ? 2 : 0),
          onSelect: (idx: number) => {
            if (idx === 0) {
              this.onSetWallpaper('gradient');
            } else if (idx === 1) {
              this.onSetWallpaper('gray');
            } else {
              this.onPickCustomWallpaper();
            }
          }
        })
      }
      .width('100%')
      .padding(3)
      .backgroundColor('rgba(255,255,255,0.24)')
      .borderRadius(14)
      .margin({ top: 8 })
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 12, bottom: 12 })
    .alignItems(HorizontalAlign.Start)
  }
}

@Component
export struct StartupSettingsPage {
  @Prop startupMode: string = '';
  @Prop startupUrl: string = '';
  onSetStartupMode: (mode: string) => void = () => {};
  onStartupUrlChange: (v: string) => void = () => {};

  build() {
    Column() {
      Column() {
        SettingsSegmentBar({
          labels: ['主页', '恢复上次', '指定网址'],
          selected: this.startupMode === 'restore' ? 1 : (this.startupMode === 'url' ? 2 : 0),
          onSelect: (idx: number) => {
            if (idx === 0) {
              this.onSetStartupMode('home');
            } else if (idx === 1) {
              this.onSetStartupMode('restore');
            } else {
              this.onSetStartupMode('url');
            }
          }
        })
      }
      .width('100%')
      .padding(3)
      .backgroundColor('rgba(255,255,255,0.24)')
      .borderRadius(14)
      if (this.startupMode === 'url') {
        TextInput({ text: this.startupUrl, placeholder: '例如 https://www.example.com' })
          .keyboardAppearance(KeyboardAppearance.IMMERSIVE)
          .fontSize(12)
          .height(38)
          .backgroundColor('rgba(20,23,31,0.06)')
          .fontColor(AppColors.TEXT_PRIMARY)
          .borderRadius(10)
          .margin({ top: 8 })
          .onChange((v: string) => {
            this.onStartupUrlChange(v);
          })
      }
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 12, bottom: 12 })
    .alignItems(HorizontalAlign.Start)
  }
}

@Component
export struct AddressDisplaySettingsPage {
  @Prop addressBarDisplay: string = '';
  onSetAddressDisplay: (v: string) => void = () => {};

  build() {
    Column() {
      Column() {
        SettingsSegmentBar({
          labels: ['标题', '地址', '域名'],
          selected: this.addressBarDisplay === 'url' ? 1 : (this.addressBarDisplay === 'domain' ? 2 : 0),
          onSelect: (idx: number) => {
            if (idx === 0) {
              this.onSetAddressDisplay('title');
            } else if (idx === 1) {
              this.onSetAddressDisplay('url');
            } else {
              this.onSetAddressDisplay('domain');
            }
          }
        })
      }
      .width('100%')
      .padding(3)
      .backgroundColor('rgba(255,255,255,0.24)')
      .borderRadius(14)
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 12, bottom: 12 })
    .alignItems(HorizontalAlign.Start)
  }
}

@Component
export struct TabAutoCloseSettingsPage {
  @Prop days: number = 0;
  onSetDays: (days: number) => void = () => {};

  build() {
    Column() {
      Text('超过设定天数未访问的标签页会自动关闭，并释放其网页与缓存占用；当前正在查看的标签页不会关闭。')
        .fontSize(10)
        .fontColor(AppColors.TEXT_SECONDARY)
        .lineHeight(15)
        .width('100%')
        .margin({ bottom: 10 })
      Column() {
        SettingsSegmentBar({
          labels: ['关闭', '3 天', '5 天', '7 天'],
          selected: this.days === 3 ? 1 : (this.days === 5 ? 2 : (this.days === 7 ? 3 : 0)),
          onSelect: (idx: number) => {
            if (idx === 0) {
              this.onSetDays(0);
            } else if (idx === 1) {
              this.onSetDays(3);
            } else if (idx === 2) {
              this.onSetDays(5);
            } else {
              this.onSetDays(7);
            }
          }
        })
      }
      .width('100%')
      .padding(3)
      .backgroundColor('rgba(255,255,255,0.24)')
      .borderRadius(14)
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 12, bottom: 12 })
    .alignItems(HorizontalAlign.Start)
  }
}
