import { UserInfo } from '../types/ModelTypes';
import router from '@ohos.router';

@Component
export struct MineComponent {
  @StorageLink('userInfo') userInfo: UserInfo = {
    id: 0,
    username: "旅行爱好者(未登录)",
    password: '',
    email: '',
    real_name: '',
    signature: "探索世界每一个美好角落",
    avatar: ""
  };

  build() {
    Column() {
      Row() {
        Image(this.userInfo.avatar ? this.userInfo.avatar : $r('app.media.avatar'))
          .width(80)
          .height(80)
          .borderRadius(40)
          .margin({ right: 20 })

        Column() {
          Text(this.userInfo.username)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#ffffff')
          Text(this.userInfo.signature)
            .fontSize(14)
            .fontColor('#ffffff')
            .margin({ top: 8 })
            .opacity(0.8)
        }
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding(20)
      .backgroundColor('#409EFF')
      .borderRadius({ bottomLeft: 20, bottomRight: 20 })
      .shadow({ radius: 8, color: 'rgba(0,0,0,0.1)', offsetY: 4 })
      .onClick(() => {
        router.pushUrl({ url: 'pages/Login' });
      })
      
      Column() {
        // 功能列表
        Row() {
          Image($r('app.media.circle')) // 使用其他图标
            .width(24)
            .height(24)
            .margin({ right: 16 })
          Text('我的订单')
            .fontSize(16)
            .fontColor('#2c3e50')
          Blank()
          Image($r('app.media.data'))
            .width(16)
            .height(16)
        }
        .width('100%')
        .padding(20)
        .backgroundColor('#ffffff')
        .borderRadius(20)
        .shadow({ radius: 8, color: 'rgba(0,0,0,0.05)', offsetY: 2 })
        .margin({ top: 20 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/OrderListPage' });
        })
      }
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }
}
