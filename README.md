# 暖巢 · 三端一云 Android 安装包工程

把暖巢原型打包成三个独立 Android App：**老人端、家属端、社区端**，支持三端数据联动、系统拨号、原生语音播报。

---

## 功能清单

| 功能 | 说明 |
|---|---|
| 三个独立 APK | 老人端 `nuanchao-elder.apk`、家属端 `nuanchao-family.apk`、社区端 `nuanchao-community.apk` |
| 三端联动 | 基于 Firebase Realtime Database，血压、用药、锻炼打卡、天气播报、事件流实时同步 |
| 打电话 | 点击「打电话 / 语音」直接跳转系统拨号盘；视频通话预留 TRTC/Agora 接口 |
| 语音播报 | 优先使用 Android 原生 TTS（中文有声），Web Speech 作为回退 |
| AI 能力 | AI 锻炼计划、AI 天气播报、AI 健康小结、AI 助手问答（可配置自有大模型接口） |
| 离线可用 | 所有页面与逻辑打包在 APK 内，无网络时核心功能仍可使用 |

---

## 快速获取 APK（推荐：GitHub Actions 自动构建）

无需安装任何开发环境，只需一个 GitHub 账号：

1. 把本工程上传到 GitHub 仓库（例如 `YOUR_NAME/nuanchao-apk`）。
2. 进入仓库 **Actions** 页面，手动运行 **Build Android APKs** 工作流。
3. 构建完成后，在 **Actions → 对应运行 → Artifacts** 下载三个 APK。
4. 需要公开下载链接时，推送一个版本标签即可自动发布 Release：
   ```bash
   git tag v1.0.0
   git push origin v1.0.0
   ```
5. 把 `download.html` 和 `make-qr.ps1` 中的 `YOUR_NAME/nuanchao-apk` 替换为你的仓库地址，然后运行：
   ```powershell
   powershell -ExecutionPolicy Bypass -File make-qr.ps1
   ```
   脚本会自动重新生成 `qr/elder.png`、`qr/family.png`、`qr/community.png` 三张下载二维码。

**APK 直链格式：**
```
https://github.com/YOUR_NAME/nuanchao-apk/releases/latest/download/nuanchao-elder.apk
https://github.com/YOUR_NAME/nuanchao-apk/releases/latest/download/nuanchao-family.apk
https://github.com/YOUR_NAME/nuanchao-apk/releases/latest/download/nuanchao-community.apk
```

---

## 本地构建（Windows / macOS / Linux）

### 环境要求

- Node.js 20+
- JDK 17
- Android SDK（API 34，需提前安装好 platform 和 build-tools）
- Gradle 8+（Android SDK 自带）

### 国内网络说明（已内置镜像）

`scripts/build-one.js` 会在每次构建时自动完成以下替换，**无需手动改配置**：

- `android/build.gradle`、`android/settings.gradle`、`android/app/build.gradle`、`android/capacitor-cordova-android-plugins/build.gradle` 中的 `google()` / `mavenCentral()` → 阿里云镜像（google / central / public / gradle-plugin）
- `gradle-wrapper.properties` 中的 `services.gradle.org` → 腾讯云镜像 `mirrors.cloud.tencent.com/gradle`

因此构建过程**不需要访问 dl.google.com 和 Maven Central**。如果 npm 安装依赖也慢，可先执行：
```bash
npm config set registry https://registry.npmmirror.com
```

### 一键构建

Windows 双击：
```
build-all.bat
```

或命令行：
```bash
npm install
node scripts/build-all.js
```

构建完成后，APK 位于：
```
dist/nuanchao-elder.apk
dist/nuanchao-family.apk
dist/nuanchao-community.apk
```

单独构建某一端：
```bash
node scripts/build-one.js elder
node scripts/build-one.js family
node scripts/build-one.js community
```

---

## 开启三端联动

1. 注册 [Firebase](https://firebase.google.com/) 并创建项目（免费）。
2. 在 Firebase 控制台启用 **Realtime Database**，选择「测试模式」。
3. 复制 Web 应用配置，替换 `www/nc-sync.js` 中的 `FIREBASE_CONFIG`：
   ```js
   var FIREBASE_CONFIG = {
     apiKey: '你的 apiKey',
     authDomain: '你的项目.firebaseapp.com',
     databaseURL: 'https://你的项目-default-rtdb.firebaseio.com',
     projectId: '你的项目ID',
     appId: '你的 appId'
   };
   ```
4. 重新构建三个 APK，安装到三台手机。
5. 任意一端操作（打卡、测血压、播报天气），其余两端实时同步。

> 不配置 Firebase 时，三个 App 各自独立运行，所有本地功能不受影响。

---

## 语音播报与电话说明

- **语音播报**：APK 内集成 `@capacitor-community/text-to-speech`，使用系统原生中文 TTS，音量和语速可在「提示音色」面板调节。
- **拨打电话**：点击联系人旁的「打电话 / 语音」按钮，自动跳转系统拨号盘并填入号码。演示号码为 `13800000001/2/3`，可在 `www/nc-sync.js` 的 `CALL_MAP` 中修改。
- **视频通话**：当前为演示提示，生产环境可接入声网 Agora 或腾讯 TRTC SDK。

---

## 目录结构

```
nuanchao-apk/
├─ www/
│  ├─ index.html          # 三端原型主页面
│  ├─ nc-sync.js          # Firebase 联动 / 拨号 / 启动逻辑
│  └─ role.js             # 构建时自动生成的角色标识
├─ scripts/
│  ├─ build-one.js        # 单端构建脚本
│  └─ build-all.js        # 三端批量构建脚本
├─ .github/workflows/
│  └─ build-apk.yml       # GitHub Actions 自动打包发布
├─ capacitor.config.json  # Capacitor 配置（构建时自动覆盖）
├─ package.json
├─ build-all.bat          # Windows 一键构建入口
├─ download.html          # 下载页（含本地二维码）
├─ make-qr.ps1            # 二维码生成脚本
├─ qr/                    # 三张 APK 下载二维码 PNG
│  ├─ elder.png
│  ├─ family.png
│  └─ community.png
└─ README.md
```

---

## 常见问题

**Q: 为什么我在当前对话里拿不到 APK 文件？**  
A: 当前运行环境没有 JDK 和 Android SDK，无法直接编译。工程已配置好 GitHub Actions，上传后即可自动出包。

**Q: 构建时报 dl.google.com / Maven 无法连接？**  
A: 构建脚本已自动替换为阿里云和腾讯云镜像。请确认 JDK 17 和 Android SDK 已安装，且 `ANDROID_HOME` 环境变量指向 SDK 目录（或在 `android/local.properties` 中写入 `sdk.dir=你的SDK路径`）。

**Q: 三个 App 必须联网才能联动吗？**  
A: 是的，Firebase 联动需要网络。无网络时各端独立运行，数据会在恢复网络后同步。

**Q: 语音播报没有声音？**  
A: 请检查手机是否安装中文 TTS 语音包（系统设置 → 语言和输入法 → 文字转语音输出），并确认媒体音量已打开。

**Q: 可以上架应用商店吗？**  
A: 可以。建议先配置签名（`android/app/build.gradle` 中 signingConfigs），再将 `assembleDebug` 改为 `assembleRelease` 构建正式包。
