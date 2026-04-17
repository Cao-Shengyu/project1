import promptAction from '@ohos.promptAction'
import router from '@ohos.router'
import { UserInfo } from '../types/ModelTypes';
import { ApiService } from '../services/ApiService';

@Entry
@Component
struct Login {
  @State message: string = 'Hello World'

  private userName: string = ''
  private password: string = ''

  @State loadingWidth: number = 0

  @StorageLink('userInfo') userInfo: UserInfo = {
    id: 1,
    username: "旅行爱好者(未登录)",
    password: '',
    email: '',
    real_name: '',
    signature: "探索世界每一个美好角落",
    avatar: ""
  };

  build() {
    Row() {
      Column() {
        Row() {
          Image($r('app.media.left'))
            .width(24)
            .height(24)
            .onClick(() => {
              router.back()
            })
          Text('返回')
            .fontSize(16)
            .fontColor('#2c3e50')
            .margin({ left: 8 })
            .onClick(() => {
              router.back()
            })
        }
        .width('100%')
        .padding({ left: 16, top: 16, bottom: 16 })
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Start)

        Image($r('app.media.avatar'))
          .width(100)
          .height(100)
        Text('请登录')
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .margin(15)
        Text('登录以使用更多服务')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor("#a0a0a0")
        Column(){
          TextInput({placeholder: '用户名'})
            .maxLength(20)
            .margin({bottom: 20})
            .onChange((value: string) => {
              this.userName = value
            })
          TextInput({placeholder: '密码'})
            .type(InputType.Password)
            .maxLength(20)
            .margin({bottom: 20})
            .onChange((value: string) => {
              this.password = value
            })
          Row(){
            Text('短信验证登录')
              .fontColor("#007dff")
            Text('忘记密码')
              .fontColor("#007dff")
          }.justifyContent(FlexAlign.SpaceBetween).width("100%")
          Button('登录')
            .width('100%')
            .margin({top: 70})
            .onClick(() => {
              if(this.userName.trim() == '') {
                promptAction.showToast({
                  message: '账户不能为空！',
                  duration: 2000
                })
                return
              }

              if(this.password.trim() == '') {
                promptAction.showToast({
                  message: '密码不能为空！',
                  duration: 2000
                })
                return
              }
              this.loadingWidth = 60
              
              // 简化的登录流程
              ApiService.getInstance().login(this.userName.trim(), this.password.trim()).then((result) => {
                this.loadingWidth = 0;
                if (result && result.message === 'Login successful') {
                  this.userInfo.username = this.userName.trim();
                  this.userInfo.id = 1; // 简化处理，实际应该从后端获取用户ID
                  router.replaceUrl({
                    url: "pages/Index"
                  });
                } else {
                  promptAction.showToast({
                    message: result?.error || '登录失败',
                    duration: 2000
                  });
                }
              }).catch((error: Error) => {
                this.loadingWidth = 0;
                console.error('登录错误:', error);
                promptAction.showToast({
                  message: '网络错误，请重试',
                  duration: 2000
                });
              });

            })
          Text('注册账号')
            .fontColor('#258ffe')
            .margin(15)
          LoadingProgress()
            .color('#007dfe')
            .height(this.loadingWidth)
            .width(this.loadingWidth)
          Text('其他方式登录')
            .fontColor('#a0a0a0')
            .fontWeight(FontWeight.Bold)
            .fontSize(13)
            .margin({top: 10})
          Row(){
            Button('微信', {type: ButtonType.Circle})
              .height(65)
              .backgroundColor('#efefef')
              .fontColor('#000000')
              .border({
                width: 1
              })
            Button('QQ', {type: ButtonType.Circle})
              .height(65)
              .backgroundColor('#efefef')
              .fontColor('#000000')
              .border({
                width: 1
              })
            Button('支付宝', {type: ButtonType.Circle})
              .height(65)
              .backgroundColor('#efefef')
              .fontColor('#000000')
              .border({
                width: 1
              })
          }.justifyContent(FlexAlign.SpaceAround)
          .width('100%')
          .margin({top: 15})
        }.width("90%").margin({top: 30})
      }
      .width('100%')
    }
    .height('100%')
    .backgroundColor('#efefef')
  }
}