import router from '@ohos.router';
import { ScenicInfo } from '../types/ModelTypes';
import { ApiService } from '../services/ApiService';

@Component
export struct HomeComponent {
  @State bannerList: Resource[] = [
    $r('app.media.img01'),
    $r('app.media.img02')
  ];

  @State searchQuery: string = '';

  @State scenicList: ScenicInfo[] = [];

  aboutToAppear() {
    this.loadScenicList();
  }

  async loadScenicList(): Promise<void> {
    try {
      const scenics = await ApiService.getInstance().getScenicList();
      this.scenicList = scenics.map((scenic): ScenicInfo => ({
        id: scenic.id,
        name: scenic.name,
        description: scenic.description,
        location: scenic.location,
        img: scenic.image_url,
        category: scenic.category,
        rating: scenic.rating,
        visitor_count: scenic.visitor_count
      }));
    } catch (error) {
      console.error('加载景点列表失败:', error);
      this.scenicList = [];
    }
  }

  build() {
    Scroll() {
      Column() {
        // 搜索栏
        Search({ placeholder: '搜索景点……', value: this.searchQuery })
          .width('100%')
          .height(40)
          .backgroundColor('#ffffff')
          .placeholderColor('#6c757d')
          .textFont({ size: 14 })
          .margin({ bottom: 16 })
          .onChange((value: string) => {
            this.searchQuery = value;
          })

        Swiper() {
          ForEach(this.bannerList, (item: Resource) => {
            Image(item)
              .width('100%')
              .height('100%')
              .objectFit(ImageFit.Cover)
              .borderRadius(10)
          })
        }
        .height(200)
        .loop(true)
        .autoPlay(true)
        .interval(2000)
        .margin({ bottom: 20 })

        // 分类按钮
        Row() {
          Column() {
            Image($r('app.media.cate1')).width(40).height(40).margin({ bottom: 8 })
            Text('自然风光').fontSize(12).fontColor('#2c3e50')
          }.onClick(() => router.pushUrl({ url: 'pages/CategoryPage', params: { category: '自然风光' } }))

          Column() {
            Image($r('app.media.cate2')).width(40).height(40).margin({ bottom: 8 })
            Text('名胜古迹').fontSize(12).fontColor('#2c3e50')
          }.onClick(() => router.pushUrl({ url: 'pages/CategoryPage', params: { category: '名胜古迹' } }))

          Column() {
            Image($r('app.media.cate3')).width(40).height(40).margin({ bottom: 8 })
            Text('革命传承').fontSize(12).fontColor('#2c3e50')
          }.onClick(() => router.pushUrl({ url: 'pages/CategoryPage', params: { category: '革命传承' } }))

          Column() {
            Image($r('app.media.cate4')).width(40).height(40).margin({ bottom: 8 })
            Text('其他景点').fontSize(12).fontColor('#2c3e50')
          }.onClick(() => router.pushUrl({ url: 'pages/CategoryPage', params: { category: '其他景点' } }))
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceAround)
        .margin({ bottom: 20 })

        Text('热门景点')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2c3e50')
          .width('100%')
          .margin({ bottom: 16 })

        ForEach(this.scenicList.filter(item => item.name.includes(this.searchQuery) || item.description.includes(this.searchQuery)), (item: ScenicInfo) => {
          Row() {
            Image($r('app.media.img01'))
              .width(100)
              .height(100)
              .borderRadius(10)
              .objectFit(ImageFit.Cover)
              .margin({ right: 16 })

            Column() {
              Text(item.name)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2c3e50')
                .margin({ bottom: 8 })
              
              Text(item.description)
                .fontSize(14)
                .fontColor('#6c757d')
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ bottom: 8 })

              Row() {
                Text(`评分：${item.rating}`)
                  .fontSize(14)
                  .fontColor('#e74c3c')
              }
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#ffffff')
          .borderRadius(20)
          .shadow({ radius: 8, color: 'rgba(0,0,0,0.05)', offsetY: 2 })
          .margin({ bottom: 16 })
          .onClick(() => {
            router.pushUrl({
              url: 'pages/DetailsPage',
              params: { scenicInfo: item }
            })
          })
        })
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }
}
