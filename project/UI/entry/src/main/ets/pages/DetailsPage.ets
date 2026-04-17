import router from '@ohos.router';
import { ScenicInfo, TicketInfo } from '../types/ModelTypes';
import { ApiService } from '../services/ApiService';
import { TopBarComponent } from '../component/TopBarComponent';
import { TicketComponent } from '../component/TicketComponent';

interface DetailParams {
  scenicInfo: ScenicInfo;
}

@Entry
@Component
struct DetailsPage {
  @State scenicInfo: ScenicInfo = (router.getParams() as DetailParams).scenicInfo;
  @State ticketList: TicketInfo[] = [];
  @State isLoading: boolean = true;

  aboutToAppear() {
    this.loadTickets();
  }

  async loadTickets(): Promise<void> {
    this.isLoading = true;
    try {
      const today = new Date().toISOString().split('T')[0]; // YYYY-MM-DD格式
      const tickets = await ApiService.getInstance().getTickets(this.scenicInfo.name, today);
      this.ticketList = tickets.map((ticket): TicketInfo => ({
        ticket_id: ticket.ticket_id,
        scenic_name: ticket.scenic_name,
        date: ticket.date,
        price: ticket.price,
        stock: ticket.stock,
        // 添加前端需要的额外字段
        id: ticket.ticket_id,
        scenicId: this.scenicInfo.id,
        type: `票价: ${ticket.price}元` // 根据后端数据调整
      }));
    } catch (error) {
      console.error('加载票务信息失败:', error);
      this.ticketList = [];
    } finally {
      this.isLoading = false;
    }
  }

  @Builder
  ScenicImageSection() {
    Column() {
      Image(this.scenicInfo.img)
        .width('100%')
        .height(300)
        .objectFit(ImageFit.Cover)
        .borderRadius({
          topLeft: 0,
          topRight: 0,
          bottomLeft: 20,
          bottomRight: 20
        })
    }
  }

  build() {
    Column() {
      TopBarComponent({ leftTitle: '景点详情', isLeftBack: true })
        .zIndex(1)

      Scroll() {
        Column() {
          this.ScenicImageSection()

          Column() {
            Text(this.scenicInfo.name)
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2c3e50')
              .margin({ top: 16, bottom: 8 })

            Row() {
              Image($r('app.media.product1'))
                .width(16)
                .height(16)
                .margin({ right: 4 })
              Text(this.scenicInfo.location)
                .fontSize(14)
                .fontColor('#6c757d')
            }
            .margin({ bottom: 16 })

            Text('景点介绍')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2c3e50')
              .margin({ bottom: 8 })

            Text(this.scenicInfo.description)
              .fontSize(16)
              .fontColor('#495057')
              .lineHeight(24)
              .margin({ bottom: 20 })

            Text('门票预订')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2c3e50')
              .margin({ bottom: 8 })

            if (this.isLoading) {
              LoadingProgress()
                .width(40)
                .height(40)
                .margin({ top: 20 })
            } else {
              ForEach(this.ticketList, (ticket: TicketInfo) => {
                TicketComponent({ ticket: ticket, scenicInfo: this.scenicInfo })
              })
            }
          }
          .padding(20)
          .alignItems(HorizontalAlign.Start)
        }
      }
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }
}
