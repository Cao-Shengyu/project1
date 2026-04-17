import { TopBarComponent } from '../component/TopBarComponent';
import { OrderInfo, UserInfo } from '../types/ModelTypes';
import { ApiService } from '../services/ApiService';
import router from '@ohos.router';

@Entry
@Component
struct OrderListPage {
  @State isLoading: boolean = true;
  @State showEmpty: boolean = false;
  @State orderList: OrderInfo[] = [];
  @StorageLink('userInfo') userInfo: UserInfo = {
    id: 1,
    username: "旅行爱好者",
    password: '',
    email: '',
    real_name: '',
    signature: "探索世界每一个美好角落",
    avatar: ""
  };

  aboutToAppear() {
    this.loadOrderList();
  }

  async loadOrderList(): Promise<void> {
    this.isLoading = true;
    try {
      const orders = await ApiService.getInstance().getUserOrders(this.userInfo.id);
      this.orderList = orders.map((order): OrderInfo => ({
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
      }));
      this.showEmpty = this.orderList.length === 0;
    } catch (error) {
      console.error('加载订单列表失败:', error);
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
      
      Text('暂无订单')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2c3e50')
        .margin({ bottom: 8 })
      
      Text('您还没有预约任何景点门票')
        .fontSize(14)
        .fontColor('#6c757d')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      TopBarComponent({ leftTitle: '我的订单', isLeftBack: true })
      
      if (this.isLoading) {
        LoadingProgress()
          .width(40)
          .height(40)
          .margin({ top: 50 })
      } else if (this.showEmpty) {
        this.EmptySection()
      } else {
        List() {
          ForEach(this.orderList, (order: OrderInfo) => {
            ListItem() {
              Row() {
                Image(order.img ? order.img : $r('app.media.layered_image'))
                  .width(80)
                  .height(80)
                  .borderRadius(10)
                  .objectFit(ImageFit.Cover)
                  .margin({ right: 16 })

                Column() {
                  Row() {
                    Text(order.scenic_name)
                      .fontSize(18)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#2c3e50')
                    Blank()
                    Text(order.status === 'Pending' ? '待支付' : order.status === 'Paid' ? '已完成' : '已取消')
                      .fontSize(14)
                      .fontColor(order.status === 'Paid' ? '#27ae60' : order.status === 'Pending' ? '#e74c3c' : '#6c757d')
                  }
                  .width('100%')
                  .margin({ bottom: 8 })

                  Text(`门票类型：${order.ticket_type}`)
                    .fontSize(14)
                    .fontColor('#495057')
                    .margin({ bottom: 4 })
                    
                  Text(`下单日期：${order.order_date}`)
                    .fontSize(14)
                    .fontColor('#495057')
                    .margin({ bottom: 4 })

                  Row() {
                    Text(`￥${order.totalAmount}`)
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#e74c3c')
                    Blank()
                    if (order.status !== 'Cancelled') {
                      Button('取消订单')
                        .fontSize(12)
                        .fontColor('#ffffff')
                        .backgroundColor('#6c757d')
                        .borderRadius(15)
                        .width(80)
                        .height(26)
                        .onClick(() => {
                          ApiService.getInstance().cancelOrder(order.id).then((result) => {
                            if (result) {
                              this.loadOrderList();
                            }
                          }).catch((error:Error) => {
                            console.error('取消订单失败:', error);
                          });
                        })
                    }
                  }
                  .width('100%')
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#ffffff')
              .borderRadius(20)
              .shadow({ radius: 8, color: 'rgba(0,0,0,0.05)', offsetY: 2 })
              .margin({ bottom: 16 })
              .onClick(() => {
                router.pushUrl({ url: 'pages/Pending' });
              })
            }
          })
        }
        .width('100%')
        .padding(16)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }
}
