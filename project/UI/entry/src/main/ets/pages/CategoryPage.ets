import router from '@ohos.router';
import { ScenicInfo } from '../types/ModelTypes';
import { ApiService } from '../services/ApiService';
import { TopBarComponent } from '../component/TopBarComponent';

class CategoryParams {
  category?: string;
}

@Entry
@Component
struct CategoryPage {
  @State category: string = (router.getParams() as CategoryParams)?.category || '';
  @State scenicList: ScenicInfo[] = [];

  aboutToAppear() {
    this.loadScenicList();
  }

  async loadScenicList(): Promise<void> {
    try {
      const scenics = await ApiService.getInstance().getScenicsByCategory(this.category);
      this.scenicList = scenics
        .map((scenic): ScenicInfo => ({
          id: scenic.id,
          name: scenic.name,
          description: scenic.description,
          location: scenic.location,
          img: scenic.image_url,
          category: scenic.category,
          rating: scenic.rating,
          visitor_count: scenic.visitor_count
        }))
        .sort((a, b) => b.rating - a.rating);
    } catch (error) {
      console.error('加载分类景点失败:', error);
      this.scenicList = [];
    }
  }

  build() {
    Column() {
      TopBarComponent({ leftTitle: this.category, isLeftBack: true })

      Scroll() {
        Column() {
          ForEach(this.scenicList, (item: ScenicInfo) => {
            Row() {
              Image(item.img)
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
                  Text(`评分：${item.rating.toFixed(1)}`)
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
        .padding(16)
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }
}
