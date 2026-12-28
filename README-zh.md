# U60 电话（iOS 壳 App）

把中兴 U60 Pro 上 OpenU60 的网页面板（默认 `http://192.168.0.1:9090`）包成一个 iPhone App，
点开就能收发短信、打电话，不用每次在浏览器输网址。登录状态会保留，下拉可刷新，
连不上时有中文提示。底部有后退 / 首页 / 刷新 / 设置，设置里可改路由器地址。

> 说明：这是网页壳，没有来电锁屏推送（那需要官方 App 的推送权限）。官方配套 App 上架后建议换官方的。

## 一、把工程传到 GitHub

1. 打开 https://github.com 登录（没有账号先注册，免费）。
2. 点右上角 `+` → `New repository`，名字随便填（如 `u60-phone`），选 `Private`（私有），点 `Create repository`。
3. 把本工程所有文件上传：仓库页面点 `uploading an existing file`，把解压出来的全部文件拖进去
   （注意 `.github` 文件夹也要传，它是自动编译的关键；如果网页拖拽传不了隐藏文件夹，
   就用 GitHub Desktop 或 git 命令行推送整个文件夹）。
4. 点 `Commit changes` 提交。

## 二、用 GitHub Actions 编译未签名 IPA

1. 进仓库的 `Actions` 标签页。如果提示启用，点启用。
2. 左边选 `Build Unsigned IPA` → 右边 `Run workflow` → 再点绿色 `Run workflow`。
   （推送到 main 分支也会自动触发。）
3. 等几分钟，运行变绿勾后点进这次运行，页面底部 `Artifacts` 里下载
   `U60Phone-unsigned-ipa`，解压得到 `U60Phone-unsigned.ipa`。

编译用的是 GitHub 的 macOS 云端机器，产物是**未签名** IPA，
所以不需要把你的证书传到 GitHub，证书只在你手机上用。

## 三、用手机签名工具签名安装

1. 把 `U60Phone-unsigned.ipa` 传到 iPhone（微信文件传输、AirDrop、网盘都行）。
2. 打开你平时用的签名工具，导入这个 IPA，选你的证书签名
   （Bundle ID 已是 `com.tanghaojie.u60phone`，一般不用改；工具若要求改，
   改成证书支持的即可）。
3. 签名后安装到本机。装好桌面上会出现「U60 电话」。

## 四、首次打开

1. iPhone 先连上 U60 Pro 的 Wi-Fi。
2. 打开「U60 电话」，系统弹「本地网络」权限，点**允许**。
   如果不小心点了不允许：设置 → 隐私与安全性 → 本地网络 → 打开「U60 电话」。
3. 输入你自己的 SIM 随行密码登录面板（密码只存在路由器和你手里，代码里没有）。
   之后登录状态会保留，一般不用重复输。

打不开时先看 App 里的中文提示：多半是没连 U60 的 Wi-Fi，或本地网络权限没开。

## 五、证书过期 / 掉签怎么办

- 你的共享证书到期后（或被苹果吊销掉签），App 会打不开或闪退。
  这时换新证书，在签名工具里对同一个 IPA 重新签名、覆盖安装即可，
  数据和登录状态一般还在。
- 未签名 IPA 文件留好，以后重签不用重新编译。
- 改路由器地址不用重签：App 底部「设置」里改就行。

## 工程结构

- `U60Phone/` — SwiftUI 源码（iOS 16+）、Info.plist、图标
- `project.yml` — XcodeGen 工程描述（CI 里生成 .xcodeproj）
- `.github/workflows/build.yml` — GitHub Actions 未签名打包流程
