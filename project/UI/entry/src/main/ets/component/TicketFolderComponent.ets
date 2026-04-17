import { OrderInfo, UserInfo } from '../types/ModelTypes';
import { ApiService } from '../services/ApiService';

@Component
export struct TicketFolderComponent {
  @State isLoading: boolean = true;
  @State showEmpty: boolean = false;
  @State ticketList: OrderInfo[] = [];
  @StorageLink('userInfo') userInfo: UserInfo = {
    id: 1,
    username: "旅行爱好者",
    email: "@qq.com",
    password: '',
    signature: "探索世界每一个美好角落",
    avatar: "",
    real_name: ""
  };

  aboutToAppear() {
    this.loadTicketList();
  }

  async loadTicketList() {
    this.isLoading = true;
    try {
      let allOrders = await ApiService.getInstance().getUserOrders(this.userInfo.id);
      this.ticketList = allOrders.filter(order => order.status !== 'cancelled').map(order => {
        let orderInfo: OrderInfo = {
          id: order.id,
          user_id: order.user_id,
          ticket_id: order.ticket_id,
          ticket_type: order.ticket_type,
          quantity: order.quantity,
          total_price: order.total_price,
          order_date: order.order_date,
          ticket_date: order.ticket_date,
          status: order.status,
          img: order.img_url,
          scenic_name: order.scenic_name,
          totalAmount: order.total_price
        };
        return orderInfo;
      });
      this.showEmpty = this.ticketList.length === 0;
    } catch (error) {
      console.error('加载票夹列表失败:', error);
      this.showEmpty = true;
    } finally {
      this.isLoading = false;
    }
  }

  @Builder
  EmptySection() {
    Column() {
      Image($r('app.media.layered_image'))
        .width(120)
        .height(120)
        .margin({ bottom: 16 })
      
      Text('空空如也')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2c3e50')
        .margin({ bottom: 8 })
      
      Text('您还没有可用的门票，快去探索景点吧')
        .fontSize(14)
        .fontColor('#6c757d')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      Text('我的票夹')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2c3e50')
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 8 })
        .backgroundColor('#ffffff')
        
      if (this.isLoading) {
        LoadingProgress()
          .width(40)
          .height(40)
          .margin({ top: 50 })
      } else if (this.showEmpty) {
        this.EmptySection()
      } else {
        List() {
          ForEach(this.ticketList, (ticket: OrderInfo) => {
            ListItem() {
              Column() {
                Row() {
                  Text(ticket.scenic_name)
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#ffffff')
                  Blank()
                  Text(ticket.ticket_type)
                    .fontSize(14)
                    .fontColor('#ffffff')
                    .backgroundColor('rgba(255,255,255,0.3)')
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                    .borderRadius(12)
                }
                .width('100%')
                .padding(16)
                .backgroundColor('#409EFF')
                .borderRadius({ topLeft: 16, topRight: 16 })
                
                Row() {
                  Column() {
                    Text('游玩时间')
                      .fontSize(12)
                      .fontColor('#6c757d')
                      .margin({ bottom: 4 })
                    Text(ticket.ticket_date)
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#2c3e50')
                  }
                  .alignItems(HorizontalAlign.Start)
                  
                  Blank()
                  
                  Image($r('app.media.layered_image'))
                    .width(40)
                    .height(40)
                }
                .width('100%')
                .padding(16)
                .backgroundColor('#ffffff')
                .borderRadius({ bottomLeft: 16, bottomRight: 16 })
              }
              .width('100%')
              .margin({ bottom: 16 })
              .shadow({ radius: 8, color: 'rgba(0,0,0,0.1)', offsetY: 2 })
            }
            .padding({ left: 16, right: 16 })
          })
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ top: 16 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }
}