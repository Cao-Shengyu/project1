import router from '@ohos.router';
import { TopBarComponent } from '../component/TopBarComponent';
import { TicketInfo, ScenicInfo, UserInfo, CreateOrderRequest } from '../types/ModelTypes';
import { ApiService } from '../services/ApiService';

const defaultUserInfo: UserInfo = {
  id: 1,
  email: '',
  real_name: '',
  username: '旅行爱好者',
  password: '',
  signature: '探索世界每一个美好角落',
  avatar: ''
};

interface DateInfo {
  date: string;
  isSelected: boolean;
}


class ReservationParams {
  ticketInfo?: TicketInfo;
  scenicInfo?: ScenicInfo;
}

@Entry
@Component
struct ReservationInfoPage {
  @State ticketInfo: TicketInfo = (router.getParams() as ReservationParams).ticketInfo as TicketInfo;
  @State scenicInfo: ScenicInfo = (router.getParams() as ReservationParams).scenicInfo as ScenicInfo;
  @State quantity: number = 1;
  @State selectedDate: string = '';
  @State dateList: DateInfo[] = [];
  @StorageLink('userInfo') userInfo: UserInfo = defaultUserInfo;

  aboutToAppear() {
    let baseTime = new Date().getTime();
    for (let i = 0; i < 7; i++) {
      let d = new Date(baseTime + i * 24 * 3600 * 1000);
      let dateStr = `${d.getMonth() + 1}-${d.getDate()}`;
      this.dateList.push({
        date: dateStr,
        isSelected: i === 0
      });
    }
    this.selectedDate = this.dateList[0].date;
  }

  selectDate(index: number) {
    this.dateList.forEach((item, idx) => {
      item.isSelected = (idx === index);
    });
    this.selectedDate = this.dateList[index].date;
    this.dateList = [...this.dateList];
  }

  @Builder
  DateSelectionSection() {
    Scroll() {
      Row() {
        ForEach(this.dateList, (item: DateInfo, index: number) => {
          Column() {
            Text(item.date)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(item.isSelected ? '#ffffff' : '#495057')
          }
          .width(60)
          .height(60)
          .backgroundColor(item.isSelected ? '#409EFF' : '#ffffff')
          .borderRadius(30)
          .justifyContent(FlexAlign.Center)
          .margin({ right: 10 })
          .onClick(() => {
            this.selectDate(index);
          })
        })
      }
      .padding({ top: 10, bottom: 10 })
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
  }

  submitOrder() {
    if (!this.selectedDate) {
      return;
    }
    const orderData: CreateOrderRequest = {
      user_id: this.userInfo.id,
      ticket_id: this.ticketInfo.ticket_id,
      quantity: this.quantity,
      ticket_date: this.selectedDate
    };

    ApiService.getInstance().createOrder(orderData).then((result) => {
      if (result) {
        router.pushUrl({ url: 'pages/OrderListPage' });
      } else {
        // 处理创建失败的情况
        console.error('创建订单失败');
      }
    }).catch((error:Error) => {
      console.error('提交订单失败:', error);
    });
  }

  build() {
    Column() {
      TopBarComponent({ leftTitle: '填写预订', isLeftBack: true })
      
      Scroll() {
        Column() {
          Row() {
            Image(this.scenicInfo.img)
              .width(80)
              .height(80)
              .borderRadius(10)
              .objectFit(ImageFit.Cover)
              .margin({ right: 16 })
            Column() {
              Text(this.scenicInfo.name)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2c3e50')
                .margin({ bottom: 8 })
              Text(`${this.ticketInfo.type} ￥${this.ticketInfo.price}`)
                .fontSize(16)
                .fontColor('#e74c3c')
            }
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#ffffff')
          .borderRadius(20)
          .shadow({ radius: 8, color: 'rgba(0,0,0,0.05)', offsetY: 2 })
          .margin({ bottom: 20 })
          
          Text('选择出行日期')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2c3e50')
            .margin({ bottom: 10 })
            .width('100%')
          
          this.DateSelectionSection()
          
          Row() {
            Text('购买数量')
              .fontSize(16)
              .fontColor('#2c3e50')
            Blank()
            Row() {
              Button('-')
                .width(40)
                .height(40)
                .backgroundColor('#f8f9fa')
                .fontColor('#2c3e50')
                .onClick(() => {
                  if (this.quantity > 1) this.quantity--;
                })
              Text(this.quantity.toString())
                .fontSize(16)
                .margin({ left: 16, right: 16 })
              Button('+')
                .width(40)
                .height(40)
                .backgroundColor('#f8f9fa')
                .fontColor('#2c3e50')
                .onClick(() => {
                  this.quantity++;
                })
            }
          }
          .width('100%')
          .padding(20)
          .backgroundColor('#ffffff')
          .borderRadius(20)
          .shadow({ radius: 8, color: 'rgba(0,0,0,0.05)', offsetY: 2 })
          .margin({ top: 20 })
        }
        .padding(16)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .layoutWeight(1)

      Row() {
        Column() {
          Text('总价')
            .fontSize(14)
            .fontColor('#6c757d')
          Text(`￥${this.quantity * this.ticketInfo.price}`)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#e74c3c')
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Button('提交订单')
          .width(120)
          .height(44)
          .backgroundColor('#409EFF')
          .borderRadius(22)
          .fontSize(16)
          .onClick(() => {
            this.submitOrder()
          })
      }
      .width('100%')
      .backgroundColor('#ffffff')
      .padding(16)
      .shadow({ radius: 8, color: 'rgba(0,0,0,0.1)', offsetY: -2 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }
}
