# iPhone 应用构建

这是加载 `https://www.yuanyuting.cc/` 的轻量 iOS 应用。网页仍由现有的 Next.js 和 Supabase 服务提供，iPhone 使用时需要联网。站内链接在应用中打开，其他链接交给系统浏览器。登录状态保存在应用自己的 WebKit 数据存储中，与 Safari 的登录状态分开。

构建机使用 iOS 27.1 SDK 或更新版本，让 iPhone Duo 在折叠与展开时使用完整显示区域。应用使用系统 `TabView` 承载首页、时间线、生活记录、关于我们和我的；iPhone Duo 会把标签栏放在系统控制区，展开竖屏时则显示底部标签栏。「我的」在未登录时进入登录页，已登录时进入后台。应用背景延伸到屏幕边缘，避免底部留白；应用内网页隐藏重复的网页导航、右上角账户按钮和滚动指示条，顶部 LoveLetter 标题栏随页面下滑收起、上滑返回。浏览器访问仍使用网页导航。每个标签保留自己的网页与滚动状态，并共享登录数据。

## 在没有 Mac 的电脑上构建

1. 将 `ios/` 和 `.github/workflows/build-ios-ipa.yml` 推送到 GitHub 仓库；推送会自动启动构建。如果工作流已经在默认分支，也可以从 **Actions → 构建 iOS IPA → Run workflow** 手动启动。
2. 等待构建完成，在运行页面的 **Artifacts** 下载 `LoveLetter-unsigned-ipa`。
3. 解压下载的 ZIP，得到 `LoveLetter-unsigned.ipa`。
4. 在 iLoader 中导入 IPA，用自己的 Apple 账户签名并安装到 iPhone。

`unsigned` 表示该文件尚未签名，不能直接安装。免费 Apple 账户的设备描述文件通常在 7 天后过期，需要重新签名或刷新。这个构建流程只产出供侧载的 IPA，不包含 App Store 发布证书。

安装后建议检查首页、时间线、生活记录、登录、留言、图片选择上传，以及后台操作的确认弹窗。应用图标沿用 `public/love.png`，由构建机生成所需尺寸。
