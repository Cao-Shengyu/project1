import router from '@ohos.router';

@Component
export struct TopBarComponent {
  @Prop leftTitle: string = "我的订单";
  @Prop isLeftBack: boolean = true;

  build() {
    Row() {
      if (this.isLeftBack) {
        Image($r('app.media.left'))
          .width(24)
          .height(24)
          .margin({ right: 16 })
          .onClick(() => {
            router.back()
          })
      }
      Text(this.leftTitle)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2c3e50')
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#ffffff')
    .alignItems(VerticalAlign.Center)
    .shadow({ radius: 8, color: 'rgba(0,0,0,0.05)', offsetY: 2 })
  }
}
