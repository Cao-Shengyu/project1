import { HomeComponent } from '../component/HomeComponent';
import { MineComponent } from '../component/MineComponent';
import { TicketFolderComponent } from '../component/TicketFolderComponent';
import router from '@ohos.router'

@Entry
@Component

struct Pending {
  build() {
    Column() {
      Row() {
        Image($r('app.media.left'))
          .width(24)
          .height(24)
          .onClick(() => {
            router.back()
          })
        Text('返回')
          .fontSize(16)
          .fontColor('#2c3e50')
          .margin({ left: 8 })
          .onClick(() => {
            router.back()
          })
      }
      .width('100%')
      .padding({ left: 16, top: 16, bottom: 16 })
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Start)
      
      Column() {
        Text('产能不足👋')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2c3e50')
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }
}
