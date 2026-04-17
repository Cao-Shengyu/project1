import { TicketInfo, ScenicInfo } from '../types/ModelTypes';
import router from '@ohos.router';

@Component
export struct TicketComponent {
  @Prop ticket: TicketInfo;
  @Prop scenicInfo: ScenicInfo;
  
  build() {
    Row() {
      Column() {
        Text(`门票 (ID: ${this.ticket.ticket_id})`)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2c3e50')
        Text(`库存: ${this.ticket.stock}`)
          .fontSize(14)
          .fontColor('#6c757d')
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)

      Blank()

      Column() {
        Text(`￥${this.ticket.price}`)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#e74c3c')
          .margin({ bottom: 8 })

        Button('预订')
          .fontSize(14)
          .backgroundColor('#409EFF')
          .borderRadius(20)
          .width(80)
          .height(30)
          .onClick(() => {
            router.pushUrl({
              url: 'pages/ReservationInfoPage',
              params: { ticketInfo: this.ticket, scenicInfo: this.scenicInfo }
            })
          })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(20)
    .shadow({ radius: 8, color: 'rgba(0,0,0,0.05)', offsetY: 2 })
    .margin({ top: 10 })
  }
}
