import { HomeComponent } from '../component/HomeComponent';
import { MineComponent } from '../component/MineComponent';
import { TicketFolderComponent } from '../component/TicketFolderComponent';

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;

  @Builder
  TabBuilder(title: string, index: number, icon: Resource, selectedIcon: Resource) {
    Column() {
      Image(icon)
        .width(24)
        .height(24)
        .margin({ bottom: 4 })
      Text(title)
        .fontColor(this.currentIndex === index ? '#409EFF' : '#2c3e50')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
    }
    .width('100%')
    .height(56)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Tabs({ barPosition: BarPosition.End }) {
      TabContent() {
        HomeComponent()
      }
      .tabBar(this.TabBuilder('首页', 0, $r('app.media.home'), $r('app.media.home_HL')))

      TabContent() {
        TicketFolderComponent()
      }
      .tabBar(this.TabBuilder('票夹', 1, $r('app.media.data'), $r('app.media.data')))

      TabContent() {
        MineComponent()
      }
      .tabBar(this.TabBuilder('我的', 2, $r('app.media.avatar'), $r('app.media.like')))
    }
    .onChange((index: number) => {
      this.currentIndex = index;
    })
    .backgroundColor('#ffffff')
  }
}